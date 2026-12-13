--
-- PostgreSQL database dump
--

\restrict pCadcmkgm2znAjctm4kGClqgqggBwwgGWnct8yrg00tw038K2YcJ5p8iJcNOA70

-- Dumped from database version 17.12
-- Dumped by pg_dump version 17.12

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
-- Name: admin_action_audit_append_only(); Type: FUNCTION; Schema: public; Owner: cdo
--

CREATE FUNCTION public.admin_action_audit_append_only() RETURNS trigger
    LANGUAGE plpgsql
    AS $$
begin
    raise exception 'admin_action_audit is append-only: % is not allowed', tg_op
        using errcode = 'insufficient_privilege';
end;
$$;


ALTER FUNCTION public.admin_action_audit_append_only() OWNER TO cdo;

--
-- Name: crm_append_only(); Type: FUNCTION; Schema: public; Owner: cdo
--

CREATE FUNCTION public.crm_append_only() RETURNS trigger
    LANGUAGE plpgsql
    AS $$
begin
    raise exception '% is append-only: % is not allowed', tg_table_name, tg_op
        using errcode = 'insufficient_privilege';
end;
$$;


ALTER FUNCTION public.crm_append_only() OWNER TO cdo;

--
-- Name: demand_append_only(); Type: FUNCTION; Schema: public; Owner: cdo
--

CREATE FUNCTION public.demand_append_only() RETURNS trigger
    LANGUAGE plpgsql
    AS $$
begin
    raise exception '% is append-only: % is not allowed', tg_table_name, tg_op
        using errcode = 'insufficient_privilege';
end;
$$;


ALTER FUNCTION public.demand_append_only() OWNER TO cdo;

--
-- Name: recovery_event_append_only(); Type: FUNCTION; Schema: public; Owner: cdo
--

CREATE FUNCTION public.recovery_event_append_only() RETURNS trigger
    LANGUAGE plpgsql
    AS $$
begin
    raise exception 'recovery_event is append-only: % is not allowed', tg_op
        using errcode = 'insufficient_privilege';
end;
$$;


ALTER FUNCTION public.recovery_event_append_only() OWNER TO cdo;

SET default_tablespace = '';

SET default_table_access_method = heap;

--
-- Name: access_audit; Type: TABLE; Schema: public; Owner: cdo
--

CREATE TABLE public.access_audit (
    id bigint NOT NULL,
    actor_id uuid NOT NULL,
    action text NOT NULL,
    target_type text NOT NULL,
    target_id uuid NOT NULL,
    before_data text,
    after_data text,
    at timestamp with time zone DEFAULT now() NOT NULL
);


ALTER TABLE public.access_audit OWNER TO cdo;

--
-- Name: access_audit_id_seq; Type: SEQUENCE; Schema: public; Owner: cdo
--

ALTER TABLE public.access_audit ALTER COLUMN id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.access_audit_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: access_profile; Type: TABLE; Schema: public; Owner: cdo
--

CREATE TABLE public.access_profile (
    id uuid NOT NULL,
    name text NOT NULL,
    description text DEFAULT ''::text NOT NULL,
    own_turmas_only boolean DEFAULT false NOT NULL,
    version integer DEFAULT 0 NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL
);


ALTER TABLE public.access_profile OWNER TO cdo;

--
-- Name: access_profile_permission; Type: TABLE; Schema: public; Owner: cdo
--

CREATE TABLE public.access_profile_permission (
    profile_id uuid NOT NULL,
    permission text NOT NULL,
    CONSTRAINT ck_access_profile_permission CHECK ((permission = ANY (ARRAY['overview.view'::text, 'courses.view'::text, 'courses.manage'::text, 'courses.delete'::text, 'turmas.view'::text, 'turmas.attendance'::text, 'turmas.manage'::text, 'turmas.enroll'::text, 'tuition.view'::text, 'tuition.manage'::text, 'products.view'::text, 'products.manage'::text, 'products.delete'::text, 'categories.view'::text, 'categories.manage'::text, 'coupons.view'::text, 'coupons.manage'::text, 'orders.view'::text, 'orders.change_status'::text, 'students.view'::text, 'finance.view'::text, 'customers.contact_data'::text, 'recovery.view'::text, 'recovery.contact'::text, 'recovery.assign'::text, 'whatsapp.manage'::text, 'inbox.view'::text, 'leads.view'::text, 'leads.manage'::text, 'demand.view'::text, 'demand.manage'::text, 'demand.columns'::text])))
);


ALTER TABLE public.access_profile_permission OWNER TO cdo;

--
-- Name: admin_action_audit; Type: TABLE; Schema: public; Owner: cdo
--

CREATE TABLE public.admin_action_audit (
    id bigint NOT NULL,
    actor_id uuid NOT NULL,
    action text NOT NULL,
    target_type text NOT NULL,
    target_id uuid,
    metadata jsonb DEFAULT '{}'::jsonb NOT NULL,
    at timestamp with time zone DEFAULT now() NOT NULL,
    CONSTRAINT ck_admin_action_audit_action CHECK ((action = ANY (ARRAY['customer_viewed'::text, 'contact_revealed'::text, 'whatsapp_opened'::text, 'outcome_registered'::text, 'assignment_changed'::text, 'settings_changed'::text, 'whatsapp_connected'::text, 'whatsapp_disconnected'::text, 'inbox_conversation_viewed'::text, 'demand_column_changed'::text]))),
    CONSTRAINT ck_admin_action_audit_metadata CHECK ((jsonb_typeof(metadata) = 'object'::text)),
    CONSTRAINT ck_admin_action_audit_target_type CHECK (((length(target_type) >= 1) AND (length(target_type) <= 40)))
);


ALTER TABLE public.admin_action_audit OWNER TO cdo;

--
-- Name: admin_action_audit_id_seq; Type: SEQUENCE; Schema: public; Owner: cdo
--

ALTER TABLE public.admin_action_audit ALTER COLUMN id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.admin_action_audit_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: app_user; Type: TABLE; Schema: public; Owner: cdo
--

CREATE TABLE public.app_user (
    id uuid NOT NULL,
    name text NOT NULL,
    email text NOT NULL,
    password_hash text NOT NULL,
    role text DEFAULT 'STUDENT'::text NOT NULL,
    phone text,
    city text,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    access_profile_id uuid,
    active boolean DEFAULT true NOT NULL,
    must_change_password boolean DEFAULT false NOT NULL,
    last_login_at timestamp with time zone,
    phone_e164 text,
    CONSTRAINT ck_app_user_email_lower CHECK ((email = lower(email))),
    CONSTRAINT ck_app_user_phone_e164 CHECK ((phone_e164 ~ '^\+55[0-9]{10,11}$'::text)),
    CONSTRAINT ck_app_user_role CHECK ((role = ANY (ARRAY['STUDENT'::text, 'INSTRUCTOR'::text, 'STAFF'::text, 'ADMIN'::text]))),
    CONSTRAINT ck_app_user_staff_profile CHECK (((role <> 'STAFF'::text) OR (access_profile_id IS NOT NULL)))
);


ALTER TABLE public.app_user OWNER TO cdo;

--
-- Name: attendance; Type: TABLE; Schema: public; Owner: cdo
--

CREATE TABLE public.attendance (
    encounter_id uuid NOT NULL,
    enrollment_id uuid NOT NULL,
    status text NOT NULL,
    note text,
    marked_by uuid NOT NULL,
    marked_at timestamp with time zone DEFAULT now() NOT NULL,
    CONSTRAINT ck_attendance_status CHECK ((status = ANY (ARRAY['presente'::text, 'ausente'::text, 'justificada'::text])))
);


ALTER TABLE public.attendance OWNER TO cdo;

--
-- Name: attendance_audit; Type: TABLE; Schema: public; Owner: cdo
--

CREATE TABLE public.attendance_audit (
    id bigint NOT NULL,
    encounter_id uuid NOT NULL,
    enrollment_id uuid NOT NULL,
    previous_status text,
    new_status text NOT NULL,
    previous_note text,
    new_note text,
    changed_by uuid NOT NULL,
    changed_at timestamp with time zone DEFAULT now() NOT NULL
);


ALTER TABLE public.attendance_audit OWNER TO cdo;

--
-- Name: attendance_audit_id_seq; Type: SEQUENCE; Schema: public; Owner: cdo
--

ALTER TABLE public.attendance_audit ALTER COLUMN id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.attendance_audit_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: cart; Type: TABLE; Schema: public; Owner: cdo
--

CREATE TABLE public.cart (
    id uuid NOT NULL,
    user_id uuid NOT NULL,
    status text DEFAULT 'aberto'::text NOT NULL,
    last_activity_at timestamp with time zone DEFAULT now() NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    CONSTRAINT cart_status_check CHECK ((status = ANY (ARRAY['aberto'::text, 'abandonado'::text, 'convertido'::text])))
);


ALTER TABLE public.cart OWNER TO cdo;

--
-- Name: cart_item; Type: TABLE; Schema: public; Owner: cdo
--

CREATE TABLE public.cart_item (
    id uuid NOT NULL,
    cart_id uuid NOT NULL,
    kind text NOT NULL,
    ref_id uuid NOT NULL,
    plan_id uuid,
    turma_id uuid,
    qty integer DEFAULT 1 NOT NULL,
    added_at timestamp with time zone DEFAULT now() NOT NULL,
    CONSTRAINT cart_item_kind_check CHECK ((kind = ANY (ARRAY['course'::text, 'product'::text]))),
    CONSTRAINT cart_item_qty_check CHECK (((qty >= 1) AND (qty <= 99)))
);


ALTER TABLE public.cart_item OWNER TO cdo;

--
-- Name: category; Type: TABLE; Schema: public; Owner: cdo
--

CREATE TABLE public.category (
    id uuid NOT NULL,
    name text NOT NULL,
    description text DEFAULT ''::text NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL
);


ALTER TABLE public.category OWNER TO cdo;

--
-- Name: contact_log; Type: TABLE; Schema: public; Owner: cdo
--

CREATE TABLE public.contact_log (
    id uuid NOT NULL,
    user_id uuid NOT NULL,
    actor_id uuid NOT NULL,
    channel text DEFAULT 'whatsapp'::text NOT NULL,
    result text NOT NULL,
    note text,
    at timestamp with time zone DEFAULT now() NOT NULL,
    CONSTRAINT contact_log_channel_check CHECK ((channel = ANY (ARRAY['whatsapp'::text, 'email'::text, 'telefone'::text]))),
    CONSTRAINT contact_log_result_check CHECK ((result = ANY (ARRAY['nao_contatado'::text, 'contato_realizado'::text, 'aguardando_resposta'::text, 'compra_recuperada'::text, 'oportunidade_perdida'::text])))
);


ALTER TABLE public.contact_log OWNER TO cdo;

--
-- Name: coupon; Type: TABLE; Schema: public; Owner: cdo
--

CREATE TABLE public.coupon (
    id uuid NOT NULL,
    code text NOT NULL,
    kind text NOT NULL,
    value integer NOT NULL,
    active boolean DEFAULT true NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    valid_from timestamp with time zone,
    valid_until timestamp with time zone,
    max_uses integer,
    max_uses_per_user integer,
    min_purchase_cents integer,
    scope text DEFAULT 'geral'::text NOT NULL,
    scope_course_id uuid,
    scope_product_id uuid,
    CONSTRAINT ck_coupon_code_upper CHECK ((code = upper(code))),
    CONSTRAINT ck_coupon_kind CHECK ((kind = ANY (ARRAY['percent'::text, 'fixed'::text]))),
    CONSTRAINT ck_coupon_max_uses CHECK (((max_uses IS NULL) OR (max_uses > 0))),
    CONSTRAINT ck_coupon_max_uses_per_user CHECK (((max_uses_per_user IS NULL) OR (max_uses_per_user > 0))),
    CONSTRAINT ck_coupon_min_purchase CHECK (((min_purchase_cents IS NULL) OR (min_purchase_cents >= 0))),
    CONSTRAINT ck_coupon_scope_ref CHECK ((((scope = 'geral'::text) AND (scope_course_id IS NULL) AND (scope_product_id IS NULL)) OR ((scope = 'curso'::text) AND (scope_course_id IS NOT NULL) AND (scope_product_id IS NULL)) OR ((scope = 'produto'::text) AND (scope_product_id IS NOT NULL) AND (scope_course_id IS NULL)))),
    CONSTRAINT ck_coupon_validity CHECK (((valid_from IS NULL) OR (valid_until IS NULL) OR (valid_from <= valid_until))),
    CONSTRAINT ck_coupon_value CHECK ((((kind = 'percent'::text) AND ((value >= 1) AND (value <= 100))) OR ((kind = 'fixed'::text) AND (value >= 1)))),
    CONSTRAINT coupon_scope_check CHECK ((scope = ANY (ARRAY['geral'::text, 'curso'::text, 'produto'::text])))
);


ALTER TABLE public.coupon OWNER TO cdo;

--
-- Name: coupon_usage; Type: TABLE; Schema: public; Owner: cdo
--

CREATE TABLE public.coupon_usage (
    id uuid NOT NULL,
    coupon_id uuid NOT NULL,
    user_id uuid,
    order_id uuid,
    used_at timestamp with time zone DEFAULT now() NOT NULL
);


ALTER TABLE public.coupon_usage OWNER TO cdo;

--
-- Name: course; Type: TABLE; Schema: public; Owner: cdo
--

CREATE TABLE public.course (
    id uuid NOT NULL,
    slug text NOT NULL,
    title text NOT NULL,
    summary text DEFAULT ''::text NOT NULL,
    description text DEFAULT ''::text NOT NULL,
    category_id uuid NOT NULL,
    level text NOT NULL,
    hours integer NOT NULL,
    benefits text[] DEFAULT '{}'::text[] NOT NULL,
    cover_image text,
    cover_estampa text NOT NULL,
    cover_tone text NOT NULL,
    featured boolean DEFAULT false NOT NULL,
    published boolean DEFAULT false NOT NULL,
    version integer DEFAULT 0 NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    search_text text GENERATED ALWAYS AS (lower(translate(((title || ' '::text) || summary), 'ÁÀÂÃÄáàâãäÉÈÊËéèêëÍÌÎÏíìîïÓÒÔÕÖóòôõöÚÙÛÜúùûüÇçÑñ'::text, 'AAAAAaaaaaEEEEeeeeIIIIiiiiOOOOOoooooUUUUuuuuCcNn'::text))) STORED,
    CONSTRAINT ck_course_hours CHECK ((hours > 0)),
    CONSTRAINT ck_course_level CHECK ((level = ANY (ARRAY['iniciante'::text, 'intermediario'::text, 'todos'::text]))),
    CONSTRAINT ck_course_tone CHECK ((cover_tone = ANY (ARRAY['barro'::text, 'rosa'::text, 'terracota'::text, 'salvia'::text, 'oliva'::text, 'madeira'::text])))
);


ALTER TABLE public.course OWNER TO cdo;

--
-- Name: course_module; Type: TABLE; Schema: public; Owner: cdo
--

CREATE TABLE public.course_module (
    id uuid NOT NULL,
    course_id uuid NOT NULL,
    "position" integer NOT NULL,
    title text NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL
);


ALTER TABLE public.course_module OWNER TO cdo;

--
-- Name: order_number_seq; Type: SEQUENCE; Schema: public; Owner: cdo
--

CREATE SEQUENCE public.order_number_seq
    START WITH 1001
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.order_number_seq OWNER TO cdo;

--
-- Name: customer_order; Type: TABLE; Schema: public; Owner: cdo
--

CREATE TABLE public.customer_order (
    id uuid NOT NULL,
    number bigint DEFAULT nextval('public.order_number_seq'::regclass) NOT NULL,
    user_id uuid NOT NULL,
    customer_name text NOT NULL,
    customer_email text NOT NULL,
    subtotal_cents integer NOT NULL,
    discount_cents integer NOT NULL,
    total_cents integer NOT NULL,
    coupon_code text,
    payment_method text NOT NULL,
    status text NOT NULL,
    idempotency_key text NOT NULL,
    request_hash text NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    CONSTRAINT ck_customer_order_method CHECK ((payment_method = ANY (ARRAY['pix'::text, 'cartao'::text, 'boleto'::text, 'manual'::text]))),
    CONSTRAINT ck_customer_order_money CHECK (((subtotal_cents >= 0) AND (discount_cents >= 0) AND (total_cents >= 0) AND (total_cents = (subtotal_cents - discount_cents)))),
    CONSTRAINT ck_customer_order_status CHECK ((status = ANY (ARRAY['pago'::text, 'aguardando'::text, 'cancelado'::text])))
);


ALTER TABLE public.customer_order OWNER TO cdo;

--
-- Name: demand_card; Type: TABLE; Schema: public; Owner: cdo
--

CREATE TABLE public.demand_card (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    number bigint NOT NULL,
    source text NOT NULL,
    order_id uuid,
    title text NOT NULL,
    type_label text,
    customer_user_id uuid,
    customer_name text,
    items_snapshot jsonb DEFAULT '[]'::jsonb NOT NULL,
    column_id uuid NOT NULL,
    rank text NOT NULL COLLATE pg_catalog."C",
    due_date date,
    assignee_id uuid,
    paid_at timestamp with time zone,
    archived_at timestamp with time zone,
    version integer DEFAULT 0 NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    moved_at timestamp with time zone,
    CONSTRAINT ck_demand_card_customer_name CHECK (((customer_name IS NULL) OR (length(customer_name) <= 120))),
    CONSTRAINT ck_demand_card_items CHECK ((jsonb_typeof(items_snapshot) = 'array'::text)),
    CONSTRAINT ck_demand_card_rank CHECK ((rank ~ '^[a-z]{1,200}$'::text)),
    CONSTRAINT ck_demand_card_source CHECK ((source = ANY (ARRAY['pedido'::text, 'manual'::text]))),
    CONSTRAINT ck_demand_card_source_order CHECK (((source = 'pedido'::text) = (order_id IS NOT NULL))),
    CONSTRAINT ck_demand_card_title CHECK ((((length(btrim(title)) >= 1) AND (length(btrim(title)) <= 120)) AND (length(title) <= 120))),
    CONSTRAINT ck_demand_card_type_label CHECK (((type_label IS NULL) OR (length(type_label) <= 40)))
);


ALTER TABLE public.demand_card OWNER TO cdo;

--
-- Name: demand_card_number_seq; Type: SEQUENCE; Schema: public; Owner: cdo
--

ALTER TABLE public.demand_card ALTER COLUMN number ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.demand_card_number_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: demand_checklist_item; Type: TABLE; Schema: public; Owner: cdo
--

CREATE TABLE public.demand_checklist_item (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    card_id uuid NOT NULL,
    text text NOT NULL,
    done boolean DEFAULT false NOT NULL,
    "position" integer NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    CONSTRAINT ck_demand_checklist_text CHECK ((((length(btrim(text)) >= 1) AND (length(btrim(text)) <= 200)) AND (length(text) <= 200)))
);


ALTER TABLE public.demand_checklist_item OWNER TO cdo;

--
-- Name: demand_column; Type: TABLE; Schema: public; Owner: cdo
--

CREATE TABLE public.demand_column (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    name text NOT NULL,
    "position" integer NOT NULL,
    kind text NOT NULL,
    wip_limit integer,
    archived boolean DEFAULT false NOT NULL,
    version integer DEFAULT 0 NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    CONSTRAINT ck_demand_column_entrada_active CHECK (((kind <> 'entrada'::text) OR (NOT archived))),
    CONSTRAINT ck_demand_column_kind CHECK ((kind = ANY (ARRAY['entrada'::text, 'normal'::text, 'final'::text]))),
    CONSTRAINT ck_demand_column_name CHECK ((((length(btrim(name)) >= 1) AND (length(btrim(name)) <= 40)) AND (length(name) <= 40))),
    CONSTRAINT ck_demand_column_position CHECK (("position" >= 0)),
    CONSTRAINT ck_demand_column_wip CHECK (((wip_limit IS NULL) OR ((wip_limit >= 1) AND (wip_limit <= 999))))
);


ALTER TABLE public.demand_column OWNER TO cdo;

--
-- Name: demand_event; Type: TABLE; Schema: public; Owner: cdo
--

CREATE TABLE public.demand_event (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    card_id uuid NOT NULL,
    type text NOT NULL,
    from_column_id uuid,
    to_column_id uuid,
    actor_id uuid,
    at timestamp with time zone DEFAULT now() NOT NULL,
    CONSTRAINT ck_demand_event_type CHECK ((type = ANY (ARRAY['criado'::text, 'movido'::text, 'alterado'::text, 'arquivado'::text, 'desarquivado'::text])))
);


ALTER TABLE public.demand_event OWNER TO cdo;

--
-- Name: demand_note; Type: TABLE; Schema: public; Owner: cdo
--

CREATE TABLE public.demand_note (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    card_id uuid NOT NULL,
    author_id uuid,
    text text NOT NULL,
    at timestamp with time zone DEFAULT now() NOT NULL,
    CONSTRAINT ck_demand_note_text CHECK ((((length(btrim(text)) >= 1) AND (length(btrim(text)) <= 1000)) AND (length(text) <= 1000)))
);


ALTER TABLE public.demand_note OWNER TO cdo;

--
-- Name: encounter; Type: TABLE; Schema: public; Owner: cdo
--

CREATE TABLE public.encounter (
    id uuid NOT NULL,
    turma_id uuid NOT NULL,
    date date NOT NULL,
    start_time time without time zone NOT NULL,
    end_time time without time zone NOT NULL,
    topic text,
    lesson_id uuid,
    status text DEFAULT 'agendado'::text NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    CONSTRAINT ck_encounter_status CHECK ((status = ANY (ARRAY['agendado'::text, 'realizado'::text, 'cancelado'::text]))),
    CONSTRAINT ck_encounter_time CHECK ((end_time > start_time))
);


ALTER TABLE public.encounter OWNER TO cdo;

--
-- Name: enrollment; Type: TABLE; Schema: public; Owner: cdo
--

CREATE TABLE public.enrollment (
    id uuid NOT NULL,
    user_id uuid NOT NULL,
    course_id uuid NOT NULL,
    plan_id uuid NOT NULL,
    order_id uuid NOT NULL,
    started_at timestamp with time zone DEFAULT now() NOT NULL,
    last_lesson_id uuid,
    turma_id uuid,
    status text DEFAULT 'ativa'::text NOT NULL,
    expires_at timestamp with time zone,
    CONSTRAINT ck_enrollment_status CHECK ((status = ANY (ARRAY['pendente'::text, 'ativa'::text, 'concluida'::text, 'trancada'::text, 'cancelada'::text])))
);


ALTER TABLE public.enrollment OWNER TO cdo;

--
-- Name: flyway_schema_history; Type: TABLE; Schema: public; Owner: cdo
--

CREATE TABLE public.flyway_schema_history (
    installed_rank integer NOT NULL,
    version character varying(50),
    description character varying(200) NOT NULL,
    type character varying(20) NOT NULL,
    script character varying(1000) NOT NULL,
    checksum integer,
    installed_by character varying(100) NOT NULL,
    installed_on timestamp without time zone DEFAULT now() NOT NULL,
    execution_time integer NOT NULL,
    success boolean NOT NULL
);


ALTER TABLE public.flyway_schema_history OWNER TO cdo;

--
-- Name: funnel_counter; Type: TABLE; Schema: public; Owner: cdo
--

CREATE TABLE public.funnel_counter (
    step text NOT NULL,
    total bigint DEFAULT 0 NOT NULL,
    CONSTRAINT ck_funnel_step CHECK ((step = ANY (ARRAY['view'::text, 'detail'::text, 'cart'::text, 'checkout'::text, 'purchase'::text])))
);


ALTER TABLE public.funnel_counter OWNER TO cdo;

--
-- Name: lead; Type: TABLE; Schema: public; Owner: cdo
--

CREATE TABLE public.lead (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    contact_id uuid NOT NULL,
    state text DEFAULT 'novo'::text NOT NULL,
    source text NOT NULL,
    lost_reason text,
    converted_user_id uuid,
    closed_at timestamp with time zone,
    version integer DEFAULT 0 NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    CONSTRAINT ck_lead_lost_reason CHECK (((state = 'perdido'::text) = (lost_reason IS NOT NULL))),
    CONSTRAINT ck_lead_lost_reason_len CHECK (((length(lost_reason) >= 1) AND (length(lost_reason) <= 200))),
    CONSTRAINT ck_lead_source CHECK ((source = ANY (ARRAY['whatsapp'::text, 'manual'::text]))),
    CONSTRAINT ck_lead_state CHECK ((state = ANY (ARRAY['novo'::text, 'em_conversa'::text, 'qualificado'::text, 'convertido_aluno'::text, 'convertido_cliente'::text, 'perdido'::text])))
);


ALTER TABLE public.lead OWNER TO cdo;

--
-- Name: lead_event; Type: TABLE; Schema: public; Owner: cdo
--

CREATE TABLE public.lead_event (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    seq bigint NOT NULL,
    lead_id uuid NOT NULL,
    type text NOT NULL,
    from_state text,
    to_state text,
    note text,
    actor_id uuid,
    at timestamp with time zone DEFAULT now() NOT NULL,
    CONSTRAINT ck_lead_event_note CHECK ((length(note) <= 1000)),
    CONSTRAINT ck_lead_event_type CHECK ((type = ANY (ARRAY['criado'::text, 'estado'::text, 'nota'::text])))
);


ALTER TABLE public.lead_event OWNER TO cdo;

--
-- Name: lead_event_seq_seq; Type: SEQUENCE; Schema: public; Owner: cdo
--

ALTER TABLE public.lead_event ALTER COLUMN seq ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.lead_event_seq_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: lesson; Type: TABLE; Schema: public; Owner: cdo
--

CREATE TABLE public.lesson (
    id uuid NOT NULL,
    module_id uuid NOT NULL,
    "position" integer NOT NULL,
    title text NOT NULL,
    minutes integer NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    CONSTRAINT ck_lesson_minutes CHECK ((minutes > 0))
);


ALTER TABLE public.lesson OWNER TO cdo;

--
-- Name: lesson_completion; Type: TABLE; Schema: public; Owner: cdo
--

CREATE TABLE public.lesson_completion (
    enrollment_id uuid NOT NULL,
    lesson_id uuid NOT NULL,
    completed_at timestamp with time zone DEFAULT now() NOT NULL
);


ALTER TABLE public.lesson_completion OWNER TO cdo;

--
-- Name: login_attempt; Type: TABLE; Schema: public; Owner: cdo
--

CREATE TABLE public.login_attempt (
    id bigint NOT NULL,
    email text NOT NULL,
    ip text NOT NULL,
    attempted_at timestamp with time zone DEFAULT now() NOT NULL,
    success boolean NOT NULL
);


ALTER TABLE public.login_attempt OWNER TO cdo;

--
-- Name: login_attempt_id_seq; Type: SEQUENCE; Schema: public; Owner: cdo
--

ALTER TABLE public.login_attempt ALTER COLUMN id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.login_attempt_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: media_asset; Type: TABLE; Schema: public; Owner: cdo
--

CREATE TABLE public.media_asset (
    id uuid NOT NULL,
    filename text NOT NULL,
    content_type text NOT NULL,
    size_bytes integer NOT NULL,
    storage_key text NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    CONSTRAINT ck_media_asset_size CHECK (((size_bytes > 0) AND (size_bytes <= 5242880))),
    CONSTRAINT ck_media_asset_type CHECK ((content_type = ANY (ARRAY['image/jpeg'::text, 'image/png'::text, 'image/webp'::text])))
);


ALTER TABLE public.media_asset OWNER TO cdo;

--
-- Name: notification; Type: TABLE; Schema: public; Owner: cdo
--

CREATE TABLE public.notification (
    id uuid NOT NULL,
    seq bigint NOT NULL,
    user_id uuid NOT NULL,
    type text NOT NULL,
    title text NOT NULL,
    message text NOT NULL,
    href text,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    read_at timestamp with time zone,
    source_id text,
    CONSTRAINT ck_notification_href CHECK (((href IS NULL) OR (href ~~ '/admin/%'::text))),
    CONSTRAINT ck_notification_type CHECK ((type = ANY (ARRAY['student_registered'::text, 'payment_confirmed'::text, 'order_awaiting_payment'::text, 'turma_full'::text, 'paid_order_needs_manual_action'::text, 'whatsapp_message_received'::text])))
);


ALTER TABLE public.notification OWNER TO cdo;

--
-- Name: notification_outbox; Type: TABLE; Schema: public; Owner: cdo
--

CREATE TABLE public.notification_outbox (
    id uuid NOT NULL,
    kind text NOT NULL,
    recipient text NOT NULL,
    subject text NOT NULL,
    body text NOT NULL,
    channel text NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    delivered_at timestamp with time zone
);


ALTER TABLE public.notification_outbox OWNER TO cdo;

--
-- Name: notification_preference; Type: TABLE; Schema: public; Owner: cdo
--

CREATE TABLE public.notification_preference (
    user_id uuid NOT NULL,
    sound_enabled boolean DEFAULT true NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL
);


ALTER TABLE public.notification_preference OWNER TO cdo;

--
-- Name: notification_seq_seq; Type: SEQUENCE; Schema: public; Owner: cdo
--

ALTER TABLE public.notification ALTER COLUMN seq ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.notification_seq_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: notification_subscription; Type: TABLE; Schema: public; Owner: cdo
--

CREATE TABLE public.notification_subscription (
    user_id uuid NOT NULL,
    type text NOT NULL,
    CONSTRAINT ck_notification_subscription_type CHECK ((type = ANY (ARRAY['student_registered'::text, 'payment_confirmed'::text, 'order_awaiting_payment'::text, 'turma_full'::text, 'paid_order_needs_manual_action'::text, 'whatsapp_message_received'::text])))
);


ALTER TABLE public.notification_subscription OWNER TO cdo;

--
-- Name: order_item; Type: TABLE; Schema: public; Owner: cdo
--

