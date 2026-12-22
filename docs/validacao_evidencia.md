# 🔎 Guia de Validação por Evidências

> Regra de ouro: **cada etapa deve deixar um rastro verificável**. Aqui vão evidências simples e objetivas para “dar check”.

## Conferência automática

Boa parte das evidências abaixo é conferida por dois atalhos, que só leem o
ambiente (nada é alterado):

```bash
make status          # os serviços e um resumo de cada etapa
make conferir e=3    # uma etapa, item por item (0 a 5)
```

| Evidência deste guia | Conferida em |
|---|---|
| 1, 2, 3 e 5 (serviços, MinIO, buckets, dados históricos) | `make conferir e=0` |
| 6 (CDC funcionando) | `make conferir e=3` |
| 8 (DBT aplicou modelos) | `make conferir e=4` |
| 9 (Spark leu e escreveu) | `make conferir e=1` e `e=2` |
| orquestração no Airflow | `make conferir e=5` |

O `make conferir` olha se o rastro **existe** (o arquivo, a tabela, o
conector rodando). As evidências 7 e 10 (streaming e pedidos fora do
padrão) dependem do que você gerou e analisou: essas continuam sendo
conferidas por você, com os passos abaixo.

## 1) Serviços no ar

* **Comando:** `docker compose ps`
* **Evidência:** todos os 7 serviços como `Up`.
* **Dica:** se algo reinicia, rode `docker compose logs -f <serviço>`.

## 2) MinIO acessível

* **URL:** `http://localhost:9000`
* **Login:** `sudoers123 / sudoers1234`
* **Evidência:** UI abre, buckets visíveis.

## 3) Buckets criados

* **Comandos (no container MinIO):**
  `mc mb local/raw`, `mc mb local/trusted`, `mc mb local/refined`
* **Evidência:** `mc ls local/` lista os três buckets.

## 4) AWS CLI (opcional)

* **Comando:**
  `aws s3 ls --endpoint-url http://localhost:9000 --profile minio`
* **Evidência:** aparece `raw`, `trusted`, `refined`.
* **Dica:** se não listar, revise `--endpoint-url` e o **profile**.

## 5) Dados históricos carregados

* **Comando:** `make conferir e=0`
* **Evidência:** ✅ no transacional (`5000 pedidos carregados`, antes de rodar o streaming) e no DW (linhas na `fato_pedidos`).
* **Dica:** a carga acontece só na **primeira** subida, quando os volumes ainda não existem.

## 6) CDC funcionando

* **Evidência A:** Debezium logs sem erro (ex.: conector Postgres registrado).
* **Evidência B:** Mensagens chegando no Kafka (tópicos criados/atualizados).
* **Dica:** mudanças no Postgres transacional devem refletir em eventos no Kafka.

## 7) Streaming ativo

* **Evidência:** ao rodar `airflow_dags/liga_sudoers_streaming.py`, novos objetos/linhas surgem (veja `raw` e depois `trusted/refined` quando o pipeline roda).

## 8) DBT aplicou modelos

* **Evidência A:** a saída do `dbt run` termina com “Completed successfully” (o log fica dentro do container `spark`, em `/tmp/dbt_logs/`).
* **Evidência B:** objetos/tabelas materializadas conforme `models/`.
* **Dica:** conferência cruzada: o que DBT promete em `models/` deve existir no destino.

## 9) Spark leu e escreveu

* **Evidência:** contagem de linhas esperada e schema correto nos datasets de saída (refined/Delta).
* **Dica:** valide uma **amostra** e um **count**; não confie só no “job succeeded”.

## 10) Pedidos fora do padrão (a fraude simulada)

Nenhuma tabela marca a fraude: a evidência é a sua consulta e o que ela devolve.

* **Geohash:** pedidos fora de **SP/MG/RJ** (os três primeiros caracteres não são `6gy`, `7h2` nem `75c`).
* **Device drift:** pedidos num device diferente do mais usado pelo cliente.
* **Proporção na base que veio carregada** (`id_pedido` até 5000; filtre antes de achar o device mais usado): pela localização, **0,9%**; pelo device, **3,5%**; um ou outro, **4,4%**. Compare o seu número com o da regra que você usou.
* **Proporção no streaming** (`id_pedido` acima de 5000): o gerador sorteia 5%, metade device e metade localização. Pela localização você acha perto de **2,5%** (com poucos pedidos, varia bastante). A regra de device não serve ali: o streaming grava `Samsung` e `Iphone`, nomes que a base não usa, e quase todo pedido novo de cliente da base sai como diferente.
