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
| `modelo.sql` | (opcional) o modelo do dbt com defeito: o `abrir.sh` copia para `dbt_project/models/<camada>/chamados/` com `modelo_instala`, e o `desfazer.sh` o leva para `chamados/` com `modelo_guarda` |

Os três `.sh` rodam dentro do motor, `scripts/cenario.sh`, com as funções do
`scripts/comum.sh` (`oltp`, `olap`, `mc_`, `conector`…) e mais `precisa_no_ar`, `sql_dw`,
`spark_sql`, `spark_arquivo` e `spark_ocupado`. Os do dbt têm também `precisa_etapa4` (o dbt
instalado e as camadas no catálogo), `tabelas_spark`, `carga` (roda `scripts/dbt.sh`, o mesmo
comando das tarefas da DAG `dbt_run_dag`, e guarda a saída em `chamados/<c>.carga.log`) e
`dbt_status` (o status de um modelo na última execução). O estado do aluno fica em `.cenarios/`,
`chamados/` e `dbt_project/models/*/chamados/`, os três fora do git. Tudo é bash e
`docker exec`: nada precisa estar instalado na máquina do aluno além do Docker e do `make`.

## As regras

* **Nenhum atalho resolve.** Reiniciar os serviços (`make parar` e `make subir`) não fecha chamado.
* **Só vale com o chamado aberto:** sem o `make cenario`, o `make conferir c=` reprova.
* **Nos do Pleno, a conferência roda a carga** do jeito que a DAG roda, e provoca o defeito de novo
  (o `p2` apaga outro produto, o `p3` edita e cadastra avaliações). Refazer a trilha, apagar à mão
  ou um `--full-refresh` não fecham o chamado. A conferência não usa o Airflow.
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

## Os três do Pleno

Os três pedem a etapa 4 (o dbt e as camadas bronze, silver e gold).

| | Onde | O defeito |
|---|---|---|
| `p1` | dbt e a DAG | o modelo novo `gold.receita_por_categoria` lê a silver com `ref()`; a DAG roda a gold com `DBT_SCHEMA=gold`, e o `ref` procura `gold.fato_pedidos` |
| `p2` | dbt, bronze e silver | o `merge` incremental não apaga no lake o que foi apagado no cadastro; a conferência cadastra, carrega e apaga outro produto |
| `p3` | dbt, bronze | o modelo novo `bronze.avaliacoes` herda `materialized: table`; a conferência edita 15 avaliações, cadastra 40 e lê o `DESCRIBE HISTORY` |

Como o Airflow é opcional na trilha (etapa 5), a conferência do `p1` roda os comandos das três
tarefas da DAG, sem o Airflow. O Delta da trilha (3.2) não aceita subconsulta no `DELETE`; no
`p2`, o caminho é o `MERGE ... WHEN NOT MATCHED BY SOURCE`.

## Testar

```bash
make testar-cenarios            # abre, reprova, pede as 3 dicas e desfaz cada chamado
make testar-cenarios s=PASTA    # e roda PASTA/<c>.sh (a solução) e confere que passa
```

O teste guarda e devolve o estado do aluno. Sem as soluções, leva cerca de 9 minutos; com elas,
cerca de 16: as conferências do Pleno rodam a carga do dbt. Os do Pleno pedem a etapa 4 feita.
