-- models/gold/chamados/receita_por_categoria.sql
-- Receita por mes e categoria, para o painel da Controladoria.
-- Feito pelo Julio (Dados). Testado antes das ferias: funcionou.
WITH vendas AS (
    SELECT
        fp.id_pedido,
        fp.dt_venda,
        fp.valor_unit,
        dpr.cat_desc
    FROM {{ ref('fato_pedidos') }} fp
    JOIN {{ ref('dim_produtos') }} dpr ON dpr.id = fp.id_produto
)

SELECT
    date_format(dt_venda, 'yyyy-MM') AS mes,
    cat_desc                         AS categoria,
    count(DISTINCT id_pedido)        AS pedidos,
    round(sum(valor_unit), 2)        AS receita
FROM vendas
GROUP BY 1, 2
