--
-- PostgreSQL database dump
--

\restrict hv1IaaL6rdLcjBMaUfOQhRGostmLcEHOjxuseOfkkzAXrZzK1ulroG5crObXot6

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
    CONSTRAINT ck_access_profile_permission CHECK ((permission = ANY (ARRAY['overview.view'::text, 'courses.view'::text, 'courses.manage'::text, 'courses.delete'::text, 'turmas.view'::text, 'turmas.attendance'::text, 'turmas.manage'::text, 'turmas.enroll'::text, 'tuition.view'::text, 'tuition.manage'::text, 'products.view'::text, 'products.manage'::text, 'products.delete'::text, 'categories.view'::text, 'categories.manage'::text, 'coupons.view'::text, 'coupons.manage'::text, 'orders.view'::text, 'orders.change_status'::text, 'students.view'::text, 'finance.view'::text, 'customers.contact_data'::text, 'recovery.view'::text, 'recovery.contact'::text, 'recovery.assign'::text])))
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
    CONSTRAINT ck_admin_action_audit_action CHECK ((action = ANY (ARRAY['customer_viewed'::text, 'contact_revealed'::text, 'whatsapp_opened'::text, 'outcome_registered'::text, 'assignment_changed'::text, 'settings_changed'::text]))),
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
    CONSTRAINT ck_notification_type CHECK ((type = ANY (ARRAY['student_registered'::text, 'payment_confirmed'::text, 'order_awaiting_payment'::text, 'turma_full'::text, 'paid_order_needs_manual_action'::text])))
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
    CONSTRAINT ck_notification_subscription_type CHECK ((type = ANY (ARRAY['student_registered'::text, 'payment_confirmed'::text, 'order_awaiting_payment'::text, 'turma_full'::text, 'paid_order_needs_manual_action'::text])))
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
\.


--
-- Data for Name: app_user; Type: TABLE DATA; Schema: public; Owner: cdo
--

