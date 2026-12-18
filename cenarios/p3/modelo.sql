-- models/bronze/chamados/avaliacoes.sql
-- Avaliacoes dos clientes, do app para o lake.
-- Feito pelo Julio (Dados).
WITH source_data AS (
    SELECT *
    FROM oltp.avaliacoes
)

SELECT
    id,
    id_pedido,
    id_produto,
    nota,
    comentario,
    created_at,
    updated_at
FROM source_data
