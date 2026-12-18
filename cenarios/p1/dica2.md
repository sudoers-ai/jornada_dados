**Dica 2: o que está errado.** O problema está no `FROM` do modelo do Júlio, no `ref()`. O dbt
monta o nome da tabela com o schema do alvo, e aqui o schema vem da variável `DBT_SCHEMA`
(veja o `dbt_project/profiles.yml`). A DAG roda cada camada com o seu `DBT_SCHEMA`: na tarefa
`dbt_gold`, ele vale `gold`. O SQL que o dbt gerou fica no container spark, em
`/tmp/target/compiled/liga_sudoers_dbt/models/gold/chamados/receita_por_categoria.sql`.
