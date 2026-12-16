# j2: o CSV do parceiro (Latin-1, separado por ;) e a tabela lida do jeito errado
precisa_no_ar spark minio
spark_ocupado && recusa "Há um spark-sql aberto em outro terminal. Feche-o (o catálogo do Spark aceita uma sessão por vez) e abra de novo."
mc_ mb --ignore-existing c/parceiro >/dev/null || recusa "Não consegui criar o bucket parceiro no MinIO."
mc_ rm --recursive --force c/parceiro/pedidos/ >/dev/null 2>&1
docker exec -i -e MC_HOST_c=http://sudoers123:sudoers1234@localhost:9000 minio \
  mc pipe c/parceiro/pedidos/pedidos_2025-01.csv < cenarios/j2/pedidos_parceiro.csv >/dev/null \
  || recusa "Não consegui gravar o arquivo do parceiro no MinIO."
echo "  Criando a tabela no Spark (leva uns 20 segundos)..."
spark_arquivo chamados/j2.sql >/dev/null 2>&1 || recusa "O spark-sql não conseguiu criar a tabela. Veja: make logs s=spark"
