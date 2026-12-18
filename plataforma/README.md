# 📐 Etapa 7 — Desenho final da plataforma

> ⬅️ [README principal](../README.md) · vem **depois** da etapa 6 (formatos).

Você subiu a plataforma inteira e levou o dado de ponta a ponta: do transacional
ao lake, com CDC, streaming, DW, transformação e orquestração. Nesta última
etapa você **vira o arquiteto**: desenha, por escrito, a plataforma que montou e
explica **por que** ela é assim.

Esta é uma **entrega avaliada pelo professor**. O `make conferir e=7` **não dá a
nota**: ele só confere que você entregou o documento e que ele tem todas as
partes pedidas. **Quem avalia o conteúdo é o professor.**

<!-- videos:inicio -->
## 🎬 Vídeos desta etapa

- [Data Mesh não é só uma moda](https://www.youtube.com/shorts/NBCD5AgqPBs) — corte rápido
- [Aula 17 -  Data Lake vs  DW vs Lake House](https://www.youtube.com/watch?v=fypYvwFgwNQ)
<!-- videos:fim -->

## O que entregar

Um documento, em `plataforma/desenho.md`, com o desenho da plataforma da Liga
Sudoers. Você pode (e deve) reaproveitar o que viu nas etapas 0 a 6.

Para começar, **copie o modelo** e preencha:

```bash
cp plataforma/desenho.modelo.md plataforma/desenho.md
```

Abra o `plataforma/desenho.md` no seu editor. O modelo já traz as seções; em cada
uma há um marcador `(preencha ...)` dizendo o que escrever. **Troque cada
marcador pelo seu texto.** Enquanto sobrar algum `(preencha ...)`, a conferência
reprova — é o sinal de que ainda falta preencher uma parte.

Quando terminar, envie o arquivo plataforma/desenho.md ao Cogno, no grupo da Liga. Ele confere e pede ao professor a validação do conteúdo.

## As partes pedidas

O documento precisa ter estas seções (são as que a conferência procura, e as que
o professor vai ler):

1. **Visão geral** — em poucas linhas, o que a plataforma faz e para quem.
2. **Arquitetura e camadas** — os serviços (PostgreSQL OLTP e DW, MinIO, Spark,
   Kafka, Debezium, dbt, Airflow) e as camadas do lake (raw → trusted → refined,
   ou bronze → silver → gold). Vale um diagrama em texto ou uma figura.
3. **Ingestão e CDC** — como o dado entra: carga histórica, streaming e o CDC
   (Debezium → Kafka → lake).
4. **Transformação** — como o dado evolui entre as camadas (o dbt e o Spark) e o
   que cada camada guarda.
5. **Orquestração** — o papel do Airflow e o que ele dispara.
6. **Decisões e trade-offs** — as escolhas que você defende: por que Parquet/Delta
   no lake (etapa 6), por que separar OLTP de DW, o que você faria diferente em
   produção.

> Linguagem simples e sua. Não é para copiar o README: é para mostrar que você
> **entendeu** a plataforma e sabe justificar as escolhas.

## ✅ Confira a etapa

Esta conferência olha o **documento**, não o ambiente — então não precisa de
nenhum serviço no ar. Na pasta do repositório:

```bash
make conferir e=7
```

```
Conferindo a etapa 7 - Desenho final da plataforma (plataforma/README.md)

  ✅ documento entregue: plataforma/desenho.md
  ✅ seção presente: Visão geral
  ✅ seção presente: Arquitetura e camadas
  ✅ seção presente: Ingestão e CDC
  ✅ seção presente: Transformação
  ✅ seção presente: Orquestração
  ✅ seção presente: Decisões e trade-offs
  ✅ sem marcadores (preencha ...) pendentes

✅ Etapa 7 conferida.
```

Passou? O documento está completo e no formato certo. **A nota é do professor**,
que vai ler o conteúdo de cada seção.

Saiu algum ❌? O texto entre parênteses diz o que falta: criar o arquivo, incluir
uma seção ou trocar um marcador `(preencha ...)` pelo seu texto.

# 👉 Continue nos [desafios/desafios.md](../desafios/desafios.md)
