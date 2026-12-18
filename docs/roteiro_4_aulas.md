# 🧭 Roteiro em 4 aulas — para quem está começando

> ⬅️ [README principal](../README.md)

Este repositório tem muita coisa, e quem chega agora pode se perder no "por onde
começo?". Este guia **não é uma etapa nova** e não tem conferência: é um mapa de
como as aulas percorrem a trilha que já existe. Em **4 aulas**, você sai do zero
e chega ao desenho final da plataforma, sempre fechando cada bloco com o
`make conferir e=N`.

> Antes da aula 1, instale o ambiente pelo passo a passo do seu sistema:
> [Windows (WSL2)](./windows.md) ou [Linux](./linux.md). No Windows, tudo roda no
> **terminal do Ubuntu (WSL2)**. Em cada sessão, comece com `make status` ("onde
> parei?") e, ao fim de cada etapa, rode o `make conferir` dela.

## Aula 1 — Subir a plataforma e dar os primeiros passos

**Objetivo:** ter a stack inteira no ar e entender o data lake "do jeito antigo".

1. Confira a máquina (`make verificar`) e suba tudo (`docker compose up --build`).
2. Abra a UI do MinIO (`http://localhost:9000`) e crie os buckets `raw`,
   `trusted` e `refined` (seção **Modo Terminal — MinIO** do README).
3. Confira a base histórica, que já vem carregada: `make conferir e=0`.
4. Faça o **Modo old school** ([quickstart](../quickstart/README.md)): mova um CSV
   para o lake e leia com o Spark-SQL.

**Como saber que deu certo:** `make conferir e=0` e `make conferir e=1` sem ❌.

## Aula 2 — O data lake em camadas e o Delta Lake

**Objetivo:** levar o dado por **raw → trusted → refined** e conhecer o Delta.

1. Siga o [delta_lake](../delta_lake/README.md): federe as tabelas do DW, grave a
   zona raw, promova para trusted (Parquet) e refined.
2. Crie as tabelas **Delta** e experimente UPDATE, DELETE e *time travel*.

**Como saber que deu certo:** `make conferir e=2` sem ❌.

## Aula 3 — Dado em movimento e transformação

**Objetivo:** capturar mudanças (CDC), transformar com dbt e orquestrar.

1. **CDC e streaming** ([debezium](../debezium/README.md)): publique as mudanças
   do PostgreSQL no Kafka e grave os eventos no lake. (`make conferir e=3`)
2. **dbt** ([dbt_project](../dbt_project/README.md)): monte as camadas
   **bronze → silver → gold** em Delta. (`make conferir e=4`)
3. **Airflow** ([airflow_dags](../airflow_dags/README.md)): orquestre o dbt numa
   DAG. (`make conferir e=5`)

**Como saber que deu certo:** `make conferir e=3`, `e=4` e `e=5` sem ❌.

## Aula 4 — Formatos, desenho e fechamento

**Objetivo:** entender por que o lake usa Parquet e desenhar a plataforma.

1. **Formatos de arquivo** ([formatos](../formatos/README.md)): grave os mesmos
   dados em CSV, JSON e Parquet e compare tamanho e leitura. **Conta para a
   nota.** (`make conferir e=6`)
2. **Desenho da plataforma** ([plataforma](../plataforma/README.md)): envie ao Cogno o
   documento com o desenho que você montou. Ele pede ao professor a validação
   do conteúdo.
   (`make conferir e=7` confere o formato)
3. Quer praticar mais? Vão os [chamados do dia a dia](../README.md#-chamados-do-dia-a-dia)
   e os [desafios](../desafios/desafios.md).

**Como saber que deu certo:** `make conferir e=6` sem ❌ e `make conferir e=7`
sem ❌ (com o seu `plataforma/desenho.md` preenchido).

---

> Resumo em uma linha: **aula 1** sobe e lê o lake; **aula 2** monta as camadas e
> o Delta; **aula 3** põe o dado em movimento (CDC, dbt, Airflow); **aula 4**
> compara formatos e fecha com o desenho da plataforma.
