--
-- PostgreSQL database dump
--

\restrict eYfiX59W4uLn4JKExCv0cMoOacEnYDkSY9AHafRNojgGVAlNeop45UW3yOK1brM

-- Dumped from database version 18.4
-- Dumped by pg_dump version 18.4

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

SET default_tablespace = '';

SET default_table_access_method = heap;

--
-- Name: alerta; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.alerta (
    ale_id bigint NOT NULL,
    ale_nod_id bigint NOT NULL,
    ale_lectura_id bigint,
    ale_tipo character varying(50) NOT NULL,
    ale_severidad character varying(20) DEFAULT 'media'::character varying NOT NULL,
    ale_titulo character varying(150) NOT NULL,
    ale_descripcion text,
    ale_generada_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    ale_atendida_at timestamp with time zone,
    ale_estado character varying(20) DEFAULT 'pendiente'::character varying NOT NULL,
    CONSTRAINT chk_alerta_estado CHECK (((ale_estado)::text = ANY ((ARRAY['pendiente'::character varying, 'atendida'::character varying, 'descartada'::character varying])::text[]))),
    CONSTRAINT chk_alerta_severidad CHECK (((ale_severidad)::text = ANY ((ARRAY['baja'::character varying, 'media'::character varying, 'alta'::character varying, 'critica'::character varying])::text[])))
);


--
-- Name: alerta_ale_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.alerta ALTER COLUMN ale_id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.alerta_ale_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: conexion_contenedor; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.conexion_contenedor (
    cco_id bigint NOT NULL,
    cco_origen_id bigint NOT NULL,
    cco_destino_id bigint NOT NULL,
    cco_descripcion text,
    cco_activa boolean DEFAULT true NOT NULL,
    cco_creada_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    CONSTRAINT chk_conexion_contenedores_distintos CHECK ((cco_origen_id <> cco_destino_id))
);


--
-- Name: conexion_contenedor_cco_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.conexion_contenedor ALTER COLUMN cco_id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.conexion_contenedor_cco_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: contenedor; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.contenedor (
    con_id bigint NOT NULL,
    con_hum_id bigint NOT NULL,
    con_codigo character varying(50) NOT NULL,
    con_nombre character varying(150) NOT NULL,
    con_descripcion text,
    con_orden integer,
    con_activo boolean DEFAULT true NOT NULL,
    con_creado_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    CONSTRAINT chk_contenedor_orden CHECK (((con_orden IS NULL) OR (con_orden > 0)))
);


--
-- Name: contenedor_con_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.contenedor ALTER COLUMN con_id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.contenedor_con_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: detalle_lectura; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.detalle_lectura (
    det_id bigint NOT NULL,
    det_lec_id bigint NOT NULL,
    det_par_id bigint NOT NULL,
    det_senpar_id bigint,
    det_valor_num numeric,
    det_valor_texto text,
    det_valor_booleano boolean,
    det_unidad character varying(30),
    det_valor_original text,
    det_estado character varying(20) DEFAULT 'valido'::character varying NOT NULL,
    det_num_muestras integer,
    det_creado_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    CONSTRAINT chk_detalle_estado CHECK (((det_estado)::text = ANY ((ARRAY['valido'::character varying, 'fuera_rango'::character varying, 'invalido'::character varying, 'sospechoso'::character varying])::text[]))),
    CONSTRAINT chk_detalle_num_muestras CHECK (((det_num_muestras IS NULL) OR (det_num_muestras > 0))),
    CONSTRAINT chk_detalle_un_solo_valor CHECK ((((
CASE
    WHEN (det_valor_num IS NOT NULL) THEN 1
    ELSE 0
END +
CASE
    WHEN (det_valor_texto IS NOT NULL) THEN 1
    ELSE 0
END) +
CASE
    WHEN (det_valor_booleano IS NOT NULL) THEN 1
    ELSE 0
END) = 1))
);


--
-- Name: detalle_lectura_det_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.detalle_lectura ALTER COLUMN det_id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.detalle_lectura_det_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: dispositivo_usuario; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.dispositivo_usuario (
    dis_id bigint NOT NULL,
    dis_usr_id bigint NOT NULL,
    dis_token_hash character varying(255) NOT NULL,
    dis_plataforma character varying(30) NOT NULL,
    dis_activo boolean DEFAULT true NOT NULL,
    dis_creado_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    dis_actualizado_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL
);


--
-- Name: dispositivo_usuario_dis_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.dispositivo_usuario ALTER COLUMN dis_id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.dispositivo_usuario_dis_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: humedal; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.humedal (
    hum_id bigint NOT NULL,
    hum_nombre character varying(150) NOT NULL,
    hum_descripcion text,
    hum_ubicacion character varying(250),
    hum_latitud numeric(9,6),
    hum_longitud numeric(9,6),
    hum_activo boolean DEFAULT true NOT NULL,
    hum_creado_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    CONSTRAINT chk_humedal_latitud CHECK (((hum_latitud IS NULL) OR ((hum_latitud >= ('-90'::integer)::numeric) AND (hum_latitud <= (90)::numeric)))),
    CONSTRAINT chk_humedal_longitud CHECK (((hum_longitud IS NULL) OR ((hum_longitud >= ('-180'::integer)::numeric) AND (hum_longitud <= (180)::numeric))))
);


--
-- Name: humedal_hum_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.humedal ALTER COLUMN hum_id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.humedal_hum_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: lectura; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.lectura (
    lec_id bigint NOT NULL,
    lec_nod_id bigint NOT NULL,
    lec_ph numeric(6,3),
    lec_temperatura numeric(7,3),
    lec_turbidez numeric(12,4),
    lec_tds_ppm numeric(12,4),
    lec_conductividad_us_cm numeric(12,4),
    lec_fecha_hora timestamp with time zone,
    lec_recibido_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    lec_id_paquete character varying(150),
    lec_payload_original jsonb,
    lec_rssi integer,
    lec_secuencia bigint,
    CONSTRAINT chk_lectura_ph CHECK (((lec_ph IS NULL) OR ((lec_ph >= (0)::numeric) AND (lec_ph <= (14)::numeric))))
);


--
-- Name: lectura_lec_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.lectura ALTER COLUMN lec_id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.lectura_lec_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: modelo_ml; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.modelo_ml (
    mod_id bigint NOT NULL,
    mod_nombre character varying(150) NOT NULL,
    mod_version character varying(50) NOT NULL,
    mod_descripcion text,
    mod_algoritmo character varying(100),
    mod_ruta_archivo text,
    mod_entrenado_at timestamp with time zone,
    mod_activo boolean DEFAULT true NOT NULL,
    mod_creado_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL
);


--
-- Name: modelo_ml_mod_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.modelo_ml ALTER COLUMN mod_id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.modelo_ml_mod_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: nodo; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.nodo (
    nod_id bigint NOT NULL,
    nod_hum_id bigint NOT NULL,
    nod_nombre character varying(100) NOT NULL,
    nod_codigo character varying(100) NOT NULL,
    nod_ubicacion character varying(250),
    nod_activo boolean DEFAULT true NOT NULL,
    nod_creado_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    nod_con_id bigint
);


--
-- Name: nodo_nod_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.nodo ALTER COLUMN nod_id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.nodo_nod_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: parametro; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.parametro (
    par_id bigint NOT NULL,
    par_codigo character varying(60) NOT NULL,
    par_nombre character varying(120) NOT NULL,
    par_descripcion text,
    par_tipo_valor character varying(20) DEFAULT 'numerico'::character varying NOT NULL,
    par_unidad_ref character varying(30),
    par_origen character varying(20) DEFAULT 'medido'::character varying NOT NULL,
    par_minimo numeric,
    par_maximo numeric,
    par_activo boolean DEFAULT true NOT NULL,
    CONSTRAINT chk_parametro_origen CHECK (((par_origen)::text = ANY ((ARRAY['medido'::character varying, 'calculado'::character varying])::text[]))),
    CONSTRAINT chk_parametro_rango CHECK (((par_minimo IS NULL) OR (par_maximo IS NULL) OR (par_minimo <= par_maximo))),
    CONSTRAINT chk_parametro_tipo CHECK (((par_tipo_valor)::text = ANY ((ARRAY['numerico'::character varying, 'texto'::character varying, 'booleano'::character varying])::text[])))
);