CREATE TABLE public.order_item (
    id uuid NOT NULL,
    order_id uuid NOT NULL,
    "position" integer NOT NULL,
    kind text NOT NULL,
    ref_id uuid NOT NULL,
    plan_id uuid,
    title text NOT NULL,
    detail text NOT NULL,
    unit_price_cents integer NOT NULL,
    qty integer NOT NULL,
    turma_id uuid,
    CONSTRAINT ck_order_item_kind CHECK ((kind = ANY (ARRAY['course'::text, 'product'::text]))),
    CONSTRAINT ck_order_item_price CHECK ((unit_price_cents >= 0)),
    CONSTRAINT ck_order_item_qty CHECK ((qty > 0))
);


ALTER TABLE public.order_item OWNER TO cdo;

--
-- Name: password_reset_request; Type: TABLE; Schema: public; Owner: cdo
--

CREATE TABLE public.password_reset_request (
    id bigint NOT NULL,
    email text NOT NULL,
    ip text NOT NULL,
    requested_at timestamp with time zone DEFAULT now() NOT NULL
);


ALTER TABLE public.password_reset_request OWNER TO cdo;

--
-- Name: password_reset_request_id_seq; Type: SEQUENCE; Schema: public; Owner: cdo
--

ALTER TABLE public.password_reset_request ALTER COLUMN id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.password_reset_request_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: password_reset_token; Type: TABLE; Schema: public; Owner: cdo
--

CREATE TABLE public.password_reset_token (
    id uuid NOT NULL,
    user_id uuid NOT NULL,
    token_hash text NOT NULL,
    expires_at timestamp with time zone NOT NULL,
    used_at timestamp with time zone,
    created_at timestamp with time zone DEFAULT now() NOT NULL
);


ALTER TABLE public.password_reset_token OWNER TO cdo;

--
-- Name: payment; Type: TABLE; Schema: public; Owner: cdo
--

CREATE TABLE public.payment (
    id uuid NOT NULL,
    order_id uuid NOT NULL,
    provider text NOT NULL,
    method text NOT NULL,
    status text NOT NULL,
    external_ref text,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    fee_cents integer,
    fee_source text,
    qr_code text,
    qr_code_base64 text,
    CONSTRAINT ck_payment_fee CHECK (((fee_cents IS NULL) OR (fee_cents >= 0))),
    CONSTRAINT ck_payment_fee_source CHECK (((fee_source IS NULL) OR (fee_source = ANY (ARRAY['PROVIDER'::text, 'ESTIMATED'::text])))),
    CONSTRAINT ck_payment_method CHECK ((method = ANY (ARRAY['pix'::text, 'cartao'::text, 'boleto'::text, 'dinheiro'::text, 'pix_balcao'::text, 'cartao_maquininha'::text, 'isento'::text]))),
    CONSTRAINT ck_payment_status CHECK ((status = ANY (ARRAY['PAID'::text, 'PENDING'::text, 'FAILED'::text])))
);


ALTER TABLE public.payment OWNER TO cdo;

--
-- Name: payment_owner_preference; Type: TABLE; Schema: public; Owner: cdo
--

CREATE TABLE public.payment_owner_preference (
    user_id uuid NOT NULL,
    abacatepay_intro_seen boolean DEFAULT false NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL
);


ALTER TABLE public.payment_owner_preference OWNER TO cdo;

--
-- Name: payment_webhook_event; Type: TABLE; Schema: public; Owner: cdo
--

CREATE TABLE public.payment_webhook_event (
    id uuid NOT NULL,
    event_id text NOT NULL,
    charge_id text NOT NULL,
    event_type text NOT NULL,
    resulting_status text NOT NULL,
    dev_mode boolean NOT NULL,
    received_at timestamp with time zone DEFAULT now() NOT NULL,
    CONSTRAINT ck_payment_webhook_event_resulting_status CHECK ((resulting_status = ANY (ARRAY['pago'::text, 'cancelado'::text, 'disputado'::text])))
);


ALTER TABLE public.payment_webhook_event OWNER TO cdo;

--
-- Name: plan; Type: TABLE; Schema: public; Owner: cdo
--

CREATE TABLE public.plan (
    id uuid NOT NULL,
    course_id uuid NOT NULL,
    "position" integer NOT NULL,
    name text NOT NULL,
    description text DEFAULT ''::text NOT NULL,
    modality text NOT NULL,
    access text NOT NULL,
    price_cents integer NOT NULL,
    promo_price_cents integer,
    features text[] DEFAULT '{}'::text[] NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    CONSTRAINT ck_plan_modality CHECK ((modality = ANY (ARRAY['presencial'::text, 'online'::text, 'gravado'::text]))),
    CONSTRAINT ck_plan_price CHECK ((price_cents >= 0)),
    CONSTRAINT ck_plan_promo CHECK (((promo_price_cents IS NULL) OR ((promo_price_cents >= 0) AND (promo_price_cents < price_cents))))
);


ALTER TABLE public.plan OWNER TO cdo;

--
-- Name: product; Type: TABLE; Schema: public; Owner: cdo
--

CREATE TABLE public.product (
    id uuid NOT NULL,
    slug text NOT NULL,
    name text NOT NULL,
    summary text DEFAULT ''::text NOT NULL,
    description text DEFAULT ''::text NOT NULL,
    price_cents integer NOT NULL,
    promo_price_cents integer,
    stock integer DEFAULT 0 NOT NULL,
    cover_image text,
    cover_estampa text NOT NULL,
    cover_tone text NOT NULL,
    featured boolean DEFAULT false NOT NULL,
    published boolean DEFAULT false NOT NULL,
    version integer DEFAULT 0 NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    CONSTRAINT ck_product_price CHECK ((price_cents >= 0)),
    CONSTRAINT ck_product_promo CHECK (((promo_price_cents IS NULL) OR ((promo_price_cents >= 0) AND (promo_price_cents < price_cents)))),
    CONSTRAINT ck_product_stock CHECK ((stock >= 0)),
    CONSTRAINT ck_product_tone CHECK ((cover_tone = ANY (ARRAY['barro'::text, 'rosa'::text, 'terracota'::text, 'salvia'::text, 'oliva'::text, 'madeira'::text])))
);


ALTER TABLE public.product OWNER TO cdo;

--
-- Name: recovery_event; Type: TABLE; Schema: public; Owner: cdo
--

CREATE TABLE public.recovery_event (
    id uuid NOT NULL,
    opportunity_id uuid NOT NULL,
    type text NOT NULL,
    actor_id uuid,
    stage text,
    result text,
    purpose text,
    mode text,
    note text,
    next_action text,
    next_action_at timestamp with time zone,
    assignee_id uuid,
    template_version integer,
    at timestamp with time zone DEFAULT now() NOT NULL,
    CONSTRAINT ck_recovery_event_mode CHECK (((mode IS NULL) OR (mode = ANY (ARRAY['link'::text, 'sent'::text])))),
    CONSTRAINT ck_recovery_event_next_action CHECK (((next_action IS NULL) OR (length(next_action) <= 200))),
    CONSTRAINT ck_recovery_event_note CHECK (((note IS NULL) OR (length(note) <= 500))),
    CONSTRAINT ck_recovery_event_purpose CHECK (((purpose IS NULL) OR (purpose = ANY (ARRAY['atendimento'::text, 'promocional'::text])))),
    CONSTRAINT ck_recovery_event_stage CHECK (((stage IS NULL) OR (stage = ANY (ARRAY['carrinho'::text, 'checkout_iniciado'::text, 'pagamento_recusado'::text])))),
    CONSTRAINT ck_recovery_event_type CHECK ((type = ANY (ARRAY['detectada'::text, 'etapa_promovida'::text, 'whatsapp_aberto'::text, 'resultado'::text, 'atribuida'::text, 'recuperada'::text, 'encerrada'::text])))
);


ALTER TABLE public.recovery_event OWNER TO cdo;

--
-- Name: recovery_opportunity; Type: TABLE; Schema: public; Owner: cdo
--

CREATE TABLE public.recovery_opportunity (
    id uuid NOT NULL,
    user_id uuid NOT NULL,
    stage text NOT NULL,
    state text DEFAULT 'aguardando_contato'::text NOT NULL,
    assignee_id uuid,
    value_cents integer DEFAULT 0 NOT NULL,
    items_snapshot jsonb DEFAULT '[]'::jsonb NOT NULL,
    order_id uuid,
    signal_at timestamp with time zone NOT NULL,
    detected_at timestamp with time zone NOT NULL,
    last_activity_at timestamp with time zone NOT NULL,
    closed_at timestamp with time zone,
    recovered_order_id uuid,
    recovered_cents integer,
    last_result text,
    next_action text,
    next_action_at timestamp with time zone,
    contact_count integer DEFAULT 0 NOT NULL,
    first_contact_at timestamp with time zone,
    version integer DEFAULT 0 NOT NULL,
    CONSTRAINT ck_recovery_opportunity_closed CHECK (((state = ANY (ARRAY['aguardando_contato'::text, 'em_acompanhamento'::text])) = (closed_at IS NULL))),
    CONSTRAINT ck_recovery_opportunity_contacts CHECK ((contact_count >= 0)),
    CONSTRAINT ck_recovery_opportunity_items CHECK ((jsonb_typeof(items_snapshot) = 'array'::text)),
    CONSTRAINT ck_recovery_opportunity_money CHECK (((value_cents >= 0) AND ((recovered_cents IS NULL) OR (recovered_cents >= 0)))),
    CONSTRAINT ck_recovery_opportunity_recovered CHECK (((state <> 'recuperado'::text) OR (recovered_cents IS NOT NULL))),
    CONSTRAINT ck_recovery_opportunity_result CHECK (((last_result IS NULL) OR (last_result = ANY (ARRAY['primeiro_contato'::text, 'respondeu'::text, 'pediu_informacoes'::text, 'demonstrou_interesse'::text, 'compra_recuperada'::text, 'sem_retorno'::text, 'sem_interesse'::text])))),
    CONSTRAINT ck_recovery_opportunity_stage CHECK ((stage = ANY (ARRAY['carrinho'::text, 'checkout_iniciado'::text, 'pagamento_recusado'::text]))),
    CONSTRAINT ck_recovery_opportunity_state CHECK ((state = ANY (ARRAY['aguardando_contato'::text, 'em_acompanhamento'::text, 'recuperado'::text, 'nao_convertido'::text])))
);


ALTER TABLE public.recovery_opportunity OWNER TO cdo;

--
-- Name: recovery_settings; Type: TABLE; Schema: public; Owner: cdo
--

CREATE TABLE public.recovery_settings (
    id smallint DEFAULT 1 NOT NULL,
    cart_abandon_minutes integer NOT NULL,
    checkout_unpaid_minutes integer NOT NULL,
    close_after_days integer NOT NULL,
    new_signal_hours integer NOT NULL,
    require_promotional_consent_for_service boolean DEFAULT false NOT NULL,
    message_template text NOT NULL,
    version integer DEFAULT 0 NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_by uuid,
    CONSTRAINT ck_recovery_settings_cart CHECK (((cart_abandon_minutes >= 15) AND (cart_abandon_minutes <= 10080))),
    CONSTRAINT ck_recovery_settings_checkout CHECK (((checkout_unpaid_minutes >= 5) AND (checkout_unpaid_minutes <= 10080))),
    CONSTRAINT ck_recovery_settings_close CHECK (((close_after_days >= 1) AND (close_after_days <= 365))),
    CONSTRAINT ck_recovery_settings_signal CHECK (((new_signal_hours >= 1) AND (new_signal_hours <= 720))),
    CONSTRAINT ck_recovery_settings_single CHECK ((id = 1)),
    CONSTRAINT ck_recovery_settings_template CHECK (((length(message_template) >= 1) AND (length(message_template) <= 1000)))
);


ALTER TABLE public.recovery_settings OWNER TO cdo;

--
-- Name: spring_session; Type: TABLE; Schema: public; Owner: cdo
--

CREATE TABLE public.spring_session (
    primary_id character(36) NOT NULL,
    session_id character(36) NOT NULL,
    creation_time bigint NOT NULL,
    last_access_time bigint NOT NULL,
    max_inactive_interval integer NOT NULL,
    expiry_time bigint NOT NULL,
    principal_name character varying(100)
);


ALTER TABLE public.spring_session OWNER TO cdo;

--
-- Name: spring_session_attributes; Type: TABLE; Schema: public; Owner: cdo
--

CREATE TABLE public.spring_session_attributes (
    session_primary_id character(36) NOT NULL,
    attribute_name character varying(200) NOT NULL,
    attribute_bytes bytea NOT NULL
);


ALTER TABLE public.spring_session_attributes OWNER TO cdo;

--
-- Name: turma; Type: TABLE; Schema: public; Owner: cdo
--

CREATE TABLE public.turma (
    id uuid NOT NULL,
    course_id uuid NOT NULL,
    plan_id uuid,
    name text NOT NULL,
    instructor_id uuid NOT NULL,
    capacity integer NOT NULL,
    starts_on date,
    location text,
    status text DEFAULT 'planejada'::text NOT NULL,
    version integer DEFAULT 0 NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    CONSTRAINT ck_turma_capacity CHECK (((capacity >= 1) AND (capacity <= 200))),
    CONSTRAINT ck_turma_status CHECK ((status = ANY (ARRAY['planejada'::text, 'em_andamento'::text, 'encerrada'::text, 'cancelada'::text])))
);


ALTER TABLE public.turma OWNER TO cdo;

--
-- Name: user_consent; Type: TABLE; Schema: public; Owner: cdo
--

CREATE TABLE public.user_consent (
    id uuid NOT NULL,
    user_id uuid NOT NULL,
    consent_type text NOT NULL,
    accepted boolean NOT NULL,
    channel text NOT NULL,
    recorded_at timestamp with time zone DEFAULT now() NOT NULL,
    CONSTRAINT user_consent_consent_type_check CHECK ((consent_type = ANY (ARRAY['PROMOTIONAL'::text, 'COMMUNICATION'::text])))
);


ALTER TABLE public.user_consent OWNER TO cdo;

--
-- Name: user_preference; Type: TABLE; Schema: public; Owner: cdo
--

CREATE TABLE public.user_preference (
    user_id uuid NOT NULL,
    guide_enabled boolean DEFAULT true NOT NULL,
    font_scale text DEFAULT 'normal'::text NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    CONSTRAINT ck_user_preference_font_scale CHECK ((font_scale = ANY (ARRAY['normal'::text, 'grande'::text])))
);


ALTER TABLE public.user_preference OWNER TO cdo;

--
-- Name: user_tour_progress; Type: TABLE; Schema: public; Owner: cdo
--

CREATE TABLE public.user_tour_progress (
    user_id uuid NOT NULL,
    tour text NOT NULL,
    step integer DEFAULT 0 NOT NULL,
    completed boolean DEFAULT false NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    CONSTRAINT ck_user_tour_progress_step CHECK ((step >= 0)),
    CONSTRAINT ck_user_tour_progress_tour CHECK ((tour = ANY (ARRAY['store'::text, 'admin'::text])))
);


ALTER TABLE public.user_tour_progress OWNER TO cdo;

--
-- Name: wa_contact; Type: TABLE; Schema: public; Owner: cdo
--

CREATE TABLE public.wa_contact (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    phone_e164 text,
    wa_lid text,
    display_name text,
    user_id uuid,
    opted_out_at timestamp with time zone,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    CONSTRAINT ck_wa_contact_identity CHECK (((phone_e164 IS NOT NULL) OR (wa_lid IS NOT NULL))),
    CONSTRAINT ck_wa_contact_lid CHECK (((length(wa_lid) >= 1) AND (length(wa_lid) <= 120))),
    CONSTRAINT ck_wa_contact_name CHECK ((length(display_name) <= 120)),
    CONSTRAINT ck_wa_contact_phone CHECK ((phone_e164 ~ '^\+[1-9][0-9]{7,14}$'::text))
);


ALTER TABLE public.wa_contact OWNER TO cdo;

--
-- Name: wa_contact_consent; Type: TABLE; Schema: public; Owner: cdo
--

CREATE TABLE public.wa_contact_consent (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    contact_id uuid NOT NULL,
    type text NOT NULL,
    accepted boolean NOT NULL,
    source text NOT NULL,
    evidence_message_id uuid,
    recorded_at timestamp with time zone DEFAULT now() NOT NULL,
    CONSTRAINT ck_wa_contact_consent_source CHECK ((source = ANY (ARRAY['whatsapp_resposta'::text, 'balcao'::text, 'site'::text]))),
    CONSTRAINT ck_wa_contact_consent_type CHECK ((type = 'PROMOTIONAL'::text))
);


ALTER TABLE public.wa_contact_consent OWNER TO cdo;

--
-- Name: wa_conversation; Type: TABLE; Schema: public; Owner: cdo
--

CREATE TABLE public.wa_conversation (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    contact_id uuid NOT NULL,
    status text DEFAULT 'aberta'::text NOT NULL,
    unread_count integer DEFAULT 0 NOT NULL,
    last_message_at timestamp with time zone NOT NULL,
    last_inbound_at timestamp with time zone,
    last_outbound_at timestamp with time zone,
    last_preview text,
    last_direction text,
    version integer DEFAULT 0 NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    CONSTRAINT ck_wa_conversation_direction CHECK ((last_direction = ANY (ARRAY['in'::text, 'out'::text]))),
    CONSTRAINT ck_wa_conversation_preview CHECK ((length(last_preview) <= 120)),
    CONSTRAINT ck_wa_conversation_status CHECK ((status = ANY (ARRAY['aberta'::text, 'aguardando'::text, 'encerrada'::text]))),
    CONSTRAINT ck_wa_conversation_unread CHECK ((unread_count >= 0))
);


ALTER TABLE public.wa_conversation OWNER TO cdo;

--
-- Name: wa_message; Type: TABLE; Schema: public; Owner: cdo
--

CREATE TABLE public.wa_message (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    conversation_id uuid NOT NULL,
    provider_msg_id text NOT NULL,
    direction text NOT NULL,
    kind text NOT NULL,
    body text,
    body_expired boolean DEFAULT false NOT NULL,
    ack smallint DEFAULT 0 NOT NULL,
    source text,
    at timestamp with time zone NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    CONSTRAINT ck_wa_message_ack CHECK (((ack >= '-1'::integer) AND (ack <= 4))),
    CONSTRAINT ck_wa_message_body CHECK ((length(body) <= 4096)),
    CONSTRAINT ck_wa_message_direction CHECK ((direction = ANY (ARRAY['in'::text, 'out'::text]))),
    CONSTRAINT ck_wa_message_kind CHECK ((kind = ANY (ARRAY['text'::text, 'image'::text, 'audio'::text, 'video'::text, 'document'::text, 'sticker'::text, 'location'::text, 'contact'::text, 'other'::text]))),
    CONSTRAINT ck_wa_message_provider_len CHECK (((length(provider_msg_id) >= 1) AND (length(provider_msg_id) <= 300))),
    CONSTRAINT ck_wa_message_source CHECK ((source = ANY (ARRAY['app'::text, 'api'::text])))
);


ALTER TABLE public.wa_message OWNER TO cdo;

--
-- Name: wa_settings; Type: TABLE; Schema: public; Owner: cdo
--

CREATE TABLE public.wa_settings (
    id smallint DEFAULT 1 NOT NULL,
    retention_days integer DEFAULT 180 NOT NULL,
    version integer DEFAULT 0 NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    CONSTRAINT ck_wa_settings_retention CHECK (((retention_days >= 30) AND (retention_days <= 730))),
    CONSTRAINT ck_wa_settings_single CHECK ((id = 1))
);


ALTER TABLE public.wa_settings OWNER TO cdo;

--
-- Name: welcome_campaign; Type: TABLE; Schema: public; Owner: cdo
--

CREATE TABLE public.welcome_campaign (
    id uuid NOT NULL,
    active boolean DEFAULT false NOT NULL,
    coupon_id uuid,
    headline text,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL
);


ALTER TABLE public.welcome_campaign OWNER TO cdo;

--
-- Name: whatsapp_greeting_settings; Type: TABLE; Schema: public; Owner: cdo
--

CREATE TABLE public.whatsapp_greeting_settings (
    id smallint DEFAULT 1 NOT NULL,
    template text NOT NULL,
    version integer DEFAULT 0 NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_by uuid,
    CONSTRAINT ck_whatsapp_greeting_single CHECK ((id = 1)),
    CONSTRAINT ck_whatsapp_greeting_template CHECK (((length(template) >= 1) AND (length(template) <= 500)))
);


ALTER TABLE public.whatsapp_greeting_settings OWNER TO cdo;

--
-- Name: whatsapp_session_state; Type: TABLE; Schema: public; Owner: cdo
--

CREATE TABLE public.whatsapp_session_state (
    session text NOT NULL,
    status text NOT NULL,
    updated_at timestamp with time zone NOT NULL,
    CONSTRAINT ck_whatsapp_session_state_session CHECK ((session ~ '^[a-z0-9_-]{1,40}$'::text)),
    CONSTRAINT ck_whatsapp_session_state_status CHECK ((status = ANY (ARRAY['desconectado'::text, 'conectando'::text, 'aguardando_leitura'::text, 'conectado'::text, 'erro'::text])))
);


ALTER TABLE public.whatsapp_session_state OWNER TO cdo;

--
-- Data for Name: access_audit; Type: TABLE DATA; Schema: public; Owner: cdo
--

COPY public.access_audit (id, actor_id, action, target_type, target_id, before_data, after_data, at) FROM stdin;
\.


--
-- Data for Name: access_profile; Type: TABLE DATA; Schema: public; Owner: cdo
--

COPY public.access_profile (id, name, description, own_turmas_only, version, created_at, updated_at) FROM stdin;
\.


--
-- Data for Name: access_profile_permission; Type: TABLE DATA; Schema: public; Owner: cdo
--

COPY public.access_profile_permission (profile_id, permission) FROM stdin;
\.


--
-- Data for Name: admin_action_audit; Type: TABLE DATA; Schema: public; Owner: cdo
--

COPY public.admin_action_audit (id, actor_id, action, target_type, target_id, metadata, at) FROM stdin;
1	01a24856-1b18-7968-8692-6a8f90dac1d8	customer_viewed	customer	01a24858-390e-7414-ab43-c40a6b9c5ac3	{}	2026-12-05 22:34:31.992839+00
2	01a24856-1b18-7968-8692-6a8f90dac1d8	customer_viewed	customer	01a24858-7be6-7833-979a-cb51620e5377	{}	2026-12-05 22:34:49.075831+00
3	01a24856-1b18-7968-8692-6a8f90dac1d8	customer_viewed	customer	01a2485b-d4e3-7fbd-85f2-72b13b0b8b22	{}	2026-12-05 22:38:28.462601+00
4	01a24856-1b18-7968-8692-6a8f90dac1d8	customer_viewed	customer	01a24863-5fa4-7709-b229-33e0dc2d32ac	{}	2026-12-05 22:46:42.714242+00
5	01a24856-1b18-7968-8692-6a8f90dac1d8	customer_viewed	customer	01a24869-d298-739c-bb2c-15e712df1550	{}	2026-12-05 22:53:45.38892+00
6	01a24856-1b18-7968-8692-6a8f90dac1d8	customer_viewed	customer	01a2486f-0bcf-7db7-9b18-f822b769e0fb	{}	2026-12-05 22:59:27.743381+00
7	01a24856-1b18-7968-8692-6a8f90dac1d8	customer_viewed	customer	01a24870-a442-722b-a9f1-6939c9e36de8	{}	2026-12-05 23:01:12.291065+00
8	01a24856-1b18-7968-8692-6a8f90dac1d8	customer_viewed	customer	01a24871-b99a-7da0-be66-5e2d0f8db9d5	{}	2026-12-05 23:02:23.293242+00
9	01a24856-1b18-7968-8692-6a8f90dac1d8	customer_viewed	customer	01a24bbb-f931-7ed3-bbb7-94d916bab293	{}	2026-12-06 14:22:20.344552+00
10	01a24856-1b18-7968-8692-6a8f90dac1d8	whatsapp_connected	whatsapp_session	\N	{"state": "conectando"}	2026-12-06 18:40:52.482241+00
11	01a24856-1b18-7968-8692-6a8f90dac1d8	whatsapp_connected	whatsapp_session	\N	{"state": "conectando"}	2026-12-06 18:40:53.392293+00
12	01a24856-1b18-7968-8692-6a8f90dac1d8	whatsapp_disconnected	whatsapp_session	\N	{}	2026-12-06 18:40:59.326294+00
13	01a24856-1b18-7968-8692-6a8f90dac1d8	whatsapp_connected	whatsapp_session	\N	{"state": "conectando"}	2026-12-06 18:41:04.202531+00
14	01a24856-1b18-7968-8692-6a8f90dac1d8	whatsapp_disconnected	whatsapp_session	\N	{}	2026-12-06 18:46:49.567856+00
15	01a24856-1b18-7968-8692-6a8f90dac1d8	customer_viewed	customer	01a24cb1-5cec-75fa-8ad3-18979a2e3fb8	{}	2026-12-06 18:50:22.275248+00
16	01a24856-1b18-7968-8692-6a8f90dac1d8	customer_viewed	customer	01a24cb3-32c4-781e-a06a-cada9c2d7e87	{}	2026-12-06 18:52:22.520344+00
49	01a24856-1b18-7968-8692-6a8f90dac1d8	customer_viewed	customer	01a24e66-f2a1-7afe-9165-f6d9aa0003ce	{}	2026-12-07 02:48:19.752562+00
50	01a24856-1b18-7968-8692-6a8f90dac1d8	customer_viewed	customer	01a255e4-5483-7b2a-9f84-8fb89ff1f881	{}	2026-12-08 13:42:37.273455+00
51	01a24856-1b18-7968-8692-6a8f90dac1d8	whatsapp_connected	whatsapp_session	\N	{"state": "conectando"}	2026-12-09 01:00:44.898933+00
52	01a24856-1b18-7968-8692-6a8f90dac1d8	settings_changed	whatsapp_greeting	\N	{"setting": "whatsapp_greeting", "toVersion": 1, "fromVersion": 0}	2026-12-09 01:01:06.926263+00
53	01a24856-1b18-7968-8692-6a8f90dac1d8	inbox_conversation_viewed	wa_conversation	66ce3bc2-5d8e-407c-a59f-c4da765d3f51	{}	2026-12-09 01:02:44.468874+00
54	01a24856-1b18-7968-8692-6a8f90dac1d8	whatsapp_opened	customer	01a255e4-5483-7b2a-9f84-8fb89ff1f881	{"templateVersion": 1}	2026-12-09 01:03:55.292406+00
55	01a24856-1b18-7968-8692-6a8f90dac1d8	whatsapp_opened	customer	01a25855-a55e-76f7-bc19-6e94a10c0f86	{"templateVersion": 1}	2026-12-09 01:05:56.626388+00
56	01a24856-1b18-7968-8692-6a8f90dac1d8	settings_changed	whatsapp_greeting	\N	{"setting": "whatsapp_greeting", "toVersion": 2, "fromVersion": 1}	2026-12-09 01:06:35.483057+00
57	01a24856-1b18-7968-8692-6a8f90dac1d8	whatsapp_opened	customer	01a25855-a55e-76f7-bc19-6e94a10c0f86	{"templateVersion": 2}	2026-12-09 01:06:42.589291+00
58	01a24856-1b18-7968-8692-6a8f90dac1d8	settings_changed	whatsapp_greeting	\N	{"setting": "whatsapp_greeting", "toVersion": 3, "fromVersion": 2}	2026-12-09 01:07:00.514461+00
59	01a24856-1b18-7968-8692-6a8f90dac1d8	whatsapp_opened	customer	01a25855-a55e-76f7-bc19-6e94a10c0f86	{"templateVersion": 3}	2026-12-09 01:07:03.163082+00
60	01a24856-1b18-7968-8692-6a8f90dac1d8	settings_changed	whatsapp_greeting	\N	{"setting": "whatsapp_greeting", "toVersion": 4, "fromVersion": 3}	2026-12-09 01:07:33.597351+00
61	01a24856-1b18-7968-8692-6a8f90dac1d8	settings_changed	whatsapp_greeting	\N	{"setting": "whatsapp_greeting", "toVersion": 5, "fromVersion": 4}	2026-12-09 01:07:41.736698+00
62	01a24856-1b18-7968-8692-6a8f90dac1d8	whatsapp_disconnected	whatsapp_session	\N	{}	2026-12-09 01:08:41.957961+00
63	01a24856-1b18-7968-8692-6a8f90dac1d8	inbox_conversation_viewed	wa_conversation	66ce3bc2-5d8e-407c-a59f-c4da765d3f51	{}	2026-12-09 14:19:05.132878+00
96	01a24856-1b18-7968-8692-6a8f90dac1d8	customer_viewed	customer	01a26275-b50f-76a9-a5fb-1ac52ce14a2a	{}	2026-12-11 00:16:51.355768+00
97	01a24856-1b18-7968-8692-6a8f90dac1d8	customer_viewed	customer	01a2627b-e669-71ed-9fd5-443906665898	{}	2026-12-11 00:23:37.787795+00
98	01a24856-1b18-7968-8692-6a8f90dac1d8	customer_viewed	customer	01a26286-41a3-79e8-9f59-7309bd6d0ca0	{}	2026-12-11 00:34:56.061504+00
99	01a24856-1b18-7968-8692-6a8f90dac1d8	customer_viewed	customer	01a2629a-ec95-73b2-9f05-07035bbc0f4b	{}	2026-12-11 00:57:31.972112+00
100	01a24856-1b18-7968-8692-6a8f90dac1d8	customer_viewed	customer	01a2629e-4128-7bff-89d3-774e30d62b16	{}	2026-12-11 01:01:08.669727+00
101	01a24856-1b18-7968-8692-6a8f90dac1d8	customer_viewed	customer	01a262a2-5f0f-79ee-a413-40d44159c545	{}	2026-12-11 01:05:38.746038+00
102	01a24856-1b18-7968-8692-6a8f90dac1d8	customer_viewed	customer	01a262a5-6b81-7383-adb2-7d525a813c83	{}	2026-12-11 01:08:58.311206+00
103	01a24856-1b18-7968-8692-6a8f90dac1d8	customer_viewed	customer	01a262a8-6ff5-7785-93f0-0330ca8dc073	{}	2026-12-11 01:12:16.004839+00
104	01a24856-1b18-7968-8692-6a8f90dac1d8	customer_viewed	customer	01a262ad-f51b-7cc9-8582-433ff555a708	{}	2026-12-11 01:18:17.822625+00
105	01a24856-1b18-7968-8692-6a8f90dac1d8	customer_viewed	customer	01a262b5-2b5a-7d16-af64-a05374957215	{}	2026-12-11 01:26:10.797042+00
106	01a24856-1b18-7968-8692-6a8f90dac1d8	customer_viewed	customer	01a262b6-dd24-7a82-9b06-27fb5c27b3cb	{}	2026-12-11 01:28:01.66051+00
107	01a24856-1b18-7968-8692-6a8f90dac1d8	customer_viewed	customer	01a262b7-62f6-778e-8c81-24e6f280661d	{}	2026-12-11 01:28:35.995828+00
108	01a24856-1b18-7968-8692-6a8f90dac1d8	customer_viewed	customer	01a262b7-cddb-7652-b843-3b9f345d06de	{}	2026-12-11 01:29:03.343253+00
109	01a24856-1b18-7968-8692-6a8f90dac1d8	customer_viewed	customer	01a262b8-dd5b-77f1-9a8f-6f960b82ce73	{}	2026-12-11 01:30:12.7656+00
110	01a24856-1b18-7968-8692-6a8f90dac1d8	customer_viewed	customer	01a262c2-bb46-7bf0-82fd-747c4fa454fe	{}	2026-12-11 01:41:00.645832+00
111	01a24856-1b18-7968-8692-6a8f90dac1d8	customer_viewed	customer	01a262c5-c5ea-7bdf-9390-1284e821645d	{}	2026-12-11 01:44:18.728616+00
112	01a24856-1b18-7968-8692-6a8f90dac1d8	customer_viewed	customer	01a262d5-be06-7a35-99d1-09fd4294a0ff	{}	2026-12-11 02:01:45.339313+00
\.


