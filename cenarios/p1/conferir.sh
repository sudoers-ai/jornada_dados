# p1: a carga inteira roda como a DAG, e a gold.receita_por_categoria bate com a silver
precisa_no_ar spark minio postgres_oltp
if [ -z "$(find dbt_project/models -name receita_por_categoria.sql 2>/dev/null)" ]; then
  falhou "o modelo receita_por_categoria.sql sumiu do dbt: o painel precisa dele (o original está em cenarios/p1/modelo.sql)"
elif spark_ocupado; then
  falhou "há um spark-sql aberto em outro terminal: feche-o para a conferência rodar a carga"
else
  echo "  (rodando a carga como a DAG: bronze, silver e gold, uns 2 minutos)"
  if ! carga bronze silver gold; then
    falhou "$CARGA_ERRO (a saída está em chamados/p1.carga.log)"
  elif [ "$(dbt_status receita_por_categoria)" != success ]; then
    falhou "a carga da gold não rodou o modelo receita_por_categoria"
  else
    passou "a carga inteira (bronze, silver e gold) rodou sem erro, com o modelo do Júlio"
    # o certo e calculado aqui, direto da silver
    saida=$(spark_sql "SELECT '@gold'; SHOW TABLES IN gold; SELECT '@fim';
      WITH certo AS (
        SELECT date_format(fp.dt_venda, 'yyyy-MM') AS mes, dpr.cat_desc AS categoria,
               count(DISTINCT fp.id_pedido) AS pedidos, round(sum(fp.valor_unit), 2) AS receita
        FROM silver.fato_pedidos fp JOIN silver.dim_produtos dpr ON dpr.id = fp.id_produto
        GROUP BY 1, 2),
      aluno AS (SELECT CAST(mes AS STRING) AS mes, CAST(categoria AS STRING) AS categoria,
                       CAST(pedidos AS BIGINT) AS pedidos, CAST(receita AS DOUBLE) AS receita
                FROM gold.receita_por_categoria)
      SELECT 'R', (SELECT count(*) FROM certo), (SELECT count(*) FROM aluno),
             (SELECT count(*) FROM certo c FULL OUTER JOIN aluno a ON a.mes = c.mes AND a.categoria = c.categoria
               WHERE a.pedidos IS DISTINCT FROM c.pedidos OR c.receita IS NULL OR a.receita IS NULL
                  OR abs(a.receita - c.receita) > 0.01),
             (SELECT count(*) FROM gold.itens_by_person);")
    tabelas=" $(echo "$saida" | sed -n '/^@gold/,/^@fim/p' | grep -v '^@' | tr '\n' ' ') "
    r=$(echo "$saida" | grep '^R' | tr '\t' ' ')
    copias=""
    for t in pessoas categorias produtos pedidos itens_pedidos auditoria_pedidos dim_pessoas dim_produtos fato_pedidos; do
      case "$tabelas" in *" $t "*) copias="$copias gold.$t" ;; esac
    done
    case "$tabelas" in *" receita_por_categoria "*) ;; *) r="" ;; esac
    if [ -z "$r" ]; then
      falhou "não consegui ler a gold.receita_por_categoria: ela precisa ter as colunas mes, categoria, pedidos e receita"
    else
      set -- $r
      grupos=$2; linhas=$3; errados=$4; itens=$5
      if [ "$errados" = 0 ] && [ "$linhas" = "$grupos" ]; then
        passou "a gold.receita_por_categoria bate com a silver: $linhas linhas (mês e categoria)"
      else
        falhou "a gold.receita_por_categoria tem $linhas linha(s), e $errados não batem com a silver (são $grupos pares de mês e categoria)"
      fi
      [ "${itens:-0}" -gt 0 ] 2>/dev/null && passou "gold.itens_by_person continua lá: $itens linhas" \
        || falhou "a gold.itens_by_person está vazia ou sumiu"
    fi
    if [ -z "$copias" ]; then
      passou "a gold não tem cópia de tabelas das outras camadas"
    else
      falhou "a gold ganhou cópia(s) de outras camadas:$copias. O modelo tem que ler a silver; apague as cópias (DROP TABLE)"
    fi
  fi
fi
