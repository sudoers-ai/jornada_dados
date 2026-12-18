# s2: apaga as tabelas e os arquivos do s2
if no_ar spark; then
  spark_ocupado && echo "  (há um spark-sql aberto: as tabelas do s2 não foram apagadas)" \
    || spark_sql "DROP TABLE IF EXISTS chamados.vendas_dia; DROP TABLE IF EXISTS chamados.vendas_itens" >/dev/null
fi
if no_ar minio; then
  mc_ rm --recursive --force c/trusted/chamados/s2/ >/dev/null 2>&1
  mc_ rm --recursive --force c/refined/chamados/s2/ >/dev/null 2>&1
fi
rm -f "$ESTADO/s2.periodo" "$ESTADO/s2.origem" "$ESTADO/s2.arquivos" "$ESTADO/s2.ajustes"
true