--
-- Data for Name: app_user; Type: TABLE DATA; Schema: public; Owner: cdo
--

COPY public.app_user (id, name, email, password_hash, role, phone, city, created_at, updated_at, access_profile_id, active, must_change_password, last_login_at, phone_e164) FROM stdin;
01a24856-6c98-714e-a624-aad3bb7ca097	Marina Validacao	marina.validacao@exemplo.com	$2a$12$rFIg1zXfv1li5biSKOF7q.kzYCN0Tgum1AzJURuMIfvG2PNRXF65W	STUDENT	+5511987654321	\N	2026-12-05 22:32:33.370669+00	2026-12-05 22:32:33.370679+00	\N	t	f	\N	+5511987654321
01a24858-2646-7a19-8145-70854443222c	Aluna Teclado	f1-mxazpic0-h852@exemplo.com.br	$2a$12$dht5KSthfQy1DTCaGnoVlOsdI.lpfVGx6rsRyI7ty5iPyu1rfXZjq	STUDENT	+5511987654321	\N	2026-12-05 22:34:26.44844+00	2026-12-05 22:34:26.448451+00	\N	t	f	\N	+5511987654321
01a255e4-3f48-70a5-b95f-ced38035ae30	Aluna Teclado	f1-mxer10xa-x3fj@exemplo.com.br	$2a$12$GcYtkdes8tas91h3LPezOuLHnGqUWmKXxx960G7qbI.2DQ/rPXKC.	STUDENT	+5511987654321	\N	2026-12-08 13:42:31.70503+00	2026-12-08 13:42:31.705071+00	\N	t	f	\N	+5511987654321
01a24bbb-f931-7ed3-bbb7-94d916bab293	Pessoa Detalhe	f1-mxbxkiou-vxzi@exemplo.com.br	$2a$12$/DGgOpjzfL5xPA/p4MhXJ.2NIE.L328v4xvWZnNK3SpBehNLCFwb.	STUDENT	+5521998765432	\N	2026-12-06 14:22:20.156032+00	2026-12-06 14:22:20.156041+00	\N	t	f	\N	+5521998765432
01a24871-b99a-7da0-be66-5e2d0f8db9d5	Pessoa Detalhe	f1-mxb0pfzs-ifpg@exemplo.com.br	$2a$12$4RGNlhUIunsQYs6IPsXvN.ADit42XTYuP3qt7oipq0KhHSXnsem2O	STUDENT	+5521998765432	\N	2026-12-05 23:02:22.560485+00	2026-12-05 23:02:22.560494+00	\N	t	f	\N	+5521998765432
01a24863-5fa4-7709-b229-33e0dc2d32ac	Pessoa Detalhe	f1-mxb05aa9-x4l7@exemplo.com.br	$2a$12$Lddw3lbl9DELFGrkef.qe.JjPfVhZMZHLxbbQwu9uU5ed3eYD/HgS	STUDENT	+5521998765432	\N	2026-12-05 22:46:42.027835+00	2026-12-05 22:46:42.027844+00	\N	t	f	\N	+5521998765432
01a24858-390e-7414-ab43-c40a6b9c5ac3	Pessoa Detalhe	f1-mxazpmer-c63r@exemplo.com.br	$2a$12$jqSH6jgVVdxi1x9UzGNDCOFj.ot77tFGnCnGd7OhMCcyLVwKk8tvi	STUDENT	+5521998765432	\N	2026-12-05 22:34:31.261714+00	2026-12-05 22:34:31.261726+00	\N	t	f	\N	+5521998765432
01a24870-7bd5-708c-b20d-24d6b717e885	Aluna Teclado	f1-mxb0notz-wwgt@exemplo.com.br	$2a$12$NRONrQzh/Ty/RmnHVOUgnuBxA9t1YIh5p/sirX7BpoG3FkMToZ3Tu	STUDENT	+5511987654321	\N	2026-12-05 23:01:01.225153+00	2026-12-05 23:01:01.225176+00	\N	t	f	\N	+5511987654321
01a24869-ae29-771b-82cd-6fabee7d790f	Aluna Teclado	f1-mxb0e4ur-yaxk@exemplo.com.br	$2a$12$kWNMEULh3js3OzT937twI.XIiRI/jipPzNG6UbUzrNz5Hlwjj6K7a	STUDENT	+5511987654321	\N	2026-12-05 22:53:35.344169+00	2026-12-05 22:53:35.344178+00	\N	t	f	\N	+5511987654321
01a24858-6a55-7e68-b5ff-9b931955da37	Aluna Teclado	f1-mxazpvs6-r7ns@exemplo.com.br	$2a$12$De/.gyWkJS2N3VS3uuejj.6gLuFejrfXiISZP1Bk5EsEp.yctyJPS	STUDENT	+5511987654321	\N	2026-12-05 22:34:43.889853+00	2026-12-05 22:34:43.889872+00	\N	t	f	\N	+5511987654321
01a24e66-e584-796d-9555-d38351bbbc29	Aluna Teclado	f1-mxco7sfv-u8y9@exemplo.com.br	$2a$12$YcZF71Prjlhev1eO/gSxpe1jav1LIC7JI4Rsvwg0DTx5UX6hYY98S	STUDENT	+5511987654321	\N	2026-12-07 02:48:16.223565+00	2026-12-07 02:48:16.22359+00	\N	t	f	\N	+5511987654321
01a24e66-f2a1-7afe-9165-f6d9aa0003ce	Pessoa Detalhe	f1-mxco7va7-fj0e@exemplo.com.br	$2a$12$eUbrxrxSMAFgrC/PDlmGyuvPwzhgMb3Nw.C3kPnDqxWcuI3T520E2	STUDENT	+5521998765432	\N	2026-12-07 02:48:19.573086+00	2026-12-07 02:48:19.573098+00	\N	t	f	\N	+5521998765432
01a24cb1-5cec-75fa-8ad3-18979a2e3fb8	Pessoa Detalhe	f1-mxc757j4-pmtu@exemplo.com.br	$2a$12$3t/THVj.w5.CXMAtXH6UmucLB.u0lhG7hiTKZWd9qokjU.i1Mc6nS	STUDENT	+5521998765432	\N	2026-12-06 18:50:22.019763+00	2026-12-06 18:50:22.019774+00	\N	t	f	\N	+5521998765432
01a24bbb-ed21-7e2f-ac47-8065e0ce42d1	Aluna Teclado	f1-mxbxkg1d-gf4d@exemplo.com.br	$2a$12$11IF1wJ43t9vCcqaTM0X.uUI73iATKeHQlmPw3b3GEygcERUrIpK2	STUDENT	+5511987654321	\N	2026-12-06 14:22:17.0927+00	2026-12-06 14:22:17.092731+00	\N	t	f	\N	+5511987654321
01a24858-7be6-7833-979a-cb51620e5377	Pessoa Detalhe	f1-mxazpzm6-d0pe@exemplo.com.br	$2a$12$SKY6NN1napGKgSPLjezOMuTSaQqgD8NL0k65Vf9eiY7jIgzyIZx1e	STUDENT	+5521998765432	\N	2026-12-05 22:34:48.362287+00	2026-12-05 22:34:48.362299+00	\N	t	f	\N	+5521998765432
01a24869-d298-739c-bb2c-15e712df1550	Pessoa Detalhe	f1-mxb0ece6-m9kj@exemplo.com.br	$2a$12$eXeTclJPyKSj5dqKmvYw.eMYjonINPlysQqcrIy0xPgZrWmElGMfy	STUDENT	+5521998765432	\N	2026-12-05 22:53:44.680333+00	2026-12-05 22:53:44.680341+00	\N	t	f	\N	+5521998765432
01a24870-a442-722b-a9f1-6939c9e36de8	Pessoa Detalhe	f1-mxb0nx7e-a3hf@exemplo.com.br	$2a$12$d7IDSImIVxakMwgpHI4FEuy68aPIV9G45uRQYocKoseRqPhi6YVoG	STUDENT	+5521998765432	\N	2026-12-05 23:01:11.559162+00	2026-12-05 23:01:11.559171+00	\N	t	f	\N	+5521998765432
01a2485b-b13f-7287-8193-bac7c53fa148	Aluna Teclado	f1-mxazuhi0-o4qy@exemplo.com.br	$2a$12$p7s3TUPwrKOwupQLIn0/w..TyA/qGVnaOseoHk/XqU4HDLMc88jCi	STUDENT	+5511987654321	\N	2026-12-05 22:38:18.627706+00	2026-12-05 22:38:18.627715+00	\N	t	f	\N	+5511987654321
01a24cb1-4fca-7c5f-8e84-b650e6d16e64	Aluna Teclado	f1-mxc754m2-rkbg@exemplo.com.br	$2a$12$6..AjvtfhiL.xc5uGLU.mO/zorf1P1s3qwCCU75BitYF1mBAHdYW6	STUDENT	+5511987654321	\N	2026-12-06 18:50:18.670422+00	2026-12-06 18:50:18.670452+00	\N	t	f	\N	+5511987654321
01a2486e-e5c5-7892-bca0-624534175219	Aluna Teclado	f1-mxb0lgm6-dk4w@exemplo.com.br	$2a$12$ia1wWx6OiDLBawY4zt1zO.ACKU5HX5xo1hHYiARUQJX..xeYrDy..	STUDENT	+5511987654321	\N	2026-12-05 22:59:17.274098+00	2026-12-05 22:59:17.274129+00	\N	t	f	\N	+5511987654321
01a26274-dc97-7178-b885-b338c64fb1d4	Aluna Duplo Clique	e2e-mxi8jaj5-q3feg@exemplo.com.br	$2a$12$0v3hhUFn4.5PV1zi6JJnKejwfImH9e8kKUjL3aNg5qyV9lIsipHwO	STUDENT	+5511987654321	\N	2026-12-11 00:15:55.753295+00	2026-12-11 00:15:55.753321+00	\N	t	f	\N	+5511987654321
01a24871-9360-791e-abee-2fb9bd8b77f4	Aluna Teclado	f1-mxb0p81v-dj6p@exemplo.com.br	$2a$12$YtlQPVOYWBgn84IO2gufFeTM9hyYDiIsJDK5VFoB.Yx.NgF3l.EK.	STUDENT	+5511987654321	\N	2026-12-05 23:02:12.787317+00	2026-12-05 23:02:12.787339+00	\N	t	f	\N	+5511987654321
01a24cb3-2677-7ece-9df9-4302abae71bd	Aluna Teclado	f1-mxc77ppc-28p6@exemplo.com.br	$2a$12$AsKYax.gqn39NFvLxfDedemraWvsRzRb0P730E49vFSpHY51jby7e	STUDENT	+5511987654321	\N	2026-12-06 18:52:19.161039+00	2026-12-06 18:52:19.161064+00	\N	t	f	\N	+5511987654321
01a2485b-d4e3-7fbd-85f2-72b13b0b8b22	Pessoa Detalhe	f1-mxazuowh-akjc@exemplo.com.br	$2a$12$8ZpPtkpdmc777nWQe5CwqeL8FFpbN9eHkkAR0vjSW7tsMCYpdwLBO	STUDENT	+5521998765432	\N	2026-12-05 22:38:27.757944+00	2026-12-05 22:38:27.757955+00	\N	t	f	\N	+5521998765432
01a25855-a55e-76f7-bc19-6e94a10c0f86	Maria Eduarda	dudaacarvalhofrota@gmail.com	$2a$12$dUUNlRWw9/2CZa.tgTc2xekOVgE/M.i02F1A.no0TFUHdvM1m7Vty	STUDENT	+5511982070731	\N	2026-12-09 01:05:37.83636+00	2026-12-09 01:05:37.836401+00	\N	t	f	\N	+5511982070731
01a24cb3-32c4-781e-a06a-cada9c2d7e87	Pessoa Detalhe	f1-mxc77sck-gpif@exemplo.com.br	$2a$12$6ZmG99NrN3crb4PvoLOwceeKIFIAtLet0bFRNpPE51da8jT80TnJ6	STUDENT	+5521998765432	\N	2026-12-06 18:52:22.296832+00	2026-12-06 18:52:22.296845+00	\N	t	f	\N	+5521998765432
01a24860-c4e3-7de1-b5fc-b0e5a58693d0	Aluna Curiosa	e2e-mxb01mku-u88pc@exemplo.com.br	$2a$12$gKS9STQL9WHrGik6iRx0aubc8y7zSsJUNjKgSK4ysjId8eY473792	STUDENT	+5511987654321	\N	2026-12-05 22:43:51.343694+00	2026-12-05 22:43:51.343703+00	\N	t	f	\N	+5511987654321
01a24860-c640-733b-9773-9394d72f750b	Aluna Duplo Clique	e2e-mxb01muw-bpiyt@exemplo.com.br	$2a$12$Yo6nCnCskutf8ZOABIL/xusSsDf41REwnHLgAF.W4XM07mXz8ga4q	STUDENT	+5511987654321	\N	2026-12-05 22:43:51.694854+00	2026-12-05 22:43:51.694863+00	\N	t	f	\N	+5511987654321
01a24860-ea90-759a-909c-f5e319e22a6c	Aluna Axe	e2e-mxb01u1e-gsqdu@exemplo.com.br	$2a$12$WsgV8Yeuy3kXEKY2pFe.7OzHgalVNgyUB6rxJJxe64CCjbmsHTqy.	STUDENT	+5511987654321	\N	2026-12-05 22:44:00.978571+00	2026-12-05 22:44:00.97858+00	\N	t	f	\N	+5511987654321
01a24863-3b93-7280-a4b0-faeacc64d06b	Aluna Teclado	f1-mxb052tm-qdt6@exemplo.com.br	$2a$12$EvjeRNdmBHhYLyicLMflU.eMpRXJ6kKPfLrooYpWfjNL4yeR3K.82	STUDENT	+5511987654321	\N	2026-12-05 22:46:32.79292+00	2026-12-05 22:46:32.792997+00	\N	t	f	\N	+5511987654321
01a2486f-0bcf-7db7-9b18-f822b769e0fb	Pessoa Detalhe	f1-mxb0loj4-ysqh@exemplo.com.br	$2a$12$WbV9E8vk6wFL3tsE3nCEIuSYCWZanJrQTiYZP5blIuudygyj.sADS	STUDENT	+5521998765432	\N	2026-12-05 22:59:26.997599+00	2026-12-05 22:59:26.997608+00	\N	t	f	\N	+5521998765432
01a255e4-5483-7b2a-9f84-8fb89ff1f881	Pessoa Detalhe	f1-mxer15b7-wfi9@exemplo.com.br	$2a$12$V6dTbj9CKBCyQMkCSgS8ceOI3XxT0PL5LZ5ZL/KXAFwuh5gM0DmwS	STUDENT	+5521998765432	\N	2026-12-08 13:42:37.1332+00	2026-12-08 13:42:37.133209+00	\N	t	f	\N	+5521998765432
01a26274-e1f8-77e9-a7ea-4e7290e02c84	Aluna Curiosa	e2e-mxi8jbmv-sfoo2@exemplo.com.br	$2a$12$jyHedKUFA.IflGg.5IU2hOPVMnkABP60GcdNDIZR6VthK9AOnpZBO	STUDENT	+5511987654321	\N	2026-12-11 00:15:57.146558+00	2026-12-11 00:15:57.146581+00	\N	t	f	\N	+5511987654321
01a26275-19a5-74be-aefd-f0ed8c31e9ab	Aluna Axe	e2e-mxi8jmmk-izoaz@exemplo.com.br	$2a$12$8GiCuyDIeqDFXlWE8B9naOgYtfO1X56y0MEqSdj9FypyY9a7FAji2	STUDENT	+5511987654321	\N	2026-12-11 00:16:11.370327+00	2026-12-11 00:16:11.370342+00	\N	t	f	\N	+5511987654321
01a26275-ac01-727d-8431-745002356950	Aluna Teclado	f1-mxi8kfda-2gx7@exemplo.com.br	$2a$12$HTJuqUNIT5ZWavvm01s70unI6CUtCQ0Q4kBxKUOXVGnA3y1JH8Ljy	STUDENT	+5511987654321	\N	2026-12-11 00:16:48.856198+00	2026-12-11 00:16:48.856207+00	\N	t	f	\N	+5511987654321
01a262a7-d417-76e7-9231-9f6982e6726e	Aluna Axe	e2e-mxiaivv2-or1xk@exemplo.com.br	$2a$12$aY5XRq.0RljyimhrFNo3se.COHCVd91hMbfI..U6KbOF8nafOVCQC	STUDENT	+5511987654321	\N	2026-12-11 01:11:35.904712+00	2026-12-11 01:11:35.904722+00	\N	t	f	\N	+5511987654321
01a262a8-6678-7bf7-8f5f-38ad3a5665ea	Aluna Teclado	f1-mxiajojl-hkvp@exemplo.com.br	$2a$12$hfUgttcmKAzFUgHY6HaoNeZSg6N8m49D3024uKoKcnwy4NgEwV2C2	STUDENT	+5511987654321	\N	2026-12-11 01:12:13.396438+00	2026-12-11 01:12:13.396451+00	\N	t	f	\N	+5511987654321
01a262b6-dd24-7a82-9b06-27fb5c27b3cb	Pessoa Detalhe	f1-mxib4023-2273@exemplo.com.br	$2a$12$c2Pd9S3.Bcnbib5IeOOCHejXHdhjX18u/VFXY0JbLCl1I3IhieMuy	STUDENT	+5521998765432	\N	2026-12-11 01:28:01.371046+00	2026-12-11 01:28:01.371059+00	\N	t	f	\N	+5521998765432
01a262a2-553a-71b6-a8c3-19b45200f689	Aluna Teclado	f1-mxiab5lz-cws8@exemplo.com.br	$2a$12$N1XRC4tAsfEdOdDTVcfcXOnfR/7rCCHGdO90CFaenQikdJApIWwyC	STUDENT	+5511987654321	\N	2026-12-11 01:05:35.808921+00	2026-12-11 01:05:35.808931+00	\N	t	f	\N	+5511987654321
01a2629a-ec95-73b2-9f05-07035bbc0f4b	Pessoa Detalhe	f1-mxia0r6p-qler@exemplo.com.br	$2a$12$MoDZToEVPZON1Xjk74ibw.QlbAFVjIGo9p8/92f5Nr/d5Q3wIbPwK	STUDENT	+5521998765432	\N	2026-12-11 00:57:30.212478+00	2026-12-11 00:57:30.212498+00	\N	t	f	\N	+5521998765432
01a262ad-2ef0-7311-9864-19c02aa6e842	Aluna Duplo Clique	e2e-mxiaqenc-e5lll@exemplo.com.br	$2a$12$nVyeRQUr9lpa.KlvBLVuU.JZxIE4MCD31/q9m5mkGckQ5a6AtE7sy	STUDENT	+5511987654321	\N	2026-12-11 01:17:26.841044+00	2026-12-11 01:17:26.841053+00	\N	t	f	\N	+5511987654321
01a26275-b50f-76a9-a5fb-1ac52ce14a2a	Pessoa Detalhe	f1-mxi8khb9-3mxo@exemplo.com.br	$2a$12$IYfxiNHZEaooOLPQoo7EJeAGvjbf9EGm0PO5vxRwOVYz9U685PvNW	STUDENT	+5521998765432	\N	2026-12-11 00:16:51.167697+00	2026-12-11 00:16:51.167713+00	\N	t	f	\N	+5521998765432
01a262ad-3776-75ec-ab3b-8ee4bcca7c5f	Aluna Curiosa	e2e-mxiaqgbn-o8h7z@exemplo.com.br	$2a$12$Vth/otlK1PQo37cwd/YpeeQk8eHInX1P.9IhEIsdF1q9JYV5a8Ff.	STUDENT	+5511987654321	\N	2026-12-11 01:17:29.0294+00	2026-12-11 01:17:29.029409+00	\N	t	f	\N	+5511987654321
01a2627b-e193-793c-8c09-e1a3f00d8740	Aluna Teclado	f1-mxi8t4ct-ap9c@exemplo.com.br	$2a$12$D0aaqM14vujGFUmCTx6ccuU7GmGmnr8yO/ij8cGGlFcL6BoZYRXzq	STUDENT	+5511987654321	\N	2026-12-11 00:23:35.801562+00	2026-12-11 00:23:35.801657+00	\N	t	f	\N	+5511987654321
01a2629d-7fdd-7dd6-a5b9-191a836961e1	Aluna Duplo Clique	e2e-mxia4djp-2kvvg@exemplo.com.br	$2a$12$O3UDXSlXI0sPCYWEihwQP.37ZNO2EF.XiteAvqosmS6NThKFC.dc.	STUDENT	+5511987654321	\N	2026-12-11 01:00:18.987415+00	2026-12-11 01:00:18.987456+00	\N	t	f	\N	+5511987654321
01a2629d-840c-7281-be06-1c390ab65ba1	Aluna Curiosa	e2e-mxia4edf-jwrn9@exemplo.com.br	$2a$12$8QCBfSO75dKOzD.O2PFT2.NtYyPTlNgaK/Zpt2ie1QFghNHFeOAU2	STUDENT	+5511987654321	\N	2026-12-11 01:00:20.063047+00	2026-12-11 01:00:20.063058+00	\N	t	f	\N	+5511987654321
01a2629d-a7fd-7fb7-8307-4599636c2716	Aluna Axe	e2e-mxia4lgp-piwf0@exemplo.com.br	$2a$12$dEXJA15eUfbznHOM8rUNr.fr01lgEVhS1.6PIJhHtphy9fMiJ1446	STUDENT	+5511987654321	\N	2026-12-11 01:00:29.259435+00	2026-12-11 01:00:29.259444+00	\N	t	f	\N	+5511987654321
01a2629e-3b7c-7694-931b-605ff0b4a823	Aluna Teclado	f1-mxia5ebr-r97o@exemplo.com.br	$2a$12$ZIHzEkqApla.36qHcplHZ.om8.sLi9JxSx1r.zEOTfdhgBOyx.Koi	STUDENT	+5511987654321	\N	2026-12-11 01:01:07.038015+00	2026-12-11 01:01:07.038057+00	\N	t	f	\N	+5511987654321
01a262a5-6b81-7383-adb2-7d525a813c83	Pessoa Detalhe	f1-mxiafi1f-onx3@exemplo.com.br	$2a$12$kFU/xfAdZXzsF5KYiJPRDe.ulYWWstPYTjzJHz6RvI/xJR17MxQGK	STUDENT	+5521998765432	\N	2026-12-11 01:08:58.085834+00	2026-12-11 01:08:58.085848+00	\N	t	f	\N	+5521998765432
01a2627b-e669-71ed-9fd5-443906665898	Pessoa Detalhe	f1-mxi8t6e1-nvuc@exemplo.com.br	$2a$12$dmIn1OL3NxQsou3JwPMRoOM2lYTZl.ZgxJ7hOMDvhRrg7BsMWIxPW	STUDENT	+5521998765432	\N	2026-12-11 00:23:37.225527+00	2026-12-11 00:23:37.225536+00	\N	t	f	\N	+5521998765432
01a262ad-5982-7aaf-8228-4e445f162fff	Aluna Axe	e2e-mxiaqn1q-vr3mh@exemplo.com.br	$2a$12$cIAbpaMjI46K7jBU.MkUZuoR2NN7IuK38pEYHkByxH.wwZm7sN/iy	STUDENT	+5511987654321	\N	2026-12-11 01:17:37.742539+00	2026-12-11 01:17:37.742551+00	\N	t	f	\N	+5511987654321
01a262a4-a505-730a-97be-a2f06946f964	Aluna Duplo Clique	e2e-mxiaeet9-pn8rg@exemplo.com.br	$2a$12$DbLlHgmJKF.NQcZx./bAGOXavDPKkGzAXc0YWII26/jPYfB3cBiS.	STUDENT	+5511987654321	\N	2026-12-11 01:08:07.246764+00	2026-12-11 01:08:07.246792+00	\N	t	f	\N	+5511987654321
01a262a4-acf8-7d87-a250-0b18194e1fb4	Aluna Curiosa	e2e-mxiaegfa-0x4na@exemplo.com.br	$2a$12$0NNh/0r1SUO4JX74b2sXteA6jmMxo29WVKgXjR74hVCRFzJXWZ.Cq	STUDENT	+5511987654321	\N	2026-12-11 01:08:09.289501+00	2026-12-11 01:08:09.28951+00	\N	t	f	\N	+5511987654321
01a26286-3bd9-781d-babf-b17043df038f	Aluna Teclado	f1-mxi97oiu-2t4w@exemplo.com.br	$2a$12$42jmZmhu/jrmkWNJjzJm4O/syKAVnF8wi2uufPru6P1HHs1zYG8Ti	STUDENT	+5511987654321	\N	2026-12-11 00:34:54.317677+00	2026-12-11 00:34:54.317688+00	\N	t	f	\N	+5511987654321
01a262a4-d12e-76c3-85ae-ec1a15eb07bc	Aluna Axe	e2e-mxiaenke-udl0t@exemplo.com.br	$2a$12$1BFmZNgzWF5UhFJ9Wlm09ufhY2RtS0LLQLXo2ojq7YOQYvR6PEdlm	STUDENT	+5511987654321	\N	2026-12-11 01:08:18.559711+00	2026-12-11 01:08:18.55972+00	\N	t	f	\N	+5511987654321
01a2629e-4128-7bff-89d3-774e30d62b16	Pessoa Detalhe	f1-mxia5fo5-6foh@exemplo.com.br	$2a$12$R2m/lpBWnEEFW8bat5NVYO9tbQq89FVvxJAyoVRv52Hh.HQg4C8xi	STUDENT	+5521998765432	\N	2026-12-11 01:01:08.512089+00	2026-12-11 01:01:08.512097+00	\N	t	f	\N	+5521998765432
01a262a5-61a0-70dd-8904-1e7dc6b56771	Aluna Teclado	f1-mxiaffwc-zx3f@exemplo.com.br	$2a$12$KRujMnaUR8mU2o2kNwPCpOJkZ8hvFzHq1Rn3x128bYhhXnbj2n98O	STUDENT	+5511987654321	\N	2026-12-11 01:08:55.552595+00	2026-12-11 01:08:55.552606+00	\N	t	f	\N	+5511987654321
01a262a2-5f0f-79ee-a413-40d44159c545	Pessoa Detalhe	f1-mxiab7pi-25xz@exemplo.com.br	$2a$12$EE0YgMb3/nrR6TEvynVD0.AhLJmjGkhWffb6QQI4Kg29jKhsAvZBq	STUDENT	+5521998765432	\N	2026-12-11 01:05:38.381511+00	2026-12-11 01:05:38.38152+00	\N	t	f	\N	+5521998765432
01a262a8-6ff5-7785-93f0-0330ca8dc073	Pessoa Detalhe	f1-mxiajqmm-7kex@exemplo.com.br	$2a$12$qLvmeb4sWAERrj66/51WweOoggyyIeUHRkHONF.ofe4PDtSxraxGS	STUDENT	+5521998765432	\N	2026-12-11 01:12:15.830418+00	2026-12-11 01:12:15.830425+00	\N	t	f	\N	+5521998765432
01a26286-41a3-79e8-9f59-7309bd6d0ca0	Pessoa Detalhe	f1-mxi97q32-nj6a@exemplo.com.br	$2a$12$GlOd2n9JPmx7qscKiZ1YcOVBF7PYeMi82UQO5I1t2wcMf6EROil0a	STUDENT	+5521998765432	\N	2026-12-11 00:34:55.817575+00	2026-12-11 00:34:55.817588+00	\N	t	f	\N	+5521998765432
01a262a7-a7b1-725c-afa3-94f72623eba1	Aluna Duplo Clique	e2e-mxiain2u-uwvbt@exemplo.com.br	$2a$12$OShweKaNbjRrW1/RLmK.XuALkuIhD7bmUNpAKspYpy0PyOhFaI.Bi	STUDENT	+5511987654321	\N	2026-12-11 01:11:24.539435+00	2026-12-11 01:11:24.539449+00	\N	t	f	\N	+5511987654321
01a2629a-2308-7dc0-a0c5-bf5b6f734c1b	Aluna Duplo Clique	e2e-mxi9znff-8rcyy@exemplo.com.br	$2a$12$I3feNez3mbOHEsERCpJPhe3VdrG0txLpQXWCTI5yoxnXjSN3tNHjC	STUDENT	+5511987654321	\N	2026-12-11 00:56:38.627609+00	2026-12-11 00:56:38.62764+00	\N	t	f	\N	+5511987654321
01a2629a-2734-7517-9ee3-4f8dedd4b75b	Aluna Curiosa	e2e-mxi9zobl-x0bjl@exemplo.com.br	$2a$12$djlCGApXpwDER1nw84pbWuTz.uCuowU7NTBBd4BbMCZsp7D3HLDDS	STUDENT	+5511987654321	\N	2026-12-11 00:56:39.708085+00	2026-12-11 00:56:39.708097+00	\N	t	f	\N	+5511987654321
01a2629a-4f50-7217-a204-622b85c4583e	Aluna Axe	e2e-mxi9zw8k-0i9rk@exemplo.com.br	$2a$12$X2t5uIRXCURZjtLtEPCZ1.QThn6LsZIiAXrniQEP15EeNJQtDlpKG	STUDENT	+5511987654321	\N	2026-12-11 00:56:49.949701+00	2026-12-11 00:56:49.949711+00	\N	t	f	\N	+5511987654321
01a2629a-e4f7-7ff6-ad49-1c709896f5f3	Aluna Teclado	f1-mxia0phr-me4d@exemplo.com.br	$2a$12$qcE8CeE.LyjtrFnrUOrZUeTG3c3.OG7yylep7Bn9OEtZ8z.Ys2RDq	STUDENT	+5511987654321	\N	2026-12-11 00:57:28.298037+00	2026-12-11 00:57:28.298049+00	\N	t	f	\N	+5511987654321
01a262a7-b2c3-7479-be68-5f919e646fd2	Aluna Curiosa	e2e-mxiaip9w-13yyv@exemplo.com.br	$2a$12$WQmg/Sx7zAlttCOs0seyjeA3iLg7PZ2ykvCWCp3KNiIX9j6287xNK	STUDENT	+5511987654321	\N	2026-12-11 01:11:27.374311+00	2026-12-11 01:11:27.374321+00	\N	t	f	\N	+5511987654321
01a262ad-f51b-7cc9-8582-433ff555a708	Pessoa Detalhe	f1-mxiarhrb-fyi3@exemplo.com.br	$2a$12$QBGrn42WzBA20FAsmJZtd.mfXlou2HB6xqyz2ewOzSy0RISjO8wIC	STUDENT	+5521998765432	\N	2026-12-11 01:18:17.604008+00	2026-12-11 01:18:17.604017+00	\N	t	f	\N	+5521998765432
01a262ad-eba1-7314-9458-66638e8c277e	Aluna Teclado	f1-mxiarfp5-ey10@exemplo.com.br	$2a$12$ONPRbr9jUF8GReVSCp4H5uqxlBE2yiUJluUtOrIc3sZJj7t0omwqm	STUDENT	+5511987654321	\N	2026-12-11 01:18:15.175272+00	2026-12-11 01:18:15.175291+00	\N	t	f	\N	+5511987654321
01a262b5-1d25-73ca-a9f7-ec7729915ac7	Aluna Teclado	f1-mxib1jeg-bqgo@exemplo.com.br	$2a$12$Ui26sqbzAxCfoMez.vBldOQMrbHZWJPfMdNImMvsdQSWD41B/2KFS	STUDENT	+5511987654321	\N	2026-12-11 01:26:06.610034+00	2026-12-11 01:26:06.610045+00	\N	t	f	\N	+5511987654321
01a262b5-2b5a-7d16-af64-a05374957215	Pessoa Detalhe	f1-mxib1md9-q10f@exemplo.com.br	$2a$12$K7qBNHbaF2yDZEL9LQPJ0OPlE4bqVjbu6AqJh5MOhc3uNPo5Hoqvq	STUDENT	+5521998765432	\N	2026-12-11 01:26:10.30358+00	2026-12-11 01:26:10.303592+00	\N	t	f	\N	+5521998765432
01a262b6-d1e1-708c-9fc0-dc06fcb2c672	Aluna Teclado	f1-mxib3xlm-870i@exemplo.com.br	$2a$12$QBB92zsSR2F59nLU5aOFyOuvRud8ycoMeuLeSBVcuI0pdVdKQBaRi	STUDENT	+5511987654321	\N	2026-12-11 01:27:58.439784+00	2026-12-11 01:27:58.439795+00	\N	t	f	\N	+5511987654321
01a24856-1b18-7968-8692-6a8f90dac1d8	Administração (DEV)	admin@casadeorigem.local	$2a$12$t2H/juTaXq3AuotLqmVbIO1zIneNLrFm9ZL6hHJlgBR00gyBSA1BW	ADMIN	+5515988079571	\N	2026-12-05 22:32:12.509929+00	2026-12-05 23:28:52.604384+00	\N	t	f	2026-12-12 14:25:25.051553+00	+5515988079571
01a262b7-585d-7f47-bca3-b45a4baba131	Aluna Teclado	f1-mxib4o70-sjnl@exemplo.com.br	$2a$12$ifeD/nGWEPUlwIi7tky7cuNWgJzSVObt7WIHOmP./Zuhqg7z99ER6	STUDENT	+5511987654321	\N	2026-12-11 01:28:32.900235+00	2026-12-11 01:28:32.900293+00	\N	t	f	\N	+5511987654321
01a262b7-62f6-778e-8c81-24e6f280661d	Pessoa Detalhe	f1-mxib4qgt-ois8@exemplo.com.br	$2a$12$ZIzh1YZEP.pRG9vEdpSYUek5/miYFhsTGTB3Ei46R.J6cfgmtQWsW	STUDENT	+5521998765432	\N	2026-12-11 01:28:35.644608+00	2026-12-11 01:28:35.644663+00	\N	t	f	\N	+5521998765432
01a262b7-c0c0-7490-890d-5abb2c64038b	Aluna Teclado	f1-mxib58sh-9bq7@exemplo.com.br	$2a$12$YjFZw7OBB2/epHBNYaYc3.8V7hmSL2s2Qrpv0WKQXu3qLywCjooOG	STUDENT	+5511987654321	\N	2026-12-11 01:28:59.608091+00	2026-12-11 01:28:59.608105+00	\N	t	f	\N	+5511987654321
01a262b7-cddb-7652-b843-3b9f345d06de	Pessoa Detalhe	f1-mxib5bk0-0i8j@exemplo.com.br	$2a$12$COt6fqdoy.Uyxn0Atyl5qu.FVGpd26uJuheMIe9iTL1./K8W25h1i	STUDENT	+5521998765432	\N	2026-12-11 01:29:03.017918+00	2026-12-11 01:29:03.01793+00	\N	t	f	\N	+5521998765432
01a262b8-d303-7b19-a3c3-fd1b48006129	Aluna Teclado	f1-mxib6qzq-zfei@exemplo.com.br	$2a$12$LhRfWkRbsRGpPiOkAdo9Q.tdqnsin.o9UStUjxRi6sJML3woSr2dq	STUDENT	+5511987654321	\N	2026-12-11 01:30:09.833454+00	2026-12-11 01:30:09.833467+00	\N	t	f	\N	+5511987654321
01a262b8-dd5b-77f1-9a8f-6f960b82ce73	Pessoa Detalhe	f1-mxib6t98-9q79@exemplo.com.br	$2a$12$7A.o8aFz0XRi/6zubT0S1ubUnisQSQKacTJ.QfpoSKKMBZ26JXrnW	STUDENT	+5521998765432	\N	2026-12-11 01:30:12.476918+00	2026-12-11 01:30:12.47693+00	\N	t	f	\N	+5521998765432
01a262c2-ae04-7acc-8bb9-50c01defdd24	Aluna Teclado	f1-mxibkl6o-ew9f@exemplo.com.br	$2a$12$TlFMmrcjmWw7I34RYzaxEe8CKtzOTR.LPknhO.q8EHbqBDPkBeiPu	STUDENT	+5511987654321	\N	2026-12-11 01:40:55.69382+00	2026-12-11 01:40:55.69384+00	\N	t	f	\N	+5511987654321
01a262c2-bb46-7bf0-82fd-747c4fa454fe	Pessoa Detalhe	f1-mxibko21-n67o@exemplo.com.br	$2a$12$BtuZEjPTnL27pCJIrZCYV.e.Y8W8cRGQAZdaGddWH8GXsoq7ZSAoe	STUDENT	+5521998765432	\N	2026-12-11 01:40:59.061023+00	2026-12-11 01:40:59.061034+00	\N	t	f	\N	+5521998765432
01a262c4-f5cf-779f-9439-fb46e30e630e	Aluna Duplo Clique	e2e-mxibnszr-6nse1@exemplo.com.br	$2a$12$pENwjACSL7wapS07kbk1N.ZSkCpvxe/HxiRtawjfUwoZFjeNijmS2	STUDENT	+5511987654321	\N	2026-12-11 01:43:25.091121+00	2026-12-11 01:43:25.09113+00	\N	t	f	\N	+5511987654321
01a262c4-fe88-7946-83c0-8f779e937d35	Aluna Curiosa	e2e-mxibnup3-ka2qp@exemplo.com.br	$2a$12$LQF4/omv9XtcVBg1jAqSbe0fteBAS/XXx4iNZfRt6y5abnngXeImK	STUDENT	+5511987654321	\N	2026-12-11 01:43:27.332517+00	2026-12-11 01:43:27.332528+00	\N	t	f	\N	+5511987654321
01a262c5-1fd9-7861-b31f-1592bffce23c	Aluna Axe	e2e-mxibo1an-hbrak@exemplo.com.br	$2a$12$JV6W471/2uYavOd6021OCumVkBpOMba4v4NU7MwDxEiKkS4.17X5.	STUDENT	+5511987654321	\N	2026-12-11 01:43:35.845056+00	2026-12-11 01:43:35.845066+00	\N	t	f	\N	+5511987654321
01a262c5-b62b-70e4-84e2-e379c5d73ce3	Aluna Teclado	f1-mxiboupf-bz37@exemplo.com.br	$2a$12$uQywND3Qdl4laB7njgh.B.kxGODMm9/UhatmiNWaxK/2MeY//hO1K	STUDENT	+5511987654321	\N	2026-12-11 01:44:14.36295+00	2026-12-11 01:44:14.362959+00	\N	t	f	\N	+5511987654321
01a262c5-c5ea-7bdf-9390-1284e821645d	Pessoa Detalhe	f1-mxiboy10-5hla@exemplo.com.br	$2a$12$/l5AkYwZQLFwvM.I.yPc1eTGrY89mDRqYGVGxGc0x7VIncfyM8tN6	STUDENT	+5521998765432	\N	2026-12-11 01:44:18.448291+00	2026-12-11 01:44:18.448302+00	\N	t	f	\N	+5521998765432
01a262d5-b26a-75c2-923f-df92f2564bbf	Aluna Teclado	f1-mxicbal9-13gj@exemplo.com.br	$2a$12$rlbxpfFgW/2l8YKc7z00fuhDkLU9rJMR5gHPRAno2KsqSXlEtTnla	STUDENT	+5511987654321	\N	2026-12-11 02:01:42.028362+00	2026-12-11 02:01:42.0284+00	\N	t	f	\N	+5511987654321
01a262d5-be06-7a35-99d1-09fd4294a0ff	Pessoa Detalhe	f1-mxicbdec-7a58@exemplo.com.br	$2a$12$OUF.VNy.pGoLpWfqKpDN0.MsnmX94n/Ux9VikVj9b4nJpSS3B3JeS	STUDENT	+5521998765432	\N	2026-12-11 02:01:45.038347+00	2026-12-11 02:01:45.038359+00	\N	t	f	\N	+5521998765432
\.


