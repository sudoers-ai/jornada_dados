# p1: o modelo do Julio sai do dbt (vai para chamados/) e a tabela dele sai da gold
# usa: spark minio
modelo_guarda dbt_project/models/gold/chamados/receita_por_categoria.sql
spark_apaga "DROP TABLE IF EXISTS gold.receita_por_categoria" gold.receita_por_categoria &&
  minio_apaga gold/receita_por_categoria/
