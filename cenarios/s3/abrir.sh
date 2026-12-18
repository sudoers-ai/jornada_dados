# s3: os lotes do parceiro no DW, um deles publicado em centavos, e a publicacao que nao confere nada
precisa_no_ar postgres_olap
sql_dw cenarios/s3/preparar.sql >/dev/null || recusa "Não consegui criar os lotes no DW (postgres_olap). Confira com: make conferir e=0"
sql_dw chamados/s3.sql >/dev/null || recusa "Não consegui criar a função chamados.publicar_lote."
# o que nao pode mudar: o publicado dos lotes bons e o que o parceiro mandou
olap "SELECT (SELECT md5(string_agg(concat_ws(':', id_pedido, id_pessoa, dt_venda, valor, lote), ',' ORDER BY lote, id_pedido))
              FROM chamados.vendas WHERE lote BETWEEN 101 AND 107) || ' ' ||
             (SELECT md5(string_agg(concat_ws(':', lote, id_pedido, id_pessoa, dt_venda, valor), ',' ORDER BY lote, id_pedido, valor))
              FROM chamados.stg_vendas WHERE lote BETWEEN 101 AND 110) || ' ' ||
             (SELECT md5(string_agg(concat_ws(':', lote, dia, pedidos, valor_total), ',' ORDER BY lote))
              FROM chamados.lotes WHERE lote BETWEEN 101 AND 110)" > "$ESTADO/s3.md5"
[ -s "$ESTADO/s3.md5" ] || recusa "Não consegui ler os lotes no DW (postgres_olap)."
