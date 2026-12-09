--
-- PostgreSQL database dump
--

\restrict KJpwRfay12Q1JBcOh8VgscaCThlU3zEWl8gof6oghbsVSsQj6MpiRew3tSvWpYQ

-- Dumped from database version 17.12
-- Dumped by pg_dump version 19.0 (Ubuntu 19.0-2.pgdg26.04+1)

SET statement_timeout = 0;
SET lock_timeout = 0;
SET idle_in_transaction_session_timeout = 0;
SET transaction_timeout = 0;
SET client_encoding = 'UTF8';
SET standard_conforming_strings = on;
SELECT pg_catalog.set_config('search_path', '', false);
SET check_function_bodies = false;
SET xmloption = content;
SET client_min_messages = warning;
SET row_security = off;

--
-- Name: public; Type: SCHEMA; Schema: -; Owner: -
--

CREATE SCHEMA public;


--
-- Name: SCHEMA public; Type: COMMENT; Schema: -; Owner: -
--

COMMENT ON SCHEMA public IS 'standard public schema';


--
-- Name: calcular_saldos_hasta(date); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.calcular_saldos_hasta(fecha_corte date) RETURNS TABLE(cuenta text, total numeric)
    LANGUAGE sql STABLE
    AS $$
  SELECT 
    cuenta,
    COALESCE(SUM(monto_real), 0) AS total
  FROM transacciones
  WHERE fecha <= fecha_corte
  GROUP BY cuenta;
$$;


SET default_tablespace = '';

SET default_table_access_method = heap;

--
-- Name: beneficiarios; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.beneficiarios (
    id integer NOT NULL,
    nombre character varying(150) NOT NULL,
    estado character varying(20) DEFAULT 'Activo'::character varying,
    creado_en timestamp with time zone DEFAULT now()
);


--
-- Name: beneficiarios_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.beneficiarios_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: beneficiarios_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.beneficiarios_id_seq OWNED BY public.beneficiarios.id;


--
-- Name: categorias; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.categorias (
    id integer NOT NULL,
    categoria character varying(100) NOT NULL,
    subcategoria character varying(100) DEFAULT ''::character varying,
    tipo character varying(20) NOT NULL,
    CONSTRAINT categorias_tipo_check CHECK (((tipo)::text = ANY ((ARRAY['Gasto'::character varying, 'Ingreso'::character varying, 'Transferencia'::character varying])::text[])))
);


--
-- Name: categorias_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.categorias_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: categorias_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.categorias_id_seq OWNED BY public.categorias.id;


--
-- Name: cuentas; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.cuentas (
    id integer NOT NULL,
    nombre character varying(100) NOT NULL,
    moneda_codigo character varying(10),
    saldo_inicial numeric(15,2) DEFAULT 0.00,
    estado character varying(20) DEFAULT 'Activo'::character varying,
    creado_en timestamp with time zone DEFAULT now(),
    institucion character varying(100) DEFAULT ''::character varying,
    tipo_cuenta character varying(50) DEFAULT ''::character varying,
    fecha_apertura date
);


--
-- Name: cuentas_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.cuentas_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: cuentas_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.cuentas_id_seq OWNED BY public.cuentas.id;


--
-- Name: monedas; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.monedas (
    codigo character varying(10) NOT NULL,
    nombre character varying(50) NOT NULL,
    simbolo character varying(10) NOT NULL,
    tasa_base numeric(15,6) DEFAULT 1.0,
    es_base boolean DEFAULT false,
    decimales smallint DEFAULT 2 NOT NULL,
    activa boolean DEFAULT true NOT NULL,
    mostrar_en_inicio boolean DEFAULT true NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    CONSTRAINT monedas_codigo_formato_chk CHECK ((((codigo)::text = upper(TRIM(BOTH FROM codigo))) AND ((length((codigo)::text) >= 2) AND (length((codigo)::text) <= 10))))
);


--
-- Name: plantillas_asientos; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.plantillas_asientos (
    nombre character varying(100) NOT NULL,
    estructura jsonb NOT NULL,
    actualizado_en timestamp with time zone DEFAULT now()
);


--
-- Name: tasa_monedas; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.tasa_monedas (
    fecha date NOT NULL,
    moneda_codigo text NOT NULL,
    tasa_a_cop numeric(18,6) NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    CONSTRAINT tasa_monedas_tasa_a_cop_check CHECK ((tasa_a_cop > (0)::numeric))
);


--
-- Name: transacciones; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.transacciones (
    id bigint NOT NULL,
    id_transaccion bigint NOT NULL,
    fecha date NOT NULL,
    beneficiario character varying(150) NOT NULL,
    cuenta character varying(100) NOT NULL,
    memo text DEFAULT ''::text,
    monto_referencia numeric(15,2) DEFAULT 0.00,
    moneda character varying(10) NOT NULL,
    monto_real numeric(15,2) DEFAULT 0.00,
    categoria character varying(100) DEFAULT ''::character varying,
    subcategoria character varying(100) DEFAULT ''::character varying,
    tipo character varying(30) NOT NULL,
    conciliado boolean DEFAULT false,
    creado_en timestamp with time zone DEFAULT now()
);


--
-- Name: transacciones_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.transacciones_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: transacciones_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.transacciones_id_seq OWNED BY public.transacciones.id;


--
-- Name: beneficiarios id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.beneficiarios ALTER COLUMN id SET DEFAULT nextval('public.beneficiarios_id_seq'::regclass);


--
-- Name: categorias id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.categorias ALTER COLUMN id SET DEFAULT nextval('public.categorias_id_seq'::regclass);


--
-- Name: cuentas id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.cuentas ALTER COLUMN id SET DEFAULT nextval('public.cuentas_id_seq'::regclass);


