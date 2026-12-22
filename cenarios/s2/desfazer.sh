# s2: apaga as tabelas e os arquivos do s2
# usa: spark minio
spark_apaga "DROP TABLE IF EXISTS chamados.vendas_dia; DROP TABLE IF EXISTS chamados.vendas_itens" \
  chamados.vendas_dia chamados.vendas_itens || return
minio_apaga trusted/chamados/s2/ || return
minio_apaga refined/chamados/s2/ || return
rm -f "$ESTADO/s2.periodo" "$ESTADO/s2.origem" "$ESTADO/s2.arquivos" "$ESTADO/s2.ajustes"
