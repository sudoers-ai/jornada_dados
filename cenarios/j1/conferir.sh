# j1: o conector roda e a cliente nova chegou ao Kafka
precisa_no_ar postgres_oltp kafka debezium
marca=$(cat "$ESTADO/j1.marca" 2>/dev/null)
e=$(conector postgres-connector-pessoas)
if [ "$e" = RUNNING ]; then
  passou "o conector postgres-connector-pessoas e a tarefa dele estão rodando"
  # depois de voltar, o conector leva de alguns segundos a 1 minuto para ler o slot
  chegou=""
  for tentativa in 1 2 3 4; do
    if LIMITE=40 dex kafka /opt/kafka/bin/kafka-console-consumer.sh --bootstrap-server kafka:9092 --topic liga_sudoers.public.pessoas \
         --from-beginning --timeout-ms 12000 | grep -q "Cliente Nova $marca"; then chegou=sim; break; fi
    [ "$tentativa" = 1 ] && echo "  (esperando a cliente nova chegar ao Kafka: até 1 minuto)"
  done
  if [ -n "$chegou" ]; then
    passou "a cliente nova (Cliente Nova $marca) chegou ao Kafka"
  else
    falhou "a cliente nova (Cliente Nova $marca) ainda não chegou ao tópico liga_sudoers.public.pessoas"
  fi
else
  falhou "o conector postgres-connector-pessoas não está rodando: o status dele diz $e"
fi