--
-- Name: parametro_par_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.parametro ALTER COLUMN par_id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.parametro_par_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: prediccion_lectura; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.prediccion_lectura (
    pre_id bigint NOT NULL,
    pre_nod_id bigint NOT NULL,
    pre_mod_id bigint NOT NULL,
    pre_lectura_ref_id bigint,
    pre_parametro character varying(50) NOT NULL,
    pre_valor_predicho numeric(14,5) NOT NULL,
    pre_unidad character varying(30),
    pre_fecha_objetivo timestamp with time zone,
    pre_generado_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    pre_confianza numeric(5,4),
    CONSTRAINT chk_prediccion_confianza CHECK (((pre_confianza IS NULL) OR ((pre_confianza >= (0)::numeric) AND (pre_confianza <= (1)::numeric))))
);


--
-- Name: prediccion_lectura_pre_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.prediccion_lectura ALTER COLUMN pre_id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.prediccion_lectura_pre_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: rol; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.rol (
    rol_id integer NOT NULL,
    rol_nombre character varying(50) NOT NULL,
    rol_descripcion character varying(200),
    rol_activo boolean DEFAULT true NOT NULL
);


--
-- Name: rol_rol_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.rol ALTER COLUMN rol_id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.rol_rol_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: sensor; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.sensor (
    sen_id bigint NOT NULL,
    sen_nod_id bigint NOT NULL,
    sen_tipo character varying(40) NOT NULL,
    sen_modelo character varying(100),
    sen_unidad character varying(30),
    sen_fecha_instalacion date,
    sen_activo boolean DEFAULT true NOT NULL,
    sen_fabricante character varying(100),
    sen_numero_serie character varying(120),
    sen_configuracion jsonb DEFAULT '{}'::jsonb NOT NULL
);


--
-- Name: sensor_parametro; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.sensor_parametro (
    senpar_id bigint NOT NULL,
    senpar_sen_id bigint NOT NULL,
    senpar_par_id bigint NOT NULL,
    senpar_unidad character varying(30) NOT NULL,
    senpar_resolucion numeric,
    senpar_minimo numeric,
    senpar_maximo numeric,
    senpar_config jsonb DEFAULT '{}'::jsonb NOT NULL,
    senpar_activo boolean DEFAULT true NOT NULL,
    CONSTRAINT chk_sensor_rango CHECK (((senpar_minimo IS NULL) OR (senpar_maximo IS NULL) OR (senpar_minimo <= senpar_maximo))),
    CONSTRAINT chk_sensor_resolucion CHECK (((senpar_resolucion IS NULL) OR (senpar_resolucion > (0)::numeric)))
);


--
-- Name: sensor_parametro_senpar_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.sensor_parametro ALTER COLUMN senpar_id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.sensor_parametro_senpar_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: sensor_sen_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.sensor ALTER COLUMN sen_id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.sensor_sen_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: usuario; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.usuario (
    usr_id bigint NOT NULL,
    usr_rol_id integer NOT NULL,
    usr_nombre character varying(100) NOT NULL,
    usr_apellido character varying(150),
    usr_correo character varying(254) NOT NULL,
    usr_password_hash character varying(255) NOT NULL,
    usr_activo boolean DEFAULT true NOT NULL,
    usr_creado_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL
);


--
-- Name: usuario_usr_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.usuario ALTER COLUMN usr_id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.usuario_usr_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Data for Name: alerta; Type: TABLE DATA; Schema: public; Owner: -
--

INSERT INTO public.alerta OVERRIDING SYSTEM VALUE VALUES (1, 1, 4, 'fuera_de_rango', 'critica', 'Potencial de hidrogeno fuera de rango', 'El nodo NODO-DEMO-01 reportó 9.8 pH para Potencial de hidrogeno. Rango permitido: mín 6.5 / máx 8.5.', '2026-11-18 05:52:17.220259-06', NULL, 'pendiente');
INSERT INTO public.alerta OVERRIDING SYSTEM VALUE VALUES (2, 1, 4, 'fuera_de_rango', 'alta', 'Temperatura del agua fuera de rango', 'El nodo NODO-DEMO-01 reportó 31.5 °C para Temperatura del agua. Rango permitido: mín 18.0 / máx 30.0.', '2026-11-18 05:52:17.220259-06', NULL, 'pendiente');
INSERT INTO public.alerta OVERRIDING SYSTEM VALUE VALUES (9, 1, 4, 'prediccion_fuera_rango', 'alta', 'Predicción fuera de rango: Potencial de hidrogeno', 'El modelo proyecta 8.91195 pH para Potencial de hidrogeno en el nodo NODO-DEMO-01 hacia 2026-11-18T05:53:17.220259-06:00. Rango permitido: mín 6.5 / máx 8.5. Intervalos proyectados fuera de rango: 3 de 12.', '2026-11-19 14:23:12.369042-06', NULL, 'pendiente');
INSERT INTO public.alerta OVERRIDING SYSTEM VALUE VALUES (10, 1, 4, 'prediccion_fuera_rango', 'alta', 'Predicción fuera de rango: Temperatura del agua', 'El modelo proyecta 31.52924 °C para Temperatura del agua en el nodo NODO-DEMO-01 hacia 2026-11-18T05:53:17.220259-06:00. Rango permitido: mín 18.0 / máx 30.0. Intervalos proyectados fuera de rango: 12 de 12.', '2026-11-19 14:23:12.369042-06', NULL, 'pendiente');


--
-- Data for Name: conexion_contenedor; Type: TABLE DATA; Schema: public; Owner: -
--



--
-- Data for Name: contenedor; Type: TABLE DATA; Schema: public; Owner: -
--

INSERT INTO public.contenedor OVERRIDING SYSTEM VALUE VALUES (1, 2, 'CONT-DEMO-01', 'Estanque de Prueba', 'Contenedor de pruebas con sensores físico-químicos.', 1, true, '2026-11-18 05:51:39.085532-06');


--
-- Data for Name: detalle_lectura; Type: TABLE DATA; Schema: public; Owner: -
--

