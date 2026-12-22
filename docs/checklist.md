# ✅ Checklist Imprimível (Aluno)

> Use este checklist para não se perder entre as etapas. Marque cada item **somente após validar a evidência** correspondente.

### 1) Preparação do ambiente

* [ ] Python 3.x instalado
* [ ] Docker + Docker Compose instalados
* [ ] Bibliotecas `psycopg2` e `Faker` instaladas
* [ ] Porta 9000 livre (MinIO)

### 2) Subir a stack

* [ ] `docker compose up --build` finalizado sem erros
* [ ] `docker compose ps` mostra os serviços como `Up` (ou `make status`: 7 de 7 no ar)
* [ ] Consigo abrir `http://localhost:9000` (UI MinIO)

### 3) MinIO básico

* [ ] Entrei no container: `docker exec -it minio sh`
* [ ] Configurei alias: `mc alias set local http://minio:9000 sudoers123 sudoers1234`
* [ ] Criei buckets: `local/raw`, `local/trusted`, `local/refined`
* [ ] Deixei públicos: `mc anonymous set public ...`
* [ ] `make conferir e=0` sem ❌

### 4) Validação via AWS CLI (opcional)

* [ ] Perfil criado `aws configure --profile minio`
* [ ] `aws s3 ls --endpoint-url http://localhost:9000 --profile minio` lista buckets
* [ ] `aws s3 ls s3://raw --endpoint-url ...` lista objetos (se houver)

### 5) Dados históricos (simulação)

* [ ] Vi a base histórica, que já vem carregada: `make conferir e=0` mostra os pedidos do transacional e as linhas do DW

### 6) CDC + Streaming

* [ ] Debezium ativo (sem erros nos logs)
* [ ] Kafka recebendo eventos (verificação por logs ou consumidor simples)
* [ ] Rodei `airflow_dags/liga_sudoers_streaming.py` e validei novos registros chegando
* [ ] `make conferir e=3` sem ❌

### 7) Transformações/Analytics

* [ ] DBT executa com sucesso (modelos materializados)
* [ ] Camadas `raw → trusted → refined` preenchidas no MinIO
* [ ] Spark lê dados e confirma schema/contagem
* [ ] `make conferir e=1`, `e=2` e `e=4` sem ❌

### 8) Pedidos fora do padrão (a fraude simulada)

* [ ] Achei, com SQL, pedidos com geohash fora de **SP/MG/RJ**
* [ ] Achei, com SQL, pedidos num **device** diferente do habitual do cliente
* [ ] Na base que veio carregada (`id_pedido` até 5000), meu resultado bate com a regra que usei: pela localização, **0,9%** dos pedidos; pelo device (diferente do mais usado pelo cliente), **3,5%**; um ou outro, **4,4%**
* [ ] No streaming (`id_pedido` acima de 5000), medi pela localização e achei perto de **2,5%** (o gerador sorteia 5%, metade device e metade localização)

### 9) (Opcional) Airflow

* [ ] DAGs aparecem na UI
* [ ] Execução orquestrada sem falhas
* [ ] `make conferir e=5` sem ❌

### 10) Chamados do dia a dia

* [ ] `make cenarios` lista os chamados do Júnior
* [ ] `make cenario c=j1` (depois da etapa 3) e `make conferir c=j1`: **Chamado j1 resolvido**
* [ ] `make conferir c=j2`: resolvido
* [ ] `make conferir c=j3`: resolvido
* [ ] `make cenarios` lista os chamados do Pleno
* [ ] `make cenario c=p1` (depois da etapa 4) e `make conferir c=p1`: **Chamado p1 resolvido**
* [ ] `make conferir c=p2`: resolvido
* [ ] `make conferir c=p3`: resolvido
* [ ] `make cenarios` lista os chamados do Sênior
* [ ] `make cenario c=s1` e `make conferir c=s1`: **Chamado s1 resolvido**
* [ ] `make conferir c=s2`: resolvido
* [ ] `make conferir c=s3`: resolvido

### 11) Formatos de arquivo — etapa 6 (conta para a nota)

* [ ] Gravei os mesmos dados em **CSV**, **JSON** e **Parquet** no lake (`s3a://refined/formatos/...`)
* [ ] Comparei o **tamanho** (`mc du`): o Parquet é o menor, o JSON o maior
* [ ] Comparei a **leitura** no Spark (as três contagens são iguais)
* [ ] `make conferir e=6` sem ❌

### 12) Desenho da plataforma — etapa 7 (o professor avalia)

* [ ] Copiei o modelo: `cp plataforma/desenho.modelo.md plataforma/desenho.md`
* [ ] Preenchi as 6 seções e troquei todos os `(preencha ...)` pelo meu texto
* [ ] `make conferir e=7` sem ❌ (o arquivo existe e tem as partes pedidas)
