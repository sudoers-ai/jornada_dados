# j2: apaga a tabela e o arquivo do parceiro
if no_ar spark; then
  spark_ocupado && echo "  (há um spark-sql aberto: a tabela chamados.pedidos_parceiro não foi apagada)" \
    || spark_sql "DROP TABLE IF EXISTS chamados.pedidos_parceiro" >/dev/null
fi
no_ar minio && mc_ rm --recursive --force c/parceiro/pedidos/ >/dev/null 2>&1
true
