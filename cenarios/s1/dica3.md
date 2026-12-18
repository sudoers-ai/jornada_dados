**Dica 3: como resolver.** Numere os eventos de cada cliente do mais novo para o mais antigo,
com `row_number() OVER (PARTITION BY ... ORDER BY source.lsn DESC)`, e o `id` vindo do `after`
ou do `before` (`coalesce`). Fique só com o primeiro de cada cliente, e só se ele não for uma
exclusão. A ordem importa: primeiro escolha o último evento, depois tire as exclusões. Mantenha
o `MSCK REPAIR TABLE` no começo do arquivo: os eventos de amanhã chegam numa pasta nova.
Depois: `make spark-sql f=chamados/s1.sql` e `make conferir c=s1`.
