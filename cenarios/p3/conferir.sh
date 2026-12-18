# p3: a carga do bronze processa so as avaliacoes novas e as editadas, e a tabela continua igual ao cadastro.
# A conferencia cadastra 40 avaliacoes (de itens que ja tinham uma), edita 15 e roda a carga do bronze.
precisa_no_ar postgres_oltp spark minio
if [ -z "$(find dbt_project/models -name avaliacoes.sql 2>/dev/null)" ]; then
  falhou "o modelo avaliacoes.sql sumiu do dbt (o original está em cenarios/p3/modelo.sql)"
elif ! oltp_v "SELECT to_regclass('avaliacoes') IS NOT NULL"; then
  falhou "a tabela avaliacoes sumiu do cadastro: abra o chamado de novo (make cenario c=p3)"
elif spark_ocupado; then
  falhou "há um spark-sql aberto em outro terminal: feche-o para a conferência rodar a carga"
else
  oltp "UPDATE avaliacoes SET nota = 1, comentario = 'Mudou de ideia'
          WHERE id IN (SELECT id FROM avaliacoes WHERE nota = 5 ORDER BY random() LIMIT 15);
        INSERT INTO avaliacoes (id_pedido, id_produto, nota, comentario)
          SELECT id_pedido, id_produto, 4, 'Avaliou de novo' FROM avaliacoes ORDER BY random() LIMIT 40;" >/dev/null
  echo "  (a conferência editou 15 avaliações, cadastrou 40 e roda a carga do bronze: uns 30 segundos)"
  if ! carga bronze; then
    falhou "$CARGA_ERRO (a saída está em chamados/p3.carga.log)"
  elif [ "$(dbt_status avaliacoes)" != success ]; then
    falhou "a carga do bronze não rodou o modelo avaliacoes"
  else
    passou "a carga do bronze rodou sem erro, com o modelo avaliacoes"
    set -- $(oltp "SELECT count(*) || ' ' || sum(nota) FROM avaliacoes")
    total=$1; notas=$2
    saida=$(spark_sql "SELECT '@h'; DESCRIBE HISTORY bronze.avaliacoes LIMIT 1;
                       SELECT 'R', count(*), count(DISTINCT id), sum(nota) FROM bronze.avaliacoes;")
    h=$(echo "$saida" | sed -n '/^@h/{n;p}')
    op=$(echo "$h" | cut -f5)
    proc=$(echo "$h" | grep -o '"numSourceRows":"[0-9]*"' | grep -o '[0-9]*')
    [ -n "$proc" ] || proc=$(echo "$h" | grep -o '"numOutputRows":"[0-9]*"' | grep -o '[0-9]*')
    r=$(echo "$saida" | grep '^R' | tr '\t' ' ')
    if [ -z "$r" ] || [ -z "$op" ]; then
      falhou "não consegui ler a bronze.avaliacoes e o histórico dela no Spark"
    else
      set -- $r
      linhas=$2; ids=$3; soma=$4
      case "$op" in
        *"TABLE AS SELECT"*)
          falhou "a carga reescreveu a bronze.avaliacoes inteira ($op, ${proc:-?} linhas): tem que trazer só o que mudou (recriou a tabela agora? confira de novo)" ;;
        *)
          if [ -n "$proc" ] && [ "$proc" -lt $((total / 2)) ] 2>/dev/null; then
            passou "a carga processou só $proc linha(s) ($op), e não as $total"
          else
            falhou "a carga processou ${proc:-?} linhas ($op) de $total: tem que trazer só o que mudou"
          fi ;;
      esac
      [ "$linhas" = "$total" ] && [ "$ids" = "$total" ] && passou "as $total avaliações do cadastro estão na bronze.avaliacoes, uma linha cada" \
        || falhou "a bronze.avaliacoes tem $linhas linhas ($ids avaliações diferentes); o cadastro tem $total"
      [ "$soma" = "$notas" ] && passou "as notas batem com o cadastro, inclusive as editadas" \
        || falhou "a soma das notas na bronze.avaliacoes dá $soma, e no cadastro $notas: alguma avaliação editada não chegou"
    fi
  fi
fi