--
-- Data for Name: attendance; Type: TABLE DATA; Schema: public; Owner: cdo
--

COPY public.attendance (encounter_id, enrollment_id, status, note, marked_by, marked_at) FROM stdin;
\.


--
-- Data for Name: attendance_audit; Type: TABLE DATA; Schema: public; Owner: cdo
--

COPY public.attendance_audit (id, encounter_id, enrollment_id, previous_status, new_status, previous_note, new_note, changed_by, changed_at) FROM stdin;
\.


--
-- Data for Name: cart; Type: TABLE DATA; Schema: public; Owner: cdo
--

COPY public.cart (id, user_id, status, last_activity_at, created_at, updated_at) FROM stdin;
\.


--
-- Data for Name: cart_item; Type: TABLE DATA; Schema: public; Owner: cdo
--

COPY public.cart_item (id, cart_id, kind, ref_id, plan_id, turma_id, qty, added_at) FROM stdin;
\.


--
-- Data for Name: category; Type: TABLE DATA; Schema: public; Owner: cdo
--

COPY public.category (id, name, description, created_at, updated_at) FROM stdin;
\.


--
-- Data for Name: contact_log; Type: TABLE DATA; Schema: public; Owner: cdo
--

COPY public.contact_log (id, user_id, actor_id, channel, result, note, at) FROM stdin;
\.


--
-- Data for Name: coupon; Type: TABLE DATA; Schema: public; Owner: cdo
--

COPY public.coupon (id, code, kind, value, active, created_at, updated_at, valid_from, valid_until, max_uses, max_uses_per_user, min_purchase_cents, scope, scope_course_id, scope_product_id) FROM stdin;
\.


--
-- Data for Name: coupon_usage; Type: TABLE DATA; Schema: public; Owner: cdo
--

COPY public.coupon_usage (id, coupon_id, user_id, order_id, used_at) FROM stdin;
\.


--
-- Data for Name: course; Type: TABLE DATA; Schema: public; Owner: cdo
--

COPY public.course (id, slug, title, summary, description, category_id, level, hours, benefits, cover_image, cover_estampa, cover_tone, featured, published, version, created_at, updated_at) FROM stdin;
\.


--
-- Data for Name: course_module; Type: TABLE DATA; Schema: public; Owner: cdo
--

COPY public.course_module (id, course_id, "position", title, created_at, updated_at) FROM stdin;
\.


--
-- Data for Name: customer_order; Type: TABLE DATA; Schema: public; Owner: cdo
--

COPY public.customer_order (id, number, user_id, customer_name, customer_email, subtotal_cents, discount_cents, total_cents, coupon_code, payment_method, status, idempotency_key, request_hash, created_at, updated_at) FROM stdin;
\.


--
-- Data for Name: demand_card; Type: TABLE DATA; Schema: public; Owner: cdo
--

COPY public.demand_card (id, number, source, order_id, title, type_label, customer_user_id, customer_name, items_snapshot, column_id, rank, due_date, assignee_id, paid_at, archived_at, version, created_at, moved_at) FROM stdin;
\.


--
-- Data for Name: demand_checklist_item; Type: TABLE DATA; Schema: public; Owner: cdo
--

COPY public.demand_checklist_item (id, card_id, text, done, "position", updated_at) FROM stdin;
\.


--
-- Data for Name: demand_column; Type: TABLE DATA; Schema: public; Owner: cdo
--

COPY public.demand_column (id, name, "position", kind, wip_limit, archived, version, created_at) FROM stdin;
61f580c8-d824-464a-9cef-e7720a1db83e	Recebido	0	entrada	\N	f	0	2026-12-08 13:40:40.841032+00
b48f27bb-42c2-4651-970f-240dc5603b94	Em preparo	1	normal	\N	f	0	2026-12-08 13:40:40.841032+00
311b639d-9c29-4885-bf9f-e708c599a88c	Pronto	2	normal	\N	f	0	2026-12-08 13:40:40.841032+00
847ce957-a6bf-4de4-9664-d0f51256cc56	Entregue/Retirado	3	final	\N	f	0	2026-12-08 13:40:40.841032+00
\.


--
-- Data for Name: demand_event; Type: TABLE DATA; Schema: public; Owner: cdo
--

COPY public.demand_event (id, card_id, type, from_column_id, to_column_id, actor_id, at) FROM stdin;
\.


--
-- Data for Name: demand_note; Type: TABLE DATA; Schema: public; Owner: cdo
--

COPY public.demand_note (id, card_id, author_id, text, at) FROM stdin;
\.


--
-- Data for Name: encounter; Type: TABLE DATA; Schema: public; Owner: cdo
--

COPY public.encounter (id, turma_id, date, start_time, end_time, topic, lesson_id, status, created_at, updated_at) FROM stdin;
\.


--
-- Data for Name: enrollment; Type: TABLE DATA; Schema: public; Owner: cdo
--

COPY public.enrollment (id, user_id, course_id, plan_id, order_id, started_at, last_lesson_id, turma_id, status, expires_at) FROM stdin;
\.


--
-- Data for Name: flyway_schema_history; Type: TABLE DATA; Schema: public; Owner: cdo
--

COPY public.flyway_schema_history (installed_rank, version, description, type, script, checksum, installed_by, installed_on, execution_time, success) FROM stdin;
1	1	catalog	SQL	V1__catalog.sql	-1202910973	cdo	2026-12-05 22:32:07.53117	46	t
2	2	identity and sessions	SQL	V2__identity_and_sessions.sql	948507260	cdo	2026-12-05 22:32:07.616775	22	t
3	3	orders learning notifications	SQL	V3__orders_learning_notifications.sql	701126636	cdo	2026-12-05 22:32:07.652627	34	t
4	4	course search	SQL	V4__course_search.sql	739273643	cdo	2026-12-05 22:32:07.6997	7	t
5	5	admin media reset limit	SQL	V5__admin_media_reset_limit.sql	-585921619	cdo	2026-12-05 22:32:07.716842	17	t
6	6	payment fees	SQL	V6__payment_fees.sql	2073354426	cdo	2026-12-05 22:32:07.744137	2	t
7	7	turmas attendance	SQL	V7__turmas_attendance.sql	-2085640794	cdo	2026-12-05 22:32:07.753553	36	t
8	8	admin notifications	SQL	V8__admin_notifications.sql	2020421086	cdo	2026-12-05 22:32:07.802217	16	t
9	9	panel users access profiles	SQL	V9__panel_users_access_profiles.sql	-834703987	cdo	2026-12-05 22:32:07.827754	18	t
10	10	turma reservation expiry	SQL	V10__turma_reservation_expiry.sql	-1381694732	cdo	2026-12-05 22:32:07.857493	3	t
11	11	relationship consent cart contact coupon	SQL	V11__relationship_consent_cart_contact_coupon.sql	1751812955	cdo	2026-12-05 22:32:07.868359	38	t
12	12	checkout payment pendencies	SQL	V12__checkout_payment_pendencies.sql	990008889	cdo	2026-12-05 22:32:07.919097	6	t
13	13	payment webhook events	SQL	V13__payment_webhook_events.sql	-718892265	cdo	2026-12-05 22:32:07.933813	6	t
14	14	webhook dispute marker and pix qr	SQL	V14__webhook_dispute_marker_and_pix_qr.sql	1112361177	cdo	2026-12-05 22:32:07.947403	4	t
15	15	phone e164 and recovery permissions	SQL	V15__phone_e164_and_recovery_permissions.sql	-958428595	cdo	2026-12-05 22:32:07.95868	6	t
16	16	admin action audit	SQL	V16__admin_action_audit.sql	-1602213565	cdo	2026-12-05 22:32:07.973729	8	t
17	17	recovery	SQL	V17__recovery.sql	-797766497	cdo	2026-12-06 14:21:51.247409	85	t
18	18	user preferences	SQL	V18__user_preferences.sql	1371531145	cdo	2026-12-06 14:21:51.377329	13	t
19	19	whatsapp connection	SQL	V19__whatsapp_connection.sql	1355561814	cdo	2026-12-06 14:21:51.404565	10	t
20	20	r1 permissions and audit	SQL	V20__r1_permissions_and_audit.sql	-1071061339	cdo	2026-12-08 13:40:40.636045	25	t
21	21	crm whatsapp	SQL	V21__crm_whatsapp.sql	-1718658546	cdo	2026-12-08 13:40:40.693773	86	t
22	22	whatsapp greeting	SQL	V22__whatsapp_greeting.sql	1555623089	cdo	2026-12-08 13:40:40.812235	8	t
23	23	demand	SQL	V23__demand.sql	-421887455	cdo	2026-12-08 13:40:40.832573	51	t
24	24	r1 review fixes	SQL	V24__r1_review_fixes.sql	2015600975	cdo	2026-12-08 13:40:40.904985	13	t
\.


--
-- Data for Name: funnel_counter; Type: TABLE DATA; Schema: public; Owner: cdo
--

COPY public.funnel_counter (step, total) FROM stdin;
checkout	0
purchase	0
detail	10
view	95
cart	10
\.


--
-- Data for Name: lead; Type: TABLE DATA; Schema: public; Owner: cdo
--

COPY public.lead (id, contact_id, state, source, lost_reason, converted_user_id, closed_at, version, created_at, updated_at) FROM stdin;
\.


--
-- Data for Name: lead_event; Type: TABLE DATA; Schema: public; Owner: cdo
--

COPY public.lead_event (id, seq, lead_id, type, from_state, to_state, note, actor_id, at) FROM stdin;
\.


--
-- Data for Name: lesson; Type: TABLE DATA; Schema: public; Owner: cdo
--

COPY public.lesson (id, module_id, "position", title, minutes, created_at, updated_at) FROM stdin;
\.


--
-- Data for Name: lesson_completion; Type: TABLE DATA; Schema: public; Owner: cdo
--

COPY public.lesson_completion (enrollment_id, lesson_id, completed_at) FROM stdin;
\.


--
-- Data for Name: login_attempt; Type: TABLE DATA; Schema: public; Owner: cdo
--

