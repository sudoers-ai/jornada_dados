# Refaça só os três dias que vieram errados

**De:** Rafaela, da Controladoria

> O fechamento de janeiro não bate. A tabela de vendas por dia, a `chamados.vendas_dia`,
> mostra três dias seguidos com o valor muito acima do sistema de pedidos. O time da origem
> disse que a carga desses dias leu tudo em dobro e já corrigiu a origem, a
> `chamados.vendas_itens`, mas não soube dizer quais dias. Os outros dias já foram conferidos
> e publicados: os arquivos deles não podem ser regravados. E ainda pode chegar ajuste da
> origem nesses três dias até o fechamento.

**Está resolvido quando:** os três dias batem com a origem, nenhum outro dia é regravado, e o `chamados/s2.sql` refaz o período sempre que a origem mudar.

## O que você recebeu

* no catálogo do Spark, a origem `chamados.vendas_itens` (um item por linha) e a
  `chamados.vendas_dia` (Delta, particionada por `dt_venda`, uma linha por dia);
* o arquivo **`chamados/s2.sql`**, com a carga da noite, que refaz a tabela inteira. É nele
  que você trabalha: transforme-o no reprocessamento do período que veio errado.

## Como resolver

1. Descubra quais dias não batem com a origem (`docker exec -it spark spark-sql`).
2. Decida como refazer só esses dias numa tabela Delta, de um jeito que possa rodar de novo
   sem duplicar nada.
3. Rode: `make spark-sql f=chamados/s2.sql`
4. Confira: `make conferir c=s2`. A conferência lança um ajuste na origem, num dos três dias,
   e roda o seu `chamados/s2.sql` de novo.

Não altere a origem. Regravou outros dias sem querer? O Delta guarda o histórico: o
`DESCRIBE HISTORY chamados.vendas_dia` mostra cada versão, e o `RESTORE` (etapa 2) volta a tabela.
