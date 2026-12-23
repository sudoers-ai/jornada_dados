# p2: um produto apagado do cadastro sai da bronze e da silver na carga seguinte, e os outros ficam.
# A conferencia cadastra um produto de teste, roda a carga, apaga o produto e roda a carga de novo.
precisa_no_ar postgres_oltp spark minio
if spark_ocupado; then
  falhou "há um spark-sql aberto em outro terminal: feche-o para a conferência rodar a carga"
else
  id=$(oltp "INSERT INTO produtos (id_categoria, descricao, valor_unit)
             VALUES (4, 'Produto de teste da conferência p2', 1.00) RETURNING id")
  [ -n "$id" ] && echo "$id" >> "$ESTADO/p2.ids"
  echo "  (a conferência cadastrou o produto de teste $id e roda a carga do bronze e da silver: uns 3 minutos no total)"
  if [ -z "$id" ]; then
    falhou "não consegui cadastrar o produto de teste no postgres_oltp"
  elif ! carga bronze silver; then
    falhou "$CARGA_ERRO (a saída está em chamados/p2.carga.log)"
  elif [ "$(spark_sql "SELECT count(*) FROM silver.dim_produtos WHERE id = $id" | tail -1)" != 1 ]; then
    falhou "o produto de teste $id não chegou à silver.dim_produtos: a carga tem que continuar trazendo os produtos novos"
  else
    passou "um produto novo (o de teste, $id) chega à silver.dim_produtos"
    if [ -z "$(oltp "DELETE FROM produtos WHERE id = $id RETURNING id")" ]; then
      falhou "não consegui apagar o produto de teste $id do cadastro (ele ganhou um pedido?). Rode de novo"
    else
      echo "  (a conferência apagou o produto $id do cadastro e roda a carga de novo)"
      if ! carga bronze silver; then
        falhou "$CARGA_ERRO (a saída está em chamados/p2.carga.log)"
      else
        passou "a carga do bronze e da silver rodou sem erro, como na DAG"
        ids=$(sort -u "$ESTADO/p2.ids" | tr '\n' ',' | sed 's/,$//')
        # o que o streaming vendeu nao sai do cadastro, e por isso segue no lake: nao conta aqui
        ficam=$(oltp "SELECT id FROM produtos WHERE id IN ($ids)")
        [ -z "$ficam" ] || ids=$(tr ',' '\n' <<< "$ids" | grep -vxF "$ficam" | tr '\n' ',' | sed 's/,$//')
        r=$(spark_sql "WITH o AS (SELECT p.id FROM oltp.produtos p JOIN oltp.categorias c ON c.id = p.id_categoria)
          SELECT 'R',
            (SELECT count(*) FROM bronze.produtos WHERE id IN ($ids)),
            (SELECT count(*) FROM silver.dim_produtos WHERE id IN ($ids)),
            (SELECT count(*) FROM bronze.produtos b LEFT ANTI JOIN oltp.produtos p ON p.id = b.id),
            (SELECT count(*) FROM silver.dim_produtos d LEFT ANTI JOIN oltp.produtos p ON p.id = d.id),
            (SELECT count(*) FROM oltp.produtos p LEFT ANTI JOIN bronze.produtos b ON b.id = p.id),
            (SELECT count(*) FROM o LEFT ANTI JOIN silver.dim_produtos d ON d.id = o.id),
            (SELECT count(*) - count(DISTINCT id) FROM silver.dim_produtos),
            (SELECT count(*) FROM o)" | grep '^R' | tr '\t' ' ')
        if [ -z "$r" ]; then
          falhou "não consegui ler a bronze.produtos e a silver.dim_produtos no Spark"
        else
          set -- $r
          cb=$2; cs=$3; fb=$4; fs=$5; mb=$6; ms=$7; dup=$8; total=$9
          [ "$cb" = 0 ] && [ "$fb" = 0 ] && passou "os produtos apagados do cadastro saíram da bronze.produtos" \
            || falhou "$fb produto(s) apagado(s) do cadastro continuam na bronze.produtos (o liquidificador ou o de teste entre eles: $cb)"
          [ "$cs" = 0 ] && [ "$fs" = 0 ] && passou "os produtos apagados do cadastro saíram da silver.dim_produtos" \
            || falhou "$fs produto(s) apagado(s) do cadastro continuam na silver.dim_produtos (o liquidificador ou o de teste entre eles: $cs)"
          [ "$mb" = 0 ] && [ "$ms" = 0 ] && [ "$dup" = 0 ] && passou "os outros $total produtos do cadastro continuam lá, uma linha cada" \
            || falhou "faltam produtos do cadastro no lake ($mb na bronze, $ms na silver) ou há repetidos ($dup)"
        fi
      fi
    fi
  fi
fi
