#!/usr/bin/env bash
# ==========================================================================
# (manutencao, sem Docker) prova as guardas das provas:
#   1. a prova que mexe no que e do aluno so roda com CI=true ou SIM=1;
#      sem isso explica, sai com erro e nao apaga nada;
#   2. SOLUCOES/s= que nao existe para com erro (antes saia 0 sem testar nada);
#   3. o make atualizar, que apaga o transacional, recusa com chamado aberto.
# Roda num diretorio de mentira com um docker que sempre falha: nao toca no
# seu ambiente. O make testar-docs chama este script.
# ==========================================================================
set -uo pipefail
cd "$(dirname "$0")/.."
falhas=0
fal() { echo "  X $*"; falhas=$((falhas + 1)); }
ok()  { echo "  ok $*"; }

tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
mkdir -p "$tmp/bin" "$tmp/repo/scripts" "$tmp/repo/cenarios" "$tmp/repo/chamados" "$tmp/vazia"
printf '#!/bin/sh\nexit 1\n' > "$tmp/bin/docker"; chmod +x "$tmp/bin/docker"
cp scripts/*.sh "$tmp/repo/scripts/"
echo "trabalho do aluno" > "$tmp/repo/chamados/j1.sql"
run() { # run <comando...>: roda na copia, com o docker de mentira na frente do PATH
  ( cd "$tmp/repo" && export PATH="$tmp/bin:$PATH" && "$@" 2>&1 )
}

# --- 1. a guarda
if [ -f scripts/guarda_prova.sh ]; then
  out=$(env -u CI -u SIM bash scripts/guarda_prova.sh 2>&1); rc=$?
  if [ $rc -ne 0 ] && grep -q "Nada foi apagado" <<< "$out"; then ok "sem CI nem SIM a guarda recusa e explica"
  else fal "a guarda deveria recusar (codigo $rc) e dizer 'Nada foi apagado'"; fi
  CI=true bash scripts/guarda_prova.sh >/dev/null 2>&1 && ok "CI=true libera" || fal "CI=true deveria liberar"
  SIM=1 bash scripts/guarda_prova.sh >/dev/null 2>&1 && ok "SIM=1 libera" || fal "SIM=1 deveria liberar"
  CI=false SIM=0 bash scripts/guarda_prova.sh >/dev/null 2>&1 && fal "CI=false SIM=0 nao deveria liberar" || ok "CI=false e SIM=0 nao liberam"
else
  fal "falta scripts/guarda_prova.sh"
fi

# --- 2. o testar_cenarios sem CI/SIM nao apaga nada
out=$(run env -u CI -u SIM bash scripts/testar_cenarios.sh); rc=$?
if [ $rc -ne 0 ] && ! grep -q "chamados testados" <<< "$out" && [ -f "$tmp/repo/chamados/j1.sql" ]; then
  ok "testar_cenarios sem CI/SIM sai com erro e deixa chamados/ como estava"
else fal "testar_cenarios sem CI/SIM deveria sair com erro sem tocar em chamados/ (codigo $rc)"; fi

# --- 3. pasta de solucoes que nao existe
out=$(run env CI=true bash scripts/testar_cenarios.sh "$tmp/nao/existe"); rc=$?
if [ $rc -ne 0 ] && ! grep -q "chamados testados" <<< "$out" && grep -q "pasta de solu.*existe" <<< "$out"; then
  ok "s=pasta inexistente: erro claro, sem 'chamados testados'"
else fal "s=pasta inexistente deveria sair com erro e dizer que nao existe (codigo $rc)"; fi
out=$(run env CI=true bash scripts/testar_cenarios.sh "$tmp/vazia"); rc=$?
[ $rc -eq 0 ] && grep -q "chamados testados" <<< "$out" && ok "s=pasta existente segue normal" \
  || fal "s=pasta existente deveria seguir (codigo $rc)"

# --- 4. o Makefile: a guarda e a conferencia da pasta vem antes do subir
mk() { env -u MAKEFLAGS -u MAKELEVEL -u MFLAGS -u CI -u SIM make --no-print-directory "$@" 2>&1; }
mk guarda-prova >/dev/null && fal "make guarda-prova sem CI/SIM deveria falhar" || ok "make guarda-prova sem CI/SIM falha"
env -u MAKEFLAGS -u MAKELEVEL -u MFLAGS CI=true make --no-print-directory guarda-prova >/dev/null 2>&1 \
  && ok "make guarda-prova com CI=true passa" || fal "make guarda-prova com CI=true deveria passar"
out=$(mk solucoes-existem SOLUCOES="$tmp/nao/existe"); rc=$?
[ $rc -ne 0 ] && grep -q "pasta de solu.*existe" <<< "$out" && ok "make solucoes-existem recusa pasta inexistente" \
  || fal "make solucoes-existem deveria recusar pasta inexistente (codigo $rc)"
mk solucoes-existem SOLUCOES="$tmp/vazia" >/dev/null && ok "make solucoes-existem aceita pasta existente" \
  || fal "make solucoes-existem deveria aceitar pasta existente"
ordem() { # ordem <alvo> <o que vem primeiro> <o que vem depois> [vars...]
  local alvo="$1" a="$2" b="$3"; shift 3
  local n1 n2
  out=$(env -u MAKEFLAGS -u MAKELEVEL -u MFLAGS make -n --no-print-directory "$alvo" "$@" 2>&1)
  n1=$(grep -n -m1 -- "$a" <<< "$out" | cut -d: -f1)
  n2=$(grep -n -m1 -- "$b" <<< "$out" | cut -d: -f1)
  if [ -n "$n1" ] && [ -n "$n2" ] && [ "$n1" -lt "$n2" ]; then ok "$alvo: '$a' vem antes de '$b'"
  else fal "$alvo: '$a' deveria vir antes de '$b' (linhas '$n1' e '$n2')"; fi
}
ordem testar-sem-solucao "guarda_prova.sh" "up -d"
ordem testar-com-solucao "test -d" "up -d" SOLUCOES=/alguma/pasta
ordem testar-com-solucao "guarda_prova.sh" "up -d" SOLUCOES=/alguma/pasta

# --- 5. quem tinha a versao anterior: o app so mostra o aviso antes do git pull
#        se ele estiver num TITULO com "leia antes"
grep -qE '^#{1,6} .*[Ll]eia antes' README.md && ok "o aviso de atualizacao e um titulo que o app mostra" \
  || fal "o README precisa de um titulo com 'Leia antes' para o app avisar antes de atualizar"

# --- o .pyc que era versionado e o Airflow reescrevia trava o git pull de quem
#     tinha o curso: a nota de atualizacao tem de dizer como sair disso
nota=$(awk '/^### .*[Ll]eia antes/{s=1;print;next} s && /^#{1,3} /{exit} s' README.md)
grep -qF 'git checkout -- airflow_dags/__pycache__' <<< "$nota" \
  && ok "a nota de atualizacao destrava o git pull do __pycache__" \
  || fal "a nota precisa dizer 'git checkout -- airflow_dags/__pycache__'"

# --- "make atualizar" apaga o transacional: a nota de atualizacao tem de dizer
#     para quem vem da versao anterior nao usa-lo no lugar do git pull
awk '/^### .*[Ll]eia antes/{s=1;print;next} s && /^#{1,3} /{exit} s' README.md | tr '\n' ' ' \
  | grep -qE 'não com +`make atualizar`' && ok "a nota manda atualizar por git pull, e nao por make atualizar" \
  || fal "a nota precisa dizer para nao atualizar com make atualizar"

# --- 6. servico que saiu do compose (zookeeper) nao pode travar o limpar
mkdir -p "$tmp/orfao"
cat > "$tmp/orfao/docker" <<'EOF'
#!/bin/sh
# docker de mentira: o volume antigo so sai se o down remover o container orfao
m="$(dirname "$0")"
case "$*" in
  "compose config") echo "name: prova" ;;
  "ps -a "*)        [ -f "$m/sem_orfao" ] || echo zookeeper ;;
  "volume ls "*)    [ -f "$m/sem_volume" ] || echo prova_zookeeper-data ;;
  "compose down "*)  case "$*" in *--remove-orphans*) : > "$m/sem_orfao" ;; esac ;;
  "volume rm "*)    [ -f "$m/sem_orfao" ] || exit 1; : > "$m/sem_volume" ;;
esac
EOF
chmod +x "$tmp/orfao/docker"
( cd "$tmp/repo" && PATH="$tmp/orfao:$PATH" SIM=1 bash scripts/limpar.sh >/dev/null 2>&1 ) \
  && ok "limpar termina com um container de antes da versao nova" \
  || fal "limpar falha quando sobra container de antes da versao nova (zookeeper)"
out=$(env -u MAKEFLAGS -u MAKELEVEL -u MFLAGS make -n --no-print-directory subir 2>&1)
grep -q -- 'up -d --remove-orphans' <<< "$out" && ok "subir remove o container de servico que saiu do compose" \
  || fal "subir deveria usar 'up -d --remove-orphans'"

# --- 7. o make status tambem enxerga as etapas 6 e 7: com elas feitas, nao pode
#        continuar dizendo que faltam
mkdir -p "$tmp/status" "$tmp/repo/plataforma"
cat > "$tmp/status/docker" <<'EOF'
#!/bin/sh
# docker de mentira: a trilha de 0 a 5 esta feita; sem_formatos apaga a etapa 6
m="$(dirname "$0")"
case "$*" in
  "inspect "*)  echo running ;;
  *" mc ls c/refined/formatos/"*) [ -f "$m/sem_formatos" ] || printf 'x p.csv\nx p.json\nx p.parquet\n' ;;
  *" mc ls "*)  printf 'x raw/\nx trusted/\nx refined/\nx 0.json\n' ;;
  *is_paused*)  echo f ;;
  *"FROM dag_run"*) echo success ;;
  *ab_user*)    echo 1 ;;
  *"SELECT EXISTS"*) echo t ;;
  *" curl "*)   echo '{"connector":{"state":"RUNNING"},"tasks":[{"state":"RUNNING"}]}' ;;
esac
EOF
chmod +x "$tmp/status/docker"
desenho() { printf '%s\n' "Visão geral" "Arquitetura e camadas" "Ingestão e CDC" "Transformação" "Orquestração" "Decisões e trade-offs" > "$tmp/repo/plataforma/desenho.md"; }
st() { ( cd "$tmp/repo" && PATH="$tmp/status:$PATH" bash scripts/status.sh 2>&1 ); }
status_diz() { # status_diz <caso> <trecho esperado>
  out=$(st)
  grep -qF -- "$2" <<< "$out" && ok "status, $1" || fal "status, $1: esperava '$2'"
}
desenho
status_diz "etapas 6 e 7 feitas" "Trilha concluída: etapas 0 a 7"
grep -qF "Falta" <<< "$out" && fal "status com as etapas 6 e 7 feitas nao pode dizer que falta" || ok "status com tudo feito nao diz que falta"
rm "$tmp/repo/plataforma/desenho.md"
status_diz "so a etapa 7 por fazer" "Falta a etapa 7 (plataforma/README.md)"
desenho; : > "$tmp/status/sem_formatos"
status_diz "so a etapa 6 por fazer" "Falta a etapa 6 (formatos/README.md, conta para a nota)"
rm "$tmp/repo/plataforma/desenho.md"
status_diz "etapas 6 e 7 por fazer" "Faltam a etapa 6 (formatos/README.md, conta para a nota) e a 7 (plataforma/README.md)"

# --- 8. o gabarito fica fora deste repositorio: a prova com solucao usa o da
#        pasta privada, e a publica so abre chamado que nao depende da trilha
if [ ! -e scripts/trilha_referencia.sh ] \
   && ! grep -rqI --exclude=testar_guardas.sh 'trilha_referencia' Makefile scripts .github docs cenarios README.md
then ok "nenhum gabarito da trilha no repositorio"
else fal "o gabarito da trilha voltou ao repositorio publico"; fi
out=$(env -u MAKEFLAGS -u MAKELEVEL -u MFLAGS make -n --no-print-directory testar-com-solucao SOLUCOES=/alguma/pasta 2>&1)
grep -qF '/alguma/pasta/trilha/aplicar.sh' <<< "$out" && ok "testar-com-solucao aplica a trilha da pasta privada" \
  || fal "testar-com-solucao deveria aplicar <SOLUCOES>/trilha/aplicar.sh"
mk trilha-existe SOLUCOES="$tmp/vazia" >/dev/null && fal "pasta sem trilha/aplicar.sh deveria parar a prova" \
  || ok "pasta sem trilha/aplicar.sh para a prova"
ordem testar-com-solucao "trilha/aplicar.sh\" ||" "up -d" SOLUCOES=/alguma/pasta
publicos=$(sed -n 's/^CHAMADOS_SEM_TRILHA *:= *//p' Makefile)
[ -n "$publicos" ] || fal "o Makefile precisa listar os CHAMADOS_SEM_TRILHA"
for c in $publicos; do
  if [ -f "cenarios/$c/abrir.sh" ] && ! grep -qE 'precisa_etapa4|vem depois d' "cenarios/$c/abrir.sh"; then
    ok "$c abre sem a trilha: pode entrar na prova publica"
  else fal "$c depende da trilha e nao pode entrar na prova publica"; fi