COPY public.app_user (id, name, email, password_hash, role, phone, city, created_at, updated_at, access_profile_id, active, must_change_password, last_login_at, phone_e164) FROM stdin;
01a24856-6c98-714e-a624-aad3bb7ca097	Marina Validacao	marina.validacao@exemplo.com	$2a$12$rFIg1zXfv1li5biSKOF7q.kzYCN0Tgum1AzJURuMIfvG2PNRXF65W	STUDENT	+5511987654321	\N	2026-12-05 22:32:33.370669+00	2026-12-05 22:32:33.370679+00	\N	t	f	\N	+5511987654321
01a24858-2646-7a19-8145-70854443222c	Aluna Teclado	f1-mxazpic0-h852@exemplo.com.br	$2a$12$dht5KSthfQy1DTCaGnoVlOsdI.lpfVGx6rsRyI7ty5iPyu1rfXZjq	STUDENT	+5511987654321	\N	2026-12-05 22:34:26.44844+00	2026-12-05 22:34:26.448451+00	\N	t	f	\N	+5511987654321
01a24871-b99a-7da0-be66-5e2d0f8db9d5	Pessoa Detalhe	f1-mxb0pfzs-ifpg@exemplo.com.br	$2a$12$4RGNlhUIunsQYs6IPsXvN.ADit42XTYuP3qt7oipq0KhHSXnsem2O	STUDENT	+5521998765432	\N	2026-12-05 23:02:22.560485+00	2026-12-05 23:02:22.560494+00	\N	t	f	\N	+5521998765432
01a24863-5fa4-7709-b229-33e0dc2d32ac	Pessoa Detalhe	f1-mxb05aa9-x4l7@exemplo.com.br	$2a$12$Lddw3lbl9DELFGrkef.qe.JjPfVhZMZHLxbbQwu9uU5ed3eYD/HgS	STUDENT	+5521998765432	\N	2026-12-05 22:46:42.027835+00	2026-12-05 22:46:42.027844+00	\N	t	f	\N	+5521998765432
01a24858-390e-7414-ab43-c40a6b9c5ac3	Pessoa Detalhe	f1-mxazpmer-c63r@exemplo.com.br	$2a$12$jqSH6jgVVdxi1x9UzGNDCOFj.ot77tFGnCnGd7OhMCcyLVwKk8tvi	STUDENT	+5521998765432	\N	2026-12-05 22:34:31.261714+00	2026-12-05 22:34:31.261726+00	\N	t	f	\N	+5521998765432
01a24870-7bd5-708c-b20d-24d6b717e885	Aluna Teclado	f1-mxb0notz-wwgt@exemplo.com.br	$2a$12$NRONrQzh/Ty/RmnHVOUgnuBxA9t1YIh5p/sirX7BpoG3FkMToZ3Tu	STUDENT	+5511987654321	\N	2026-12-05 23:01:01.225153+00	2026-12-05 23:01:01.225176+00	\N	t	f	\N	+5511987654321
01a24869-ae29-771b-82cd-6fabee7d790f	Aluna Teclado	f1-mxb0e4ur-yaxk@exemplo.com.br	$2a$12$kWNMEULh3js3OzT937twI.XIiRI/jipPzNG6UbUzrNz5Hlwjj6K7a	STUDENT	+5511987654321	\N	2026-12-05 22:53:35.344169+00	2026-12-05 22:53:35.344178+00	\N	t	f	\N	+5511987654321
01a24858-6a55-7e68-b5ff-9b931955da37	Aluna Teclado	f1-mxazpvs6-r7ns@exemplo.com.br	$2a$12$De/.gyWkJS2N3VS3uuejj.6gLuFejrfXiISZP1Bk5EsEp.yctyJPS	STUDENT	+5511987654321	\N	2026-12-05 22:34:43.889853+00	2026-12-05 22:34:43.889872+00	\N	t	f	\N	+5511987654321
01a24856-1b18-7968-8692-6a8f90dac1d8	Administração (DEV)	admin@casadeorigem.local	$2a$12$t2H/juTaXq3AuotLqmVbIO1zIneNLrFm9ZL6hHJlgBR00gyBSA1BW	ADMIN	+5515988079571	\N	2026-12-05 22:32:12.509929+00	2026-12-05 23:28:52.604384+00	\N	t	f	2026-12-06 04:42:44.340974+00	+5515988079571
01a24858-7be6-7833-979a-cb51620e5377	Pessoa Detalhe	f1-mxazpzm6-d0pe@exemplo.com.br	$2a$12$SKY6NN1napGKgSPLjezOMuTSaQqgD8NL0k65Vf9eiY7jIgzyIZx1e	STUDENT	+5521998765432	\N	2026-12-05 22:34:48.362287+00	2026-12-05 22:34:48.362299+00	\N	t	f	\N	+5521998765432
01a24869-d298-739c-bb2c-15e712df1550	Pessoa Detalhe	f1-mxb0ece6-m9kj@exemplo.com.br	$2a$12$eXeTclJPyKSj5dqKmvYw.eMYjonINPlysQqcrIy0xPgZrWmElGMfy	STUDENT	+5521998765432	\N	2026-12-05 22:53:44.680333+00	2026-12-05 22:53:44.680341+00	\N	t	f	\N	+5521998765432
01a24870-a442-722b-a9f1-6939c9e36de8	Pessoa Detalhe	f1-mxb0nx7e-a3hf@exemplo.com.br	$2a$12$d7IDSImIVxakMwgpHI4FEuy68aPIV9G45uRQYocKoseRqPhi6YVoG	STUDENT	+5521998765432	\N	2026-12-05 23:01:11.559162+00	2026-12-05 23:01:11.559171+00	\N	t	f	\N	+5521998765432
01a2485b-b13f-7287-8193-bac7c53fa148	Aluna Teclado	f1-mxazuhi0-o4qy@exemplo.com.br	$2a$12$p7s3TUPwrKOwupQLIn0/w..TyA/qGVnaOseoHk/XqU4HDLMc88jCi	STUDENT	+5511987654321	\N	2026-12-05 22:38:18.627706+00	2026-12-05 22:38:18.627715+00	\N	t	f	\N	+5511987654321
01a2486e-e5c5-7892-bca0-624534175219	Aluna Teclado	f1-mxb0lgm6-dk4w@exemplo.com.br	$2a$12$ia1wWx6OiDLBawY4zt1zO.ACKU5HX5xo1hHYiARUQJX..xeYrDy..	STUDENT	+5511987654321	\N	2026-12-05 22:59:17.274098+00	2026-12-05 22:59:17.274129+00	\N	t	f	\N	+5511987654321
01a24871-9360-791e-abee-2fb9bd8b77f4	Aluna Teclado	f1-mxb0p81v-dj6p@exemplo.com.br	$2a$12$YtlQPVOYWBgn84IO2gufFeTM9hyYDiIsJDK5VFoB.Yx.NgF3l.EK.	STUDENT	+5511987654321	\N	2026-12-05 23:02:12.787317+00	2026-12-05 23:02:12.787339+00	\N	t	f	\N	+5511987654321
01a2485b-d4e3-7fbd-85f2-72b13b0b8b22	Pessoa Detalhe	f1-mxazuowh-akjc@exemplo.com.br	$2a$12$8ZpPtkpdmc777nWQe5CwqeL8FFpbN9eHkkAR0vjSW7tsMCYpdwLBO	STUDENT	+5521998765432	\N	2026-12-05 22:38:27.757944+00	2026-12-05 22:38:27.757955+00	\N	t	f	\N	+5521998765432
01a24860-c4e3-7de1-b5fc-b0e5a58693d0	Aluna Curiosa	e2e-mxb01mku-u88pc@exemplo.com.br	$2a$12$gKS9STQL9WHrGik6iRx0aubc8y7zSsJUNjKgSK4ysjId8eY473792	STUDENT	+5511987654321	\N	2026-12-05 22:43:51.343694+00	2026-12-05 22:43:51.343703+00	\N	t	f	\N	+5511987654321
01a24860-c640-733b-9773-9394d72f750b	Aluna Duplo Clique	e2e-mxb01muw-bpiyt@exemplo.com.br	$2a$12$Yo6nCnCskutf8ZOABIL/xusSsDf41REwnHLgAF.W4XM07mXz8ga4q	STUDENT	+5511987654321	\N	2026-12-05 22:43:51.694854+00	2026-12-05 22:43:51.694863+00	\N	t	f	\N	+5511987654321
01a24860-ea90-759a-909c-f5e319e22a6c	Aluna Axe	e2e-mxb01u1e-gsqdu@exemplo.com.br	$2a$12$WsgV8Yeuy3kXEKY2pFe.7OzHgalVNgyUB6rxJJxe64CCjbmsHTqy.	STUDENT	+5511987654321	\N	2026-12-05 22:44:00.978571+00	2026-12-05 22:44:00.97858+00	\N	t	f	\N	+5511987654321
01a24863-3b93-7280-a4b0-faeacc64d06b	Aluna Teclado	f1-mxb052tm-qdt6@exemplo.com.br	$2a$12$EvjeRNdmBHhYLyicLMflU.eMpRXJ6kKPfLrooYpWfjNL4yeR3K.82	STUDENT	+5511987654321	\N	2026-12-05 22:46:32.79292+00	2026-12-05 22:46:32.792997+00	\N	t	f	\N	+5511987654321
01a2486f-0bcf-7db7-9b18-f822b769e0fb	Pessoa Detalhe	f1-mxb0loj4-ysqh@exemplo.com.br	$2a$12$WbV9E8vk6wFL3tsE3nCEIuSYCWZanJrQTiYZP5blIuudygyj.sADS	STUDENT	+5521998765432	\N	2026-12-05 22:59:26.997599+00	2026-12-05 22:59:26.997608+00	\N	t	f	\N	+5521998765432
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
\.


