

# 🧪 Desafios da Jornada

Escolha seu nível. Cada desafio tem **tarefas**, **evidências** (o que comprova que deu certo) e **entregáveis** (o que você vai postar/commitar). **Não é necessário alterar nenhum código do projeto**.

- [Nível Júnior](#nivel-junior) — ponta a ponta funcional (base)
- [Nível Pleno](#nivel-pleno) — CDC, orquestração e qualidade
- [Nível Sênior](#nivel-senior) — confiabilidade, performance e governança

> **Dica:** conclua o Júnior antes, mesmo que você seja avançado. Isso garante que todo o ambiente está consistente.

<a id="nivel-junior"></a>
## 🔹 Nível Júnior — “Ponta a ponta funcional (base)”

**Foco:** subir a stack, gerar dados, validar camadas e achar pedidos fora do padrão.

**Tarefas**

1. Subir a stack com `docker compose up --build`.
2. Criar buckets `raw/trusted/refined` e deixá-los públicos.
3. Conferir a base histórica, que já vem carregada (`make conferir e=0`).
4. Rodar `airflow_dags/liga_sudoers_streaming.py` e confirmar chegada contínua.
5. Executar DBT e verificar as materializações em Delta (bronze, silver e gold, no MinIO).
6. Ler dados no Spark (read simples) e confirmar schema + count.
7. Achar, com SQL, pedidos fora do padrão: geohash fora de SP/MG/RJ e dispositivo diferente do habitual do cliente. Nenhuma tabela marca a fraude: **a regra é sua** (os geohashes de cada estado estão no [README](../README.md)).

**Evidências mínimas**

* Screenshot da UI do MinIO com `raw/trusted/refined` e objetos recentes.
* Saída do `dbt run` com “Completed successfully” (o log fica dentro do container `spark`, em `/tmp/dbt_logs/`).
* Saída de CLI (ou print) com contagem de linhas em `refined`.
* 2 exemplos de pedidos fora do padrão (um por regra) e a consulta que os encontrou.

**Entregáveis**

* `CHECKLIST_JUNIOR.md`: uma cópia do [checklist](../docs/checklist.md) com os seus itens marcados.
* 3–5 prints com legendas (“o que estou provando aqui?”).


---

<a id="nivel-pleno"></a>
## 🔸 Nível Pleno — “CDC, orquestração e qualidade”

**Foco:** CDC funcional, transformação incremental e uma orquestração simples.

**Tarefas**

1. Validar Debezium publicando em Kafka (gerar alteração real no Postgres e ver o evento).
2. Criar **um modelo dbt incremental** simples (sem alterar o que já existe) e adicionar **um teste** (ex.: `not null` ou `unique` em chave).
3. Orquestrar **um mini-pipeline no Airflow**: ingestão → dbt → checagem (dummy/sensor).
4. Expor uma **consulta da taxa de pedidos fora do padrão por estado** (pode ser SQL simples no DW). Não há coluna de UF: derive o estado dos três primeiros caracteres do geohash e agrupe o que não for SP, MG ou RJ como “fora da área”.
5. Documentar **pontos de falha** e **recuperação** (ex.: “se Kafka cair, o que reprocesso?”).

**Evidências mínimas**

* Log do conector Debezium “RUNNING” e tópico com mensagens novas.
* Resultado do `dbt test` com sucesso.
* DAG no Airflow “verde” (print da execução).
* Resultado da consulta (tabela pequena: estado vs % de pedidos fora do padrão).

**Entregáveis**

* `RELATORIO_PLENO.md` com:

  * Passos executados
  * Evidências (prints)
  * Consulta usada
  * 3 riscos + plano de mitigação curto

---

<a id="nivel-senior"></a>
## 🟣 Nível Sênior — “Confiabilidade, performance e governança”

**Foco:** robustez, reprocessamento e boas práticas de DataOps.

**Tarefas**

1. Otimizar um job Spark (ex.: particionamento e/ou `checkpointing`) **sem alterar lógica de negócio**. Documentar trade-offs.
2. Introduzir **verificações de qualidade** no fluxo (ex.: contagem mínima por partição, ou expectativas simples antes de promover `trusted → refined`).
3. Especificar (em Markdown) um **plano de reprocessamento** e **exactly-once-like** (nível conceitual + passos operacionais com o que temos).
4. Propor (em Markdown) uma **estratégia SCD Tipo 2** para 1 dimensão (sem mexer no código do aluno): desenho, colunas técnicas, impacto no dbt.
5. Esboçar indicadores de **observabilidade** (ex.: latência por estágio, % de linhas inválidas, falhas por DAG).

**Evidências mínimas**

* Print/trecho de log do Spark mostrando particionamento/throughput melhor (ou justificativa técnica se não cabe em máquina local).
* Tabela de checagens de qualidade aplicadas e resultados.
* Documentos `.md` com os planos (reprocessamento, SCD2, observabilidade).

**Entregáveis**

* `ARQUITETURA_SENIOR.md` com:

  * Otimizações e porque
  * Plano de reprocessamento
  * SCD2 (desenho + colunas)
  * Indicadores e alarmes propostos

---




