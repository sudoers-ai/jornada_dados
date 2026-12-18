# j3: a tabela de regioes (prefixo de 3 letras) e a view que junta pelo geohash inteiro
precisa_no_ar postgres_olap
olap "CREATE SCHEMA IF NOT EXISTS chamados;
      DROP VIEW IF EXISTS chamados.pedidos_por_uf;
      DROP TABLE IF EXISTS chamados.regiao_geohash;
      CREATE TABLE chamados.regiao_geohash (prefixo char(3) PRIMARY KEY, regiao varchar(60) NOT NULL, uf char(2) NOT NULL);
      INSERT INTO chamados.regiao_geohash VALUES
        ('6gy', 'Grande São Paulo', 'SP'),
        ('75c', 'Grande Rio', 'RJ'),
        ('7h2', 'Grande Belo Horizonte', 'MG'),
        ('7js', 'Salvador e região', 'BA'),
        ('6fe', 'Porto Alegre e região', 'RS'),
        ('7nx', 'Recife e região', 'PE'),
        ('7pk', 'Fortaleza e região', 'CE'),
        ('6vj', 'Distrito Federal', 'DF'),
        ('6gk', 'Curitiba e região', 'PR'),
        ('6xm', 'Manaus e região', 'AM');" >/dev/null \
  || recusa "Não consegui criar a tabela de regiões no DW (postgres_olap)."
sql_dw chamados/j3.sql >/dev/null || recusa "Não consegui criar a view chamados.pedidos_por_uf."
