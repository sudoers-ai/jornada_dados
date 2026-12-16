**Dica 3: como resolver.** A API do Kafka Connect tem um `resume`:

```bash
docker exec -it debezium curl -s -X PUT http://localhost:8083/connectors/postgres-connector-pessoas/resume
```

Em alguns segundos o conector volta, lê o que ficou guardado no slot, e a cliente nova chega ao
Kafka. Depois: `make conferir c=j1`.
