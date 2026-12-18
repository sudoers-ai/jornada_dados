# p2: um produto apagado do cadastro continua no lake (o merge incremental do dbt so faz upsert)
precisa_no_ar postgres_oltp spark minio
precisa_etapa4
id=$(oltp "INSERT INTO produtos (id_categoria, descricao, valor_unit)
           VALUES (4, 'Liquidificador Turbo Liga 900W', 289.90) RETURNING id")
[ -n "$id" ] || recusa "Não consegui cadastrar o produto do chamado no postgres_oltp."
echo "$id" >> "$ESTADO/p2.ids"
echo "  Rodando a carga do bronze e da silver, como a DAG (uns 40 segundos)..."
carga bronze silver || recusa "A carga do dbt falhou antes do chamado: $CARGA_ERRO. Veja chamados/p2.carga.log"
[ -n "$(oltp "DELETE FROM produtos WHERE id = $id RETURNING id")" ] \
  || recusa "Não consegui apagar o produto $id do cadastro."