INSERT INTO public.detalle_lectura OVERRIDING SYSTEM VALUE VALUES (2, 2, 1, NULL, 7.04, NULL, NULL, 'pH', '7.04', 'valido', NULL, '2026-11-18 05:51:57.027153-06');
INSERT INTO public.detalle_lectura OVERRIDING SYSTEM VALUE VALUES (3, 2, 2, NULL, 25.6, NULL, NULL, '°C', '25.6', 'valido', NULL, '2026-11-18 05:51:57.027153-06');
INSERT INTO public.detalle_lectura OVERRIDING SYSTEM VALUE VALUES (4, 2, 4, NULL, 7.7, NULL, NULL, NULL, '7.7', 'valido', NULL, '2026-11-18 05:51:57.027153-06');
INSERT INTO public.detalle_lectura OVERRIDING SYSTEM VALUE VALUES (5, 2, 3, NULL, 275.0, NULL, NULL, 'ppm', '275.0', 'valido', NULL, '2026-11-18 05:51:57.027153-06');
INSERT INTO public.detalle_lectura OVERRIDING SYSTEM VALUE VALUES (6, 2, 5, NULL, 484.0, NULL, NULL, 'uS/cm', '484.0', 'valido', NULL, '2026-11-18 05:51:57.027153-06');
INSERT INTO public.detalle_lectura OVERRIDING SYSTEM VALUE VALUES (7, 3, 1, NULL, 7.17, NULL, NULL, 'pH', '7.17', 'valido', NULL, '2026-11-18 05:52:08.313703-06');
INSERT INTO public.detalle_lectura OVERRIDING SYSTEM VALUE VALUES (8, 3, 2, NULL, 25.3, NULL, NULL, '°C', '25.3', 'valido', NULL, '2026-11-18 05:52:08.313703-06');
INSERT INTO public.detalle_lectura OVERRIDING SYSTEM VALUE VALUES (9, 3, 4, NULL, 7.5, NULL, NULL, NULL, '7.5', 'valido', NULL, '2026-11-18 05:52:08.313703-06');
INSERT INTO public.detalle_lectura OVERRIDING SYSTEM VALUE VALUES (10, 3, 3, NULL, 328.0, NULL, NULL, 'ppm', '328.0', 'valido', NULL, '2026-11-18 05:52:08.313703-06');
INSERT INTO public.detalle_lectura OVERRIDING SYSTEM VALUE VALUES (11, 3, 5, NULL, 507.0, NULL, NULL, 'uS/cm', '507.0', 'valido', NULL, '2026-11-18 05:52:08.313703-06');
INSERT INTO public.detalle_lectura OVERRIDING SYSTEM VALUE VALUES (12, 4, 1, NULL, 9.8, NULL, NULL, 'pH', '9.8', 'fuera_rango', NULL, '2026-11-18 05:52:17.220259-06');
INSERT INTO public.detalle_lectura OVERRIDING SYSTEM VALUE VALUES (13, 4, 2, NULL, 31.5, NULL, NULL, '°C', '31.5', 'fuera_rango', NULL, '2026-11-18 05:52:17.220259-06');
INSERT INTO public.detalle_lectura OVERRIDING SYSTEM VALUE VALUES (14, 4, 4, NULL, 10.0, NULL, NULL, NULL, '10.0', 'valido', NULL, '2026-11-18 05:52:17.220259-06');
INSERT INTO public.detalle_lectura OVERRIDING SYSTEM VALUE VALUES (15, 4, 3, NULL, 310.0, NULL, NULL, 'ppm', '310.0', 'valido', NULL, '2026-11-18 05:52:17.220259-06');
INSERT INTO public.detalle_lectura OVERRIDING SYSTEM VALUE VALUES (16, 4, 5, NULL, 520.0, NULL, NULL, 'uS/cm', '520.0', 'valido', NULL, '2026-11-18 05:52:17.220259-06');
INSERT INTO public.detalle_lectura OVERRIDING SYSTEM VALUE VALUES (17, 5, 1, NULL, 6.93, NULL, NULL, 'pH', '6.93', 'valido', NULL, '2026-11-17 23:52:58.367535-06');
INSERT INTO public.detalle_lectura OVERRIDING SYSTEM VALUE VALUES (18, 5, 2, NULL, 24.3, NULL, NULL, '°C', '24.3', 'valido', NULL, '2026-11-17 23:52:58.367535-06');
INSERT INTO public.detalle_lectura OVERRIDING SYSTEM VALUE VALUES (19, 5, 4, NULL, 8.8, NULL, NULL, NULL, '8.8', 'valido', NULL, '2026-11-17 23:52:58.367535-06');
INSERT INTO public.detalle_lectura OVERRIDING SYSTEM VALUE VALUES (20, 5, 3, NULL, 273.0, NULL, NULL, 'ppm', '273.0', 'valido', NULL, '2026-11-17 23:52:58.367535-06');
INSERT INTO public.detalle_lectura OVERRIDING SYSTEM VALUE VALUES (21, 5, 5, NULL, 483.0, NULL, NULL, 'uS/cm', '483.0', 'valido', NULL, '2026-11-17 23:52:58.367535-06');
INSERT INTO public.detalle_lectura OVERRIDING SYSTEM VALUE VALUES (22, 6, 1, NULL, 11.99, NULL, NULL, 'pH', '11.99', 'valido', 62, '2026-12-02 09:29:31.914513-06');
INSERT INTO public.detalle_lectura OVERRIDING SYSTEM VALUE VALUES (23, 6, 2, NULL, 25.94, NULL, NULL, '°C', '25.94', 'valido', 62, '2026-12-02 09:29:31.914513-06');
INSERT INTO public.detalle_lectura OVERRIDING SYSTEM VALUE VALUES (24, 6, 3, NULL, 0.0, NULL, NULL, 'ppm', '0.0', 'valido', 62, '2026-12-02 09:29:31.914513-06');
INSERT INTO public.detalle_lectura OVERRIDING SYSTEM VALUE VALUES (25, 6, 4, NULL, 0.0, NULL, NULL, NULL, '0.0', 'valido', 62, '2026-12-02 09:29:31.914513-06');
INSERT INTO public.detalle_lectura OVERRIDING SYSTEM VALUE VALUES (26, 6, 5, NULL, 0.0, NULL, NULL, 'uS/cm', '0.0', 'valido', 62, '2026-12-02 09:29:31.914513-06');
INSERT INTO public.detalle_lectura OVERRIDING SYSTEM VALUE VALUES (27, 7, 1, NULL, 12.02, NULL, NULL, 'pH', '12.02', 'valido', 6, '2026-12-02 09:30:32.757926-06');
INSERT INTO public.detalle_lectura OVERRIDING SYSTEM VALUE VALUES (28, 7, 2, NULL, 25.99, NULL, NULL, '°C', '25.99', 'valido', 6, '2026-12-02 09:30:32.757926-06');
INSERT INTO public.detalle_lectura OVERRIDING SYSTEM VALUE VALUES (29, 7, 3, NULL, 0.0, NULL, NULL, 'ppm', '0.0', 'valido', 6, '2026-12-02 09:30:32.757926-06');
INSERT INTO public.detalle_lectura OVERRIDING SYSTEM VALUE VALUES (30, 7, 4, NULL, 0.0, NULL, NULL, NULL, '0.0', 'valido', 6, '2026-12-02 09:30:32.757926-06');
INSERT INTO public.detalle_lectura OVERRIDING SYSTEM VALUE VALUES (31, 7, 5, NULL, 0.0, NULL, NULL, 'uS/cm', '0.0', 'valido', 6, '2026-12-02 09:30:32.757926-06');
INSERT INTO public.detalle_lectura OVERRIDING SYSTEM VALUE VALUES (32, 8, 1, NULL, 12.0, NULL, NULL, 'pH', '12.0', 'valido', 5, '2026-12-02 09:31:33.558476-06');
INSERT INTO public.detalle_lectura OVERRIDING SYSTEM VALUE VALUES (33, 8, 2, NULL, 26.04, NULL, NULL, '°C', '26.04', 'valido', 5, '2026-12-02 09:31:33.558476-06');
INSERT INTO public.detalle_lectura OVERRIDING SYSTEM VALUE VALUES (34, 8, 3, NULL, 0.0, NULL, NULL, 'ppm', '0.0', 'valido', 5, '2026-12-02 09:31:33.558476-06');
INSERT INTO public.detalle_lectura OVERRIDING SYSTEM VALUE VALUES (35, 8, 4, NULL, 0.0, NULL, NULL, NULL, '0.0', 'valido', 5, '2026-12-02 09:31:33.558476-06');
INSERT INTO public.detalle_lectura OVERRIDING SYSTEM VALUE VALUES (36, 8, 5, NULL, 0.0, NULL, NULL, 'uS/cm', '0.0', 'valido', 5, '2026-12-02 09:31:33.558476-06');
INSERT INTO public.detalle_lectura OVERRIDING SYSTEM VALUE VALUES (37, 9, 1, NULL, 12.0, NULL, NULL, 'pH', '12.0', 'valido', 6, '2026-12-02 09:32:34.417817-06');
INSERT INTO public.detalle_lectura OVERRIDING SYSTEM VALUE VALUES (38, 9, 2, NULL, 26.06, NULL, NULL, '°C', '26.06', 'valido', 6, '2026-12-02 09:32:34.417817-06');
INSERT INTO public.detalle_lectura OVERRIDING SYSTEM VALUE VALUES (39, 9, 3, NULL, 0.0, NULL, NULL, 'ppm', '0.0', 'valido', 6, '2026-12-02 09:32:34.417817-06');
INSERT INTO public.detalle_lectura OVERRIDING SYSTEM VALUE VALUES (40, 9, 4, NULL, 0.0, NULL, NULL, NULL, '0.0', 'valido', 6, '2026-12-02 09:32:34.417817-06');
INSERT INTO public.detalle_lectura OVERRIDING SYSTEM VALUE VALUES (41, 9, 5, NULL, 0.0, NULL, NULL, 'uS/cm', '0.0', 'valido', 6, '2026-12-02 09:32:34.417817-06');


--
-- Data for Name: dispositivo_usuario; Type: TABLE DATA; Schema: public; Owner: -
--



--
-- Data for Name: humedal; Type: TABLE DATA; Schema: public; Owner: -
--

