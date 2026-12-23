# 🚨 Os chamados do dia a dia: como são feitos

> ⬅️ [README principal](../README.md)

Para quem mantém o repositório. O aluno usa só os comandos do README.

## Um chamado é uma pasta

| Arquivo | O que é |
|---|---|
| `chamado.md` | o pedido: `# Título`, `**De:** quem pediu`, o que é "resolvido" e o passo a passo |
| `dica1.md` a `dica3.md` | onde olhar, o que está errado, como resolver |
| `abrir.sh` | cria o problema; chama `recusa "…"` quando falta um pré-requisito |
| `desfazer.sh` | desfaz o que o `abrir.sh` fez (o `make cenario c=0` usa). A linha `# usa:` lista todos os serviços de que ele precisa: com algum parado, o `c=0` recusa antes de mexer em qualquer coisa; com algum de pé sem responder (ou um `spark-sql` aberto), o chamado que o usa não é tocado. Cada passo é feito com `pg_desfaz`, `spark_apaga`, `minio_apaga` ou `retoma_conector`, que **conferem** o resultado; o que não se confirmar mantém o chamado aberto e manda repetir. Pedido nunca é apagado: no `j1` e no `p2`, a cliente ou o produto que já tem venda fica (o `c=0` avisa e fecha). Objeto do aluno que usa o que seria apagado (view, chave) recusa o passo do banco, e a mensagem diz qual é e o comando para tirá-lo, sem `CASCADE`. Pode rodar de novo sem estrago |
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
* **O repositório não sabe de tokens de conhecimento.** O relógio, o preço das dicas e os tokens de conhecimento são da Jornada.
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
tarefas da DAG, sem o Airflow. No `p2`, o produto do chamado ou de teste que ainda está no
cadastro (o streaming vendeu, e ele não pode ser apagado) não conta como apagado. O Delta da trilha (3.2) não aceita subconsulta no `DELETE`: no
`p2`, veja a dica 3.

## Os três do Sênior

| | Onde | O defeito |
|---|---|---|
| `s1` | Spark e MinIO | os eventos de CDC do CRM (`raw/topics/crm.public.contatos`) vêm repetidos e fora de ordem: um arquivo regravado pelo conector, outro copiado à mão para a pasta de outro dia, servidores que gravam o `atualizado_em` em fusos diferentes e exclusões. A view junta tudo com `DISTINCT` |
| `s2` | Spark e Delta (lê o DW na abertura) | três dias seguidos da `vendas_dia` em dobro (sorteados ao abrir); a carga da noite (`INSERT OVERWRITE`) regrava a tabela inteira |
| `s3` | DW (`postgres_olap`) | a `publicar_lote` não confere nada: o lote do dia 26 em centavos foi publicado, e o do dia 24 reenviado está esperando |

A conferência do Sênior não confia no estado: ela põe o trabalho à prova.

* `s1`: grava eventos novos na pasta de hoje (um cliente troca de telefone duas vezes, com o
  arquivo e o `atualizado_em` enganando; um entra; outro sai), roda o `chamados/s1.sql` de novo
  e compara com o certo, calculado direto dos arquivos pelo `source.lsn`. Confere também que os
  arquivos do raw não mudaram.
* `s2`: lança um item novo na origem, num dos três dias, roda o `chamados/s2.sql` de novo e
  compara cada dia com a origem. Os arquivos de cada partição fora do período (`input_file_name()`)
  precisam ser os mesmos da abertura: refazer tudo não passa, e o `RESTORE` desfaz o engano.
* `s3`: confere o lote do dia 26, os dois que esperavam e os lotes bons, e manda 9 lotes de
  teste (`teste.sql`: 2 bons e 7 ruins, um por regra do contrato) para a função do aluno. No fim,
  apaga os lotes de teste.

Os três pedem só a etapa 0 (os buckets `raw`, `trusted` e `refined`) e somam cerca de 3 minutos
ao `make testar-cenarios`.

## Testar

```bash
make testar-cenarios            # abre, reprova, pede as 3 dicas e desfaz cada chamado
make testar-cenarios s=PASTA    # e roda PASTA/<c>.sh (a solução) e confere que passa
```

O teste guarda e devolve o estado do aluno, mas esvazia `chamados/` e `.cenarios/` enquanto roda e faz
DROP e DELETE nos bancos; por isso só roda com `SIM=1` (no GitHub, o `CI=true` já basta). Uma pasta
`s=PASTA` que não existe para o teste com erro. Sem as soluções, leva cerca de 9 minutos; com elas,
cerca de 16: as conferências do Pleno rodam a carga do dbt. Os do Pleno pedem a etapa 4 feita.
