# s3: apaga a funcao, o painel e as tabelas dos lotes
# usa: postgres_olap
pg_desfaz postgres_olap liga_sudoers_dw "DROP VIEW IF EXISTS chamados.painel_vendas; DROP FUNCTION IF EXISTS chamados.publicar_lote(integer);
                                         DROP TABLE IF EXISTS chamados.vendas, chamados.stg_vendas, chamados.lotes;" || return
rm -f "$ESTADO/s3.md5"
