**Dica 3: como resolver.** Diga as duas coisas ao Spark, nas `OPTIONS` da tabela:
`sep ';'` e `encoding 'ISO-8859-1'`. Fica assim:
`OPTIONS (path 's3a://parceiro/pedidos/', header 'true', sep ';', encoding 'ISO-8859-1')`.
Depois: `make spark-sql f=chamados/j2.sql` e `make conferir c=j2`.
