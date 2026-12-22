# p3: o modelo do Julio sai do dbt (vai para chamados/), e a tabela avaliacoes sai do cadastro e do lake
# usa: postgres_oltp spark minio
modelo_guarda dbt_project/models/bronze/chamados/avaliacoes.sql
pg_desfaz postgres_oltp liga_sudoers "DROP TABLE IF EXISTS avaliacoes"
spark_apaga "DROP TABLE IF EXISTS bronze.avaliacoes; DROP TABLE IF EXISTS oltp.avaliacoes" bronze.avaliacoes oltp.avaliacoes &&
  minio_apaga bronze/avaliacoes/
