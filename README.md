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
* Kafka + Zookeeper — fila/stream
* Airflow — orquestração de pipelines
* DBT — transformação de dados
* Spark — processamento distribuído
* MinIO — armazenamento de dados em camadas (raw/trusted/refined)

**Geradores de dados (Python):**

* `airflow_dags/liga_sudoers_streaming.py` — cria streaming (data atual), **5%** de fraudes, com novos clientes/pedidos. Roda em laço contínuo.
* **Carga histórica** (datas retroativas, cerca de **4,7%** de fraudes) — **já vem pronta**: na primeira subida, o `make subir` carrega, do momento da Liga, o transacional com **5.000 pedidos** e o DW correspondente. Não é preciso rodar nada.

[Vídeo Explicativo](https://youtu.be/Kc-mmy8eMcA)

## 📺 Recursos complementares

O curso [do Transacional ao Big Data](https://www.youtube.com/watch?v=ynrL9EMXX5A&list=PLD3-a_5KsN3kBwoeBT78q1ZyARwtwhjwT) acompanha a Jornada inteira em vídeo. O Mapa 02 e o fechamento usam este repositório; a introdução e o Mapa 01 (transacional, dimensional, Apache Hop e dashboards) usam o [`liga_sudoers`](https://github.com/sudoers-ai/liga_sudoers).

**Mapa Engenharia de Dados 02 — Do Transacional ao Big Data (este repositório)**
- [Aula 01 - Olhando para o presente](https://www.youtube.com/watch?v=eMlWeO_bOyI&list=PLD3-a_5KsN3kBwoeBT78q1ZyARwtwhjwT&index=22)  
- [Aula 02 - Git New Game](https://www.youtube.com/watch?v=FGNX5V7Ug-8&list=PLD3-a_5KsN3kBwoeBT78q1ZyARwtwhjwT&index=23)  
- [Aula 03 - Iniciando o New Game](https://www.youtube.com/watch?v=3qxYuwKE2FQ&list=PLD3-a_5KsN3kBwoeBT78q1ZyARwtwhjwT&index=24)  
- [Aula 04 - SQL](https://www.youtube.com/watch?v=zKQw_96fhd8&list=PLD3-a_5KsN3kBwoeBT78q1ZyARwtwhjwT&index=25)  
- [Aula 05 - Ingestão e Processamento](https://www.youtube.com/watch?v=Zf_tqpZoC0w&list=PLD3-a_5KsN3kBwoeBT78q1ZyARwtwhjwT&index=26)  
- [Aula 06 - Zona Raw](https://www.youtube.com/watch?v=vztJ0ni4oY8&list=PLD3-a_5KsN3kBwoeBT78q1ZyARwtwhjwT&index=27)  
- [Aula 07 - Zonas](https://www.youtube.com/watch?v=MPjxIrXJB6E&list=PLD3-a_5KsN3kBwoeBT78q1ZyARwtwhjwT&index=28)  
- [Aula 08 - Zonas e Camada Medalhão](https://www.youtube.com/watch?v=U2IR65IFoRo&list=PLD3-a_5KsN3kBwoeBT78q1ZyARwtwhjwT&index=29)  
- [Aula 09 - Simulando Delta](https://www.youtube.com/watch?v=ErSE1YH3oOk&list=PLD3-a_5KsN3kBwoeBT78q1ZyARwtwhjwT&index=30)  
- [Aula 10 - Delta Lake](https://www.youtube.com/watch?v=BQwbPlHTvFk&list=PLD3-a_5KsN3kBwoeBT78q1ZyARwtwhjwT&index=31)  
- [Aula 11 - Delta e Parquet](https://www.youtube.com/watch?v=oZlhQDpP2o0&list=PLD3-a_5KsN3kBwoeBT78q1ZyARwtwhjwT&index=32)  
- [Aula 12 - Formatos de Arquivos (Hudi, Delta, Iceberg)](https://www.youtube.com/watch?v=uqm6x2mjJuA&list=PLD3-a_5KsN3kBwoeBT78q1ZyARwtwhjwT&index=33)  
- [Aula 13 - Fundamentos de Dados](https://www.youtube.com/watch?v=EK2eNzZT6lk&list=PLD3-a_5KsN3kBwoeBT78q1ZyARwtwhjwT&index=34)  
- [Aula 14 - Data Lake vs DW vs Lakehouse](https://www.youtube.com/watch?v=fypYvwFgwNQ&list=PLD3-a_5KsN3kBwoeBT78q1ZyARwtwhjwT&index=35)  
- [Aula 15 - Ferramentas para Realtime](https://www.youtube.com/watch?v=PHh2s2NsfoQ&list=PLD3-a_5KsN3kBwoeBT78q1ZyARwtwhjwT&index=36)  
- [Aula 16 - A importância da Durabilidade](https://www.youtube.com/watch?v=SbPvboEf5lE&list=PLD3-a_5KsN3kBwoeBT78q1ZyARwtwhjwT&index=37)  
- [Aula 17 - Durabilidade: mão na massa](https://www.youtube.com/watch?v=RJDlf1eJiKk&list=PLD3-a_5KsN3kBwoeBT78q1ZyARwtwhjwT&index=38)  
- [Aula 18 - Streaming](https://www.youtube.com/watch?v=gnHJrsGMIQc&list=PLD3-a_5KsN3kBwoeBT78q1ZyARwtwhjwT&index=39)  
- [Aula 19 - Entendendo o DBT](https://www.youtube.com/watch?v=8FlTcSvS_gU&list=PLD3-a_5KsN3kBwoeBT78q1ZyARwtwhjwT&index=40)  
- [Aula 20 - DBT na prática](https://www.youtube.com/watch?v=EOar4HHU7wM&list=PLD3-a_5KsN3kBwoeBT78q1ZyARwtwhjwT&index=41)  
- [Aula 21 - Introdução ao Airflow](https://www.youtube.com/watch?v=teOaGidr4a8&list=PLD3-a_5KsN3kBwoeBT78q1ZyARwtwhjwT&index=42)  
- [Aula 22 - Airflow na prática](https://www.youtube.com/watch?v=PjfHY-EWuZs&list=PLD3-a_5KsN3kBwoeBT78q1ZyARwtwhjwT&index=43)  
- [Aula 23 - DataOps](https://www.youtube.com/watch?v=yTZyATYkNj8&list=PLD3-a_5KsN3kBwoeBT78q1ZyARwtwhjwT&index=44)  

**Qualidade, Governança e Tendências**
- [Aula 01 - Qualidade em Dados](https://www.youtube.com/watch?v=FdxxQfWHMeQ&list=PLD3-a_5KsN3kBwoeBT78q1ZyARwtwhjwT&index=45)  
- [Aula 02 - Governança de Dados](https://www.youtube.com/watch?v=SaSXiymcBUE&list=PLD3-a_5KsN3kBwoeBT78q1ZyARwtwhjwT&index=46)  
- [Aula 03 - Ferramentas e metodologia para governança](https://www.youtube.com/watch?v=p-1COTAHoS4&list=PLD3-a_5KsN3kBwoeBT78q1ZyARwtwhjwT&index=47)  
- [Aula 04 - Data Mesh](https://www.youtube.com/watch?v=NbyxUyfEU-w&list=PLD3-a_5KsN3kBwoeBT78q1ZyARwtwhjwT&index=48)  
- [Aula 05 - Tendências](https://www.youtube.com/watch?v=12IF4meoeu8&list=PLD3-a_5KsN3kBwoeBT78q1ZyARwtwhjwT&index=49)  

**📖 Artigos**

Para ler com calma, no Medium, ou assistir na playlist
[A História do Bit](https://www.youtube.com/playlist?list=PLN6BLxkzCZuM) (opcional):

- [Um pouco sobre processamento massivo paralelo](https://medium.com/@aquino.vale/um-pouco-sobre-processamento-massivo-paralelo-5111ea82dfce): MapReduce e Spark
- [O Grão, o Dado e a Máquina](https://medium.com/@aquino.vale/cap%C3%ADtulo-3-o-gr%C3%A3o-o-dado-e-a-m%C3%A1quina-a-nova-cadeia-produtiva-digital-8bac3aab6705): armazenamento e processamento distribuído · [📺 vídeo](https://www.youtube.com/watch?v=G5k9r8bG_yQ&list=PLN6BLxkzCZuM)
- [Transformando dados em informação](https://medium.com/@aquino.vale/transformando-dados-em-informa%C3%A7%C3%A3o-393c8cb8298d): transformações e campos calculados
- [Dados e o momento atual](https://medium.com/@aquino.vale/dados-e-o-momento-atual-bd043bff50b0): o data lake e as suas camadas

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
* [ ] **Memória e disco:** cerca de **8 GB de RAM** livres e **15 GB de disco** (são vários serviços e as imagens da família)
* [ ] Portas livres: **9000** e **9001** (MinIO), **8080** (Airflow), **5432** e **5433** (PostgreSQL), **8083** (Debezium), **9092** (Kafka), **2181** (Zookeeper), **7077**, **8081** e **8085** (Spark)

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

> Dica: se um dia aparecer "há versão nova", é porque a Jornada melhorou as ferramentas. Enquanto você estiver no meio de um desafio, nada muda. Quando quiser atualizar, feche os desafios abertos e rode `make atualizar`.

> **Validação rápida:** quando o `docker compose ps` mostrar os 8 serviços como `Up`, você já deve conseguir acessar o **MinIO** em `http://localhost:9000`.

### 🧭 Onde eu parei? Fiz certo?

Dois atalhos respondem a essas perguntas olhando o **estado** do ambiente
(objetos no MinIO, tabelas do Spark, conectores, DAGs), e não o que você
digitou. Eles só leem: não alteram nada.

```bash
make status          # os 8 serviços e o que já foi feito em cada etapa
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
seguinte, a base histórica (15.271 pedidos) é recriada, e a trilha recomeça do início.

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
| `make cenario c=0` | desfaz os chamados abertos (os seus arquivos ficam) |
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