--
-- Data for Name: funnel_counter; Type: TABLE DATA; Schema: public; Owner: cdo
--

COPY public.funnel_counter (step, total) FROM stdin;
checkout	0
purchase	0
detail	3
cart	3
view	16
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
-- Data for Name: spring_session; Type: TABLE DATA; Schema: public; Owner: cdo
--

COPY public.spring_session (primary_id, session_id, creation_time, last_access_time, max_inactive_interval, expiry_time, principal_name) FROM stdin;
\.


--
-- Data for Name: spring_session_attributes; Type: TABLE DATA; Schema: public; Owner: cdo
--

COPY public.spring_session_attributes (session_primary_id, attribute_name, attribute_bytes) FROM stdin;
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
\.


--
-- Data for Name: welcome_campaign; Type: TABLE DATA; Schema: public; Owner: cdo
--

COPY public.welcome_campaign (id, active, coupon_id, headline, created_at, updated_at) FROM stdin;
\.


--
-- Name: access_audit_id_seq; Type: SEQUENCE SET; Schema: public; Owner: cdo
--

SELECT pg_catalog.setval('public.access_audit_id_seq', 1, false);


--
-- Name: admin_action_audit_id_seq; Type: SEQUENCE SET; Schema: public; Owner: cdo
--

SELECT pg_catalog.setval('public.admin_action_audit_id_seq', 8, true);


