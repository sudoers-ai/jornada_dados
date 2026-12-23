#!/usr/bin/env bash
# ==========================================================================
# Os chamados do dia a dia: um problema de verdade, criado no seu ambiente.
#
#   make cenario c=j1     abre o chamado j1 (cria o problema e mostra o pedido)
#   make dica c=j1        a proxima dica (sao 3: onde olhar, o que esta errado,
#                         como resolver)
#   make conferir c=j1    resolveu? sem estragar o resto?
#   make cenarios         os chamados: abertos, resolvidos e as dicas vistas
#   make cenario c=0      desfaz os chamados abertos, com os servicos de pe (os seus arquivos ficam)
#
# Cada chamado e uma pasta em cenarios/<c>/ (veja cenarios/README.md). O
# estado fica em .cenarios/, fora do git. O repositorio nao sabe de placar:
# o relogio e o placar sao da Jornada.
# ==========================================================================
set -uo pipefail
cd "$(dirname "$0")/.." && . scripts/comum.sh

ESTADO=.cenarios
ORDEM="j1 j2 j3 p1 p2 p3 s1 s2 s3"
mkdir -p "$ESTADO"

# negrito de verdade (bytes), para o sed do md(); \140 e a crase
NB=$(printf '\033[1m'); NF=$(printf '\033[0m'); CRASE=$(printf '\140')

existentes() { local c; for c in $ORDEM; do [ -f "cenarios/$c/chamado.md" ] && echo "$c"; done; return 0; }
existe()     { [ -n "$1" ] && [ -f "cenarios/$1/chamado.md" ]; }
titulo()     { sed -n 's/^# //p' "cenarios/$1/chamado.md" | head -1; }
agora()      { date +%Y-%m-%dT%H:%M:%S; }
md() {   # markdown simples, legivel no terminal
  sed -E -e '/^[[:space:]]*<!--.*-->[[:space:]]*$/d' -e "/^[[:space:]]*$CRASE$CRASE$CRASE/d" -e "s/^#+ (.*)/${NB}\1${NF}/" -e "s/\*\*([^*]+)\*\*/${NB}\1${NF}/g" \
         -e 's/^>/│/' -e 's/^/  /' "$1" | tr -d "$CRASE"
}
desconhecido() {
  echo -e "${R}❌ Chamado desconhecido: ${1:-(vazio)}.${F} Os que existem: $(existentes | tr '\n' ' ')"
  exit 1
}

# ---- o que os scripts de cada chamado (abrir.sh, desfazer.sh, conferir.sh) usam
FALHAS=""
passou() { ok "$*"; }
falhou() { erro "$*"; [ -n "$FALHAS" ] || FALHAS="$*"; }
recusa() { echo; echo -e "${R}❌ $*${F}"; exit 1; }          # falta um pre-requisito
precisa_no_ar() {
  local s fora=""
  for s in "$@"; do no_ar "$s" || fora="$fora $s"; done
  [ -z "$fora" ] || recusa "Fora do ar:$fora. Rode: make subir   (e veja: make status)"
}
# roda um arquivo .sql no DW (postgres_olap) ou no spark-sql
sql_dw()        { docker exec -i -e PGOPTIONS=--client-min-messages=warning postgres_olap psql -X -q -v ON_ERROR_STOP=1 -U sudoers -d liga_sudoers_dw < "$1"; }
spark_ocupado() { dex spark pgrep -f SparkSQLCLIDriver >/dev/null; }
spark_arquivo() { docker exec -i spark bash -c 'cat > /tmp/chamado.sql && spark-sql -S -f /tmp/chamado.sql' < "$1"; }
spark_sql()     { LIMITE=180 dex spark spark-sql -S --hiveconf hive.cli.errors.ignore=true -e "$1"; }

