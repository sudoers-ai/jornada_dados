# O mesmo cliente aparece com dois telefones

**De:** Patrícia, do Atendimento

> A equipe liga para os clientes pela tabela `chamados.contatos`, no Spark. Ela mostra o
> mesmo cliente com dois, às vezes três telefones, e ninguém sabe qual é o certo. E quem
> pediu para sair do cadastro continua lá. O cadastro vem do CRM pelo mesmo caminho da
> etapa 3 (Debezium, Kafka e o conector do MinIO) e cai em `s3a://raw/topics/crm.public.contatos/`.
> Na semana passada o conector deu problema, e o Júlio copiou de novo um arquivo que achou
> que tinha sumido. Preciso de uma linha por cliente, com o dado mais recente, todo dia.

**Está resolvido quando:** a `chamados.contatos` tem uma linha por cliente que está no cadastro, com o nome e o telefone da última alteração, e continua certa quando chegam eventos novos.

## O que você recebeu

* os eventos de CDC do CRM em `s3a://raw/topics/crm.public.contatos/` e a tabela
  `chamados.contatos_cdc`, que lê esses eventos (como a `raw.pessoas_cdc` da etapa 3);
* o arquivo **`chamados/s1.sql`**, que cria a `chamados.contatos`. É nele que você trabalha.

## Como resolver

1. Investigue no `spark-sql` (`docker exec -it spark spark-sql`) um cliente com mais de um
   telefone: todos os eventos dele, e o que cada campo do evento diz.
2. Decida como saber qual evento é o último e o que fazer com quem saiu do cadastro.
3. Corrija o `chamados/s1.sql` e rode: `make spark-sql f=chamados/s1.sql`
4. Confira: `make conferir c=s1`. A conferência grava eventos novos no raw e roda o seu
   `chamados/s1.sql` de novo: ele precisa servir para todo dia.

A `chamados.contatos` precisa ter as colunas `id`, `nome` e `telefone`. Não apague nem altere
os arquivos do raw: eles são o histórico.
