#!/bin/sh
# ==========================================================================
# Carrega o momento da Liga no PostgreSQL transacional, na PRIMEIRA subida.
# Roda depois de 00_schema.sql (ordem alfabetica em /docker-entrypoint-initdb.d).
#
# Esta disciplina trabalha sobre o OLTP (schema public): carrega as 6 tabelas
# do momento (carga_oltp.sql) e grava o nome do momento em liga.momento. Os
# dados vem imutaveis do volume 'momento' (imagem liga-dados). Restaurar o
# original: make restaurar-momento. Conferir: make conferir-momento.
# ==========================================================================
set -eu
MOM="/momento/${LIGA_MOMENTO}"
echo "[momento] carregando ${LIGA_MOMENTO} de $MOM"

# ---- public (OLTP) ----
psql -v ON_ERROR_STOP=1 --username "$POSTGRES_USER" --dbname "$POSTGRES_DB" -f "$MOM/carga_oltp.sql"

# ---- sequencias do public (o streaming insere novos pedidos/produtos) ----
psql -v ON_ERROR_STOP=1 --username "$POSTGRES_USER" --dbname "$POSTGRES_DB" <<'SQL'
SELECT setval('public.categorias_id_seq', (SELECT COALESCE(MAX(id),1) FROM public.categorias), true);
SELECT setval('public.produtos_id_seq',   (SELECT COALESCE(MAX(id),1) FROM public.produtos),   true);
SELECT setval('public.pedidos_id_seq',    (SELECT COALESCE(MAX(id),1) FROM public.pedidos),    true);
SQL

# ---- registro do momento carregado ----
CONTEUDO=$(cat "$MOM/MOMENTO.json")
psql -v ON_ERROR_STOP=1 --username "$POSTGRES_USER" --dbname "$POSTGRES_DB" \
     -v nome="${LIGA_MOMENTO}" -v conteudo="$CONTEUDO" <<'SQL'
INSERT INTO liga.momento (nome, conteudo)
VALUES (:'nome', :'conteudo'::jsonb)
ON CONFLICT (nome) DO NOTHING;
SQL

echo "[momento] pronto"