COPY public.login_attempt (id, email, ip, attempted_at, success) FROM stdin;
1	admin@casadeorigem.local	172.19.0.1	2026-12-05 22:34:27.14233+00	t
2	admin@casadeorigem.local	172.19.0.1	2026-12-05 22:34:27.660561+00	t
3	admin@casadeorigem.local	172.19.0.1	2026-12-05 22:34:29.075216+00	t
4	admin@casadeorigem.local	172.19.0.1	2026-12-05 22:34:29.341996+00	t
5	admin@casadeorigem.local	172.19.0.1	2026-12-05 22:34:30.742662+00	t
6	admin@casadeorigem.local	172.19.0.1	2026-12-05 22:34:32.142003+00	t
7	admin@casadeorigem.local	172.19.0.1	2026-12-05 22:34:33.191845+00	t
8	admin@casadeorigem.local	172.19.0.1	2026-12-05 22:34:44.507903+00	t
9	admin@casadeorigem.local	172.19.0.1	2026-12-05 22:34:44.725427+00	t
10	admin@casadeorigem.local	172.19.0.1	2026-12-05 22:34:46.174353+00	t
11	admin@casadeorigem.local	172.19.0.1	2026-12-05 22:34:46.407972+00	t
12	admin@casadeorigem.local	172.19.0.1	2026-12-05 22:34:47.857626+00	t
13	admin@casadeorigem.local	172.19.0.1	2026-12-05 22:34:49.15671+00	t
14	admin@casadeorigem.local	172.19.0.1	2026-12-05 22:34:50.223944+00	t
15	sonda-mxazqrdu@exemplo.com.br	172.19.0.1	2026-12-05 22:35:24.072417+00	f
16	sonda-mxazr3ng@exemplo.com.br	172.19.0.1	2026-12-05 22:35:39.969027+00	f
17	e2e-mxazr3yv-0w935@exemplo.com.br	172.19.0.1	2026-12-05 22:35:40.788598+00	f
18	sonda-mxazr5ia@exemplo.com.br	172.19.0.1	2026-12-05 22:35:42.374902+00	f
19	sonda-mxazr6qu@exemplo.com.br	172.19.0.1	2026-12-05 22:35:43.978669+00	f
20	admin@casadeorigem.local	172.19.0.1	2026-12-05 22:38:19.598495+00	t
21	admin@casadeorigem.local	172.19.0.1	2026-12-05 22:38:21.230579+00	t
22	admin@casadeorigem.local	172.19.0.1	2026-12-05 22:38:22.898107+00	t
23	admin@casadeorigem.local	172.19.0.1	2026-12-05 22:38:24.531615+00	t
24	admin@casadeorigem.local	172.19.0.1	2026-12-05 22:38:27.263658+00	t
25	admin@casadeorigem.local	172.19.0.1	2026-12-05 22:38:29.581321+00	t
26	admin@casadeorigem.local	172.19.0.1	2026-12-05 22:38:31.734661+00	t
27	sonda-mxb01966@exemplo.com.br	172.19.0.1	2026-12-05 22:43:33.682851+00	f
28	sonda-mxb01ldm@exemplo.com.br	172.19.0.1	2026-12-05 22:43:49.502474+00	f
29	sonda-mxb01lpj@exemplo.com.br	172.19.0.1	2026-12-05 22:43:49.932148+00	f
30	e2e-mxb01lpu-gtouj@exemplo.com.br	172.19.0.1	2026-12-05 22:43:50.355035+00	f
31	admin@casadeorigem.local	172.19.0.1	2026-12-05 22:46:33.762304+00	t
32	admin@casadeorigem.local	172.19.0.1	2026-12-05 22:46:35.412393+00	t
33	admin@casadeorigem.local	172.19.0.1	2026-12-05 22:46:37.09346+00	t
34	admin@casadeorigem.local	172.19.0.1	2026-12-05 22:46:38.759689+00	t
35	admin@casadeorigem.local	172.19.0.1	2026-12-05 22:46:41.528227+00	t
36	admin@casadeorigem.local	172.19.0.1	2026-12-05 22:46:43.843065+00	t
37	admin@casadeorigem.local	172.19.0.1	2026-12-05 22:46:46.010782+00	t
38	sonda-mxb0cznh@exemplo.com.br	172.19.0.1	2026-12-05 22:52:41.217556+00	f
39	sonda-mxb0dbwp@exemplo.com.br	172.19.0.1	2026-12-05 22:52:57.101794+00	f
40	e2e-mxb0dc7u-ci43y@exemplo.com.br	172.19.0.1	2026-12-05 22:52:57.914351+00	f
41	sonda-mxb0ddr5@exemplo.com.br	172.19.0.1	2026-12-05 22:52:59.494325+00	f
42	sonda-mxb0dezz@exemplo.com.br	172.19.0.1	2026-12-05 22:53:01.107835+00	f
43	admin@casadeorigem.local	172.19.0.1	2026-12-05 22:53:36.327484+00	t
44	admin@casadeorigem.local	172.19.0.1	2026-12-05 22:53:37.993668+00	t
45	admin@casadeorigem.local	172.19.0.1	2026-12-05 22:53:39.693442+00	t
46	admin@casadeorigem.local	172.19.0.1	2026-12-05 22:53:41.394224+00	t
47	admin@casadeorigem.local	172.19.0.1	2026-12-05 22:53:44.149033+00	t
48	admin@casadeorigem.local	172.19.0.1	2026-12-05 22:53:46.57755+00	t
49	admin@casadeorigem.local	172.19.0.1	2026-12-05 22:53:48.79408+00	t
50	admin@casadeorigem.local	172.19.0.1	2026-12-05 22:59:18.421518+00	t
51	admin@casadeorigem.local	172.19.0.1	2026-12-05 22:59:20.365489+00	t
52	admin@casadeorigem.local	172.19.0.1	2026-12-05 22:59:22.032145+00	t
53	admin@casadeorigem.local	172.19.0.1	2026-12-05 22:59:23.715539+00	t
54	admin@casadeorigem.local	172.19.0.1	2026-12-05 22:59:26.482309+00	t
55	admin@casadeorigem.local	172.19.0.1	2026-12-05 22:59:28.84118+00	t
56	admin@casadeorigem.local	172.19.0.1	2026-12-05 22:59:31.048947+00	t
57	admin@casadeorigem.local	172.19.0.1	2026-12-05 23:00:11.331547+00	t
58	admin@casadeorigem.local	172.19.0.1	2026-12-05 23:00:13.046951+00	t
59	admin@casadeorigem.local	172.19.0.1	2026-12-05 23:00:15.197852+00	t
60	admin@casadeorigem.local	172.19.0.1	2026-12-05 23:01:02.366335+00	t
61	admin@casadeorigem.local	172.19.0.1	2026-12-05 23:01:04.328465+00	t
62	admin@casadeorigem.local	172.19.0.1	2026-12-05 23:01:06.496251+00	t
63	admin@casadeorigem.local	172.19.0.1	2026-12-05 23:01:08.22909+00	t
64	admin@casadeorigem.local	172.19.0.1	2026-12-05 23:01:11.043194+00	t
65	admin@casadeorigem.local	172.19.0.1	2026-12-05 23:01:13.411033+00	t
66	admin@casadeorigem.local	172.19.0.1	2026-12-05 23:01:15.708765+00	t
67	admin@casadeorigem.local	172.19.0.1	2026-12-05 23:02:13.895625+00	t
68	admin@casadeorigem.local	172.19.0.1	2026-12-05 23:02:15.84219+00	t
69	admin@casadeorigem.local	172.19.0.1	2026-12-05 23:02:17.574558+00	t
70	admin@casadeorigem.local	172.19.0.1	2026-12-05 23:02:19.291835+00	t
71	admin@casadeorigem.local	172.19.0.1	2026-12-05 23:02:22.042654+00	t
72	admin@casadeorigem.local	172.19.0.1	2026-12-05 23:02:24.424917+00	t
73	admin@casadeorigem.local	172.19.0.1	2026-12-05 23:02:26.674257+00	t
74	admin@casadeorigem.local	172.19.0.1	2026-12-05 23:27:21.946203+00	t
75	admin@casadeorigem.local	172.19.0.1	2026-12-06 04:42:44.340974+00	t
76	admin@casadeorigem.local	172.19.0.1	2026-12-06 14:22:17.468636+00	t
77	admin@casadeorigem.local	172.19.0.1	2026-12-06 14:22:17.612729+00	t
78	admin@casadeorigem.local	172.19.0.1	2026-12-06 14:22:18.610635+00	t
79	admin@casadeorigem.local	172.19.0.1	2026-12-06 14:22:18.726138+00	t
80	admin@casadeorigem.local	172.19.0.1	2026-12-06 14:22:19.559856+00	t
81	admin@casadeorigem.local	172.19.0.1	2026-12-06 14:22:20.009475+00	t
82	admin@casadeorigem.local	172.19.0.1	2026-12-06 14:22:21.262606+00	t
83	admin@casadeorigem.local	172.19.0.1	2026-12-06 18:35:41.494191+00	t
84	admin@casadeorigem.local	172.19.0.1	2026-12-06 18:40:50.691542+00	t
85	admin@casadeorigem.local	172.19.0.1	2026-12-06 18:50:19.227957+00	t
86	admin@casadeorigem.local	172.19.0.1	2026-12-06 18:50:19.268833+00	t
87	admin@casadeorigem.local	172.19.0.1	2026-12-06 18:50:20.395269+00	t
88	admin@casadeorigem.local	172.19.0.1	2026-12-06 18:50:20.428812+00	t
89	admin@casadeorigem.local	172.19.0.1	2026-12-06 18:50:21.406059+00	t
90	admin@casadeorigem.local	172.19.0.1	2026-12-06 18:50:21.732123+00	t
91	admin@casadeorigem.local	172.19.0.1	2026-12-06 18:50:23.361212+00	t
92	admin@casadeorigem.local	172.19.0.1	2026-12-06 18:52:19.56619+00	t
93	admin@casadeorigem.local	172.19.0.1	2026-12-06 18:52:19.622044+00	t
94	admin@casadeorigem.local	172.19.0.1	2026-12-06 18:52:20.789139+00	t
95	admin@casadeorigem.local	172.19.0.1	2026-12-06 18:52:20.821243+00	t
96	admin@casadeorigem.local	172.19.0.1	2026-12-06 18:52:21.722631+00	t
97	admin@casadeorigem.local	172.19.0.1	2026-12-06 18:52:22.043272+00	t
98	admin@casadeorigem.local	172.19.0.1	2026-12-06 18:52:23.604315+00	t
99	admin@casadeorigem.local	172.19.0.1	2026-12-06 18:52:42.346182+00	t
125	admin@casadeorigem.local	172.19.0.1	2026-12-07 02:48:16.665263+00	t
126	admin@casadeorigem.local	172.19.0.1	2026-12-07 02:48:16.740999+00	t
127	admin@casadeorigem.local	172.19.0.1	2026-12-07 02:48:17.81479+00	t
128	admin@casadeorigem.local	172.19.0.1	2026-12-07 02:48:17.988733+00	t
129	admin@casadeorigem.local	172.19.0.1	2026-12-07 02:48:18.887807+00	t
130	admin@casadeorigem.local	172.19.0.1	2026-12-07 02:48:19.474066+00	t
131	admin@casadeorigem.local	172.19.0.1	2026-12-07 02:48:20.690026+00	t
132	admin@casadeorigem.local	172.19.0.1	2026-12-07 03:11:07.531862+00	t
133	admin@casadeorigem.local	172.19.0.1	2026-12-07 03:25:10.41098+00	t
134	admin@casadeorigem.local	172.19.0.1	2026-12-07 03:25:26.555713+00	t
166	admin@casadeorigem.local	172.19.0.1	2026-12-07 23:20:26.456438+00	t
167	admin@casadeorigem.local	172.19.0.1	2026-12-08 13:42:32.573896+00	t
168	admin@casadeorigem.local	172.19.0.1	2026-12-08 13:42:33.504428+00	t
169	admin@casadeorigem.local	172.19.0.1	2026-12-08 13:42:34.320902+00	t
170	admin@casadeorigem.local	172.19.0.1	2026-12-08 13:42:35.506344+00	t
171	admin@casadeorigem.local	172.19.0.1	2026-12-08 13:42:36.619868+00	t
172	admin@casadeorigem.local	172.19.0.1	2026-12-08 13:42:38.121551+00	t
173	admin@casadeorigem.local	172.19.0.1	2026-12-08 13:42:39.486074+00	t
174	admin@casadeorigem.local	172.19.0.1	2026-12-08 13:46:48.06374+00	t
175	admin@casadeorigem.local	172.19.0.1	2026-12-08 13:47:03.965755+00	t
176	admin@casadeorigem.local	172.19.0.1	2026-12-09 01:00:38.294073+00	t
177	admin@casadeorigem.local	172.19.0.1	2026-12-09 01:05:47.356634+00	t
178	admin@casadeorigem.local	172.19.0.1	2026-12-09 14:18:49.379948+00	t
211	sonda-mxi8j970@exemplo.com.br	172.19.0.1	2026-12-11 00:15:53.736675+00	f
212	sonda-mxi8j9dd@exemplo.com.br	172.19.0.1	2026-12-11 00:15:53.910524+00	f
213	e2e-mxi8j9ss-ph1hi@exemplo.com.br	172.19.0.1	2026-12-11 00:15:54.567864+00	f
214	sonda-mxi8ja86@exemplo.com.br	172.19.0.1	2026-12-11 00:15:55.019352+00	f
215	sonda-mxi8jba9@exemplo.com.br	172.19.0.1	2026-12-11 00:15:56.39179+00	f
216	sonda-mxi8jbzu@exemplo.com.br	172.19.0.1	2026-12-11 00:15:57.311347+00	f
217	sonda-mxi8jgh0@exemplo.com.br	172.19.0.1	2026-12-11 00:16:03.114001+00	f
218	admin@casadeorigem.local	172.19.0.1	2026-12-11 00:16:48.903956+00	t
219	admin@casadeorigem.local	172.19.0.1	2026-12-11 00:16:49.114263+00	t
220	admin@casadeorigem.local	172.19.0.1	2026-12-11 00:16:49.147742+00	t
221	admin@casadeorigem.local	172.19.0.1	2026-12-11 00:16:49.665848+00	t
222	admin@casadeorigem.local	172.19.0.1	2026-12-11 00:16:50.114553+00	t
223	admin@casadeorigem.local	172.19.0.1	2026-12-11 00:16:50.607752+00	t
224	admin@casadeorigem.local	172.19.0.1	2026-12-11 00:16:50.916881+00	t
225	admin@casadeorigem.local	172.19.0.1	2026-12-11 00:23:34.431469+00	t
226	admin@casadeorigem.local	172.19.0.1	2026-12-11 00:23:34.77826+00	t
227	admin@casadeorigem.local	172.19.0.1	2026-12-11 00:23:34.807243+00	t
228	admin@casadeorigem.local	172.19.0.1	2026-12-11 00:23:35.849021+00	t
229	admin@casadeorigem.local	172.19.0.1	2026-12-11 00:23:35.849022+00	t
230	admin@casadeorigem.local	172.19.0.1	2026-12-11 00:23:35.867509+00	t
231	admin@casadeorigem.local	172.19.0.1	2026-12-11 00:23:37.203198+00	t
232	admin@casadeorigem.local	172.19.0.1	2026-12-11 00:34:53.920344+00	t
233	admin@casadeorigem.local	172.19.0.1	2026-12-11 00:34:54.018986+00	t
234	admin@casadeorigem.local	172.19.0.1	2026-12-11 00:34:54.139905+00	t
235	admin@casadeorigem.local	172.19.0.1	2026-12-11 00:34:54.236616+00	t
236	admin@casadeorigem.local	172.19.0.1	2026-12-11 00:34:54.940183+00	t
237	admin@casadeorigem.local	172.19.0.1	2026-12-11 00:34:55.026324+00	t
238	admin@casadeorigem.local	172.19.0.1	2026-12-11 00:34:55.320321+00	t
239	admin@casadeorigem.local	172.19.0.1	2026-12-11 00:37:10.822436+00	t
240	sonda-mxi9zllb@exemplo.com.br	172.19.0.1	2026-12-11 00:56:35.945501+00	f
241	sonda-mxi9zm9b@exemplo.com.br	172.19.0.1	2026-12-11 00:56:36.725358+00	f
242	e2e-mxi9zmm9-lwfpv@exemplo.com.br	172.19.0.1	2026-12-11 00:56:37.322099+00	f
243	sonda-mxi9zn30@exemplo.com.br	172.19.0.1	2026-12-11 00:56:37.793703+00	f
244	sonda-mxi9znvr@exemplo.com.br	172.19.0.1	2026-12-11 00:56:38.830153+00	f
245	sonda-mxi9zooe@exemplo.com.br	172.19.0.1	2026-12-11 00:56:39.860432+00	f
246	sonda-mxi9zp9c@exemplo.com.br	172.19.0.1	2026-12-11 00:56:40.614537+00	f
247	admin@casadeorigem.local	172.19.0.1	2026-12-11 00:57:28.729141+00	t
248	admin@casadeorigem.local	172.19.0.1	2026-12-11 00:57:28.731594+00	t
249	admin@casadeorigem.local	172.19.0.1	2026-12-11 00:57:28.99526+00	t
250	admin@casadeorigem.local	172.19.0.1	2026-12-11 00:57:29.16047+00	t
251	admin@casadeorigem.local	172.19.0.1	2026-12-11 00:57:29.34663+00	t
252	admin@casadeorigem.local	172.19.0.1	2026-12-11 00:57:29.925665+00	t
253	admin@casadeorigem.local	172.19.0.1	2026-12-11 00:57:29.993149+00	t
254	sonda-mxia4c43@exemplo.com.br	172.19.0.1	2026-12-11 01:00:16.857866+00	f
255	sonda-mxia4ch3@exemplo.com.br	172.19.0.1	2026-12-11 01:00:17.324453+00	f
256	e2e-mxia4crf-7d9nz@exemplo.com.br	172.19.0.1	2026-12-11 01:00:17.829653+00	f
257	sonda-mxia4d88@exemplo.com.br	172.19.0.1	2026-12-11 01:00:18.30069+00	f
258	sonda-mxia4e09@exemplo.com.br	172.19.0.1	2026-12-11 01:00:19.311523+00	f
259	sonda-mxia4epy@exemplo.com.br	172.19.0.1	2026-12-11 01:00:20.237198+00	f
260	sonda-mxia4f8g@exemplo.com.br	172.19.0.1	2026-12-11 01:00:20.901835+00	f
261	admin@casadeorigem.local	172.19.0.1	2026-12-11 01:01:07.229221+00	t
262	admin@casadeorigem.local	172.19.0.1	2026-12-11 01:01:07.393564+00	t
267	admin@casadeorigem.local	172.19.0.1	2026-12-11 01:01:08.577333+00	t
263	admin@casadeorigem.local	172.19.0.1	2026-12-11 01:01:07.747017+00	t
264	admin@casadeorigem.local	172.19.0.1	2026-12-11 01:01:07.806532+00	t
265	admin@casadeorigem.local	172.19.0.1	2026-12-11 01:01:07.860991+00	t
266	admin@casadeorigem.local	172.19.0.1	2026-12-11 01:01:08.34779+00	t
268	admin@casadeorigem.local	172.19.0.1	2026-12-11 01:03:34.354349+00	t
269	admin@casadeorigem.local	172.19.0.1	2026-12-11 01:03:34.368914+00	t
270	admin@casadeorigem.local	172.19.0.1	2026-12-11 01:03:36.954075+00	t
271	admin@casadeorigem.local	172.19.0.1	2026-12-11 01:03:36.971507+00	t
272	admin@casadeorigem.local	172.19.0.1	2026-12-11 01:03:39.755018+00	t
273	admin@casadeorigem.local	172.19.0.1	2026-12-11 01:05:35.496621+00	t
274	admin@casadeorigem.local	172.19.0.1	2026-12-11 01:05:35.595064+00	t
275	admin@casadeorigem.local	172.19.0.1	2026-12-11 01:05:35.819137+00	t
276	admin@casadeorigem.local	172.19.0.1	2026-12-11 01:05:36.134677+00	t
277	admin@casadeorigem.local	172.19.0.1	2026-12-11 01:05:36.438429+00	t
278	admin@casadeorigem.local	172.19.0.1	2026-12-11 01:05:36.444966+00	t
279	admin@casadeorigem.local	172.19.0.1	2026-12-11 01:05:37.034668+00	t
280	admin@casadeorigem.local	172.19.0.1	2026-12-11 01:05:37.380863+00	t
281	admin@casadeorigem.local	172.19.0.1	2026-12-11 01:05:37.690097+00	t
282	admin@casadeorigem.local	172.19.0.1	2026-12-11 01:05:38.746359+00	t
283	admin@casadeorigem.local	172.19.0.1	2026-12-11 01:05:58.042367+00	t
284	admin@casadeorigem.local	172.19.0.1	2026-12-11 01:05:58.073942+00	t
285	admin@casadeorigem.local	172.19.0.1	2026-12-11 01:05:58.119948+00	t
286	admin@casadeorigem.local	172.19.0.1	2026-12-11 01:05:58.119948+00	t
287	admin@casadeorigem.local	172.19.0.1	2026-12-11 01:06:22.275277+00	t
288	admin@casadeorigem.local	172.19.0.1	2026-12-11 01:06:22.423809+00	t
289	admin@casadeorigem.local	172.19.0.1	2026-12-11 01:06:22.423809+00	t
290	admin@casadeorigem.local	172.19.0.1	2026-12-11 01:06:22.423813+00	t
291	sonda-mxiaeddx@exemplo.com.br	172.19.0.1	2026-12-11 01:08:05.150823+00	f
292	sonda-mxiaedjh@exemplo.com.br	172.19.0.1	2026-12-11 01:08:05.26747+00	f
293	e2e-mxiaee0e-c8ht9@exemplo.com.br	172.19.0.1	2026-12-11 01:08:06.011785+00	f
294	sonda-mxiaeei0@exemplo.com.br	172.19.0.1	2026-12-11 01:08:06.508049+00	f
295	sonda-mxiaeg25@exemplo.com.br	172.19.0.1	2026-12-11 01:08:08.529828+00	f
296	sonda-mxiaegs7@exemplo.com.br	172.19.0.1	2026-12-11 01:08:09.478847+00	f
297	sonda-mxiaeh1k@exemplo.com.br	172.19.0.1	2026-12-11 01:08:09.806291+00	f
298	admin@casadeorigem.local	172.19.0.1	2026-12-11 01:08:55.892086+00	t
299	admin@casadeorigem.local	172.19.0.1	2026-12-11 01:08:55.909294+00	t
300	admin@casadeorigem.local	172.19.0.1	2026-12-11 01:08:56.246211+00	t
301	admin@casadeorigem.local	172.19.0.1	2026-12-11 01:08:56.562368+00	t
302	admin@casadeorigem.local	172.19.0.1	2026-12-11 01:08:56.862897+00	t
303	admin@casadeorigem.local	172.19.0.1	2026-12-11 01:08:57.077749+00	t
304	admin@casadeorigem.local	172.19.0.1	2026-12-11 01:08:57.109855+00	t
305	admin@casadeorigem.local	172.19.0.1	2026-12-11 01:08:57.462246+00	t
306	admin@casadeorigem.local	172.19.0.1	2026-12-11 01:08:58.595605+00	t
307	admin@casadeorigem.local	172.19.0.1	2026-12-11 01:08:58.729243+00	t
308	sonda-mxiailhk@exemplo.com.br	172.19.0.1	2026-12-11 01:11:22.189617+00	f
309	sonda-mxiaim12@exemplo.com.br	172.19.0.1	2026-12-11 01:11:22.891851+00	f
310	e2e-mxiaimap-432yh@exemplo.com.br	172.19.0.1	2026-12-11 01:11:23.369144+00	f
311	sonda-mxiaimrc@exemplo.com.br	172.19.0.1	2026-12-11 01:11:23.83781+00	f
312	sonda-mxiaiows@exemplo.com.br	172.19.0.1	2026-12-11 01:11:26.625217+00	f
313	sonda-mxiaipjk@exemplo.com.br	172.19.0.1	2026-12-11 01:11:27.445888+00	f
314	sonda-mxiaipms@exemplo.com.br	172.19.0.1	2026-12-11 01:11:27.561535+00	f
315	admin@casadeorigem.local	172.19.0.1	2026-12-11 01:12:13.538248+00	t
316	admin@casadeorigem.local	172.19.0.1	2026-12-11 01:12:13.750035+00	t
317	admin@casadeorigem.local	172.19.0.1	2026-12-11 01:12:14.126169+00	t
318	admin@casadeorigem.local	172.19.0.1	2026-12-11 01:12:14.185614+00	t
319	admin@casadeorigem.local	172.19.0.1	2026-12-11 01:12:14.472766+00	t
320	admin@casadeorigem.local	172.19.0.1	2026-12-11 01:12:14.53594+00	t
321	admin@casadeorigem.local	172.19.0.1	2026-12-11 01:12:14.799261+00	t
322	admin@casadeorigem.local	172.19.0.1	2026-12-11 01:12:15.247391+00	t
323	admin@casadeorigem.local	172.19.0.1	2026-12-11 01:12:16.183449+00	t
324	admin@casadeorigem.local	172.19.0.1	2026-12-11 01:12:16.435333+00	t
325	admin@casadeorigem.local	172.19.0.1	2026-12-11 01:14:42.158348+00	t
326	admin@casadeorigem.local	172.19.0.1	2026-12-11 01:14:42.191518+00	t
327	admin@casadeorigem.local	172.19.0.1	2026-12-11 01:14:44.225439+00	t
328	admin@casadeorigem.local	172.19.0.1	2026-12-11 01:14:44.292489+00	t
329	admin@casadeorigem.local	172.19.0.1	2026-12-11 01:14:46.124481+00	t
330	sonda-mxiaqczq@exemplo.com.br	172.19.0.1	2026-12-11 01:17:24.427415+00	f
331	sonda-mxiaqdlp@exemplo.com.br	172.19.0.1	2026-12-11 01:17:25.2193+00	f
332	e2e-mxiaqdvt-m1wfc@exemplo.com.br	172.19.0.1	2026-12-11 01:17:25.705872+00	f
333	sonda-mxiaqebu@exemplo.com.br	172.19.0.1	2026-12-11 01:17:26.161264+00	f
334	sonda-mxiaqfyx@exemplo.com.br	172.19.0.1	2026-12-11 01:17:28.285712+00	f
335	sonda-mxiaqgon@exemplo.com.br	172.19.0.1	2026-12-11 01:17:29.220142+00	f
336	sonda-mxiaqgup@exemplo.com.br	172.19.0.1	2026-12-11 01:17:29.430633+00	f
337	admin@casadeorigem.local	172.19.0.1	2026-12-11 01:18:15.501841+00	t
338	admin@casadeorigem.local	172.19.0.1	2026-12-11 01:18:15.536353+00	t
339	admin@casadeorigem.local	172.19.0.1	2026-12-11 01:18:15.886312+00	t
340	admin@casadeorigem.local	172.19.0.1	2026-12-11 01:18:16.439766+00	t
341	admin@casadeorigem.local	172.19.0.1	2026-12-11 01:18:16.540979+00	t
342	admin@casadeorigem.local	172.19.0.1	2026-12-11 01:18:16.584623+00	t
343	admin@casadeorigem.local	172.19.0.1	2026-12-11 01:18:16.60419+00	t
344	admin@casadeorigem.local	172.19.0.1	2026-12-11 01:18:17.001734+00	t
345	admin@casadeorigem.local	172.19.0.1	2026-12-11 01:18:18.072492+00	t
346	admin@casadeorigem.local	172.19.0.1	2026-12-11 01:18:18.543868+00	t
347	admin@casadeorigem.local	172.19.0.1	2026-12-11 01:26:06.637894+00	t
348	admin@casadeorigem.local	172.19.0.1	2026-12-11 01:26:06.959228+00	t
349	admin@casadeorigem.local	172.19.0.1	2026-12-11 01:26:07.00667+00	t
350	admin@casadeorigem.local	172.19.0.1	2026-12-11 01:26:07.15944+00	t
351	admin@casadeorigem.local	172.19.0.1	2026-12-11 01:26:07.469241+00	t
352	admin@casadeorigem.local	172.19.0.1	2026-12-11 01:26:07.937133+00	t
353	admin@casadeorigem.local	172.19.0.1	2026-12-11 01:26:07.937076+00	t
354	admin@casadeorigem.local	172.19.0.1	2026-12-11 01:26:08.450425+00	t
355	admin@casadeorigem.local	172.19.0.1	2026-12-11 01:26:08.559738+00	t
357	admin@casadeorigem.local	172.19.0.1	2026-12-11 01:26:10.098085+00	t
359	admin@casadeorigem.local	172.19.0.1	2026-12-11 01:27:58.2418+00	t
362	admin@casadeorigem.local	172.19.0.1	2026-12-11 01:27:58.994012+00	t
363	admin@casadeorigem.local	172.19.0.1	2026-12-11 01:27:59.496672+00	t
364	admin@casadeorigem.local	172.19.0.1	2026-12-11 01:27:59.702574+00	t
367	admin@casadeorigem.local	172.19.0.1	2026-12-11 01:28:00.509986+00	t
368	admin@casadeorigem.local	172.19.0.1	2026-12-11 01:28:00.548489+00	t
373	admin@casadeorigem.local	172.19.0.1	2026-12-11 01:28:33.48294+00	t
374	admin@casadeorigem.local	172.19.0.1	2026-12-11 01:28:33.50605+00	t
377	admin@casadeorigem.local	172.19.0.1	2026-12-11 01:28:34.34101+00	t
382	admin@casadeorigem.local	172.19.0.1	2026-12-11 01:28:36.44607+00	t
385	admin@casadeorigem.local	172.19.0.1	2026-12-11 01:29:00.024255+00	t
387	admin@casadeorigem.local	172.19.0.1	2026-12-11 01:29:00.747914+00	t
388	admin@casadeorigem.local	172.19.0.1	2026-12-11 01:29:00.902752+00	t
392	admin@casadeorigem.local	172.19.0.1	2026-12-11 01:29:02.136671+00	t
393	admin@casadeorigem.local	172.19.0.1	2026-12-11 01:29:03.130955+00	t
396	admin@casadeorigem.local	172.19.0.1	2026-12-11 01:30:09.92992+00	t
400	admin@casadeorigem.local	172.19.0.1	2026-12-11 01:30:11.35874+00	t
403	admin@casadeorigem.local	172.19.0.1	2026-12-11 01:30:11.468182+00	t
404	admin@casadeorigem.local	172.19.0.1	2026-12-11 01:30:11.68096+00	t
407	admin@casadeorigem.local	172.19.0.1	2026-12-11 01:33:56.810015+00	t
356	admin@casadeorigem.local	172.19.0.1	2026-12-11 01:26:09.474233+00	t
360	admin@casadeorigem.local	172.19.0.1	2026-12-11 01:27:58.774749+00	t
381	admin@casadeorigem.local	172.19.0.1	2026-12-11 01:28:36.023412+00	t
390	admin@casadeorigem.local	172.19.0.1	2026-12-11 01:29:01.075673+00	t
394	admin@casadeorigem.local	172.19.0.1	2026-12-11 01:29:03.174366+00	t
397	admin@casadeorigem.local	172.19.0.1	2026-12-11 01:30:10.292352+00	t
402	admin@casadeorigem.local	172.19.0.1	2026-12-11 01:30:11.40309+00	t
358	admin@casadeorigem.local	172.19.0.1	2026-12-11 01:26:10.098144+00	t
366	admin@casadeorigem.local	172.19.0.1	2026-12-11 01:28:00.405553+00	t
375	admin@casadeorigem.local	172.19.0.1	2026-12-11 01:28:33.571833+00	t
379	admin@casadeorigem.local	172.19.0.1	2026-12-11 01:28:34.718248+00	t
395	admin@casadeorigem.local	172.19.0.1	2026-12-11 01:30:09.83827+00	t
405	admin@casadeorigem.local	172.19.0.1	2026-12-11 01:30:13.094801+00	t
406	admin@casadeorigem.local	172.19.0.1	2026-12-11 01:30:13.183104+00	t
361	admin@casadeorigem.local	172.19.0.1	2026-12-11 01:27:58.900299+00	t
378	admin@casadeorigem.local	172.19.0.1	2026-12-11 01:28:34.666015+00	t
384	admin@casadeorigem.local	172.19.0.1	2026-12-11 01:28:59.943666+00	t
386	admin@casadeorigem.local	172.19.0.1	2026-12-11 01:29:00.131746+00	t
391	admin@casadeorigem.local	172.19.0.1	2026-12-11 01:29:01.309743+00	t
365	admin@casadeorigem.local	172.19.0.1	2026-12-11 01:27:59.728383+00	t
376	admin@casadeorigem.local	172.19.0.1	2026-12-11 01:28:33.943892+00	t
380	admin@casadeorigem.local	172.19.0.1	2026-12-11 01:28:34.763819+00	t
401	admin@casadeorigem.local	172.19.0.1	2026-12-11 01:30:11.373261+00	t
369	admin@casadeorigem.local	172.19.0.1	2026-12-11 01:28:01.641922+00	t
370	admin@casadeorigem.local	172.19.0.1	2026-12-11 01:28:02.180727+00	t
371	admin@casadeorigem.local	172.19.0.1	2026-12-11 01:28:32.741264+00	t
372	admin@casadeorigem.local	172.19.0.1	2026-12-11 01:28:33.336046+00	t
383	admin@casadeorigem.local	172.19.0.1	2026-12-11 01:28:59.707973+00	t
389	admin@casadeorigem.local	172.19.0.1	2026-12-11 01:29:01.038333+00	t
398	admin@casadeorigem.local	172.19.0.1	2026-12-11 01:30:10.488017+00	t
399	admin@casadeorigem.local	172.19.0.1	2026-12-11 01:30:10.556742+00	t
408	admin@casadeorigem.local	172.19.0.1	2026-12-11 01:40:55.338783+00	t
409	admin@casadeorigem.local	172.19.0.1	2026-12-11 01:40:55.499432+00	t
410	admin@casadeorigem.local	172.19.0.1	2026-12-11 01:40:55.582861+00	t
411	admin@casadeorigem.local	172.19.0.1	2026-12-11 01:40:55.651257+00	t
412	admin@casadeorigem.local	172.19.0.1	2026-12-11 01:40:56.211399+00	t
413	admin@casadeorigem.local	172.19.0.1	2026-12-11 01:40:56.324224+00	t
414	admin@casadeorigem.local	172.19.0.1	2026-12-11 01:40:56.678236+00	t
415	admin@casadeorigem.local	172.19.0.1	2026-12-11 01:40:57.090857+00	t
416	admin@casadeorigem.local	172.19.0.1	2026-12-11 01:40:57.429155+00	t
417	admin@casadeorigem.local	172.19.0.1	2026-12-11 01:40:57.652408+00	t
418	admin@casadeorigem.local	172.19.0.1	2026-12-11 01:40:57.652409+00	t
419	admin@casadeorigem.local	172.19.0.1	2026-12-11 01:40:58.879613+00	t
420	sonda-mxibnrhi@exemplo.com.br	172.19.0.1	2026-12-11 01:43:22.861946+00	f
421	sonda-mxibnrxi@exemplo.com.br	172.19.0.1	2026-12-11 01:43:23.44073+00	f
422	e2e-mxibns7q-c2svh@exemplo.com.br	172.19.0.1	2026-12-11 01:43:23.927389+00	f
423	sonda-mxibnso4@exemplo.com.br	172.19.0.1	2026-12-11 01:43:24.395234+00	f
424	sonda-mxibnubn@exemplo.com.br	172.19.0.1	2026-12-11 01:43:26.538067+00	f
425	sonda-mxibnutf@exemplo.com.br	172.19.0.1	2026-12-11 01:43:27.178111+00	f
426	sonda-mxibnv1w@exemplo.com.br	172.19.0.1	2026-12-11 01:43:27.482886+00	f
427	admin@casadeorigem.local	172.19.0.1	2026-12-11 01:44:14.398376+00	t
428	admin@casadeorigem.local	172.19.0.1	2026-12-11 01:44:14.735561+00	t
429	admin@casadeorigem.local	172.19.0.1	2026-12-11 01:44:14.998295+00	t
430	admin@casadeorigem.local	172.19.0.1	2026-12-11 01:44:15.129017+00	t
431	admin@casadeorigem.local	172.19.0.1	2026-12-11 01:44:15.181596+00	t
432	admin@casadeorigem.local	172.19.0.1	2026-12-11 01:44:15.551357+00	t
433	admin@casadeorigem.local	172.19.0.1	2026-12-11 01:44:15.966039+00	t
434	admin@casadeorigem.local	172.19.0.1	2026-12-11 01:44:16.194556+00	t
435	admin@casadeorigem.local	172.19.0.1	2026-12-11 01:44:17.27706+00	t
436	admin@casadeorigem.local	172.19.0.1	2026-12-11 01:44:17.721623+00	t
437	admin@casadeorigem.local	172.19.0.1	2026-12-11 01:44:17.77746+00	t
438	admin@casadeorigem.local	172.19.0.1	2026-12-11 01:44:18.137598+00	t
439	admin@casadeorigem.local	172.19.0.1	2026-12-11 02:01:41.444228+00	t
440	admin@casadeorigem.local	172.19.0.1	2026-12-11 02:01:41.444283+00	t
441	admin@casadeorigem.local	172.19.0.1	2026-12-11 02:01:41.866242+00	t
442	admin@casadeorigem.local	172.19.0.1	2026-12-11 02:01:42.019078+00	t
443	admin@casadeorigem.local	172.19.0.1	2026-12-11 02:01:42.068524+00	t
444	admin@casadeorigem.local	172.19.0.1	2026-12-11 02:01:42.853489+00	t
445	admin@casadeorigem.local	172.19.0.1	2026-12-11 02:01:43.151759+00	t
446	admin@casadeorigem.local	172.19.0.1	2026-12-11 02:01:43.715047+00	t
447	admin@casadeorigem.local	172.19.0.1	2026-12-11 02:01:43.793913+00	t
448	admin@casadeorigem.local	172.19.0.1	2026-12-11 02:01:43.890536+00	t
449	admin@casadeorigem.local	172.19.0.1	2026-12-11 02:01:44.286001+00	t
450	admin@casadeorigem.local	172.19.0.1	2026-12-11 02:01:45.673101+00	t
451	admin@casadeorigem.local	172.19.0.1	2026-12-12 14:25:25.051553+00	t
\.


--
-- Data for Name: media_asset; Type: TABLE DATA; Schema: public; Owner: cdo
--

COPY public.media_asset (id, filename, content_type, size_bytes, storage_key, created_at) FROM stdin;
\.


--
-- Data for Name: notification; Type: TABLE DATA; Schema: public; Owner: cdo
--

COPY public.notification (id, seq, user_id, type, title, message, href, created_at, read_at, source_id) FROM stdin;
\.


--
-- Data for Name: notification_outbox; Type: TABLE DATA; Schema: public; Owner: cdo
--

