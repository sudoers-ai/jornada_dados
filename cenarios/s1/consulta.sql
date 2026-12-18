-- ==========================================================================
-- Chamado s1: os contatos do CRM (Atendimento)
--
-- Este arquivo cria a chamados.contatos no catalogo do Spark, a partir dos
-- eventos de CDC do CRM. Corrija AQUI e rode:
--     make spark-sql f=chamados/s1.sql
-- Depois confira:
--     make conferir c=s1
-- A conferencia roda este arquivo de novo, depois de gravar eventos novos.
-- O original fica em cenarios/s1/consulta.sql.
-- ==========================================================================

-- os eventos de hoje chegam numa pasta nova (year=/month=/day=): o Spark precisa conhece-la
MSCK REPAIR TABLE chamados.contatos_cdc;

-- uma linha por cliente (?)
CREATE OR REPLACE VIEW chamados.contatos AS
SELECT DISTINCT
       after.id       AS id,
       after.nome     AS nome,
       after.telefone AS telefone
FROM chamados.contatos_cdc
WHERE after IS NOT NULL;
