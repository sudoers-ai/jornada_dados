# p3: a tabela avaliacoes sai do cadastro e do lake, e o modelo do Julio sai do dbt (vai para
# chamados/). O cadastro primeiro: se ele recusar o DROP, nada mais e mexido
# usa: postgres_oltp spark minio
pg_desfaz postgres_oltp liga_sudoers "DROP TABLE IF EXISTS avaliacoes" || return
modelo_guarda dbt_project/models/bronze/chamados/avaliacoes.sql
spark_apaga "DROP TABLE IF EXISTS bronze.avaliacoes; DROP TABLE IF EXISTS oltp.avaliacoes" bronze.avaliacoes oltp.avaliacoes &&
  minio_apaga bronze/avaliacoes/
