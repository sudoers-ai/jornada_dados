-- s3: os lotes de teste da conferencia (9001 a 9009), cada um com 5 pedidos novos
DELETE FROM chamados.vendas WHERE lote BETWEEN 9001 AND 9099;
DELETE FROM chamados.stg_vendas WHERE lote BETWEEN 9001 AND 9099;
DELETE FROM chamados.lotes WHERE lote BETWEEN 9001 AND 9099;
INSERT INTO chamados.stg_vendas (lote, id_pedido, id_pessoa, dt_venda, valor)
SELECT l, l * 1000 + k, (SELECT id FROM public.dim_pessoas ORDER BY random() + k + l LIMIT 1),
       DATE '2025-01-27' + (l - 9000), round((50 + random() * 900)::numeric, 2)
FROM generate_series(9001, 9009) l, generate_series(1, 5) k;
-- 9004: um lote reenviado, com 5 pedidos que ja estao no painel (do dia 21)
DELETE FROM chamados.stg_vendas WHERE lote = 9004;
INSERT INTO chamados.stg_vendas (lote, id_pedido, id_pessoa, dt_venda, valor)
SELECT 9004, id_pedido, id_pessoa, dt_venda, valor
FROM (SELECT * FROM chamados.stg_vendas WHERE lote = 103 ORDER BY random() LIMIT 5) t;
-- 9002: o controle em reais, o arquivo em centavos
INSERT INTO chamados.lotes (lote, dia, pedidos, valor_total, recebido_em)
SELECT 9002, min(dt_venda), count(*), sum(valor), now() FROM chamados.stg_vendas WHERE lote = 9002;
UPDATE chamados.stg_vendas SET valor = valor * 100 WHERE lote = 9002;
-- 9003: o controle conta um pedido que nao veio
INSERT INTO chamados.lotes (lote, dia, pedidos, valor_total, recebido_em)
SELECT 9003, min(dt_venda), count(*) + 1, sum(valor) + 187.40, now() FROM chamados.stg_vendas WHERE lote = 9003;
-- 9005 sem cliente, 9006 valor negativo, 9007 um pedido de outro dia, 9008 um pedido repetido
UPDATE chamados.stg_vendas SET id_pessoa = NULL WHERE lote = 9005 AND id_pedido = 9005003;
UPDATE chamados.stg_vendas SET valor = -valor WHERE lote = 9006 AND id_pedido = 9006002;
UPDATE chamados.stg_vendas SET dt_venda = dt_venda - 1 WHERE lote = 9007 AND id_pedido = 9007004;
INSERT INTO chamados.stg_vendas SELECT * FROM chamados.stg_vendas WHERE lote = 9008 AND id_pedido = 9008001;
-- o controle dos outros bate com o que chegou
INSERT INTO chamados.lotes (lote, dia, pedidos, valor_total, recebido_em)
SELECT lote, CASE WHEN lote = 9004 THEN DATE '2025-01-21' ELSE DATE '2025-01-27' + (lote - 9000) END,
       count(*), sum(valor), now()
FROM chamados.stg_vendas WHERE lote IN (9001, 9004, 9005, 9006, 9007, 9008, 9009) GROUP BY lote;
