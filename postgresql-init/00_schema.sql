--
-- PostgreSQL database dump
--

--CREATE DATABASE liga_sudoers;

\c liga_sudoers

-- Dumped from database version 17.2 (Debian 17.2-1.pgdg120+1)
-- Dumped by pg_dump version 17.2 (Debian 17.2-1.pgdg120+1)

--
-- Name: dw; Type: SCHEMA; Schema: -; Owner: sudoers
--

CREATE SCHEMA dw;


ALTER SCHEMA dw OWNER TO sudoers;

--
-- Name: update_updated_at_column(); Type: FUNCTION; Schema: public; Owner: sudoers
--

CREATE FUNCTION public.update_updated_at_column() RETURNS trigger
    LANGUAGE plpgsql
    AS $$
BEGIN
    NEW.updated_at = CURRENT_TIMESTAMP;
    RETURN NEW;
END;
$$;


ALTER FUNCTION public.update_updated_at_column() OWNER TO sudoers;

SET default_tablespace = '';

SET default_table_access_method = heap;

--
-- Name: dim_pessoas; Type: TABLE; Schema: dw; Owner: sudoers
--

CREATE TABLE dw.dim_pessoas (
    sk_pessoa integer NOT NULL,
    id bigint NOT NULL,
    nome character varying(255),
    sexo character varying(1),
    dt_nasc date,
    created_at timestamp without time zone,
    updated_at timestamp without time zone
);


ALTER TABLE dw.dim_pessoas OWNER TO sudoers;

--
-- Name: dim_pessoas_sk_pessoa_seq; Type: SEQUENCE; Schema: dw; Owner: sudoers
--

CREATE SEQUENCE dw.dim_pessoas_sk_pessoa_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE dw.dim_pessoas_sk_pessoa_seq OWNER TO sudoers;

--
-- Name: dim_pessoas_sk_pessoa_seq; Type: SEQUENCE OWNED BY; Schema: dw; Owner: sudoers
--

ALTER SEQUENCE dw.dim_pessoas_sk_pessoa_seq OWNED BY dw.dim_pessoas.sk_pessoa;


--
-- Name: dim_produtos; Type: TABLE; Schema: dw; Owner: sudoers
--

CREATE TABLE dw.dim_produtos (
    sk_produto integer NOT NULL,
    id integer NOT NULL,
    cat_desc character varying(255),
    descricao character varying(255),
    created_at timestamp without time zone,
    updated_at timestamp without time zone
);


ALTER TABLE dw.dim_produtos OWNER TO sudoers;

--
-- Name: dim_produtos_sk_produto_seq; Type: SEQUENCE; Schema: dw; Owner: sudoers
--

CREATE SEQUENCE dw.dim_produtos_sk_produto_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE dw.dim_produtos_sk_produto_seq OWNER TO sudoers;

--
-- Name: dim_produtos_sk_produto_seq; Type: SEQUENCE OWNED BY; Schema: dw; Owner: sudoers
--

ALTER SEQUENCE dw.dim_produtos_sk_produto_seq OWNED BY dw.dim_produtos.sk_produto;


--
-- Name: fato_pedidos; Type: TABLE; Schema: dw; Owner: sudoers
--

CREATE TABLE dw.fato_pedidos (
    sk_id integer NOT NULL,
    id_pedido integer NOT NULL,
    sk_pessoa bigint NOT NULL,
    sk_produto integer NOT NULL,
    dispositivo character varying(50) NOT NULL,
    geohash character varying(50) NOT NULL,
    telefone character varying(20) NOT NULL,
    dt_venda timestamp without time zone NOT NULL,
    qtde integer,
    valor_unit numeric(10,2),
    total numeric(10,2)
);


ALTER TABLE dw.fato_pedidos OWNER TO sudoers;

--
-- Name: fato_pedidos_sk_id_seq; Type: SEQUENCE; Schema: dw; Owner: sudoers
--

