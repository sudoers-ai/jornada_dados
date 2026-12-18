# s3: o lote errado saiu do painel, o ruim e barrado inteiro, e o bom passa
precisa_no_ar postgres_olap
s3_psql() { LIMITE=60 dex -i postgres_olap psql -X -q -At -U sudoers -d liga_sudoers_dw; }
if [ "$(olap "SELECT to_regprocedure('chamados.publicar_lote(integer)') IS NOT NULL AND to_regclass('chamados.vendas') IS NOT NULL")" != t ]; then
  falhou "a função chamados.publicar_lote(integer) ou a tabela chamados.vendas não existe: rode make sql f=chamados/s3.sql (ou abra de novo: make cenario c=s3)"
  return 0
fi

# 1. o que ja estava la: o lote do dia 26, os que esperavam, os lotes bons e o que o parceiro mandou
s3_md5=$(olap "SELECT (SELECT md5(string_agg(concat_ws(':', id_pedido, id_pessoa, dt_venda, valor, lote), ',' ORDER BY lote, id_pedido))
              FROM chamados.vendas WHERE lote BETWEEN 101 AND 107) || ' ' ||
             (SELECT md5(string_agg(concat_ws(':', lote, id_pedido, id_pessoa, dt_venda, valor), ',' ORDER BY lote, id_pedido, valor))
              FROM chamados.stg_vendas WHERE lote BETWEEN 101 AND 110) || ' ' ||
             (SELECT md5(string_agg(concat_ws(':', lote, dia, pedidos, valor_total), ',' ORDER BY lote))
              FROM chamados.lotes WHERE lote BETWEEN 101 AND 110)")
set -- $s3_md5 x x x; s3_m_vendas=$1; s3_m_stg=$2; s3_m_lotes=$3
set -- $(cat "$ESTADO/s3.md5") y y y
s3_l() {  # status, linhas no publicado e se batem com a recepcao
  olap "SELECT lower(l.status) || ' ' || (SELECT count(*) FROM chamados.vendas v WHERE v.lote = l.lote) || ' ' ||
               ((SELECT count(*) || ':' || coalesce(sum(valor), 0) FROM chamados.vendas v WHERE v.lote = l.lote) =
                (SELECT count(*) || ':' || coalesce(sum(valor), 0) FROM chamados.stg_vendas s WHERE s.lote = l.lote))
        FROM chamados.lotes l WHERE l.lote = $1"
}
read -r s3_st108 s3_n108 x <<< "$(s3_l 108)"
read -r s3_st109 s3_n109 s3_ok109 <<< "$(s3_l 109)"
read -r s3_st110 s3_n110 x <<< "$(s3_l 110)"
if [ "$s3_n108" != 0 ]; then falhou "o lote que levou o dia 26 ao painel continua lá"
elif [ "$s3_st108" != barrado ]; then falhou "o lote do dia 26 saiu do painel, mas o status dele é '$s3_st108': um lote ruim fica com status 'barrado'"
else passou "o lote do dia 26 (em centavos) saiu do painel e está barrado"; fi
if [ "$s3_st109" = publicado ] && [ "$s3_ok109" = true ]; then passou "o lote de hoje, que estava esperando, foi publicado inteiro"
else falhou "o lote que estava esperando (o do dia 27) não foi publicado inteiro: status '$s3_st109', $s3_n109 pedido(s) no painel"; fi
if [ "$s3_n110" != 0 ]; then falhou "um lote que estava esperando entrou no painel e não devia: os pedidos dele já tinham sido publicados"
elif [ "$s3_st110" != barrado ]; then falhou "um lote que estava esperando ainda está com status '$s3_st110': passe-o pela chamados.publicar_lote"
else passou "o lote do dia 24 reenviado ficou barrado"; fi
[ "$s3_m_vendas" = "$1" ] && passou "os lotes bons já publicados (101 a 107) continuam no painel, sem mudança" \
  || falhou "os lotes bons já publicados (101 a 107) mudaram no painel: eles não podem mudar"
[ "$s3_m_stg $s3_m_lotes" = "$2 $3" ] && passou "a recepção e o controle dos lotes do parceiro não mudaram" \
  || falhou "a recepção (stg_vendas) ou o controle (lotes) do parceiro mudou: o lote ruim é barrado, e não consertado"

# 2. a conferencia manda lotes de teste e chama a sua funcao para cada um
echo "  (mandando 9 lotes de teste para a sua chamados.publicar_lote)"
sql_dw cenarios/s3/teste.sql >/dev/null 2>&1 || { falhou "não consegui criar os lotes de teste no DW"; return 0; }
for s3_t in 9001 9002 9003 9004 9005 9006 9007 9008 9009; do echo "SELECT chamados.publicar_lote($s3_t);"; done | s3_psql >/dev/null 2>&1
s3_res=$(olap "SELECT string_agg(l.lote || ':' || lower(l.status) || ':' || (SELECT count(*) FROM chamados.vendas v WHERE v.lote = l.lote), ' ' ORDER BY l.lote)
               FROM chamados.lotes l WHERE l.lote BETWEEN 9001 AND 9009")
olap "DELETE FROM chamados.vendas WHERE lote BETWEEN 9001 AND 9099; DELETE FROM chamados.stg_vendas WHERE lote BETWEEN 9001 AND 9099;
      DELETE FROM chamados.lotes WHERE lote BETWEEN 9001 AND 9099;" >/dev/null
s3_teste() {  # lote: status e linhas no publicado
  echo " $s3_res " | grep -o " $1:[^ ]*" | cut -d: -f2,3 | tr ':' ' '
}
for s3_t in 9001 9009; do
  read -r st n <<< "$(s3_teste $s3_t)"
  [ "$st" = publicado ] && [ "$n" = 5 ] && passou "lote de teste bom ($s3_t): publicado, com os 5 pedidos" \
    || falhou "um lote de teste bom ($s3_t) não foi publicado inteiro: status '${st:-?}', ${n:-0} de 5 pedidos no painel"
done
for s3_par in "9002:o valor em centavos (a soma não bate com o controle)" "9003:um pedido a menos que o controle" \
              "9004:pedidos que já estavam no painel (um lote reenviado)" "9005:um pedido sem cliente" \
              "9006:um pedido com valor negativo" "9007:um pedido de outro dia" "9008:um pedido repetido dentro do lote"; do
  s3_t=${s3_par%%:*}; s3_o=${s3_par#*:}
  read -r st n <<< "$(s3_teste $s3_t)"
  if [ "${n:-0}" != 0 ]; then falhou "um lote de teste com $s3_o entrou no painel ($n linhas)"
  elif [ "$st" != barrado ]; then falhou "um lote de teste com $s3_o não entrou, mas ficou com status '${st:-?}': o barrado fica com status 'barrado' (um RAISE EXCEPTION desfaz também o UPDATE do status)"
  else passou "barrado: $s3_o"; fi
done
