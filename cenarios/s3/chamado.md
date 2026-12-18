# O dado ruim chegou até a diretoria

**De:** Eduardo, da Diretoria Comercial

> Ontem o painel (`chamados.painel_vendas`) mostrou o dia 26 com um faturamento cem vezes
> maior, e eu levei esse número para a reunião do conselho. Disseram que o lote do parceiro
> veio errado e que a publicação não confere nada: o que chega vai direto para o painel.
> Tire o número errado do painel e garanta que lote ruim não passe mais. Mas os lotes bons
> não podem parar: o de hoje está esperando.

**Está resolvido quando:** o lote errado sai do painel, todo lote fora do contrato abaixo é barrado inteiro, e os lotes bons continuam sendo publicados.

## O contrato do lote (combinado com o parceiro)

Cada lote chega na `chamados.stg_vendas` com uma linha de controle na `chamados.lotes`
(quantos pedidos e o valor total). Um lote só vai para o painel se:

1. bate com o controle: o número de pedidos e o valor total;
2. não tem pedido repetido, nem dentro do lote nem já publicado;
3. todo pedido tem cliente (`id_pessoa`) e valor maior que zero;
4. todo pedido é do dia do lote.

Um lote é tudo ou nada: ou entra inteiro, ou nada dele entra (o parceiro reenvia o lote
corrigido). O lote barrado fica com `status = 'barrado'` na `chamados.lotes`, com o motivo.

## O que você recebeu

* no DW (`postgres_olap`): a `chamados.lotes` (o controle), a `chamados.stg_vendas` (a
  recepção), a `chamados.vendas` (o publicado) e a view `chamados.painel_vendas`;
* o arquivo **`chamados/s3.sql`**, com a função `chamados.publicar_lote(lote)`, que publica sem
  conferir nada. É nele que você trabalha.

## Como resolver

1. Investigue no DW (`docker exec -it postgres_olap psql -U sudoers -d liga_sudoers_dw`) o
   lote que levou o número errado ao painel e os que estão esperando.
2. Reescreva a `chamados.publicar_lote` com o contrato e rode: `make sql f=chamados/s3.sql`
3. Tire do painel o que não devia estar lá e passe os lotes que esperam pela função.
4. Confira: `make conferir c=s3`. A conferência manda lotes de teste, bons e ruins, e chama a
   sua função para cada um.

Não altere a recepção nem o controle do parceiro: o lote ruim é barrado, e não consertado.

<!-- videos:inicio -->
## 💡 Dica de apoio (grátis)

Esta dica é grátis: o material explica o conceito por trás do chamado, não a resposta.

- [Contrato de Dados  Evite Problemas e Colabore Melhor](https://www.youtube.com/shorts/34VocKcma38) — corte rápido
<!-- videos:fim -->