INSERT INTO public.humedal OVERRIDING SYSTEM VALUE VALUES (2, 'Humedal Demostración ITVH', 'Humedal artificial de prueba para validación de telemetría IoT.', 'ITVH - Laboratorio Ambiental', 19.432600, -99.133200, true, '2026-11-18 05:51:39.072301-06');


--
-- Data for Name: lectura; Type: TABLE DATA; Schema: public; Owner: -
--

INSERT INTO public.lectura OVERRIDING SYSTEM VALUE VALUES (2, 1, 7.040, 25.600, 7.7000, 275.0000, 484.0000, '2026-11-18 05:51:57.027153-06', '2026-11-18 05:51:57.027153-06', 'ing-7652628a3b08', NULL, NULL, 2);
INSERT INTO public.lectura OVERRIDING SYSTEM VALUE VALUES (3, 1, 7.170, 25.300, 7.5000, 328.0000, 507.0000, '2026-11-18 05:52:07.148843-06', '2026-11-18 05:52:08.313703-06', 'ing-cc032cf5ae4d', NULL, NULL, 3);
INSERT INTO public.lectura OVERRIDING SYSTEM VALUE VALUES (4, 1, 9.800, 31.500, 10.0000, 310.0000, 520.0000, '2026-11-18 05:52:17.220259-06', '2026-11-18 05:52:17.220259-06', 'ing-233f216f2768', NULL, NULL, 4);
INSERT INTO public.lectura OVERRIDING SYSTEM VALUE VALUES (5, 1, 6.930, 24.300, 8.8000, 273.0000, 483.0000, '2026-11-17 23:52:58.367535-06', '2026-11-17 23:52:58.367535-06', 'ing-2725bc54753b', NULL, NULL, 5);
INSERT INTO public.lectura OVERRIDING SYSTEM VALUE VALUES (6, 1, 11.990, 25.940, 0.0000, 0.0000, 0.0000, NULL, '2026-12-02 09:29:31.914513-06', NULL, '{"ph": 11.99, "tds": 0.0, "modo": "promedio", "muestras": 62, "turbidez": 0.0, "temperatura": 25.94, "conductividad": 0.0}', NULL, NULL);
INSERT INTO public.lectura OVERRIDING SYSTEM VALUE VALUES (7, 1, 12.020, 25.990, 0.0000, 0.0000, 0.0000, NULL, '2026-12-02 09:30:32.757926-06', NULL, '{"ph": 12.02, "tds": 0.0, "modo": "promedio", "muestras": 6, "turbidez": 0.0, "temperatura": 25.99, "conductividad": 0.0}', NULL, NULL);
INSERT INTO public.lectura OVERRIDING SYSTEM VALUE VALUES (8, 1, 12.000, 26.040, 0.0000, 0.0000, 0.0000, NULL, '2026-12-02 09:31:33.558476-06', NULL, '{"ph": 12.0, "tds": 0.0, "modo": "promedio", "muestras": 5, "turbidez": 0.0, "temperatura": 26.04, "conductividad": 0.0}', NULL, NULL);
INSERT INTO public.lectura OVERRIDING SYSTEM VALUE VALUES (9, 1, 12.000, 26.060, 0.0000, 0.0000, 0.0000, NULL, '2026-12-02 09:32:34.417817-06', NULL, '{"ph": 12.0, "tds": 0.0, "modo": "promedio", "muestras": 6, "turbidez": 0.0, "temperatura": 26.06, "conductividad": 0.0}', NULL, NULL);


--
-- Data for Name: modelo_ml; Type: TABLE DATA; Schema: public; Owner: -
--

INSERT INTO public.modelo_ml OVERRIDING SYSTEM VALUE VALUES (1, 'pred_NODO-DEMO-01_PH', 'v20261119202312', 'Proyección de Potencial de hidrogeno para el nodo NODO-DEMO-01. Entrenado con 4 lecturas históricas, R²=0.046.', 'Ridge (regresión con rezagos temporales)', 'ml_models/pred_NODO-DEMO-01_PH.joblib', '2026-11-19 14:23:12.369042-06', true, '2026-11-18 23:43:20.54412-06');
INSERT INTO public.modelo_ml OVERRIDING SYSTEM VALUE VALUES (2, 'pred_NODO-DEMO-01_TEMPERATURA', 'v20261119202312', 'Proyección de Temperatura del agua para el nodo NODO-DEMO-01. Entrenado con 4 lecturas históricas, R²=0.048.', 'Ridge (regresión con rezagos temporales)', 'ml_models/pred_NODO-DEMO-01_TEMPERATURA.joblib', '2026-11-19 14:23:12.369042-06', true, '2026-11-18 23:43:20.54412-06');
INSERT INTO public.modelo_ml OVERRIDING SYSTEM VALUE VALUES (3, 'pred_NODO-DEMO-01_TURBIDEZ', 'v20261119202312', 'Proyección de Turbidez del agua para el nodo NODO-DEMO-01. Entrenado con 4 lecturas históricas, R²=0.234.', 'Ridge (regresión con rezagos temporales)', 'ml_models/pred_NODO-DEMO-01_TURBIDEZ.joblib', '2026-11-19 14:23:12.369042-06', true, '2026-11-18 23:43:20.54412-06');
INSERT INTO public.modelo_ml OVERRIDING SYSTEM VALUE VALUES (4, 'pred_NODO-DEMO-01_TDS', 'v20261119202312', 'Proyección de Solidos disueltos totales para el nodo NODO-DEMO-01. Entrenado con 4 lecturas históricas, R²=0.046.', 'Ridge (regresión con rezagos temporales)', 'ml_models/pred_NODO-DEMO-01_TDS.joblib', '2026-11-19 14:23:12.369042-06', true, '2026-11-18 23:43:20.54412-06');
INSERT INTO public.modelo_ml OVERRIDING SYSTEM VALUE VALUES (5, 'pred_NODO-DEMO-01_CONDUCTIVIDAD', 'v20261119202312', 'Proyección de Conductividad electrica para el nodo NODO-DEMO-01. Entrenado con 4 lecturas históricas, R²=0.638.', 'Ridge (regresión con rezagos temporales)', 'ml_models/pred_NODO-DEMO-01_CONDUCTIVIDAD.joblib', '2026-11-19 14:23:12.369042-06', true, '2026-11-18 23:43:20.54412-06');


--
-- Data for Name: nodo; Type: TABLE DATA; Schema: public; Owner: -
--

INSERT INTO public.nodo OVERRIDING SYSTEM VALUE VALUES (1, 2, 'Nodo de Monitoreo Demostración', 'NODO-DEMO-01', 'Borde del estanque de prueba', true, '2026-11-18 05:51:39.104023-06', 1);


--
-- Data for Name: parametro; Type: TABLE DATA; Schema: public; Owner: -
--

INSERT INTO public.parametro OVERRIDING SYSTEM VALUE VALUES (6, 'O2_PORCENTAJE', 'Oxigeno en porcentaje', 'Confirmar si representa porcentaje de saturacion.', 'numerico', '%', 'medido', NULL, NULL, true);
INSERT INTO public.parametro OVERRIDING SYSTEM VALUE VALUES (7, 'O2_PPM', 'Oxigeno en ppm', 'Concentracion reportada por el equipo.', 'numerico', 'ppm', 'medido', NULL, NULL, true);
INSERT INTO public.parametro OVERRIDING SYSTEM VALUE VALUES (8, 'SALINIDAD', 'Salinidad', 'Unidad pendiente de confirmar.', 'numerico', NULL, 'medido', NULL, NULL, true);
INSERT INTO public.parametro OVERRIDING SYSTEM VALUE VALUES (9, 'RESISTIVIDAD', 'Resistividad electrica', 'Unidad pendiente de confirmar con la ficha tecnica.', 'numerico', NULL, 'medido', NULL, NULL, true);
INSERT INTO public.parametro OVERRIDING SYSTEM VALUE VALUES (10, 'POTENCIAL_MV', 'Potencial electrico', 'Potencial expresado en milivoltios.', 'numerico', 'mV', 'medido', NULL, NULL, true);
INSERT INTO public.parametro OVERRIDING SYSTEM VALUE VALUES (1, 'PH', 'Potencial de hidrogeno', 'Acidez o alcalinidad del agua.', 'numerico', 'pH', 'medido', 6.5, 8.5, true);
INSERT INTO public.parametro OVERRIDING SYSTEM VALUE VALUES (2, 'TEMPERATURA', 'Temperatura del agua', 'Temperatura medida por una sonda.', 'numerico', '°C', 'medido', 18.0, 30.0, true);
INSERT INTO public.parametro OVERRIDING SYSTEM VALUE VALUES (3, 'TDS', 'Solidos disueltos totales', 'TDS reportado por el sensor.', 'numerico', 'ppm', 'medido', 100.0, 500.0, true);
INSERT INTO public.parametro OVERRIDING SYSTEM VALUE VALUES (4, 'TURBIDEZ', 'Turbidez del agua', 'Unidad pendiente de confirmar con el equipo.', 'numerico', NULL, 'medido', 0.0, 25.0, true);
INSERT INTO public.parametro OVERRIDING SYSTEM VALUE VALUES (5, 'CONDUCTIVIDAD', 'Conductividad electrica', 'Puede ser calculada o medida directamente.', 'numerico', 'uS/cm', 'calculado', 150.0, 900.0, true);


