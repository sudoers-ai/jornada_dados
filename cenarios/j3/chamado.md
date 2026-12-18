# Quantos pedidos vieram de fora da nossa área?

**De:** Teresa, diretora de Operações

> Atendemos SP, MG e RJ, mas estão chegando pedidos de longe, e o frete come a
> margem. Pedi um painel de pedidos por estado, a view `chamados.pedidos_por_uf`,
> e ela mostra tudo como `??`. A equipe de mapas mandou a tabela
> `chamados.regiao_geohash`, que diz o estado de cada região do geohash.
> Quantos pedidos vieram de fora da nossa área?

**Está resolvido quando:** a view tem uma linha por estado, com o número de pedidos certo, e nenhum pedido fica sem estado ou some da conta.

## O que você recebeu

* a tabela `chamados.regiao_geohash`, da equipe de mapas, e a view `chamados.pedidos_por_uf`, no DW (`postgres_olap`);
* o arquivo **`chamados/j3.sql`**, que cria a view. É nele que você trabalha.

## Como resolver

1. Veja o problema no DW (`docker exec -it postgres_olap psql -U sudoers -d liga_sudoers_dw`):
   `SELECT * FROM chamados.pedidos_por_uf;` e `SELECT * FROM chamados.regiao_geohash;`
2. Corrija o `chamados/j3.sql` e salve.
3. Recrie a view: `make sql f=chamados/j3.sql`
4. Confira: `make conferir c=j3`

Não mexa na tabela da equipe de mapas nem na `fato_pedidos`: o problema está na consulta.

<!-- videos:inicio -->
## 💡 Dica de apoio (grátis)

Esta dica é grátis: o material explica o conceito por trás do chamado, não a resposta.

- [Modelagem Dimensional  Contexto e Evolução dos Dados](https://www.youtube.com/shorts/Pa35qsl8qfw) — corte rápido
<!-- videos:fim -->
