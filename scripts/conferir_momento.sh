#!/usr/bin/env bash
# ==========================================================================
# conferir_momento.sh - confere, byte a byte, que o banco transacional bate
# com o momento congelado da Liga. Exporta cada tabela do OLTP (schema public)
# ordenada pela chave e compara o sha256 com o que esta gravado em
# liga.momento (do MOMENTO.json). Verde = os dados batem; vermelho (saida
# != 0) = alguem mexeu nos dados. Chamado pelo alvo conferir-momento (liga.mk).
# ==========================================================================
set -eu
DC="${DC:-docker compose}"
SVC=postgres-oltp
U=sudoers
D=liga_sudoers

falhou=0
while IFS='|' read -r arq sel; do
  [ -z "$arq" ] && continue
  esp=$($DC exec -T $SVC psql -tAq -U "$U" -d "$D" \
        -c "SELECT conteudo->'arquivos'->'$arq'->>'sha256' FROM liga.momento LIMIT 1" </dev/null)
  got=$($DC exec -T $SVC psql -q -U "$U" -d "$D" \
        -c "\\copy ($sel) TO STDOUT WITH (FORMAT csv)" </dev/null 2>/dev/null | sha256sum | cut -d' ' -f1)
  if [ "$esp" = "$got" ]; then
    echo "ok    $arq"
  else
    echo "ERRO  $arq  banco=$got  momento=$esp"
    falhou=1
  fi
done <<'EOF'
categorias.csv|SELECT id, descricao FROM public.categorias ORDER BY id
produtos.csv|SELECT id, id_categoria, descricao, valor_unit FROM public.produtos ORDER BY id
pessoas.csv|SELECT id, nome, sexo, dt_nasc FROM public.pessoas ORDER BY id
pedidos.csv|SELECT id, id_pessoa, dt_venda, valor_total FROM public.pedidos ORDER BY id
itens_pedidos.csv|SELECT id_pedido, id_produto, qtde, valor_total FROM public.itens_pedidos ORDER BY id_pedido, id_produto
auditoria_pedidos.csv|SELECT id_pedido, dispositivo, geohash, telefone FROM public.auditoria_pedidos ORDER BY id_pedido
EOF

[ "$falhou" = 0 ] || exit 1
