**Dica 2: o que está errado.** O modelo do Júlio não tem `config()`: ele herda o
`+materialized: table` que o `dbt_project.yml` dá ao bronze, e uma tabela é refeita inteira a cada
`dbt run`. Os outros modelos do bronze são incrementais. Antes de copiar um deles, pense no que muda
na origem: entram avaliações novas, inclusive de itens que já tinham avaliação, e o cliente edita a
nota de avaliações antigas.
