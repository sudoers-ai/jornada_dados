**Dica 1: onde olhar.** Calcule, dia a dia, o que a origem dá (pedidos, itens e valor de cada
`dt_venda` da `chamados.vendas_itens`) e compare com a `chamados.vendas_dia`: os três dias
aparecem sozinhos. Depois veja o `DESCRIBE HISTORY chamados.vendas_dia`: cada versão diz
quantos arquivos tirou e quantos pôs (`operationMetrics`). É assim que se vê o que foi regravado.
