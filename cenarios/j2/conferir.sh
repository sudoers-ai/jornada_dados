# j2: a tabela tem as colunas, as 120 linhas, os acentos e o total
precisa_no_ar spark minio
if spark_ocupado; then
  falhou "há um spark-sql aberto em outro terminal: feche-o para a conferência ler o catálogo"
else
  echo "  (lendo a tabela no Spark: uns 20 segundos)"
  # so ASCII no texto da consulta: o Java do container pode nao ler acento na linha de comando.
  # unhex('EFBFBD') e o caractere que aparece no lugar de um acento quebrado;
  # unhex('53C3A36F205061756C6F') e "São Paulo" em UTF-8.
  saida=$(spark_sql "SHOW TABLES IN chamados;
    SELECT 'R', count(*), round(sum(CAST(valor_total AS DECIMAL(12,2))), 2),
           sum(CASE WHEN cidade = decode(unhex('53C3A36F205061756C6F'), 'UTF-8') THEN 1 ELSE 0 END),
           sum(CASE WHEN instr(concat_ws(' ', cliente, cidade), decode(unhex('EFBFBD'), 'UTF-8')) > 0 THEN 1 ELSE 0 END),
           count(DISTINCT id_pedido)
    FROM chamados.pedidos_parceiro;")
  r=$(echo "$saida" | grep '^R' | tr '\t' ' ')
  if ! echo "$saida" | grep -q 'pedidos_parceiro'; then
    falhou "a tabela chamados.pedidos_parceiro não existe: crie com make spark-sql f=chamados/j2.sql"
  elif [ -z "$r" ]; then
    falhou "a tabela não tem as colunas id_pedido, cliente, cidade e valor_total: o Spark separou as colunas do arquivo?"
  else
    set -- $r
    linhas=$2; total=$3; sp=$4; quebrados=$5; ids=$6
    [ "$linhas" = 120 ] && [ "$ids" = 120 ] && passou "as 120 linhas do arquivo entraram, uma por pedido" \
      || falhou "a tabela tem $linhas linhas ($ids pedidos diferentes); o arquivo tem 120 pedidos"
    if [ "$quebrados" = 0 ] && [ "$sp" = 40 ]; then
      passou "os acentos estão certos (São Paulo aparece 40 vezes)"
    else
      falhou "$quebrados linha(s) com acento quebrado: o arquivo do parceiro não está em UTF-8"
    fi
    [ "$total" = "89639.02" ] && passou "o valor total bate: R$ 89639.02" \
      || falhou "o valor total deu $total; o do arquivo é 89639.02"
  fi
fi