CREATE SEQUENCE dw.fato_pedidos_sk_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE dw.fato_pedidos_sk_id_seq OWNER TO sudoers;

--
-- Name: fato_pedidos_sk_id_seq; Type: SEQUENCE OWNED BY; Schema: dw; Owner: sudoers
--

ALTER SEQUENCE dw.fato_pedidos_sk_id_seq OWNED BY dw.fato_pedidos.sk_id;


--
-- Name: stg_pedidos; Type: TABLE; Schema: dw; Owner: sudoers
--

CREATE TABLE dw.stg_pedidos (
    id_pedido integer NOT NULL,
    id_pessoa bigint NOT NULL,
    id_produto integer NOT NULL,
    dispositivo character varying(50) NOT NULL,
    geohash character varying(50) NOT NULL,
    telefone character varying(20) NOT NULL,
    dt_venda timestamp without time zone NOT NULL,
    qtde integer NOT NULL,
    valor_unit numeric(10,2) NOT NULL,
    valor_total numeric(10,2) NOT NULL
);


ALTER TABLE dw.stg_pedidos OWNER TO sudoers;

--
-- Name: auditoria_pedidos; Type: TABLE; Schema: public; Owner: sudoers
--

CREATE TABLE public.auditoria_pedidos (
    id_pedido integer NOT NULL,
    dispositivo character varying(50) NOT NULL,
    geohash character varying(50) NOT NULL,
    telefone character varying(20) NOT NULL,
    created_at timestamp without time zone DEFAULT now(),
    updated_at timestamp without time zone DEFAULT now()    
);


ALTER TABLE public.auditoria_pedidos OWNER TO sudoers;

--
-- Name: categorias; Type: TABLE; Schema: public; Owner: sudoers
--

CREATE TABLE public.categorias (
    id integer NOT NULL,
    descricao character varying(255) NOT NULL,
    created_at timestamp without time zone DEFAULT now(),
    updated_at timestamp without time zone DEFAULT now()
);


ALTER TABLE public.categorias OWNER TO sudoers;

--
-- Name: categorias_id_seq; Type: SEQUENCE; Schema: public; Owner: sudoers
--

CREATE SEQUENCE public.categorias_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.categorias_id_seq OWNER TO sudoers;

--
-- Name: categorias_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: sudoers
--

ALTER SEQUENCE public.categorias_id_seq OWNED BY public.categorias.id;


--
-- Name: itens_pedidos; Type: TABLE; Schema: public; Owner: sudoers
--

CREATE TABLE public.itens_pedidos (
    id_pedido integer NOT NULL,
    id_produto integer NOT NULL,
    qtde integer NOT NULL,
    valor_total numeric(10,2) NOT NULL,
    created_at timestamp without time zone DEFAULT now(),
    updated_at timestamp without time zone DEFAULT now()
);


ALTER TABLE public.itens_pedidos OWNER TO sudoers;

--
-- Name: pedidos; Type: TABLE; Schema: public; Owner: sudoers
--

CREATE TABLE public.pedidos (
    id integer NOT NULL,
    id_pessoa bigint NOT NULL,
    dt_venda timestamp without time zone NOT NULL,
    valor_total numeric(10,2) NOT NULL,
    created_at timestamp without time zone DEFAULT now(),
    updated_at timestamp without time zone DEFAULT now()
);


ALTER TABLE public.pedidos OWNER TO sudoers;

--
-- Name: pedidos_id_seq; Type: SEQUENCE; Schema: public; Owner: sudoers
--

CREATE SEQUENCE public.pedidos_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.pedidos_id_seq OWNER TO sudoers;

--
-- Name: pedidos_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: sudoers
--

ALTER SEQUENCE public.pedidos_id_seq OWNED BY public.pedidos.id;


--
-- Name: pessoas; Type: TABLE; Schema: public; Owner: sudoers
--