# ---- os chamados do dbt (p1 a p3): pedem a etapa 4 e rodam a carga como a DAG dbt_run_dag
# as tabelas do catalogo do Spark nestes schemas, uma por linha: schema.tabela
tabelas_spark() {
  local s q=""
  for s in "$@"; do q="$q SELECT '@$s'; SHOW TABLES IN $s;"; done
  spark_sql "$q" | awk '/^@/ {s = substr($1, 2); next} s != "" && NF {print s "." $1}'
}
dbt_instalado() { LIMITE=30 dex spark bash -c 'export PATH=/.local/bin:~/.local/bin:$PATH; command -v dbt' >/dev/null; }
precisa_etapa4() {
  local cat t falta=""
  dbt_instalado || recusa "Este chamado vem depois da etapa 4: o dbt precisa estar instalado no container spark (dbt_project/README.md, Instalando o DBT). Confira com: make conferir e=4"
  spark_ocupado && recusa "Há um spark-sql aberto em outro terminal. Feche-o (o catálogo do Spark aceita uma sessão por vez) e abra de novo."
  cat=" $(tabelas_spark oltp bronze silver gold | tr '\n' ' ') "
  for t in oltp.pedidos oltp.itens_pedidos oltp.produtos oltp.categorias bronze.pedidos bronze.produtos \
           silver.fato_pedidos silver.dim_produtos silver.dim_pessoas gold.itens_by_person; do
    case "$cat" in *" $t "*) ;; *) falta="$falta $t" ;; esac
  done
  [ -z "$falta" ] || recusa "Este chamado vem depois da etapa 4: falta(m) no catálogo do Spark:$falta (dbt_project/README.md). Confira com: make conferir e=4"
}
# carga "bronze silver gold": roda scripts/dbt.sh e guarda a saida em chamados/<c>.carga.log;
# quando falha, CARGA_ERRO diz em que camada e em que modelo parou
CARGA_ERRO=""
carga() {
  mkdir -p chamados
  bash scripts/dbt.sh "$@" 2>&1 | sed 's/\x1b\[[0-9;]*m//g' > "chamados/$CHAMADO.carga.log"
  if [ "${PIPESTATUS[0]}" = 0 ]; then CARGA_ERRO=""; return 0; fi
  CARGA_ERRO=$(grep -v '^\s*$' "chamados/$CHAMADO.carga.log" | tail -1 | sed 's/^ *❌ *//; s/ (o erro está acima.*//')
  return 1
}
# o status de um modelo na ultima execucao do dbt (success, error, skipped ou ausente)
dbt_status() {
  LIMITE=20 dex spark python3 -c '
import json, sys
r = json.load(open("/tmp/target/run_results.json"))
print(next((x["status"] for x in r["results"] if x["unique_id"].split(".")[-1] == sys.argv[1]), "ausente"))' "$1" || echo ausente
}
# o modelo do chamado entra no projeto do dbt (dbt_project/models/<camada>/chamados/, fora do git);
# uma versao sua, diferente da original, fica guardada em chamados/
modelo_instala() {   # modelo_instala cenarios/p1/modelo.sql dbt_project/models/gold/chamados/x.sql
  mkdir -p "$(dirname "$2")" chamados
  if [ -f "$2" ] && ! cmp -s "$1" "$2"; then
    cp "$2" "chamados/$CHAMADO.anterior.sql"
    echo -e "  ${C}A versão que você tinha de $2 ficou em chamados/$CHAMADO.anterior.sql${F}"
  fi
  cp "$1" "$2"
}
# no desfazer: o modelo sai do projeto (a DAG para de roda-lo) e vai para chamados/
modelo_guarda() {   # modelo_guarda dbt_project/models/gold/chamados/x.sql
  [ -f "$1" ] || return 0
  mkdir -p chamados
  mv "$1" "chamados/${CHAMADO}_$(basename "$1")" || { nao_desfez dbt "não saiu de $1: confira a permissão do arquivo"; return 1; }
  rmdir "$(dirname "$1")" 2>/dev/null
  echo -e "  ${C}O modelo $(basename "$1") saiu do dbt e ficou em chamados/${CHAMADO}_$(basename "$1")${F}"
}

