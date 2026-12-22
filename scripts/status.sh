#!/usr/bin/env bash
# ==========================================================================
# Mostra os servicos e, para cada etapa da trilha, o que ja foi feito. E o
# "onde eu parei?" do comeco de cada sessao de estudo.
#
# E rapido de proposito: olha so o MinIO, o PostgreSQL e o Kafka Connect.
# O detalhe de cada etapa (com o catalogo do Spark): make conferir e=N
# ==========================================================================
set -uo pipefail
cd "$(dirname "$0")/.." && . scripts/comum.sh
marca() { if [ "$1" = t ]; then echo -ne "${V}✅${F}"; else echo -ne "${C}⬜${F}"; fi; }
sim()   { "$@" >/dev/null 2>&1 && echo t || echo f; }

echo
no_ar_n=0; linha=""
for s in $SERVICOS; do
  case "$(estado "$s")" in
    running) no_ar_n=$((no_ar_n + 1)); linha="$linha ${V}●${F} $s " ;;
    ausente) linha="$linha ${C}○${F} $s " ;;
    *)       linha="$linha ${R}●${F} $s " ;;
  esac
done
if [ "$no_ar_n" = 0 ]; then
  echo -e "  ${N}serviços${F}  ${C}nenhum no ar${F} (make subir)"; echo; exit 0
fi
echo -e "  ${N}serviços${F}  $no_ar_n de 7 no ar"
echo -e "  $linha"
[ "$no_ar_n" -lt 7 ] && echo -e "  ${C}● verde: no ar   ● vermelho: parado   ○ não criado   (make subir; motivo em make logs s=NOME)${F}"
echo

# as etapas dependem destes tres: sem eles nao ha o que mostrar
if ! no_ar minio || ! no_ar postgres_oltp; then
  echo -e "  ${A}minio e postgres_oltp precisam estar no ar para mostrar as etapas.${F}"; echo; exit 0
fi

delta_ok() {  # delta_ok bucket t1 t2 ...
  local b="$1" t; shift
  for t in "$@"; do tabela_delta "$b/$t" || return 1; done
}
af() { oltp "$1" airflow; }
conector_ok() { [ "$(conector "$1")" = RUNNING ]; }

# Cada item do resumo e calculado uma vez (t = feito, f = ainda nao): a mesma
# resposta desenha o ✅/⬜ e decide qual e a proxima etapa.
b_raw=$(sim bucket raw); b_trusted=$(sim bucket trusted); b_refined=$(sim bucket refined)
q_csv=$(sim tem_objetos raw/dim_pessoas)
d_raw=$(sim tem_objetos raw/fato_pedidos); d_trusted=$(sim tem_objetos trusted/fato_pedidos)
d_refined=$(sim tem_objetos refined/itens_by_person)
d_delta=$(sim delta_ok trusted dim_pessoas_delta dim_produtos_delta fato_pedidos_delta)
if no_ar debezium && no_ar kafka; then
  cdc_no_ar=t
  c_pub=$(sim oltp_v "SELECT EXISTS (SELECT 1 FROM pg_publication WHERE pubname = 'pessoas_pub')")
  c_origem=$(sim conector_ok postgres-connector-pessoas); c_destino=$(sim conector_ok minio-sink-connector)
  c_eventos=$(sim tem_objetos raw/topics/liga_sudoers.public.pessoas)
else
  cdc_no_ar=f; c_pub=f; c_origem=f; c_destino=f; c_eventos=f
fi
m_bronze=$(sim delta_ok bronze pessoas categorias produtos pedidos itens_pedidos auditoria_pedidos)
m_silver=$(sim delta_ok silver dim_pessoas dim_produtos fato_pedidos); m_gold=$(sim delta_ok gold itens_by_person)
a_usuario=$([ "$(af "SELECT count(*) FROM ab_user WHERE username = 'liga_sudoers'")" = 1 ] && echo t || echo f)
a_ativa=$([ "$(af "SELECT is_paused FROM dag WHERE dag_id = 'dbt_run_dag'")" = f ] && echo t || echo f)
a_executada=$([ "$(af "SELECT state FROM dag_run WHERE dag_id = 'dbt_run_dag' ORDER BY execution_date DESC LIMIT 1")" = success ] && echo t || echo f)