COPY public.notification_outbox (id, kind, recipient, subject, body, channel, created_at, delivered_at) FROM stdin;
\.


--
-- Data for Name: notification_preference; Type: TABLE DATA; Schema: public; Owner: cdo
--

COPY public.notification_preference (user_id, sound_enabled, updated_at) FROM stdin;
\.


--
-- Data for Name: notification_subscription; Type: TABLE DATA; Schema: public; Owner: cdo
--

COPY public.notification_subscription (user_id, type) FROM stdin;
\.


--
-- Data for Name: order_item; Type: TABLE DATA; Schema: public; Owner: cdo
--

COPY public.order_item (id, order_id, "position", kind, ref_id, plan_id, title, detail, unit_price_cents, qty, turma_id) FROM stdin;
\.


--
-- Data for Name: password_reset_request; Type: TABLE DATA; Schema: public; Owner: cdo
--

COPY public.password_reset_request (id, email, ip, requested_at) FROM stdin;
1	qualquer@exemplo.com.br	172.19.0.1	2026-12-05 22:35:44.786702+00
2	qualquer@exemplo.com.br	172.19.0.1	2026-12-05 22:43:52.012456+00
3	qualquer@exemplo.com.br	172.19.0.1	2026-12-05 22:53:01.907939+00
4	qualquer@exemplo.com.br	172.19.0.1	2026-12-11 00:15:59.636977+00
5	qualquer@exemplo.com.br	172.19.0.1	2026-12-11 00:56:40.379708+00
6	qualquer@exemplo.com.br	172.19.0.1	2026-12-11 01:00:20.679356+00
7	qualquer@exemplo.com.br	172.19.0.1	2026-12-11 01:08:09.96499+00
8	qualquer@exemplo.com.br	172.19.0.1	2026-12-11 01:11:27.902281+00
9	qualquer@exemplo.com.br	172.19.0.1	2026-12-11 01:17:29.670143+00
10	qualquer@exemplo.com.br	172.19.0.1	2026-12-11 01:43:27.642414+00
\.


--
-- Data for Name: password_reset_token; Type: TABLE DATA; Schema: public; Owner: cdo
--

COPY public.password_reset_token (id, user_id, token_hash, expires_at, used_at, created_at) FROM stdin;
\.


--
-- Data for Name: payment; Type: TABLE DATA; Schema: public; Owner: cdo
--

COPY public.payment (id, order_id, provider, method, status, external_ref, created_at, fee_cents, fee_source, qr_code, qr_code_base64) FROM stdin;
\.


--
-- Data for Name: payment_owner_preference; Type: TABLE DATA; Schema: public; Owner: cdo
--

COPY public.payment_owner_preference (user_id, abacatepay_intro_seen, updated_at) FROM stdin;
\.


--
-- Data for Name: payment_webhook_event; Type: TABLE DATA; Schema: public; Owner: cdo
--

COPY public.payment_webhook_event (id, event_id, charge_id, event_type, resulting_status, dev_mode, received_at) FROM stdin;
\.


--
-- Data for Name: plan; Type: TABLE DATA; Schema: public; Owner: cdo
--

COPY public.plan (id, course_id, "position", name, description, modality, access, price_cents, promo_price_cents, features, created_at, updated_at) FROM stdin;
\.


--
-- Data for Name: product; Type: TABLE DATA; Schema: public; Owner: cdo
--

COPY public.product (id, slug, name, summary, description, price_cents, promo_price_cents, stock, cover_image, cover_estampa, cover_tone, featured, published, version, created_at, updated_at) FROM stdin;
\.


--
-- Data for Name: recovery_event; Type: TABLE DATA; Schema: public; Owner: cdo
--

COPY public.recovery_event (id, opportunity_id, type, actor_id, stage, result, purpose, mode, note, next_action, next_action_at, assignee_id, template_version, at) FROM stdin;
\.


--
-- Data for Name: recovery_opportunity; Type: TABLE DATA; Schema: public; Owner: cdo
--

COPY public.recovery_opportunity (id, user_id, stage, state, assignee_id, value_cents, items_snapshot, order_id, signal_at, detected_at, last_activity_at, closed_at, recovered_order_id, recovered_cents, last_result, next_action, next_action_at, contact_count, first_contact_at, version) FROM stdin;
\.


--
-- Data for Name: recovery_settings; Type: TABLE DATA; Schema: public; Owner: cdo
--

COPY public.recovery_settings (id, cart_abandon_minutes, checkout_unpaid_minutes, close_after_days, new_signal_hours, require_promotional_consent_for_service, message_template, version, updated_at, updated_by) FROM stdin;
1	120	30	30	24	f	Oi, {primeiroNome}! Aqui é da Casa de Origem. Vi que você se interessou por {item}. Ficou alguma dúvida? Posso te ajudar a concluir.	0	2026-12-06 14:21:51.278846+00	\N
\.


--
-- Data for Name: spring_session; Type: TABLE DATA; Schema: public; Owner: cdo
--

COPY public.spring_session (primary_id, session_id, creation_time, last_access_time, max_inactive_interval, expiry_time, principal_name) FROM stdin;
22b3d39f-ed44-4e22-b528-125ba3ac18f7	7cb46ce3-70f1-40c9-9777-59e21251471a	1797085525522	1797086439316	28800	1797115239316	01a24856-1b18-7968-8692-6a8f90dac1d8
\.


--
-- Data for Name: spring_session_attributes; Type: TABLE DATA; Schema: public; Owner: cdo
--

COPY public.spring_session_attributes (session_primary_id, attribute_name, attribute_bytes) FROM stdin;
22b3d39f-ed44-4e22-b528-125ba3ac18f7	SPRING_SECURITY_CONTEXT	\\xaced00057372003d6f72672e737072696e676672616d65776f726b2e73656375726974792e636f72652e636f6e746578742e5365637572697479436f6e74657874496d706c000000000000026c0200014c000e61757468656e7469636174696f6e7400324c6f72672f737072696e676672616d65776f726b2f73656375726974792f636f72652f41757468656e7469636174696f6e3b78707372004f6f72672e737072696e676672616d65776f726b2e73656375726974792e61757468656e7469636174696f6e2e557365726e616d6550617373776f726441757468656e7469636174696f6e546f6b656e000000000000026c0200024c000b63726564656e7469616c737400124c6a6176612f6c616e672f4f626a6563743b4c00097072696e636970616c71007e0004787200476f72672e737072696e676672616d65776f726b2e73656375726974792e61757468656e7469636174696f6e2e416273747261637441757468656e7469636174696f6e546f6b656ed3aa287e6e47640e0200035a000d61757468656e746963617465644c000b617574686f7269746965737400164c6a6176612f7574696c2f436f6c6c656374696f6e3b4c000764657461696c7371007e0004787001737200266a6176612e7574696c2e436f6c6c656374696f6e7324556e6d6f6469666961626c654c697374fc0f2531b5ec8e100200014c00046c6973747400104c6a6176612f7574696c2f4c6973743b7872002c6a6176612e7574696c2e436f6c6c656374696f6e7324556e6d6f6469666961626c65436f6c6c656374696f6e19420080cb5ef71e0200014c00016371007e00067870737200136a6176612e7574696c2e41727261794c6973747881d21d99c7619d03000149000473697a65787000000002770400000002737200426f72672e737072696e676672616d65776f726b2e73656375726974792e636f72652e617574686f726974792e53696d706c654772616e746564417574686f72697479000000000000026c0200014c0004726f6c657400124c6a6176612f6c616e672f537472696e673b787074000a524f4c455f41444d494e737200426f72672e737072696e676672616d65776f726b2e73656375726974792e636f72652e617574686f726974792e466163746f724772616e746564417574686f726974791bba5be8bc9c1c100200024c0009617574686f7269747971007e000f4c000869737375656441747400134c6a6176612f74696d652f496e7374616e743b787074000f464143544f525f50415353574f52447372000d6a6176612e74696d652e536572955d84ba1b2248b20c00007870770d02000000006b1d59551e28c3db787871007e000d7070737200326f72672e737072696e676672616d65776f726b2e73656375726974792e636f72652e7573657264657461696c732e55736572000000000000026c0200075a00116163636f756e744e6f6e457870697265645a00106163636f756e744e6f6e4c6f636b65645a001563726564656e7469616c734e6f6e457870697265645a0007656e61626c65644c000b617574686f72697469657374000f4c6a6176612f7574696c2f5365743b4c000870617373776f726471007e000f4c0008757365726e616d6571007e000f787001010101737200256a6176612e7574696c2e436f6c6c656374696f6e7324556e6d6f6469666961626c65536574801d92d18f9b80550200007871007e000a737200116a6176612e7574696c2e54726565536574dd98509395ed875b0300007870737200466f72672e737072696e676672616d65776f726b2e73656375726974792e636f72652e7573657264657461696c732e5573657224417574686f72697479436f6d70617261746f72000000000000026c020000787077040000000171007e0010787074002430316132343835362d316231382d373936382d383639322d366138663930646163316438
\.


--
-- Data for Name: turma; Type: TABLE DATA; Schema: public; Owner: cdo
--

COPY public.turma (id, course_id, plan_id, name, instructor_id, capacity, starts_on, location, status, version, created_at, updated_at) FROM stdin;
\.


--
-- Data for Name: user_consent; Type: TABLE DATA; Schema: public; Owner: cdo
--

COPY public.user_consent (id, user_id, consent_type, accepted, channel, recorded_at) FROM stdin;
01a24856-6d5d-7376-8523-8cb061137365	01a24856-6c98-714e-a624-aad3bb7ca097	PROMOTIONAL	f	cadastro	2026-12-05 22:32:33.373806+00
01a24858-2712-7408-bb11-66e35fe530cd	01a24858-2646-7a19-8145-70854443222c	PROMOTIONAL	f	cadastro	2026-12-05 22:34:26.450923+00
01a24858-6b35-74ed-9b2f-ddaaef0dfdb2	01a24858-6a55-7e68-b5ff-9b931955da37	PROMOTIONAL	f	cadastro	2026-12-05 22:34:43.893115+00
01a2485b-b205-7766-a19b-a761e2cc8ce1	01a2485b-b13f-7287-8193-bac7c53fa148	PROMOTIONAL	f	cadastro	2026-12-05 22:38:18.629644+00
01a24860-c5b1-78c1-b5d1-9215f2a0f0e5	01a24860-c4e3-7de1-b5fc-b0e5a58693d0	PROMOTIONAL	f	cadastro	2026-12-05 22:43:51.345285+00
01a24860-c710-7398-aef6-c9ede7f8bb19	01a24860-c640-733b-9773-9394d72f750b	PROMOTIONAL	f	cadastro	2026-12-05 22:43:51.696844+00
01a24860-eb54-7694-9486-db54ea051570	01a24860-ea90-759a-909c-f5e319e22a6c	PROMOTIONAL	f	cadastro	2026-12-05 22:44:00.980358+00
01a24863-3c5a-773c-8ba2-a8cd5b0fac9c	01a24863-3b93-7280-a4b0-faeacc64d06b	PROMOTIONAL	f	cadastro	2026-12-05 22:46:32.794821+00
01a24869-aef1-72ce-9e31-774beac2261b	01a24869-ae29-771b-82cd-6fabee7d790f	PROMOTIONAL	f	cadastro	2026-12-05 22:53:35.34581+00
01a2486e-e6c1-71e4-97ab-8fa68aebf090	01a2486e-e5c5-7892-bca0-624534175219	PROMOTIONAL	f	cadastro	2026-12-05 22:59:17.312934+00
01a24870-7cd1-7ef1-948f-eb59ff553898	01a24870-7bd5-708c-b20d-24d6b717e885	PROMOTIONAL	f	cadastro	2026-12-05 23:01:01.265183+00
01a24871-9457-7374-be80-526edc1918da	01a24871-9360-791e-abee-2fb9bd8b77f4	PROMOTIONAL	f	cadastro	2026-12-05 23:02:12.82282+00
01a24bbb-ee3a-78b7-88d0-29a18dac5d81	01a24bbb-ed21-7e2f-ac47-8065e0ce42d1	PROMOTIONAL	f	cadastro	2026-12-06 14:22:17.146049+00
01a24cb1-50f8-7730-a832-d500edcff355	01a24cb1-4fca-7c5f-8e84-b650e6d16e64	PROMOTIONAL	f	cadastro	2026-12-06 18:50:18.743957+00
01a24cb3-277f-7243-80d0-dae4f82cbe6a	01a24cb3-2677-7ece-9df9-4302abae71bd	PROMOTIONAL	f	cadastro	2026-12-06 18:52:19.199113+00
01a24e66-e68d-7af2-88d9-8e81fb372f2f	01a24e66-e584-796d-9555-d38351bbbc29	PROMOTIONAL	f	cadastro	2026-12-07 02:48:16.269728+00
01a255e4-4037-7e14-8a2c-340ec01e748f	01a255e4-3f48-70a5-b95f-ced38035ae30	PROMOTIONAL	f	cadastro	2026-12-08 13:42:31.735747+00
01a25855-a67b-714e-b17c-b729bf5f4b4e	01a25855-a55e-76f7-bc19-6e94a10c0f86	PROMOTIONAL	t	cadastro	2026-12-09 01:05:37.915553+00
01a26274-dd88-7ea2-9fa5-cb96dcc0cdb2	01a26274-dc97-7178-b885-b338c64fb1d4	PROMOTIONAL	f	cadastro	2026-12-11 00:15:55.784254+00
01a26274-e2dc-7257-9d68-c5071be2ac50	01a26274-e1f8-77e9-a7ea-4e7290e02c84	PROMOTIONAL	f	cadastro	2026-12-11 00:15:57.148753+00
01a26275-1a6f-777c-8725-ee1443303097	01a26275-19a5-74be-aefd-f0ed8c31e9ab	PROMOTIONAL	f	cadastro	2026-12-11 00:16:11.375222+00
01a26275-acdb-7b1e-965c-85711775f4c4	01a26275-ac01-727d-8431-745002356950	PROMOTIONAL	f	cadastro	2026-12-11 00:16:48.859501+00
01a2627b-e27d-73d0-8aa7-dd3d1cd16acf	01a2627b-e193-793c-8c09-e1a3f00d8740	PROMOTIONAL	f	cadastro	2026-12-11 00:23:35.805408+00
01a26286-3cf2-721b-b472-24c976ddbb7f	01a26286-3bd9-781d-babf-b17043df038f	PROMOTIONAL	f	cadastro	2026-12-11 00:34:54.322313+00
01a2629a-2423-793b-b4be-88f27965cacc	01a2629a-2308-7dc0-a0c5-bf5b6f734c1b	PROMOTIONAL	f	cadastro	2026-12-11 00:56:38.690708+00
01a2629a-281e-708b-80b7-e832b6565da9	01a2629a-2734-7517-9ee3-4f8dedd4b75b	PROMOTIONAL	f	cadastro	2026-12-11 00:56:39.71058+00
01a2629a-5020-7b88-a16e-480816083434	01a2629a-4f50-7217-a204-622b85c4583e	PROMOTIONAL	f	cadastro	2026-12-11 00:56:49.95202+00
01a2629a-e5ed-73c0-af5d-2b041854839b	01a2629a-e4f7-7ff6-ad49-1c709896f5f3	PROMOTIONAL	f	cadastro	2026-12-11 00:57:28.301612+00
01a2629d-80ad-7318-889c-bceabac119f0	01a2629d-7fdd-7dd6-a5b9-191a836961e1	PROMOTIONAL	f	cadastro	2026-12-11 01:00:18.989683+00
01a2629d-84e1-7f98-bca3-e38d0d130cef	01a2629d-840c-7281-be06-1c390ab65ba1	PROMOTIONAL	f	cadastro	2026-12-11 01:00:20.065319+00
01a2629d-a8cd-78c4-acb3-5219152ff8ad	01a2629d-a7fd-7fb7-8307-4599636c2716	PROMOTIONAL	f	cadastro	2026-12-11 01:00:29.261664+00
01a2629e-3c60-71c5-b166-54e41796403b	01a2629e-3b7c-7694-931b-605ff0b4a823	PROMOTIONAL	f	cadastro	2026-12-11 01:01:07.040844+00
01a262a2-5643-79fa-8c58-9601b935aefa	01a262a2-553a-71b6-a8c3-19b45200f689	PROMOTIONAL	f	cadastro	2026-12-11 01:05:35.811702+00
01a262a4-a607-7ca4-aa84-5629b2f62358	01a262a4-a505-730a-97be-a2f06946f964	PROMOTIONAL	f	cadastro	2026-12-11 01:08:07.303236+00
01a262a4-adcc-7865-b6f6-8e17714c6460	01a262a4-acf8-7d87-a250-0b18194e1fb4	PROMOTIONAL	f	cadastro	2026-12-11 01:08:09.292118+00
01a262a4-d202-7e38-a8e6-d429d2ae20a0	01a262a4-d12e-76c3-85ae-ec1a15eb07bc	PROMOTIONAL	f	cadastro	2026-12-11 01:08:18.562107+00
01a262a5-6283-7f09-88fc-f41f3e7eb6c6	01a262a5-61a0-70dd-8904-1e7dc6b56771	PROMOTIONAL	f	cadastro	2026-12-11 01:08:55.555392+00
01a262a7-a87e-70ec-9fd0-86972bb57001	01a262a7-a7b1-725c-afa3-94f72623eba1	PROMOTIONAL	f	cadastro	2026-12-11 01:11:24.542309+00
01a262a7-b390-7d89-82a6-c738ac4c8a7d	01a262a7-b2c3-7479-be68-5f919e646fd2	PROMOTIONAL	f	cadastro	2026-12-11 01:11:27.37621+00
01a262a7-d4e2-7cd1-9b0e-421c98547495	01a262a7-d417-76e7-9231-9f6982e6726e	PROMOTIONAL	f	cadastro	2026-12-11 01:11:35.906948+00
01a262a8-6758-753f-9960-3548477baac5	01a262a8-6678-7bf7-8f5f-38ad3a5665ea	PROMOTIONAL	f	cadastro	2026-12-11 01:12:13.400427+00
01a262ad-2fbb-75aa-a529-f38fb8ac44dd	01a262ad-2ef0-7311-9864-19c02aa6e842	PROMOTIONAL	f	cadastro	2026-12-11 01:17:26.843348+00
01a262ad-3847-7d9b-a369-7e114f57dc53	01a262ad-3776-75ec-ab3b-8ee4bcca7c5f	PROMOTIONAL	f	cadastro	2026-12-11 01:17:29.031418+00
01a262ad-5a50-702e-bae7-4f112d43796c	01a262ad-5982-7aaf-8228-4e445f162fff	PROMOTIONAL	f	cadastro	2026-12-11 01:17:37.744206+00
01a262ad-ec89-7107-a4a8-b14b5620acb3	01a262ad-eba1-7314-9458-66638e8c277e	PROMOTIONAL	f	cadastro	2026-12-11 01:18:15.177272+00
01a262b5-1e15-786b-9078-a698940d7f93	01a262b5-1d25-73ca-a9f7-ec7729915ac7	PROMOTIONAL	f	cadastro	2026-12-11 01:26:06.613213+00
01a262b6-d2e9-7a39-aeeb-5046cb3eb47a	01a262b6-d1e1-708c-9fc0-dc06fcb2c672	PROMOTIONAL	f	cadastro	2026-12-11 01:27:58.441893+00
01a262b7-5987-78f5-81b8-7de2fce86b94	01a262b7-585d-7f47-bca3-b45a4baba131	PROMOTIONAL	f	cadastro	2026-12-11 01:28:32.903364+00
01a262b7-c1da-7385-bffd-9f35bd4ad21c	01a262b7-c0c0-7490-890d-5abb2c64038b	PROMOTIONAL	f	cadastro	2026-12-11 01:28:59.610611+00
01a262b8-d42c-745c-8bed-78a1e673930c	01a262b8-d303-7b19-a3c3-fd1b48006129	PROMOTIONAL	f	cadastro	2026-12-11 01:30:09.836517+00
01a262c2-af11-708c-af39-0cf00b291af1	01a262c2-ae04-7acc-8bb9-50c01defdd24	PROMOTIONAL	f	cadastro	2026-12-11 01:40:55.697227+00
01a262c4-f6a5-7ed5-840e-38ea392869fe	01a262c4-f5cf-779f-9439-fb46e30e630e	PROMOTIONAL	f	cadastro	2026-12-11 01:43:25.093324+00
01a262c4-ff66-7cba-b590-70b2124e4ca4	01a262c4-fe88-7946-83c0-8f779e937d35	PROMOTIONAL	f	cadastro	2026-12-11 01:43:27.33499+00
01a262c5-20a6-79f4-b861-53ed5a49d802	01a262c5-1fd9-7861-b31f-1592bffce23c	PROMOTIONAL	f	cadastro	2026-12-11 01:43:35.8469+00
01a262c5-b71c-79ca-9d73-f5f796f57615	01a262c5-b62b-70e4-84e2-e379c5d73ce3	PROMOTIONAL	f	cadastro	2026-12-11 01:44:14.364874+00
01a262d5-b3c0-7c4f-ade5-d3ebb120478b	01a262d5-b26a-75c2-923f-df92f2564bbf	PROMOTIONAL	f	cadastro	2026-12-11 02:01:42.07994+00
\.


--
-- Data for Name: user_preference; Type: TABLE DATA; Schema: public; Owner: cdo
--

COPY public.user_preference (user_id, guide_enabled, font_scale, updated_at) FROM stdin;
\.


--
-- Data for Name: user_tour_progress; Type: TABLE DATA; Schema: public; Owner: cdo
--

COPY public.user_tour_progress (user_id, tour, step, completed, updated_at) FROM stdin;
01a24856-1b18-7968-8692-6a8f90dac1d8	admin	1	f	2026-12-06 18:38:05.694758+00
01a24856-1b18-7968-8692-6a8f90dac1d8	store	1	t	2026-12-06 18:38:26.805144+00
01a25855-a55e-76f7-bc19-6e94a10c0f86	store	1	f	2026-12-09 01:05:37.979159+00
\.


--
-- Data for Name: wa_contact; Type: TABLE DATA; Schema: public; Owner: cdo
--

COPY public.wa_contact (id, phone_e164, wa_lid, display_name, user_id, opted_out_at, created_at, updated_at) FROM stdin;
bbae5516-e982-4a2d-9753-a27a52afa48a	+5511982070731	90331919982767@lid	Duda	01a25855-a55e-76f7-bc19-6e94a10c0f86	\N	2026-12-09 01:02:25.766517+00	2026-12-09 01:08:28.244097+00
\.


--
-- Data for Name: wa_contact_consent; Type: TABLE DATA; Schema: public; Owner: cdo
--

COPY public.wa_contact_consent (id, contact_id, type, accepted, source, evidence_message_id, recorded_at) FROM stdin;
\.


--
-- Data for Name: wa_conversation; Type: TABLE DATA; Schema: public; Owner: cdo
--

COPY public.wa_conversation (id, contact_id, status, unread_count, last_message_at, last_inbound_at, last_outbound_at, last_preview, last_direction, version, created_at) FROM stdin;
66ce3bc2-5d8e-407c-a59f-c4da765d3f51	bbae5516-e982-4a2d-9753-a27a52afa48a	aguardando	0	2026-12-09 01:09:03+00	2026-12-09 01:08:58+00	2026-12-09 01:09:03+00	\N	out	21	2026-12-09 01:02:25.765088+00
\.


--
-- Data for Name: wa_message; Type: TABLE DATA; Schema: public; Owner: cdo
--

COPY public.wa_message (id, conversation_id, provider_msg_id, direction, kind, body, body_expired, ack, source, at, created_at) FROM stdin;
7ffc4257-1787-4524-8b04-9e0149e7aed4	66ce3bc2-5d8e-407c-a59f-c4da765d3f51	true_90331919982767@lid_3A0D08773A7F2FC2B373	out	text	.	f	2	app	2026-12-09 01:02:55+00	2026-12-09 01:02:25.765088+00
5d7a00e9-d5bd-4e52-b0e1-f7a40320d727	66ce3bc2-5d8e-407c-a59f-c4da765d3f51	true_90331919982767@lid_3A176B96CDD67717DC97	out	text	Manda alguma coisa pra mim	f	0	app	2026-12-09 01:03:00+00	2026-12-09 01:02:30.089518+00
895e256a-1dda-4039-b7c2-8769e8bfc2f8	66ce3bc2-5d8e-407c-a59f-c4da765d3f51	true_90331919982767@lid_3EB0B138686C4613D4DD4C	out	text	Olá, Cleiton pika grossa ! Aqui é do Casa de Origem Ateliê.	f	2	app	2026-12-09 01:06:34+00	2026-12-09 01:06:04.081725+00
2599a380-85c6-4297-9fe2-9e0ba71c1f84	66ce3bc2-5d8e-407c-a59f-c4da765d3f51	false_90331919982767@lid_3A29A6C47C0B1A1BDF30	in	text	Oi amor	f	0	\N	2026-12-09 01:07:04+00	2026-12-09 01:06:34.479562+00
b1cf6c88-5578-4b01-b778-6fd2b50a5b20	66ce3bc2-5d8e-407c-a59f-c4da765d3f51	false_90331919982767@lid_3A3E75F98D30FF9448A0	in	text	KKKKKKKKKKKKKKKK	f	0	\N	2026-12-09 01:07:09+00	2026-12-09 01:06:39.809461+00
626e78ec-ac79-4ef6-b197-2fd24fc2eea9	66ce3bc2-5d8e-407c-a59f-c4da765d3f51	true_90331919982767@lid_3EB00ADDEFAC238FE4F8EB	out	text	Olá, Maria ! Aqui é do Casa de Origem Ateliê.	f	2	app	2026-12-09 01:07:16+00	2026-12-09 01:06:46.752278+00
4449eeb1-e163-475b-b61c-c7c9d1bfa667	66ce3bc2-5d8e-407c-a59f-c4da765d3f51	false_90331919982767@lid_3A24E16FBC69F0E54FE7	in	text	uiiiiii	f	0	\N	2026-12-09 01:07:21+00	2026-12-09 01:06:51.432181+00
9ce061cb-341f-405e-a1db-0ce182659192	66ce3bc2-5d8e-407c-a59f-c4da765d3f51	false_90331919982767@lid_3AB60137B9304096E06E	in	text	Do não amor	f	0	\N	2026-12-09 01:07:31+00	2026-12-09 01:07:01.309484+00
1f654110-982a-4788-8cd6-3ecbfc14c7d6	66ce3bc2-5d8e-407c-a59f-c4da765d3f51	true_90331919982767@lid_3EB0784E71053F443FA490	out	text	Olá, Ag4pto ! Aqui é do Casa de Origem Ateliê.	f	2	app	2026-12-09 01:07:36+00	2026-12-09 01:07:06.282584+00
5579690f-1840-4461-a82b-4d2885288375	66ce3bc2-5d8e-407c-a59f-c4da765d3f51	false_90331919982767@lid_3A6378E8EFEE5F79F3FC	in	text	Ficaria melhor se fosse da	f	0	\N	2026-12-09 01:07:38+00	2026-12-09 01:07:07.874653+00
e1eb57fe-4c9f-4637-ad90-98942add00dc	66ce3bc2-5d8e-407c-a59f-c4da765d3f51	false_90331919982767@lid_3A2A49390ACEC8C9EE84	in	text	Da casa de origem ateliê	f	0	\N	2026-12-09 01:07:46+00	2026-12-09 01:07:16.624749+00
2232fab4-033c-40cb-925c-841576880e43	66ce3bc2-5d8e-407c-a59f-c4da765d3f51	false_90331919982767@lid_3A5C5B7D92E9A3AA06C7	in	text	No lugar do Do	f	0	\N	2026-12-09 01:07:50+00	2026-12-09 01:07:20.644168+00
6068df61-d41e-4e35-9dd1-65f1af96ddce	66ce3bc2-5d8e-407c-a59f-c4da765d3f51	false_90331919982767@lid_3A2590AE52204AABC687	in	text	q engraçado tô rindo mt	f	0	\N	2026-12-09 01:07:57+00	2026-12-09 01:07:27.672432+00
1094d8e6-f72a-4bb4-8e4a-a3aa0859faf1	66ce3bc2-5d8e-407c-a59f-c4da765d3f51	true_90331919982767@lid_3EB0D05AD75353458BA745	out	text	elas podem editr	f	2	app	2026-12-09 01:08:18+00	2026-12-09 01:07:48.2426+00
0eaf077b-334e-4033-bad2-88f15c058c85	66ce3bc2-5d8e-407c-a59f-c4da765d3f51	true_90331919982767@lid_3EB0E8D4F2309972A76892	out	image	\N	f	0	app	2026-12-09 01:08:21+00	2026-12-09 01:07:51.970337+00
1c6e64c2-f8a6-4c97-adbe-91233c282449	66ce3bc2-5d8e-407c-a59f-c4da765d3f51	true_90331919982767@lid_3EB0B46E747DE40BF0A48F	out	text	imagino	f	2	app	2026-12-09 01:08:40+00	2026-12-09 01:08:10.789346+00
efa6e989-8c6f-46f7-9361-7c72b0d05dd0	66ce3bc2-5d8e-407c-a59f-c4da765d3f51	true_90331919982767@lid_3EB0873B8D67C8989172E2	out	text	o reencontro dia 20MUAJAUJHA	f	2	app	2026-12-09 01:08:44+00	2026-12-09 01:08:14.544721+00
236a0dd5-0920-46b1-aa91-6af2bc8af904	66ce3bc2-5d8e-407c-a59f-c4da765d3f51	false_90331919982767@lid_3A3F3D3723F4598ABCAD	in	text	Hummm too meu amor	f	0	\N	2026-12-09 01:08:48+00	2026-12-09 01:08:17.889845+00
e3778a90-4548-4175-916f-48244ae4ebbd	66ce3bc2-5d8e-407c-a59f-c4da765d3f51	false_90331919982767@lid_3AB09761DD971B3B32CF	in	text	Top	f	0	\N	2026-12-09 01:08:49+00	2026-12-09 01:08:19.845948+00
3c5f396f-9ecc-4305-92a1-bd9f219fcbda	66ce3bc2-5d8e-407c-a59f-c4da765d3f51	false_90331919982767@lid_3AF4453F1F344276A05B	in	text	mds amor lógico q não né	f	0	\N	2026-12-09 01:08:58+00	2026-12-09 01:08:28.243719+00
e22d7c56-51c4-43e4-a6bc-3c29bbc4679f	66ce3bc2-5d8e-407c-a59f-c4da765d3f51	true_90331919982767@lid_3EB011A01F8A50722A1923	out	image	\N	f	2	app	2026-12-09 01:09:03+00	2026-12-09 01:08:33.681895+00
\.