CREATE TABLE public.pessoas (
    id bigint NOT NULL,
    nome character varying(255) NOT NULL,
    sexo character varying(1) DEFAULT 'M'::character varying NOT NULL,
    dt_nasc date NOT NULL,
    created_at timestamp without time zone DEFAULT now(),
    updated_at timestamp without time zone DEFAULT now()
);


ALTER TABLE public.pessoas OWNER TO sudoers;

--
-- Name: produtos; Type: TABLE; Schema: public; Owner: sudoers
--

CREATE TABLE public.produtos (
    id integer NOT NULL,
    id_categoria integer NOT NULL,
    descricao character varying(255) NOT NULL,
    valor_unit numeric(10,2) NOT NULL,
    created_at timestamp without time zone DEFAULT now(),
    updated_at timestamp without time zone DEFAULT now()
);


ALTER TABLE public.produtos OWNER TO sudoers;

--
-- Name: produtos_id_seq; Type: SEQUENCE; Schema: public; Owner: sudoers
--

CREATE SEQUENCE public.produtos_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.produtos_id_seq OWNER TO sudoers;

--
-- Name: produtos_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: sudoers
--

ALTER SEQUENCE public.produtos_id_seq OWNED BY public.produtos.id;


--
-- Name: dim_pessoas sk_pessoa; Type: DEFAULT; Schema: dw; Owner: sudoers
--

ALTER TABLE ONLY dw.dim_pessoas ALTER COLUMN sk_pessoa SET DEFAULT nextval('dw.dim_pessoas_sk_pessoa_seq'::regclass);


--
-- Name: dim_produtos sk_produto; Type: DEFAULT; Schema: dw; Owner: sudoers
--

ALTER TABLE ONLY dw.dim_produtos ALTER COLUMN sk_produto SET DEFAULT nextval('dw.dim_produtos_sk_produto_seq'::regclass);


--
-- Name: fato_pedidos sk_id; Type: DEFAULT; Schema: dw; Owner: sudoers
--

ALTER TABLE ONLY dw.fato_pedidos ALTER COLUMN sk_id SET DEFAULT nextval('dw.fato_pedidos_sk_id_seq'::regclass);


--
-- Name: categorias id; Type: DEFAULT; Schema: public; Owner: sudoers
--

ALTER TABLE ONLY public.categorias ALTER COLUMN id SET DEFAULT nextval('public.categorias_id_seq'::regclass);


--
-- Name: pedidos id; Type: DEFAULT; Schema: public; Owner: sudoers
--

ALTER TABLE ONLY public.pedidos ALTER COLUMN id SET DEFAULT nextval('public.pedidos_id_seq'::regclass);


--
-- Name: produtos id; Type: DEFAULT; Schema: public; Owner: sudoers
--

ALTER TABLE ONLY public.produtos ALTER COLUMN id SET DEFAULT nextval('public.produtos_id_seq'::regclass);


--
-- Data for Name: dim_pessoas; Type: TABLE DATA; Schema: dw; Owner: sudoers
--



--
-- Data for Name: dim_produtos; Type: TABLE DATA; Schema: dw; Owner: sudoers
--



--
-- Data for Name: fato_pedidos; Type: TABLE DATA; Schema: dw; Owner: sudoers
--



--
-- Data for Name: stg_pedidos; Type: TABLE DATA; Schema: dw; Owner: sudoers
--



--
-- Data for Name: auditoria_pedidos; Type: TABLE DATA; Schema: public; Owner: sudoers
--



--
-- Data for Name: categorias; Type: TABLE DATA; Schema: public; Owner: sudoers
--



--
-- Data for Name: itens_pedidos; Type: TABLE DATA; Schema: public; Owner: sudoers
--



--
-- Data for Name: pedidos; Type: TABLE DATA; Schema: public; Owner: sudoers
--



--
-- Data for Name: pessoas; Type: TABLE DATA; Schema: public; Owner: sudoers
--



--
-- Data for Name: produtos; Type: TABLE DATA; Schema: public; Owner: sudoers
--



