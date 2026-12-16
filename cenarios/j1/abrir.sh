# j1: o conector do Debezium pausado, e uma cliente nova no cadastro enquanto isso
precisa_no_ar postgres_oltp kafka debezium
[ "$(conector postgres-connector-pessoas)" = RUNNING ] \
  || recusa "Este chamado vem depois da etapa 3: o conector postgres-connector-pessoas precisa estar rodando (debezium/README.md). Confira com: make conferir e=3"
dex debezium curl -s -m 10 -X PUT http://localhost:8083/connectors/postgres-connector-pessoas/pause >/dev/null
for i in $(seq 1 20); do [ "$(conector postgres-connector-pessoas)" = PAUSED ] && break; sleep 1; done
[ "$(conector postgres-connector-pessoas)" = PAUSED ] || recusa "Não consegui pausar o conector. Veja: make logs s=debezium"
marca="J1-$(date +%s)"
echo "$marca" > "$ESTADO/j1.marca"
oltp "INSERT INTO pessoas (id, nome, sexo, dt_nasc) VALUES ((SELECT max(id) + 1 FROM pessoas), 'Cliente Nova $marca', 'F', '1995-03-12')" >/dev/null \
  || recusa "Não consegui cadastrar a cliente nova no postgres_oltp."