# ---- c=0: cada passo do desfazer.sh e conferido. O que nao se confirma avisa aqui,
# e o chamado continua aberto. Os comandos abaixo podem ser repetidos sem estrago.
PENDENTE=""
nao_desfez() {   # nao_desfez <servico> <motivo>
  aviso "$CHAMADO: $1 $2"; PENDENTE=sim; return 1
}
# pg_desfaz <container> <banco> <sql>. O lock_timeout: com outra sessao segurando a
# tabela, o comando falha com aviso, em vez de ficar esperando no container. O sql vai
# numa transacao so: se o banco recusar um DROP ou DELETE, nada dele e apagado
pg_desfaz() {
  local saida erro deps
  saida=$(LIMITE=30 dex -e PGOPTIONS="-c client_min_messages=warning -c lock_timeout=10000" -e BANCO="$2" -e CONSULTA="$3" \
    "$1" sh -c 'psql -X -q -v ON_ERROR_STOP=1 -U sudoers -d "$BANCO" -c "$CONSULTA" 2>&1') && return 0
  erro=$(grep -m1 ERROR <<< "$saida")
  # quem usa o que ia sair: o DETAIL do PostgreSQL traz um "<tipo> <nome> depends on ..." por linha
  deps=$(sed -nE 's/^(DETAIL: +)?(.+) depends on .+/\2/p' <<< "$saida")
  if [ -n "$deps" ]; then
    nao_desfez "$1" "não apagou nada: há objeto(s) seu(s) que usa(m) os do chamado: $(tr '\n' ',' <<< "$deps" | sed 's/,$//; s/,/, /g')"
    como_sair "$1" "$2" "$deps"
  elif grep -q 'violates foreign key' <<< "$erro"; then
    nao_desfez "$1" "não apagou: $erro"
    echo "     Na tabela citada, apague as linhas que apontam para esse registro (ou a chave estrangeira)."
  else
    nao_desfez "$1" "não concluiu${erro:+: $erro}"
  fi
  return 1
}
# os comandos para o aluno apagar o que impede, do ultimo objeto da lista para o primeiro
# (o que usa vem antes do que e usado). Nunca CASCADE: quem apaga o que e dele e o aluno
como_sair() {   # como_sair <container> <banco> <objetos, um por linha>
  local d x cmd
  echo "     Guarde o que quiser deles e apague. Para ver a definição de uma view, rode o mesmo comando com \\d+ nome:"
  awk '{a[NR] = $0} END {for (i = NR; i; i--) print a[i]}' <<< "$3" | while read -r d; do
    case "$d" in
      "view "*) cmd="DROP VIEW ${d#view };" ;;
      "materialized view "*) cmd="DROP MATERIALIZED VIEW ${d#materialized view };" ;;
      "function "*) cmd="DROP FUNCTION ${d#function };" ;;
      "constraint "*" on table "*) x=${d#constraint }; cmd="ALTER TABLE ${x##* on table } DROP CONSTRAINT ${x%% on table *};" ;;
      *) continue ;;
    esac
    printf "       docker exec -it %s psql -U sudoers -d %s -c '%s'\n" "$1" "$2" "$cmd"
  done
}
# spark_confere "<sql>" banco...: roda o sql e, na mesma sessao, lista as tabelas dos
# bancos. So vale se a sessao chegou ao fim e o catalogo respondeu (o banco default
# aparece): o spark-sql segue em frente depois de um erro, o codigo de saida nao basta.
# Imprime banco.tabela, uma por linha, e as linhas comecadas por "=" do proprio sql
spark_confere() {
  local sql="$1" s q="" saida
  shift
  for s in "$@"; do q="$q SELECT '@$s'; SHOW TABLES IN $s;"; done
  saida=$(spark_sql "$sql; SELECT '@@bancos'; SHOW DATABASES; $q SELECT '@@fim';")
  awk '/^@@fim/ {fim = 1; next} /^@@bancos/ {s = "@"; next} /^@/ {s = substr($1, 2); next} /^=/ {print; next}
       s == "@" {if ($1 == "default") catalogo = 1; next} s != "" && NF {print s "." $1}
       END {exit !(fim && catalogo)}' <<< "$saida"
}
spark_livre() {
  spark_ocupado || return 0
  nao_desfez spark "$SPARK_EM_USO"
}
# de pe nao basta: atende <servico> diz por que ele ainda nao atende (nada, se atende)
atende() {
  local r nao="ainda não respondeu (está subindo?)"
  case "$1" in
    postgres_oltp|postgres_olap) dex "$1" pg_isready -q -h 127.0.0.1 || echo "$nao" ;;
    kafka) LIMITE=60 dex kafka /opt/kafka/bin/kafka-topics.sh --bootstrap-server kafka:9092 --list >/dev/null || echo "$nao" ;;
    debezium)
      r=$(dex debezium curl -s -m 10 -w '\n%{http_code}' http://localhost:8083/connectors)
      [ "${r##*$'\n'}" = 200 ] || echo "$nao" ;;
    minio) mc_ ls c/ >/dev/null || echo "$nao" ;;
    spark)
      if spark_ocupado; then echo "$SPARK_EM_USO"
      else spark_confere "SELECT 1" >/dev/null || echo "$SPARK_MUDO"; fi ;;
  esac
}
# usa <chamado> <servico>: a linha "# usa:" do desfazer.sh dele cita o servico?
usa() { grep -qE "^# usa:.* $2( |\$)" "cenarios/$1/desfazer.sh"; }
SPARK_MUDO="não respondeu (subindo, ou com o catálogo em uso por outra carga)"
SPARK_EM_USO="está com um spark-sql em uso: saia do que estiver aberto em outro terminal (exit;)"
# spark_apaga "<DROPs>" banco.tabela...: apaga e confere que os nomes sumiram
spark_apaga() {
  local sql="$1" t ha
  shift
  spark_livre || return 1
  ha=$(spark_confere "$sql" $(printf '%s\n' "$@" | cut -d. -f1 | sort -u)) || { nao_desfez spark "$SPARK_MUDO"; return 1; }
  for t in "$@"; do
    grep -qx "$t" <<< "$ha" && { nao_desfez spark "não apagou $t"; return 1; }
  done
  return 0
}
# minio_apaga bucket/caminho/: apaga e confere que nao sobrou nada (sem o bucket, nao ha o que apagar)
minio_apaga() {
  local sobrou
  mc_ rm --recursive --force "c/$1" >/dev/null 2>&1
  if sobrou=$(mc_ ls --recursive "c/$1"); then
    [ -z "$sobrou" ] && return 0
  elif sobrou=$(mc_ ls c/) && ! grep -q " ${1%%/*}/\$" <<< "$sobrou"; then
    return 0
  fi
  nao_desfez minio "não apagou os arquivos de $1"
}
# retoma_conector <nome>: tira da pausa e confere. Sem o conector, nao ha o que retomar
retoma_conector() {
  local api=http://localhost:8083/connectors r e i
  r=$(dex debezium curl -s -m 10 -w '\n%{http_code}' $api)
  [ "${r##*$'\n'}" = 200 ] || { nao_desfez debezium "ainda não respondeu (está subindo?)"; return 1; }
  grep -qF "\"$1\"" <<< "$r" || return 0
  r=$(dex debezium curl -s -m 10 -o /dev/null -w '%{http_code}' -X PUT "$api/$1/resume")
  [ "$r" = 202 ] || { nao_desfez debezium "não aceitou retomar o conector $1"; return 1; }
  for i in $(seq 1 20); do
    e=$(conector "$1")
    case "$e" in *PAUSED*|SEM_RESPOSTA|AUSENTE) sleep 1 ;; *) return 0 ;; esac
  done
  nao_desfez debezium "ainda não confirmou que o conector $1 saiu da pausa"
}