--
-- Name: dim_pessoas_sk_pessoa_seq; Type: SEQUENCE SET; Schema: dw; Owner: sudoers
--

SELECT pg_catalog.setval('dw.dim_pessoas_sk_pessoa_seq', 1, false);


--
-- Name: dim_produtos_sk_produto_seq; Type: SEQUENCE SET; Schema: dw; Owner: sudoers
--

SELECT pg_catalog.setval('dw.dim_produtos_sk_produto_seq', 1, false);


--
-- Name: fato_pedidos_sk_id_seq; Type: SEQUENCE SET; Schema: dw; Owner: sudoers
--

SELECT pg_catalog.setval('dw.fato_pedidos_sk_id_seq', 1, false);


--
-- Name: categorias_id_seq; Type: SEQUENCE SET; Schema: public; Owner: sudoers
--



--
-- Name: pedidos_id_seq; Type: SEQUENCE SET; Schema: public; Owner: sudoers
--



--
-- Name: produtos_id_seq; Type: SEQUENCE SET; Schema: public; Owner: sudoers
--



--
-- Name: dim_pessoas dim_pessoas_pkey; Type: CONSTRAINT; Schema: dw; Owner: sudoers
--

ALTER TABLE ONLY dw.dim_pessoas
    ADD CONSTRAINT dim_pessoas_pkey PRIMARY KEY (sk_pessoa);


--
-- Name: dim_produtos dim_produtos_pkey; Type: CONSTRAINT; Schema: dw; Owner: sudoers
--

ALTER TABLE ONLY dw.dim_produtos
    ADD CONSTRAINT dim_produtos_pkey PRIMARY KEY (sk_produto);


--
-- Name: fato_pedidos fato_pedidos_pkey; Type: CONSTRAINT; Schema: dw; Owner: sudoers
--

ALTER TABLE ONLY dw.fato_pedidos
    ADD CONSTRAINT fato_pedidos_pkey PRIMARY KEY (sk_id);


--
-- Name: auditoria_pedidos auditoria_pedidos_pkey; Type: CONSTRAINT; Schema: public; Owner: sudoers
--

ALTER TABLE ONLY public.auditoria_pedidos
    ADD CONSTRAINT auditoria_pedidos_pkey PRIMARY KEY (id_pedido);


--
-- Name: categorias categorias_pkey; Type: CONSTRAINT; Schema: public; Owner: sudoers
--

ALTER TABLE ONLY public.categorias
    ADD CONSTRAINT categorias_pkey PRIMARY KEY (id);


--
-- Name: pedidos pedidos_pkey; Type: CONSTRAINT; Schema: public; Owner: sudoers
--

ALTER TABLE ONLY public.pedidos
    ADD CONSTRAINT pedidos_pkey PRIMARY KEY (id);


--
-- Name: pessoas pessoas_pkey; Type: CONSTRAINT; Schema: public; Owner: sudoers
--

ALTER TABLE ONLY public.pessoas
    ADD CONSTRAINT pessoas_pkey PRIMARY KEY (id);


--
-- Name: itens_pedidos pkey_itens_pedidos; Type: CONSTRAINT; Schema: public; Owner: sudoers
--

ALTER TABLE ONLY public.itens_pedidos
    ADD CONSTRAINT pkey_itens_pedidos PRIMARY KEY (id_pedido, id_produto);


--
-- Name: produtos produtos_pkey; Type: CONSTRAINT; Schema: public; Owner: sudoers
--

ALTER TABLE ONLY public.produtos
    ADD CONSTRAINT produtos_pkey PRIMARY KEY (id);


--
-- Name: pessoas set_updated_at_pessoas; Type: TRIGGER; Schema: public; Owner: sudoers
--

CREATE TRIGGER set_updated_at_pessoas BEFORE UPDATE ON public.pessoas FOR EACH ROW EXECUTE FUNCTION public.update_updated_at_column();


--
-- Name: produtos set_updated_at_produtos; Type: TRIGGER; Schema: public; Owner: sudoers
--

