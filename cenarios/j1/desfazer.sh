# j1: o conector volta a rodar e a cliente nova sai do cadastro
# usa: debezium kafka postgres_oltp
retoma_conector postgres-connector-pessoas || return
if [ -f "$ESTADO/j1.marca" ]; then
  pg_desfaz postgres_oltp liga_sudoers "DELETE FROM pessoas WHERE nome = 'Cliente Nova $(cat "$ESTADO/j1.marca")'" || return
fi
rm -f "$ESTADO/j1.marca"