--
-- Data for Name: prediccion_lectura; Type: TABLE DATA; Schema: public; Owner: -
--

INSERT INTO public.prediccion_lectura OVERRIDING SYSTEM VALUE VALUES (91, 1, 1, 4, 'PH', 8.91195, 'pH', '2026-11-18 05:53:17.220259-06', '2026-11-19 14:23:12.369042-06', 0.3157);
INSERT INTO public.prediccion_lectura OVERRIDING SYSTEM VALUE VALUES (92, 1, 1, 4, 'PH', 8.61889, 'pH', '2026-11-18 05:54:17.220259-06', '2026-11-19 14:23:12.369042-06', 0.3110);
INSERT INTO public.prediccion_lectura OVERRIDING SYSTEM VALUE VALUES (93, 1, 1, 4, 'PH', 8.52218, 'pH', '2026-11-18 05:55:17.220259-06', '2026-11-19 14:23:12.369042-06', 0.3063);
INSERT INTO public.prediccion_lectura OVERRIDING SYSTEM VALUE VALUES (94, 1, 1, 4, 'PH', 8.49026, 'pH', '2026-11-18 05:56:17.220259-06', '2026-11-19 14:23:12.369042-06', 0.3017);
INSERT INTO public.prediccion_lectura OVERRIDING SYSTEM VALUE VALUES (95, 1, 1, 4, 'PH', 8.47973, 'pH', '2026-11-18 05:57:17.220259-06', '2026-11-19 14:23:12.369042-06', 0.2972);
INSERT INTO public.prediccion_lectura OVERRIDING SYSTEM VALUE VALUES (96, 1, 1, 4, 'PH', 8.47625, 'pH', '2026-11-18 05:58:17.220259-06', '2026-11-19 14:23:12.369042-06', 0.2927);
INSERT INTO public.prediccion_lectura OVERRIDING SYSTEM VALUE VALUES (97, 1, 1, 4, 'PH', 8.47511, 'pH', '2026-11-18 05:59:17.220259-06', '2026-11-19 14:23:12.369042-06', 0.2883);
INSERT INTO public.prediccion_lectura OVERRIDING SYSTEM VALUE VALUES (98, 1, 1, 4, 'PH', 8.47473, 'pH', '2026-11-18 06:00:17.220259-06', '2026-11-19 14:23:12.369042-06', 0.2840);
INSERT INTO public.prediccion_lectura OVERRIDING SYSTEM VALUE VALUES (99, 1, 1, 4, 'PH', 8.47460, 'pH', '2026-11-18 06:01:17.220259-06', '2026-11-19 14:23:12.369042-06', 0.2797);
INSERT INTO public.prediccion_lectura OVERRIDING SYSTEM VALUE VALUES (100, 1, 1, 4, 'PH', 8.47456, 'pH', '2026-11-18 06:02:17.220259-06', '2026-11-19 14:23:12.369042-06', 0.2755);
INSERT INTO public.prediccion_lectura OVERRIDING SYSTEM VALUE VALUES (101, 1, 1, 4, 'PH', 8.47455, 'pH', '2026-11-18 06:03:17.220259-06', '2026-11-19 14:23:12.369042-06', 0.2714);
INSERT INTO public.prediccion_lectura OVERRIDING SYSTEM VALUE VALUES (102, 1, 1, 4, 'PH', 8.47454, 'pH', '2026-11-18 06:04:17.220259-06', '2026-11-19 14:23:12.369042-06', 0.2673);
INSERT INTO public.prediccion_lectura OVERRIDING SYSTEM VALUE VALUES (103, 1, 2, 4, 'TEMPERATURA', 31.52924, '°C', '2026-11-18 05:53:17.220259-06', '2026-11-19 14:23:12.369042-06', 0.3167);
INSERT INTO public.prediccion_lectura OVERRIDING SYSTEM VALUE VALUES (104, 1, 2, 4, 'TEMPERATURA', 31.54770, '°C', '2026-11-18 05:54:17.220259-06', '2026-11-19 14:23:12.369042-06', 0.3119);
INSERT INTO public.prediccion_lectura OVERRIDING SYSTEM VALUE VALUES (105, 1, 2, 4, 'TEMPERATURA', 31.55936, '°C', '2026-11-18 05:55:17.220259-06', '2026-11-19 14:23:12.369042-06', 0.3072);
INSERT INTO public.prediccion_lectura OVERRIDING SYSTEM VALUE VALUES (106, 1, 2, 4, 'TEMPERATURA', 31.56673, '°C', '2026-11-18 05:56:17.220259-06', '2026-11-19 14:23:12.369042-06', 0.3026);
INSERT INTO public.prediccion_lectura OVERRIDING SYSTEM VALUE VALUES (107, 1, 2, 4, 'TEMPERATURA', 31.57138, '°C', '2026-11-18 05:57:17.220259-06', '2026-11-19 14:23:12.369042-06', 0.2981);
INSERT INTO public.prediccion_lectura OVERRIDING SYSTEM VALUE VALUES (108, 1, 2, 4, 'TEMPERATURA', 31.57431, '°C', '2026-11-18 05:58:17.220259-06', '2026-11-19 14:23:12.369042-06', 0.2936);
INSERT INTO public.prediccion_lectura OVERRIDING SYSTEM VALUE VALUES (109, 1, 2, 4, 'TEMPERATURA', 31.57617, '°C', '2026-11-18 05:59:17.220259-06', '2026-11-19 14:23:12.369042-06', 0.2892);
INSERT INTO public.prediccion_lectura OVERRIDING SYSTEM VALUE VALUES (110, 1, 2, 4, 'TEMPERATURA', 31.57734, '°C', '2026-11-18 06:00:17.220259-06', '2026-11-19 14:23:12.369042-06', 0.2849);
INSERT INTO public.prediccion_lectura OVERRIDING SYSTEM VALUE VALUES (111, 1, 2, 4, 'TEMPERATURA', 31.57808, '°C', '2026-11-18 06:01:17.220259-06', '2026-11-19 14:23:12.369042-06', 0.2806);
INSERT INTO public.prediccion_lectura OVERRIDING SYSTEM VALUE VALUES (112, 1, 2, 4, 'TEMPERATURA', 31.57854, '°C', '2026-11-18 06:02:17.220259-06', '2026-11-19 14:23:12.369042-06', 0.2764);
INSERT INTO public.prediccion_lectura OVERRIDING SYSTEM VALUE VALUES (113, 1, 2, 4, 'TEMPERATURA', 31.57884, '°C', '2026-11-18 06:03:17.220259-06', '2026-11-19 14:23:12.369042-06', 0.2722);
INSERT INTO public.prediccion_lectura OVERRIDING SYSTEM VALUE VALUES (114, 1, 2, 4, 'TEMPERATURA', 31.57902, '°C', '2026-11-18 06:04:17.220259-06', '2026-11-19 14:23:12.369042-06', 0.2682);
INSERT INTO public.prediccion_lectura OVERRIDING SYSTEM VALUE VALUES (115, 1, 3, 4, 'TURBIDEZ', 7.29899, NULL, '2026-11-18 05:53:17.220259-06', '2026-11-19 14:23:12.369042-06', 0.3992);
INSERT INTO public.prediccion_lectura OVERRIDING SYSTEM VALUE VALUES (116, 1, 3, 4, 'TURBIDEZ', 8.78591, NULL, '2026-11-18 05:54:17.220259-06', '2026-11-19 14:23:12.369042-06', 0.3932);
INSERT INTO public.prediccion_lectura OVERRIDING SYSTEM VALUE VALUES (117, 1, 3, 4, 'TURBIDEZ', 7.96735, NULL, '2026-11-18 05:55:17.220259-06', '2026-11-19 14:23:12.369042-06', 0.3873);
INSERT INTO public.prediccion_lectura OVERRIDING SYSTEM VALUE VALUES (118, 1, 3, 4, 'TURBIDEZ', 8.41797, NULL, '2026-11-18 05:56:17.220259-06', '2026-11-19 14:23:12.369042-06', 0.3815);
INSERT INTO public.prediccion_lectura OVERRIDING SYSTEM VALUE VALUES (119, 1, 3, 4, 'TURBIDEZ', 8.16990, NULL, '2026-11-18 05:57:17.220259-06', '2026-11-19 14:23:12.369042-06', 0.3758);
INSERT INTO public.prediccion_lectura OVERRIDING SYSTEM VALUE VALUES (120, 1, 3, 4, 'TURBIDEZ', 8.30647, NULL, '2026-11-18 05:58:17.220259-06', '2026-11-19 14:23:12.369042-06', 0.3701);
INSERT INTO public.prediccion_lectura OVERRIDING SYSTEM VALUE VALUES (121, 1, 3, 4, 'TURBIDEZ', 8.23129, NULL, '2026-11-18 05:59:17.220259-06', '2026-11-19 14:23:12.369042-06', 0.3646);
INSERT INTO public.prediccion_lectura OVERRIDING SYSTEM VALUE VALUES (122, 1, 3, 4, 'TURBIDEZ', 8.27267, NULL, '2026-11-18 06:00:17.220259-06', '2026-11-19 14:23:12.369042-06', 0.3591);
INSERT INTO public.prediccion_lectura OVERRIDING SYSTEM VALUE VALUES (123, 1, 3, 4, 'TURBIDEZ', 8.24989, NULL, '2026-11-18 06:01:17.220259-06', '2026-11-19 14:23:12.369042-06', 0.3537);
INSERT INTO public.prediccion_lectura OVERRIDING SYSTEM VALUE VALUES (124, 1, 3, 4, 'TURBIDEZ', 8.26243, NULL, '2026-11-18 06:02:17.220259-06', '2026-11-19 14:23:12.369042-06', 0.3484);
INSERT INTO public.prediccion_lectura OVERRIDING SYSTEM VALUE VALUES (125, 1, 3, 4, 'TURBIDEZ', 8.25553, NULL, '2026-11-18 06:03:17.220259-06', '2026-11-19 14:23:12.369042-06', 0.3432);
INSERT INTO public.prediccion_lectura OVERRIDING SYSTEM VALUE VALUES (126, 1, 3, 4, 'TURBIDEZ', 8.25933, NULL, '2026-11-18 06:04:17.220259-06', '2026-11-19 14:23:12.369042-06', 0.3381);
INSERT INTO public.prediccion_lectura OVERRIDING SYSTEM VALUE VALUES (127, 1, 4, 4, 'TDS', 307.65229, 'ppm', '2026-11-18 05:53:17.220259-06', '2026-11-19 14:23:12.369042-06', 0.3157);
INSERT INTO public.prediccion_lectura OVERRIDING SYSTEM VALUE VALUES (128, 1, 4, 4, 'TDS', 307.21940, 'ppm', '2026-11-18 05:54:17.220259-06', '2026-11-19 14:23:12.369042-06', 0.3110);
INSERT INTO public.prediccion_lectura OVERRIDING SYSTEM VALUE VALUES (129, 1, 4, 4, 'TDS', 307.13958, 'ppm', '2026-11-18 05:55:17.220259-06', '2026-11-19 14:23:12.369042-06', 0.3063);
INSERT INTO public.prediccion_lectura OVERRIDING SYSTEM VALUE VALUES (130, 1, 4, 4, 'TDS', 307.12486, 'ppm', '2026-11-18 05:56:17.220259-06', '2026-11-19 14:23:12.369042-06', 0.3017);
INSERT INTO public.prediccion_lectura OVERRIDING SYSTEM VALUE VALUES (131, 1, 4, 4, 'TDS', 307.12215, 'ppm', '2026-11-18 05:57:17.220259-06', '2026-11-19 14:23:12.369042-06', 0.2972);
INSERT INTO public.prediccion_lectura OVERRIDING SYSTEM VALUE VALUES (132, 1, 4, 4, 'TDS', 307.12165, 'ppm', '2026-11-18 05:58:17.220259-06', '2026-11-19 14:23:12.369042-06', 0.2927);
INSERT INTO public.prediccion_lectura OVERRIDING SYSTEM VALUE VALUES (133, 1, 4, 4, 'TDS', 307.12156, 'ppm', '2026-11-18 05:59:17.220259-06', '2026-11-19 14:23:12.369042-06', 0.2883);
INSERT INTO public.prediccion_lectura OVERRIDING SYSTEM VALUE VALUES (134, 1, 4, 4, 'TDS', 307.12154, 'ppm', '2026-11-18 06:00:17.220259-06', '2026-11-19 14:23:12.369042-06', 0.2840);
INSERT INTO public.prediccion_lectura OVERRIDING SYSTEM VALUE VALUES (135, 1, 4, 4, 'TDS', 307.12154, 'ppm', '2026-11-18 06:01:17.220259-06', '2026-11-19 14:23:12.369042-06', 0.2798);
INSERT INTO public.prediccion_lectura OVERRIDING SYSTEM VALUE VALUES (136, 1, 4, 4, 'TDS', 307.12154, 'ppm', '2026-11-18 06:02:17.220259-06', '2026-11-19 14:23:12.369042-06', 0.2756);
INSERT INTO public.prediccion_lectura OVERRIDING SYSTEM VALUE VALUES (137, 1, 4, 4, 'TDS', 307.12154, 'ppm', '2026-11-18 06:03:17.220259-06', '2026-11-19 14:23:12.369042-06', 0.2714);
INSERT INTO public.prediccion_lectura OVERRIDING SYSTEM VALUE VALUES (138, 1, 4, 4, 'TDS', 307.12154, 'ppm', '2026-11-18 06:04:17.220259-06', '2026-11-19 14:23:12.369042-06', 0.2674);
INSERT INTO public.prediccion_lectura OVERRIDING SYSTEM VALUE VALUES (139, 1, 5, 4, 'CONDUCTIVIDAD', 534.32372, 'uS/cm', '2026-11-18 05:53:17.220259-06', '2026-11-19 14:23:12.369042-06', 0.5782);
INSERT INTO public.prediccion_lectura OVERRIDING SYSTEM VALUE VALUES (140, 1, 5, 4, 'CONDUCTIVIDAD', 549.64195, 'uS/cm', '2026-11-18 05:54:17.220259-06', '2026-11-19 14:23:12.369042-06', 0.5695);
INSERT INTO public.prediccion_lectura OVERRIDING SYSTEM VALUE VALUES (141, 1, 5, 4, 'CONDUCTIVIDAD', 566.02377, 'uS/cm', '2026-11-18 05:55:17.220259-06', '2026-11-19 14:23:12.369042-06', 0.5610);
INSERT INTO public.prediccion_lectura OVERRIDING SYSTEM VALUE VALUES (142, 1, 5, 4, 'CONDUCTIVIDAD', 567.07706, 'uS/cm', '2026-11-18 05:56:17.220259-06', '2026-11-19 14:23:12.369042-06', 0.5526);
INSERT INTO public.prediccion_lectura OVERRIDING SYSTEM VALUE VALUES (143, 1, 5, 4, 'CONDUCTIVIDAD', 567.07706, 'uS/cm', '2026-11-18 05:57:17.220259-06', '2026-11-19 14:23:12.369042-06', 0.5443);
INSERT INTO public.prediccion_lectura OVERRIDING SYSTEM VALUE VALUES (144, 1, 5, 4, 'CONDUCTIVIDAD', 567.07706, 'uS/cm', '2026-11-18 05:58:17.220259-06', '2026-11-19 14:23:12.369042-06', 0.5361);
INSERT INTO public.prediccion_lectura OVERRIDING SYSTEM VALUE VALUES (145, 1, 5, 4, 'CONDUCTIVIDAD', 567.07706, 'uS/cm', '2026-11-18 05:59:17.220259-06', '2026-11-19 14:23:12.369042-06', 0.5281);
INSERT INTO public.prediccion_lectura OVERRIDING SYSTEM VALUE VALUES (146, 1, 5, 4, 'CONDUCTIVIDAD', 567.07706, 'uS/cm', '2026-11-18 06:00:17.220259-06', '2026-11-19 14:23:12.369042-06', 0.5202);
INSERT INTO public.prediccion_lectura OVERRIDING SYSTEM VALUE VALUES (147, 1, 5, 4, 'CONDUCTIVIDAD', 567.07706, 'uS/cm', '2026-11-18 06:01:17.220259-06', '2026-11-19 14:23:12.369042-06', 0.5124);
INSERT INTO public.prediccion_lectura OVERRIDING SYSTEM VALUE VALUES (148, 1, 5, 4, 'CONDUCTIVIDAD', 567.07706, 'uS/cm', '2026-11-18 06:02:17.220259-06', '2026-11-19 14:23:12.369042-06', 0.5047);
INSERT INTO public.prediccion_lectura OVERRIDING SYSTEM VALUE VALUES (149, 1, 5, 4, 'CONDUCTIVIDAD', 567.07706, 'uS/cm', '2026-11-18 06:03:17.220259-06', '2026-11-19 14:23:12.369042-06', 0.4971);
INSERT INTO public.prediccion_lectura OVERRIDING SYSTEM VALUE VALUES (150, 1, 5, 4, 'CONDUCTIVIDAD', 567.07706, 'uS/cm', '2026-11-18 06:04:17.220259-06', '2026-11-19 14:23:12.369042-06', 0.4896);


