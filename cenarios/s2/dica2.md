**Dica 2: o que está errado.** A carga da noite usa `INSERT OVERWRITE`, que troca a tabela
inteira: todos os dias são regravados. E um `INSERT OVERWRITE` com `WHERE` só no período é
pior: os outros dias somem. Numa tabela Delta particionada há jeitos de trocar só um pedaço:
apagar e inserir só o período, um `MERGE` só com os dias do período, ou o `INSERT OVERWRITE` no
modo de partição dinâmica. Qualquer um serve, desde que só os arquivos do período mudem e que
rodar duas vezes dê o mesmo resultado.
