--
-- PostgreSQL database dump
--

\restrict EcJxVcCMe9D4TlDciKzC6SHjydkc9RaqknEcojmZPhOlNW89zfR82eCcSd0h01Q

-- Dumped from database version 18.6
-- Dumped by pg_dump version 18.6

-- Started on 2026-12-23 23:21:12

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
-- TOC entry 233 (class 1255 OID 16577)
-- Name: close_appointment(integer, character varying); Type: PROCEDURE; Schema: public; Owner: postgres
--

CREATE PROCEDURE public.close_appointment(IN p_appointment_id integer, IN p_payment_method character varying)
    LANGUAGE plpgsql
    AS $$
BEGIN
    IF NOT EXISTS (SELECT 1 FROM Appointments WHERE appointment_id = p_appointment_id) THEN
        RAISE EXCEPTION 'Запись с ID % не найдена', p_appointment_id;
    END IF;

    UPDATE Appointments
    SET payment_status = 'Оплачено',
        payment_method = p_payment_method
    WHERE appointment_id = p_appointment_id;
END;
$$;


ALTER PROCEDURE public.close_appointment(IN p_appointment_id integer, IN p_payment_method character varying) OWNER TO postgres;

--
-- TOC entry 234 (class 1255 OID 16588)
-- Name: log_service_price_change(); Type: FUNCTION; Schema: public; Owner: postgres
--

CREATE FUNCTION public.log_service_price_change() RETURNS trigger
    LANGUAGE plpgsql
    AS $$
BEGIN
    IF NEW.price <> OLD.price THEN
        INSERT INTO Price_Audit_Log (service_id, service_name, old_price, new_price)
        VALUES (OLD.service_id, OLD.service_name, OLD.price, NEW.price);
    END IF;
    RETURN NEW;
END;
$$;


ALTER FUNCTION public.log_service_price_change() OWNER TO postgres;

SET default_tablespace = '';

SET default_table_access_method = heap;

--
-- TOC entry 229 (class 1259 OID 16552)
-- Name: appointment_details; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.appointment_details (
    appointment_id integer NOT NULL,
    service_id integer NOT NULL,
    quantity integer DEFAULT 1 NOT NULL,
    actual_price numeric(10,2) NOT NULL
);


ALTER TABLE public.appointment_details OWNER TO postgres;

--
-- TOC entry 228 (class 1259 OID 16530)
-- Name: appointments; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.appointments (
    appointment_id integer NOT NULL,
    client_id integer NOT NULL,
    employee_id integer NOT NULL,
    appointment_datetime timestamp without time zone NOT NULL,
    payment_status character varying(20) DEFAULT 'Ожидается'::character varying NOT NULL,
    payment_method character varying(30)
);


ALTER TABLE public.appointments OWNER TO postgres;

--
-- TOC entry 227 (class 1259 OID 16529)
-- Name: appointments_appointment_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.appointments_appointment_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.appointments_appointment_id_seq OWNER TO postgres;

--
-- TOC entry 4990 (class 0 OID 0)
-- Dependencies: 227
-- Name: appointments_appointment_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.appointments_appointment_id_seq OWNED BY public.appointments.appointment_id;


--
-- TOC entry 224 (class 1259 OID 16506)
-- Name: clients; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.clients (
    client_id integer NOT NULL,
    first_name character varying(50) NOT NULL,
    last_name character varying(50) NOT NULL,
    phone character varying(20) NOT NULL,
    email character varying(100)
);


ALTER TABLE public.clients OWNER TO postgres;

--
-- TOC entry 223 (class 1259 OID 16505)
-- Name: clients_client_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.clients_client_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.clients_client_id_seq OWNER TO postgres;

--
-- TOC entry 4993 (class 0 OID 0)
-- Dependencies: 223
-- Name: clients_client_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.clients_client_id_seq OWNED BY public.clients.client_id;


