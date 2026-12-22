# Jornada Engenharia de dados
![Desafio Engenheiro de Dados](../Desafio%20-%20Jornada%20Engenharia%20de%20Dados.png "Desafio Engenheiro de Dados")

Bem-vindo ao Mapa do Engenheiro de Dados, um programa prático e desafiador que recria situações reais enfrentadas por profissionais da área de dados. Neste módulo, você será guiado na construção de uma arquitetura robusta e paralela, que simula um ambiente dinâmico e ininterrupto, tal como ocorre no mercado.

Ao longo do curso, você aprenderá os fundamentos e aplicará técnicas avançadas de modelagem de dados, desenvolvendo consultas transacionais e analíticas em SQL, alcançando um nível de maestria.

# Liga Sudoers - Arquitetura de Big Data

Este repositório visa mostrar o processo trandicional de geração de dados em ambiente transacionais e ETL para ambiente analiticos. Ao subir os containeres serão:
  * 1 ambiente PostgreSQL com modelagem transacional, usando 3 forma normal (3FN)
  * 1 ambiente PostgreSQL com modelagem dimensional. usando star schema. 
  * 1 ambiente com Debezium para CDC.
  * 1 ambiente com Kafka (modo KRaft, sem Zookeeper) para Streaming.
  * 1 ambiente com Airflow para orquestração de pipelines.
  * 1 ambiente com DBT para Transformação de dados.
  * 1 ambiente com Spark para processamento distribuído.
  * 1 ambiente com MinIO para armazenamento distribuído.
  
  
  Scripts em Python que simulam a entrada de dados:

  * **`airflow_dags/liga_sudoers_streaming.py`** — gera dados de streaming com data atual, cria novos clientes e registra novos pedidos. ~5% viram fraude, para treino do modelo. Roda em laço contínuo:

    ```bash
    cd airflow_dags && python liga_sudoers_streaming.py
    ```

  * **Carga histórica** — já vem pronta: na primeira subida, o `docker compose up` carrega o transacional (5.000 pedidos) e o DW. Confira com `make conferir e=0`.

<!-- videos:inicio -->
## 🎬 Vídeos e artigos desta etapa