echo -e "  ${N}0 ambiente  ${F}  $(marca "$b_raw") bucket raw   $(marca "$b_trusted") trusted   $(marca "$b_refined") refined"
echo -e "  ${N}1 quickstart${F}  $(marca "$q_csv") dim_pessoas.csv no MinIO"
echo -e "  ${N}2 delta_lake${F}  $(marca "$d_raw") raw   $(marca "$d_trusted") trusted   $(marca "$d_refined") refined   $(marca "$d_delta") tabelas Delta"
if [ "$cdc_no_ar" = t ]; then
  echo -e "  ${N}3 debezium  ${F}  $(marca "$c_pub") publicação   $(marca "$c_origem") PostgreSQL → Kafka   $(marca "$c_destino") Kafka → MinIO   $(marca "$c_eventos") eventos no data lake"
else
  echo -e "  ${N}3 debezium  ${F}  ${C}kafka e debezium precisam estar no ar${F}"
fi
echo -e "  ${N}4 dbt       ${F}  $(marca "$m_bronze") bronze   $(marca "$m_silver") silver   $(marca "$m_gold") gold"
echo -e "  ${N}5 airflow   ${F}  $(marca "$a_usuario") usuário   $(marca "$a_ativa") DAG ativa   $(marca "$a_executada") DAG executada"
# as etapas 6 e 7 usam a mesma regua do make conferir (leem so o MinIO e o documento)
f_formatos=$(sim bash scripts/conferir.sh 6); f_desenho=$(sim bash scripts/conferir.sh 7)
echo -e "  ${N}6 formatos  ${F}  $(marca "$f_formatos") CSV, JSON e Parquet no lake"
echo -e "  ${N}7 plataforma${F}  $(marca "$f_desenho") desenho.md com as partes pedidas"
echo

# ------------------------------------------------------------ proxima etapa
# A proxima etapa a fazer e a primeira, na ordem da trilha, com algum ⬜.
todos() { local x; for x in "$@"; do [ "$x" = t ] || return 1; done; }
TITULO=("Ambiente" "Modo old school" "Data lake e Delta Lake" "CDC e streaming" "dbt e arquitetura medalhão" "Orquestração com Airflow")
ROTEIRO=("README.md (seção Modo Terminal — MinIO)" "quickstart/README.md" "delta_lake/README.md" "debezium/README.md" "dbt_project/README.md" "airflow_dags/README.md")
proxima=""
if   ! todos "$b_raw" "$b_trusted" "$b_refined";         then proxima=0
elif ! todos "$q_csv";                                   then proxima=1
elif ! todos "$d_raw" "$d_trusted" "$d_refined" "$d_delta"; then proxima=2
elif ! todos "$c_pub" "$c_origem" "$c_destino" "$c_eventos"; then proxima=3
elif ! todos "$m_bronze" "$m_silver" "$m_gold";          then proxima=4
elif ! todos "$a_usuario" "$a_ativa" "$a_executada";     then proxima=5
fi

if [ -z "$proxima" ]; then
  txt6="a etapa 6 (formatos/README.md, conta para a nota)"
  case "$f_formatos$f_desenho" in
    tt) echo -e "  ${V}🏁 Trilha concluída: etapas 0 a 7.${F} A nota da etapa 7 é do professor. Depois vêm os chamados: make cenarios"; proxima=7 ;;
    tf) echo -e "  ${V}🏁 Trilha guiada concluída.${F} Falta a etapa 7 (plataforma/README.md)"; proxima=7 ;;
    ft) echo -e "  ${V}🏁 Trilha guiada concluída.${F} Falta $txt6"; proxima=6 ;;
    *)  echo -e "  ${V}🏁 Trilha guiada concluída.${F} Faltam $txt6 e a 7 (plataforma/README.md)"; proxima=6 ;;
  esac
elif [ "$proxima" = 3 ] && [ "$cdc_no_ar" = f ]; then
  echo -e "  ${N}➡️  As etapas 0 a 2 estão feitas.${F} Para ver a etapa 3, o kafka e o debezium precisam estar no ar:"
  echo -e "     rode make subir, espere cerca de 1 minuto e rode make status de novo."
else
  echo -e "  ${N}➡️  Continue na etapa $proxima - ${TITULO[$proxima]}:${F} ${ROTEIRO[$proxima]}"
fi
echo -e "  ${C}Este resumo é rápido: ele não lê o catálogo do Spark. O detalhe de uma etapa, item por item:${F}"
echo -e "  ${C}make conferir e=$proxima   (de 0 a 7)${F}"
echo
