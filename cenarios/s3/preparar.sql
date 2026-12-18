-- s3: a recepcao dos lotes do parceiro, o controle, o publicado e o painel (no DW)
CREATE SCHEMA IF NOT EXISTS chamados;
DROP VIEW IF EXISTS chamados.painel_vendas;
DROP FUNCTION IF EXISTS chamados.publicar_lote(integer);
DROP TABLE IF EXISTS chamados.vendas, chamados.stg_vendas, chamados.lotes;

-- o controle que vem com cada lote: quantos pedidos e o valor total
CREATE TABLE chamados.lotes (
  lote        integer PRIMARY KEY,
  dia         date          NOT NULL,
  pedidos     integer       NOT NULL,
  valor_total numeric(12,2) NOT NULL,
  recebido_em timestamp     NOT NULL,
  status      varchar(20)   NOT NULL DEFAULT 'recebido',
  motivo      text
);
-- a recepcao: o lote como chegou
CREATE TABLE chamados.stg_vendas (lote integer NOT NULL, id_pedido integer, id_pessoa bigint, dt_venda date, valor numeric(12,2));
-- o publicado: e daqui que o painel le
CREATE TABLE chamados.vendas (id_pedido integer, id_pessoa bigint, dt_venda date, valor numeric(12,2), lote integer,
                              publicado_em timestamp DEFAULT now());
CREATE VIEW chamados.painel_vendas AS
SELECT dt_venda AS dia, count(*) AS pedidos, sum(valor) AS faturamento
FROM chamados.vendas GROUP BY dt_venda ORDER BY dt_venda;

-- os pedidos de 19 a 27 de janeiro, um por linha
CREATE TEMP TABLE s3_pedidos AS
SELECT f.id_pedido, max(d.id) AS id_pessoa, min(f.dt_venda)::date AS dt_venda, max(f.total) AS valor
FROM public.fato_pedidos f JOIN public.dim_pessoas d ON d.sk_pessoa = f.sk_pessoa
WHERE f.dt_venda >= '2025-01-19' AND f.dt_venda < '2025-01-28'
GROUP BY f.id_pedido;

-- um lote por dia: 101 (dia 19) a 109 (dia 27). O 108 (dia 26) veio em centavos.
INSERT INTO chamados.lotes (lote, dia, pedidos, valor_total, recebido_em, status)
SELECT 100 + (dt_venda - DATE '2025-01-18'), dt_venda, count(*), sum(valor), dt_venda + 1 + time '05:40',
       CASE WHEN dt_venda < DATE '2025-01-27' THEN 'publicado' ELSE 'recebido' END
FROM s3_pedidos GROUP BY dt_venda;
INSERT INTO chamados.stg_vendas (lote, id_pedido, id_pessoa, dt_venda, valor)
SELECT 100 + (dt_venda - DATE '2025-01-18'), id_pedido, id_pessoa, dt_venda,
       CASE WHEN dt_venda = DATE '2025-01-26' THEN valor * 100 ELSE valor END
FROM s3_pedidos;
-- o 110: o parceiro reenviou o lote do dia 24 "por garantia"
INSERT INTO chamados.lotes (lote, dia, pedidos, valor_total, recebido_em, status)
SELECT 110, dia, pedidos, valor_total, TIMESTAMP '2025-01-28 05:52', 'recebido' FROM chamados.lotes WHERE lote = 106;
INSERT INTO chamados.stg_vendas (lote, id_pedido, id_pessoa, dt_venda, valor)
SELECT 110, id_pedido, id_pessoa, dt_venda, valor FROM chamados.stg_vendas WHERE lote = 106;
-- o que ja foi publicado, sem conferir nada: 101 a 108
INSERT INTO chamados.vendas (id_pedido, id_pessoa, dt_venda, valor, lote, publicado_em)
SELECT id_pedido, id_pessoa, dt_venda, valor, lote, dt_venda + 1 + time '06:00'
FROM chamados.stg_vendas WHERE lote BETWEEN 101 AND 108;
