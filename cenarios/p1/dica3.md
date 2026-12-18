**Dica 3: como resolver.** O Júlio testou num terminal em que o `DBT_SCHEMA=silver` tinha ficado
da etapa 4: por isso funcionou para ele. Os modelos da trilha que leem outra camada não usam
`ref()`: veja como o `models/gold/itens_by_person.sql` lê a silver, e o que está declarado em
`models/sources.yml`. Faça o modelo do Júlio ler a silver do mesmo jeito, rode `make dbt m=gold`
e confira com `make conferir c=p1`.