--
-- Data for Name: wa_settings; Type: TABLE DATA; Schema: public; Owner: cdo
--

COPY public.wa_settings (id, retention_days, version, updated_at) FROM stdin;
1	180	0	2026-12-08 13:40:40.715024+00
\.


--
-- Data for Name: welcome_campaign; Type: TABLE DATA; Schema: public; Owner: cdo
--

COPY public.welcome_campaign (id, active, coupon_id, headline, created_at, updated_at) FROM stdin;
\.


--
-- Data for Name: whatsapp_greeting_settings; Type: TABLE DATA; Schema: public; Owner: cdo
--

COPY public.whatsapp_greeting_settings (id, template, version, updated_at, updated_by) FROM stdin;
1	Olá, {primeiroNome} ! Aqui é da Casa de Origem Ateliê.	5	2026-12-09 01:07:41.735927+00	01a24856-1b18-7968-8692-6a8f90dac1d8
\.


--
-- Data for Name: whatsapp_session_state; Type: TABLE DATA; Schema: public; Owner: cdo
--

COPY public.whatsapp_session_state (session, status, updated_at) FROM stdin;
atelie	erro	2026-12-12 14:27:47.936414+00
\.


--
-- Name: access_audit_id_seq; Type: SEQUENCE SET; Schema: public; Owner: cdo
--

SELECT pg_catalog.setval('public.access_audit_id_seq', 1, false);


--
-- Name: admin_action_audit_id_seq; Type: SEQUENCE SET; Schema: public; Owner: cdo
--

SELECT pg_catalog.setval('public.admin_action_audit_id_seq', 112, true);


--
-- Name: attendance_audit_id_seq; Type: SEQUENCE SET; Schema: public; Owner: cdo
--

SELECT pg_catalog.setval('public.attendance_audit_id_seq', 1, false);


--
-- Name: demand_card_number_seq; Type: SEQUENCE SET; Schema: public; Owner: cdo
--

SELECT pg_catalog.setval('public.demand_card_number_seq', 1, false);


--
-- Name: lead_event_seq_seq; Type: SEQUENCE SET; Schema: public; Owner: cdo
--

SELECT pg_catalog.setval('public.lead_event_seq_seq', 1, false);


--
-- Name: login_attempt_id_seq; Type: SEQUENCE SET; Schema: public; Owner: cdo
--

SELECT pg_catalog.setval('public.login_attempt_id_seq', 451, true);


--
-- Name: notification_seq_seq; Type: SEQUENCE SET; Schema: public; Owner: cdo
--

SELECT pg_catalog.setval('public.notification_seq_seq', 1, false);


--
-- Name: order_number_seq; Type: SEQUENCE SET; Schema: public; Owner: cdo
--

SELECT pg_catalog.setval('public.order_number_seq', 1001, false);


--
-- Name: password_reset_request_id_seq; Type: SEQUENCE SET; Schema: public; Owner: cdo
--

SELECT pg_catalog.setval('public.password_reset_request_id_seq', 10, true);


--
-- Name: access_audit access_audit_pkey; Type: CONSTRAINT; Schema: public; Owner: cdo
--

ALTER TABLE ONLY public.access_audit
    ADD CONSTRAINT access_audit_pkey PRIMARY KEY (id);


--
-- Name: access_profile_permission access_profile_permission_pkey; Type: CONSTRAINT; Schema: public; Owner: cdo
--

ALTER TABLE ONLY public.access_profile_permission
    ADD CONSTRAINT access_profile_permission_pkey PRIMARY KEY (profile_id, permission);


--
-- Name: access_profile access_profile_pkey; Type: CONSTRAINT; Schema: public; Owner: cdo
--

ALTER TABLE ONLY public.access_profile
    ADD CONSTRAINT access_profile_pkey PRIMARY KEY (id);


--
-- Name: admin_action_audit admin_action_audit_pkey; Type: CONSTRAINT; Schema: public; Owner: cdo
--

ALTER TABLE ONLY public.admin_action_audit
    ADD CONSTRAINT admin_action_audit_pkey PRIMARY KEY (id);


--
-- Name: app_user app_user_pkey; Type: CONSTRAINT; Schema: public; Owner: cdo
--

ALTER TABLE ONLY public.app_user
    ADD CONSTRAINT app_user_pkey PRIMARY KEY (id);


--
-- Name: attendance_audit attendance_audit_pkey; Type: CONSTRAINT; Schema: public; Owner: cdo
--

ALTER TABLE ONLY public.attendance_audit
    ADD CONSTRAINT attendance_audit_pkey PRIMARY KEY (id);


--
-- Name: attendance attendance_pkey; Type: CONSTRAINT; Schema: public; Owner: cdo
--

ALTER TABLE ONLY public.attendance
    ADD CONSTRAINT attendance_pkey PRIMARY KEY (encounter_id, enrollment_id);


--
-- Name: cart_item cart_item_pkey; Type: CONSTRAINT; Schema: public; Owner: cdo
--

ALTER TABLE ONLY public.cart_item
    ADD CONSTRAINT cart_item_pkey PRIMARY KEY (id);


--
-- Name: cart cart_pkey; Type: CONSTRAINT; Schema: public; Owner: cdo
--

ALTER TABLE ONLY public.cart
    ADD CONSTRAINT cart_pkey PRIMARY KEY (id);


--
-- Name: category category_pkey; Type: CONSTRAINT; Schema: public; Owner: cdo
--

ALTER TABLE ONLY public.category
    ADD CONSTRAINT category_pkey PRIMARY KEY (id);


--
-- Name: contact_log contact_log_pkey; Type: CONSTRAINT; Schema: public; Owner: cdo
--

ALTER TABLE ONLY public.contact_log
    ADD CONSTRAINT contact_log_pkey PRIMARY KEY (id);


--
-- Name: coupon coupon_pkey; Type: CONSTRAINT; Schema: public; Owner: cdo
--

ALTER TABLE ONLY public.coupon
    ADD CONSTRAINT coupon_pkey PRIMARY KEY (id);


--
-- Name: coupon_usage coupon_usage_pkey; Type: CONSTRAINT; Schema: public; Owner: cdo
--

ALTER TABLE ONLY public.coupon_usage
    ADD CONSTRAINT coupon_usage_pkey PRIMARY KEY (id);


--
-- Name: course_module course_module_pkey; Type: CONSTRAINT; Schema: public; Owner: cdo
--

ALTER TABLE ONLY public.course_module
    ADD CONSTRAINT course_module_pkey PRIMARY KEY (id);


--
-- Name: course course_pkey; Type: CONSTRAINT; Schema: public; Owner: cdo
--

ALTER TABLE ONLY public.course
    ADD CONSTRAINT course_pkey PRIMARY KEY (id);


--
-- Name: customer_order customer_order_pkey; Type: CONSTRAINT; Schema: public; Owner: cdo
--

ALTER TABLE ONLY public.customer_order
    ADD CONSTRAINT customer_order_pkey PRIMARY KEY (id);


--
-- Name: demand_card demand_card_pkey; Type: CONSTRAINT; Schema: public; Owner: cdo
--

ALTER TABLE ONLY public.demand_card
    ADD CONSTRAINT demand_card_pkey PRIMARY KEY (id);


--
-- Name: demand_checklist_item demand_checklist_item_pkey; Type: CONSTRAINT; Schema: public; Owner: cdo
--

ALTER TABLE ONLY public.demand_checklist_item
    ADD CONSTRAINT demand_checklist_item_pkey PRIMARY KEY (id);


--
-- Name: demand_column demand_column_pkey; Type: CONSTRAINT; Schema: public; Owner: cdo
--

ALTER TABLE ONLY public.demand_column
    ADD CONSTRAINT demand_column_pkey PRIMARY KEY (id);


--
-- Name: demand_event demand_event_pkey; Type: CONSTRAINT; Schema: public; Owner: cdo
--

ALTER TABLE ONLY public.demand_event
    ADD CONSTRAINT demand_event_pkey PRIMARY KEY (id);


--
-- Name: demand_note demand_note_pkey; Type: CONSTRAINT; Schema: public; Owner: cdo
--

ALTER TABLE ONLY public.demand_note
    ADD CONSTRAINT demand_note_pkey PRIMARY KEY (id);


--
-- Name: encounter encounter_pkey; Type: CONSTRAINT; Schema: public; Owner: cdo
--

ALTER TABLE ONLY public.encounter
    ADD CONSTRAINT encounter_pkey PRIMARY KEY (id);


--
-- Name: enrollment enrollment_pkey; Type: CONSTRAINT; Schema: public; Owner: cdo
--

ALTER TABLE ONLY public.enrollment
    ADD CONSTRAINT enrollment_pkey PRIMARY KEY (id);


--
-- Name: flyway_schema_history flyway_schema_history_pk; Type: CONSTRAINT; Schema: public; Owner: cdo
--

ALTER TABLE ONLY public.flyway_schema_history
    ADD CONSTRAINT flyway_schema_history_pk PRIMARY KEY (installed_rank);


--
-- Name: funnel_counter funnel_counter_pkey; Type: CONSTRAINT; Schema: public; Owner: cdo
--

ALTER TABLE ONLY public.funnel_counter
    ADD CONSTRAINT funnel_counter_pkey PRIMARY KEY (step);


--
-- Name: lead_event lead_event_pkey; Type: CONSTRAINT; Schema: public; Owner: cdo
--

ALTER TABLE ONLY public.lead_event
    ADD CONSTRAINT lead_event_pkey PRIMARY KEY (id);


--
-- Name: lead lead_pkey; Type: CONSTRAINT; Schema: public; Owner: cdo
--

ALTER TABLE ONLY public.lead
    ADD CONSTRAINT lead_pkey PRIMARY KEY (id);


--
-- Name: lesson_completion lesson_completion_pkey; Type: CONSTRAINT; Schema: public; Owner: cdo
--

ALTER TABLE ONLY public.lesson_completion
    ADD CONSTRAINT lesson_completion_pkey PRIMARY KEY (enrollment_id, lesson_id);


--
-- Name: lesson lesson_pkey; Type: CONSTRAINT; Schema: public; Owner: cdo
--

ALTER TABLE ONLY public.lesson
    ADD CONSTRAINT lesson_pkey PRIMARY KEY (id);


--
-- Name: login_attempt login_attempt_pkey; Type: CONSTRAINT; Schema: public; Owner: cdo
--

ALTER TABLE ONLY public.login_attempt
    ADD CONSTRAINT login_attempt_pkey PRIMARY KEY (id);


--
-- Name: media_asset media_asset_pkey; Type: CONSTRAINT; Schema: public; Owner: cdo
--

ALTER TABLE ONLY public.media_asset
    ADD CONSTRAINT media_asset_pkey PRIMARY KEY (id);


--
-- Name: notification_outbox notification_outbox_pkey; Type: CONSTRAINT; Schema: public; Owner: cdo
--

ALTER TABLE ONLY public.notification_outbox
    ADD CONSTRAINT notification_outbox_pkey PRIMARY KEY (id);


--
-- Name: notification notification_pkey; Type: CONSTRAINT; Schema: public; Owner: cdo
--

ALTER TABLE ONLY public.notification
    ADD CONSTRAINT notification_pkey PRIMARY KEY (id);


--
-- Name: notification_preference notification_preference_pkey; Type: CONSTRAINT; Schema: public; Owner: cdo
--

ALTER TABLE ONLY public.notification_preference
    ADD CONSTRAINT notification_preference_pkey PRIMARY KEY (user_id);


--
-- Name: notification_subscription notification_subscription_pkey; Type: CONSTRAINT; Schema: public; Owner: cdo
--

ALTER TABLE ONLY public.notification_subscription
    ADD CONSTRAINT notification_subscription_pkey PRIMARY KEY (user_id, type);


--
-- Name: order_item order_item_pkey; Type: CONSTRAINT; Schema: public; Owner: cdo
--

ALTER TABLE ONLY public.order_item
    ADD CONSTRAINT order_item_pkey PRIMARY KEY (id);


--
-- Name: password_reset_request password_reset_request_pkey; Type: CONSTRAINT; Schema: public; Owner: cdo
--

ALTER TABLE ONLY public.password_reset_request
    ADD CONSTRAINT password_reset_request_pkey PRIMARY KEY (id);


--
-- Name: password_reset_token password_reset_token_pkey; Type: CONSTRAINT; Schema: public; Owner: cdo
--

ALTER TABLE ONLY public.password_reset_token
    ADD CONSTRAINT password_reset_token_pkey PRIMARY KEY (id);


--
-- Name: payment_owner_preference payment_owner_preference_pkey; Type: CONSTRAINT; Schema: public; Owner: cdo
--

ALTER TABLE ONLY public.payment_owner_preference
    ADD CONSTRAINT payment_owner_preference_pkey PRIMARY KEY (user_id);


--
-- Name: payment payment_pkey; Type: CONSTRAINT; Schema: public; Owner: cdo
--

ALTER TABLE ONLY public.payment
    ADD CONSTRAINT payment_pkey PRIMARY KEY (id);


--
-- Name: payment_webhook_event payment_webhook_event_pkey; Type: CONSTRAINT; Schema: public; Owner: cdo
--

ALTER TABLE ONLY public.payment_webhook_event
    ADD CONSTRAINT payment_webhook_event_pkey PRIMARY KEY (id);


--
-- Name: plan plan_pkey; Type: CONSTRAINT; Schema: public; Owner: cdo
--

ALTER TABLE ONLY public.plan
    ADD CONSTRAINT plan_pkey PRIMARY KEY (id);


--
-- Name: product product_pkey; Type: CONSTRAINT; Schema: public; Owner: cdo
--

ALTER TABLE ONLY public.product
    ADD CONSTRAINT product_pkey PRIMARY KEY (id);


--
-- Name: recovery_event recovery_event_pkey; Type: CONSTRAINT; Schema: public; Owner: cdo
--

ALTER TABLE ONLY public.recovery_event
    ADD CONSTRAINT recovery_event_pkey PRIMARY KEY (id);


--
-- Name: recovery_opportunity recovery_opportunity_pkey; Type: CONSTRAINT; Schema: public; Owner: cdo
--

ALTER TABLE ONLY public.recovery_opportunity
    ADD CONSTRAINT recovery_opportunity_pkey PRIMARY KEY (id);


--
-- Name: recovery_settings recovery_settings_pkey; Type: CONSTRAINT; Schema: public; Owner: cdo
--

ALTER TABLE ONLY public.recovery_settings
    ADD CONSTRAINT recovery_settings_pkey PRIMARY KEY (id);


--
-- Name: spring_session_attributes spring_session_attributes_pk; Type: CONSTRAINT; Schema: public; Owner: cdo
--

ALTER TABLE ONLY public.spring_session_attributes
    ADD CONSTRAINT spring_session_attributes_pk PRIMARY KEY (session_primary_id, attribute_name);


--
-- Name: spring_session spring_session_pk; Type: CONSTRAINT; Schema: public; Owner: cdo
--

ALTER TABLE ONLY public.spring_session
    ADD CONSTRAINT spring_session_pk PRIMARY KEY (primary_id);


--
-- Name: turma turma_pkey; Type: CONSTRAINT; Schema: public; Owner: cdo
--

ALTER TABLE ONLY public.turma
    ADD CONSTRAINT turma_pkey PRIMARY KEY (id);


--
-- Name: user_consent user_consent_pkey; Type: CONSTRAINT; Schema: public; Owner: cdo
--

ALTER TABLE ONLY public.user_consent
    ADD CONSTRAINT user_consent_pkey PRIMARY KEY (id);


--
-- Name: user_preference user_preference_pkey; Type: CONSTRAINT; Schema: public; Owner: cdo
--

ALTER TABLE ONLY public.user_preference
    ADD CONSTRAINT user_preference_pkey PRIMARY KEY (user_id);


--
-- Name: user_tour_progress user_tour_progress_pkey; Type: CONSTRAINT; Schema: public; Owner: cdo
--

ALTER TABLE ONLY public.user_tour_progress
    ADD CONSTRAINT user_tour_progress_pkey PRIMARY KEY (user_id, tour);


--
-- Name: coupon ux_coupon_code; Type: CONSTRAINT; Schema: public; Owner: cdo
--

ALTER TABLE ONLY public.coupon
    ADD CONSTRAINT ux_coupon_code UNIQUE (code);


--
-- Name: course_module ux_course_module_position; Type: CONSTRAINT; Schema: public; Owner: cdo
--

ALTER TABLE ONLY public.course_module
    ADD CONSTRAINT ux_course_module_position UNIQUE (course_id, "position") DEFERRABLE INITIALLY DEFERRED;


--
-- Name: course ux_course_slug; Type: CONSTRAINT; Schema: public; Owner: cdo
--

ALTER TABLE ONLY public.course
    ADD CONSTRAINT ux_course_slug UNIQUE (slug);


--
-- Name: customer_order ux_customer_order_idempotency; Type: CONSTRAINT; Schema: public; Owner: cdo
--

ALTER TABLE ONLY public.customer_order
    ADD CONSTRAINT ux_customer_order_idempotency UNIQUE (user_id, idempotency_key);


--
-- Name: customer_order ux_customer_order_number; Type: CONSTRAINT; Schema: public; Owner: cdo
--

ALTER TABLE ONLY public.customer_order
    ADD CONSTRAINT ux_customer_order_number UNIQUE (number);


--
-- Name: demand_card ux_demand_card_number; Type: CONSTRAINT; Schema: public; Owner: cdo
--

ALTER TABLE ONLY public.demand_card
    ADD CONSTRAINT ux_demand_card_number UNIQUE (number);


--
-- Name: lesson ux_lesson_position; Type: CONSTRAINT; Schema: public; Owner: cdo
--

ALTER TABLE ONLY public.lesson
    ADD CONSTRAINT ux_lesson_position UNIQUE (module_id, "position") DEFERRABLE INITIALLY DEFERRED;


--
-- Name: media_asset ux_media_asset_storage_key; Type: CONSTRAINT; Schema: public; Owner: cdo
--

ALTER TABLE ONLY public.media_asset
    ADD CONSTRAINT ux_media_asset_storage_key UNIQUE (storage_key);


--
-- Name: notification ux_notification_seq; Type: CONSTRAINT; Schema: public; Owner: cdo
--

ALTER TABLE ONLY public.notification
    ADD CONSTRAINT ux_notification_seq UNIQUE (seq);


--
-- Name: order_item ux_order_item_position; Type: CONSTRAINT; Schema: public; Owner: cdo
--

ALTER TABLE ONLY public.order_item
    ADD CONSTRAINT ux_order_item_position UNIQUE (order_id, "position");


--
-- Name: payment ux_payment_order_id; Type: CONSTRAINT; Schema: public; Owner: cdo
--

ALTER TABLE ONLY public.payment
    ADD CONSTRAINT ux_payment_order_id UNIQUE (order_id);


--
-- Name: payment_webhook_event ux_payment_webhook_event_charge_transition; Type: CONSTRAINT; Schema: public; Owner: cdo
--

ALTER TABLE ONLY public.payment_webhook_event
    ADD CONSTRAINT ux_payment_webhook_event_charge_transition UNIQUE (charge_id, resulting_status);


--
-- Name: payment_webhook_event ux_payment_webhook_event_event_id; Type: CONSTRAINT; Schema: public; Owner: cdo
--

ALTER TABLE ONLY public.payment_webhook_event
    ADD CONSTRAINT ux_payment_webhook_event_event_id UNIQUE (event_id);


--
-- Name: plan ux_plan_position; Type: CONSTRAINT; Schema: public; Owner: cdo
--

ALTER TABLE ONLY public.plan
    ADD CONSTRAINT ux_plan_position UNIQUE (course_id, "position") DEFERRABLE INITIALLY DEFERRED;


--
-- Name: product ux_product_slug; Type: CONSTRAINT; Schema: public; Owner: cdo
--

ALTER TABLE ONLY public.product
    ADD CONSTRAINT ux_product_slug UNIQUE (slug);


--
-- Name: wa_message ux_wa_message_provider; Type: CONSTRAINT; Schema: public; Owner: cdo
--

ALTER TABLE ONLY public.wa_message
    ADD CONSTRAINT ux_wa_message_provider UNIQUE (provider_msg_id);


--
-- Name: wa_contact_consent wa_contact_consent_pkey; Type: CONSTRAINT; Schema: public; Owner: cdo
--

ALTER TABLE ONLY public.wa_contact_consent
    ADD CONSTRAINT wa_contact_consent_pkey PRIMARY KEY (id);


--
-- Name: wa_contact wa_contact_pkey; Type: CONSTRAINT; Schema: public; Owner: cdo
--

ALTER TABLE ONLY public.wa_contact
    ADD CONSTRAINT wa_contact_pkey PRIMARY KEY (id);


--
-- Name: wa_conversation wa_conversation_pkey; Type: CONSTRAINT; Schema: public; Owner: cdo
--

ALTER TABLE ONLY public.wa_conversation
    ADD CONSTRAINT wa_conversation_pkey PRIMARY KEY (id);


--
-- Name: wa_message wa_message_pkey; Type: CONSTRAINT; Schema: public; Owner: cdo
--

ALTER TABLE ONLY public.wa_message
    ADD CONSTRAINT wa_message_pkey PRIMARY KEY (id);


--
-- Name: wa_settings wa_settings_pkey; Type: CONSTRAINT; Schema: public; Owner: cdo
--

ALTER TABLE ONLY public.wa_settings
    ADD CONSTRAINT wa_settings_pkey PRIMARY KEY (id);


--
-- Name: welcome_campaign welcome_campaign_pkey; Type: CONSTRAINT; Schema: public; Owner: cdo
--

ALTER TABLE ONLY public.welcome_campaign
    ADD CONSTRAINT welcome_campaign_pkey PRIMARY KEY (id);


--
-- Name: whatsapp_greeting_settings whatsapp_greeting_settings_pkey; Type: CONSTRAINT; Schema: public; Owner: cdo
--

ALTER TABLE ONLY public.whatsapp_greeting_settings
    ADD CONSTRAINT whatsapp_greeting_settings_pkey PRIMARY KEY (id);


--
-- Name: whatsapp_session_state whatsapp_session_state_pkey; Type: CONSTRAINT; Schema: public; Owner: cdo
--

ALTER TABLE ONLY public.whatsapp_session_state
    ADD CONSTRAINT whatsapp_session_state_pkey PRIMARY KEY (session);


--
-- Name: flyway_schema_history_s_idx; Type: INDEX; Schema: public; Owner: cdo
--

CREATE INDEX flyway_schema_history_s_idx ON public.flyway_schema_history USING btree (success);


--
-- Name: ix_access_audit_target; Type: INDEX; Schema: public; Owner: cdo
--

CREATE INDEX ix_access_audit_target ON public.access_audit USING btree (target_type, target_id, at DESC);


--
-- Name: ix_admin_action_audit_actor; Type: INDEX; Schema: public; Owner: cdo
--

CREATE INDEX ix_admin_action_audit_actor ON public.admin_action_audit USING btree (actor_id, at DESC);


--
-- Name: ix_admin_action_audit_target; Type: INDEX; Schema: public; Owner: cdo
--

CREATE INDEX ix_admin_action_audit_target ON public.admin_action_audit USING btree (target_type, target_id, at DESC);


--
-- Name: ix_app_user_phone_e164; Type: INDEX; Schema: public; Owner: cdo
--

CREATE INDEX ix_app_user_phone_e164 ON public.app_user USING btree (phone_e164) WHERE (phone_e164 IS NOT NULL);


--
-- Name: ix_app_user_profile; Type: INDEX; Schema: public; Owner: cdo
--

CREATE INDEX ix_app_user_profile ON public.app_user USING btree (access_profile_id);


--
-- Name: ix_app_user_role; Type: INDEX; Schema: public; Owner: cdo
--

CREATE INDEX ix_app_user_role ON public.app_user USING btree (role, created_at DESC);


--
-- Name: ix_attendance_audit_lookup; Type: INDEX; Schema: public; Owner: cdo
--

CREATE INDEX ix_attendance_audit_lookup ON public.attendance_audit USING btree (encounter_id, enrollment_id, changed_at);


--
-- Name: ix_attendance_enrollment; Type: INDEX; Schema: public; Owner: cdo
--

CREATE INDEX ix_attendance_enrollment ON public.attendance USING btree (enrollment_id);


--
-- Name: ix_cart_item_cart; Type: INDEX; Schema: public; Owner: cdo
--

CREATE INDEX ix_cart_item_cart ON public.cart_item USING btree (cart_id);


--
-- Name: ix_cart_status_activity; Type: INDEX; Schema: public; Owner: cdo
--

CREATE INDEX ix_cart_status_activity ON public.cart USING btree (status, last_activity_at);


--
-- Name: ix_contact_log_user; Type: INDEX; Schema: public; Owner: cdo
--

CREATE INDEX ix_contact_log_user ON public.contact_log USING btree (user_id, at DESC);


--
-- Name: ix_coupon_usage_coupon; Type: INDEX; Schema: public; Owner: cdo
--

CREATE INDEX ix_coupon_usage_coupon ON public.coupon_usage USING btree (coupon_id);


--
-- Name: ix_coupon_usage_coupon_user; Type: INDEX; Schema: public; Owner: cdo
--

CREATE INDEX ix_coupon_usage_coupon_user ON public.coupon_usage USING btree (coupon_id, user_id);


--
-- Name: ix_course_category; Type: INDEX; Schema: public; Owner: cdo
--

CREATE INDEX ix_course_category ON public.course USING btree (category_id);


--
-- Name: ix_course_published; Type: INDEX; Schema: public; Owner: cdo
--

CREATE INDEX ix_course_published ON public.course USING btree (published, featured DESC, created_at DESC);


--
-- Name: ix_customer_order_status; Type: INDEX; Schema: public; Owner: cdo
--

CREATE INDEX ix_customer_order_status ON public.customer_order USING btree (status, created_at DESC);


--
-- Name: ix_customer_order_user; Type: INDEX; Schema: public; Owner: cdo
--

CREATE INDEX ix_customer_order_user ON public.customer_order USING btree (user_id, created_at DESC);


--
-- Name: ix_demand_card_column; Type: INDEX; Schema: public; Owner: cdo
--

CREATE INDEX ix_demand_card_column ON public.demand_card USING btree (column_id);


--
-- Name: ix_demand_card_column_rank; Type: INDEX; Schema: public; Owner: cdo
--

CREATE INDEX ix_demand_card_column_rank ON public.demand_card USING btree (column_id, rank) WHERE (archived_at IS NULL);


--
-- Name: ix_demand_checklist_card; Type: INDEX; Schema: public; Owner: cdo
--

CREATE INDEX ix_demand_checklist_card ON public.demand_checklist_item USING btree (card_id, "position");


--
-- Name: ix_demand_event_card; Type: INDEX; Schema: public; Owner: cdo
--

CREATE INDEX ix_demand_event_card ON public.demand_event USING btree (card_id, at DESC);


--
-- Name: ix_demand_note_card; Type: INDEX; Schema: public; Owner: cdo
--

CREATE INDEX ix_demand_note_card ON public.demand_note USING btree (card_id, at DESC);


--
-- Name: ix_encounter_date; Type: INDEX; Schema: public; Owner: cdo
--

CREATE INDEX ix_encounter_date ON public.encounter USING btree (date) WHERE (status <> 'cancelado'::text);


--
-- Name: ix_encounter_turma_date; Type: INDEX; Schema: public; Owner: cdo
--

CREATE INDEX ix_encounter_turma_date ON public.encounter USING btree (turma_id, date, start_time);


--
-- Name: ix_enrollment_course; Type: INDEX; Schema: public; Owner: cdo
--

CREATE INDEX ix_enrollment_course ON public.enrollment USING btree (course_id);


--
-- Name: ix_enrollment_order; Type: INDEX; Schema: public; Owner: cdo
--

CREATE INDEX ix_enrollment_order ON public.enrollment USING btree (order_id);


--
-- Name: ix_enrollment_order_turma_status; Type: INDEX; Schema: public; Owner: cdo
--

CREATE INDEX ix_enrollment_order_turma_status ON public.enrollment USING btree (order_id, turma_id, status) WHERE (turma_id IS NOT NULL);


--
-- Name: ix_enrollment_reservation_expiry; Type: INDEX; Schema: public; Owner: cdo
--

CREATE INDEX ix_enrollment_reservation_expiry ON public.enrollment USING btree (expires_at) WHERE ((status = 'pendente'::text) AND (expires_at IS NOT NULL));


--
-- Name: ix_enrollment_turma; Type: INDEX; Schema: public; Owner: cdo
--

CREATE INDEX ix_enrollment_turma ON public.enrollment USING btree (turma_id, status);


--
-- Name: ix_lead_contact; Type: INDEX; Schema: public; Owner: cdo
--

CREATE INDEX ix_lead_contact ON public.lead USING btree (contact_id, created_at DESC);


--
-- Name: ix_lead_event_lead; Type: INDEX; Schema: public; Owner: cdo
--

CREATE INDEX ix_lead_event_lead ON public.lead_event USING btree (lead_id, at DESC);


--
-- Name: ix_lead_state; Type: INDEX; Schema: public; Owner: cdo
--

CREATE INDEX ix_lead_state ON public.lead USING btree (state, updated_at DESC);


--
-- Name: ix_login_attempt_lookup; Type: INDEX; Schema: public; Owner: cdo
--

CREATE INDEX ix_login_attempt_lookup ON public.login_attempt USING btree (email, ip, attempted_at);


--
-- Name: ix_notification_outbox_pending; Type: INDEX; Schema: public; Owner: cdo
--

CREATE INDEX ix_notification_outbox_pending ON public.notification_outbox USING btree (created_at) WHERE (delivered_at IS NULL);


--
-- Name: ix_notification_subscription_type; Type: INDEX; Schema: public; Owner: cdo
--

