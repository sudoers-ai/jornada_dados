# j2: apaga a tabela e o arquivo do parceiro
# usa: spark minio
spark_apaga "DROP TABLE IF EXISTS chamados.pedidos_parceiro" chamados.pedidos_parceiro
minio_apaga parceiro/pedidos/
