# j3: uma linha por estado, os numeros certos, ninguem some
precisa_no_ar postgres_olap
if [ "$(olap "SELECT to_regclass('chamados.pedidos_por_uf') IS NOT NULL")" != t ]; then
  falhou "a view chamados.pedidos_por_uf não existe: recrie com make sql f=chamados/j3.sql"
else
  # o certo vem das regioes escritas aqui, e nao da tabela (que o aluno poderia mudar)
  r=$(olap "WITH regioes(prefixo, uf) AS (VALUES ('6gy','SP'),('75c','RJ'),('7h2','MG'),('7js','BA'),('6fe','RS'),('7nx','PE'),('7pk','CE'),('6vj','DF'),('6gk','PR'),('6xm','AM')),
            certo AS (SELECT g.uf, count(DISTINCT f.id_pedido) AS pedidos
                      FROM public.fato_pedidos f JOIN regioes g ON g.prefixo = left(f.geohash, 3) GROUP BY 1),
            aluno AS (SELECT uf::text AS uf, pedidos::bigint AS pedidos FROM chamados.pedidos_por_uf)
            SELECT (SELECT count(*) FROM aluno WHERE uf IS NULL OR uf NOT IN (SELECT uf FROM regioes)) || ' ' ||
                   (SELECT coalesce(sum(pedidos), 0) FROM aluno) || ' ' ||
                   (SELECT count(DISTINCT id_pedido) FROM public.fato_pedidos) || ' ' ||
                   (SELECT count(*) FROM certo c LEFT JOIN aluno a USING (uf) WHERE a.pedidos IS DISTINCT FROM c.pedidos) || ' ' ||
                   (SELECT coalesce(sum(pedidos), 0) FROM certo WHERE uf NOT IN ('SP', 'MG', 'RJ')) || ' ' ||
                   (SELECT count(*) FROM public.fato_pedidos)" 2>&1)
  set -- $r
  if [ $# -ne 6 ]; then
    falhou "não consegui ler a view: ela precisa ter as colunas uf e pedidos"
  else
    sem_uf=$1; soma=$2; total=$3; errados=$4; fora=$5; itens=$6
    [ "$itens" = 14976 ] && passou "public.fato_pedidos intacta" || falhou "a public.fato_pedidos mudou: o chamado se resolve na consulta"
    [ "$sem_uf" = 0 ] && passou "todo pedido tem estado (nenhum ??)" || falhou "$sem_uf linha(s) sem estado conhecido: o geohash não achou a região"
    [ "$soma" = "$total" ] && passou "ninguém sumiu: os $total pedidos estão na conta" || falhou "a view soma $soma pedidos; são $total"
    if [ "$errados" = 0 ]; then
      passou "o número de cada estado bate"
      passou "fora da área (fora de SP, MG e RJ): $fora pedidos"
    else
      falhou "$errados estado(s) com o número errado"
    fi
  fi
fi