# -------------------------------------------------------------- comandos
abrir() {
  local c="$1" x s v abertos="" usados="" fora="" feitos="" faltam=""
  if [ "$c" = 0 ]; then
    for x in $(existentes); do
      [ -f "$ESTADO/$x.aberto" ] && abertos="$abertos $x"
    done
    # antes de mexer em qualquer coisa, tudo o que os chamados abertos usam (a linha
    # "# usa:" de cada desfazer.sh) tem de estar de pe
    for s in $SERVICOS; do
      for x in $abertos; do
        usa "$x" "$s" || continue
        usados="$usados $s"
        no_ar "$s" || fora="$fora $s"
        break
      done
    done
    [ -z "$fora" ] || recusa "Nada foi desfeito, e o que estava aberto continua aberto:$abertos. Para desfazer, os serviços precisam estar de pé. Fora do ar:$fora. Rode: make subir, espere cerca de 1 minuto (veja: make status) e repita: make cenario c=0"
    if [ -z "$abertos" ]; then echo "  Nenhum chamado aberto. Para ver todos: make cenarios"; return 0; fi
    # e tem de responder: o chamado que usa um servico mudo fica inteiro como estava
    echo "  Conferindo se os serviços respondem, antes de desfazer..."
    for s in $usados; do printf -v "mudo_$s" '%s' "$(atende "$s")"; done
    for x in $abertos; do
      if ( CHAMADO=$x; PENDENTE=""
           for s in $usados; do
             v="mudo_$s"
             { [ -n "${!v}" ] && usa "$x" "$s"; } || continue
             nao_desfez "$s" "${!v}"
           done
           [ -z "$PENDENTE" ] || exit 1
           . "cenarios/$x/desfazer.sh"; [ -z "$PENDENTE" ] ); then
        rm -f "$ESTADO/$x.aberto"; feitos="$feitos $x"
      else
        faltam="$faltam $x"
      fi
    done
    [ -z "$feitos" ] || echo -e "${V}✅ Desfeito(s):$feitos.${F} Os seus arquivos em chamados/ continuam lá."
    [ -z "$faltam" ] || recusa "Não desfiz por completo:$faltam (o motivo está acima). O que falhou continua aberto. Resolva o motivo (serviço ainda subindo: espere cerca de 1 minuto e veja make status) e repita: make cenario c=0"
    return 0
  fi
  existe "$c" || desconhecido "$c"
  if [ -f "cenarios/$c/consulta.sql" ]; then
    mkdir -p chamados
    if [ -f "chamados/$c.sql" ] && ! cmp -s "chamados/$c.sql" "cenarios/$c/consulta.sql"; then
      cp "chamados/$c.sql" "chamados/$c.anterior.sql"
      echo -e "  ${C}A versão que você tinha de chamados/$c.sql ficou em chamados/$c.anterior.sql${F}"
    fi
    cp "cenarios/$c/consulta.sql" "chamados/$c.sql"
  fi
  ( CHAMADO=$c; . "cenarios/$c/abrir.sh" ) || exit 1
  agora > "$ESTADO/$c.aberto"
  rm -f "$ESTADO/$c.resolvido"
  echo
  md "cenarios/$c/chamado.md"
  echo
  echo -e "  ${N}✅ Conferir:${F} make conferir c=$c      ${N}💡 Travou?${F} make dica c=$c"
  echo
  echo -e "${V}✅ Chamado $c aberto.${F}"
}

