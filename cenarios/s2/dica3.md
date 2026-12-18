**Dica 3: como resolver.** Por exemplo: comece o arquivo com
`SET spark.sql.sources.partitionOverwriteMode = dynamic;` e deixe a carga da noite com um
`WHERE dt_venda BETWEEN` o primeiro e o último dia que você achou. No modo dinâmico, o
`INSERT OVERWRITE` troca só as partições que o `SELECT` devolve. Rode, e confira no
`DESCRIBE HISTORY` que a última versão tirou e pôs só 3 arquivos. Depois: `make conferir c=s2`.
