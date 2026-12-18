# O produto saiu do site e continua no lake

**De:** Bruno, do E-commerce

> Ontem tiramos do site o **Liquidificador Turbo Liga 900W**: o fornecedor recolheu o lote,
> e o produto foi apagado do cadastro. Hoje cedo ele ainda estava no catálogo do lake, a
> `silver.dim_produtos`, e o time de recomendação continua oferecendo o liquidificador. A
> carga da madrugada rodou sem erro. Dá para tirar? E, principalmente: da próxima vez que
> um produto sair do site, ele vai sair do lake sozinho?

**Está resolvido quando:** um produto apagado do cadastro sai da `bronze.produtos` e da `silver.dim_produtos` na carga seguinte, sem ninguém mexer à mão, e todos os outros produtos continuam lá.

## Como resolver

1. Procure o liquidificador no cadastro (`postgres_oltp`) e no lake (`docker exec -it spark spark-sql`). Saia do `spark-sql` com `exit;` antes de rodar a carga.
2. Rode a carga como a DAG roda: `make dbt m="bronze silver"`. Ele sai?
3. Descubra por que a carga não leva a exclusão, e corrija os modelos do dbt.
4. Confira: `make conferir c=p2`. A conferência cadastra um produto de teste, roda a carga, apaga o produto e roda a carga de novo: leva uns 3 minutos.

Apagar o liquidificador do lake à mão não fecha o chamado: a conferência apaga outro produto e espera que a carga o tire.