--
-- TOC entry 222 (class 1259 OID 16489)
-- Name: employees; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.employees (
    employee_id integer NOT NULL,
    first_name character varying(50) NOT NULL,
    last_name character varying(50) NOT NULL,
    phone character varying(20) NOT NULL,
    position_id integer NOT NULL
);


ALTER TABLE public.employees OWNER TO postgres;

--
-- TOC entry 221 (class 1259 OID 16488)
-- Name: employees_employee_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.employees_employee_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.employees_employee_id_seq OWNER TO postgres;

--
-- TOC entry 4996 (class 0 OID 0)
-- Dependencies: 221
-- Name: employees_employee_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.employees_employee_id_seq OWNED BY public.employees.employee_id;


--
-- TOC entry 220 (class 1259 OID 16480)
-- Name: positions; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.positions (
    position_id integer NOT NULL,
    position_name character varying(100) NOT NULL
);


ALTER TABLE public.positions OWNER TO postgres;

--
-- TOC entry 219 (class 1259 OID 16479)
-- Name: positions_position_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.positions_position_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.positions_position_id_seq OWNER TO postgres;

--
-- TOC entry 4999 (class 0 OID 0)
-- Dependencies: 219
-- Name: positions_position_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.positions_position_id_seq OWNED BY public.positions.position_id;


--
-- TOC entry 232 (class 1259 OID 16579)
-- Name: price_audit_log; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.price_audit_log (
    log_id integer NOT NULL,
    service_id integer NOT NULL,
    service_name character varying(150),
    old_price numeric(10,2),
    new_price numeric(10,2),
    changed_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP
);


ALTER TABLE public.price_audit_log OWNER TO postgres;

--
-- TOC entry 231 (class 1259 OID 16578)
-- Name: price_audit_log_log_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.price_audit_log_log_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.price_audit_log_log_id_seq OWNER TO postgres;

--
-- TOC entry 5002 (class 0 OID 0)
-- Dependencies: 231
-- Name: price_audit_log_log_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.price_audit_log_log_id_seq OWNED BY public.price_audit_log.log_id;


--
-- TOC entry 226 (class 1259 OID 16519)
-- Name: services; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.services (
    service_id integer NOT NULL,
    service_name character varying(150) NOT NULL,
    price numeric(10,2) NOT NULL,
    duration_min integer NOT NULL
);


ALTER TABLE public.services OWNER TO postgres;

--
-- TOC entry 225 (class 1259 OID 16518)
-- Name: services_service_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.services_service_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.services_service_id_seq OWNER TO postgres;

--
-- TOC entry 5005 (class 0 OID 0)
-- Dependencies: 225
-- Name: services_service_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.services_service_id_seq OWNED BY public.services.service_id;


--
-- TOC entry 230 (class 1259 OID 16572)
-- Name: v_admin_schedule; Type: VIEW; Schema: public; Owner: postgres
--

CREATE VIEW public.v_admin_schedule AS
 SELECT a.appointment_id,
    a.appointment_datetime,
    (((c.first_name)::text || ' '::text) || (c.last_name)::text) AS client_name,
    c.phone AS client_phone,
    (((e.first_name)::text || ' '::text) || (e.last_name)::text) AS barber_name,
    p.position_name,
    a.payment_status,
    COALESCE(a.payment_method, 'Не указан'::character varying) AS payment_method
   FROM (((public.appointments a
     JOIN public.clients c ON ((a.client_id = c.client_id)))
     JOIN public.employees e ON ((a.employee_id = e.employee_id)))
     JOIN public.positions p ON ((e.position_id = p.position_id)));


ALTER VIEW public.v_admin_schedule OWNER TO postgres;

--
-- TOC entry 4794 (class 2604 OID 16533)
-- Name: appointments appointment_id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.appointments ALTER COLUMN appointment_id SET DEFAULT nextval('public.appointments_appointment_id_seq'::regclass);


--
-- TOC entry 4792 (class 2604 OID 16509)
-- Name: clients client_id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.clients ALTER COLUMN client_id SET DEFAULT nextval('public.clients_client_id_seq'::regclass);