done
mkdir -p "$tmp/repo/cenarios/j1" "$tmp/repo/cenarios/j2"
out=$(run env CI=true CHAMADOS=j2 bash scripts/testar_cenarios.sh)
grep -q 'j2: falta' <<< "$out" && ! grep -q 'j1' <<< "$out" && ok "CHAMADOS limita os chamados testados" \
  || fal "CHAMADOS=j2 deveria testar so o j2"
rm -rf "$tmp/repo/cenarios/j1" "$tmp/repo/cenarios/j2"
printf '#!/bin/sh\nexit 0\n' > "$tmp/vazia/docker"; chmod +x "$tmp/vazia/docker"
( cd "$tmp/repo" && PATH="$tmp/vazia:$PATH" TENTATIVAS=1 bash scripts/esperar.sh >/dev/null 2>&1 ) \
  && ok "esperar.sh segue quando os servicos respondem" || fal "esperar.sh deveria seguir com os servicos no ar"
( cd "$tmp/repo" && PATH="$tmp/bin:$PATH" TENTATIVAS=1 bash scripts/esperar.sh >/dev/null 2>&1 ) \
  && fal "esperar.sh deveria falhar sem os servicos" || ok "esperar.sh falha quando os servicos nao respondem"
rm "$tmp/vazia/docker"