dica() {
  local c="$1" n i
  existe "$c" || desconhecido "$c"
  if [ ! -f "$ESTADO/$c.aberto" ] && [ ! -f "$ESTADO/$c.resolvido" ]; then
    echo -e "${R}❌ Abra o chamado primeiro:${F} make cenario c=$c"; exit 1
  fi
  n=$(cat "$ESTADO/$c.dicas" 2>/dev/null || echo 0)
  if [ "$n" -ge 3 ]; then
    echo "  Você já viu as 3 dicas. Aqui estão de novo:"; echo
    for i in 1 2 3; do md "cenarios/$c/dica$i.md"; echo; done
    return 0
  fi
  n=$((n + 1))
  echo; md "cenarios/$c/dica$n.md"; echo
  echo "$n" > "$ESTADO/$c.dicas"
  if [ "$n" -lt 3 ]; then echo -e "  ${C}(dica $n de 3; a próxima: make dica c=$c)${F}"; else echo -e "  ${C}(dica 3 de 3)${F}"; fi
}

listar() {
  local nivel l nome deste c s d
  echo; echo -e "  ${N}Chamados do dia a dia${F}  ${C}(abra um com: make cenario c=j1)${F}"
  for nivel in "j:🟢 Júnior" "p:🟡 Pleno" "s:🔴 Sênior"; do
    l=${nivel%%:*}; nome=${nivel#*:}; echo
    deste=$(existentes | grep "^$l" || true)
    if [ -z "$deste" ]; then echo -e "  $nome  ${C}(ainda não chegaram)${F}"; continue; fi
    echo "  $nome"
    for c in $deste; do
      if [ -f "$ESTADO/$c.resolvido" ]; then s="${V}✅ resolvido${F}"
      elif [ -f "$ESTADO/$c.aberto" ]; then s="${A}⏳ aberto${F}"
      else s="${C}—${F}"; fi
      d=$(cat "$ESTADO/$c.dicas" 2>/dev/null || echo 0)
      [ "$d" -gt 0 ] && s="$s ${C}· $d dica(s)${F}"
      echo -e "    $c  $(titulo "$c")  $s"
    done
  done
  echo
}

conferir() {
  local c="$1"
  existe "$c" || desconhecido "$c"
  if [ ! -f "$ESTADO/$c.aberto" ]; then
    echo -e "${R}❌ O chamado $c não está aberto. Abra com: make cenario c=$c${F}"; exit 1
  fi
  echo; echo -e "  ${N}$c${F} — $(titulo "$c")"
  CHAMADO=$c
  . "cenarios/$c/conferir.sh"
  echo
  if [ -n "$FALHAS" ]; then echo -e "${R}❌ Ainda não: $FALHAS${F}"; exit 1; fi
  agora > "$ESTADO/$c.resolvido"
  echo -e "${V}✅ Chamado $c resolvido.${F}"
}

case "${1:-}" in
  abrir|conferir)
    docker info >/dev/null 2>&1 || { echo -e "${R}❌ O Docker não está respondendo. Ele está aberto? (make verificar)${F}"; exit 1; }
    "$1" "$(echo "${2:-}" | tr 'A-Z' 'a-z')" ;;
  dica)   dica "$(echo "${2:-}" | tr 'A-Z' 'a-z')" ;;
  listar) listar ;;
  *) echo "uso: bash scripts/cenario.sh abrir|dica|conferir <c>   |   bash scripts/cenario.sh listar"; exit 2 ;;
esac
