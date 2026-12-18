#!/usr/bin/env bash
# ==========================================================================
# trilha_referencia.sh - (manutencao / prova publica) aplica o GABARITO
# PUBLICO da trilha guiada, so o suficiente para os chamados do dia a dia
# ABRIREM. Nao ha solucao de chamado aqui: as solucoes sao privadas.
#
# Os chamados exigem a trilha feita so para abrir (cenarios/README.md):
#   j1        -> etapa 3 (o conector postgres-connector-pessoas rodando)
#   p1,p2,p3  -> etapa 4 (o dbt instalado e as camadas bronze, silver, gold)
#   s1,s2     -> os buckets do Data Lake (etapa 0)
# Este script aplica as etapas 0, 3 e 4. E idempotente: rodar de novo nao
# estraga nada. Roda DENTRO dos containers (docker exec); so le o ambiente.
#
# E usado pelo make testar-sem-solucao (prova publica) depois de provar que
# as etapas reprovam sem nada feito, e pelo make testar-com-solucao.
# ==========================================================================
set -uo pipefail
cd "$(dirname "$0")/.." && . scripts/comum.sh

passo() { echo -e "  ${N}» $*${F}"; }

precisa_ref() {
  local s fora=""
  for s in "$@"; do no_ar "$s" || fora="$fora $s"; done
  [ -z "$fora" ] && return 0
  erro "trilha de referencia: fora do ar:$fora. Rode: make subir"; exit 1
}
precisa_ref postgres_oltp postgres_olap minio spark kafka debezium

# espera o PostgreSQL, o MinIO e o Spark responderem (o subir leva cerca de 1 minuto)
passo "esperando os servicos responderem"
for i in $(seq 1 60); do
  [ "$(oltp 'SELECT 1')" = 1 ] && mc_ ls c/ >/dev/null 2>&1 &&     dex spark spark-sql -S -e 'SELECT 1' >/dev/null 2>&1 && break
  sleep 3
done

# ----------------------------------------------------------------- etapa 0
passo "etapa 0: buckets do Data Lake no MinIO"
for b in raw trusted refined bronze silver gold; do
  mc_ mb --ignore-existing "c/$b" >/dev/null || { erro "nao criei o bucket $b"; exit 1; }
done
for b in bronze silver gold; do mc_ anonymous set public "c/$b" >/dev/null 2>&1 || true; done

# ----------------------------------------------------------------- etapa 3 (CDC)
passo "etapa 3: CDC (publicacao, usuario debezium e conectores)"
oltp "SELECT 1 FROM pg_publication WHERE pubname='pessoas_pub'" | grep -q 1 \
  || oltp "CREATE PUBLICATION pessoas_pub FOR TABLE pessoas" >/dev/null
oltp "SELECT 1 FROM pg_roles WHERE rolname='debezium'" | grep -q 1 \
  || oltp "CREATE USER debezium WITH REPLICATION PASSWORD 'sudoers'" >/dev/null
oltp "GRANT SELECT ON pessoas TO debezium" >/dev/null

registra() {  # registra <nome> <arquivo.json>
  local nome="$1" arq="$2"
  [ "$(conector "$nome")" = AUSENTE ] || return 0
  dex debezium bash -c "cd /home && curl -s -o /dev/null -X POST -H 'Content-Type:application/json' --data @$arq http://debezium:8083/connectors/" || true
}
registra postgres-connector-pessoas debezium-postgres.json
sleep 6
registra minio-sink-connector minio-sink.json

esperar_conector() {  # esperar_conector <nome>
  local i
  for i in $(seq 1 30); do [ "$(conector "$1")" = RUNNING ] && return 0; sleep 2; done
  erro "conector $1 nao ficou RUNNING"; return 1
}
esperar_conector postgres-connector-pessoas || exit 1
esperar_conector minio-sink-connector || exit 1