--
-- Name: attendance_audit_id_seq; Type: SEQUENCE SET; Schema: public; Owner: cdo
--

SELECT pg_catalog.setval('public.attendance_audit_id_seq', 1, false);


--
-- Name: login_attempt_id_seq; Type: SEQUENCE SET; Schema: public; Owner: cdo
--

SELECT pg_catalog.setval('public.login_attempt_id_seq', 75, true);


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

SELECT pg_catalog.setval('public.password_reset_request_id_seq', 3, true);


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
-- Name: welcome_campaign welcome_campaign_pkey; Type: CONSTRAINT; Schema: public; Owner: cdo
--

ALTER TABLE ONLY public.welcome_campaign
    ADD CONSTRAINT welcome_campaign_pkey PRIMARY KEY (id);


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
-- Name: ux_enrollment_user_course_active; Type: INDEX; Schema: public; Owner: cdo
--

CREATE UNIQUE INDEX ux_enrollment_user_course_active ON public.enrollment USING btree (user_id, course_id) WHERE (status <> 'cancelada'::text);


--
-- Name: ux_notification_source; Type: INDEX; Schema: public; Owner: cdo
--

CREATE UNIQUE INDEX ux_notification_source ON public.notification USING btree (user_id, type, source_id);


--
-- Name: admin_action_audit trg_admin_action_audit_no_truncate; Type: TRIGGER; Schema: public; Owner: cdo
--

CREATE TRIGGER trg_admin_action_audit_no_truncate BEFORE TRUNCATE ON public.admin_action_audit FOR EACH STATEMENT EXECUTE FUNCTION public.admin_action_audit_append_only();


--
-- Name: admin_action_audit trg_admin_action_audit_no_update_delete; Type: TRIGGER; Schema: public; Owner: cdo
--

CREATE TRIGGER trg_admin_action_audit_no_update_delete BEFORE DELETE OR UPDATE ON public.admin_action_audit FOR EACH ROW EXECUTE FUNCTION public.admin_action_audit_append_only();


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
-- Name: welcome_campaign welcome_campaign_coupon_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: cdo
--

ALTER TABLE ONLY public.welcome_campaign
    ADD CONSTRAINT welcome_campaign_coupon_id_fkey FOREIGN KEY (coupon_id) REFERENCES public.coupon(id) ON DELETE SET NULL;


--
-- PostgreSQL database dump complete
--

\unrestrict hv1IaaL6rdLcjBMaUfOQhRGostmLcEHOjxuseOfkkzAXrZzK1ulroG5crObXot6