--
-- Name: transacciones id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.transacciones ALTER COLUMN id SET DEFAULT nextval('public.transacciones_id_seq'::regclass);


--
-- Name: beneficiarios beneficiarios_nombre_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.beneficiarios
    ADD CONSTRAINT beneficiarios_nombre_key UNIQUE (nombre);


--
-- Name: beneficiarios beneficiarios_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.beneficiarios
    ADD CONSTRAINT beneficiarios_pkey PRIMARY KEY (id);


--
-- Name: categorias categorias_categoria_subcategoria_tipo_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.categorias
    ADD CONSTRAINT categorias_categoria_subcategoria_tipo_key UNIQUE (categoria, subcategoria, tipo);


--
-- Name: categorias categorias_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.categorias
    ADD CONSTRAINT categorias_pkey PRIMARY KEY (id);


--
-- Name: cuentas cuentas_nombre_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.cuentas
    ADD CONSTRAINT cuentas_nombre_key UNIQUE (nombre);


--
-- Name: cuentas cuentas_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.cuentas
    ADD CONSTRAINT cuentas_pkey PRIMARY KEY (id);


--
-- Name: monedas monedas_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.monedas
    ADD CONSTRAINT monedas_pkey PRIMARY KEY (codigo);


--
-- Name: plantillas_asientos plantillas_asientos_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.plantillas_asientos
    ADD CONSTRAINT plantillas_asientos_pkey PRIMARY KEY (nombre);


--
-- Name: tasa_monedas tasa_monedas_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.tasa_monedas
    ADD CONSTRAINT tasa_monedas_pkey PRIMARY KEY (fecha, moneda_codigo);


--
-- Name: transacciones transacciones_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.transacciones
    ADD CONSTRAINT transacciones_pkey PRIMARY KEY (id);


--
-- Name: idx_tasa_monedas_codigo_fecha; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_tasa_monedas_codigo_fecha ON public.tasa_monedas USING btree (moneda_codigo, fecha DESC);


--
-- Name: idx_tx_beneficiario; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_tx_beneficiario ON public.transacciones USING btree (beneficiario);


--
-- Name: idx_tx_cuenta; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_tx_cuenta ON public.transacciones USING btree (cuenta);


--
-- Name: idx_tx_fecha; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_tx_fecha ON public.transacciones USING btree (fecha DESC);


--
-- Name: idx_tx_id_transaccion; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_tx_id_transaccion ON public.transacciones USING btree (id_transaccion);


--
-- Name: cuentas cuentas_moneda_codigo_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.cuentas
    ADD CONSTRAINT cuentas_moneda_codigo_fkey FOREIGN KEY (moneda_codigo) REFERENCES public.monedas(codigo) ON UPDATE CASCADE;


--
-- Name: tasa_monedas tasa_monedas_moneda_codigo_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.tasa_monedas
    ADD CONSTRAINT tasa_monedas_moneda_codigo_fkey FOREIGN KEY (moneda_codigo) REFERENCES public.monedas(codigo) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- Name: beneficiarios Acceso autenticado beneficiarios; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY "Acceso autenticado beneficiarios" ON public.beneficiarios TO authenticated USING (true) WITH CHECK (true);


--
-- Name: categorias Acceso autenticado categorias; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY "Acceso autenticado categorias" ON public.categorias TO authenticated USING (true) WITH CHECK (true);


--
-- Name: cuentas Acceso autenticado cuentas; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY "Acceso autenticado cuentas" ON public.cuentas TO authenticated USING (true) WITH CHECK (true);


--
-- Name: monedas Acceso autenticado monedas; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY "Acceso autenticado monedas" ON public.monedas TO authenticated USING (true) WITH CHECK (true);


--
-- Name: plantillas_asientos Acceso autenticado plantillas; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY "Acceso autenticado plantillas" ON public.plantillas_asientos TO authenticated USING (true) WITH CHECK (true);


--
-- Name: transacciones Acceso autenticado transacciones; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY "Acceso autenticado transacciones" ON public.transacciones TO authenticated USING (true) WITH CHECK (true);


--
-- Name: beneficiarios; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.beneficiarios ENABLE ROW LEVEL SECURITY;

--
-- Name: categorias; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.categorias ENABLE ROW LEVEL SECURITY;

--
-- Name: cuentas; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.cuentas ENABLE ROW LEVEL SECURITY;

--
-- Name: monedas; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.monedas ENABLE ROW LEVEL SECURITY;

--
-- Name: monedas monedas_anon_select; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY monedas_anon_select ON public.monedas FOR SELECT TO anon USING (true);


--
-- Name: monedas monedas_auth_all; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY monedas_auth_all ON public.monedas TO authenticated USING (true) WITH CHECK (true);


--
-- Name: plantillas_asientos; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.plantillas_asientos ENABLE ROW LEVEL SECURITY;

--
-- Name: tasa_monedas; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.tasa_monedas ENABLE ROW LEVEL SECURITY;

--
-- Name: tasa_monedas tasa_monedas_anon_write; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY tasa_monedas_anon_write ON public.tasa_monedas TO anon USING (true) WITH CHECK (true);


--
-- Name: tasa_monedas tasa_monedas_auth_all; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY tasa_monedas_auth_all ON public.tasa_monedas TO authenticated USING (true) WITH CHECK (true);


--
-- Name: transacciones; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.transacciones ENABLE ROW LEVEL SECURITY;

--
-- PostgreSQL database dump complete
--

\unrestrict KJpwRfay12Q1JBcOh8VgscaCThlU3zEWl8gof6oghbsVSsQj6MpiRew3tSvWpYQ