--
-- TOC entry 4791 (class 2604 OID 16492)
-- Name: employees employee_id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.employees ALTER COLUMN employee_id SET DEFAULT nextval('public.employees_employee_id_seq'::regclass);


--
-- TOC entry 4790 (class 2604 OID 16483)
-- Name: positions position_id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.positions ALTER COLUMN position_id SET DEFAULT nextval('public.positions_position_id_seq'::regclass);


--
-- TOC entry 4797 (class 2604 OID 16582)
-- Name: price_audit_log log_id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.price_audit_log ALTER COLUMN log_id SET DEFAULT nextval('public.price_audit_log_log_id_seq'::regclass);


--
-- TOC entry 4793 (class 2604 OID 16522)
-- Name: services service_id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.services ALTER COLUMN service_id SET DEFAULT nextval('public.services_service_id_seq'::regclass);


--
-- TOC entry 4979 (class 0 OID 16552)
-- Dependencies: 229
-- Data for Name: appointment_details; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.appointment_details (appointment_id, service_id, quantity, actual_price) FROM stdin;
1	1	1	1800.00
1	3	1	1200.00
2	2	1	900.00
3	5	1	2600.00
3	10	1	800.00
4	1	1	1800.00
5	4	1	1500.00
6	1	1	1800.00
6	8	1	1100.00
7	5	1	2600.00
7	7	1	600.00
8	6	1	1300.00
9	1	1	1800.00
10	3	1	1200.00
11	5	1	2600.00
12	1	1	1800.00
\.


--
-- TOC entry 4978 (class 0 OID 16530)
-- Dependencies: 228
-- Data for Name: appointments; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.appointments (appointment_id, client_id, employee_id, appointment_datetime, payment_status, payment_method) FROM stdin;
1	1	1	2026-11-10 10:00:00	Оплачено	Карта
2	2	2	2026-11-10 11:30:00	Оплачено	Наличные
3	3	3	2026-11-10 13:00:00	Оплачено	Карта
4	4	1	2026-11-11 10:00:00	Оплачено	Карта
5	5	4	2026-11-11 14:00:00	Оплачено	Наличные
6	6	6	2026-11-12 12:00:00	Оплачено	Карта
7	1	3	2026-11-13 15:00:00	Оплачено	Карта
8	7	5	2026-11-14 11:00:00	Оплачено	Наличные
9	8	2	2026-11-15 16:30:00	Оплачено	Карта
10	9	9	2026-11-16 18:00:00	Оплачено	Карта
12	11	3	2026-11-17 14:00:00	Ожидается	\N
11	10	1	2026-11-17 12:00:00	Оплачено	Карта
\.


--
-- TOC entry 4974 (class 0 OID 16506)
-- Dependencies: 224
-- Data for Name: clients; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.clients (client_id, first_name, last_name, phone, email) FROM stdin;
1	Сергей	Петров	+79232000001	petrov@mail.ru
2	Андрей	Сидоров	+79232000002	sidorov@gmail.com
3	Олег	Кузнецов	+79232000003	kuznetsov@yandex.ru
4	Павел	Зайцев	+79232000004	\N
5	Виктор	Павлов	+79232000005	pavlov_v@mail.ru
6	Антон	Семенов	+79232000006	semenov@gmail.com
7	Владимир	Голубев	+79232000007	\N
8	Константин	Виноградов	+79232000008	vinogradov@yandex.ru
9	Тимур	Богданов	+79232000009	timur.b@mail.ru
10	Руслан	Воробьев	+79232000010	vorobev@gmail.com
11	Станислав	Филиппов	+79232000011	\N
12	Георгий	Марков	+79232000012	markov_g@yandex.ru
\.


