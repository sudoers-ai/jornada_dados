# s2: a origem (os itens de janeiro, tirados do DW) e a vendas_dia (Delta, um dia por particao),
#     com tres dias seguidos em dobro. Os arquivos de cada dia ficam anotados para a conferencia.
precisa_no_ar spark minio postgres_olap
spark_ocupado && recusa "Há um spark-sql aberto em outro terminal. Feche-o (o catálogo do Spark aceita uma sessão por vez) e abra de novo."
for b in trusted refined; do
  bucket "$b" || recusa "Falta o bucket $b no MinIO: este chamado vem depois da trilha (README, Modo Terminal — MinIO). Confira com: make conferir e=0"
done
[ "$(olap "SELECT count(*) FROM public.fato_pedidos WHERE dt_venda >= '2025-01-01' AND dt_venda < '2025-02-01'")" -gt 0 ] 2>/dev/null \
  || recusa "O DW (postgres_olap) está sem os pedidos de janeiro de 2025. Confira com: make conferir e=0"
mc_ rm --recursive --force c/trusted/chamados/s2/ >/dev/null 2>&1
mc_ rm --recursive --force c/refined/chamados/s2/ >/dev/null 2>&1
s2_ini=$((RANDOM % 20 + 5))
s2_d1=$(printf '2025-01-%02d' "$s2_ini"); s2_d3=$(printf '2025-01-%02d' $((s2_ini + 2)))
echo "  Montando a origem e a vendas_dia no lake (leva cerca de 1 minuto)..."
spark_sql "DROP TABLE IF EXISTS chamados.vendas_dia; DROP TABLE IF EXISTS chamados.vendas_itens" >/dev/null 2>&1
cat > "$ESTADO/s2.criar.sql" <<EOF
CREATE DATABASE IF NOT EXISTS chamados;
CREATE TEMPORARY VIEW s2_dw USING jdbc OPTIONS (url 'jdbc:postgresql://postgres_olap:5432/liga_sudoers_dw',
  driver 'org.postgresql.Driver', dbtable 'public.fato_pedidos', user 'sudoers', password 'sudoers');
CREATE TABLE chamados.vendas_itens USING delta LOCATION 's3a://trusted/chamados/s2/vendas_itens' AS
SELECT id_pedido, sk_produto AS id_produto, CAST(dt_venda AS DATE) AS dt_venda, qtde,
       CAST(qtde * valor_unit AS DECIMAL(12,2)) AS valor
FROM s2_dw WHERE dt_venda >= '2025-01-01' AND dt_venda < '2025-02-01';
CREATE TABLE chamados.vendas_dia (dt_venda DATE, pedidos BIGINT, itens BIGINT, valor DECIMAL(14,2))
USING delta PARTITIONED BY (dt_venda) LOCATION 's3a://refined/chamados/s2/vendas_dia';
INSERT INTO chamados.vendas_dia
SELECT dt_venda, count(DISTINCT id_pedido), count(*), CAST(sum(valor) AS DECIMAL(14,2))
FROM chamados.vendas_itens GROUP BY dt_venda;
UPDATE chamados.vendas_dia SET itens = itens * 2, valor = valor * 2 WHERE dt_venda BETWEEN DATE'$s2_d1' AND DATE'$s2_d3';
SELECT 'S2#ORIGEM', count(*), CAST(sum(valor) AS DECIMAL(14,2)) FROM chamados.vendas_itens;
SELECT DISTINCT 'S2#F', CAST(dt_venda AS STRING), input_file_name() FROM chamados.vendas_dia;
EOF
s2_saida=$(spark_arquivo "$ESTADO/s2.criar.sql" 2>/dev/null)
rm -f "$ESTADO/s2.criar.sql"
echo "$s2_saida" | grep '^S2#ORIGEM' | cut -f2,3 | tr '\t' ' ' > "$ESTADO/s2.origem"
echo "$s2_saida" | grep '^S2#F' | cut -f2,3 | tr '\t' ' ' | sort > "$ESTADO/s2.arquivos"
[ -s "$ESTADO/s2.origem" ] && [ -s "$ESTADO/s2.arquivos" ] || recusa "O spark-sql não conseguiu montar as tabelas. Veja: make logs s=spark"
echo "$s2_d1 $s2_d3" > "$ESTADO/s2.periodo"
echo 0 > "$ESTADO/s2.ajustes"
