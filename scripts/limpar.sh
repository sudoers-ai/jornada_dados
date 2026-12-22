#!/usr/bin/env bash
# ==========================================================================
# make limpar - APAGA os containers e os volumes DESTE projeto e so deles.
# Lista antes o que vai apagar e pede confirmacao.
#
#   make limpar            pergunta antes
#   make limpar SIM=1      sem perguntar (para scripts)
# ==========================================================================
set -uo pipefail
cd "$(dirname "$0")/.." && . scripts/comum.sh
projeto=$(docker compose config 2>/dev/null | sed -n 's/^name: *//p' | head -1)
if [ -z "$projeto" ]; then erro "não consegui ler o docker-compose.yml. O Docker está aberto? (make verificar)"; exit 1; fi

containers=$(docker ps -a --filter "label=com.docker.compose.project=$projeto" --format '{{.Names}}' 2>/dev/null | sort)
volumes=$(docker volume ls -q --filter "label=com.docker.compose.project=$projeto" 2>/dev/null | sort)
echo
if [ -z "$containers$volumes" ]; then
  echo "  Nada para apagar: o ambiente deste repositório não existe."
  echo; exit 0
fi
echo -e "${N}Vai ser APAGADO (sem volta):${F}"
for c in $containers; do
  case "$c" in
    spark)    o="o catálogo do spark-sql e o dbt instalado" ;;
    kafka)    o="os tópicos e os conectores" ;;
    *)        o="" ;;
  esac
  printf "  container  %-32s %s\n" "$c" "$o"
done
for v in $volumes; do
  case "$v" in
    *_postgres_oltp_data_pg16) o="o transacional e o banco do Airflow (usuário e histórico)" ;;
    *_postgres_olap_data_pg16) o="o Data Warehouse" ;;
    *_postgres_oltp_data|*_postgres_olap_data) o="banco de antes da versão nova (já sem uso)" ;;
    *_minio_data)         o="os buckets raw, trusted e refined (as tabelas Delta)" ;;
    *)                    o="" ;;
  esac
  printf "  volume     %-32s %s\n" "$v" "$o"
done
echo
echo "  Os arquivos da pasta do repositório não são apagados. No próximo make subir, a base"
echo "  histórica (5.000 pedidos) é recriada; o resto da trilha volta a ser feito."
echo "  Só quer encerrar a sessão? Use make parar: ele mantém tudo."
echo

if [ "${SIM:-}" != "1" ]; then
  read -r -p "  Para confirmar, digite APAGAR: " resposta
  if [ "$resposta" != "APAGAR" ]; then
    echo "  Nada foi apagado."; echo; exit 0
  fi
fi
# --remove-orphans: o zookeeper de antes da versão nova segura o volume antigo dele
if ! docker compose down -v --remove-orphans; then
  echo; erro "o Docker não conseguiu apagar tudo: leia a mensagem acima e rode make limpar de novo."; echo; exit 1
fi
# o down -v só apaga os volumes do compose atual: sobram os de antes da versão nova
restos=$(docker volume ls -q --filter "label=com.docker.compose.project=$projeto" 2>/dev/null)
if [ -n "$restos" ] && ! docker volume rm $restos >/dev/null; then
  echo; erro "o Docker não conseguiu apagar os volumes antigos ($restos): rode make limpar de novo."; echo; exit 1
fi
echo
ok "ambiente apagado. Para recomeçar: make subir"
echo
