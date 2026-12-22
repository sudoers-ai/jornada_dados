#!/usr/bin/env bash
# ==========================================================================
# esperar.sh - (manutencao) espera os dois PostgreSQL, o MinIO e o Spark
# responderem antes de uma prova. Logo depois do make subir os bancos ainda
# estao carregando: -h 127.0.0.1 so responde quando a carga inicial terminou.
# ==========================================================================
set -uo pipefail
cd "$(dirname "$0")/.." && . scripts/comum.sh
for _ in $(seq 1 "${TENTATIVAS:-90}"); do
  dex postgres_oltp pg_isready -q -h 127.0.0.1 && dex postgres_olap pg_isready -q -h 127.0.0.1 \
    && mc_ ls c/ >/dev/null && dex spark spark-sql -S -e 'SELECT 1' >/dev/null && exit 0
  sleep 2
done
erro "os servicos nao responderam a tempo: veja make status e make logs s=NOME"
exit 1
