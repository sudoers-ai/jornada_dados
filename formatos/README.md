# 📦 Etapa 6 — Formatos de arquivo: CSV, JSON e Parquet

> ⬅️ [README principal](../README.md) · vem **depois** da etapa 5 (Airflow).

Até aqui você moveu o dado pela arquitetura sem pensar muito em **como** ele é
gravado em disco. Nesta etapa você grava **os mesmos dados** (a `fato_pedidos`,
com mais de 15 mil linhas) em **três formatos** — CSV, JSON e Parquet — e
compara duas coisas: **o tamanho** que cada um ocupa no lake e **como o Spark lê**
cada um. É a diferença entre um formato de **texto** (CSV, JSON) e um formato
**colunar e comprimido** (Parquet), que é o que o lake usa de verdade.

> **Esta etapa conta para a nota.** No fim, o `make conferir e=6` só passa com os
> três arquivos que **você** gravou no lake.

<!-- videos:inicio -->
## 🎬 Vídeos desta etapa

- [Dado não estruturado também tem valor](https://www.youtube.com/shorts/xqwtyWzLCPk) — corte rápido
- [Aula 12 - Formatos de Arquivos (Hudi, Delta, Iceberg)](https://www.youtube.com/watch?v=uqm6x2mjJuA)
- [Aula 11 - Delta parquet](https://www.youtube.com/watch?v=oZlhQDpP2o0)
<!-- videos:fim -->

## Antes de começar

Esta etapa usa só o **MinIO**, o **Spark** e o **PostgreSQL analítico**
(`postgres_olap`, a origem dos dados). Se ainda não estão no ar:

```bash
make subir
make status
```

A etapa grava tudo dentro do bucket `refined`, que você já criou na etapa 0, na
pasta `formatos/`.

## 1) Ter os dados à mão no Spark

**Por quê:** para gravar `fato_pedidos` nos três formatos, o Spark primeiro
precisa enxergar essa tabela. Vamos lê-la direto do DW (`postgres_olap`), como
você fez na etapa 2, numa tabela federada. Assim a etapa funciona mesmo que o
catálogo do Spark tenha sido recriado.

Entre no container do Spark e abra o `spark-sql`:

```bash
docker exec -it spark bash
spark-sql
```

Crie um schema só para esta etapa e a tabela federada:

```sql
CREATE SCHEMA IF NOT EXISTS formatos;
USE formatos;

CREATE TABLE IF NOT EXISTS fato_pedidos_src
USING jdbc
OPTIONS (
    url "jdbc:postgresql://postgres_olap:5432/liga_sudoers_dw",
    driver "org.postgresql.Driver",
    dbtable "fato_pedidos",
    user "sudoers",
    password "sudoers"
);

SELECT count(*) FROM fato_pedidos_src;
```

**Saída esperada:** um número grande (mais de 15 mil). É a quantidade de pedidos
que vamos gravar em cada formato.

**Se der errado:** se vier `0` ou erro de conexão, o `postgres_olap` pode não
estar no ar (`make status`) ou a base histórica não foi carregada
(`make conferir e=0`).

## 2) Gravar os mesmos dados nos três formatos

**Por quê:** o `INSERT OVERWRITE DIRECTORY` manda o Spark escrever o resultado da
consulta numa pasta do lake, no formato que você escolher em `USING`. Como a
consulta é a mesma (`SELECT * FROM fato_pedidos_src`), os **dados** são
idênticos nos três — só muda o **formato** do arquivo.

Ainda no `spark-sql`:

```sql
INSERT OVERWRITE DIRECTORY 's3a://refined/formatos/csv'
USING csv OPTIONS (header 'true')
SELECT * FROM formatos.fato_pedidos_src;

INSERT OVERWRITE DIRECTORY 's3a://refined/formatos/json'
USING json
SELECT * FROM formatos.fato_pedidos_src;

INSERT OVERWRITE DIRECTORY 's3a://refined/formatos/parquet'
USING parquet
SELECT * FROM formatos.fato_pedidos_src;
```

**Saída esperada:** cada comando termina sem erro (o `spark-sql` volta para o
`spark-sql (formatos)>`). O Spark grava, em cada pasta, um ou mais arquivos de
parte (`part-00000-...`) com a extensão do formato: `.csv`, `.json` e
`.parquet`.

**Se der errado:** `PATH ... already exists` não acontece com `OVERWRITE` (ele
sobrescreve). Um erro de permissão no MinIO costuma ser bucket que não é público
(`mc anonymous set public local/refined`, na seção Modo Terminal do README).

Saia do `spark-sql` (`exit;`) e do container (`exit`).

## 3) Comparar o tamanho no lake

**Por quê:** é aqui que a diferença aparece. O Parquet é **colunar e
comprimido**; o JSON repete o nome de cada campo em **toda** linha; o CSV é texto
puro, sem os nomes, mas sem compressão.

Entre no MinIO e meça cada pasta:

```bash
docker exec -it minio sh
mc alias set local http://minio:9000 sudoers123 sudoers1234
mc du local/refined/formatos/csv
mc du local/refined/formatos/json
mc du local/refined/formatos/parquet
```

**Saída esperada (a ordem, não os números exatos):** o **JSON** é o maior, o
**CSV** fica no meio e o **Parquet** é o **menor** — costuma ser várias vezes
menor que o JSON. Esse é o motivo de o lake guardar os dados em Parquet (e Delta,
que é Parquet com um log de transações, como você viu na etapa 2).

**Se der errado:** `mc du` sem nada quer dizer pasta vazia — volte ao passo 2.

## 4) Comparar a leitura

**Por quê:** o formato também muda **como** o Spark lê. No Parquet, o Spark lê só
as colunas que a consulta pede e já conhece os tipos; no CSV e no JSON, ele lê o
arquivo inteiro como texto e adivinha os tipos.

Volte ao `spark-sql` (`docker exec -it spark bash` e `spark-sql`) e conte as
linhas lendo cada pasta direto pelo caminho:

```sql
SELECT count(*) FROM parquet.`s3a://refined/formatos/parquet`;
SELECT count(*) FROM json.`s3a://refined/formatos/json`;
CREATE TEMPORARY VIEW csv_lido USING csv OPTIONS (path 's3a://refined/formatos/csv', header 'true');
SELECT count(*) FROM csv_lido;
```

**Saída esperada:** as três contagens são iguais (os mesmos dados). Repare que a
do Parquet volta na hora: ele guarda a contagem nos metadados e nem precisa abrir
os dados.

## ✅ Confira a etapa

No seu terminal (fora dos containers), na pasta do repositório:

```bash
make conferir e=6
```

```
Conferindo a etapa 6 - Formatos de arquivo: CSV, JSON e Parquet (formatos/README.md)

  ✅ formato CSV: arquivo .csv em s3a://refined/formatos/csv/
  ✅ formato JSON: arquivo .json em s3a://refined/formatos/json/
  ✅ formato Parquet: arquivo .parquet em s3a://refined/formatos/parquet/

✅ Etapa 6 conferida.
```

Saiu algum ❌? O texto entre parênteses diz qual trecho deste roteiro resolve.

# 👉 Continue no [plataforma/README.md](../plataforma/README.md)
