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

  * **Carga histórica** — já vem pronta: na primeira subida, o `docker compose up` carrega o transacional (15.271 pedidos) e o DW. Confira com `make conferir e=0`.

<!-- videos:inicio -->
## 🎬 Vídeos desta etapa

- [Aula 20 - Introdução ao Airflow](https://www.youtube.com/watch?v=teOaGidr4a8)
- [Aula 16 - Airflow](https://www.youtube.com/watch?v=PjfHY-EWuZs)
- [Data Modeling 01 - Introdução ao ambiente](https://www.youtube.com/watch?v=Kc-mmy8eMcA)
<!-- videos:fim -->


## Estrutura da Fraude (simulada)

Os geradores **simulam** a fraude; nenhuma tabela deste repositório a marca. O dbt leva os pedidos do transacional para o Delta Lake, o ambiente analítico, e o modelo que aponta a fraude é treinado, com outros dados, no [jornada_dados_ml](https://github.com/sudoers-ai/jornada_dados_ml).

* **Geohash (Lat/Lon):** o pedido é feito numa posição fora dos estados de SP, MG e RJ.
* **Dispositivo:** o pedido é feito num aparelho diferente do habitual da pessoa. Ou seja, ela sempre comprou com um Samsung e agora comprou com um Nokia.


## Perfil e responsabilidades

Perfis de profissionais e suas responsabilidades no dia a dia dos processos mostrados.
 
  - [Data Engineer](../docs/perfis.md#data-engineer)(Engenheiro de Dados)
  - [Platform Engineer](../docs/perfis.md#platform-engineer) (Engenheiro de Plataforma)    
  - [BI Analyst](../docs/perfis.md#data-analyst) (Analista de BI)
  - [Data Administrator](../docs/perfis.md#data-administrator) (Administrador de Dados)
  - [DevOps Engineer](../docs/perfis.md#devops-engineer) (Engenheiro de DevOps)
  - [Analytics Engineer](../docs/perfis.md#analytics-engineer) (Engenheiro de Analytics)

## Como Executar

### Iniciar Docker pela primeira vez (somente a primeira vez que rodar o processo)
Logando no container para configurar o usuário.
```bash
docker exec -it airflow /bin/bash
```

### Configurar o usuário do Airflow
Criar o usuário no airflow
```bash
airflow users create \
    --username liga_sudoers \
    --firstname Liga \
    --lastname Sudoers \
    --role Admin \
    --email contato@sudoers.com.br \
    --password *liga01
```
## Acessar o Airflow (Sudoers)
### Listas Dags
```bash
airflow dags list
```

Ativar o schedule para rodar as dags conforme agendamento.
```bash
airflow scheduler
```

Para rodar uma DAGs agendada, primeiro vamos tirar ela da pausa.
```bash
airflow dags unpause dbt_run_dag

```

Status da DAG
```bash
airflow dags list-runs -d dbt_run_dag
```

## Acessar o Airflow (Nutela)
Entre na URL abaixo, coloque o usuário e senha e rode a dag.
`localhost:8080`


### Desafio
* Use o script `liga_sudoers_streaming.py` (nesta pasta) para gerar novos dados para o fluxo do DBT
* Crie um fluxo via DBT que vá de bronze para gold, e rode-o como uma DAG. Use o fluxo de streaming para esse desafio. 

## ✅ Confira a etapa

No seu terminal (fora dos containers), na pasta do repositório:

```bash
make conferir e=5
```

```
Conferindo a etapa 5 - Orquestração com Airflow (airflow_dags/README.md)

  ✅ usuário liga_sudoers criado no Airflow
  ✅ scheduler do Airflow rodando
  ✅ DAGs carregadas sem erro de importação
  ✅ DAG dbt_run_dag ativa (fora da pausa)
  ✅ última execução da dbt_run_dag: success

✅ Etapa 5 conferida.
```

Saiu algum ❌? O texto entre parênteses diz qual trecho deste roteiro resolve.

# Fim da trilha guiada
Com a etapa 5 você fecha a trilha guiada: já dá para entender a implantação, a construção e o gerenciamento de um ambiente de Big Data de ponta a ponta. Faltam duas etapas que entram na avaliação: a **6 (formatos de arquivo)**, que conta para a nota, e a **7 (desenho da plataforma)**, que o professor avalia.

# 👉 Continue na etapa 6: [formatos/README.md](../formatos/README.md)