--
-- Data for Name: rol; Type: TABLE DATA; Schema: public; Owner: -
--

INSERT INTO public.rol OVERRIDING SYSTEM VALUE VALUES (1, 'Administrador', 'Acceso total al sistema y administración de usuarios', true);
INSERT INTO public.rol OVERRIDING SYSTEM VALUE VALUES (2, 'Investigador', 'Gestión de infraestructura, sensores y parámetros', true);
INSERT INTO public.rol OVERRIDING SYSTEM VALUE VALUES (3, 'Técnico', 'Consulta de información y seguimiento de alertas', true);


--
-- Data for Name: sensor; Type: TABLE DATA; Schema: public; Owner: -
--



--
-- Data for Name: sensor_parametro; Type: TABLE DATA; Schema: public; Owner: -
--



--
-- Data for Name: usuario; Type: TABLE DATA; Schema: public; Owner: -
--

INSERT INTO public.usuario OVERRIDING SYSTEM VALUE VALUES (1, 1, 'Administrador', 'ITVH', 'admin@itvh.edu.mx', '$2b$12$lFkkdvxNZ8YNOES.xnw/keJzC7I0uN4Ae/V.5L5aFw36pSgDZU.sC', true, '2026-11-18 23:32:56.563337-06');


--
-- Name: alerta_ale_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.alerta_ale_id_seq', 10, true);


