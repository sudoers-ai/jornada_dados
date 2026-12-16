# j3: apaga a view e a tabela de regioes
no_ar postgres_olap && olap "DROP VIEW IF EXISTS chamados.pedidos_por_uf; DROP TABLE IF EXISTS chamados.regiao_geohash;" >/dev/null
true
