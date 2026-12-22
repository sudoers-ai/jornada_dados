# p2: os produtos do chamado (e os de teste da conferencia) saem do cadastro e do lake.
# O que ja tiver venda (o streaming vende o que esta no cadastro) fica nos dois:
# nenhum pedido sai. As suas mudancas nos modelos do dbt ficam como estao.
# usa: postgres_oltp spark minio
[ -s "$ESTADO/p2.ids" ] || return 0
ids=$(sort -u "$ESTADO/p2.ids" | tr '\n' ',' | sed 's/,$//')
spark_livre || return
pg_desfaz postgres_oltp liga_sudoers "DELETE FROM produtos p WHERE p.id IN ($ids)
  AND NOT EXISTS (SELECT 1 FROM itens_pedidos i WHERE i.id_produto = p.id)" || return
ficam=$(oltp "SELECT id || ' ' || descricao FROM produtos WHERE id IN ($ids) ORDER BY id") \
  || { nao_desfez postgres_oltp "não respondeu à consulta dos produtos do chamado"; return; }
if [ -n "$ficam" ]; then
  aviso "p2: há pedidos com estes produtos, e apagá-los exigiria apagar itens desses pedidos: $(tr '\n' ';' <<< "$ficam" | sed 's/;$//; s/;/; /g'). Eles ficaram no cadastro e no lake. Nenhum pedido foi apagado, e o chamado fecha assim mesmo."
  ids=$(tr ',' '\n' <<< "$ids" | grep -vxF -f <(cut -d' ' -f1 <<< "$ficam") | tr '\n' ',' | sed 's/,$//')
fi
if [ -n "$ids" ]; then
  sql=""
  for t in bronze.produtos silver.dim_produtos; do
    sql="$sql DELETE FROM $t WHERE id IN ($ids); SELECT concat('=$t=', count(*)) FROM $t WHERE id IN ($ids);"
  done
  ha=$(spark_confere "$sql" bronze silver) || { nao_desfez spark "$SPARK_MUDO"; return; }
  # a tabela que continua no catalogo tem de responder que nao sobrou nenhum deles
  for t in bronze.produtos silver.dim_produtos; do
    grep -qx "$t" <<< "$ha" || continue
    grep -qx "=$t=0" <<< "$ha" || { nao_desfez spark "não apagou de $t os produtos do chamado"; return; }
  done
fi
rm -f "$ESTADO/p2.ids"
