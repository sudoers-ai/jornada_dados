# A carga da madrugada falhou

**De:** Rafaela, da Controladoria

> O painel de receita por categoria, que o Júlio entregou antes de sair de férias, não
> mostra nada. O Airflow mandou e-mail: a carga da madrugada, a DAG `dbt_run_dag`,
> falhou. O Júlio jura que testou o modelo novo antes de sair, e que funcionou. Desde
> então ninguém mexeu em nada. Preciso do painel para o fechamento de sexta.

**Está resolvido quando:** a carga roda inteira, como a DAG roda (bronze, silver e gold), sem erro; a tabela `gold.receita_por_categoria` existe e bate com a silver; e nenhuma tabela da silver foi copiada para a gold.

## O que você recebeu

* o modelo novo do Júlio, **`dbt_project/models/gold/chamados/receita_por_categoria.sql`**. É nele que você trabalha;
* o log da tarefa `dbt_gold` desta madrugada, em `chamados/p1.log`.

## Como resolver

1. Leia o log da madrugada. Quem fez a etapa 5 vê a mesma falha na DAG, no Airflow.
2. Rode a carga do jeito que a DAG roda: `make dbt` (as três camadas) ou `make dbt m=gold` (só a gold).
3. Descubra por que o modelo funcionou para o Júlio e falha na carga. Corrija o modelo.
4. Confira: `make conferir c=p1`. Ela roda a carga inteira, como a DAG: leva uns 2 minutos.

Não apague o modelo nem mude a DAG: o painel precisa da tabela, e a DAG carrega bem as outras.
