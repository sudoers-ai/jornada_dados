# j1: o conector volta a rodar e a cliente nova sai do cadastro
no_ar debezium && dex debezium curl -s -m 10 -X PUT http://localhost:8083/connectors/postgres-connector-pessoas/resume >/dev/null
if [ -f "$ESTADO/j1.marca" ] && no_ar postgres_oltp; then
  oltp "DELETE FROM pessoas WHERE nome = 'Cliente Nova $(cat "$ESTADO/j1.marca")'" >/dev/null
fi
rm -f "$ESTADO/j1.marca"