- [Engenharia de Dados  Domine o Armazenamento Distribuído!](https://www.youtube.com/shorts/Mih933R15Qc) — corte rápido
- [Aula 06 -  Zona Raw](https://www.youtube.com/watch?v=vztJ0ni4oY8)
- [Aula 05 - Ingestão Processamento](https://www.youtube.com/watch?v=Zf_tqpZoC0w)
- [Data Modeling 01 - Introdução ao ambiente](https://www.youtube.com/watch?v=Kc-mmy8eMcA)
- [Um pouco sobre processamento massivo paralelo](https://medium.com/@aquino.vale/um-pouco-sobre-processamento-massivo-paralelo-5111ea82dfce) — artigo
<!-- videos:fim -->


## Perfil e responsabilidades

Perfis de profissionais e suas responsabilidades no dia a dia dos processos mostrados. 
  - [Data Architect](../docs/perfis.md#data-architect) (Arquiteto de Dados) 
  - [Data Engineer](../docs/perfis.md#data-engineer)(Engenheiro de Dados)
  - [Data Scientist](../docs/perfis.md#data-scientist) (Cientista de Dados)
  - [Platform Engineer](../docs/perfis.md#platform-engineer) (Engenheiro de Plataforma)  
  - [Data Administrator](../docs/perfis.md#data-administrator) (Administrador de Dados)
  - [Analytics Engineer](../docs/perfis.md#analytics-engineer) (Engenheiro de Analytics)
 

# Modo Old School
Antes de avançarmos para os métodos mais atuais, vamos entender o passado. Começando pelo Hadoop e Hive. 

Hadoop é um FileSystem Distribuído, ele garante a disponibilidade do arquivo pois o mesmo estará distribuído em várias outras máquinas.

## O passado

Quando o Big Data nasceu, não era usando SQL para se extrair os dados.

```bash
 grep -E ';M;' quickstart/dim_pessoas.csv

 cat quickstart/dim_pessoas.csv | grep -oE 'M|F' | sort | uniq -c

 awk -F';' 'NR>1 {split($5, d, "-"); idade=2025-d[1]; if (idade >= 18 && idade <= 40) print $4}' quickstart/dim_pessoas.csv | sort | uniq -c

 awk -F';' 'NR>1 {split($5, d, "-"); idade=2025-d[1]; if (idade >= 18 && idade <= 40) print $0}' quickstart/dim_pessoas.csv
```

> Repare na segunda linha: ela devolve **12 F e 13 M**, mas o arquivo tem 20 pessoas, **10 e 10**. O `grep` não sabe o que é uma coluna: ele conta também as letras dos nomes. O `awk` sabe: `awk -F';' 'NR>1 {print $4}' quickstart/dim_pessoas.csv | sort | uniq -c`.

## MapReduce 

Ver arquivo `quickstart/mapreduce.java`

## HIVE

O Hive foi criado usando a linguagem HQL, ele veio para ser parecido com o SQL.


### Movendo dados do DW para dentro do HDFS
Vamos usar o MINIO no luhar do HDFS, mas a ideia é a mesma. Ser um armazenamento distribuído.

```bash
 docker exec -it postgres_olap bash
```

Iremos extrair os dados do nosso ambiente DW e enviaremos para o MINIO.

```bash
psql -U sudoers -d liga_sudoers_dw  -c 'COPY (SELECT * FROM dim_pessoas) TO STDOUT WITH (FORMAT csv, HEADER true, DELIMITER ";");' > /tmp/dim_pessoas.csv
```

pass: `sudoers`


Vamos jogar o dim_pessoas.csv para dentro do armazenamento distribuído.

```bash
docker exec -it minio bash
```

```bash
mc cp /home/dim_pessoas.csv  local/raw/dim_pessoas/dim_pessoas.csv
```

> O `mc cp` sobe o `dim_pessoas.csv` que já vem no repositório (20 pessoas): a pasta
> `quickstart/` aparece como `/home` dentro do container do MinIO. O arquivo que você gerou
> em `/tmp`, no `postgres_olap`, mostra como se extrai do DW, e não é o que sobe.


## Spark-SQL
Vamos usar o Minio como armazenamento no lugar do HDFS (Hadoop) e o Spark-SQL no lugar do Hive, porém os comandos são bem parecidos.

```bash
docker exec -it spark bash
```


```bash
spark-sql
```

### Criando tabelas
Vamos criar algumas tabelas no modo old. 
```bash
spark-sql (default)> CREATE SCHEMA raw;
spark-sql (default)> use raw;
spark-sql (raw)> CREATE EXTERNAL TABLE dim_pessoas (
    sk_pessoa STRING,
    id STRING,
    nome STRING, 
    sexo STRING, 
    dt_nasc STRING,
    created_at STRING,
    updated_at STRING
)
ROW FORMAT DELIMITED
FIELDS TERMINATED BY ';'
STORED AS TEXTFILE
LOCATION 's3a://raw/dim_pessoas/'
TBLPROPERTIES ("skip.header.line.count"="1");
```

### Vendo os dados da tabela
```bash
spark-sql (raw)> SELECT * FROM dim_pessoas;
```

> Vêm **21 linhas** para 20 pessoas: a primeira é o cabeçalho do CSV. O Spark não obedece ao
> `skip.header.line.count` desta tabela.

### Desafio
* Insira arquivos .log e tente usar REGEX para extrair as informações de cada coluna.

## ✅ Confira a etapa

No seu terminal (fora dos containers), na pasta do repositório:

```bash
make conferir e=1
```

```
Conferindo a etapa 1 - Modo old school (quickstart/README.md)

  ✅ dim_pessoas.csv no armazenamento distribuído: s3a://raw/dim_pessoas/ (21 linhas)
  ✅ catálogo do Spark, schema raw: dim_pessoas

✅ Etapa 1 conferida.
```

Saiu algum ❌? O texto entre parênteses diz qual trecho deste roteiro resolve.

# 👉 Continue no [delta_lake/README.md](../delta_lake/README.md)