**Dica 2: o que está errado.** Um conector pausado fica pausado até alguém mandar voltar:
a pausa fica gravada no próprio Kafka, por isso reiniciar os containers não resolve. Enquanto
isso, o PostgreSQL guarda as alterações no slot de replicação (`debezium_slot`): nada se perde.
