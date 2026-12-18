-- ==========================================================================
-- Chamado s3: o painel da diretoria (Diretoria Comercial)
--
-- Esta e a publicacao dos lotes do parceiro: ela copia o lote da recepcao
-- (chamados.stg_vendas) para o publicado (chamados.vendas), de onde o painel
-- le, sem conferir nada. Reescreva AQUI e rode:
--     make sql f=chamados/s3.sql
-- Para publicar um lote:
--     SELECT chamados.publicar_lote(109);
-- Depois confira:
--     make conferir c=s3
-- O original fica em cenarios/s3/consulta.sql.
-- ==========================================================================
CREATE OR REPLACE FUNCTION chamados.publicar_lote(p_lote integer) RETURNS text
LANGUAGE plpgsql AS $$
BEGIN
  INSERT INTO chamados.vendas (id_pedido, id_pessoa, dt_venda, valor, lote)
  SELECT id_pedido, id_pessoa, dt_venda, valor, lote
  FROM chamados.stg_vendas
  WHERE lote = p_lote;

  UPDATE chamados.lotes SET status = 'publicado', motivo = NULL WHERE lote = p_lote;
  RETURN 'publicado';
END;
$$;
