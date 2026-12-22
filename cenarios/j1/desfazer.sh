# j1: o conector volta a rodar e a cliente nova sai do cadastro. Se ela ja tiver
# pedido (o streaming vende para quem esta no cadastro), fica: nenhum pedido sai
# usa: debezium kafka postgres_oltp
retoma_conector postgres-connector-pessoas || return
if [ -f "$ESTADO/j1.marca" ]; then
  nome="Cliente Nova $(cat "$ESTADO/j1.marca")"
  pedidos=$(oltp "SELECT count(*) FROM pedidos p JOIN pessoas c ON c.id = p.id_pessoa WHERE c.nome = '$nome'") \
    || { nao_desfez postgres_oltp "não respondeu à consulta dos pedidos da cliente nova"; return; }
  if [ "${pedidos:-0}" -gt 0 ]; then
    aviso "j1: a $nome ficou no cadastro: há $pedidos pedido(s) dela, e apagá-la exigiria apagar esses pedidos. Nenhum pedido foi apagado, e o chamado fecha assim mesmo."
  else
    pg_desfaz postgres_oltp liga_sudoers "DELETE FROM pessoas WHERE nome = '$nome'" || return
  fi
fi
rm -f "$ESTADO/j1.marca"