--
-- Name: conexion_contenedor_cco_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.conexion_contenedor_cco_id_seq', 1, false);


--
-- Name: contenedor_con_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.contenedor_con_id_seq', 1, true);


--
-- Name: detalle_lectura_det_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.detalle_lectura_det_id_seq', 41, true);


--
-- Name: dispositivo_usuario_dis_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.dispositivo_usuario_dis_id_seq', 1, false);


--
-- Name: humedal_hum_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.humedal_hum_id_seq', 2, true);


--
-- Name: lectura_lec_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.lectura_lec_id_seq', 9, true);


--
-- Name: modelo_ml_mod_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.modelo_ml_mod_id_seq', 5, true);


--
-- Name: nodo_nod_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.nodo_nod_id_seq', 4, true);


--
-- Name: parametro_par_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.parametro_par_id_seq', 10, true);


--
-- Name: prediccion_lectura_pre_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.prediccion_lectura_pre_id_seq', 150, true);


--
-- Name: rol_rol_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.rol_rol_id_seq', 3, true);


--
-- Name: sensor_parametro_senpar_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.sensor_parametro_senpar_id_seq', 1, true);


--
-- Name: sensor_sen_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.sensor_sen_id_seq', 1, true);


--
-- Name: usuario_usr_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.usuario_usr_id_seq', 1, true);


--
-- Name: conexion_contenedor conexion_contenedor_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.conexion_contenedor
    ADD CONSTRAINT conexion_contenedor_pkey PRIMARY KEY (cco_id);


--
-- Name: contenedor contenedor_con_codigo_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.contenedor
    ADD CONSTRAINT contenedor_con_codigo_key UNIQUE (con_codigo);


--
-- Name: contenedor contenedor_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.contenedor
    ADD CONSTRAINT contenedor_pkey PRIMARY KEY (con_id);


--
-- Name: detalle_lectura detalle_lectura_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.detalle_lectura
    ADD CONSTRAINT detalle_lectura_pkey PRIMARY KEY (det_id);


--
-- Name: parametro parametro_par_codigo_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.parametro
    ADD CONSTRAINT parametro_par_codigo_key UNIQUE (par_codigo);


--
-- Name: parametro parametro_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.parametro
    ADD CONSTRAINT parametro_pkey PRIMARY KEY (par_id);


--
-- Name: alerta pk_alerta; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.alerta
    ADD CONSTRAINT pk_alerta PRIMARY KEY (ale_id);


--
-- Name: dispositivo_usuario pk_dispositivo_usuario; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.dispositivo_usuario
    ADD CONSTRAINT pk_dispositivo_usuario PRIMARY KEY (dis_id);


--
-- Name: humedal pk_humedal; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.humedal
    ADD CONSTRAINT pk_humedal PRIMARY KEY (hum_id);


--
-- Name: lectura pk_lectura; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.lectura
    ADD CONSTRAINT pk_lectura PRIMARY KEY (lec_id);


--
-- Name: modelo_ml pk_modelo_ml; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.modelo_ml
    ADD CONSTRAINT pk_modelo_ml PRIMARY KEY (mod_id);


--
-- Name: nodo pk_nodo; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.nodo
    ADD CONSTRAINT pk_nodo PRIMARY KEY (nod_id);


--
-- Name: prediccion_lectura pk_prediccion_lectura; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.prediccion_lectura
    ADD CONSTRAINT pk_prediccion_lectura PRIMARY KEY (pre_id);


--
-- Name: rol pk_rol; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.rol
    ADD CONSTRAINT pk_rol PRIMARY KEY (rol_id);


--
-- Name: sensor pk_sensor; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.sensor
    ADD CONSTRAINT pk_sensor PRIMARY KEY (sen_id);


--
-- Name: usuario pk_usuario; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.usuario
    ADD CONSTRAINT pk_usuario PRIMARY KEY (usr_id);


--
-- Name: sensor_parametro sensor_parametro_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.sensor_parametro
    ADD CONSTRAINT sensor_parametro_pkey PRIMARY KEY (senpar_id);


--
-- Name: conexion_contenedor uq_conexion_contenedor; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.conexion_contenedor
    ADD CONSTRAINT uq_conexion_contenedor UNIQUE (cco_origen_id, cco_destino_id);


--
-- Name: dispositivo_usuario uq_dispositivo_token; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.dispositivo_usuario
    ADD CONSTRAINT uq_dispositivo_token UNIQUE (dis_token_hash);


--
-- Name: lectura uq_lectura_paquete; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.lectura
    ADD CONSTRAINT uq_lectura_paquete UNIQUE (lec_nod_id, lec_id_paquete);


--
-- Name: modelo_ml uq_modelo_version; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.modelo_ml
    ADD CONSTRAINT uq_modelo_version UNIQUE (mod_nombre, mod_version);


--
-- Name: nodo uq_nodo_codigo; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.nodo
    ADD CONSTRAINT uq_nodo_codigo UNIQUE (nod_codigo);


