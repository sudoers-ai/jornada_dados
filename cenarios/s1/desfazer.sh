# s1: apaga as tabelas e os eventos do CRM
# usa: spark minio
# contatos pode ser view ou tabela: o DROP do outro tipo da erro e o spark-sql segue em frente
spark_apaga "DROP VIEW IF EXISTS chamados.contatos; DROP TABLE IF EXISTS chamados.contatos; DROP TABLE IF EXISTS chamados.contatos_cdc" \
  chamados.contatos chamados.contatos_cdc || return
minio_apaga raw/topics/crm.public.contatos/ || return
rm -f "$ESTADO/s1.vivos" "$ESTADO/s1.contador" "$ESTADO/s1.novos"