--
-- TOC entry 4972 (class 0 OID 16489)
-- Dependencies: 222
-- Data for Name: employees; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.employees (employee_id, first_name, last_name, phone, position_id) FROM stdin;
1	Алексей	Смирнов	+79131110101	3
2	Дмитрий	Иванов	+79131110102	2
3	Максим	Козлов	+79131110103	1
4	Артем	Новиков	+79131110104	2
5	Егор	Морозов	+79131110105	1
6	Кирилл	Волков	+79131110106	3
7	Илья	Соколов	+79131110107	2
8	Никита	Лебедев	+79131110108	1
9	Роман	Попов	+79131110109	3
10	Денис	Васильев	+79131110110	2
\.


--
-- TOC entry 4970 (class 0 OID 16480)
-- Dependencies: 220
-- Data for Name: positions; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.positions (position_id, position_name) FROM stdin;
1	Младший барбер
2	Барбер
3	Топ-барбер
\.


--
-- TOC entry 4981 (class 0 OID 16579)
-- Dependencies: 232
-- Data for Name: price_audit_log; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.price_audit_log (log_id, service_id, service_name, old_price, new_price, changed_at) FROM stdin;
1	1	Мужская стрижка	1800.00	2000.00	2026-12-10 22:39:21.550889
\.


--
-- TOC entry 4976 (class 0 OID 16519)
-- Dependencies: 226
-- Data for Name: services; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.services (service_id, service_name, price, duration_min) FROM stdin;
2	Стрижка машинкой (одна насадка)	900.00	30
3	Моделирование бороды	1200.00	45
4	Королевское бритье	1500.00	45
5	Комплекс: Стрижка + Борода	2600.00	90
6	Детская стрижка (до 12 лет)	1300.00	45
7	Укладка волос стайлингом	600.00	20
8	Камуфляж седины (борода)	1100.00	30
9	Камуфляж седины (голова)	1600.00	45
10	Черная маска для лица (уход)	800.00	25
1	Мужская стрижка	2000.00	60
\.


--
-- TOC entry 5008 (class 0 OID 0)
-- Dependencies: 227
-- Name: appointments_appointment_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.appointments_appointment_id_seq', 12, true);


--
-- TOC entry 5009 (class 0 OID 0)
-- Dependencies: 223
-- Name: clients_client_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.clients_client_id_seq', 12, true);


--
-- TOC entry 5010 (class 0 OID 0)
-- Dependencies: 221
-- Name: employees_employee_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.employees_employee_id_seq', 10, true);


--
-- TOC entry 5011 (class 0 OID 0)
-- Dependencies: 219
-- Name: positions_position_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.positions_position_id_seq', 3, true);


--
-- TOC entry 5012 (class 0 OID 0)
-- Dependencies: 231
-- Name: price_audit_log_log_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.price_audit_log_log_id_seq', 1, true);


--
-- TOC entry 5013 (class 0 OID 0)
-- Dependencies: 225
-- Name: services_service_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.services_service_id_seq', 10, true);


--
-- TOC entry 4812 (class 2606 OID 16561)
-- Name: appointment_details appointment_details_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.appointment_details
    ADD CONSTRAINT appointment_details_pkey PRIMARY KEY (appointment_id, service_id);


--
-- TOC entry 4810 (class 2606 OID 16541)
-- Name: appointments appointments_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.appointments
    ADD CONSTRAINT appointments_pkey PRIMARY KEY (appointment_id);


--
-- TOC entry 4804 (class 2606 OID 16517)
-- Name: clients clients_phone_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.clients
    ADD CONSTRAINT clients_phone_key UNIQUE (phone);


--
-- TOC entry 4806 (class 2606 OID 16515)
-- Name: clients clients_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.clients
    ADD CONSTRAINT clients_pkey PRIMARY KEY (client_id);


--
-- TOC entry 4802 (class 2606 OID 16499)
-- Name: employees employees_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.employees
    ADD CONSTRAINT employees_pkey PRIMARY KEY (employee_id);


--
-- TOC entry 4800 (class 2606 OID 16487)
-- Name: positions positions_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.positions
    ADD CONSTRAINT positions_pkey PRIMARY KEY (position_id);