# numa maquina lenta o spark-sql leva mais de 20 s para abrir: a espera tem de aguentar
mkdir -p "$tmp/lento"
printf '#!/bin/sh\nexit 0\n' > "$tmp/lento/docker"
cat > "$tmp/lento/timeout" <<'EOF'
#!/bin/sh
# timeout de mentira: o spark-sql desta maquina leva 60 s para abrir
limite=$1; shift
case "$*" in *spark-sql*) [ "$limite" -gt 60 ] || exit 124 ;; esac
exec "$@"
EOF
chmod +x "$tmp/lento/docker" "$tmp/lento/timeout"
( cd "$tmp/repo" && PATH="$tmp/lento:$PATH" TENTATIVAS=1 bash scripts/esperar.sh >/dev/null 2>&1 ) \
  && ok "esperar.sh aguenta um spark-sql de 60 s" || fal "esperar.sh deveria esperar um spark-sql que leva 60 s para abrir"

# --- 9. quem atualizou sem o make limpar: a etapa 4 nao pode passar com o lake
#        da base antiga, e nao pode reprovar quem esta certo
mkdir -p "$tmp/lake"
cat > "$tmp/lake/docker" <<'EOF'
#!/bin/sh
# docker de mentira: etapa 4 feita. "velho" = existe o volume do PostgreSQL 15;
# "feita" = quando as tabelas Delta foram gravadas inteiras; a base atual e de 2000
m="$(dirname "$0")"
case "$*" in
  "inspect "*)          echo running ;;
  "compose config")     echo "name: prova" ;;
  "volume ls "*)        echo prova_postgres_oltp_data_pg16
                        [ -f "$m/velho" ] && echo prova_postgres_oltp_data ;;
  *liga.momento*)       echo 2000 ;;
  *pgrep*)              exit 1 ;;
  *" mc cat "*c/bronze/pedidos/*00000000000000000000.json|*" mc cat "*c/silver/fato_pedidos/*00000000000000000000.json|*" mc cat "*c/gold/itens_by_person/*00000000000000000000.json)
    f="$m/feita"; [ -f "$m/refeitas" ] && f="$m/refeitas"
    printf '{"commitInfo":{"timestamp":%s,"operation":"CREATE OR REPLACE TABLE AS SELECT"}}\n' "$(cat "$f")" ;;
  *" mc cat "*00000000000000000000.json) printf '{"commitInfo":{"timestamp":%s,"operation":"CREATE OR REPLACE TABLE AS SELECT"}}\n' "$(cat "$m/feita")" ;;
  *" mc cat "*)         echo '{"commitInfo":{"timestamp":9000,"operation":"MERGE"}}' ;;
  *" mc ls "*_delta_log/) printf 'x 00000000000000000000.json\nx 00000000000000000001.json\n' ;;
  *" mc ls "*)          printf 'x bronze/\nx silver/\nx gold/\n' ;;
  *spark-sql*)          echo "#bancos default oltp bronze silver gold @oltp pessoas categorias produtos pedidos itens_pedidos auditoria_pedidos" ;;
esac
EOF
chmod +x "$tmp/lake/docker"
e4() { ( cd "$tmp/repo" && PATH="$tmp/lake:$PATH" bash scripts/conferir.sh 4 2>&1 ); }
lake_de_antes() { grep -qF 'base de antes da atualização' <<< "$1"; }
touch "$tmp/lake/velho"; echo 1000 > "$tmp/lake/feita"
bronze="bronze/pessoas bronze/categorias bronze/produtos"
resto="bronze/auditoria_pedidos silver/dim_pessoas silver/dim_produtos"
out=$(e4); rc=$?
[ $rc -ne 0 ] && lake_de_antes "$out" \
  && grep -qF "$bronze bronze/pedidos bronze/itens_pedidos $resto silver/fato_pedidos gold/itens_by_person" <<< "$out" \
  && ok "etapa 4 acusa o lake feito antes da base nova" || fal "a etapa 4 deveria acusar o lake feito antes da base nova"
echo 3000 > "$tmp/lake/refeitas"
out=$(e4); rc=$?
[ $rc -ne 0 ] && lake_de_antes "$out" && grep -qF "$bronze bronze/itens_pedidos $resto." <<< "$out" \
  && ok "etapa 4 acusa o lake misturado (so pedidos, fato e gold refeitos)" \
  || fal "a etapa 4 deveria acusar as tabelas que nao foram refeitas, e so elas"
rm "$tmp/lake/refeitas"
echo 3000 > "$tmp/lake/feita"
passa_e4() { out=$(e4) && grep -qF 'Etapa 4 conferida' <<< "$out" && ! lake_de_antes "$out"; }
passa_e4 && ok "etapa 4 passa com as tabelas gravadas de novo depois da atualizacao" \
  || fal "a etapa 4 nao pode acusar tabelas gravadas depois da base nova"
rm "$tmp/lake/velho"; echo 1000 > "$tmp/lake/feita"
passa_e4 && ok "etapa 4 passa para quem nunca teve a versao anterior" \
  || fal "a etapa 4 nao pode acusar quem nunca teve a versao anterior"

# --- 10. a nota de atualizacao manda apagar o que veio da base antiga
nota=$(awk '/^### .*[Ll]eia antes/{s=1;print;next} s && /^#{1,3} /{exit} s' README.md)
depois=$(awk '/^\*\*3\. Depois de atualizar/{s=1} s' <<< "$nota")
grep -qE '^make limpar' <<< "$depois" && ok "a nota manda make limpar depois de atualizar" \
  || fal "a nota precisa mandar rodar make limpar depois de atualizar"
grep -qF 'O que não volta' <<< "$nota" && ok "a nota diz o que a exportacao nao traz de volta" \
  || fal "a nota precisa dizer o que nao volta (tabela do curso alterada)"

# --- 11. "make atualizar" apaga o transacional: com chamado aberto (.cenarios/<c>.aberto)
#         ele recusa antes de mexer em qualquer coisa, e o "make cenario c=0" solta
at="$tmp/atualizar"
mkdir -p "$at/bin" "$at/.cenarios"
cp -r Makefile liga.mk liga.versao scripts cenarios "$at/"
# docker de mentira: responde como os servicos prontos e anota o que foi pedido.
# O "inspect" diz running, menos para os servicos listados no arquivo parados.
# Os arquivos abaixo simulam um servico de pe que ainda nao atende:
#   sem_debezium  a API do Kafka Connect nao responde
#   pausado       o conector nao sai da pausa
#   sparksql      ha um spark-sql aberto
#   sem_catalogo  o spark-sql roda, mas o catalogo nao responde
#   sobra_tabela  o DROP nao apagou a tabela do chamado
#   sobra_minio   o mc rm nao apagou os arquivos
#   pg_falha      o psql devolve erro
#   sem_pg        o PostgreSQL nao aceita conexao
#   sem_kafka     o Kafka nao responde
#   sem_minio     o MinIO nao responde
#   tem_venda     o streaming vendeu para a cliente nova e vendeu o produto 9001
#   tem_view      o aluno criou objetos que usam os do chamado: o DROP e recusado
#   lake_parado   a carga nao leva a exclusao: o apagado do p2 continua no lake
#   fica_no_lake  so o produto do chamado (9001) continua no lake
cat > "$at/bin/docker" <<'EOF'
#!/bin/sh
raiz=$(dirname "$0")/..
echo "$*" >> "$raiz/chamadas"
tem() { [ -f "$raiz/$1" ]; }
case "$*" in
  "inspect "*)
    for s; do :; done
    if grep -qx "$s" "$raiz/parados" 2>/dev/null; then echo exited; else echo running; fi ;;
  *pgrep*)           tem sparksql || exit 1 ;;
  *pg_isready*)      tem sem_pg && exit 1 ;;
  *kafka-topics*)    tem sem_kafka && exit 1 ;;
  *" mc ls c/")      tem sem_minio && exit 1 ;;
  *spark-sql*"SELECT 'R',"*)
    # a conferencia do p2: 9001 e o do chamado, 9002 o de teste que ela apaga
    lista=$(echo "$*" | grep -oE 'bronze\.produtos WHERE id IN \([0-9,]+\)')
    c=0; f=0
    tem lake_parado && { c=1; f=1; }
    case "$lista" in *9001*) if tem tem_venda || tem fica_no_lake; then c=$((c+1)); fi ;; esac
    tem fica_no_lake && f=1
    echo "R $c $c $f $f 0 0 0 10" ;;
  *spark-sql*"FROM silver.dim_produtos WHERE id = "*) echo 1 ;;
  *spark-sql*)
    tem sem_catalogo && { echo '@@fim'; exit 0; }
    printf '@@bancos\ndefault\nchamados\n@chamados\n'
    tem sobra_tabela && echo pedidos_parceiro
    echo '@@fim' ;;
  *psql*)
    tem pg_falha && { echo 'ERROR:  falha de mentira'; exit 1; }
    case "$*" in
      *DROP*) tem tem_view && {
        printf '%s\n' 'ERROR:  cannot drop table chamados.regiao_geohash because other objects depend on it' \
          'DETAIL:  view chamados.minha depends on table chamados.regiao_geohash' \
          'view chamados.neta depends on view chamados.minha' \
          'constraint fk_meu on table public.meu depends on table chamados.regiao_geohash' \
          'HINT:  Use DROP ... CASCADE to drop the dependent objects too.'
        exit 1; } ;;
    esac
    case "$*" in
      *"count(*) FROM pedidos"*) if tem tem_venda; then echo 3; else echo 0; fi ;;
      *"INSERT INTO produtos"*) echo 9002 ;;
      *"DELETE FROM produtos WHERE id = 9002 RETURNING id"*) echo 9002 ;;
      *"SELECT id FROM produtos WHERE id IN"*) tem tem_venda && echo 9001 ;;
      *"SELECT id || ' ' || descricao FROM produtos"*) tem tem_venda && echo '9001 Liquidificador Turbo Liga 900W' ;;
      *"DELETE FROM pessoas"*) tem tem_venda && { echo 'ERROR:  update or delete on table "pessoas" violates foreign key constraint "fk_pedidos" on table "pedidos"'; exit 1; } ;;
      *"DELETE FROM produtos"*"NOT EXISTS"*) : ;;
      *"DELETE FROM produtos"*) tem tem_venda && { echo 'ERROR:  update or delete on table "produtos" violates foreign key constraint "fk_itens_pedidos" on table "itens_pedidos"'; exit 1; } ;;
    esac ;;
  *" mc ls --recursive "*) tem sem_bucket && exit 1; tem sobra_minio && echo '[data] 1B sobrou.csv' ;;
  *" mc "*)          : ;;
  *" curl "*/resume*) tem sem_debezium && { printf '000'; exit 7; }; printf '202' ;;
  *" curl "*/status*)
    tem sem_debezium && exit 7
    if tem pausado; then echo '{"connector":{"state":"PAUSED"},"tasks":[{"state":"PAUSED"}]}'
    else echo '{"connector":{"state":"RUNNING"},"tasks":[{"state":"RUNNING"}]}'; fi ;;
  *" curl "*)        tem sem_debezium && { printf '\n000'; exit 7; }
                     if tem sem_conector; then printf '[]\n200'; else printf '["postgres-connector-pessoas"]\n200'; fi ;;
