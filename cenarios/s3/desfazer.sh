# s3: apaga a funcao, o painel e as tabelas dos lotes
no_ar postgres_olap && olap "DROP VIEW IF EXISTS chamados.painel_vendas; DROP FUNCTION IF EXISTS chamados.publicar_lote(integer);
                             DROP TABLE IF EXISTS chamados.vendas, chamados.stg_vendas, chamados.lotes;" >/dev/null
rm -f "$ESTADO/s3.md5"
true
