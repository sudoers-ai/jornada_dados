-- ==========================================================================
-- Chamado s2: o fechamento de janeiro (Financeiro)
--
-- Esta e a carga da noite: ela refaz a chamados.vendas_dia INTEIRA a partir
-- da origem. Como esta, regrava todos os dias, e os outros dias nao podem ser
-- regravados. Transforme este arquivo no reprocessamento do periodo que veio
-- errado e rode:
--     make spark-sql f=chamados/s2.sql
-- Depois confira:
--     make conferir c=s2
-- A conferencia roda este arquivo de novo, depois de um ajuste na origem.
-- O original fica em cenarios/s2/consulta.sql.
-- ==========================================================================

INSERT OVERWRITE chamados.vendas_dia
SELECT dt_venda,
       count(DISTINCT id_pedido)         AS pedidos,
       count(*)                          AS itens,
       CAST(sum(valor) AS DECIMAL(14,2)) AS valor
FROM chamados.vendas_itens
GROUP BY dt_venda;
