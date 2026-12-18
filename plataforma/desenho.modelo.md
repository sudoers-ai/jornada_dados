# Desenho da plataforma — Liga Sudoers

> Modelo de entrega da etapa 7. Copie este arquivo para `plataforma/desenho.md`
> e troque cada `(preencha ...)` pelo seu texto. A conferência (`make conferir e=7`)
> checa que todas as seções existem e que nenhum `(preencha ...)` ficou para trás.
> A nota é do professor.

**Autor:** (preencha seu nome)
**Data:** (preencha a data)

## 1. Visão geral

(preencha: em poucas linhas, o que a plataforma faz e para quem)

## 2. Arquitetura e camadas

(preencha: os serviços — PostgreSQL OLTP e DW, MinIO, Spark, Kafka, Debezium,
dbt, Airflow — e as camadas do lake, raw → trusted → refined. Pode desenhar um
diagrama em texto ou descrever o caminho do dado de ponta a ponta)

## 3. Ingestão e CDC

(preencha: como o dado entra na plataforma — carga histórica, streaming e o CDC
com Debezium → Kafka → lake)

## 4. Transformação

(preencha: como o dado evolui entre as camadas, o papel do dbt e do Spark, e o
que cada camada guarda)

## 5. Orquestração

(preencha: o papel do Airflow e o que ele dispara)

## 6. Decisões e trade-offs

(preencha: as escolhas que você defende — por que Parquet/Delta no lake, por que
separar OLTP de DW, o que faria diferente em produção)
