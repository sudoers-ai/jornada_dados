**Dica 3: como resolver.** Faça o modelo incremental, com `merge`, como os outros do bronze. Duas
escolhas decidem se o total bate: o `unique_key` tem que identificar uma avaliação, e não um item de
pedido; e o filtro dentro do `{% if is_incremental() %}` tem que pegar também as avaliações editadas
(qual coluna muda quando alguém edita?). Rode `make dbt m=bronze` duas vezes, veja o
`DESCRIBE HISTORY` e confira com `make conferir c=p3`.
