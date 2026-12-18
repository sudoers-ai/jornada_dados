# O dbt refaz tudo toda noite

**De:** Rafael, da Plataforma de Dados

> Desde que o Júlio colocou as avaliações dos clientes no lake, a tarefa `dbt_bronze` da
> DAG só cresce. Olhei o histórico da `bronze.avaliacoes`: toda noite ela é reescrita
> inteira, com todas as avaliações desde sempre, e por dia chegam só algumas dezenas de
> avaliações novas ou editadas (o app deixa o cliente mudar a nota e avaliar de novo).
> Hoje são 27 mil; no fim do ano serão milhões. A carga pode trazer só o que mudou?

**Está resolvido quando:** a carga do bronze, como a DAG roda, processa só as avaliações novas e as editadas, e a `bronze.avaliacoes` continua igual ao cadastro: o mesmo total, uma linha por avaliação, com a nota de hoje.

## O que você recebeu

* a tabela `avaliacoes` no cadastro (`postgres_oltp`), a `oltp.avaliacoes` no catálogo do Spark e a `bronze.avaliacoes` no lake;
* o modelo do Júlio, **`dbt_project/models/bronze/chamados/avaliacoes.sql`**. É nele que você trabalha.

## Como resolver

1. Veja o histórico da tabela (`docker exec -it spark spark-sql`): `DESCRIBE HISTORY bronze.avaliacoes;`. Saia com `exit;` antes de rodar a carga.
2. Corrija o modelo e rode a carga do bronze duas vezes: `make dbt m=bronze`. Olhe o histórico de novo.
3. Confira: `make conferir c=p3`. A conferência edita e cadastra avaliações no cadastro, roda a carga do bronze e lê o histórico da tabela.

Não mude a DAG nem os outros modelos do bronze: eles carregam bem as outras tabelas.