--
-- Name: rol uq_rol_nombre; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.rol
    ADD CONSTRAINT uq_rol_nombre UNIQUE (rol_nombre);


--
-- Name: sensor_parametro uq_sensor_parametro; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.sensor_parametro
    ADD CONSTRAINT uq_sensor_parametro UNIQUE (senpar_sen_id, senpar_par_id);


--
-- Name: sensor_parametro uq_sensor_parametro_par; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.sensor_parametro
    ADD CONSTRAINT uq_sensor_parametro_par UNIQUE (senpar_id, senpar_par_id);


--
-- Name: usuario uq_usuario_correo; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.usuario
    ADD CONSTRAINT uq_usuario_correo UNIQUE (usr_correo);


--
-- Name: idx_alerta_nodo_estado_fecha; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_alerta_nodo_estado_fecha ON public.alerta USING btree (ale_nod_id, ale_estado, ale_generada_at DESC);


--
-- Name: idx_conexion_destino; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_conexion_destino ON public.conexion_contenedor USING btree (cco_destino_id);


--
-- Name: idx_conexion_origen; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_conexion_origen ON public.conexion_contenedor USING btree (cco_origen_id);


--
-- Name: idx_contenedor_humedal; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_contenedor_humedal ON public.contenedor USING btree (con_hum_id);


--
-- Name: idx_detalle_lectura; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_detalle_lectura ON public.detalle_lectura USING btree (det_lec_id);


--
-- Name: idx_detalle_parametro; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_detalle_parametro ON public.detalle_lectura USING btree (det_par_id, det_lec_id);


--
-- Name: idx_detalle_sensor_parametro; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_detalle_sensor_parametro ON public.detalle_lectura USING btree (det_senpar_id, det_lec_id);


--
-- Name: idx_dispositivo_usuario; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_dispositivo_usuario ON public.dispositivo_usuario USING btree (dis_usr_id);


--
-- Name: idx_lectura_nodo_fecha; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_lectura_nodo_fecha ON public.lectura USING btree (lec_nod_id, lec_fecha_hora DESC);


--
-- Name: idx_lectura_recibido; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_lectura_recibido ON public.lectura USING btree (lec_recibido_at DESC);


--
-- Name: idx_nodo_contenedor; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_nodo_contenedor ON public.nodo USING btree (nod_con_id);


--
-- Name: idx_nodo_humedal; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_nodo_humedal ON public.nodo USING btree (nod_hum_id);


--
-- Name: idx_prediccion_nodo_fecha; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_prediccion_nodo_fecha ON public.prediccion_lectura USING btree (pre_nod_id, pre_generado_at DESC);


--
-- Name: idx_sensor_nodo; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_sensor_nodo ON public.sensor USING btree (sen_nod_id);


--
-- Name: idx_sensor_parametro_parametro; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_sensor_parametro_parametro ON public.sensor_parametro USING btree (senpar_par_id);


--
-- Name: conexion_contenedor conexion_contenedor_cco_destino_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.conexion_contenedor
    ADD CONSTRAINT conexion_contenedor_cco_destino_id_fkey FOREIGN KEY (cco_destino_id) REFERENCES public.contenedor(con_id) ON DELETE RESTRICT;


--
-- Name: conexion_contenedor conexion_contenedor_cco_origen_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.conexion_contenedor
    ADD CONSTRAINT conexion_contenedor_cco_origen_id_fkey FOREIGN KEY (cco_origen_id) REFERENCES public.contenedor(con_id) ON DELETE RESTRICT;


--
-- Name: contenedor contenedor_con_hum_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.contenedor
    ADD CONSTRAINT contenedor_con_hum_id_fkey FOREIGN KEY (con_hum_id) REFERENCES public.humedal(hum_id) ON DELETE RESTRICT;


--
-- Name: detalle_lectura detalle_lectura_det_lec_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.detalle_lectura
    ADD CONSTRAINT detalle_lectura_det_lec_id_fkey FOREIGN KEY (det_lec_id) REFERENCES public.lectura(lec_id) ON DELETE RESTRICT;


--
-- Name: detalle_lectura detalle_lectura_det_par_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.detalle_lectura
    ADD CONSTRAINT detalle_lectura_det_par_id_fkey FOREIGN KEY (det_par_id) REFERENCES public.parametro(par_id) ON DELETE RESTRICT;


--
-- Name: alerta fk_alerta_lectura; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.alerta
    ADD CONSTRAINT fk_alerta_lectura FOREIGN KEY (ale_lectura_id) REFERENCES public.lectura(lec_id) ON DELETE SET NULL;


--
-- Name: alerta fk_alerta_nodo; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.alerta
    ADD CONSTRAINT fk_alerta_nodo FOREIGN KEY (ale_nod_id) REFERENCES public.nodo(nod_id) ON DELETE RESTRICT;


--
-- Name: detalle_lectura fk_detalle_sensor_parametro; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.detalle_lectura
    ADD CONSTRAINT fk_detalle_sensor_parametro FOREIGN KEY (det_senpar_id, det_par_id) REFERENCES public.sensor_parametro(senpar_id, senpar_par_id) ON DELETE RESTRICT;


--
-- Name: dispositivo_usuario fk_dispositivo_usuario; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.dispositivo_usuario
    ADD CONSTRAINT fk_dispositivo_usuario FOREIGN KEY (dis_usr_id) REFERENCES public.usuario(usr_id) ON DELETE CASCADE;


--
-- Name: lectura fk_lectura_nodo; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.lectura
    ADD CONSTRAINT fk_lectura_nodo FOREIGN KEY (lec_nod_id) REFERENCES public.nodo(nod_id) ON DELETE RESTRICT;


--
-- Name: nodo fk_nodo_humedal; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.nodo
    ADD CONSTRAINT fk_nodo_humedal FOREIGN KEY (nod_hum_id) REFERENCES public.humedal(hum_id) ON DELETE RESTRICT;


--
-- Name: prediccion_lectura fk_prediccion_lectura; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.prediccion_lectura
    ADD CONSTRAINT fk_prediccion_lectura FOREIGN KEY (pre_lectura_ref_id) REFERENCES public.lectura(lec_id) ON DELETE SET NULL;


--
-- Name: prediccion_lectura fk_prediccion_modelo; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.prediccion_lectura
    ADD CONSTRAINT fk_prediccion_modelo FOREIGN KEY (pre_mod_id) REFERENCES public.modelo_ml(mod_id) ON DELETE RESTRICT;


--
-- Name: prediccion_lectura fk_prediccion_nodo; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.prediccion_lectura
    ADD CONSTRAINT fk_prediccion_nodo FOREIGN KEY (pre_nod_id) REFERENCES public.nodo(nod_id) ON DELETE RESTRICT;


--
-- Name: sensor fk_sensor_nodo; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.sensor
    ADD CONSTRAINT fk_sensor_nodo FOREIGN KEY (sen_nod_id) REFERENCES public.nodo(nod_id) ON DELETE RESTRICT;


--
-- Name: usuario fk_usuario_rol; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.usuario
    ADD CONSTRAINT fk_usuario_rol FOREIGN KEY (usr_rol_id) REFERENCES public.rol(rol_id) ON DELETE RESTRICT;


--
-- Name: nodo nodo_nod_con_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.nodo
    ADD CONSTRAINT nodo_nod_con_id_fkey FOREIGN KEY (nod_con_id) REFERENCES public.contenedor(con_id) ON DELETE RESTRICT;


--
-- Name: sensor_parametro sensor_parametro_senpar_par_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.sensor_parametro
    ADD CONSTRAINT sensor_parametro_senpar_par_id_fkey FOREIGN KEY (senpar_par_id) REFERENCES public.parametro(par_id) ON DELETE RESTRICT;


--
-- Name: sensor_parametro sensor_parametro_senpar_sen_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.sensor_parametro
    ADD CONSTRAINT sensor_parametro_senpar_sen_id_fkey FOREIGN KEY (senpar_sen_id) REFERENCES public.sensor(sen_id) ON DELETE RESTRICT;


--
-- PostgreSQL database dump complete
--

\unrestrict eYfiX59W4uLn4JKExCv0cMoOacEnYDkSY9AHafRNojgGVAlNeop45UW3yOK1brM