CREATE TRIGGER set_updated_at_produtos BEFORE UPDATE ON public.produtos FOR EACH ROW EXECUTE FUNCTION public.update_updated_at_column();


CREATE TRIGGER set_updated_at_categorias
BEFORE UPDATE ON categorias
FOR EACH ROW
EXECUTE FUNCTION update_updated_at_column();


CREATE TRIGGER set_updated_at_pedidos
BEFORE UPDATE ON pedidos
FOR EACH ROW
EXECUTE FUNCTION update_updated_at_column();


CREATE TRIGGER set_updated_at_itens_pedidos
BEFORE UPDATE ON itens_pedidos
FOR EACH ROW
EXECUTE FUNCTION update_updated_at_column();


CREATE TRIGGER set_updated_at_auditoria_pedidos
BEFORE UPDATE ON auditoria_pedidos
FOR EACH ROW
EXECUTE FUNCTION update_updated_at_column();







--
-- Name: fato_pedidos fk_pessoa; Type: FK CONSTRAINT; Schema: dw; Owner: sudoers
--

ALTER TABLE ONLY dw.fato_pedidos
    ADD CONSTRAINT fk_pessoa FOREIGN KEY (sk_pessoa) REFERENCES dw.dim_pessoas(sk_pessoa);


--
-- Name: fato_pedidos fk_produto; Type: FK CONSTRAINT; Schema: dw; Owner: sudoers
--

ALTER TABLE ONLY dw.fato_pedidos
    ADD CONSTRAINT fk_produto FOREIGN KEY (sk_produto) REFERENCES dw.dim_produtos(sk_produto);


--
-- Name: auditoria_pedidos fk_auditoria_pedidos; Type: FK CONSTRAINT; Schema: public; Owner: sudoers
--

ALTER TABLE ONLY public.auditoria_pedidos
    ADD CONSTRAINT fk_auditoria_pedidos FOREIGN KEY (id_pedido) REFERENCES public.pedidos(id);


--
-- Name: produtos fk_categoria; Type: FK CONSTRAINT; Schema: public; Owner: sudoers
--

ALTER TABLE ONLY public.produtos
    ADD CONSTRAINT fk_categoria FOREIGN KEY (id_categoria) REFERENCES public.categorias(id);


--
-- Name: itens_pedidos fk_itens_pedidos; Type: FK CONSTRAINT; Schema: public; Owner: sudoers
--

ALTER TABLE ONLY public.itens_pedidos
    ADD CONSTRAINT fk_itens_pedidos FOREIGN KEY (id_produto) REFERENCES public.produtos(id);


--
-- Name: pedidos fk_pedidos; Type: FK CONSTRAINT; Schema: public; Owner: sudoers
--

ALTER TABLE ONLY public.pedidos
    ADD CONSTRAINT fk_pedidos FOREIGN KEY (id_pessoa) REFERENCES public.pessoas(id);


--
-- Name: itens_pedidos fk_pedidos; Type: FK CONSTRAINT; Schema: public; Owner: sudoers
--

ALTER TABLE ONLY public.itens_pedidos
    ADD CONSTRAINT fk_pedidos FOREIGN KEY (id_pedido) REFERENCES public.pedidos(id);


--
-- PostgreSQL database dump complete
--


-- ==========================================================================
-- liga: registro do momento da Liga carregado neste banco.
-- ==========================================================================
CREATE SCHEMA IF NOT EXISTS liga;

-- Registro do momento carregado (nome + MOMENTO.json). O universo inteiro do
-- gerador (fraude, aneis, dispositivos, eventos, reviews) fica na imagem
-- liga-dados e e usado pelos cursos de ciencia de dados; esta disciplina
-- trabalha sobre o OLTP cru (schema public), sem rotulo de fraude.
CREATE TABLE liga.momento (
    nome          text PRIMARY KEY,
    conteudo      jsonb NOT NULL,
    carregado_em  timestamptz NOT NULL DEFAULT now()
);
