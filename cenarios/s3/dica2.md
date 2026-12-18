**Dica 2: o que está errado.** O lote do dia 26 chegou com o valor em centavos: a soma da
recepção não bate com o controle, e a função publicou assim mesmo. Um dos lotes que esperam é
o do dia 24 reenviado: os pedidos dele já estão no painel. A `chamados.publicar_lote` precisa
conferir as quatro regras antes do `INSERT` e, se uma falhar, marcar o lote como barrado e sair
sem inserir nada. Cuidado: um `RAISE EXCEPTION` desfaz tudo o que a função fez, inclusive o
`UPDATE` do status.
