# p2: os produtos do chamado (e os de teste da conferencia) saem do cadastro e do lake.
# As suas mudancas nos modelos do dbt ficam como estao.
if [ -s "$ESTADO/p2.ids" ]; then
  ids=$(sort -u "$ESTADO/p2.ids" | tr '\n' ',' | sed 's/,$//')
  no_ar postgres_oltp && oltp "DELETE FROM produtos WHERE id IN ($ids)" >/dev/null
  if no_ar spark && ! spark_ocupado; then
    spark_sql "DELETE FROM bronze.produtos WHERE id IN ($ids); DELETE FROM silver.dim_produtos WHERE id IN ($ids);" >/dev/null
    rm -f "$ESTADO/p2.ids"
  else
    echo "  (o spark está fora do ar ou com um spark-sql aberto: os produtos do chamado continuam na bronze e na silver)"
  fi
fi
true
