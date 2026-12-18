**Dica 1: onde olhar.** Comece pelo erro, e não pelo painel. No `chamados/p1.log`, ache o
modelo que falhou e a tabela que ele não encontrou. Em que schema ele foi procurar essa tabela?
E em que schema ela está de verdade? (no `spark-sql`: `SHOW TABLES IN silver;` e `SHOW TABLES IN gold;`)
