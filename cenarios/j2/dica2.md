**Dica 2: o que está errado.** São duas coisas. O arquivo usa `;` entre as colunas, e o
Spark lê CSV com `,` por padrão. E o parceiro gera o arquivo em **Latin-1** (ISO-8859-1),
o padrão de muitos sistemas antigos no Brasil; o Spark lê em UTF-8 e quebra os acentos.