# garante mutacoes (update) para o CDC capturar alem da carga inicial
oltp "UPDATE pessoas SET nome = nome WHERE id <= 30" >/dev/null
sleep 8

# a tabela externa do CDC no catalogo do Spark (raw.pessoas_cdc)
docker exec -i spark bash -c 'cat > /tmp/ref_cdc.sql && spark-sql -S -f /tmp/ref_cdc.sql >/dev/null 2>&1' <<'SQL'
CREATE DATABASE IF NOT EXISTS raw;
CREATE TABLE IF NOT EXISTS raw.pessoas_cdc USING JSON LOCATION 's3a://raw/topics/liga_sudoers.public.pessoas/';
MSCK REPAIR TABLE raw.pessoas_cdc;
SQL

# ----------------------------------------------------------------- etapa 4 (dbt)
passo "etapa 4: esquemas, federacao do OLTP e dbt (bronze, silver, gold)"
docker exec -i spark bash -c 'cat > /tmp/ref_oltp.sql && spark-sql -S -f /tmp/ref_oltp.sql >/dev/null 2>&1' <<'SQL'
CREATE SCHEMA IF NOT EXISTS bronze;
CREATE SCHEMA IF NOT EXISTS silver;
CREATE SCHEMA IF NOT EXISTS gold;
CREATE SCHEMA IF NOT EXISTS oltp;
CREATE TABLE IF NOT EXISTS oltp.pessoas USING jdbc OPTIONS (url 'jdbc:postgresql://postgres_oltp:5432/liga_sudoers', driver 'org.postgresql.Driver', dbtable 'pessoas', user 'sudoers', password 'sudoers');
CREATE TABLE IF NOT EXISTS oltp.categorias USING jdbc OPTIONS (url 'jdbc:postgresql://postgres_oltp:5432/liga_sudoers', driver 'org.postgresql.Driver', dbtable 'categorias', user 'sudoers', password 'sudoers');
CREATE TABLE IF NOT EXISTS oltp.produtos USING jdbc OPTIONS (url 'jdbc:postgresql://postgres_oltp:5432/liga_sudoers', driver 'org.postgresql.Driver', dbtable 'produtos', user 'sudoers', password 'sudoers');
CREATE TABLE IF NOT EXISTS oltp.pedidos USING jdbc OPTIONS (url 'jdbc:postgresql://postgres_oltp:5432/liga_sudoers', driver 'org.postgresql.Driver', dbtable 'pedidos', user 'sudoers', password 'sudoers');
CREATE TABLE IF NOT EXISTS oltp.itens_pedidos USING jdbc OPTIONS (url 'jdbc:postgresql://postgres_oltp:5432/liga_sudoers', driver 'org.postgresql.Driver', dbtable 'itens_pedidos', user 'sudoers', password 'sudoers');
CREATE TABLE IF NOT EXISTS oltp.auditoria_pedidos USING jdbc OPTIONS (url 'jdbc:postgresql://postgres_oltp:5432/liga_sudoers', driver 'org.postgresql.Driver', dbtable 'auditoria_pedidos', user 'sudoers', password 'sudoers');
SQL

# instala o dbt no container spark (versoes fixas do roteiro), se ainda nao tem
if ! dex spark bash -c 'export PATH=/.local/bin:~/.local/bin:$PATH; command -v dbt' >/dev/null; then
  passo "instalando o dbt no container spark (uma vez)"
  LIMITE=600 dex spark bash -c 'pip install --quiet --upgrade pip && pip install --quiet "dbt-core==1.12.7" "dbt-spark[session]==1.11.1"' \
    || { erro "nao consegui instalar o dbt no container spark"; exit 1; }
fi

# roda a carga como a DAG dbt_run_dag: bronze, silver e gold
bash scripts/dbt.sh bronze silver gold || { erro "a carga do dbt falhou"; exit 1; }

echo
ok "trilha de referencia aplicada (etapas 0, 3 e 4)"
