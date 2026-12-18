# p1: um modelo novo na gold le a silver com ref(); a DAG roda a gold com DBT_SCHEMA=gold
precisa_no_ar spark minio postgres_oltp
precisa_etapa4
modelo_instala cenarios/p1/modelo.sql dbt_project/models/gold/chamados/receita_por_categoria.sql
echo "  Rodando a carga da gold, como a DAG (uns 30 segundos)..."
if carga gold; then
  recusa "A carga da gold não falhou como devia. Veja: chamados/p1.carga.log"
fi
mv chamados/p1.carga.log chamados/p1.log
