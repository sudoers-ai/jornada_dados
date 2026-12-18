#!/usr/bin/env bash
# ==========================================================================
# Roda o dbt no container spark do mesmo jeito que a DAG dbt_run_dag
# (airflow_dags/run_dbt.py): uma camada por vez, com DBT_SCHEMA = a camada.
#
#   bash scripts/dbt.sh                 bronze, silver e gold, nessa ordem
#   bash scripts/dbt.sh gold            so a gold
#   bash scripts/dbt.sh bronze silver   as camadas que voce escolher
#
# O make dbt (e make dbt m=gold) chama este script. A ultima linha diz se a
# carga passou ou em que camada parou. Pede a etapa 4 (o dbt instalado).
# ==========================================================================
set -uo pipefail
cd "$(dirname "$0")/.." && . scripts/comum.sh

camadas="${*:-bronze silver gold}"
for c in $camadas; do
  case "$c" in bronze|silver|gold) ;; *) erro "camada desconhecida: $c (use bronze, silver ou gold)"; exit 2 ;; esac
done
no_ar spark || { erro "o container spark está fora do ar. Rode: make subir"; exit 3; }
if dex spark pgrep -f SparkSQLCLIDriver >/dev/null; then
  erro "há um spark-sql aberto em outro terminal: o catálogo do Spark aceita uma sessão por vez. Saia dele (exit;) e rode de novo."
  exit 3
fi

for c in $camadas; do
  echo -e "${N}dbt run --select models/$c${F}  ${C}(DBT_SCHEMA=$c, como a tarefa dbt_$c da DAG)${F}"
  # o mesmo comando da tarefa da DAG; o grep tira os avisos do Spark
  LIMITE=900 dex -e DBT_SCHEMA="$c" -e DBT_LOG_PATH=/tmp/dbt_logs/dbt.log spark bash -lc '
      set -euo pipefail
      mkdir -p /tmp/dbt_logs /tmp/target
      export PATH="/.local/bin:$PATH"
      dbt run \
        --select models/'"$c"' \
        --project-dir /usr/app \
        --profiles-dir /usr/app \
        --log-path /tmp/dbt_logs/dbt.log \
        --target-path /tmp/target
    ' 2>&1 | grep -v -E ' (WARN|INFO) |Scaling row group|\[Stage [0-9]|^\s*$'
  status=${PIPESTATUS[0]}
  if [ "$status" != 0 ]; then
    motivo=$(LIMITE=20 dex spark python3 -c '
import json
r = json.load(open("/tmp/target/run_results.json"))
print(", ".join(x["unique_id"].split(".")[-1] for x in r["results"] if x["status"] in ("error", "fail")))' 2>/dev/null)
    echo
    erro "a camada $c falhou${motivo:+ no modelo $motivo} (o erro está acima; o log inteiro fica no container spark, em /tmp/dbt_logs/)"
    exit 1
  fi
done
echo
ok "carga ($camadas) sem erro"
