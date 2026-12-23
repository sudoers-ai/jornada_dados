# j3: apaga a view e a tabela de regioes
# usa: postgres_olap
pg_desfaz postgres_olap liga_sudoers_dw "DROP VIEW IF EXISTS chamados.pedidos_por_uf; DROP TABLE IF EXISTS chamados.regiao_geohash;"
