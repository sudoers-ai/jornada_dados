# O arquivo do parceiro entrou todo torto

**De:** Renata, de Parcerias

> O parceiro mandou os pedidos de janeiro, e o arquivo já está no MinIO, em
> `s3a://parceiro/pedidos/`. Montei a tabela `chamados.pedidos_parceiro` no Spark,
> mas ela saiu com uma coluna só, e os nomes com acento viraram pontos de
> interrogação. O arquivo tem 120 pedidos. Preciso dele certinho para o fechamento.

**Está resolvido quando:** a tabela tem as colunas do arquivo, as 120 linhas, os acentos certos e o valor total bate.

## O que você recebeu

* o arquivo do parceiro, no bucket `parceiro` do MinIO;
* o arquivo **`chamados/j2.sql`**, que cria a tabela no catálogo do Spark. É nele que você trabalha.

## Como resolver

1. Veja o problema no `spark-sql` (`docker exec -it spark spark-sql`):
   `SELECT * FROM chamados.pedidos_parceiro LIMIT 5;` (saia com `exit;`)
2. Corrija o `chamados/j2.sql` e salve.
3. Recrie a tabela: `make spark-sql f=chamados/j2.sql`
4. Confira: `make conferir c=j2`

Não mude o arquivo do parceiro: ele vem assim todo mês.

<!-- videos:inicio -->
## 💡 Dica de apoio (grátis)

Esta dica é grátis: o material explica o conceito por trás do chamado, não a resposta.

- [Contrato de Dados  Evite Problemas e Colabore Melhor](https://www.youtube.com/shorts/34VocKcma38) — corte rápido
<!-- videos:fim -->
