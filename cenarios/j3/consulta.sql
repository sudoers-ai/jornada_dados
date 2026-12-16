-- ==========================================================================
-- Chamado j3: pedidos por estado (Diretoria Comercial)
--
-- Este arquivo cria a view chamados.pedidos_por_uf no DW. Corrija AQUI e rode:
--     make sql f=chamados/j3.sql
-- Depois confira:
--     make conferir c=j3
-- O original fica em cenarios/j3/consulta.sql.
-- ==========================================================================
DROP VIEW IF EXISTS chamados.pedidos_por_uf;

CREATE VIEW chamados.pedidos_por_uf AS
SELECT COALESCE(r.uf, '??')        AS uf,
       count(DISTINCT f.id_pedido) AS pedidos
FROM public.fato_pedidos f
LEFT JOIN chamados.regiao_geohash r ON r.prefixo = f.geohash
GROUP BY 1
ORDER BY 2 DESC;
