-- ==========================================================================
-- Chamado j2: o arquivo do parceiro (Parcerias)
--
-- Este arquivo cria a tabela chamados.pedidos_parceiro no catalogo do Spark,
-- lendo o CSV que o parceiro deixou no MinIO. Corrija AQUI e rode:
--     make spark-sql f=chamados/j2.sql
-- Depois confira:
--     make conferir c=j2
-- O original fica em cenarios/j2/consulta.sql.
-- ==========================================================================
CREATE DATABASE IF NOT EXISTS chamados;

DROP TABLE IF EXISTS chamados.pedidos_parceiro;

CREATE TABLE chamados.pedidos_parceiro
USING csv
OPTIONS (
  path 's3a://parceiro/pedidos/',
  header 'true'
);
