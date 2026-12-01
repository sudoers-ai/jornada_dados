#!/usr/bin/env bash
# ==========================================================================
# make verificar - confere o terreno ANTES de subir a stack: Docker, Compose
# v2, portas, memoria e containers de outro projeto com o mesmo nome. So le.
# ==========================================================================
set -uo pipefail
cd "$(dirname "$0")/.." && . scripts/comum.sh
erros=0
falha() { erro "$*"; erros=$((erros + 1)); }

echo
echo -e "${N}Conferindo o ambiente${F}"
echo

if ! command -v docker >/dev/null 2>&1; then
  falha "Docker não encontrado. Siga docs/linux.md ou docs/windows.md"
  echo; exit 1
fi
if ! docker info >/dev/null 2>&1; then
  falha "O Docker está instalado, mas não responde. Ele está aberto? (no Linux: sudo systemctl start docker)"
  echo; exit 1
fi
ok "Docker respondendo ($(docker --version | awk '{print $3}' | tr -d ','))"

if docker compose version >/dev/null 2>&1; then
  ok "Docker Compose v2 ($(docker compose version --short 2>/dev/null))"
else
  falha "Falta o Docker Compose v2. O comando é 'docker compose' (com espaço), não 'docker-compose'."
  echo "       Linux: sudo apt install docker-compose-v2 (Docker do Ubuntu) ou docker-compose-plugin (Docker instalado pelo site da Docker)"
  echo; exit 1
fi

projeto=$(docker compose config 2>/dev/null | sed -n 's/^name: *//p' | head -1)

# o container e deste projeto, de outro, ou nao existe?
dono() {
  local p
  p=$(docker inspect -f '{{index .Config.Labels "com.docker.compose.project"}}' "$1" 2>/dev/null | tr -d '[:space:]')
  [ "$(estado "$1")" = ausente ] && { echo ausente; return; }
  [ "$p" = "$projeto" ] && echo meu || echo outro
}

for c in $SERVICOS; do
  if [ "$(dono "$c")" = outro ]; then
    falha "já existe um container chamado $c, de outro projeto."
    echo "       Os nomes desta trilha são fixos. Se ele é de um clone antigo, entre na pasta dele e rode make parar e docker compose down."
    echo "       (o docker compose down apaga o catálogo do Spark e os conectores daquele clone: veja o README, \"O que sobrevive quando eu desligo?\")"
  fi
done

porta_ocupada() {
  if command -v ss >/dev/null 2>&1; then ss -ltn 2>/dev/null | awk '{print $4}' | grep -qE "[:.]$1\$"
  elif command -v lsof >/dev/null 2>&1; then lsof -iTCP:"$1" -sTCP:LISTEN >/dev/null 2>&1
  else (exec 3<>"/dev/tcp/127.0.0.1/$1") >/dev/null 2>&1; fi
}

conferir_porta() {   # porta, para que serve, container
  if [ "$(dono "$3")" = meu ] && no_ar "$3"; then ok "porta $1 ($2) em uso pelo próprio $3 — já está no ar"
  elif [ "$(dono "$3")" = outro ] && no_ar "$3"; then :   # ja acusado acima, pelo nome
  elif porta_ocupada "$1"; then
    falha "porta $1 ($2) está ocupada por outro programa. Pare-o e confira de novo."
  else ok "porta $1 livre ($2)"; fi
}
conferir_porta 5432 "PostgreSQL transacional" postgres_oltp
conferir_porta 5433 "PostgreSQL do DW"        postgres_olap
conferir_porta 9000 "MinIO"                   minio
conferir_porta 9001 "console do MinIO"        minio
conferir_porta 7077 "Spark"                   spark
conferir_porta 8081 "tela do Spark"           spark
conferir_porta 8085 "Spark"                   spark
conferir_porta 2181 "ZooKeeper"               zookeeper
conferir_porta 9092 "Kafka"                   kafka
conferir_porta 8083 "Debezium"                debezium
conferir_porta 8080 "Airflow"                 airflow

# so os geradores de dados (streaming) usam estas bibliotecas, na sua maquina
py=python3; [ -x "$HOME/.venv-jornada/bin/python" ] && py="$HOME/.venv-jornada/bin/python"
if "$py" -c 'import psycopg2, faker' >/dev/null 2>&1; then ok "Python com psycopg2 e Faker"
else aviso "não achei psycopg2 e Faker no Python. Só o streaming usa: veja docs/linux.md ou docs/windows.md"; fi

mem_gb=$(( $(docker info --format '{{.MemTotal}}' 2>/dev/null || echo 0) / 1024 / 1024 / 1024 ))
if [ "$mem_gb" -ge 8 ]; then ok "memória disponível para o Docker: ${mem_gb} GB"
elif [ "$mem_gb" -ge 6 ]; then aviso "memória disponível para o Docker: ${mem_gb} GB. Feche o que não estiver usando: são 8 serviços."
else aviso "memória para o Docker abaixo de 6 GB. A stack pode não subir inteira: aumente em Docker Desktop > Settings > Resources."; fi

echo
if [ "$erros" -gt 0 ]; then
  echo -e "${R}${erros} problema(s) acima.${F} Corrija e rode ${N}make verificar${F} de novo."
  echo "Dúvidas: docs/faq.md"
  echo; exit 1
fi
echo -e "${V}Tudo certo.${F} Próximo passo: ${N}make subir${F}"
echo