--
-- TOC entry 4814 (class 2606 OID 16587)
-- Name: price_audit_log price_audit_log_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.price_audit_log
    ADD CONSTRAINT price_audit_log_pkey PRIMARY KEY (log_id);


--
-- TOC entry 4808 (class 2606 OID 16528)
-- Name: services services_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.services
    ADD CONSTRAINT services_pkey PRIMARY KEY (service_id);


--
-- TOC entry 4820 (class 2620 OID 16589)
-- Name: services trg_audit_service_price; Type: TRIGGER; Schema: public; Owner: postgres
--

CREATE TRIGGER trg_audit_service_price AFTER UPDATE ON public.services FOR EACH ROW EXECUTE FUNCTION public.log_service_price_change();


--
-- TOC entry 4818 (class 2606 OID 16562)
-- Name: appointment_details appointment_details_appointment_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.appointment_details
    ADD CONSTRAINT appointment_details_appointment_id_fkey FOREIGN KEY (appointment_id) REFERENCES public.appointments(appointment_id) ON DELETE CASCADE;


--
-- TOC entry 4819 (class 2606 OID 16567)
-- Name: appointment_details appointment_details_service_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.appointment_details
    ADD CONSTRAINT appointment_details_service_id_fkey FOREIGN KEY (service_id) REFERENCES public.services(service_id) ON DELETE RESTRICT;


--
-- TOC entry 4816 (class 2606 OID 16542)
-- Name: appointments appointments_client_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.appointments
    ADD CONSTRAINT appointments_client_id_fkey FOREIGN KEY (client_id) REFERENCES public.clients(client_id) ON DELETE CASCADE;


--
-- TOC entry 4817 (class 2606 OID 16547)
-- Name: appointments appointments_employee_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.appointments
    ADD CONSTRAINT appointments_employee_id_fkey FOREIGN KEY (employee_id) REFERENCES public.employees(employee_id) ON DELETE RESTRICT;


--
-- TOC entry 4815 (class 2606 OID 16500)
-- Name: employees employees_position_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.employees
    ADD CONSTRAINT employees_position_id_fkey FOREIGN KEY (position_id) REFERENCES public.positions(position_id) ON DELETE RESTRICT;


--
-- TOC entry 4987 (class 0 OID 0)
-- Dependencies: 5
-- Name: SCHEMA public; Type: ACL; Schema: -; Owner: pg_database_owner
--

GRANT USAGE ON SCHEMA public TO barber_admin;
GRANT USAGE ON SCHEMA public TO barber_operator;


--
-- TOC entry 4988 (class 0 OID 0)
-- Dependencies: 229
-- Name: TABLE appointment_details; Type: ACL; Schema: public; Owner: postgres
--

GRANT ALL ON TABLE public.appointment_details TO barber_admin;
GRANT SELECT,INSERT,UPDATE ON TABLE public.appointment_details TO barber_operator;


--
-- TOC entry 4989 (class 0 OID 0)
-- Dependencies: 228
-- Name: TABLE appointments; Type: ACL; Schema: public; Owner: postgres
--

GRANT ALL ON TABLE public.appointments TO barber_admin;
GRANT SELECT,INSERT,UPDATE ON TABLE public.appointments TO barber_operator;


--
-- TOC entry 4991 (class 0 OID 0)
-- Dependencies: 227
-- Name: SEQUENCE appointments_appointment_id_seq; Type: ACL; Schema: public; Owner: postgres
--

GRANT ALL ON SEQUENCE public.appointments_appointment_id_seq TO barber_admin;
GRANT SELECT,USAGE ON SEQUENCE public.appointments_appointment_id_seq TO barber_operator;


--
-- TOC entry 4992 (class 0 OID 0)
-- Dependencies: 224
-- Name: TABLE clients; Type: ACL; Schema: public; Owner: postgres
--

GRANT ALL ON TABLE public.clients TO barber_admin;
GRANT SELECT,INSERT,UPDATE ON TABLE public.clients TO barber_operator;


