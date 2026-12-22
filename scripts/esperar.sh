#!/usr/bin/env bash
# ==========================================================================
# esperar.sh - (manutencao) espera os dois PostgreSQL, o MinIO e o Spark
# responderem antes de uma prova. Logo depois do make subir os bancos ainda
# estao carregando: -h 127.0.0.1 so responde quando a carga inicial terminou.
# ==========================================================================
set -uo pipefail
cd "$(dirname "$0")/.." && . scripts/comum.sh
# Numa maquina lenta o spark-sql passa de 20 s so para abrir, e o timeout nao mata o
# processo dentro do container (ele segura o catalogo): por isso os 180 s. Quem responde
# rapido segue na hora. PRAZO (segundos) limita a espera inteira.
for _ in $(seq 1 "${TENTATIVAS:-90}"); do
  dex postgres_oltp pg_isready -q -h 127.0.0.1 && dex postgres_olap pg_isready -q -h 127.0.0.1 \
    && mc_ ls c/ >/dev/null && LIMITE=180 dex spark spark-sql -S -e 'SELECT 1' >/dev/null && exit 0
  [ "$SECONDS" -lt "${PRAZO:-600}" ] || break
  sleep 2
done
erro "os servicos nao responderam a tempo: veja make status e make logs s=NOME"
exit 1
