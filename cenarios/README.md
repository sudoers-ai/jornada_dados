# 🚨 Os chamados do dia a dia: como são feitos

> ⬅️ [README principal](../README.md)

Para quem mantém o repositório. O aluno usa só os comandos do README.

## Um chamado é uma pasta

| Arquivo | O que é |
|---|---|
| `chamado.md` | o pedido: `# Título`, `**De:** quem pediu`, o que é "resolvido" e o passo a passo |
| `dica1.md` a `dica3.md` | onde olhar, o que está errado, como resolver |
| `abrir.sh` | cria o problema; chama `recusa "…"` quando falta um pré-requisito |
| `desfazer.sh` | desfaz o que o `abrir.sh` fez (o `make cenario c=0` usa) |
| `conferir.sh` | chama `passou "…"` e `falhou "…"` para cada coisa que precisa estar certa |
| `consulta.sql` | (opcional) a consulta com defeito: o `make cenario` copia para `chamados/<c>.sql` |

Os três `.sh` rodam dentro do motor, `scripts/cenario.sh`, com as funções do
`scripts/comum.sh` (`oltp`, `olap`, `mc_`, `conector`…) e mais `precisa_no_ar`, `sql_dw`,
`spark_sql`, `spark_arquivo` e `spark_ocupado`. O estado do aluno fica em `.cenarios/` e
`chamados/`, os dois fora do git. Tudo é bash e `docker exec`: nada precisa estar instalado
na máquina do aluno além do Docker e do `make`.

## As regras

* **Nenhum atalho resolve.** Reiniciar os serviços (`make parar` e `make subir`) não fecha chamado.
* **Só vale com o chamado aberto:** sem o `make cenario`, o `make conferir c=` reprova.
* **A última linha diz o que falta**, em português: é ela que a Jornada mostra.
* **O repositório não sabe de moedas.** O relógio, o preço das dicas e as moedas são da Jornada.
* **Sem solução aqui:** o repositório é público. As soluções ficam num lugar privado.

## Os três do Júnior

| | Onde | O defeito |
|---|---|---|
| `j1` | Debezium e Kafka (pede a etapa 3) | o conector `postgres-connector-pessoas` pausado; a cliente nova fica no slot |
| `j2` | MinIO e Spark | o CSV do parceiro vem em Latin-1 e separado por `;` |
| `j3` | DW (`postgres_olap`) | a view junta pelo geohash inteiro; a tabela de regiões usa as 3 primeiras letras |

O Kafka Connect testa a conexão antes de aceitar uma configuração nova: um conector com a
senha errada nem chega a ser gravado. Por isso o `j1` usa a pausa.

## Testar

```bash
make testar-cenarios            # abre, reprova, pede as 3 dicas e desfaz cada chamado
make testar-cenarios s=PASTA    # e roda PASTA/<c>.sh (a solução) e confere que passa
```

O teste guarda e devolve o estado do aluno. Ele leva cerca de 1 minuto e meio, por causa do Spark.
