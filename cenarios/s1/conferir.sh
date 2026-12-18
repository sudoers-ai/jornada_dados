# s1: uma linha por cliente, com o ultimo valor, tambem depois de eventos novos
precisa_no_ar spark minio
S1_PASTA=raw/topics/crm.public.contatos
if spark_ocupado; then falhou "há um spark-sql aberto em outro terminal: feche-o para a conferência rodar"; return 0; fi
if [ ! -f chamados/s1.sql ]; then falhou "não achei o chamados/s1.sql (o original está em cenarios/s1/consulta.sql)"; return 0; fi

# 1. o raw continua como chegou
mexidos=0
for f in $(cd cenarios/s1/eventos && find . -name '*.json' | sort); do
  f=${f#./}
  mc_ cat "c/$S1_PASTA/$f" | cmp -s - "cenarios/s1/eventos/$f" || mexidos=$((mexidos + 1))
done
if [ "$mexidos" != 0 ]; then
  falhou "$mexidos arquivo(s) de eventos em s3a://$S1_PASTA/ foram apagados ou alterados: o raw é o histórico (para recomeçar: make cenario c=s1)"
  return 0
fi
passou "os eventos do raw estão como chegaram"

# 2. chegam eventos novos, na pasta de hoje: um cliente muda de telefone duas vezes (o arquivo
#    da segunda mudanca tem o nome menor, e o servidor dela grava no horario de Brasilia), outro
#    muda uma vez, um cliente novo entra, outro sai, e um evento vem repetido
read -r s1_lsn s1_off s1_n s1_ult < "$ESTADO/s1.contador"
set -- $(cat "$ESTADO/s1.vivos")
s1_qtd=$#
s1_x=$(eval echo "\${$((RANDOM % s1_qtd + 1))}")
s1_y=$s1_x; while [ "$s1_y" = "$s1_x" ]; do s1_y=$(eval echo "\${$((RANDOM % s1_qtd + 1))}"); done
s1_d=$s1_x; while [ "$s1_d" = "$s1_x" ] || [ "$s1_d" = "$s1_y" ]; do s1_d=$(eval echo "\${$((RANDOM % s1_qtd + 1))}"); done
s1_z=$((2000 + s1_n))
s1_nome() { grep "^$1;" cenarios/s1/clientes.txt "$ESTADO/s1.novos" 2>/dev/null | head -1 | cut -d';' -f2; }
s1_tel()  { printf '119%08d' $(( (RANDOM * 32768 + RANDOM) % 100000000 )); }
s1_evento() {  # op id nome telefone atualizado_em(us) lsn ts_ms(da origem)
  local antes=null depois=null
  if [ "$1" = d ]; then antes="{\"id\":$2,\"nome\":null,\"telefone\":null,\"atualizado_em\":null}"
  else depois="{\"id\":$2,\"nome\":\"$3\",\"telefone\":\"$4\",\"atualizado_em\":$5}"; fi
  printf '{"before":%s,"after":%s,"source":{"version":"2.3.0.Final","connector":"postgresql","name":"crm","ts_ms":%s,"snapshot":"false","db":"crm","sequence":"[\\"%s\\",\\"%s\\"]","schema":"public","table":"contatos","txId":%s,"lsn":%s,"xmin":null},"op":"%s","ts_ms":%s,"transaction":null}\n' \
    "$antes" "$depois" "$7" "$(($6 - 120))" "$6" "$(($6 / 3000))" "$6" "$1" "$(($7 + 350))"
}
s1_novos=(Roberta\ Sales Diego\ Fontoura Larissa\ Brandao Mateus\ Correia Patricia\ Lobo Gustavo\ Rezende Tatiane\ Moura Leandro\ Pires)
s1_agora=$(date +%s)
# o horario nunca volta atras: os eventos desta conferencia sao todos depois dos da anterior
[ "$s1_agora" -gt $(( ${s1_ult:-0} + 3000 )) ] || s1_agora=$(( ${s1_ult:-0} + 3001 ))
s1_p1=$(s1_tel); s1_p2=$(s1_tel); s1_p3=$(s1_tel); s1_p4=$(s1_tel)
s1_nz=${s1_novos[$((s1_n % 8))]}
s1_dia=$(date -u +year=%Y/month=%m/day=%d)
s1_ev_x1=$(s1_evento u "$s1_x" "$(s1_nome "$s1_x")" "$s1_p1" "$(( (s1_agora - 3000) * 1000000 ))" $((s1_lsn + 1000)) "$(( (s1_agora - 3000) * 1000 ))")
s1_ev_y=$(s1_evento u "$s1_y" "$(s1_nome "$s1_y")" "$s1_p3" "$(( (s1_agora - 2400 - 10800) * 1000000 ))" $((s1_lsn + 2000)) "$(( (s1_agora - 2400) * 1000 ))")
s1_ev_z=$(s1_evento c "$s1_z" "$s1_nz" "$s1_p4" "$(( (s1_agora - 1800) * 1000000 ))" $((s1_lsn + 3000)) "$(( (s1_agora - 1800) * 1000 ))")
s1_ev_d=$(s1_evento d "$s1_d" "" "" "" $((s1_lsn + 4000)) "$(( (s1_agora - 1200) * 1000 ))")
s1_ev_x2=$(s1_evento u "$s1_x" "$(s1_nome "$s1_x")" "$s1_p2" "$(( (s1_agora - 600 - 10800) * 1000000 ))" $((s1_lsn + 5000)) "$(( (s1_agora - 600) * 1000 ))")
s1_grava() {
  docker exec -i -e MC_HOST_c=http://sudoers123:sudoers1234@localhost:9000 minio mc pipe "c/$S1_PASTA/$s1_dia/$1" >/dev/null
}
printf '%s\n' "$s1_ev_x2" "$s1_ev_z" "$s1_ev_y" | s1_grava "crm.public.contatos+0+$(printf %010d "$s1_off").json" \
  && printf '%s\n' "$s1_ev_x1" "$s1_ev_d" "$s1_ev_y" | s1_grava "crm.public.contatos+1+$(printf %010d $((s1_off + 1))).json"
if [ $? != 0 ]; then falhou "não consegui gravar os eventos novos no MinIO (make logs s=minio)"; return 0; fi
echo "$s1_z;$s1_nz" >> "$ESTADO/s1.novos"
echo "$((s1_lsn + 6000)) $((s1_off + 2)) $((s1_n + 1)) $s1_agora" > "$ESTADO/s1.contador"
echo " $* $s1_z " | sed "s/ $s1_d / /" | xargs > "$ESTADO/s1.vivos"
passou "chegaram eventos novos na pasta de hoje: o cliente $s1_x mudou de telefone duas vezes, o $s1_z entrou e o $s1_d saiu"

# 3. roda o chamados/s1.sql de novo e compara com o certo, calculado aqui direto dos arquivos
echo "  (rodando o seu chamados/s1.sql e conferindo no Spark: até 1 minuto)"
s1_arq=$(mktemp); s1_err=$(mktemp)
{ cat chamados/s1.sql; printf '\n;\nSELECT "S1#OK";\n'; cat <<EOF
CREATE OR REPLACE TEMPORARY VIEW s1_certo AS
SELECT id, nome, telefone FROM (
  SELECT coalesce(after.id, before.id) AS id, op, after.nome AS nome, after.telefone AS telefone,
         row_number() OVER (PARTITION BY coalesce(after.id, before.id) ORDER BY source.lsn DESC) AS n
  FROM json.\`s3a://$S1_PASTA/\`) t
WHERE n = 1 AND op <> 'd';
CREATE OR REPLACE TEMPORARY VIEW s1_aluno AS
SELECT CAST(id AS BIGINT) AS id, CAST(nome AS STRING) AS nome, CAST(telefone AS STRING) AS telefone FROM chamados.contatos;
SELECT 'S1#R', (SELECT count(*) FROM s1_aluno), (SELECT count(DISTINCT id) FROM s1_aluno), (SELECT count(*) FROM s1_certo),
  (SELECT count(*) FROM s1_certo c LEFT ANTI JOIN s1_aluno a ON a.id = c.id),
  (SELECT count(DISTINCT a.id) FROM s1_aluno a LEFT ANTI JOIN s1_certo c ON a.id = c.id),
  (SELECT count(DISTINCT c.id) FROM s1_certo c JOIN s1_aluno a ON a.id = c.id WHERE NOT (a.nome <=> c.nome AND a.telefone <=> c.telefone)),
  (SELECT count(*) FROM s1_aluno WHERE id = $s1_x AND telefone = '$s1_p2'),
  (SELECT count(*) FROM s1_aluno WHERE id = $s1_z),
  (SELECT count(*) FROM s1_aluno WHERE id = $s1_d);
EOF
} > "$s1_arq"
s1_saida=$(spark_arquivo "$s1_arq" 2>"$s1_err")
s1_r=$(echo "$s1_saida" | grep '^S1#R' | tr '\t' ' ')
s1_erro=$(grep -E '^\[[A-Z_.]+\]|Error in query|Exception:' "$s1_err" | grep -v -E '^\s+at |WARN' | head -1 | cut -c1-220)
rm -f "$s1_arq" "$s1_err"
if ! echo "$s1_saida" | grep -q '^S1#OK'; then
  falhou "o seu chamados/s1.sql deu erro ao rodar de novo: ${s1_erro:-veja com make spark-sql f=chamados/s1.sql}"
elif [ -z "$s1_r" ]; then
  falhou "não consegui ler a chamados.contatos: ela precisa existir, com as colunas id, nome e telefone"
else
  set -- $s1_r
  linhas=$2; ids=$3; certo=$4; faltam=$5; sobram=$6; errados=$7; x_ok=$8; z_ok=$9; d_fica=${10}
  if [ "$x_ok" = 0 ] && [ "$z_ok" = 0 ] && [ "$d_fica" != 0 ]; then
    falhou "os eventos que acabaram de chegar (na pasta de hoje) não apareceram na chamados.contatos: o seu arquivo enxerga as pastas novas?"
  fi
  [ "$linhas" = "$ids" ] && passou "uma linha por cliente" \
    || falhou "$((linhas - ids)) linha(s) a mais: há cliente que aparece mais de uma vez na chamados.contatos"
  [ "$sobram" = 0 ] && passou "quem saiu do cadastro não está na tabela" \
    || falhou "$sobram cliente(s) que saíram do cadastro (op = d) continuam na chamados.contatos"
  [ "$faltam" = 0 ] && passou "ninguém do cadastro sumiu: $certo clientes" \
    || falhou "$faltam cliente(s) do cadastro sumiram da chamados.contatos (são $certo)"
  [ "$errados" = 0 ] && passou "o nome e o telefone de cada cliente são os da última alteração" \
    || falhou "$errados cliente(s) com nome ou telefone que não é o da última alteração"
  [ "$x_ok" = 1 ] && passou "o telefone que o cliente $s1_x acabou de trocar (duas vezes) está certo" \
    || falhou "o cliente $s1_x acabou de trocar de telefone duas vezes, e a tabela não mostra a última troca"
fi
