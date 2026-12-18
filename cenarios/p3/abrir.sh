# p3: o modelo novo bronze.avaliacoes herda materialized: table e e reescrito inteiro a cada carga
precisa_no_ar postgres_oltp spark minio
precisa_etapa4
oltp "DROP TABLE IF EXISTS avaliacoes;
      CREATE TABLE avaliacoes (
        id serial PRIMARY KEY,
        id_pedido integer NOT NULL,
        id_produto integer NOT NULL,
        nota smallint NOT NULL CHECK (nota BETWEEN 1 AND 5),
        comentario varchar(60),
        created_at timestamp DEFAULT now(),
        updated_at timestamp DEFAULT now());
      CREATE TRIGGER set_updated_at_avaliacoes BEFORE UPDATE ON avaliacoes
        FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();
      INSERT INTO avaliacoes (id_pedido, id_produto, nota, comentario, created_at, updated_at)
      SELECT i.id_pedido, i.id_produto,
             1 + abs(hashtext(i.id_pedido || '/' || i.id_produto)::bigint) % 5,
             (ARRAY['Chegou rápido', 'Bom produto', 'Não gostei', 'Veio com defeito', 'Recomendo',
                    'Embalagem amassada', 'Melhor que o esperado'])[1 + abs(hashtext(i.id_produto || '/' || i.id_pedido)::bigint) % 7],
             x.quando, x.quando
      FROM itens_pedidos i
      JOIN pedidos p ON p.id = i.id_pedido
      CROSS JOIN LATERAL (SELECT least(p.dt_venda + interval '3 days', now() - interval '1 day') AS quando) x
      WHERE abs(hashtext(i.id_pedido || '-' || i.id_produto)::bigint) % 10 < 6
      ORDER BY x.quando, i.id_pedido, i.id_produto;" >/dev/null \
  || recusa "Não consegui criar a tabela avaliacoes no postgres_oltp."
spark_sql "DROP TABLE IF EXISTS bronze.avaliacoes;
           DROP TABLE IF EXISTS oltp.avaliacoes;
           CREATE TABLE oltp.avaliacoes USING jdbc OPTIONS (
             url 'jdbc:postgresql://postgres_oltp:5432/liga_sudoers', driver 'org.postgresql.Driver',
             dbtable 'avaliacoes', user 'sudoers', password 'sudoers');" >/dev/null
mc_ rm --recursive --force c/bronze/avaliacoes/ >/dev/null 2>&1
modelo_instala cenarios/p3/modelo.sql dbt_project/models/bronze/chamados/avaliacoes.sql
echo "  Rodando o modelo do Júlio duas vezes, como em duas noites de carga (uns 40 segundos)..."
mkdir -p chamados
for noite in 1 2; do
  LIMITE=600 dex -e DBT_SCHEMA=bronze spark bash -lc '
      export PATH="/.local/bin:$PATH"; mkdir -p /tmp/dbt_logs /tmp/target
      dbt run --select avaliacoes --project-dir /usr/app --profiles-dir /usr/app \
        --log-path /tmp/dbt_logs/dbt.log --target-path /tmp/target' > chamados/p3.carga.log 2>&1 \
    || recusa "O dbt não conseguiu criar a bronze.avaliacoes. Veja chamados/p3.carga.log"
done
