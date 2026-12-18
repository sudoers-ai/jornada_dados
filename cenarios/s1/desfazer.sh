# s1: apaga as tabelas e os eventos do CRM
if no_ar spark; then
  spark_ocupado && echo "  (há um spark-sql aberto: as tabelas do s1 não foram apagadas)" \
    || spark_sql "DROP VIEW IF EXISTS chamados.contatos; DROP TABLE IF EXISTS chamados.contatos; DROP TABLE IF EXISTS chamados.contatos_cdc" >/dev/null
fi
no_ar minio && mc_ rm --recursive --force c/raw/topics/crm.public.contatos/ >/dev/null 2>&1
rm -f "$ESTADO/s1.vivos" "$ESTADO/s1.contador" "$ESTADO/s1.novos"
true
