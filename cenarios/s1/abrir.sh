# s1: os eventos de CDC do CRM (repetidos e fora de ordem) e a tabela que junta tudo com DISTINCT
precisa_no_ar spark minio
spark_ocupado && recusa "Há um spark-sql aberto em outro terminal. Feche-o (o catálogo do Spark aceita uma sessão por vez) e abra de novo."
bucket raw || recusa "Falta o bucket raw no MinIO: este chamado vem depois da trilha (README, Modo Terminal — MinIO). Confira com: make conferir e=0"
mc_ rm --recursive --force c/raw/topics/crm.public.contatos/ >/dev/null 2>&1
for f in $(cd cenarios/s1/eventos && find . -name '*.json' | sort); do
  docker exec -i -e MC_HOST_c=http://sudoers123:sudoers1234@localhost:9000 minio \
    mc pipe "c/raw/topics/crm.public.contatos/${f#./}" < "cenarios/s1/eventos/$f" >/dev/null \
    || recusa "Não consegui gravar os eventos do CRM no MinIO."
done
# quem esta no cadastro, o ultimo lsn e o proximo offset: a conferencia grava eventos novos a partir daqui
echo "1001 1002 1003 1005 1006 1007 1008 1009 1010 1011 1012 1013 1014 1016 1017 1018 1019 1020 1021 1023 1024 1025 1026 1027 1028 1029 1030 1031 1032 1034" > "$ESTADO/s1.vivos"
echo "24466524 100 1 1737658827" > "$ESTADO/s1.contador"   # lsn, offset, quantas conferencias, o ultimo horario usado
rm -f "$ESTADO/s1.novos"
echo "  Criando as tabelas no Spark (leva uns 30 segundos)..."
# o DROP de um nome que e view com DROP TABLE (ou o contrario) da erro: o spark_sql segue em frente
spark_sql "CREATE DATABASE IF NOT EXISTS chamados; DROP TABLE IF EXISTS chamados.contatos_cdc;
  DROP VIEW IF EXISTS chamados.contatos; DROP TABLE IF EXISTS chamados.contatos;
  CREATE TABLE chamados.contatos_cdc USING JSON LOCATION 's3a://raw/topics/crm.public.contatos/'" >/dev/null 2>&1
spark_arquivo chamados/s1.sql >/dev/null 2>&1 || recusa "O spark-sql não conseguiu criar as tabelas. Veja: make logs s=spark"