CREATE INDEX ix_notification_subscription_type ON public.notification_subscription USING btree (type);


--
-- Name: ix_notification_user_seq; Type: INDEX; Schema: public; Owner: cdo
--

CREATE INDEX ix_notification_user_seq ON public.notification USING btree (user_id, seq DESC);


--
-- Name: ix_notification_user_unread; Type: INDEX; Schema: public; Owner: cdo
--

CREATE INDEX ix_notification_user_unread ON public.notification USING btree (user_id) WHERE (read_at IS NULL);


--
-- Name: ix_password_reset_request_lookup; Type: INDEX; Schema: public; Owner: cdo
--

CREATE INDEX ix_password_reset_request_lookup ON public.password_reset_request USING btree (email, ip, requested_at);


--
-- Name: ix_password_reset_token_hash; Type: INDEX; Schema: public; Owner: cdo
--

CREATE INDEX ix_password_reset_token_hash ON public.password_reset_token USING btree (token_hash);


--
-- Name: ix_password_reset_token_user; Type: INDEX; Schema: public; Owner: cdo
--

CREATE INDEX ix_password_reset_token_user ON public.password_reset_token USING btree (user_id);


--
-- Name: ix_payment_order; Type: INDEX; Schema: public; Owner: cdo
--

CREATE INDEX ix_payment_order ON public.payment USING btree (order_id);


--
-- Name: ix_payment_provider_external_ref; Type: INDEX; Schema: public; Owner: cdo
--

CREATE INDEX ix_payment_provider_external_ref ON public.payment USING btree (provider, external_ref) WHERE (external_ref IS NOT NULL);


--
-- Name: ix_product_published; Type: INDEX; Schema: public; Owner: cdo
--

CREATE INDEX ix_product_published ON public.product USING btree (published, featured DESC, created_at DESC);


--
-- Name: ix_recovery_event_opportunity; Type: INDEX; Schema: public; Owner: cdo
--

CREATE INDEX ix_recovery_event_opportunity ON public.recovery_event USING btree (opportunity_id, at DESC);


--
-- Name: ix_recovery_opportunity_assignee; Type: INDEX; Schema: public; Owner: cdo
--

CREATE INDEX ix_recovery_opportunity_assignee ON public.recovery_opportunity USING btree (assignee_id) WHERE (assignee_id IS NOT NULL);


--
-- Name: ix_recovery_opportunity_detected; Type: INDEX; Schema: public; Owner: cdo
--

CREATE INDEX ix_recovery_opportunity_detected ON public.recovery_opportunity USING btree (detected_at);


--
-- Name: ix_recovery_opportunity_state_activity; Type: INDEX; Schema: public; Owner: cdo
--

CREATE INDEX ix_recovery_opportunity_state_activity ON public.recovery_opportunity USING btree (state, last_activity_at DESC);


--
-- Name: ix_recovery_opportunity_user_closed; Type: INDEX; Schema: public; Owner: cdo
--

CREATE INDEX ix_recovery_opportunity_user_closed ON public.recovery_opportunity USING btree (user_id, closed_at DESC);


--
-- Name: ix_turma_course; Type: INDEX; Schema: public; Owner: cdo
--

CREATE INDEX ix_turma_course ON public.turma USING btree (course_id, status);


--
-- Name: ix_turma_instructor; Type: INDEX; Schema: public; Owner: cdo
--

CREATE INDEX ix_turma_instructor ON public.turma USING btree (instructor_id, status);


--
-- Name: ix_turma_plan; Type: INDEX; Schema: public; Owner: cdo
--

CREATE INDEX ix_turma_plan ON public.turma USING btree (plan_id);


--
-- Name: ix_user_consent_user; Type: INDEX; Schema: public; Owner: cdo
--

CREATE INDEX ix_user_consent_user ON public.user_consent USING btree (user_id, consent_type, recorded_at DESC);


--
-- Name: ix_wa_contact_consent_contact; Type: INDEX; Schema: public; Owner: cdo
--

CREATE INDEX ix_wa_contact_consent_contact ON public.wa_contact_consent USING btree (contact_id, recorded_at DESC);


--
-- Name: ix_wa_contact_user; Type: INDEX; Schema: public; Owner: cdo
--

CREATE INDEX ix_wa_contact_user ON public.wa_contact USING btree (user_id);


--
-- Name: ix_wa_conversation_contact; Type: INDEX; Schema: public; Owner: cdo
--

CREATE INDEX ix_wa_conversation_contact ON public.wa_conversation USING btree (contact_id, created_at DESC);


--
-- Name: ix_wa_conversation_recent; Type: INDEX; Schema: public; Owner: cdo
--

CREATE INDEX ix_wa_conversation_recent ON public.wa_conversation USING btree (last_message_at DESC, id);


--
-- Name: ix_wa_conversation_status; Type: INDEX; Schema: public; Owner: cdo
--

CREATE INDEX ix_wa_conversation_status ON public.wa_conversation USING btree (status, last_message_at DESC);


--
-- Name: ix_wa_message_cursor; Type: INDEX; Schema: public; Owner: cdo
--

CREATE INDEX ix_wa_message_cursor ON public.wa_message USING btree (conversation_id, at DESC, id DESC);


--
-- Name: ix_wa_message_retention; Type: INDEX; Schema: public; Owner: cdo
--

CREATE INDEX ix_wa_message_retention ON public.wa_message USING btree (at) WHERE (body IS NOT NULL);


--
-- Name: spring_session_ix1; Type: INDEX; Schema: public; Owner: cdo
--

CREATE UNIQUE INDEX spring_session_ix1 ON public.spring_session USING btree (session_id);


--
-- Name: spring_session_ix2; Type: INDEX; Schema: public; Owner: cdo
--

CREATE INDEX spring_session_ix2 ON public.spring_session USING btree (expiry_time);


--
-- Name: spring_session_ix3; Type: INDEX; Schema: public; Owner: cdo
--

CREATE INDEX spring_session_ix3 ON public.spring_session USING btree (principal_name);


--
-- Name: ux_access_profile_name; Type: INDEX; Schema: public; Owner: cdo
--

CREATE UNIQUE INDEX ux_access_profile_name ON public.access_profile USING btree (lower(name));


--
-- Name: ux_app_user_email; Type: INDEX; Schema: public; Owner: cdo
--

CREATE UNIQUE INDEX ux_app_user_email ON public.app_user USING btree (lower(email));


--
-- Name: ux_cart_item_unique; Type: INDEX; Schema: public; Owner: cdo
--

CREATE UNIQUE INDEX ux_cart_item_unique ON public.cart_item USING btree (cart_id, kind, ref_id, COALESCE(plan_id, '00000000-0000-0000-0000-000000000000'::uuid));


--
-- Name: ux_cart_user_open; Type: INDEX; Schema: public; Owner: cdo
--

CREATE UNIQUE INDEX ux_cart_user_open ON public.cart USING btree (user_id) WHERE (status = 'aberto'::text);


--
-- Name: ux_category_name; Type: INDEX; Schema: public; Owner: cdo
--

CREATE UNIQUE INDEX ux_category_name ON public.category USING btree (lower(name));


--
-- Name: ux_demand_card_order; Type: INDEX; Schema: public; Owner: cdo
--

CREATE UNIQUE INDEX ux_demand_card_order ON public.demand_card USING btree (order_id) WHERE (order_id IS NOT NULL);


--
-- Name: ux_demand_column_entrada; Type: INDEX; Schema: public; Owner: cdo
--

CREATE UNIQUE INDEX ux_demand_column_entrada ON public.demand_column USING btree ((true)) WHERE (kind = 'entrada'::text);


--
-- Name: ux_demand_column_name; Type: INDEX; Schema: public; Owner: cdo
--

CREATE UNIQUE INDEX ux_demand_column_name ON public.demand_column USING btree (lower(name)) WHERE (NOT archived);


--
-- Name: ux_enrollment_user_course_active; Type: INDEX; Schema: public; Owner: cdo
--

CREATE UNIQUE INDEX ux_enrollment_user_course_active ON public.enrollment USING btree (user_id, course_id) WHERE (status <> 'cancelada'::text);


--
-- Name: ux_lead_open; Type: INDEX; Schema: public; Owner: cdo
--

CREATE UNIQUE INDEX ux_lead_open ON public.lead USING btree (contact_id) WHERE (state = ANY (ARRAY['novo'::text, 'em_conversa'::text, 'qualificado'::text]));


--
-- Name: ux_notification_source; Type: INDEX; Schema: public; Owner: cdo
--

CREATE UNIQUE INDEX ux_notification_source ON public.notification USING btree (user_id, type, source_id);


--
-- Name: ux_recovery_opportunity_user_open; Type: INDEX; Schema: public; Owner: cdo
--

CREATE UNIQUE INDEX ux_recovery_opportunity_user_open ON public.recovery_opportunity USING btree (user_id) WHERE (state = ANY (ARRAY['aguardando_contato'::text, 'em_acompanhamento'::text]));


--
-- Name: ux_wa_contact_lid; Type: INDEX; Schema: public; Owner: cdo
--

CREATE UNIQUE INDEX ux_wa_contact_lid ON public.wa_contact USING btree (wa_lid) WHERE (wa_lid IS NOT NULL);


--
-- Name: ux_wa_contact_phone; Type: INDEX; Schema: public; Owner: cdo
--

CREATE UNIQUE INDEX ux_wa_contact_phone ON public.wa_contact USING btree (phone_e164) WHERE (phone_e164 IS NOT NULL);


--
-- Name: ux_wa_conversation_open; Type: INDEX; Schema: public; Owner: cdo
--

CREATE UNIQUE INDEX ux_wa_conversation_open ON public.wa_conversation USING btree (contact_id) WHERE (status <> 'encerrada'::text);


--
-- Name: admin_action_audit trg_admin_action_audit_no_truncate; Type: TRIGGER; Schema: public; Owner: cdo
--

CREATE TRIGGER trg_admin_action_audit_no_truncate BEFORE TRUNCATE ON public.admin_action_audit FOR EACH STATEMENT EXECUTE FUNCTION public.admin_action_audit_append_only();


--
-- Name: admin_action_audit trg_admin_action_audit_no_update_delete; Type: TRIGGER; Schema: public; Owner: cdo
--

CREATE TRIGGER trg_admin_action_audit_no_update_delete BEFORE DELETE OR UPDATE ON public.admin_action_audit FOR EACH ROW EXECUTE FUNCTION public.admin_action_audit_append_only();


--
-- Name: demand_event trg_demand_event_no_truncate; Type: TRIGGER; Schema: public; Owner: cdo
--

CREATE TRIGGER trg_demand_event_no_truncate BEFORE TRUNCATE ON public.demand_event FOR EACH STATEMENT EXECUTE FUNCTION public.demand_append_only();


--
-- Name: demand_event trg_demand_event_no_update_delete; Type: TRIGGER; Schema: public; Owner: cdo
--

CREATE TRIGGER trg_demand_event_no_update_delete BEFORE DELETE OR UPDATE ON public.demand_event FOR EACH ROW EXECUTE FUNCTION public.demand_append_only();


--
-- Name: demand_note trg_demand_note_no_truncate; Type: TRIGGER; Schema: public; Owner: cdo
--

CREATE TRIGGER trg_demand_note_no_truncate BEFORE TRUNCATE ON public.demand_note FOR EACH STATEMENT EXECUTE FUNCTION public.demand_append_only();


--
-- Name: demand_note trg_demand_note_no_update_delete; Type: TRIGGER; Schema: public; Owner: cdo
--

CREATE TRIGGER trg_demand_note_no_update_delete BEFORE DELETE OR UPDATE ON public.demand_note FOR EACH ROW EXECUTE FUNCTION public.demand_append_only();


--
-- Name: lead_event trg_lead_event_append_only; Type: TRIGGER; Schema: public; Owner: cdo
--

CREATE TRIGGER trg_lead_event_append_only BEFORE UPDATE ON public.lead_event FOR EACH ROW EXECUTE FUNCTION public.crm_append_only();


--
-- Name: lead_event trg_lead_event_no_truncate; Type: TRIGGER; Schema: public; Owner: cdo
--

CREATE TRIGGER trg_lead_event_no_truncate BEFORE TRUNCATE ON public.lead_event FOR EACH STATEMENT EXECUTE FUNCTION public.crm_append_only();


--
-- Name: recovery_event trg_recovery_event_no_truncate; Type: TRIGGER; Schema: public; Owner: cdo
--

CREATE TRIGGER trg_recovery_event_no_truncate BEFORE TRUNCATE ON public.recovery_event FOR EACH STATEMENT EXECUTE FUNCTION public.recovery_event_append_only();


--
-- Name: recovery_event trg_recovery_event_no_update_delete; Type: TRIGGER; Schema: public; Owner: cdo
--

CREATE TRIGGER trg_recovery_event_no_update_delete BEFORE DELETE OR UPDATE ON public.recovery_event FOR EACH ROW EXECUTE FUNCTION public.recovery_event_append_only();


--
-- Name: wa_contact_consent trg_wa_contact_consent_append_only; Type: TRIGGER; Schema: public; Owner: cdo
--

CREATE TRIGGER trg_wa_contact_consent_append_only BEFORE UPDATE ON public.wa_contact_consent FOR EACH ROW EXECUTE FUNCTION public.crm_append_only();


--
-- Name: wa_contact_consent trg_wa_contact_consent_no_truncate; Type: TRIGGER; Schema: public; Owner: cdo
--

CREATE TRIGGER trg_wa_contact_consent_no_truncate BEFORE TRUNCATE ON public.wa_contact_consent FOR EACH STATEMENT EXECUTE FUNCTION public.crm_append_only();


--
-- Name: access_profile_permission access_profile_permission_profile_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: cdo
--

ALTER TABLE ONLY public.access_profile_permission
    ADD CONSTRAINT access_profile_permission_profile_id_fkey FOREIGN KEY (profile_id) REFERENCES public.access_profile(id) ON DELETE CASCADE;


--
-- Name: app_user app_user_access_profile_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: cdo
--

ALTER TABLE ONLY public.app_user
    ADD CONSTRAINT app_user_access_profile_id_fkey FOREIGN KEY (access_profile_id) REFERENCES public.access_profile(id) ON DELETE RESTRICT;


--
-- Name: attendance attendance_encounter_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: cdo
--

ALTER TABLE ONLY public.attendance
    ADD CONSTRAINT attendance_encounter_id_fkey FOREIGN KEY (encounter_id) REFERENCES public.encounter(id) ON DELETE RESTRICT;


--
-- Name: attendance attendance_enrollment_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: cdo
--

ALTER TABLE ONLY public.attendance
    ADD CONSTRAINT attendance_enrollment_id_fkey FOREIGN KEY (enrollment_id) REFERENCES public.enrollment(id) ON DELETE RESTRICT;


--
-- Name: attendance attendance_marked_by_fkey; Type: FK CONSTRAINT; Schema: public; Owner: cdo
--

ALTER TABLE ONLY public.attendance
    ADD CONSTRAINT attendance_marked_by_fkey FOREIGN KEY (marked_by) REFERENCES public.app_user(id) ON DELETE RESTRICT;


--
-- Name: cart_item cart_item_cart_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: cdo
--

ALTER TABLE ONLY public.cart_item
    ADD CONSTRAINT cart_item_cart_id_fkey FOREIGN KEY (cart_id) REFERENCES public.cart(id) ON DELETE CASCADE;


--
-- Name: cart cart_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: cdo
--

ALTER TABLE ONLY public.cart
    ADD CONSTRAINT cart_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.app_user(id) ON DELETE CASCADE;


--
-- Name: contact_log contact_log_actor_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: cdo
--

ALTER TABLE ONLY public.contact_log
    ADD CONSTRAINT contact_log_actor_id_fkey FOREIGN KEY (actor_id) REFERENCES public.app_user(id);


--
-- Name: contact_log contact_log_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: cdo
--

ALTER TABLE ONLY public.contact_log
    ADD CONSTRAINT contact_log_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.app_user(id) ON DELETE CASCADE;


--
-- Name: coupon coupon_scope_course_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: cdo
--

ALTER TABLE ONLY public.coupon
    ADD CONSTRAINT coupon_scope_course_id_fkey FOREIGN KEY (scope_course_id) REFERENCES public.course(id) ON DELETE SET NULL;


--
-- Name: coupon coupon_scope_product_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: cdo
--

ALTER TABLE ONLY public.coupon
    ADD CONSTRAINT coupon_scope_product_id_fkey FOREIGN KEY (scope_product_id) REFERENCES public.product(id) ON DELETE SET NULL;


--
-- Name: coupon_usage coupon_usage_coupon_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: cdo
--

ALTER TABLE ONLY public.coupon_usage
    ADD CONSTRAINT coupon_usage_coupon_id_fkey FOREIGN KEY (coupon_id) REFERENCES public.coupon(id) ON DELETE CASCADE;


--
-- Name: coupon_usage coupon_usage_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: cdo
--

ALTER TABLE ONLY public.coupon_usage
    ADD CONSTRAINT coupon_usage_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.app_user(id) ON DELETE SET NULL;


--
-- Name: course course_category_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: cdo
--

ALTER TABLE ONLY public.course
    ADD CONSTRAINT course_category_id_fkey FOREIGN KEY (category_id) REFERENCES public.category(id) ON DELETE RESTRICT;


--
-- Name: course_module course_module_course_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: cdo
--

ALTER TABLE ONLY public.course_module
    ADD CONSTRAINT course_module_course_id_fkey FOREIGN KEY (course_id) REFERENCES public.course(id) ON DELETE CASCADE;


--
-- Name: customer_order customer_order_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: cdo
--

ALTER TABLE ONLY public.customer_order
    ADD CONSTRAINT customer_order_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.app_user(id) ON DELETE RESTRICT;


--
-- Name: demand_card demand_card_assignee_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: cdo
--

ALTER TABLE ONLY public.demand_card
    ADD CONSTRAINT demand_card_assignee_id_fkey FOREIGN KEY (assignee_id) REFERENCES public.app_user(id) ON DELETE SET NULL;


--
-- Name: demand_card demand_card_column_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: cdo
--

ALTER TABLE ONLY public.demand_card
    ADD CONSTRAINT demand_card_column_id_fkey FOREIGN KEY (column_id) REFERENCES public.demand_column(id);


--
-- Name: demand_card demand_card_customer_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: cdo
--

ALTER TABLE ONLY public.demand_card
    ADD CONSTRAINT demand_card_customer_user_id_fkey FOREIGN KEY (customer_user_id) REFERENCES public.app_user(id) ON DELETE SET NULL;


--
-- Name: demand_card demand_card_order_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: cdo
--

ALTER TABLE ONLY public.demand_card
    ADD CONSTRAINT demand_card_order_id_fkey FOREIGN KEY (order_id) REFERENCES public.customer_order(id);


--
-- Name: demand_checklist_item demand_checklist_item_card_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: cdo
--

ALTER TABLE ONLY public.demand_checklist_item
    ADD CONSTRAINT demand_checklist_item_card_id_fkey FOREIGN KEY (card_id) REFERENCES public.demand_card(id) ON DELETE CASCADE;


--
-- Name: demand_event demand_event_card_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: cdo
--

ALTER TABLE ONLY public.demand_event
    ADD CONSTRAINT demand_event_card_id_fkey FOREIGN KEY (card_id) REFERENCES public.demand_card(id) ON DELETE CASCADE;


--
-- Name: demand_note demand_note_card_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: cdo
--

ALTER TABLE ONLY public.demand_note
    ADD CONSTRAINT demand_note_card_id_fkey FOREIGN KEY (card_id) REFERENCES public.demand_card(id) ON DELETE CASCADE;


--
-- Name: encounter encounter_turma_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: cdo
--

ALTER TABLE ONLY public.encounter
    ADD CONSTRAINT encounter_turma_id_fkey FOREIGN KEY (turma_id) REFERENCES public.turma(id) ON DELETE CASCADE;


--
-- Name: enrollment enrollment_course_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: cdo
--

ALTER TABLE ONLY public.enrollment
    ADD CONSTRAINT enrollment_course_id_fkey FOREIGN KEY (course_id) REFERENCES public.course(id) ON DELETE RESTRICT;


--
-- Name: enrollment enrollment_order_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: cdo
--

ALTER TABLE ONLY public.enrollment
    ADD CONSTRAINT enrollment_order_id_fkey FOREIGN KEY (order_id) REFERENCES public.customer_order(id) ON DELETE RESTRICT;


--
-- Name: enrollment enrollment_turma_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: cdo
--

ALTER TABLE ONLY public.enrollment
    ADD CONSTRAINT enrollment_turma_id_fkey FOREIGN KEY (turma_id) REFERENCES public.turma(id) ON DELETE RESTRICT;


--
-- Name: enrollment enrollment_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: cdo
--

ALTER TABLE ONLY public.enrollment
    ADD CONSTRAINT enrollment_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.app_user(id) ON DELETE RESTRICT;


--
-- Name: lead lead_contact_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: cdo
--

ALTER TABLE ONLY public.lead
    ADD CONSTRAINT lead_contact_id_fkey FOREIGN KEY (contact_id) REFERENCES public.wa_contact(id) ON DELETE CASCADE;


--
-- Name: lead lead_converted_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: cdo
--

ALTER TABLE ONLY public.lead
    ADD CONSTRAINT lead_converted_user_id_fkey FOREIGN KEY (converted_user_id) REFERENCES public.app_user(id) ON DELETE SET NULL;


--
-- Name: lead_event lead_event_lead_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: cdo
--

ALTER TABLE ONLY public.lead_event
    ADD CONSTRAINT lead_event_lead_id_fkey FOREIGN KEY (lead_id) REFERENCES public.lead(id) ON DELETE CASCADE;


--
-- Name: lesson_completion lesson_completion_enrollment_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: cdo
--

ALTER TABLE ONLY public.lesson_completion
    ADD CONSTRAINT lesson_completion_enrollment_id_fkey FOREIGN KEY (enrollment_id) REFERENCES public.enrollment(id) ON DELETE CASCADE;


--
-- Name: lesson lesson_module_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: cdo
--

ALTER TABLE ONLY public.lesson
    ADD CONSTRAINT lesson_module_id_fkey FOREIGN KEY (module_id) REFERENCES public.course_module(id) ON DELETE CASCADE;


--
-- Name: notification_preference notification_preference_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: cdo
--

ALTER TABLE ONLY public.notification_preference
    ADD CONSTRAINT notification_preference_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.app_user(id) ON DELETE CASCADE;


--
-- Name: notification_subscription notification_subscription_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: cdo
--

ALTER TABLE ONLY public.notification_subscription
    ADD CONSTRAINT notification_subscription_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.app_user(id) ON DELETE CASCADE;


--
-- Name: notification notification_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: cdo
--

ALTER TABLE ONLY public.notification
    ADD CONSTRAINT notification_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.app_user(id) ON DELETE CASCADE;


--
-- Name: order_item order_item_order_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: cdo
--

ALTER TABLE ONLY public.order_item
    ADD CONSTRAINT order_item_order_id_fkey FOREIGN KEY (order_id) REFERENCES public.customer_order(id) ON DELETE CASCADE;


--
-- Name: password_reset_token password_reset_token_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: cdo
--

ALTER TABLE ONLY public.password_reset_token
    ADD CONSTRAINT password_reset_token_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.app_user(id) ON DELETE CASCADE;


--
-- Name: payment payment_order_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: cdo
--

ALTER TABLE ONLY public.payment
    ADD CONSTRAINT payment_order_id_fkey FOREIGN KEY (order_id) REFERENCES public.customer_order(id) ON DELETE CASCADE;


--
-- Name: payment_owner_preference payment_owner_preference_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: cdo
--

ALTER TABLE ONLY public.payment_owner_preference
    ADD CONSTRAINT payment_owner_preference_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.app_user(id) ON DELETE CASCADE;


--
-- Name: plan plan_course_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: cdo
--

ALTER TABLE ONLY public.plan
    ADD CONSTRAINT plan_course_id_fkey FOREIGN KEY (course_id) REFERENCES public.course(id) ON DELETE CASCADE;


--
-- Name: recovery_event recovery_event_actor_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: cdo
--

ALTER TABLE ONLY public.recovery_event
    ADD CONSTRAINT recovery_event_actor_id_fkey FOREIGN KEY (actor_id) REFERENCES public.app_user(id) ON DELETE SET NULL;


--
-- Name: recovery_event recovery_event_assignee_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: cdo
--

ALTER TABLE ONLY public.recovery_event
    ADD CONSTRAINT recovery_event_assignee_id_fkey FOREIGN KEY (assignee_id) REFERENCES public.app_user(id) ON DELETE SET NULL;


--
-- Name: recovery_event recovery_event_opportunity_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: cdo
--

ALTER TABLE ONLY public.recovery_event
    ADD CONSTRAINT recovery_event_opportunity_id_fkey FOREIGN KEY (opportunity_id) REFERENCES public.recovery_opportunity(id) ON DELETE RESTRICT;


--
-- Name: recovery_opportunity recovery_opportunity_assignee_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: cdo
--

ALTER TABLE ONLY public.recovery_opportunity
    ADD CONSTRAINT recovery_opportunity_assignee_id_fkey FOREIGN KEY (assignee_id) REFERENCES public.app_user(id) ON DELETE SET NULL;


--
-- Name: recovery_opportunity recovery_opportunity_order_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: cdo
--

ALTER TABLE ONLY public.recovery_opportunity
    ADD CONSTRAINT recovery_opportunity_order_id_fkey FOREIGN KEY (order_id) REFERENCES public.customer_order(id) ON DELETE SET NULL;


--
-- Name: recovery_opportunity recovery_opportunity_recovered_order_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: cdo
--

ALTER TABLE ONLY public.recovery_opportunity
    ADD CONSTRAINT recovery_opportunity_recovered_order_id_fkey FOREIGN KEY (recovered_order_id) REFERENCES public.customer_order(id) ON DELETE SET NULL;


--
-- Name: recovery_opportunity recovery_opportunity_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: cdo
--

ALTER TABLE ONLY public.recovery_opportunity
    ADD CONSTRAINT recovery_opportunity_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.app_user(id) ON DELETE RESTRICT;


--
-- Name: recovery_settings recovery_settings_updated_by_fkey; Type: FK CONSTRAINT; Schema: public; Owner: cdo
--

ALTER TABLE ONLY public.recovery_settings
    ADD CONSTRAINT recovery_settings_updated_by_fkey FOREIGN KEY (updated_by) REFERENCES public.app_user(id) ON DELETE SET NULL;


--
-- Name: spring_session_attributes spring_session_attributes_fk; Type: FK CONSTRAINT; Schema: public; Owner: cdo
--

ALTER TABLE ONLY public.spring_session_attributes
    ADD CONSTRAINT spring_session_attributes_fk FOREIGN KEY (session_primary_id) REFERENCES public.spring_session(primary_id) ON DELETE CASCADE;


--
-- Name: turma turma_course_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: cdo
--

ALTER TABLE ONLY public.turma
    ADD CONSTRAINT turma_course_id_fkey FOREIGN KEY (course_id) REFERENCES public.course(id) ON DELETE RESTRICT;


--
-- Name: turma turma_instructor_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: cdo
--

ALTER TABLE ONLY public.turma
    ADD CONSTRAINT turma_instructor_id_fkey FOREIGN KEY (instructor_id) REFERENCES public.app_user(id) ON DELETE RESTRICT;


--
-- Name: turma turma_plan_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: cdo
--

ALTER TABLE ONLY public.turma
    ADD CONSTRAINT turma_plan_id_fkey FOREIGN KEY (plan_id) REFERENCES public.plan(id) ON DELETE SET NULL;


--
-- Name: user_consent user_consent_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: cdo
--

ALTER TABLE ONLY public.user_consent
    ADD CONSTRAINT user_consent_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.app_user(id) ON DELETE CASCADE;


--
-- Name: user_preference user_preference_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: cdo
--

ALTER TABLE ONLY public.user_preference
    ADD CONSTRAINT user_preference_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.app_user(id) ON DELETE CASCADE;


--
-- Name: user_tour_progress user_tour_progress_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: cdo
--

ALTER TABLE ONLY public.user_tour_progress
    ADD CONSTRAINT user_tour_progress_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.app_user(id) ON DELETE CASCADE;


--
-- Name: wa_contact_consent wa_contact_consent_contact_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: cdo
--

ALTER TABLE ONLY public.wa_contact_consent
    ADD CONSTRAINT wa_contact_consent_contact_id_fkey FOREIGN KEY (contact_id) REFERENCES public.wa_contact(id) ON DELETE CASCADE;


--
-- Name: wa_contact wa_contact_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: cdo
--

ALTER TABLE ONLY public.wa_contact
    ADD CONSTRAINT wa_contact_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.app_user(id) ON DELETE SET NULL;


--
-- Name: wa_conversation wa_conversation_contact_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: cdo
--

ALTER TABLE ONLY public.wa_conversation
    ADD CONSTRAINT wa_conversation_contact_id_fkey FOREIGN KEY (contact_id) REFERENCES public.wa_contact(id) ON DELETE CASCADE;


--
-- Name: wa_message wa_message_conversation_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: cdo
--

ALTER TABLE ONLY public.wa_message
    ADD CONSTRAINT wa_message_conversation_id_fkey FOREIGN KEY (conversation_id) REFERENCES public.wa_conversation(id) ON DELETE CASCADE;


--
-- Name: welcome_campaign welcome_campaign_coupon_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: cdo
--

ALTER TABLE ONLY public.welcome_campaign
    ADD CONSTRAINT welcome_campaign_coupon_id_fkey FOREIGN KEY (coupon_id) REFERENCES public.coupon(id) ON DELETE SET NULL;


--
-- Name: whatsapp_greeting_settings whatsapp_greeting_settings_updated_by_fkey; Type: FK CONSTRAINT; Schema: public; Owner: cdo
--

ALTER TABLE ONLY public.whatsapp_greeting_settings
    ADD CONSTRAINT whatsapp_greeting_settings_updated_by_fkey FOREIGN KEY (updated_by) REFERENCES public.app_user(id) ON DELETE SET NULL;


--
-- PostgreSQL database dump complete
--

\unrestrict pCadcmkgm2znAjctm4kGClqgqggBwwgGWnct8yrg00tw038K2YcJ5p8iJcNOA70

