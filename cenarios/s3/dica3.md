**Dica 3: como resolver.** Na função, uma checagem por regra, cada uma com a sua saída:

```sql
IF (SELECT count(*) FROM chamados.stg_vendas WHERE lote = p_lote)
   <> (SELECT pedidos FROM chamados.lotes WHERE lote = p_lote) THEN
  UPDATE chamados.lotes SET status = 'barrado', motivo = 'quantidade não bate com o controle' WHERE lote = p_lote;
  RETURN 'barrado';
END IF;
```

Faça o mesmo para o valor total, os pedidos repetidos (`GROUP BY id_pedido HAVING count(*) > 1`
e `EXISTS` na `chamados.vendas`), o cliente, o valor e o dia. Se o lote já tem pedidos na
`chamados.vendas`, a função não faz nada (`RETURN 'já publicado'`). Depois de rodar o arquivo:
apague da `chamados.vendas` o que veio do lote do dia 26 e chame a função para ele e para os dois
que esperam. Por fim: `make conferir c=s3`.