--
-- TOC entry 4994 (class 0 OID 0)
-- Dependencies: 223
-- Name: SEQUENCE clients_client_id_seq; Type: ACL; Schema: public; Owner: postgres
--

GRANT ALL ON SEQUENCE public.clients_client_id_seq TO barber_admin;
GRANT SELECT,USAGE ON SEQUENCE public.clients_client_id_seq TO barber_operator;


--
-- TOC entry 4995 (class 0 OID 0)
-- Dependencies: 222
-- Name: TABLE employees; Type: ACL; Schema: public; Owner: postgres
--

GRANT ALL ON TABLE public.employees TO barber_admin;
GRANT SELECT ON TABLE public.employees TO barber_operator;


--
-- TOC entry 4997 (class 0 OID 0)
-- Dependencies: 221
-- Name: SEQUENCE employees_employee_id_seq; Type: ACL; Schema: public; Owner: postgres
--

GRANT ALL ON SEQUENCE public.employees_employee_id_seq TO barber_admin;
GRANT SELECT,USAGE ON SEQUENCE public.employees_employee_id_seq TO barber_operator;


--
-- TOC entry 4998 (class 0 OID 0)
-- Dependencies: 220
-- Name: TABLE positions; Type: ACL; Schema: public; Owner: postgres
--

GRANT ALL ON TABLE public.positions TO barber_admin;
GRANT SELECT ON TABLE public.positions TO barber_operator;


--
-- TOC entry 5000 (class 0 OID 0)
-- Dependencies: 219
-- Name: SEQUENCE positions_position_id_seq; Type: ACL; Schema: public; Owner: postgres
--

GRANT ALL ON SEQUENCE public.positions_position_id_seq TO barber_admin;
GRANT SELECT,USAGE ON SEQUENCE public.positions_position_id_seq TO barber_operator;


--
-- TOC entry 5001 (class 0 OID 0)
-- Dependencies: 232
-- Name: TABLE price_audit_log; Type: ACL; Schema: public; Owner: postgres
--

GRANT ALL ON TABLE public.price_audit_log TO barber_admin;
GRANT SELECT ON TABLE public.price_audit_log TO barber_operator;


--
-- TOC entry 5003 (class 0 OID 0)
-- Dependencies: 231
-- Name: SEQUENCE price_audit_log_log_id_seq; Type: ACL; Schema: public; Owner: postgres
--

GRANT ALL ON SEQUENCE public.price_audit_log_log_id_seq TO barber_admin;
GRANT SELECT,USAGE ON SEQUENCE public.price_audit_log_log_id_seq TO barber_operator;


--
-- TOC entry 5004 (class 0 OID 0)
-- Dependencies: 226
-- Name: TABLE services; Type: ACL; Schema: public; Owner: postgres
--

GRANT ALL ON TABLE public.services TO barber_admin;
GRANT SELECT ON TABLE public.services TO barber_operator;


--
-- TOC entry 5006 (class 0 OID 0)
-- Dependencies: 225
-- Name: SEQUENCE services_service_id_seq; Type: ACL; Schema: public; Owner: postgres
--

GRANT ALL ON SEQUENCE public.services_service_id_seq TO barber_admin;
GRANT SELECT,USAGE ON SEQUENCE public.services_service_id_seq TO barber_operator;


--
-- TOC entry 5007 (class 0 OID 0)
-- Dependencies: 230
-- Name: TABLE v_admin_schedule; Type: ACL; Schema: public; Owner: postgres
--

GRANT ALL ON TABLE public.v_admin_schedule TO barber_admin;
GRANT SELECT ON TABLE public.v_admin_schedule TO barber_operator;


-- Completed on 2026-12-23 23:21:12

--
-- PostgreSQL database dump complete
--

\unrestrict EcJxVcCMe9D4TlDciKzC6SHjydkc9RaqknEcojmZPhOlNW89zfR82eCcSd0h01Q

