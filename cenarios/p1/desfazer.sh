# p1: o modelo do Julio sai do dbt (vai para chamados/) e a tabela dele sai da gold
modelo_guarda dbt_project/models/gold/chamados/receita_por_categoria.sql
if no_ar spark; then
  spark_ocupado && echo "  (há um spark-sql aberto: a tabela gold.receita_por_categoria não foi apagada)" \
    || spark_sql "DROP TABLE IF EXISTS gold.receita_por_categoria" >/dev/null
fi
no_ar minio && mc_ rm --recursive --force c/gold/receita_por_categoria/ >/dev/null 2>&1
true
