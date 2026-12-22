# p2: os produtos do chamado (e os de teste da conferencia) saem do cadastro e do lake.
# As suas mudancas nos modelos do dbt ficam como estao.
# usa: postgres_oltp spark minio
[ -s "$ESTADO/p2.ids" ] || return 0
ids=$(sort -u "$ESTADO/p2.ids" | tr '\n' ',' | sed 's/,$//')
pg_desfaz postgres_oltp liga_sudoers "DELETE FROM produtos WHERE id IN ($ids)" || return
spark_livre || return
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
rm -f "$ESTADO/p2.ids"
