# p3: o modelo do Julio sai do dbt (vai para chamados/), e a tabela avaliacoes sai do cadastro e do lake
modelo_guarda dbt_project/models/bronze/chamados/avaliacoes.sql
no_ar postgres_oltp && oltp "DROP TABLE IF EXISTS avaliacoes" >/dev/null
if no_ar spark; then
  spark_ocupado && echo "  (há um spark-sql aberto: as tabelas bronze.avaliacoes e oltp.avaliacoes não foram apagadas do catálogo)" \
    || spark_sql "DROP TABLE IF EXISTS bronze.avaliacoes; DROP TABLE IF EXISTS oltp.avaliacoes;" >/dev/null
fi
no_ar minio && mc_ rm --recursive --force c/bronze/avaliacoes/ >/dev/null 2>&1
true
