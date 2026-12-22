# 🚀 Jornada Engenharia de Dados — Mapa do Engenheiro de Dados

> 🗺️ **Na Jornada, este curso é «O painel que parou».** Você leva o dado da origem até o painel e faz a informação chegar todo dia, sem furos.
> Veja onde ele fica no [Mapa da Jornada](https://sudoers-ai.github.io/#/mapa/jornada_dados) e [como a Jornada funciona](https://sudoers-ai.github.io/#/como).

![Desafio Engenheiro de Dados](Desafio%20-%20Jornada%20Engenharia%20de%20Dados.png "Desafio Engenheiro de Dados")

Bem-vindo ao **Mapa do Engenheiro de Dados**: um programa 100% prático que simula cenários reais do mercado. Aqui você vai subir uma **arquitetura moderna** (transacional, CDC, streaming, DW e lake) e executar **pipelines ponta a ponta**, do **OLTP** ao **Delta Lake**, com orquestração e transformação.

Ao final, você terá:

* Uma stack completa rodando em containers;
* Dados históricos + streaming chegando continuamente;
* Camadas **raw → trusted → refined** no MinIO (S3 compatible);
* DW dimensional para analytics + base para treinar um modelo antifraude.

---

## 🧩 O que você vai construir

### Liga Sudoers — Arquitetura de Big Data

Este repositório demonstra o fluxo tradicional **OLTP → CDC → ETL/ELT → DW → Data Lake (Delta)** com orquestração e streaming:

* PostgreSQL (3FN) — base transacional
* PostgreSQL (Star Schema) — DW dimensional
* Debezium — CDC (captura de alterações)
* Kafka (modo KRaft, sem Zookeeper) — fila/stream
* Airflow — orquestração de pipelines
* DBT — transformação de dados
* Spark — processamento distribuído
* MinIO — armazenamento de dados em camadas (raw/trusted/refined)

**Geradores de dados (Python):**

* `airflow_dags/liga_sudoers_streaming.py` — cria streaming (data atual), com novos clientes/pedidos; o gerador sorteia **5%** dos pedidos para fraude (metade troca o aparelho, metade a localização). Roda em laço contínuo.
* **Carga histórica** (datas retroativas) — **já vem pronta**: na primeira subida, o `make subir` carrega, do momento da Liga, o transacional com **5.000 pedidos** e o DW correspondente. Não é preciso rodar nada. Nesses pedidos, a regra de localização (geohash fora de SP/MG/RJ) acha **0,9%**, a de aparelho (diferente do mais usado pelo cliente) **3,5%**, e um ou outro **4,4%**. O gerador marcou **4,7%** como fraude: esse rótulo conta também contas que dividem o mesmo aparelho, e não vem neste banco.

## 📺 Recursos complementares

O curso [do Transacional ao Big Data](https://www.youtube.com/watch?v=ynrL9EMXX5A&list=PLD3-a_5KsN3kBwoeBT78q1ZyARwtwhjwT) acompanha a Jornada inteira em vídeo. O Mapa 02 e o fechamento usam este repositório; a introdução e o Mapa 01 (transacional, dimensional, Apache Hop e dashboards) usam o [`liga_sudoers`](https://github.com/sudoers-ai/liga_sudoers).

<!-- videos:inicio apoio -->
## 🎬 Cortes de apoio

Cortes rápidos sobre engenharia de dados, do armazenamento ao tempo real.

**O trabalho do engenheiro de dados**

- [O que REALMENTE fazem os Engenheiros de Dados](https://www.youtube.com/shorts/YoMq30qhiK8)
- [Engenharia de Dados  Seu Guia Essencial e Diário](https://www.youtube.com/shorts/4WPYA2O6S5M)
- [Não confunda Data Science com Data Engineering](https://www.youtube.com/shorts/Vi6kzSpgGiU)

**Do transacional ao Big Data**

- [Revolucionando o mundo dos bancos de dados A evolução do modelo relacional](https://www.youtube.com/shorts/fdaLBW1Mcv8)
- [A evolução dos dados  da operação à informação e a era do Big Data](https://www.youtube.com/shorts/2jGeOC6k08I)
- [Modelagem Dimensional  Contexto e Evolução dos Dados](https://www.youtube.com/shorts/Pa35qsl8qfw)
- [A Jornada do Engenheiro de Dados Desvendando a História dos Dados](https://www.youtube.com/shorts/i3xo8Evhtjc)

**Armazenamento e processamento distribuído**

- [Engenharia de Dados  Domine o Armazenamento Distribuído!](https://www.youtube.com/shorts/Mih933R15Qc)
- [Como Spark Processa Dados  Particionamento é Essencial!](https://www.youtube.com/shorts/0MiaV2wY-gg)
- [Grandes Dados  O Gargalo da Sua Máquina Explicado](https://www.youtube.com/shorts/fvLcETEyRyE)
- [Processamento Distribuído  A Nova Locomotiva da Humanidade](https://www.youtube.com/shorts/o0Tqy5DgRT0)

**ETL, ELT e formatos de dado**

- [ETL ou ELT? A escolha certa faz diferença!](https://www.youtube.com/shorts/mx1U1QcI9pk)
- [Dado não estruturado também tem valor](https://www.youtube.com/shorts/xqwtyWzLCPk)

**Versionamento e dados sintéticos**

- [A importância do versionamento de dados](https://www.youtube.com/shorts/kWVAAT_fgEs)
- [Dados sintéticos são o futuro do teste de IA](https://www.youtube.com/shorts/dyS5cCTjBJE)

**Streaming e tempo real**

- [Streaming de Dados](https://www.youtube.com/shorts/4Sd3pMO16Ak)
- [Tesla, Web II O  Transformando Informação em Tempo Real!](https://www.youtube.com/shorts/vgyOYsLIjG0)

**Nuvem**

- [Cloud  A Revolução Tecnológica para Negócios](https://www.youtube.com/shorts/-9fWGyLAz_I)
- [Cloud Computing  A Revolução da Infraestrutura como Serviço](https://www.youtube.com/shorts/4_xWeCiYYB0)
- [Cloud-Hybrid é o novo normal](https://www.youtube.com/shorts/wAEfPiUsmBk)

**Contrato, qualidade e governança de dados**

- [Contrato de Dados  Evite Problemas e Colabore Melhor](https://www.youtube.com/shorts/34VocKcma38)
- [Qualidade de Dados  Negócio Define, Você Executa!](https://www.youtube.com/shorts/Hg0D4-jEIWA)
- [Data Mesh não é só uma moda](https://www.youtube.com/shorts/NBCD5AgqPBs)
<!-- videos:fim apoio -->

<!-- videos:inicio aprofundar -->
## Para aprofundar

Aulas e artigos mais longos, para quem quer ir além da trilha. Para ler os artigos com calma, no Medium, ou assistir na playlist [A História do Bit](https://www.youtube.com/playlist?list=PLN6BLxkzCZuM) (opcional).

**O curso do Transacional ao Big Data**

- [Aula 01 - do Transacional ao Big Data - Introdução](https://www.youtube.com/watch?v=ynrL9EMXX5A)
- [Aula 01 -  Mapa Engenharia de Dados 02   Olhando para o presente](https://www.youtube.com/watch?v=eMlWeO_bOyI)
- [Aula 15 - Fundamento Dados](https://www.youtube.com/watch?v=EK2eNzZT6lk)

**SQL, OLTP e modelagem dimensional**

- [Aula 04 -  SQL](https://www.youtube.com/watch?v=zKQw_96fhd8)
- [Aula 09 -  OLTP vs OLAP](https://www.youtube.com/watch?v=gELwHl7hJEM)
- [Aula 05 -  Dimensional](https://www.youtube.com/watch?v=xNRn1fO6GHY)
- [A importância da modelagem](https://medium.com/@aquino.vale/a-import%C3%A2ncia-da-modelagem-359a7df80d80) — artigo

**Streaming e tempo real**

- [Aula 18 -  Ferramentas para Realtime](https://www.youtube.com/watch?v=PHh2s2NsfoQ)
- [Jornada Engenheiro de Dados 06 - A importância da Durabilidade](https://www.youtube.com/watch?v=SbPvboEf5lE)
- [Durabilidade mão na massa](https://www.youtube.com/watch?v=RJDlf1eJiKk)

**DataOps, qualidade, governança e tendências**

- [Aula 21 - DataOps](https://www.youtube.com/watch?v=yTZyATYkNj8)
- [Aula 01 - Qualidade em Dados](https://www.youtube.com/watch?v=FdxxQfWHMeQ)
- [Aula 02 - Governança de Dados](https://www.youtube.com/watch?v=SaSXiymcBUE)
- [Aula 03 - Ferramentas e metodologia para governança](https://www.youtube.com/watch?v=p-1COTAHoS4)
- [Aula 04 - Data Mesh](https://www.youtube.com/watch?v=NbyxUyfEU-w)
- [Aula 05 - Tendências](https://www.youtube.com/watch?v=12IF4meoeu8)
- [Um pouco de governança](https://medium.com/@aquino.vale/um-pouco-de-governan%C3%A7a-dcceb5b874f2) — artigo

**A História do Bit**

- [Capítulo 03: O Grão, o Dado e a Máquina — A Nova Cadeia Produtiva Digital](https://www.youtube.com/watch?v=G5k9r8bG_yQ)
- [Capítulo 3: O Grão, o Dado e a Máquina — A Nova Cadeia Produtiva Digital](https://medium.com/@aquino.vale/cap%C3%ADtulo-3-o-gr%C3%A3o-o-dado-e-a-m%C3%A1quina-a-nova-cadeia-produtiva-digital-8bac3aab6705) — artigo
- [Capítulo 4 — A Forma do Conhecimento: Da Tábua de Argila ao Data Vault](https://medium.com/@aquino.vale/cap%C3%ADtulo-4-a-forma-do-conhecimento-da-t%C3%A1bua-de-argila-ao-data-vault-7ab29ea18c50) — artigo
- [Capítulo 05 — A Indústria da Transformação: Do Petróleo ao SQL](https://medium.com/@aquino.vale/cap%C3%ADtulo-05-a-ind%C3%BAstria-da-transforma%C3%A7%C3%A3o-do-petr%C3%B3leo-ao-sql-fce91374c7b0) — artigo

**Engenharia de dados no dia a dia**

- [Engenharia de Dados e sua importância nos dias atuais](https://medium.com/@aquino.vale/engenharia-de-dados-e-sua-import%C3%A2ncia-nos-dias-atuais-8a614d8c9302) — artigo

**Nuvem e novas origens de dado**

- [A Revolução da Cloud e a Evolução Humana: Um Paralelo Inesperado](https://medium.com/@aquino.vale/a-revolu%C3%A7%C3%A3o-da-cloud-e-a-evolu%C3%A7%C3%A3o-humana-um-paralelo-inesperado-1bb4329a1f5e) — artigo
- [NoSQL na Era da Informação](https://medium.com/@aquino.vale/nosql-na-era-da-informa%C3%A7%C3%A3o-302c6ac9903f) — artigo
<!-- videos:fim aprofundar -->

Deixe seu like e comentário nos vídeos do YouTube, isso ajuda e incentiva nosso trabalho.

---

## 🕵️‍♂️ A fraude que os geradores simulam

Os geradores **simulam** pedidos fora do padrão. Este repositório **não detecta nem marca** fraude: nenhuma tabela tem essa coluna. Ele leva os pedidos, com e sem fraude, por toda a arquitetura.

* **Localização (geohash)**: pedidos feitos **fora de SP, MG e RJ**. Os três primeiros caracteres dizem a região: `6gy` é SP, `7h2` é MG e `75c` é RJ.
* **Dispositivo**: pedidos feitos num aparelho diferente do habitual do cliente (ex.: sempre Samsung e, de repente, Nokia).

O dbt lê o transacional e **povoa o Delta Lake**, base para analytics. Quem treina o modelo que aponta a fraude, com os próprios dados, é o [jornada_dados_ml](https://github.com/sudoers-ai/jornada_dados_ml).

---

## 🗂️ Estrutura do projeto (para se localizar)

```bash
.
├── airflow_dags              # geradores de streaming e CDC, e a DAG do dbt
├── dbt_project
│   ├── dbt_project.yml
│   ├── macros
│   ├── models                # bronze, silver e gold
│   └── profiles.yml
├── debezium
│   ├── 01_enable_replication.sql
│   ├── connect-log4j.properties
│   ├── debezium-postgres.json
│   └── minio-sink.json
├── delta_lake
│   ├── entrypoint.sh
│   ├── jars
│   ├── pyspark
│   └── spark-defaults.conf
├── desafios
├── docker-compose.yml
├── docs                      # checklist, FAQ, roteiro em 4 aulas, instalação
├── formatos                  # etapa 6: CSV, JSON e Parquet (conta para a nota)
├── kafka
├── Makefile                  # atalhos: make status, make conferir e=N
├── plataforma                # etapa 7: o desenho da plataforma (avaliado pelo professor)
├── postgresql-init           # dados iniciais do transacional e do DW
├── quickstart
│   ├── dim_pessoas.csv
│   └── mapreduce.java
├── scripts                   # status.sh e conferir.sh (usados pelo Makefile)
└── README.md
```

---

## 📚 Documentação e Material de Apoio

Para garantir que você não se perca durante o desafio, preparamos materiais de apoio detalhados:

* [✅ Checklist Imprimível (Aluno)](./docs/checklist.md) — Passo a passo para você acompanhar seu progresso.
* [🧭 Roteiro em 4 aulas (para quem começa)](./docs/roteiro_4_aulas.md) — Como as aulas percorrem a trilha, do zero ao fim.
* [🔎 Guia de Validação por Evidências](./docs/validacao_evidencia.md) — Dicas de como testar e comprovar que cada ferramenta subiu corretamente.
* [❓ FAQ de Aula (Erros Comuns) ](./docs/faq.md) — Respostas e soluções rápidas para portas ocupadas, permissões, etc.
* [👩‍💻 Perfis e Responsabilidades](./docs/perfis.md) — Entenda o papel do Engenheiro, Arquiteto, Cientista de Dados, etc.
* [🧪 Desafios por Nível](./desafios/desafios.md) — Tarefas práticas divididas para níveis Júnior, Pleno e Sênior.
* [🗄️ Parte 2 — o lado NoSQL](https://github.com/sudoers-ai/jornada_dados_nosql) — Cinco bancos não relacionais que servem de **origem** para esta arquitetura.
* [📐 Parte 3 — Modelagem de Dados](https://github.com/sudoers-ai/jornada_dados_modelagem) — O transacional e o dimensional da Liga Sudoers, evoluídos até responder a três demandas da diretoria.
* [🤖 Próximo passo — Machine Learning](https://github.com/sudoers-ai/jornada_dados_ml) — O modelo de fraude, do primeiro baseline à API e ao monitoramento.

> **Dica**: ao longo do desafio, use o Checklist e tente enxergar suas tarefas sob cada um dos perfis profissionais. Isso acelera sua visão de arquitetura.

---

## ✅ Pré-requisitos (checklist rápido)

* [ ] **Docker** e **Docker Compose** instalados
* [ ] **make** instalado (para os atalhos `make status` e `make conferir`)
* [ ] **Python 3** com `psycopg2` e `Faker` na sua máquina, fora dos containers: o demo de CDC
  (etapa 3) e o gerador de streaming rodam nela (o passo a passo abaixo instala)
* [ ] **Memória e disco:** cerca de **8 GB de RAM** livres e **15 GB de disco** (são vários serviços e as imagens da família)
* [ ] Portas livres: **9000** e **9001** (MinIO), **8080** (Airflow), **5432** e **5433** (PostgreSQL), **8083** (Debezium), **9092** (Kafka), **7077**, **8081** e **8085** (Spark)

**Passo a passo de instalação, do zero:**

* 🪟 **Windows:** [docs/windows.md](./docs/windows.md) (WSL2 com Ubuntu, Docker, `make`, Python e o repositório)
* 🐧 **Linux (Ubuntu):** [docs/linux.md](./docs/linux.md) (Docker, `make`, Python e o repositório)

> No Windows, tudo roda no **terminal do Ubuntu (WSL2)**, e não no PowerShell; no Mac, certifique-se de dar permissão de recursos (CPU/RAM) no Docker Desktop.

---

## ⚙️ Instalação

Siga o passo a passo do seu sistema: [Windows](./docs/windows.md) ou [Linux (Ubuntu)](./docs/linux.md). Ele instala o Docker com o Compose, o `make`, o `git` e o Python. No fim, confira:

```bash
docker compose version
make --version
```

Os dois têm que responder com um número de versão.

---

<!-- videos:inicio -->
## 🎬 Vídeos desta etapa

- [Aula 03 -  Rodando Docker](https://www.youtube.com/watch?v=JjW6LEd0ExM)
- [Aula 03 -  Iniciando New game](https://www.youtube.com/watch?v=3qxYuwKE2FQ)
- [Aula 02 -  Git New Game](https://www.youtube.com/watch?v=FGNX5V7Ug-8)
- [Data Modeling 01 - Introdução ao ambiente](https://www.youtube.com/watch?v=Kc-mmy8eMcA)
<!-- videos:fim -->

## ▶️ Como executar (primeiros passos em 10 minutos)

**Antes de subir**, confira o Docker, as portas e a memória:

```bash
make verificar
```

**Instale as ferramentas da Jornada** (baixa as imagens prontas da família; só na primeira vez):

```bash
make instalar
```

**Suba tudo** (liga tudo e carrega os dados do momento da Liga):

```bash
make subir
```

**Parar tudo:**

```bash
make parar
```

> Dica: se um dia aparecer "há versão nova", é porque a Jornada melhorou as ferramentas. Enquanto você estiver no meio de um desafio, nada muda. Quando quiser atualizar, feche os desafios abertos e rode `make atualizar`. Ele recarrega o banco transacional sem perguntar: o que você criou nele, e o usuário do Airflow, é apagado.

> **Validação rápida:** quando o `docker compose ps` mostrar os 7 serviços como `Up`, você já deve conseguir acessar o **MinIO** em `http://localhost:9000`.

### Já tinha este curso de antes? Leia antes de atualizar

Os bancos agora usam o PostgreSQL 16, e o banco antigo (PostgreSQL 15) não abre nele. Por isso o ambiente sobe com uma base nova, carregada do momento da Liga, com outros pedidos. O que a trilha gravou no MinIO veio dos pedidos antigos: se ficar lá, o `dbt` junta as duas bases (ou nem traz os pedidos novos), não dá erro e os totais saem errados. Por isso, depois de atualizar, você apaga o ambiente e recomeça a trilha da etapa 0. Os seus arquivos na pasta do curso continuam (o `plataforma/desenho.md`, por exemplo).

**1. Antes de atualizar**, suba a versão antiga (`make subir`, ou `docker compose up -d`). Se você abriu algum chamado, feche (`make cenario c=0`). Para guardar uma tabela **que você criou** no DW (troque `minha_tabela` pelo nome dela):

```bash
docker exec postgres_olap pg_dump -U sudoers -d liga_sudoers_dw -t minha_tabela > minha_tabela.sql
```

Se a tabela está no transacional, troque `postgres_olap` por `postgres_oltp`, `liga_sudoers_dw` por `liga_sudoers` e o nome do arquivo.

**O que não volta:** as mudanças que você fez nas tabelas que já vêm no curso (`fato_pedidos`, `dim_pessoas`, `pedidos` e as outras), como coluna nova ou linha incluída, alterada ou apagada. Exportar e trazer de volta não funciona para elas: a base nova já tem essas tabelas, o `psql` responde `already exists` e a sua mudança não entra. Anote os comandos que você usou (`ALTER TABLE`, `UPDATE`…) e rode de novo depois de atualizar, conferindo se ainda fazem sentido: os pedidos são outros.

**2. Atualize** com `git pull` (no app da Jornada, **Atualizar (git pull)**), e não com `make atualizar`, que apaga o transacional. Se o `git pull` parar com `Your local changes to the following files would be overwritten by merge` e os arquivos listados forem de `airflow_dags/__pycache__/`, são arquivos que o Airflow gera sozinho. Descarte-os e atualize de novo:

```bash
git checkout -- airflow_dags/__pycache__
git pull
```

**3. Depois de atualizar**, apague o ambiente antigo e suba o novo:

```bash
make limpar   # lista o que vai apagar e pede que você digite APAGAR
make subir
```

O `make limpar` apaga os bancos, o que está no MinIO, os tópicos e conectores do Kafka, o catálogo do Spark, o `dbt` instalado e o usuário do Airflow. Os arquivos da pasta do curso ficam. Espere cerca de 1 minuto e, para trazer de volta a tabela que você criou no DW (no transacional, troque os mesmos dois nomes):

```bash
docker exec -i postgres_olap psql -U sudoers -d liga_sudoers_dw < minha_tabela.sql
```

Depois refaça a trilha desde a etapa 0 (o `make status` mostra qual é a próxima).

**Já atualizou e não rodou o `make limpar`?** Faça o passo 3 assim mesmo, exportando antes (com o comando do passo 1) o que você criou depois de atualizar. Se a sua etapa 4 é de antes da atualização, o `make conferir e=4` reprova e diz por quê.

### 🧭 Onde eu parei? Fiz certo?

Dois atalhos respondem a essas perguntas olhando o **estado** do ambiente
(objetos no MinIO, tabelas do Spark, conectores, DAGs), e não o que você
digitou. Eles só leem: não alteram nada.

```bash
make status          # os 7 serviços e o que já foi feito em cada etapa
make conferir e=2    # o detalhe de uma etapa, item por item
```

| Etapa | Roteiro | O que o `make conferir` olha |
|---|---|---|
| `e=0` | este README | serviços no ar, dados nos dois PostgreSQL, buckets `raw`, `trusted`, `refined` |
| `e=1` | [quickstart](./quickstart/README.md) | `dim_pessoas.csv` no MinIO e a tabela `raw.dim_pessoas` |
| `e=2` | [delta_lake](./delta_lake/README.md) | zonas raw, trusted e refined, tabelas Delta, DML e time travel |
| `e=3` | [debezium](./debezium/README.md) | publicação, conectores `RUNNING`, tópico no Kafka, eventos no data lake |
| `e=4` | [dbt_project](./dbt_project/README.md) | camadas bronze, silver e gold materializadas em Delta |
| `e=5` | [airflow_dags](./airflow_dags/README.md) | usuário, scheduler, DAG ativa e executada com sucesso |
| `e=6` | [formatos](./formatos/README.md) | os mesmos dados gravados em CSV, JSON e Parquet no lake |
| `e=7` | [plataforma](./plataforma/README.md) | o documento do desenho da plataforma, com as partes pedidas |

> As etapas 6 e 7 vêm **depois** da trilha guiada (0 a 5). A etapa 6 (formatos)
> **conta para a nota**: o `make conferir e=6` só passa com os três arquivos que
> você gravou. A etapa 7 (desenho da plataforma) é **avaliada pelo professor**: o
> `make conferir e=7` só confere que o documento existe e tem as partes pedidas.

O `make status` é o comando do **começo** de cada sessão de estudo. Depois
do resumo das etapas, ele termina com uma linha ➡️ que diz qual é a próxima
etapa e qual roteiro abrir. Por exemplo, para quem já criou os buckets:

```
  ➡️  Continue na etapa 1 - Modo old school: quickstart/README.md
```

O `make conferir e=N` é o comando do **fim** de cada etapa (o roteiro lembra
você). Ele mostra um item por linha:

| Símbolo | Quer dizer | O que fazer |
|---|---|---|
| ✅ | Está feito e está certo | Nada |
| ❌ | Falta fazer, ou ficou diferente do esperado | O texto entre parênteses diz qual trecho do roteiro resolve. Corrija e confira de novo |
| ⚠️ | Um lembrete (um serviço ainda subindo, um passo que precisa ser refeito) | Leia; não impede de seguir |

> Quando há algum ❌, a última linha é `make: *** [...] Error 1`. Não é um erro
> novo: é só o `make` avisando que a conferência não passou.

`make ajuda` lista os outros atalhos (`make verificar`, `make subir`,
`make parar`, `make limpar`, `make logs s=debezium`).

> As tabelas do `spark-sql` ficam num catálogo que aceita **uma sessão por
> vez**. Com um `spark-sql` aberto em outro terminal, o `make conferir` avisa
> (⚠️) que não conseguiu ler as tabelas: saia com `exit;` e rode de novo.

### 💾 O que sobrevive quando eu desligo?

| O que você fez | `make parar` (ou `docker compose stop`) | `docker compose down` (recria os containers) | `make limpar` (recomeça do zero) |
|---|---|---|---|
| Arquivos e tabelas Delta no MinIO, dados dos PostgreSQL, usuário e histórico do Airflow | ficam | ficam (estão em volumes) | **são apagados** |
| Catálogo do `spark-sql` (os `CREATE SCHEMA` e `CREATE TABLE`) | fica | **é apagado** | **é apagado** |
| `dbt` instalado no container spark (`pip install`) | fica | **é apagado** | **é apagado** |
| Tópicos do Kafka e os dois conectores (Debezium e MinIO sink) | ficam | **são apagados** | **são apagados** |
| `airflow scheduler` (o processo que você iniciou no terminal) | **para** | **para** | **para** |

Por isso, para encerrar uma sessão de estudo, use **`make parar`**, e não o
`docker compose down`. (`make derruba` faz o mesmo que o `make parar`: existe
para quem vem dos outros repositórios da Jornada.) Na volta (`make subir`), só o `airflow scheduler`
precisa ser iniciado de novo.

O `make limpar` mostra o que vai apagar e pede que você digite `APAGAR`. Na subida
seguinte, a base histórica (5.000 pedidos) é recriada, e a trilha recomeça do início.

Recriou os containers? Os **dados** continuam no MinIO e nos PostgreSQL. O
que volta a ser feito:

* **Spark:** rode de novo os `CREATE SCHEMA` e `CREATE TABLE` do roteiro. As tabelas com `LOCATION 's3a://...'` voltam a enxergar os arquivos que já estão lá.
* **dbt:** reinstale no container spark (seção *Instalando o DBT*).
* **CDC:** cadastre de novo os dois conectores (os `curl ... --data @...json` do roteiro do Debezium).

Nesse caso o `make conferir` mostra as tabelas do catálogo e o `dbt` como
lembrete (⚠️), e os conectores como ❌ até serem recadastrados.

### 🔁 Voltando para a sessão seguinte

1. Na pasta do repositório, suba os serviços: `make subir`. Debezium e
   Airflow levam cerca de 1 minuto.
2. Rode `make status` e leia a linha com ➡️.
3. Abra o roteiro que ela indica e continue de onde parou. Na dúvida sobre o
   que já fez dentro da etapa, `make conferir e=N` mostra item por item.
4. Ao terminar a etapa, rode o `make conferir e=N` dela.
5. Ao fim da sessão, `make parar` (e não `docker compose down`: veja a tabela
   acima).

## 🚨 Chamados do dia a dia

Depois da trilha, vem o trabalho de verdade: alguém da empresa abre um chamado, e o
problema aparece **no seu ambiente**. São 9 chamados em três níveis: 🟢 Júnior
(`j1` a `j3`), 🟡 Pleno (`p1` a `p3`) e 🔴 Sênior (`s1` a `s3`). Os três
níveis estão prontos.

| Comando | O que faz |
|---|---|
| `make cenarios` | lista os chamados: abertos, resolvidos e as dicas vistas |
| `make cenario c=j1` | abre o chamado `j1`: cria o problema e mostra o pedido |
| `make dica c=j1` | a próxima dica (são 3: onde olhar, o que está errado, como resolver) |
| `make conferir c=j1` | resolveu? sem estragar o resto? |
| `make cenario c=0` | desfaz os chamados abertos, com os serviços de pé: antes, `make subir` (os seus arquivos ficam) |
| `make dbt` | roda a carga do dbt como a DAG `dbt_run_dag` (bronze, silver e gold); `make dbt m=gold`, só uma camada |

Os três do Júnior passam pelo Debezium (`j1`, depois da etapa 3), pelo Spark e pelo
MinIO (`j2`) e pelo DW (`j3`). Quando o chamado traz uma consulta, ela fica em
`chamados/j2.sql` ou `chamados/j3.sql`: você corrige o arquivo e roda com
`make spark-sql f=chamados/j2.sql` ou `make sql f=chamados/j3.sql`.

Os três do Pleno vêm depois da etapa 4 e passam pelo dbt e pela carga da DAG
`dbt_run_dag`. Quando o chamado traz um modelo novo, ele fica em
`dbt_project/models/<camada>/chamados/`, e o `make dbt` roda a carga do mesmo jeito
que a DAG: não é preciso o Airflow. A conferência roda a carga, por isso demora de 1 a 3
minutos.

Os três do Sênior pedem mais autonomia e uma decisão de projeto: o CDC repetido e fora de
ordem no lake (`s1`, Spark e MinIO), refazer só alguns dias de uma tabela Delta (`s2`) e
conferir os lotes antes que cheguem ao painel da diretoria (`s3`, DW). Você trabalha em
`chamados/s1.sql`, `chamados/s2.sql` e `chamados/s3.sql`, e a conferência põe o seu trabalho à
prova: grava eventos novos, muda a origem ou manda lotes de teste, e roda o que você fez de novo.

> Quem é da Liga Sudoers (Os escolhidos) abre os chamados pela **Jornada**, na tela
> **Meu trabalho**. Lá o chamado tem relógio, cada dica mostra o preço antes de abrir e
> cada chamado resolvido vale tokens de conhecimento da Liga.

Para quem mantém o repositório: [como os chamados são feitos](./cenarios/README.md).

## 🖥️ Modo Terminal — MinIO (S3 compatível)

**Entrar no container:**

```bash
docker exec -it minio sh
```

**Configurar alias:**

```bash
mc alias set local http://minio:9000 sudoers123 sudoers1234
```

**Criar buckets (camadas do Data Lake):**

```bash
mc mb local/raw
mc mb local/trusted
mc mb local/refined
```

**Copiar arquivo para o MinIO:**

```bash
mc cp /home/dim_pessoas.csv  local/raw/dim_pessoas/dim_pessoas.csv
```

**Deixar buckets públicos:**

```bash
mc anonymous set public local/raw
mc anonymous set public local/trusted
mc anonymous set public local/refined
```

## 🧰 (Opcional) Usando AWS CLI com MinIO

**Instalar a AWS CLI** (Ubuntu ou WSL; o `apt` do Ubuntu 24.04 não tem o pacote `awscli`):

```bash
sudo apt install -y unzip curl
curl -fsSL "https://awscli.amazonaws.com/awscli-exe-linux-$(uname -m).zip" -o /tmp/awscliv2.zip
unzip -q /tmp/awscliv2.zip -d /tmp && sudo /tmp/aws/install
aws --version
```

**Configurar perfil:**

```bash
 PYTHONNOUSERSITE=1 aws configure --profile minio
 ou 
 aws configure --profile minio
```

```
Access Key: sudoers123
Secret Key: sudoers1234
Default region: (deixe vazio)
Default output: json
```

**Listar buckets:**

```bash
PYTHONNOUSERSITE=1 aws s3 ls --endpoint-url http://localhost:9000 --profile minio
ou 
aws s3 ls --endpoint-url http://localhost:9000 --profile minio
```

**Listar arquivos do bucket `raw`:**

```bash
PYTHONNOUSERSITE=1 aws s3 ls s3://raw --endpoint-url http://localhost:9000 --profile minio
ou 
aws s3 ls s3://raw --endpoint-url http://localhost:9000 --profile minio
```

---

## 🌐 Visualizar a UI do MinIO

Abra o navegador e acesse: `http://localhost:9000`

```bash
user:sudoers123
pass:sudoers1234
```

**Modo Nutela (via UI):** crie um bucket chamado `staging`.

## 🧭 Fluxo recomendado de estudo (passo a passo)

Para não se perder na jornada, recomendamos fortemente que você acompanhe o seu progresso através do nosso **[Checklist do Aluno](./docs/checklist.md)** e valide cada etapa com o **[Guia de Validação por Evidências](./docs/validacao_evidencia.md)**! No terminal, `make status` mostra onde você parou e `make conferir e=N` confere cada etapa.

1. **Suba a stack** (`docker compose up --build`).
2. **Valide o MinIO** (UI e buckets criados).
3. **Confira a base histórica**, que já vem carregada: `make conferir e=0` mostra os pedidos do transacional e as linhas da `fato_pedidos` no DW.
4. **Consuma no Spark** ([quickstart](./quickstart/README.md) e [delta_lake](./delta_lake/README.md)) e confirme as camadas **raw/trusted/refined** e as tabelas Delta.
5. **Ative CDC (Debezium)** e confirme publicação no **Kafka**.
6. **Execute o streaming** (`airflow_dags/liga_sudoers_streaming.py`) e valide novos eventos.
7. **Rode o dbt** para montar as camadas **bronze/silver/gold** em Delta.
8. **(Opcional)** Orquestre o dbt no **Airflow**.
9. **Grave os mesmos dados em CSV, JSON e Parquet** e compare tamanho e leitura ([formatos](./formatos/README.md)). **Conta para a nota** (`make conferir e=6`).
10. **Desenhe a plataforma** e entregue o documento ([plataforma](./plataforma/README.md)). **Avaliada pelo professor** (`make conferir e=7` confere o formato).

> **Pro tip:** ao final de cada etapa, anote 3 sinais de “OK” (ex.: tabela com linhas, arquivo no MinIO, mensagem no Kafka). Isso evita “perder-se” no meio do lab.

---

## 🆘 Erros comuns (e como resolver rápido)

Encontrou algum erro ao subir os containers, conflito de portas no MinIO, problemas de permissão no Docker ou o Spark/DBT não estão rodando como deveriam? 

Preparamos um documento completo com as soluções rápidas para os problemas mais relatados:

👉 **[Acesse o FAQ de Aula (Erros Comuns & Soluções)](./docs/faq.md)**

---

## 📚 Próximos passos (para quem quer ir além)

Quer testar seus conhecimentos e montar um portfólio bacana? Preparamos uma trilha de desafios separados por nível de senioridade!

👉 **[Acesse a Área de Desafios da Jornada](./desafios/desafios.md)**

Lá você encontrará propostas práticas para os níveis **Júnior**, **Pleno** e **Sênior**, envolvendo desde a execução ponta a ponta até otimizações de performance, qualidade de dados e observabilidade.

---

## 🗄️ Parte 2 — o lado NoSQL

Este repositório te ensina a mover o dado. O próximo te ensina a **decidir onde ele deve morar**.

👉 **[sudoers-ai/jornada_dados_nosql](https://github.com/sudoers-ai/jornada_dados_nosql)**

Lá você sobe cinco bancos não relacionais, cada um resolvendo um problema que o PostgreSQL desta arquitetura resolveria mal:

| Paradigma | Banco | O problema que ele resolve |
|---|---|---|
| 📄 Documento | MongoDB | produto de categoria diferente tem atributo diferente (livro tem ISBN, eletrônico tem voltagem) |
| 🔑 Chave-valor | Redis | decidir em menos de 1 ms, durante o checkout, se o cliente trocou de dispositivo |
| 🕸️ Grafo | Neo4j | **anel de fraude**: cinco contas, cinco CPFs, o mesmo aparelho físico |
| 🏛️ Wide-column | Cassandra | clickstream — escrita massiva, modelagem por consulta |
| 📈 Colunar | ClickHouse | agregação sobre tudo, em milissegundos, para o dashboard |

### Como os dois repositórios se conectam

O repositório NoSQL é **origem** deste aqui. Ele usa o mesmo universo Liga Sudoers, gerado com uma **semente fixa**. Os dados que já vêm carregados aqui são **outros**: só depois da carga opcional (ponte 1, abaixo) `pessoas.id = 1` é a **mesma pessoa** nos dois lados, e dá para seguir um cliente atravessando a arquitetura inteira.

São três pontes:

1. **Carga no Postgres OLTP** (opcional) — **troca** os dados do transacional daqui pelo universo canônico de lá, e a partir daí o pipeline daqui (Debezium → Kafka → Spark → Delta → DW) roda como sempre. Atenção: ela **apaga** os pedidos que já vêm carregados, e o DW **não** acompanha sozinho (os clientes dos dois deixam de ser os mesmos). Faça só depois de concluir a trilha.
2. **Export batch para o MinIO** — grava os cinco bancos na zona `raw`, prontos para o Spark promover a `trusted`/`refined`.
3. **CDC do MongoDB** — usa o **mesmo Debezium e o mesmo Kafka** desta stack, agora com o `MongoDbConnector`. Mesma ideia do CDC do Postgres que você já viu, origem diferente.

E o caminho de volta: o Neo4j exporta um **score de risco por pessoa**, calculado a partir da rede de contas. É uma feature antifraude que nenhuma regra de linha produz — e que entra na camada `gold` para o treino do modelo.

> **Nota:** o gerador de dados canônico (`gerador/liga_sudoers_gen.py`) vive naquele repositório e é determinístico.

### Pré-requisito

Conclua pelo menos o **desafio Júnior** deste repositório antes de ir para lá. A trilha NoSQL assume que você já viu o pipeline relacional funcionando ponta a ponta.

---

## 📐 Parte 3 — Modelagem de Dados

Este repositório te ensina a mover o dado, e o NoSQL a decidir onde ele mora. A Parte 3 te ensina a dar **forma** a ele.

👉 **[sudoers-ai/jornada_dados_modelagem](https://github.com/sudoers-ai/jornada_dados_modelagem)**

Lá você recebe a Liga Sudoers funcionando, com o banco transacional, o Data Warehouse e os dashboards, e três demandas da diretoria que a modelagem de hoje não responde: **antifraude**, **logística** e **operações**. Você evolui os dois modelos (3ª forma normal no OLTP, star schema no DW), escreve o ETL em SQL puro e monta os dashboards que respondem às demandas.

Ele é **autocontido**: sobe com Docker e `make`, nas próprias portas, e não depende desta stack.

---

## 🤖 Próximo passo — Machine Learning

Aqui você leva os pedidos, com e sem fraude, por toda a arquitetura. No próximo você **treina o modelo** que aponta quais pedidos revisar.

👉 **[sudoers-ai/jornada_dados_ml](https://github.com/sudoers-ai/jornada_dados_ml)**

São 11 etapas guiadas: imputação, feature engineering, codificação (OHE e TE-OOF), escala, regularização, comparação de modelos, threshold, MLflow, API e monitoramento.

Ele **não depende desta stack**: sobe com Docker e `make` e traz os próprios dados, então os ids de lá não são os daqui.

---

## 👉 Continue no [quickstart/README.md](./quickstart/README.md)

Lá você encontra o **roteiro guiado** para executar os scripts, validar cada etapa e conferir exemplos práticos de consulta/inspeção de dados.
