**Dica 2: o que está errado.** Os modelos do bronze e da silver são incrementais, com `merge`:
a cada carga, trazem só as linhas com `updated_at` maior que o último carregado e fazem um
*upsert* (atualizam a linha que já existe ou inserem a nova). Uma linha apagada na origem não vem
na consulta, e o `merge` do dbt não apaga nada no destino. O defeito está nos dois modelos:
`models/bronze/produtos.sql` e `models/silver/dim_produtos.sql`.
