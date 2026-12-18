# s2: os tres dias batem, os outros nao foram regravados, e o chamados/s2.sql refaz o periodo de novo
precisa_no_ar spark minio
if spark_ocupado; then falhou "há um spark-sql aberto em outro terminal: feche-o para a conferência rodar"; return 0; fi
if [ ! -f chamados/s2.sql ]; then falhou "não achei o chamados/s2.sql (o original está em cenarios/s2/consulta.sql)"; return 0; fi
if cmp -s chamados/s2.sql cenarios/s2/consulta.sql; then
  falhou "o chamados/s2.sql ainda é a carga da noite, que regrava a tabela inteira: transforme-o no reprocessamento do período que veio errado"
  return 0
fi
read -r s2_d1 s2_d3 < "$ESTADO/s2.periodo"
read -r s2_qtd s2_soma < "$ESTADO/s2.origem"
s2_n=$(cat "$ESTADO/s2.ajustes" 2>/dev/null || echo 0)
echo $((s2_n + 1)) > "$ESTADO/s2.ajustes"

# 1. um ajuste da origem num dos tres dias (um item novo), e o chamados/s2.sql roda de novo
s2_dia=$(printf '2025-01-%02d' $(( 10#${s2_d1##*-} + RANDOM % 3 )))
s2_valor="$((RANDOM % 900 + 50)).$(printf %02d $((RANDOM % 100)))"
s2_arq=$(mktemp); s2_err=$(mktemp)
{ printf 'INSERT INTO chamados.vendas_itens VALUES (%s, 0, DATE%s, 1, %s);\nSELECT "S2#A";\n' "$((900001 + s2_n))" "'$s2_dia'" "$s2_valor"
  cat chamados/s2.sql; printf '\n;\nSELECT "S2#OK";\n'; cat <<'EOF'
SELECT 'S2#ORIGEM', count(*), CAST(sum(valor) AS DECIMAL(14,2)) FROM chamados.vendas_itens WHERE id_pedido < 900000;
WITH certo AS (SELECT dt_venda, count(DISTINCT id_pedido) AS p, count(*) AS i, CAST(sum(valor) AS DECIMAL(14,2)) AS v
               FROM chamados.vendas_itens GROUP BY dt_venda),
     aluno AS (SELECT dt_venda, count(*) AS linhas, max(pedidos) AS p, max(itens) AS i, CAST(max(valor) AS DECIMAL(14,2)) AS v
               FROM chamados.vendas_dia GROUP BY dt_venda)
SELECT 'S2#D', CAST(coalesce(c.dt_venda, a.dt_venda) AS STRING), coalesce(a.linhas, 0),
       CASE WHEN c.dt_venda IS NOT NULL AND a.p = c.p AND a.i = c.i AND a.v = c.v THEN 1 ELSE 0 END
FROM certo c FULL OUTER JOIN aluno a ON a.dt_venda = c.dt_venda;
SELECT DISTINCT 'S2#F', CAST(dt_venda AS STRING), input_file_name() FROM chamados.vendas_dia;
EOF
} > "$s2_arq"
echo "  (lançando um ajuste na origem e rodando o seu chamados/s2.sql no Spark: até 2 minutos)"
s2_saida=$(spark_arquivo "$s2_arq" 2>"$s2_err")
s2_erro=$(grep -E '^\[[A-Z_.]+\]|Error in query|Exception:' "$s2_err" | grep -v -E '^\s+at |WARN' | head -1 | cut -c1-220)
rm -f "$s2_arq" "$s2_err"
if ! echo "$s2_saida" | grep -q '^S2#A'; then
  falhou "não consegui lançar o ajuste na origem (chamados.vendas_itens): ${s2_erro:-veja make logs s=spark}. Se as tabelas sumiram, abra de novo: make cenario c=s2"
  return 0
fi
passou "a conferência lançou um ajuste de R$ $s2_valor na origem, no dia $s2_dia, e rodou o seu chamados/s2.sql"
if ! echo "$s2_saida" | grep -q '^S2#OK'; then
  falhou "o seu chamados/s2.sql deu erro: ${s2_erro:-veja com make spark-sql f=chamados/s2.sql}"
  return 0
fi

# 2. a origem, os dias e os arquivos
s2_o=$(echo "$s2_saida" | grep '^S2#ORIGEM' | cut -f2,3 | tr '\t' ' ')
s2_dias=$(echo "$s2_saida" | grep '^S2#D' | cut -f2-4 | tr '\t' ' ')
s2_fora() { awk -v a="$s2_d1" -v b="$s2_d3" '$1 < a || $1 > b'; }
s2_agora=$(echo "$s2_saida" | grep '^S2#F' | cut -f2,3 | tr '\t' ' ' | s2_fora | sort)
s2_antes=$(s2_fora < "$ESTADO/s2.arquivos" | sort)
s2_regravados=$( { echo "$s2_antes"; echo "$s2_agora"; } | sort | uniq -u | awk 'NF {print $1}' | sort -u | wc -l | tr -d ' ')
s2_total=$(echo "$s2_dias" | grep -c .)
s2_sumiram=$(echo "$s2_dias" | awk '$2 == 0' | wc -l | tr -d ' ')
s2_dobrados=$(echo "$s2_dias" | awk '$2 > 1' | wc -l | tr -d ' ')
s2_periodo_ruins=$(echo "$s2_dias" | awk -v a="$s2_d1" -v b="$s2_d3" '$1 >= a && $1 <= b && $3 == 0' | wc -l | tr -d ' ')
s2_outros_ruins=$(echo "$s2_dias" | awk -v a="$s2_d1" -v b="$s2_d3" '($1 < a || $1 > b) && $3 == 0' | wc -l | tr -d ' ')
s2_ajuste_ok=$(echo "$s2_dias" | awk -v d="$s2_dia" '$1 == d && $2 == 1 && $3 == 1' | wc -l | tr -d ' ')

[ "$s2_o" = "$s2_qtd $s2_soma" ] && passou "a origem não mudou (fora os ajustes da conferência)" \
  || falhou "a origem (chamados.vendas_itens) mudou: o chamado se resolve na vendas_dia (para recomeçar: make cenario c=s2)"
[ "$s2_sumiram" = 0 ] && passou "nenhum dia sumiu da chamados.vendas_dia" \
  || falhou "$s2_sumiram dia(s) sumiram da chamados.vendas_dia (um INSERT OVERWRITE comum troca a tabela inteira)"
[ "$s2_regravados" = 0 ] && passou "os dias fora do período que veio errado não foram regravados" \
  || falhou "$s2_regravados dia(s) fora do período que veio errado foram regravados (os arquivos deles mudaram): refaça só os dias errados. O DESCRIBE HISTORY chamados.vendas_dia mostra as versões, e o RESTORE volta a tabela"
[ "$s2_dobrados" = 0 ] && passou "uma linha por dia: $s2_total dias" \
  || falhou "$s2_dobrados dia(s) com mais de uma linha: rodar o chamados/s2.sql de novo duplica o período?"
if [ "$s2_periodo_ruins" = 0 ]; then passou "os três dias que vieram errados batem com a origem, inclusive o ajuste"
elif [ "$s2_ajuste_ok" = 0 ]; then falhou "o dia $s2_dia não bate com a origem depois do ajuste: o chamados/s2.sql recalcula o período a partir da origem?"
else falhou "$s2_periodo_ruins dia(s) do período que veio errado ainda não batem com a origem"; fi
[ "$s2_outros_ruins" = 0 ] && passou "os outros dias continuam batendo com a origem" \
  || falhou "$s2_outros_ruins dia(s) fora do período não batem com a origem"
