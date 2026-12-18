**Dica 3: como resolver.** O Delta não aceita subconsulta no `DELETE` (o `DELETE ... WHERE id NOT IN
(SELECT ...)` dá erro), mas aceita no `MERGE`, que tem a cláusula `WHEN NOT MATCHED BY SOURCE THEN
DELETE`: ela apaga do destino o que não existe mais na origem. No dbt, um `post_hook` no `config()`
roda um comando depois da carga do modelo, e `{{ this }}` é a própria tabela. Faça isso nos dois
modelos: no bronze, a origem é a `oltp.produtos`; na silver, é a bronze. Para uma tabela pequena
como esta, refazer tudo a cada carga também resolve; pense no que muda quando ela tiver milhões de linhas.