esac
exit 0
EOF
chmod +x "$at/bin/docker"
trava=$(printf 'FAMILIA=antiga\nMOMENTO=antigo')
echo "$trava" > "$at/.liga.lock"
mka() { ( cd "$at" && PATH="$at/bin:$PATH" env -u MAKEFLAGS -u MAKELEVEL -u MFLAGS -u SIM make --no-print-directory "$@" 2>&1 < /dev/null ); }
: > "$at/.cenarios/j1.aberto"
out=$(mka atualizar); rc=$?
[ $rc -ne 0 ] && grep -qF 'Feche o chamado antes: make cenario c=0' <<< "$out" \
  && ok "atualizar recusa com chamado aberto e ensina a sair" || fal "atualizar com chamado aberto deveria recusar e mandar rodar 'make cenario c=0' (codigo $rc)"
[ "$(cat "$at/.liga.lock")" = "$trava" ] && [ ! -e "$at/chamadas" ] && [ ! -e "$at/.env" ] && [ -f "$at/.cenarios/j1.aberto" ] \
  && ok "a recusa nao mexe na versao, no Docker nem no chamado" || fal "atualizar com chamado aberto nao pode mexer em nada"
for d in cenarios/*/; do : > "$at/.cenarios/$(basename "$d").aberto"; done
# com os servicos parados o "c=0" nao desfaz nada: recusa, manda subir e guarda as marcas
printf '%s\n' postgres_oltp postgres_olap minio spark kafka debezium airflow > "$at/parados"
echo marca > "$at/.cenarios/j1.marca"; rm -f "$at/chamadas"
marcas=$(ls "$at/.cenarios")
out=$(mka cenario c=0); rc=$?
[ $rc -ne 0 ] && grep -qF 'make subir' <<< "$out" && ! grep -qF 'Desfeito' <<< "$out" \
  && ok "cenario c=0 com os servicos parados recusa e manda subir" || fal "cenario c=0 com os servicos parados deveria recusar e mandar rodar 'make subir' (codigo $rc)"
[ "$(ls "$at/.cenarios")" = "$marcas" ] && ! grep -q '^exec' "$at/chamadas" \
  && ok "a recusa guarda as marcas dos chamados" || fal "cenario c=0 com os servicos parados nao pode apagar marca nenhuma"
# so conta o que os chamados abertos usam: o j3 so precisa do postgres_olap
mv "$at/.cenarios" "$at/.cenarios.todos"; mkdir "$at/.cenarios"; : > "$at/.cenarios/j3.aberto"
grep -vx postgres_olap "$at/parados" > "$at/parados.j3"; mv "$at/parados.j3" "$at/parados"
mka cenario c=0 >/dev/null && [ ! -e "$at/.cenarios/j3.aberto" ] \
  && ok "cenario c=0 nao pede servico que o chamado aberto nao usa" || fal "so com o j3 aberto, o postgres_olap de pe basta para o cenario c=0"
rm -r "$at/.cenarios"; mv "$at/.cenarios.todos" "$at/.cenarios"; rm -f "$at/parados"
mka cenario c=0 >/dev/null && ! ls "$at"/.cenarios/*.aberto >/dev/null 2>&1 \
  && ok "make cenario c=0 fecha todos os chamados" || fal "make cenario c=0 deveria fechar todos os chamados"
# um servico de pe que ainda nao atende (subindo, ocupado) ou um passo que falha:
# nada de "Desfeito", a marca de aberto fica e a mensagem diz o servico e o chamado
nao_desfaz() { # nao_desfaz <caso> <chamado> <servico> <arquivo do docker de mentira>
  rm -f "$at"/.cenarios/*; : > "$at/.cenarios/$2.aberto"; echo marca > "$at/.cenarios/j1.marca"
  echo 9001 > "$at/.cenarios/p2.ids"; : > "$at/$4"
  out=$(mka cenario c=0); rc=$?
  if [ $rc -ne 0 ] && [ -f "$at/.cenarios/$2.aberto" ] && ! grep -qF 'Desfeito' <<< "$out" \
     && grep -qE "$2: .*$3" <<< "$out" && grep -qF 'make cenario c=0' <<< "$out"
  then ok "c=0, $1: diz $2 e $3 e deixa aberto"
  else fal "c=0, $1: deveria recusar o $2 citando o $3 e manter a marca (codigo $rc)"; fi
  rm -f "$at/$4"
  mka cenario c=0 >/dev/null && [ ! -e "$at/.cenarios/$2.aberto" ] \
    && ok "c=0, $1: repetir com tudo respondendo fecha o $2" || fal "c=0, $1: repetir deveria fechar o $2"
}
nao_desfaz "Debezium sem responder"        j1 debezium      sem_debezium
nao_desfaz "conector que segue pausado"    j1 debezium      pausado
nao_desfaz "cliente nova nao apagada"      j1 postgres_oltp pg_falha
nao_desfaz "spark-sql aberto"              j2 spark         sparksql
nao_desfaz "catalogo do Spark ocupado"     j2 spark         sem_catalogo
nao_desfaz "tabela que ficou no catalogo"  j2 spark         sobra_tabela
nao_desfaz "arquivos que ficaram no MinIO" j2 minio         sobra_minio
nao_desfaz "erro no DW"                    j3 postgres_olap pg_falha
nao_desfaz "erro no DW"                    s3 postgres_olap pg_falha
nao_desfaz "spark-sql aberto"              p1 spark         sparksql
nao_desfaz "spark-sql aberto"              p2 spark         sparksql
nao_desfaz "spark-sql aberto"              p3 spark         sparksql
nao_desfaz "spark-sql aberto"              s1 spark         sparksql
nao_desfaz "spark-sql aberto"              s2 spark         sparksql
# com um chamado travado, os outros sao desfeitos e so ele continua aberto
rm -f "$at"/.cenarios/*; : > "$at/.cenarios/j1.aberto"; : > "$at/.cenarios/j3.aberto"; : > "$at/sem_debezium"
out=$(mka cenario c=0); rc=$?
[ $rc -ne 0 ] && [ -f "$at/.cenarios/j1.aberto" ] && [ ! -e "$at/.cenarios/j3.aberto" ] && grep -qF 'Desfeito(s): j3' <<< "$out" \
  && ok "c=0 desfaz o que da e deixa aberto so o que falhou" || fal "c=0 deveria fechar o j3 e deixar o j1 aberto (codigo $rc)"
rm -f "$at/sem_debezium" "$at"/.cenarios/*
# sem beco sem saida: o que ja nao existe (conector, bucket) nao segura o chamado aberto
: > "$at/.cenarios/j1.aberto"; : > "$at/.cenarios/j2.aberto"; : > "$at/sem_conector"; : > "$at/sem_bucket"
mka cenario c=0 >/dev/null && ! ls "$at"/.cenarios/*.aberto >/dev/null 2>&1 \
  && ok "c=0 sem o conector e sem o bucket do chamado fecha os chamados" || fal "c=0 nao pode ficar preso no que ja nao existe"
rm -f "$at/sem_conector" "$at/sem_bucket"
# tudo o que o desfazer precisa e conferido antes de apagar qualquer coisa
parado() { # parado <chamado> <servico>: com o container parado, nada roda dentro deles
  rm -f "$at"/.cenarios/* "$at/chamadas"; : > "$at/.cenarios/$1.aberto"; echo 9001 > "$at/.cenarios/p2.ids"
  echo "$2" > "$at/parados"
  out=$(mka cenario c=0); rc=$?
  [ $rc -ne 0 ] && grep -qF "Fora do ar: $2" <<< "$out" && ! grep -q '^exec' "$at/chamadas" \
    && ok "c=0, $1 com o $2 parado: recusa citando o $2, sem mexer em nada" \
    || fal "c=0, $1 com o $2 parado: deveria recusar citando o $2 antes de qualquer comando (codigo $rc)"
  rm -f "$at/parados"
}
parado j1 kafka
parado p2 minio
# o que apaga, tira ou retoma alguma coisa
mexeu() { grep -qE 'DELETE |DROP |mc rm|/resume' "$at/chamadas"; }
nada_antes() { # nada_antes <chamado> <servico> <arquivo do docker de mentira>
  rm -f "$at"/.cenarios/* "$at/chamadas"; : > "$at/.cenarios/$1.aberto"; echo marca > "$at/.cenarios/j1.marca"
  echo 9001 > "$at/.cenarios/p2.ids"; : > "$at/$3"
  out=$(mka cenario c=0); rc=$?
  [ $rc -ne 0 ] && [ -f "$at/.cenarios/$1.aberto" ] && [ -f "$at/.cenarios/p2.ids" ] && grep -qE "$1: .*$2" <<< "$out" && ! mexeu \
    && ok "c=0, $1 sem o $2 responder ($3): nada e apagado" \
    || fal "c=0, $1 sem o $2 responder ($3): deveria citar o $2 e nao apagar nada (codigo $rc)"
  rm -f "$at/$3"
}
nada_antes j1 kafka         sem_kafka
nada_antes j1 postgres_oltp sem_pg
nada_antes j2 minio         sem_minio
nada_antes j3 postgres_olap sem_pg
nada_antes p1 minio         sem_minio
nada_antes p2 minio         sem_minio
nada_antes p2 spark         sparksql
nada_antes p2 spark         sem_catalogo
nada_antes p3 minio         sem_minio
nada_antes p3 spark         sem_catalogo
nada_antes s1 minio         sem_minio
nada_antes s2 minio         sem_minio
nada_antes s3 postgres_olap sem_pg
rm -f "$at"/.cenarios/*
# o streaming criou pedido para a cliente ou o produto do chamado: a chave estrangeira
# impede o DELETE. Fica o que tem pedido, nenhum pedido sai e o chamado fecha
apaga_pedido() { grep -qE 'DELETE FROM (pedidos|itens_pedidos|auditoria_pedidos)' "$at/chamadas"; }
com_pedido() { # com_pedido <chamado>
  rm -f "$at"/.cenarios/* "$at/chamadas"; : > "$at/.cenarios/$1.aberto"; echo marca > "$at/.cenarios/j1.marca"
  printf '9001\n9002\n' > "$at/.cenarios/p2.ids"
  out=$(mka cenario c=0); rc=$?
}
: > "$at/tem_venda"
com_pedido j1
[ $rc -eq 0 ] && [ ! -e "$at/.cenarios/j1.aberto" ] && grep -qF 'Cliente Nova marca ficou no cadastro' <<< "$out" \
  && grep -qF '3 pedido(s)' <<< "$out" && grep -qF 'Nenhum pedido foi apagado' <<< "$out" \
  && ! apaga_pedido && ! grep -qF 'DELETE FROM pessoas' "$at/chamadas" \
  && ok "c=0, j1 com pedido da cliente nova: avisa, fica a cliente e os pedidos, e fecha" \
  || fal "c=0, j1 com pedido da cliente nova: deveria avisar, nao apagar nada dela e fechar (codigo $rc)"
com_pedido p2
[ $rc -eq 0 ] && [ ! -e "$at/.cenarios/p2.aberto" ] && grep -qF '9001 Liquidificador Turbo Liga 900W' <<< "$out" \
  && grep -qF 'Nenhum pedido foi apagado' <<< "$out" && ! apaga_pedido \
  && grep -qF 'bronze.produtos WHERE id IN (9002);' "$at/chamadas" && ! grep -qE 'bronze\.produtos WHERE id IN \([0-9,]*9001' "$at/chamadas" \
  && ok "c=0, p2 com venda do produto: fica o vendido, sai o outro, e fecha" \
  || fal "c=0, p2 com venda do produto: deveria deixar o 9001, apagar so o 9002 e fechar (codigo $rc)"
rm "$at/tem_venda"
com_pedido j1
[ $rc -eq 0 ] && grep -qF 'DELETE FROM pessoas' "$at/chamadas" && ! grep -qF 'ficou no cadastro' <<< "$out" \
  && ok "c=0, j1 sem pedido: apaga a cliente nova sem aviso" || fal "c=0, j1 sem pedido deveria apagar a cliente nova (codigo $rc)"
com_pedido p2
[ $rc -eq 0 ] && grep -qF 'bronze.produtos WHERE id IN (9001,9002);' "$at/chamadas" && ! grep -qF 'ficaram no cadastro' <<< "$out" \
  && ok "c=0, p2 sem venda: apaga os dois sem aviso" || fal "c=0, p2 sem venda deveria apagar os dois produtos (codigo $rc)"
rm -f "$at"/.cenarios/*
# o aluno criou uma view (ou chave) sobre o que o chamado apaga: a mensagem diz
# qual objeto impede e como sair, na ordem em que da para apagar, e sem CASCADE
linha() { grep -nF -- "$1" <<< "$out" | head -1 | cut -d: -f1; }
: > "$at/tem_view"
com_view() { # com_view <chamado> <container> <banco>
  rm -f "$at"/.cenarios/* "$at/chamadas"; : > "$at/.cenarios/$1.aberto"
  out=$(mka cenario c=0); rc=$?
  neta=$(linha "docker exec -it $2 psql -U sudoers -d $3 -c 'DROP VIEW chamados.neta;'")
  mae=$(linha "docker exec -it $2 psql -U sudoers -d $3 -c 'DROP VIEW chamados.minha;'")
  [ $rc -ne 0 ] && [ -f "$at/.cenarios/$1.aberto" ] && grep -qF "view chamados.minha, view chamados.neta" <<< "$out" \
    && [ -n "$neta" ] && [ -n "$mae" ] && [ "$neta" -lt "$mae" ] && ! grep -qF 'CASCADE' <<< "$out" \
    && grep -qF "'ALTER TABLE public.meu DROP CONSTRAINT fk_meu;'" <<< "$out" \
    && ok "c=0, $1 com objeto do aluno: diz qual impede e como sair" \
    || fal "c=0, $1 com objeto do aluno: deveria citar os objetos e dar os comandos para sair (codigo $rc)"
}
com_view j3 postgres_olap liga_sudoers_dw
com_view s3 postgres_olap liga_sudoers_dw
com_view p3 postgres_oltp liga_sudoers
grep -qF 'DROP TABLE IF EXISTS bronze.avaliacoes' "$at/chamadas" \
  && fal "c=0, p3 recusado no cadastro nao pode apagar a tabela no lake" || ok "c=0, p3 recusado no cadastro nao mexe no lake"
rm "$at/tem_view"; rm -f "$at"/.cenarios/*
# p2: o que o streaming vendeu (9001) continua no cadastro e no lake, e nao reprova a
# conferencia; o produto que ela apaga (9002) continua tendo de sair do lake
conf_p2() { rm -f "$at"/.cenarios/*; : > "$at/.cenarios/p2.aberto"; echo 9001 > "$at/.cenarios/p2.ids"; out=$(mka conferir c=p2); rc=$?; }
: > "$at/tem_venda"; conf_p2
[ $rc -eq 0 ] && grep -qF 'saíram da silver.dim_produtos' <<< "$out" \
  && ok "conferir p2 com venda do produto e o lake certo: passa" || fal "conferir p2 nao pode reprovar pelo produto vendido, que segue no cadastro (codigo $rc)"
: > "$at/lake_parado"; conf_p2
[ $rc -ne 0 ] && grep -qF 'continuam na bronze.produtos' <<< "$out" \
  && ok "conferir p2 com venda e o apagado ainda no lake: reprova" || fal "conferir p2 deveria reprovar o produto apagado que ficou no lake (codigo $rc)"
rm "$at/tem_venda"; conf_p2
[ $rc -ne 0 ] && ok "conferir p2 sem venda e o apagado ainda no lake: reprova" || fal "conferir p2 deveria reprovar o lake parado (codigo $rc)"
rm "$at/lake_parado"; : > "$at/fica_no_lake"; conf_p2
[ $rc -ne 0 ] && ok "conferir p2: o produto do chamado, apagado e ainda no lake, reprova" || fal "conferir p2 deveria reprovar o produto do chamado no lake (codigo $rc)"
rm -f "$at/fica_no_lake" "$at"/.cenarios/*
rm -f "$at/chamadas"
mka atualizar >/dev/null && [ "$(cat "$at/.liga.lock")" != "$trava" ] && grep -q '^volume rm' "$at/chamadas" \
  && ok "sem chamado aberto o atualizar segue" || fal "atualizar sem chamado aberto deveria trocar a versao e recarregar"
# o volume "momento" so e preenchido quando esta vazio: para um momento novo chegar ao
# banco ele sai junto, depois dos dois containers que o montam e antes de o banco subir
# (sem isso o atualizar apaga o transacional e o PostgreSQL nao sobe de novo)
n_de() { grep -n -m1 -E -- "$1" "$at/chamadas" | cut -d: -f1; }
pg=$(n_de '^compose rm .*postgres-oltp'); ld=$(n_de '^compose rm .*liga-dados')
vm=$(n_de '^volume rm .*atualizar_momento( |$)'); up=$(n_de '^compose up -d postgres-oltp')
[ -n "$pg" ] && [ -n "$ld" ] && [ -n "$vm" ] && [ -n "$up" ] && [ "$pg" -lt "$vm" ] && [ "$ld" -lt "$vm" ] && [ "$vm" -lt "$up" ] \
  && ok "restaurar o momento recria o volume de dados da Liga" \
  || fal "o restaurar-momento precisa remover o liga-dados e o volume momento antes de subir o banco"

# --- 12. taxa de fraude: cada lugar diz qual regra mediu. Valores da base que vem
#         carregada (5.000 pedidos, momento v1-padrao-2026-09)
# (o docs/checklist.md fica de fora: o aluno marca nele, e mudar o arquivo trava o git pull)
for f in README.md docs/faq.md docs/validacao_evidencia.md; do
  t=$(tr -d '*' < "$f")
  grep -qiE 'localiza[^;|]{0,60}0,9%' <<< "$t" && grep -qiE '(aparelho|device)[^;|]{0,60}3,5%' <<< "$t" \
    && grep -qiE '(um|uma) ou outr[ao][^;|]{0,20}4,4%' <<< "$t" \
    && ok "$f: a taxa de fraude diz a regra" || fal "$f: diga a regra junto do valor (localizacao 0,9%, aparelho 3,5%, um ou outro 4,4%)"
  solto=$(grep -nE '(^|[^,0-9])1% (hist|de pedidos)|~1%|5% streaming|~5% \(streaming|a conta dobra' <<< "$t"
          grep -nF '4,7%' <<< "$t" | grep -vF 'rótulo')
  [ -z "$solto" ] && ok "$f: sem numero solto de fraude" || fal "$f: numero sem a regra que o mediu: $(cut -d: -f1 <<< "$solto" | tr '\n' ' ')(linhas)"
done

# --- 13. o curso e baixado dentro de ~/jornada, e os guias entram nessa pasta
for f in docs/linux.md docs/windows.md; do
  grep -qx 'mkdir -p ~/jornada' "$f" && grep -qx 'cd ~/jornada' "$f" && ! grep -qE '^cd ~$|cd ~/jornada_dados' "$f" \
    && ok "$f: o clone vai para ~/jornada" || fal "$f: baixe o curso em ~/jornada (e use 'cd ~/jornada/jornada_dados')"
done

echo
[ "$falhas" -eq 0 ] || { echo "  testar_guardas: REPROVADO ($falhas)"; exit 1; }
echo "  testar_guardas: aprovado"