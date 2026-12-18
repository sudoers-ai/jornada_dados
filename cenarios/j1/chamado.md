# O painel de clientes novos está parado desde ontem

**De:** Bianca, de Dados & BI

> O painel de clientes novos não mostra ninguém desde ontem à tarde. Foi quando o
> Júlio fez uma manutenção no banco e mexeu no conector do Debezium "para não dar
> problema". Ele está de férias. Hoje cedo entrou uma cliente nova no cadastro, e
> ela não chegou ao Kafka. Já reiniciamos tudo, e nada. Dá para fazer voltar?

**Está resolvido quando:** o conector `postgres-connector-pessoas` e a tarefa dele voltam a rodar, e a cliente nova chega ao tópico `liga_sudoers.public.pessoas`, sem perder nada.

## Como resolver

1. Veja o estado do conector:
   `docker exec -it debezium curl -s http://localhost:8083/connectors/postgres-connector-pessoas/status`
2. Descubra o que o estado quer dizer e o que a API do Kafka Connect oferece para ele.
3. Faça o conector voltar.
4. Confira: `make conferir c=j1`

Não apague o conector, o tópico nem a cliente nova: o problema está no conector.

<!-- videos:inicio -->
## 💡 Dica de apoio (grátis)

Esta dica é grátis: o material explica o conceito por trás do chamado, não a resposta.

- [Streaming de Dados](https://www.youtube.com/shorts/4Sd3pMO16Ak) — corte rápido
<!-- videos:fim -->
