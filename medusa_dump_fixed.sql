--
-- PostgreSQL database dump
--

\restrict 5ThbdagwPncrKrahsuMY49mATwwB3fJ3R0OcixHgaUbIUg8SJ5LMf80yFDb2y8f

-- Dumped from database version 15.14
-- Dumped by pg_dump version 15.14

SET statement_timeout = 0;
SET lock_timeout = 0;
SET idle_in_transaction_session_timeout = 0;
SET client_encoding = 'UTF8';
SET standard_conforming_strings = on;
SELECT pg_catalog.set_config('search_path', '', false);
SET check_function_bodies = false;
SET xmloption = content;
SET client_min_messages = warning;
SET row_security = off;

--
-- Name: claim_reason_enum; Type: TYPE; Schema: public; Owner: postgres
--

CREATE TYPE public.claim_reason_enum AS ENUM (
    'missing_item',
    'wrong_item',
    'production_failure',
    'other'
);


ALTER TYPE public.claim_reason_enum OWNER TO medusa_user;

--
-- Name: order_claim_type_enum; Type: TYPE; Schema: public; Owner: postgres
--

CREATE TYPE public.order_claim_type_enum AS ENUM (
    'refund',
    'replace'
);


ALTER TYPE public.order_claim_type_enum OWNER TO medusa_user;

--
-- Name: order_status_enum; Type: TYPE; Schema: public; Owner: postgres
--

CREATE TYPE public.order_status_enum AS ENUM (
    'pending',
    'completed',
    'draft',
    'archived',
    'canceled',
    'requires_action'
);


ALTER TYPE public.order_status_enum OWNER TO medusa_user;

--
-- Name: return_status_enum; Type: TYPE; Schema: public; Owner: postgres
--

CREATE TYPE public.return_status_enum AS ENUM (
    'open',
    'requested',
    'received',
    'partially_received',
    'canceled'
);


ALTER TYPE public.return_status_enum OWNER TO medusa_user;

SET default_tablespace = '';

SET default_table_access_method = heap;

--
-- Name: account_holder; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.account_holder (
    id text NOT NULL,
    provider_id text NOT NULL,
    external_id text NOT NULL,
    email text,
    data jsonb DEFAULT '{}'::jsonb NOT NULL,
    metadata jsonb,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    deleted_at timestamp with time zone
);


ALTER TABLE public.account_holder OWNER TO medusa_user;

--
-- Name: api_key; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.api_key (
    id text NOT NULL,
    token text NOT NULL,
    salt text NOT NULL,
    redacted text NOT NULL,
    title text NOT NULL,
    type text NOT NULL,
    last_used_at timestamp with time zone,
    created_by text NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    revoked_by text,
    revoked_at timestamp with time zone,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    deleted_at timestamp with time zone,
    CONSTRAINT api_key_type_check CHECK ((type = ANY (ARRAY['publishable'::text, 'secret'::text])))
);


ALTER TABLE public.api_key OWNER TO medusa_user;

--
-- Name: application_method_buy_rules; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.application_method_buy_rules (
    application_method_id text NOT NULL,
    promotion_rule_id text NOT NULL
);


ALTER TABLE public.application_method_buy_rules OWNER TO medusa_user;

--
-- Name: application_method_target_rules; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.application_method_target_rules (
    application_method_id text NOT NULL,
    promotion_rule_id text NOT NULL
);


ALTER TABLE public.application_method_target_rules OWNER TO medusa_user;

--
-- Name: approval; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.approval (
    id text NOT NULL,
    cart_id text NOT NULL,
    type text NOT NULL,
    status text NOT NULL,
    created_by text NOT NULL,
    handled_by text,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    deleted_at timestamp with time zone,
    CONSTRAINT approval_status_check CHECK ((status = ANY (ARRAY['pending'::text, 'approved'::text, 'rejected'::text]))),
    CONSTRAINT approval_type_check CHECK ((type = ANY (ARRAY['admin'::text, 'sales_manager'::text])))
);


ALTER TABLE public.approval OWNER TO medusa_user;

--
-- Name: approval_settings; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.approval_settings (
    id text NOT NULL,
    requires_admin_approval boolean DEFAULT false NOT NULL,
    requires_sales_manager_approval boolean DEFAULT false NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    deleted_at timestamp with time zone,
    company_id text NOT NULL
);


ALTER TABLE public.approval_settings OWNER TO medusa_user;

--
-- Name: approval_status; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.approval_status (
    id text NOT NULL,
    cart_id text NOT NULL,
    status text NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    deleted_at timestamp with time zone,
    CONSTRAINT approval_status_status_check CHECK ((status = ANY (ARRAY['pending'::text, 'approved'::text, 'rejected'::text])))
);


ALTER TABLE public.approval_status OWNER TO medusa_user;

--
-- Name: auth_identity; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.auth_identity (
    id text NOT NULL,
    app_metadata jsonb,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    deleted_at timestamp with time zone
);


ALTER TABLE public.auth_identity OWNER TO medusa_user;

--
-- Name: capture; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.capture (
    id text NOT NULL,
    amount numeric NOT NULL,
    raw_amount jsonb NOT NULL,
    payment_id text NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    deleted_at timestamp with time zone,
    created_by text,
    metadata jsonb
);


ALTER TABLE public.capture OWNER TO medusa_user;

--
-- Name: cart; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.cart (
    id text NOT NULL,
    region_id text,
    customer_id text,
    sales_channel_id text,
    email text,
    currency_code text NOT NULL,
    shipping_address_id text,
    billing_address_id text,
    metadata jsonb,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    deleted_at timestamp with time zone,
    completed_at timestamp with time zone
);


ALTER TABLE public.cart OWNER TO medusa_user;

--
-- Name: cart_address; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.cart_address (
    id text NOT NULL,
    customer_id text,
    company text,
    first_name text,
    last_name text,
    address_1 text,
    address_2 text,
    city text,
    country_code text,
    province text,
    postal_code text,
    phone text,
    metadata jsonb,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    deleted_at timestamp with time zone
);


ALTER TABLE public.cart_address OWNER TO medusa_user;

--
-- Name: cart_cart_approval_approval; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.cart_cart_approval_approval (
    cart_id character varying(255) NOT NULL,
    approval_id character varying(255) NOT NULL,
    id character varying(255) NOT NULL,
    created_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    updated_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    deleted_at timestamp with time zone
);


ALTER TABLE public.cart_cart_approval_approval OWNER TO medusa_user;

--
-- Name: cart_cart_approval_approval_status; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.cart_cart_approval_approval_status (
    cart_id character varying(255) NOT NULL,
    approval_status_id character varying(255) NOT NULL,
    id character varying(255) NOT NULL,
    created_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    updated_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    deleted_at timestamp with time zone
);


ALTER TABLE public.cart_cart_approval_approval_status OWNER TO medusa_user;

--
-- Name: cart_line_item; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.cart_line_item (
    id text NOT NULL,
    cart_id text NOT NULL,
    title text NOT NULL,
    subtitle text,
    thumbnail text,
    quantity integer NOT NULL,
    variant_id text,
    product_id text,
    product_title text,
    product_description text,
    product_subtitle text,
    product_type text,
    product_collection text,
    product_handle text,
    variant_sku text,
    variant_barcode text,
    variant_title text,
    variant_option_values jsonb,
    requires_shipping boolean DEFAULT true NOT NULL,
    is_discountable boolean DEFAULT true NOT NULL,
    is_tax_inclusive boolean DEFAULT false NOT NULL,
    compare_at_unit_price numeric,
    raw_compare_at_unit_price jsonb,
    unit_price numeric NOT NULL,
    raw_unit_price jsonb NOT NULL,
    metadata jsonb,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    deleted_at timestamp with time zone,
    product_type_id text,
    is_custom_price boolean DEFAULT false NOT NULL,
    is_giftcard boolean DEFAULT false NOT NULL,
    CONSTRAINT cart_line_item_unit_price_check CHECK ((unit_price >= (0)::numeric))
);


ALTER TABLE public.cart_line_item OWNER TO medusa_user;

--
-- Name: cart_line_item_adjustment; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.cart_line_item_adjustment (
    id text NOT NULL,
    description text,
    promotion_id text,
    code text,
    amount numeric NOT NULL,
    raw_amount jsonb NOT NULL,
    provider_id text,
    metadata jsonb,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    deleted_at timestamp with time zone,
    item_id text,
    CONSTRAINT cart_line_item_adjustment_check CHECK ((amount >= (0)::numeric))
);


ALTER TABLE public.cart_line_item_adjustment OWNER TO medusa_user;

--
-- Name: cart_line_item_tax_line; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.cart_line_item_tax_line (
    id text NOT NULL,
    description text,
    tax_rate_id text,
    code text NOT NULL,
    rate real NOT NULL,
    provider_id text,
    metadata jsonb,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    deleted_at timestamp with time zone,
    item_id text
);


ALTER TABLE public.cart_line_item_tax_line OWNER TO medusa_user;

--
-- Name: cart_payment_collection; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.cart_payment_collection (
    cart_id character varying(255) NOT NULL,
    payment_collection_id character varying(255) NOT NULL,
    id character varying(255) NOT NULL,
    created_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    updated_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    deleted_at timestamp with time zone
);


ALTER TABLE public.cart_payment_collection OWNER TO medusa_user;

--
-- Name: cart_promotion; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.cart_promotion (
    cart_id character varying(255) NOT NULL,
    promotion_id character varying(255) NOT NULL,
    id character varying(255) NOT NULL,
    created_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    updated_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    deleted_at timestamp with time zone
);


ALTER TABLE public.cart_promotion OWNER TO medusa_user;

--
-- Name: cart_shipping_method; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.cart_shipping_method (
    id text NOT NULL,
    cart_id text NOT NULL,
    name text NOT NULL,
    description jsonb,
    amount numeric NOT NULL,
    raw_amount jsonb NOT NULL,
    is_tax_inclusive boolean DEFAULT false NOT NULL,
    shipping_option_id text,
    data jsonb,
    metadata jsonb,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    deleted_at timestamp with time zone,
    CONSTRAINT cart_shipping_method_check CHECK ((amount >= (0)::numeric))
);


ALTER TABLE public.cart_shipping_method OWNER TO medusa_user;

--
-- Name: cart_shipping_method_adjustment; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.cart_shipping_method_adjustment (
    id text NOT NULL,
    description text,
    promotion_id text,
    code text,
    amount numeric NOT NULL,
    raw_amount jsonb NOT NULL,
    provider_id text,
    metadata jsonb,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    deleted_at timestamp with time zone,
    shipping_method_id text
);


ALTER TABLE public.cart_shipping_method_adjustment OWNER TO medusa_user;

--
-- Name: cart_shipping_method_tax_line; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.cart_shipping_method_tax_line (
    id text NOT NULL,
    description text,
    tax_rate_id text,
    code text NOT NULL,
    rate real NOT NULL,
    provider_id text,
    metadata jsonb,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    deleted_at timestamp with time zone,
    shipping_method_id text
);


ALTER TABLE public.cart_shipping_method_tax_line OWNER TO medusa_user;

--
-- Name: company; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.company (
    id text NOT NULL,
    name text NOT NULL,
    phone text,
    email text NOT NULL,
    address text,
    city text,
    state text,
    zip text,
    country text,
    logo_url text,
    currency_code text,
    spending_limit_reset_frequency text DEFAULT 'monthly'::text NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    deleted_at timestamp with time zone,
    CONSTRAINT company_spending_limit_reset_frequency_check CHECK ((spending_limit_reset_frequency = ANY (ARRAY['never'::text, 'daily'::text, 'weekly'::text, 'monthly'::text, 'yearly'::text])))
);


ALTER TABLE public.company OWNER TO medusa_user;

--
-- Name: company_company_approval_approval_settings; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.company_company_approval_approval_settings (
    company_id character varying(255) NOT NULL,
    approval_settings_id character varying(255) NOT NULL,
    id character varying(255) NOT NULL,
    created_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    updated_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    deleted_at timestamp with time zone
);


ALTER TABLE public.company_company_approval_approval_settings OWNER TO medusa_user;

--
-- Name: company_company_cart_cart; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.company_company_cart_cart (
    company_id character varying(255) NOT NULL,
    cart_id character varying(255) NOT NULL,
    id character varying(255) NOT NULL,
    created_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    updated_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    deleted_at timestamp with time zone
);


ALTER TABLE public.company_company_cart_cart OWNER TO medusa_user;

--
-- Name: company_company_customer_customer_group; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.company_company_customer_customer_group (
    company_id character varying(255) NOT NULL,
    customer_group_id character varying(255) NOT NULL,
    id character varying(255) NOT NULL,
    created_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    updated_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    deleted_at timestamp with time zone
);


ALTER TABLE public.company_company_customer_customer_group OWNER TO medusa_user;

--
-- Name: company_employee_customer_customer; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.company_employee_customer_customer (
    employee_id character varying(255) NOT NULL,
    customer_id character varying(255) NOT NULL,
    id character varying(255) NOT NULL,
    created_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    updated_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    deleted_at timestamp with time zone
);


ALTER TABLE public.company_employee_customer_customer OWNER TO medusa_user;

--
-- Name: credit_line; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.credit_line (
    id text NOT NULL,
    cart_id text NOT NULL,
    reference text,
    reference_id text,
    amount numeric NOT NULL,
    raw_amount jsonb NOT NULL,
    metadata jsonb,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    deleted_at timestamp with time zone
);


ALTER TABLE public.credit_line OWNER TO medusa_user;

--
-- Name: currency; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.currency (
    code text NOT NULL,
    symbol text NOT NULL,
    symbol_native text NOT NULL,
    decimal_digits integer DEFAULT 0 NOT NULL,
    rounding numeric DEFAULT 0 NOT NULL,
    raw_rounding jsonb NOT NULL,
    name text NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    deleted_at timestamp with time zone
);


ALTER TABLE public.currency OWNER TO medusa_user;

--
-- Name: customer; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.customer (
    id text NOT NULL,
    company_name text,
    first_name text,
    last_name text,
    email text,
    phone text,
    has_account boolean DEFAULT false NOT NULL,
    metadata jsonb,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    deleted_at timestamp with time zone,
    created_by text
);


ALTER TABLE public.customer OWNER TO medusa_user;

--
-- Name: customer_account_holder; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.customer_account_holder (
    customer_id character varying(255) NOT NULL,
    account_holder_id character varying(255) NOT NULL,
    id character varying(255) NOT NULL,
    created_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    updated_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    deleted_at timestamp with time zone
);


ALTER TABLE public.customer_account_holder OWNER TO medusa_user;

--
-- Name: customer_address; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.customer_address (
    id text NOT NULL,
    customer_id text NOT NULL,
    address_name text,
    is_default_shipping boolean DEFAULT false NOT NULL,
    is_default_billing boolean DEFAULT false NOT NULL,
    company text,
    first_name text,
    last_name text,
    address_1 text,
    address_2 text,
    city text,
    country_code text,
    province text,
    postal_code text,
    phone text,
    metadata jsonb,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    deleted_at timestamp with time zone
);


ALTER TABLE public.customer_address OWNER TO medusa_user;

--
-- Name: customer_group; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.customer_group (
    id text NOT NULL,
    name text NOT NULL,
    metadata jsonb,
    created_by text,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    deleted_at timestamp with time zone
);


ALTER TABLE public.customer_group OWNER TO medusa_user;

--
-- Name: customer_group_customer; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.customer_group_customer (
    id text NOT NULL,
    customer_id text NOT NULL,
    customer_group_id text NOT NULL,
    metadata jsonb,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    created_by text,
    deleted_at timestamp with time zone
);


ALTER TABLE public.customer_group_customer OWNER TO medusa_user;

--
-- Name: employee; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.employee (
    id text NOT NULL,
    spending_limit numeric DEFAULT 0 NOT NULL,
    is_admin boolean DEFAULT false NOT NULL,
    company_id text NOT NULL,
    raw_spending_limit jsonb NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    deleted_at timestamp with time zone
);


ALTER TABLE public.employee OWNER TO medusa_user;

--
-- Name: fulfillment; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.fulfillment (
    id text NOT NULL,
    location_id text NOT NULL,
    packed_at timestamp with time zone,
    shipped_at timestamp with time zone,
    delivered_at timestamp with time zone,
    canceled_at timestamp with time zone,
    data jsonb,
    provider_id text,
    shipping_option_id text,
    metadata jsonb,
    delivery_address_id text,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    deleted_at timestamp with time zone,
    marked_shipped_by text,
    created_by text,
    requires_shipping boolean DEFAULT true NOT NULL
);


ALTER TABLE public.fulfillment OWNER TO medusa_user;

--
-- Name: fulfillment_address; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.fulfillment_address (
    id text NOT NULL,
    company text,
    first_name text,
    last_name text,
    address_1 text,
    address_2 text,
    city text,
    country_code text,
    province text,
    postal_code text,
    phone text,
    metadata jsonb,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    deleted_at timestamp with time zone
);


ALTER TABLE public.fulfillment_address OWNER TO medusa_user;

--
-- Name: fulfillment_item; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.fulfillment_item (
    id text NOT NULL,
    title text NOT NULL,
    sku text NOT NULL,
    barcode text NOT NULL,
    quantity numeric NOT NULL,
    raw_quantity jsonb NOT NULL,
    line_item_id text,
    inventory_item_id text,
    fulfillment_id text NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    deleted_at timestamp with time zone
);


ALTER TABLE public.fulfillment_item OWNER TO medusa_user;

--
-- Name: fulfillment_label; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.fulfillment_label (
    id text NOT NULL,
    tracking_number text NOT NULL,
    tracking_url text NOT NULL,
    label_url text NOT NULL,
    fulfillment_id text NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    deleted_at timestamp with time zone
);


ALTER TABLE public.fulfillment_label OWNER TO medusa_user;

--
-- Name: fulfillment_provider; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.fulfillment_provider (
    id text NOT NULL,
    is_enabled boolean DEFAULT true NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    deleted_at timestamp with time zone
);


ALTER TABLE public.fulfillment_provider OWNER TO medusa_user;

--
-- Name: fulfillment_set; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.fulfillment_set (
    id text NOT NULL,
    name text NOT NULL,
    type text NOT NULL,
    metadata jsonb,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    deleted_at timestamp with time zone
);


ALTER TABLE public.fulfillment_set OWNER TO medusa_user;

--
-- Name: geo_zone; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.geo_zone (
    id text NOT NULL,
    type text DEFAULT 'country'::text NOT NULL,
    country_code text NOT NULL,
    province_code text,
    city text,
    service_zone_id text NOT NULL,
    postal_expression jsonb,
    metadata jsonb,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    deleted_at timestamp with time zone,
    CONSTRAINT geo_zone_type_check CHECK ((type = ANY (ARRAY['country'::text, 'province'::text, 'city'::text, 'zip'::text])))
);


ALTER TABLE public.geo_zone OWNER TO medusa_user;

--
-- Name: image; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.image (
    id text NOT NULL,
    url text NOT NULL,
    metadata jsonb,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    deleted_at timestamp with time zone,
    rank integer DEFAULT 0 NOT NULL,
    product_id text NOT NULL
);


ALTER TABLE public.image OWNER TO medusa_user;

--
-- Name: inventory_item; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.inventory_item (
    id text NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    deleted_at timestamp with time zone,
    sku text,
    origin_country text,
    hs_code text,
    mid_code text,
    material text,
    weight integer,
    length integer,
    height integer,
    width integer,
    requires_shipping boolean DEFAULT true NOT NULL,
    description text,
    title text,
    thumbnail text,
    metadata jsonb
);


ALTER TABLE public.inventory_item OWNER TO medusa_user;

--
-- Name: inventory_level; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.inventory_level (
    id text NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    deleted_at timestamp with time zone,
    inventory_item_id text NOT NULL,
    location_id text NOT NULL,
    stocked_quantity numeric DEFAULT 0 NOT NULL,
    reserved_quantity numeric DEFAULT 0 NOT NULL,
    incoming_quantity numeric DEFAULT 0 NOT NULL,
    metadata jsonb,
    raw_stocked_quantity jsonb,
    raw_reserved_quantity jsonb,
    raw_incoming_quantity jsonb
);


ALTER TABLE public.inventory_level OWNER TO medusa_user;

--
-- Name: invite; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.invite (
    id text NOT NULL,
    email text NOT NULL,
    accepted boolean DEFAULT false NOT NULL,
    token text NOT NULL,
    expires_at timestamp with time zone NOT NULL,
    metadata jsonb,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    deleted_at timestamp with time zone
);


ALTER TABLE public.invite OWNER TO medusa_user;

--
-- Name: link_module_migrations; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.link_module_migrations (
    id integer NOT NULL,
    table_name character varying(255) NOT NULL,
    link_descriptor jsonb DEFAULT '{}'::jsonb NOT NULL,
    created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP
);


ALTER TABLE public.link_module_migrations OWNER TO medusa_user;

--
-- Name: link_module_migrations_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.link_module_migrations_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER TABLE public.link_module_migrations_id_seq OWNER TO medusa_user;

--
-- Name: link_module_migrations_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.link_module_migrations_id_seq OWNED BY public.link_module_migrations.id;


--
-- Name: location_fulfillment_provider; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.location_fulfillment_provider (
    stock_location_id character varying(255) NOT NULL,
    fulfillment_provider_id character varying(255) NOT NULL,
    id character varying(255) NOT NULL,
    created_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    updated_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    deleted_at timestamp with time zone
);


ALTER TABLE public.location_fulfillment_provider OWNER TO medusa_user;

--
-- Name: location_fulfillment_set; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.location_fulfillment_set (
    stock_location_id character varying(255) NOT NULL,
    fulfillment_set_id character varying(255) NOT NULL,
    id character varying(255) NOT NULL,
    created_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    updated_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    deleted_at timestamp with time zone
);


ALTER TABLE public.location_fulfillment_set OWNER TO medusa_user;

--
-- Name: message; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.message (
    id text NOT NULL,
    text text NOT NULL,
    item_id text,
    admin_id text,
    customer_id text,
    quote_id text NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    deleted_at timestamp with time zone
);


ALTER TABLE public.message OWNER TO medusa_user;

--
-- Name: mikro_orm_migrations; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.mikro_orm_migrations (
    id integer NOT NULL,
    name character varying(255),
    executed_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP
);


ALTER TABLE public.mikro_orm_migrations OWNER TO medusa_user;

--
-- Name: mikro_orm_migrations_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.mikro_orm_migrations_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER TABLE public.mikro_orm_migrations_id_seq OWNER TO medusa_user;

--
-- Name: mikro_orm_migrations_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.mikro_orm_migrations_id_seq OWNED BY public.mikro_orm_migrations.id;


--
-- Name: notification; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.notification (
    id text NOT NULL,
    "to" text NOT NULL,
    channel text NOT NULL,
    template text NOT NULL,
    data jsonb,
    trigger_type text,
    resource_id text,
    resource_type text,
    receiver_id text,
    original_notification_id text,
    idempotency_key text,
    external_id text,
    provider_id text,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    deleted_at timestamp with time zone,
    status text DEFAULT 'pending'::text NOT NULL,
    CONSTRAINT notification_status_check CHECK ((status = ANY (ARRAY['pending'::text, 'success'::text, 'failure'::text])))
);


ALTER TABLE public.notification OWNER TO medusa_user;

--
-- Name: notification_provider; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.notification_provider (
    id text NOT NULL,
    handle text NOT NULL,
    name text NOT NULL,
    is_enabled boolean DEFAULT true NOT NULL,
    channels text[] DEFAULT '{}'::text[] NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    deleted_at timestamp with time zone
);


ALTER TABLE public.notification_provider OWNER TO medusa_user;

--
-- Name: order; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public."order" (
    id text NOT NULL,
    region_id text,
    display_id integer,
    customer_id text,
    version integer DEFAULT 1 NOT NULL,
    sales_channel_id text,
    status public.order_status_enum DEFAULT 'pending'::public.order_status_enum NOT NULL,
    is_draft_order boolean DEFAULT false NOT NULL,
    email text,
    currency_code text NOT NULL,
    shipping_address_id text,
    billing_address_id text,
    no_notification boolean,
    metadata jsonb,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    deleted_at timestamp with time zone,
    canceled_at timestamp with time zone
);


ALTER TABLE public."order" OWNER TO medusa_user;

--
-- Name: order_address; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.order_address (
    id text NOT NULL,
    customer_id text,
    company text,
    first_name text,
    last_name text,
    address_1 text,
    address_2 text,
    city text,
    country_code text,
    province text,
    postal_code text,
    phone text,
    metadata jsonb,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    deleted_at timestamp with time zone
);


ALTER TABLE public.order_address OWNER TO medusa_user;

--
-- Name: order_cart; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.order_cart (
    order_id character varying(255) NOT NULL,
    cart_id character varying(255) NOT NULL,
    id character varying(255) NOT NULL,
    created_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    updated_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    deleted_at timestamp with time zone
);


ALTER TABLE public.order_cart OWNER TO medusa_user;

--
-- Name: order_change; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.order_change (
    id text NOT NULL,
    order_id text NOT NULL,
    version integer NOT NULL,
    description text,
    status text DEFAULT 'pending'::text NOT NULL,
    internal_note text,
    created_by text,
    requested_by text,
    requested_at timestamp with time zone,
    confirmed_by text,
    confirmed_at timestamp with time zone,
    declined_by text,
    declined_reason text,
    metadata jsonb,
    declined_at timestamp with time zone,
    canceled_by text,
    canceled_at timestamp with time zone,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    change_type text,
    deleted_at timestamp with time zone,
    return_id text,
    claim_id text,
    exchange_id text,
    CONSTRAINT order_change_status_check CHECK ((status = ANY (ARRAY['confirmed'::text, 'declined'::text, 'requested'::text, 'pending'::text, 'canceled'::text])))
);


ALTER TABLE public.order_change OWNER TO medusa_user;

--
-- Name: order_change_action; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.order_change_action (
    id text NOT NULL,
    order_id text,
    version integer,
    ordering bigint NOT NULL,
    order_change_id text,
    reference text,
    reference_id text,
    action text NOT NULL,
    details jsonb,
    amount numeric,
    raw_amount jsonb,
    internal_note text,
    applied boolean DEFAULT false NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    deleted_at timestamp with time zone,
    return_id text,
    claim_id text,
    exchange_id text
);


ALTER TABLE public.order_change_action OWNER TO medusa_user;

--
-- Name: order_change_action_ordering_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.order_change_action_ordering_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER TABLE public.order_change_action_ordering_seq OWNER TO medusa_user;

--
-- Name: order_change_action_ordering_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.order_change_action_ordering_seq OWNED BY public.order_change_action.ordering;


--
-- Name: order_claim; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.order_claim (
    id text NOT NULL,
    order_id text NOT NULL,
    return_id text,
    order_version integer NOT NULL,
    display_id integer NOT NULL,
    type public.order_claim_type_enum NOT NULL,
    no_notification boolean,
    refund_amount numeric,
    raw_refund_amount jsonb,
    metadata jsonb,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    deleted_at timestamp with time zone,
    canceled_at timestamp with time zone,
    created_by text
);


ALTER TABLE public.order_claim OWNER TO medusa_user;

--
-- Name: order_claim_display_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.order_claim_display_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER TABLE public.order_claim_display_id_seq OWNER TO medusa_user;

--
-- Name: order_claim_display_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.order_claim_display_id_seq OWNED BY public.order_claim.display_id;


--
-- Name: order_claim_item; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.order_claim_item (
    id text NOT NULL,
    claim_id text NOT NULL,
    item_id text NOT NULL,
    is_additional_item boolean DEFAULT false NOT NULL,
    reason public.claim_reason_enum,
    quantity numeric NOT NULL,
    raw_quantity jsonb NOT NULL,
    note text,
    metadata jsonb,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    deleted_at timestamp with time zone
);


ALTER TABLE public.order_claim_item OWNER TO medusa_user;

--
-- Name: order_claim_item_image; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.order_claim_item_image (
    id text NOT NULL,
    claim_item_id text NOT NULL,
    url text NOT NULL,
    metadata jsonb,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    deleted_at timestamp with time zone
);


ALTER TABLE public.order_claim_item_image OWNER TO medusa_user;

--
-- Name: order_credit_line; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.order_credit_line (
    id text NOT NULL,
    order_id text NOT NULL,
    reference text,
    reference_id text,
    amount numeric NOT NULL,
    raw_amount jsonb NOT NULL,
    metadata jsonb,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    deleted_at timestamp with time zone
);


ALTER TABLE public.order_credit_line OWNER TO medusa_user;

--
-- Name: order_display_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.order_display_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER TABLE public.order_display_id_seq OWNER TO medusa_user;

--
-- Name: order_display_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.order_display_id_seq OWNED BY public."order".display_id;


--
-- Name: order_exchange; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.order_exchange (
    id text NOT NULL,
    order_id text NOT NULL,
    return_id text,
    order_version integer NOT NULL,
    display_id integer NOT NULL,
    no_notification boolean,
    allow_backorder boolean DEFAULT false NOT NULL,
    difference_due numeric,
    raw_difference_due jsonb,
    metadata jsonb,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    deleted_at timestamp with time zone,
    canceled_at timestamp with time zone,
    created_by text
);


ALTER TABLE public.order_exchange OWNER TO medusa_user;

--
-- Name: order_exchange_display_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.order_exchange_display_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER TABLE public.order_exchange_display_id_seq OWNER TO medusa_user;

--
-- Name: order_exchange_display_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.order_exchange_display_id_seq OWNED BY public.order_exchange.display_id;


--
-- Name: order_exchange_item; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.order_exchange_item (
    id text NOT NULL,
    exchange_id text NOT NULL,
    item_id text NOT NULL,
    quantity numeric NOT NULL,
    raw_quantity jsonb NOT NULL,
    note text,
    metadata jsonb,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    deleted_at timestamp with time zone
);


ALTER TABLE public.order_exchange_item OWNER TO medusa_user;

--
-- Name: order_fulfillment; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.order_fulfillment (
    order_id character varying(255) NOT NULL,
    fulfillment_id character varying(255) NOT NULL,
    id character varying(255) NOT NULL,
    created_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    updated_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    deleted_at timestamp with time zone
);


ALTER TABLE public.order_fulfillment OWNER TO medusa_user;

--
-- Name: order_item; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.order_item (
    id text NOT NULL,
    order_id text NOT NULL,
    version integer NOT NULL,
    item_id text NOT NULL,
    quantity numeric NOT NULL,
    raw_quantity jsonb NOT NULL,
    fulfilled_quantity numeric NOT NULL,
    raw_fulfilled_quantity jsonb NOT NULL,
    shipped_quantity numeric NOT NULL,
    raw_shipped_quantity jsonb NOT NULL,
    return_requested_quantity numeric NOT NULL,
    raw_return_requested_quantity jsonb NOT NULL,
    return_received_quantity numeric NOT NULL,
    raw_return_received_quantity jsonb NOT NULL,
    return_dismissed_quantity numeric NOT NULL,
    raw_return_dismissed_quantity jsonb NOT NULL,
    written_off_quantity numeric NOT NULL,
    raw_written_off_quantity jsonb NOT NULL,
    metadata jsonb,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    deleted_at timestamp with time zone,
    delivered_quantity numeric DEFAULT 0 NOT NULL,
    raw_delivered_quantity jsonb NOT NULL,
    unit_price numeric,
    raw_unit_price jsonb,
    compare_at_unit_price numeric,
    raw_compare_at_unit_price jsonb
);


ALTER TABLE public.order_item OWNER TO medusa_user;

--
-- Name: order_line_item; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.order_line_item (
    id text NOT NULL,
    totals_id text,
    title text NOT NULL,
    subtitle text,
    thumbnail text,
    variant_id text,
    product_id text,
    product_title text,
    product_description text,
    product_subtitle text,
    product_type text,
    product_collection text,
    product_handle text,
    variant_sku text,
    variant_barcode text,
    variant_title text,
    variant_option_values jsonb,
    requires_shipping boolean DEFAULT true NOT NULL,
    is_discountable boolean DEFAULT true NOT NULL,
    is_tax_inclusive boolean DEFAULT false NOT NULL,
    compare_at_unit_price numeric,
    raw_compare_at_unit_price jsonb,
    unit_price numeric NOT NULL,
    raw_unit_price jsonb NOT NULL,
    metadata jsonb,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    deleted_at timestamp with time zone,
    is_custom_price boolean DEFAULT false NOT NULL,
    product_type_id text,
    is_giftcard boolean DEFAULT false NOT NULL
);


ALTER TABLE public.order_line_item OWNER TO medusa_user;

--
-- Name: order_line_item_adjustment; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.order_line_item_adjustment (
    id text NOT NULL,
    description text,
    promotion_id text,
    code text,
    amount numeric NOT NULL,
    raw_amount jsonb NOT NULL,
    provider_id text,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    item_id text NOT NULL,
    deleted_at timestamp with time zone
);


ALTER TABLE public.order_line_item_adjustment OWNER TO medusa_user;

--
-- Name: order_line_item_tax_line; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.order_line_item_tax_line (
    id text NOT NULL,
    description text,
    tax_rate_id text,
    code text NOT NULL,
    rate numeric NOT NULL,
    raw_rate jsonb NOT NULL,
    provider_id text,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    item_id text NOT NULL,
    deleted_at timestamp with time zone
);


ALTER TABLE public.order_line_item_tax_line OWNER TO medusa_user;

--
-- Name: order_order_company_company; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.order_order_company_company (
    order_id character varying(255) NOT NULL,
    company_id character varying(255) NOT NULL,
    id character varying(255) NOT NULL,
    created_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    updated_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    deleted_at timestamp with time zone
);


ALTER TABLE public.order_order_company_company OWNER TO medusa_user;

--
-- Name: order_payment_collection; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.order_payment_collection (
    order_id character varying(255) NOT NULL,
    payment_collection_id character varying(255) NOT NULL,
    id character varying(255) NOT NULL,
    created_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    updated_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    deleted_at timestamp with time zone
);


ALTER TABLE public.order_payment_collection OWNER TO medusa_user;

--
-- Name: order_promotion; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.order_promotion (
    order_id character varying(255) NOT NULL,
    promotion_id character varying(255) NOT NULL,
    id character varying(255) NOT NULL,
    created_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    updated_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    deleted_at timestamp with time zone
);


ALTER TABLE public.order_promotion OWNER TO medusa_user;

--
-- Name: order_shipping; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.order_shipping (
    id text NOT NULL,
    order_id text NOT NULL,
    version integer NOT NULL,
    shipping_method_id text NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    deleted_at timestamp with time zone,
    return_id text,
    claim_id text,
    exchange_id text
);


ALTER TABLE public.order_shipping OWNER TO medusa_user;

--
-- Name: order_shipping_method; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.order_shipping_method (
    id text NOT NULL,
    name text NOT NULL,
    description jsonb,
    amount numeric NOT NULL,
    raw_amount jsonb NOT NULL,
    is_tax_inclusive boolean DEFAULT false NOT NULL,
    shipping_option_id text,
    data jsonb,
    metadata jsonb,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    deleted_at timestamp with time zone,
    is_custom_amount boolean DEFAULT false NOT NULL
);


ALTER TABLE public.order_shipping_method OWNER TO medusa_user;

--
-- Name: order_shipping_method_adjustment; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.order_shipping_method_adjustment (
    id text NOT NULL,
    description text,
    promotion_id text,
    code text,
    amount numeric NOT NULL,
    raw_amount jsonb NOT NULL,
    provider_id text,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    shipping_method_id text NOT NULL,
    deleted_at timestamp with time zone
);


ALTER TABLE public.order_shipping_method_adjustment OWNER TO medusa_user;

--
-- Name: order_shipping_method_tax_line; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.order_shipping_method_tax_line (
    id text NOT NULL,
    description text,
    tax_rate_id text,
    code text NOT NULL,
    rate numeric NOT NULL,
    raw_rate jsonb NOT NULL,
    provider_id text,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    shipping_method_id text NOT NULL,
    deleted_at timestamp with time zone
);


ALTER TABLE public.order_shipping_method_tax_line OWNER TO medusa_user;

--
-- Name: order_summary; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.order_summary (
    id text NOT NULL,
    order_id text NOT NULL,
    version integer DEFAULT 1 NOT NULL,
    totals jsonb,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    deleted_at timestamp with time zone
);


ALTER TABLE public.order_summary OWNER TO medusa_user;

--
-- Name: order_transaction; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.order_transaction (
    id text NOT NULL,
    order_id text NOT NULL,
    version integer DEFAULT 1 NOT NULL,
    amount numeric NOT NULL,
    raw_amount jsonb NOT NULL,
    currency_code text NOT NULL,
    reference text,
    reference_id text,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    deleted_at timestamp with time zone,
    return_id text,
    claim_id text,
    exchange_id text
);


ALTER TABLE public.order_transaction OWNER TO medusa_user;

--
-- Name: payment; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.payment (
    id text NOT NULL,
    amount numeric NOT NULL,
    raw_amount jsonb NOT NULL,
    currency_code text NOT NULL,
    provider_id text NOT NULL,
    data jsonb,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    deleted_at timestamp with time zone,
    captured_at timestamp with time zone,
    canceled_at timestamp with time zone,
    payment_collection_id text NOT NULL,
    payment_session_id text NOT NULL,
    metadata jsonb
);


ALTER TABLE public.payment OWNER TO medusa_user;

--
-- Name: payment_collection; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.payment_collection (
    id text NOT NULL,
    currency_code text NOT NULL,
    amount numeric NOT NULL,
    raw_amount jsonb NOT NULL,
    authorized_amount numeric,
    raw_authorized_amount jsonb,
    captured_amount numeric,
    raw_captured_amount jsonb,
    refunded_amount numeric,
    raw_refunded_amount jsonb,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    deleted_at timestamp with time zone,
    completed_at timestamp with time zone,
    status text DEFAULT 'not_paid'::text NOT NULL,
    metadata jsonb,
    CONSTRAINT payment_collection_status_check CHECK ((status = ANY (ARRAY['not_paid'::text, 'awaiting'::text, 'authorized'::text, 'partially_authorized'::text, 'canceled'::text, 'failed'::text, 'completed'::text])))
);


ALTER TABLE public.payment_collection OWNER TO medusa_user;

--
-- Name: payment_collection_payment_providers; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.payment_collection_payment_providers (
    payment_collection_id text NOT NULL,
    payment_provider_id text NOT NULL
);


ALTER TABLE public.payment_collection_payment_providers OWNER TO medusa_user;

--
-- Name: payment_provider; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.payment_provider (
    id text NOT NULL,
    is_enabled boolean DEFAULT true NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    deleted_at timestamp with time zone
);


ALTER TABLE public.payment_provider OWNER TO medusa_user;

--
-- Name: payment_session; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.payment_session (
    id text NOT NULL,
    currency_code text NOT NULL,
    amount numeric NOT NULL,
    raw_amount jsonb NOT NULL,
    provider_id text NOT NULL,
    data jsonb DEFAULT '{}'::jsonb NOT NULL,
    context jsonb,
    status text DEFAULT 'pending'::text NOT NULL,
    authorized_at timestamp with time zone,
    payment_collection_id text NOT NULL,
    metadata jsonb,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    deleted_at timestamp with time zone,
    CONSTRAINT payment_session_status_check CHECK ((status = ANY (ARRAY['authorized'::text, 'captured'::text, 'pending'::text, 'requires_more'::text, 'error'::text, 'canceled'::text])))
);


ALTER TABLE public.payment_session OWNER TO medusa_user;

--
-- Name: price; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.price (
    id text NOT NULL,
    title text,
    price_set_id text NOT NULL,
    currency_code text NOT NULL,
    raw_amount jsonb NOT NULL,
    rules_count integer DEFAULT 0,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    deleted_at timestamp with time zone,
    price_list_id text,
    amount numeric NOT NULL,
    min_quantity integer,
    max_quantity integer
);


ALTER TABLE public.price OWNER TO medusa_user;

--
-- Name: price_list; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.price_list (
    id text NOT NULL,
    status text DEFAULT 'draft'::text NOT NULL,
    starts_at timestamp with time zone,
    ends_at timestamp with time zone,
    rules_count integer DEFAULT 0,
    title text NOT NULL,
    description text NOT NULL,
    type text DEFAULT 'sale'::text NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    deleted_at timestamp with time zone,
    CONSTRAINT price_list_status_check CHECK ((status = ANY (ARRAY['active'::text, 'draft'::text]))),
    CONSTRAINT price_list_type_check CHECK ((type = ANY (ARRAY['sale'::text, 'override'::text])))
);


ALTER TABLE public.price_list OWNER TO medusa_user;

--
-- Name: price_list_rule; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.price_list_rule (
    id text NOT NULL,
    price_list_id text NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    deleted_at timestamp with time zone,
    value jsonb,
    attribute text DEFAULT ''::text NOT NULL
);


ALTER TABLE public.price_list_rule OWNER TO medusa_user;

--
-- Name: price_preference; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.price_preference (
    id text NOT NULL,
    attribute text NOT NULL,
    value text,
    is_tax_inclusive boolean DEFAULT false NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    deleted_at timestamp with time zone
);


ALTER TABLE public.price_preference OWNER TO medusa_user;

--
-- Name: price_rule; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.price_rule (
    id text NOT NULL,
    value text NOT NULL,
    priority integer DEFAULT 0 NOT NULL,
    price_id text NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    deleted_at timestamp with time zone,
    attribute text DEFAULT ''::text NOT NULL,
    operator text DEFAULT 'eq'::text NOT NULL,
    CONSTRAINT price_rule_operator_check CHECK ((operator = ANY (ARRAY['gte'::text, 'lte'::text, 'gt'::text, 'lt'::text, 'eq'::text])))
);


ALTER TABLE public.price_rule OWNER TO medusa_user;

--
-- Name: price_set; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.price_set (
    id text NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    deleted_at timestamp with time zone
);


ALTER TABLE public.price_set OWNER TO medusa_user;

--
-- Name: product; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.product (
    id text NOT NULL,
    title text NOT NULL,
    handle text NOT NULL,
    subtitle text,
    description text,
    is_giftcard boolean DEFAULT false NOT NULL,
    status text DEFAULT 'draft'::text NOT NULL,
    thumbnail text,
    weight text,
    length text,
    height text,
    width text,
    origin_country text,
    hs_code text,
    mid_code text,
    material text,
    collection_id text,
    type_id text,
    discountable boolean DEFAULT true NOT NULL,
    external_id text,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    deleted_at timestamp with time zone,
    metadata jsonb,
    CONSTRAINT product_status_check CHECK ((status = ANY (ARRAY['draft'::text, 'proposed'::text, 'published'::text, 'rejected'::text])))
);


ALTER TABLE public.product OWNER TO medusa_user;

--
-- Name: product_category; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.product_category (
    id text NOT NULL,
    name text NOT NULL,
    description text DEFAULT ''::text NOT NULL,
    handle text NOT NULL,
    mpath text NOT NULL,
    is_active boolean DEFAULT false NOT NULL,
    is_internal boolean DEFAULT false NOT NULL,
    rank integer DEFAULT 0 NOT NULL,
    parent_category_id text,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    deleted_at timestamp with time zone,
    metadata jsonb
);


ALTER TABLE public.product_category OWNER TO medusa_user;

--
-- Name: product_category_product; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.product_category_product (
    product_id text NOT NULL,
    product_category_id text NOT NULL
);


ALTER TABLE public.product_category_product OWNER TO medusa_user;

--
-- Name: product_collection; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.product_collection (
    id text NOT NULL,
    title text NOT NULL,
    handle text NOT NULL,
    metadata jsonb,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    deleted_at timestamp with time zone
);


ALTER TABLE public.product_collection OWNER TO medusa_user;

--
-- Name: product_option; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.product_option (
    id text NOT NULL,
    title text NOT NULL,
    product_id text NOT NULL,
    metadata jsonb,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    deleted_at timestamp with time zone
);


ALTER TABLE public.product_option OWNER TO medusa_user;

--
-- Name: product_option_value; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.product_option_value (
    id text NOT NULL,
    value text NOT NULL,
    option_id text,
    metadata jsonb,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    deleted_at timestamp with time zone
);


ALTER TABLE public.product_option_value OWNER TO medusa_user;

--
-- Name: product_sales_channel; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.product_sales_channel (
    product_id character varying(255) NOT NULL,
    sales_channel_id character varying(255) NOT NULL,
    id character varying(255) NOT NULL,
    created_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    updated_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    deleted_at timestamp with time zone
);


ALTER TABLE public.product_sales_channel OWNER TO medusa_user;

--
-- Name: product_shipping_profile; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.product_shipping_profile (
    product_id character varying(255) NOT NULL,
    shipping_profile_id character varying(255) NOT NULL,
    id character varying(255) NOT NULL,
    created_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    updated_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    deleted_at timestamp with time zone
);


ALTER TABLE public.product_shipping_profile OWNER TO medusa_user;

--
-- Name: product_tag; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.product_tag (
    id text NOT NULL,
    value text NOT NULL,
    metadata jsonb,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    deleted_at timestamp with time zone
);


ALTER TABLE public.product_tag OWNER TO medusa_user;

--
-- Name: product_tags; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.product_tags (
    product_id text NOT NULL,
    product_tag_id text NOT NULL
);


ALTER TABLE public.product_tags OWNER TO medusa_user;

--
-- Name: product_type; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.product_type (
    id text NOT NULL,
    value text NOT NULL,
    metadata json,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    deleted_at timestamp with time zone
);


ALTER TABLE public.product_type OWNER TO medusa_user;

--
-- Name: product_variant; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.product_variant (
    id text NOT NULL,
    title text NOT NULL,
    sku text,
    barcode text,
    ean text,
    upc text,
    allow_backorder boolean DEFAULT false NOT NULL,
    manage_inventory boolean DEFAULT true NOT NULL,
    hs_code text,
    origin_country text,
    mid_code text,
    material text,
    weight integer,
    length integer,
    height integer,
    width integer,
    metadata jsonb,
    variant_rank integer DEFAULT 0,
    product_id text,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    deleted_at timestamp with time zone
);


ALTER TABLE public.product_variant OWNER TO medusa_user;

--
-- Name: product_variant_inventory_item; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.product_variant_inventory_item (
    variant_id character varying(255) NOT NULL,
    inventory_item_id character varying(255) NOT NULL,
    id character varying(255) NOT NULL,
    required_quantity integer DEFAULT 1 NOT NULL,
    created_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    updated_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    deleted_at timestamp with time zone
);


ALTER TABLE public.product_variant_inventory_item OWNER TO medusa_user;

--
-- Name: product_variant_option; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.product_variant_option (
    variant_id text NOT NULL,
    option_value_id text NOT NULL
);


ALTER TABLE public.product_variant_option OWNER TO medusa_user;

--
-- Name: product_variant_price_set; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.product_variant_price_set (
    variant_id character varying(255) NOT NULL,
    price_set_id character varying(255) NOT NULL,
    id character varying(255) NOT NULL,
    created_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    updated_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    deleted_at timestamp with time zone
);


ALTER TABLE public.product_variant_price_set OWNER TO medusa_user;

--
-- Name: promotion; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.promotion (
    id text NOT NULL,
    code text NOT NULL,
    campaign_id text,
    is_automatic boolean DEFAULT false NOT NULL,
    type text NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    deleted_at timestamp with time zone,
    status text DEFAULT 'draft'::text NOT NULL,
    CONSTRAINT promotion_status_check CHECK ((status = ANY (ARRAY['draft'::text, 'active'::text, 'inactive'::text]))),
    CONSTRAINT promotion_type_check CHECK ((type = ANY (ARRAY['standard'::text, 'buyget'::text])))
);


ALTER TABLE public.promotion OWNER TO medusa_user;

--
-- Name: promotion_application_method; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.promotion_application_method (
    id text NOT NULL,
    value numeric,
    raw_value jsonb,
    max_quantity integer,
    apply_to_quantity integer,
    buy_rules_min_quantity integer,
    type text NOT NULL,
    target_type text NOT NULL,
    allocation text,
    promotion_id text NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    deleted_at timestamp with time zone,
    currency_code text,
    CONSTRAINT promotion_application_method_allocation_check CHECK ((allocation = ANY (ARRAY['each'::text, 'across'::text]))),
    CONSTRAINT promotion_application_method_target_type_check CHECK ((target_type = ANY (ARRAY['order'::text, 'shipping_methods'::text, 'items'::text]))),
    CONSTRAINT promotion_application_method_type_check CHECK ((type = ANY (ARRAY['fixed'::text, 'percentage'::text])))
);


ALTER TABLE public.promotion_application_method OWNER TO medusa_user;

--
-- Name: promotion_campaign; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.promotion_campaign (
    id text NOT NULL,
    name text NOT NULL,
    description text,
    campaign_identifier text NOT NULL,
    starts_at timestamp with time zone,
    ends_at timestamp with time zone,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    deleted_at timestamp with time zone
);


ALTER TABLE public.promotion_campaign OWNER TO medusa_user;

--
-- Name: promotion_campaign_budget; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.promotion_campaign_budget (
    id text NOT NULL,
    type text NOT NULL,
    campaign_id text NOT NULL,
    "limit" numeric,
    raw_limit jsonb,
    used numeric DEFAULT 0 NOT NULL,
    raw_used jsonb NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    deleted_at timestamp with time zone,
    currency_code text,
    CONSTRAINT promotion_campaign_budget_type_check CHECK ((type = ANY (ARRAY['spend'::text, 'usage'::text])))
);


ALTER TABLE public.promotion_campaign_budget OWNER TO medusa_user;

--
-- Name: promotion_promotion_rule; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.promotion_promotion_rule (
    promotion_id text NOT NULL,
    promotion_rule_id text NOT NULL
);


ALTER TABLE public.promotion_promotion_rule OWNER TO medusa_user;

--
-- Name: promotion_rule; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.promotion_rule (
    id text NOT NULL,
    description text,
    attribute text NOT NULL,
    operator text NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    deleted_at timestamp with time zone,
    CONSTRAINT promotion_rule_operator_check CHECK ((operator = ANY (ARRAY['gte'::text, 'lte'::text, 'gt'::text, 'lt'::text, 'eq'::text, 'ne'::text, 'in'::text])))
);


ALTER TABLE public.promotion_rule OWNER TO medusa_user;

--
-- Name: promotion_rule_value; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.promotion_rule_value (
    id text NOT NULL,
    promotion_rule_id text NOT NULL,
    value text NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    deleted_at timestamp with time zone
);


ALTER TABLE public.promotion_rule_value OWNER TO medusa_user;

--
-- Name: provider_identity; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.provider_identity (
    id text NOT NULL,
    entity_id text NOT NULL,
    provider text NOT NULL,
    auth_identity_id text NOT NULL,
    user_metadata jsonb,
    provider_metadata jsonb,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    deleted_at timestamp with time zone
);


ALTER TABLE public.provider_identity OWNER TO medusa_user;

--
-- Name: publishable_api_key_sales_channel; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.publishable_api_key_sales_channel (
    publishable_key_id character varying(255) NOT NULL,
    sales_channel_id character varying(255) NOT NULL,
    id character varying(255) NOT NULL,
    created_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    updated_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    deleted_at timestamp with time zone
);


ALTER TABLE public.publishable_api_key_sales_channel OWNER TO medusa_user;

--
-- Name: quote; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.quote (
    id text NOT NULL,
    status text DEFAULT 'pending_merchant'::text NOT NULL,
    customer_id text NOT NULL,
    draft_order_id text NOT NULL,
    order_change_id text NOT NULL,
    cart_id text NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    deleted_at timestamp with time zone,
    CONSTRAINT quote_status_check CHECK ((status = ANY (ARRAY['pending_merchant'::text, 'pending_customer'::text, 'accepted'::text, 'customer_rejected'::text, 'merchant_rejected'::text])))
);


ALTER TABLE public.quote OWNER TO medusa_user;

--
-- Name: refund; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.refund (
    id text NOT NULL,
    amount numeric NOT NULL,
    raw_amount jsonb NOT NULL,
    payment_id text NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    deleted_at timestamp with time zone,
    created_by text,
    metadata jsonb,
    refund_reason_id text,
    note text
);


ALTER TABLE public.refund OWNER TO medusa_user;

--
-- Name: refund_reason; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.refund_reason (
    id text NOT NULL,
    label text NOT NULL,
    description text,
    metadata jsonb,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    deleted_at timestamp with time zone
);


ALTER TABLE public.refund_reason OWNER TO medusa_user;

--
-- Name: region; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.region (
    id text NOT NULL,
    name text NOT NULL,
    currency_code text NOT NULL,
    metadata jsonb,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    deleted_at timestamp with time zone,
    automatic_taxes boolean DEFAULT true NOT NULL
);


ALTER TABLE public.region OWNER TO medusa_user;

--
-- Name: region_country; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.region_country (
    iso_2 text NOT NULL,
    iso_3 text NOT NULL,
    num_code text NOT NULL,
    name text NOT NULL,
    display_name text NOT NULL,
    region_id text,
    metadata jsonb,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    deleted_at timestamp with time zone
);


ALTER TABLE public.region_country OWNER TO medusa_user;

--
-- Name: region_payment_provider; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.region_payment_provider (
    region_id character varying(255) NOT NULL,
    payment_provider_id character varying(255) NOT NULL,
    id character varying(255) NOT NULL,
    created_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    updated_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    deleted_at timestamp with time zone
);


ALTER TABLE public.region_payment_provider OWNER TO medusa_user;

--
-- Name: reservation_item; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.reservation_item (
    id text NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    deleted_at timestamp with time zone,
    line_item_id text,
    location_id text NOT NULL,
    quantity numeric NOT NULL,
    external_id text,
    description text,
    created_by text,
    metadata jsonb,
    inventory_item_id text NOT NULL,
    allow_backorder boolean DEFAULT false,
    raw_quantity jsonb
);


ALTER TABLE public.reservation_item OWNER TO medusa_user;

--
-- Name: return; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.return (
    id text NOT NULL,
    order_id text NOT NULL,
    claim_id text,
    exchange_id text,
    order_version integer NOT NULL,
    display_id integer NOT NULL,
    status public.return_status_enum DEFAULT 'open'::public.return_status_enum NOT NULL,
    no_notification boolean,
    refund_amount numeric,
    raw_refund_amount jsonb,
    metadata jsonb,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    deleted_at timestamp with time zone,
    received_at timestamp with time zone,
    canceled_at timestamp with time zone,
    location_id text,
    requested_at timestamp with time zone,
    created_by text
);


ALTER TABLE public.return OWNER TO medusa_user;

--
-- Name: return_display_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.return_display_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER TABLE public.return_display_id_seq OWNER TO medusa_user;

--
-- Name: return_display_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.return_display_id_seq OWNED BY public.return.display_id;


--
-- Name: return_fulfillment; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.return_fulfillment (
    return_id character varying(255) NOT NULL,
    fulfillment_id character varying(255) NOT NULL,
    id character varying(255) NOT NULL,
    created_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    updated_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    deleted_at timestamp with time zone
);


ALTER TABLE public.return_fulfillment OWNER TO medusa_user;

--
-- Name: return_item; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.return_item (
    id text NOT NULL,
    return_id text NOT NULL,
    reason_id text,
    item_id text NOT NULL,
    quantity numeric NOT NULL,
    raw_quantity jsonb NOT NULL,
    received_quantity numeric DEFAULT 0 NOT NULL,
    raw_received_quantity jsonb NOT NULL,
    note text,
    metadata jsonb,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    deleted_at timestamp with time zone,
    damaged_quantity numeric DEFAULT 0 NOT NULL,
    raw_damaged_quantity jsonb NOT NULL
);


ALTER TABLE public.return_item OWNER TO medusa_user;

--
-- Name: return_reason; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.return_reason (
    id character varying NOT NULL,
    value character varying NOT NULL,
    label character varying NOT NULL,
    description character varying,
    metadata jsonb,
    parent_return_reason_id character varying,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    deleted_at timestamp with time zone
);


ALTER TABLE public.return_reason OWNER TO medusa_user;

--
-- Name: sales_channel; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.sales_channel (
    id text NOT NULL,
    name text NOT NULL,
    description text,
    is_disabled boolean DEFAULT false NOT NULL,
    metadata jsonb,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    deleted_at timestamp with time zone
);


ALTER TABLE public.sales_channel OWNER TO medusa_user;

--
-- Name: sales_channel_stock_location; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.sales_channel_stock_location (
    sales_channel_id character varying(255) NOT NULL,
    stock_location_id character varying(255) NOT NULL,
    id character varying(255) NOT NULL,
    created_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    updated_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    deleted_at timestamp with time zone
);


ALTER TABLE public.sales_channel_stock_location OWNER TO medusa_user;

--
-- Name: script_migrations; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.script_migrations (
    id integer NOT NULL,
    script_name character varying(255) NOT NULL,
    created_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP,
    finished_at timestamp with time zone
);


ALTER TABLE public.script_migrations OWNER TO medusa_user;

--
-- Name: script_migrations_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.script_migrations_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER TABLE public.script_migrations_id_seq OWNER TO medusa_user;

--
-- Name: script_migrations_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.script_migrations_id_seq OWNED BY public.script_migrations.id;


--
-- Name: service_zone; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.service_zone (
    id text NOT NULL,
    name text NOT NULL,
    metadata jsonb,
    fulfillment_set_id text NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    deleted_at timestamp with time zone
);


ALTER TABLE public.service_zone OWNER TO medusa_user;

--
-- Name: shipping_option; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.shipping_option (
    id text NOT NULL,
    name text NOT NULL,
    price_type text DEFAULT 'flat'::text NOT NULL,
    service_zone_id text NOT NULL,
    shipping_profile_id text,
    provider_id text,
    data jsonb,
    metadata jsonb,
    shipping_option_type_id text NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    deleted_at timestamp with time zone,
    CONSTRAINT shipping_option_price_type_check CHECK ((price_type = ANY (ARRAY['calculated'::text, 'flat'::text])))
);


ALTER TABLE public.shipping_option OWNER TO medusa_user;

--
-- Name: shipping_option_price_set; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.shipping_option_price_set (
    shipping_option_id character varying(255) NOT NULL,
    price_set_id character varying(255) NOT NULL,
    id character varying(255) NOT NULL,
    created_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    updated_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    deleted_at timestamp with time zone
);


ALTER TABLE public.shipping_option_price_set OWNER TO medusa_user;

--
-- Name: shipping_option_rule; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.shipping_option_rule (
    id text NOT NULL,
    attribute text NOT NULL,
    operator text NOT NULL,
    value jsonb,
    shipping_option_id text NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    deleted_at timestamp with time zone,
    CONSTRAINT shipping_option_rule_operator_check CHECK ((operator = ANY (ARRAY['in'::text, 'eq'::text, 'ne'::text, 'gt'::text, 'gte'::text, 'lt'::text, 'lte'::text, 'nin'::text])))
);


ALTER TABLE public.shipping_option_rule OWNER TO medusa_user;

--
-- Name: shipping_option_type; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.shipping_option_type (
    id text NOT NULL,
    label text NOT NULL,
    description text,
    code text NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    deleted_at timestamp with time zone
);


ALTER TABLE public.shipping_option_type OWNER TO medusa_user;

--
-- Name: shipping_profile; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.shipping_profile (
    id text NOT NULL,
    name text NOT NULL,
    type text NOT NULL,
    metadata jsonb,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    deleted_at timestamp with time zone
);


ALTER TABLE public.shipping_profile OWNER TO medusa_user;

--
-- Name: stock_location; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.stock_location (
    id text NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    deleted_at timestamp with time zone,
    name text NOT NULL,
    address_id text,
    metadata jsonb
);


ALTER TABLE public.stock_location OWNER TO medusa_user;

--
-- Name: stock_location_address; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.stock_location_address (
    id text NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    deleted_at timestamp with time zone,
    address_1 text NOT NULL,
    address_2 text,
    company text,
    city text,
    country_code text NOT NULL,
    phone text,
    province text,
    postal_code text,
    metadata jsonb
);


ALTER TABLE public.stock_location_address OWNER TO medusa_user;

--
-- Name: store; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.store (
    id text NOT NULL,
    name text DEFAULT 'Medusa Store'::text NOT NULL,
    default_sales_channel_id text,
    default_region_id text,
    default_location_id text,
    metadata jsonb,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    deleted_at timestamp with time zone
);


ALTER TABLE public.store OWNER TO medusa_user;

--
-- Name: store_currency; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.store_currency (
    id text NOT NULL,
    currency_code text NOT NULL,
    is_default boolean DEFAULT false NOT NULL,
    store_id text,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    deleted_at timestamp with time zone
);


ALTER TABLE public.store_currency OWNER TO medusa_user;

--
-- Name: tax_provider; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.tax_provider (
    id text NOT NULL,
    is_enabled boolean DEFAULT true NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    deleted_at timestamp with time zone
);


ALTER TABLE public.tax_provider OWNER TO medusa_user;

--
-- Name: tax_rate; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.tax_rate (
    id text NOT NULL,
    rate real,
    code text NOT NULL,
    name text NOT NULL,
    is_default boolean DEFAULT false NOT NULL,
    is_combinable boolean DEFAULT false NOT NULL,
    tax_region_id text NOT NULL,
    metadata jsonb,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    created_by text,
    deleted_at timestamp with time zone
);


ALTER TABLE public.tax_rate OWNER TO medusa_user;

--
-- Name: tax_rate_rule; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.tax_rate_rule (
    id text NOT NULL,
    tax_rate_id text NOT NULL,
    reference_id text NOT NULL,
    reference text NOT NULL,
    metadata jsonb,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    created_by text,
    deleted_at timestamp with time zone
);


ALTER TABLE public.tax_rate_rule OWNER TO medusa_user;

--
-- Name: tax_region; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.tax_region (
    id text NOT NULL,
    provider_id text,
    country_code text NOT NULL,
    province_code text,
    parent_id text,
    metadata jsonb,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    created_by text,
    deleted_at timestamp with time zone,
    CONSTRAINT "CK_tax_region_country_top_level" CHECK (((parent_id IS NULL) OR (province_code IS NOT NULL))),
    CONSTRAINT "CK_tax_region_provider_top_level" CHECK (((parent_id IS NULL) OR (provider_id IS NULL)))
);


ALTER TABLE public.tax_region OWNER TO medusa_user;

--
-- Name: user; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public."user" (
    id text NOT NULL,
    first_name text,
    last_name text,
    email text NOT NULL,
    avatar_url text,
    metadata jsonb,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    deleted_at timestamp with time zone
);


ALTER TABLE public."user" OWNER TO medusa_user;

--
-- Name: workflow_execution; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.workflow_execution (
    id character varying NOT NULL,
    workflow_id character varying NOT NULL,
    transaction_id character varying NOT NULL,
    execution jsonb,
    context jsonb,
    state character varying NOT NULL,
    created_at timestamp without time zone DEFAULT now() NOT NULL,
    updated_at timestamp without time zone DEFAULT now() NOT NULL,
    deleted_at timestamp without time zone,
    retention_time integer,
    run_id text DEFAULT '01K3JWWFHHN7SJ0FZQH5VW0E34'::text NOT NULL
);


ALTER TABLE public.workflow_execution OWNER TO medusa_user;

--
-- Name: link_module_migrations id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.link_module_migrations ALTER COLUMN id SET DEFAULT nextval('public.link_module_migrations_id_seq'::regclass);


--
-- Name: mikro_orm_migrations id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.mikro_orm_migrations ALTER COLUMN id SET DEFAULT nextval('public.mikro_orm_migrations_id_seq'::regclass);


--
-- Name: order display_id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public."order" ALTER COLUMN display_id SET DEFAULT nextval('public.order_display_id_seq'::regclass);


--
-- Name: order_change_action ordering; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.order_change_action ALTER COLUMN ordering SET DEFAULT nextval('public.order_change_action_ordering_seq'::regclass);


--
-- Name: order_claim display_id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.order_claim ALTER COLUMN display_id SET DEFAULT nextval('public.order_claim_display_id_seq'::regclass);


--
-- Name: order_exchange display_id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.order_exchange ALTER COLUMN display_id SET DEFAULT nextval('public.order_exchange_display_id_seq'::regclass);


--
-- Name: return display_id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.return ALTER COLUMN display_id SET DEFAULT nextval('public.return_display_id_seq'::regclass);


--
-- Name: script_migrations id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.script_migrations ALTER COLUMN id SET DEFAULT nextval('public.script_migrations_id_seq'::regclass);


--
-- Data for Name: account_holder; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.account_holder (id, provider_id, external_id, email, data, metadata, created_at, updated_at, deleted_at) FROM stdin;
\.


--
-- Data for Name: api_key; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.api_key (id, token, salt, redacted, title, type, last_used_at, created_by, created_at, revoked_by, revoked_at, updated_at, deleted_at) FROM stdin;
apk_01K459EFHFXM7RQ0F83VPQT9W6	pk_14306e1710174a46744130794dc640ab43946931dfe08ae7ceb3b11d63d387d9		pk_143***7d9	Gaming Store	publishable	\N	user_01K3JX0JQSR29KEEDQWSS9Z8V2	2025-09-02 13:21:48.08+00	\N	\N	2025-09-02 13:21:48.08+00	\N
apk_01K468JQVT09H6JZ0GJSK90JPZ	pk_137678f336842c7adecace43a8501a29f7c9f70c2356107b3f57a7350ae4373c		pk_137***73c	test	publishable	\N	user_01K4651FWB7DQKNKD5ZFKBDW0C	2025-09-02 22:25:53.533+00	\N	\N	2025-09-02 22:25:53.534+00	\N
\.


--
-- Data for Name: application_method_buy_rules; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.application_method_buy_rules (application_method_id, promotion_rule_id) FROM stdin;
\.


--
-- Data for Name: application_method_target_rules; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.application_method_target_rules (application_method_id, promotion_rule_id) FROM stdin;
\.


--
-- Data for Name: approval; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.approval (id, cart_id, type, status, created_by, handled_by, created_at, updated_at, deleted_at) FROM stdin;
\.


--
-- Data for Name: approval_settings; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.approval_settings (id, requires_admin_approval, requires_sales_manager_approval, created_at, updated_at, deleted_at, company_id) FROM stdin;
apprset_01K469R3Q1ZJA6RK7YE50RCMTR	f	f	2025-09-02 22:46:18.082+00	2025-09-02 22:46:18.082+00	\N	comp_01K469R3N5HVDWTANYW1E2AH8M
\.


--
-- Data for Name: approval_status; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.approval_status (id, cart_id, status, created_at, updated_at, deleted_at) FROM stdin;
\.


--
-- Data for Name: auth_identity; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.auth_identity (id, app_metadata, created_at, updated_at, deleted_at) FROM stdin;
authid_01K3JX0JYQD9KAARR4C8ZD1EH1	{"user_id": "user_01K3JX0JQSR29KEEDQWSS9Z8V2"}	2025-08-26 09:58:10.136+00	2025-08-26 09:58:10.18+00	\N
authid_01K3K1GANX6YZYHSDY8G7M8Y7K	{"customer_id": "cus_01K3K1GAWRWQ0NDF1ZBVQTHZ74"}	2025-08-26 11:16:40.256+00	2025-08-26 11:16:40.538+00	\N
authid_01K4651G197588CAA6ZDSW69F8	{"user_id": "user_01K4651FWB7DQKNKD5ZFKBDW0C"}	2025-09-02 21:24:02.729+00	2025-09-02 21:24:02.74+00	\N
authid_01K469QS4MV8VNZVFG5N89724A	{"customer_id": "cus_01K469QSHB3M9JP8JHDFXBD9NY"}	2025-09-02 22:46:07.254+00	2025-09-02 22:46:07.71+00	\N
\.


--
-- Data for Name: capture; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.capture (id, amount, raw_amount, payment_id, created_at, updated_at, deleted_at, created_by, metadata) FROM stdin;
capt_01K3K1XT18G94V6W8QXA04RNJN	30	{"value": "30", "precision": 20}	pay_01K3K1T1NZ81VHH8BF7G4PC0MG	2025-08-26 11:24:01.962+00	2025-08-26 11:24:01.962+00	\N	\N	\N
capt_01K3K4DVWAMWHMNMQ0AMXQJR92	30	{"value": "30", "precision": 20}	pay_01K3K3Z4BAEAP9F5ZQ85FA7T7V	2025-08-26 12:07:45.291+00	2025-08-26 12:07:45.291+00	\N	\N	\N
capt_01K3K5DFVQEGGB105S73TDN768	25	{"value": "25", "precision": 20}	pay_01K3K5708EPFBS7JVXJWSD06JH	2025-08-26 12:25:01.559+00	2025-08-26 12:25:01.559+00	\N	\N	\N
capt_01K3NFJDMASG3J9PSWR3KWTN4S	11	{"value": "11", "precision": 20}	pay_01K3N60RVAMYTC7DYNA9K1J1RQ	2025-08-27 10:00:57.741+00	2025-08-27 10:00:57.741+00	\N	\N	\N
capt_01K3RB1ZEX1GEVWFJ7Z2H9DWTA	9	{"value": "9", "precision": 20}	pay_01K3RATTMMF71BWHV99GXJB8RM	2025-08-28 12:39:47.934+00	2025-08-28 12:39:47.934+00	\N	\N	\N
\.


--
-- Data for Name: cart; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.cart (id, region_id, customer_id, sales_channel_id, email, currency_code, shipping_address_id, billing_address_id, metadata, created_at, updated_at, deleted_at, completed_at) FROM stdin;
cart_01K3K1NNVVFJYH7606XT3AB4PM	reg_01K3JZWG37V3F73P9FS34RHM1S	cus_01K3K1GAWRWQ0NDF1ZBVQTHZ74	sc_01K3JXK91A0709VH2529PCXFX4	yuliia.for.sms@gmail.com	eur	caaddr_01K3K1RF3NCA8K6RFV9CKNNX12	caaddr_01K3K1RNT0YE0Q06Y8SQT19J08	{}	2025-08-26 11:19:35.551+00	2025-08-26 11:21:58.132+00	\N	2025-08-26 11:21:57.97+00
cart_01K3K3VXXS93DE43WSQ3JXHF5W	reg_01K3JZWG37V3F73P9FS34RHM1S	cus_01K3K1GAWRWQ0NDF1ZBVQTHZ74	sc_01K3JXK91A0709VH2529PCXFX4	yuliia.for.sms@gmail.com	eur	caaddr_01K3K3XJA096HZS6523S4TM1JA	caaddr_01K3K3XZ9PP60WW4Q0CTSAB49Y	{}	2025-08-26 11:57:57.574+00	2025-08-26 11:59:41.908+00	\N	2025-08-26 11:59:41.807+00
cart_01K3K53THVAMRM7XBKS2V4K8XE	reg_01K3JZWG37V3F73P9FS34RHM1S	cus_01K3K1GAWRWQ0NDF1ZBVQTHZ74	sc_01K3JXK91A0709VH2529PCXFX4	yuliia.for.sms@gmail.com	eur	caaddr_01K3K55PFGVNEBZEBX4KJ8E10J	caaddr_01K3K55YHZC5E44A7DHXR1HTDC	{}	2025-08-26 12:19:44.83+00	2025-08-26 12:21:28.013+00	\N	2025-08-26 12:21:27.889+00
cart_01K3K6KXAFXGTZAS4RY4M2Y4MS	reg_01K3JZWG37V3F73P9FS34RHM1S	cus_01K3K1GAWRWQ0NDF1ZBVQTHZ74	sc_01K3JXK91A0709VH2529PCXFX4	yuliia.for.sms@gmail.com	eur	caaddr_01K3K6R2KBZXKZWYXNSH7PQ298	caaddr_01K3K6R90PZT2NWNFFZAYYXQR2	{}	2025-08-26 12:46:00.528+00	2025-08-26 12:49:10.034+00	\N	2025-08-26 12:49:09.885+00
cart_01K3K6VRYM9NG51211HZN74054	reg_01K3JZWG37V3F73P9FS34RHM1S	cus_01K3K1GAWRWQ0NDF1ZBVQTHZ74	sc_01K3JXK91A0709VH2529PCXFX4	yuliia.for.sms@gmail.com	eur	\N	\N	{}	2025-08-26 12:50:18.197+00	2025-08-26 12:50:18.197+00	\N	\N
cart_01K3N4PV5JCPZMDCE6C3YJNYMT	reg_01K3JZWG37V3F73P9FS34RHM1S	cus_01K3K1GAWRWQ0NDF1ZBVQTHZ74	sc_01K3JXK91A0709VH2529PCXFX4	yuliia.for.sms@gmail.com	eur	caaddr_01K3N5Z2PFAFTAG7X3W1NB4RST	caaddr_01K3N5Z9C03JSQKZF4GW368QJN	{}	2025-08-27 06:51:08.34+00	2025-08-27 07:14:01.352+00	\N	2025-08-27 07:14:01.248+00
cart_01K3P0M5JJ0X08TPYPP914F2NR	reg_01K3JZWG37V3F73P9FS34RHM1S	cus_01K3K1GAWRWQ0NDF1ZBVQTHZ74	sc_01K3JXK91A0709VH2529PCXFX4	yuliia.for.sms@gmail.com	eur	caaddr_01K3P6QQ67SV046XCHRPSB0M0H	caaddr_01K3P6R7HXNFPZFP4XANBB1A9A	{}	2025-08-27 14:59:00.833+00	2025-08-27 16:47:06.43+00	\N	2025-08-27 16:47:06.348+00
cart_01K3P7E5J5YDWTKX8FTSDPMRB4	reg_01K3JZWG37V3F73P9FS34RHM1S	cus_01K3K1GAWRWQ0NDF1ZBVQTHZ74	sc_01K3JXK91A0709VH2529PCXFX4	yuliia.for.sms@gmail.com	eur	caaddr_01K3P840N9M5PD9C86CG11QX7G	caaddr_01K3P853MEGZGRWC48QMZ9MNZN	{}	2025-08-27 16:58:04.229+00	2025-08-27 17:13:51.765+00	\N	2025-08-27 17:13:51.565+00
cart_01K3PB67MZXQACVP0PMCZSNQQ9	reg_01K3JZWG37V3F73P9FS34RHM1S	cus_01K3K1GAWRWQ0NDF1ZBVQTHZ74	sc_01K3JXK91A0709VH2529PCXFX4	yuliia.for.sms@gmail.com	eur	caaddr_01K3PVQFQS389A6ZVJKAB0E6VQ	caaddr_01K3PVQNE7J0MEV43WHSVEJ5GA	{}	2025-08-27 18:03:38.528+00	2025-08-27 22:53:32.778+00	\N	2025-08-27 22:53:32.674+00
cart_01K3PXFRMG0J8C5E75RWBNA44R	reg_01K3JZWG37V3F73P9FS34RHM1S	cus_01K3K1GAWRWQ0NDF1ZBVQTHZ74	sc_01K3PMX8F7CAP5WVWEZY85A67W	yuliia.for.sms@gmail.com	eur	caaddr_01K3QSR59T448R9Q393DS0W8HY	caaddr_01K3QSRCXBSH61E14SDPEX4F9V	{}	2025-08-27 23:23:25.201+00	2025-08-28 11:24:53.916+00	\N	2025-08-28 11:24:53.801+00
cart_01K3RANZYAGWXMDH9Q0SVW263N	reg_01K3JZWG37V3F73P9FS34RHM1S	cus_01K3K1GAWRWQ0NDF1ZBVQTHZ74	sc_01K3PMX8F7CAP5WVWEZY85A67W	yuliia.for.sms@gmail.com	eur	caaddr_01K3RAS3CVQZETVP1FDVQVNKHM	caaddr_01K3RASGZ9JPV5AYS978S02KH5	{}	2025-08-28 12:33:15.227+00	2025-08-28 12:35:53.04+00	\N	2025-08-28 12:35:52.95+00
cart_01K469MYXP3N5C7HQYSXY9ZBMY	reg_01K3PSBQ648NC2JHPKNC9NZ9Q8	cus_01K469QSHB3M9JP8JHDFXBD9NY	sc_01K45M8PV28V92Q48QMENCQ4W6	test@gmail.com	usd	caaddr_01K46A4VFHW4VCMKV6P60GY484	caaddr_01K46A6H3FY2SFGQVXMZ60GWXH	{}	2025-09-02 22:44:34.88+00	2025-09-02 22:55:39.1+00	\N	2025-09-02 22:55:39.052+00
\.


--
-- Data for Name: cart_address; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.cart_address (id, customer_id, company, first_name, last_name, address_1, address_2, city, country_code, province, postal_code, phone, metadata, created_at, updated_at, deleted_at) FROM stdin;
caaddr_01K3K1RF3NCA8K6RFV9CKNNX12	\N		Yuliia	Pavlenko	Fabryczna, 10		Katowice	pl		40-611	888435842	\N	2025-08-26 11:21:06.934+00	2025-08-26 11:21:06.934+00	\N
caaddr_01K3K1RNT0YE0Q06Y8SQT19J08	\N		Yuliia	Pavlenko	Fabryczna, 10		Katowice	pl		40-611	888435842	\N	2025-08-26 11:21:13.793+00	2025-08-26 11:21:13.793+00	\N
caaddr_01K3K3XJA096HZS6523S4TM1JA	\N		Yuliia	Pavlenko	Fabryczna, 10		Katowice	pl		40-611	888435842	\N	2025-08-26 11:58:51.201+00	2025-08-26 11:58:51.201+00	\N
caaddr_01K3K3XZ9PP60WW4Q0CTSAB49Y	\N		Yuliia	Pavlenko	Fabryczna, 10		Katowice	pl		40-611	888435842	\N	2025-08-26 11:59:04.502+00	2025-08-26 11:59:04.502+00	\N
caaddr_01K3K55PFGVNEBZEBX4KJ8E10J	\N		Yuliia	Pavlenko	Fabryczna, 10		Katowice	pl		40-611	888435842	\N	2025-08-26 12:20:46.198+00	2025-08-26 12:20:46.198+00	\N
caaddr_01K3K55YHZC5E44A7DHXR1HTDC	\N		Yuliia	Pavlenko	Fabryczna, 10		Katowice	pl		40-611	888435842	\N	2025-08-26 12:20:54.464+00	2025-08-26 12:20:54.464+00	\N
caaddr_01K3K6R2KBZXKZWYXNSH7PQ298	\N		Yuliia	Pavlenko	Fabryczna, 10		Katowice	pl		40-611	888435842	\N	2025-08-26 12:48:17.004+00	2025-08-26 12:48:17.004+00	\N
caaddr_01K3K6R90PZT2NWNFFZAYYXQR2	\N		Yuliia	Pavlenko	Fabryczna, 10		Katowice	pl		40-611	888435842	\N	2025-08-26 12:48:23.575+00	2025-08-26 12:48:23.575+00	\N
caaddr_01K3N5Z2PFAFTAG7X3W1NB4RST	\N		Yuliia	Pavlenko	Fabryczna, 10		Katowice	pl		40-611	888435842	\N	2025-08-27 07:13:06.768+00	2025-08-27 07:13:06.769+00	\N
caaddr_01K3N5Z9C03JSQKZF4GW368QJN	\N		Yuliia	Pavlenko	Fabryczna, 10		Katowice	pl		40-611	888435842	\N	2025-08-27 07:13:13.601+00	2025-08-27 07:13:13.601+00	\N
caaddr_01K3P6QQ67SV046XCHRPSB0M0H	\N		Yuliia	Pavlenko	Fabryczna, 10		Katowice	pl		40-611	888435842	\N	2025-08-27 16:45:48.618+00	2025-08-27 16:45:48.618+00	\N
caaddr_01K3P6R7HXNFPZFP4XANBB1A9A	\N		Yuliia	Pavlenko	Fabryczna, 10		Katowice	pl		40-611	888435842	\N	2025-08-27 16:46:05.374+00	2025-08-27 16:46:05.374+00	\N
caaddr_01K3P840N9M5PD9C86CG11QX7G	\N		Yuliia	Pavlenko	Fabryczna, 10		Katowice	pl		40-611	888435842	\N	2025-08-27 17:10:00.106+00	2025-08-27 17:10:00.106+00	\N
caaddr_01K3P853MEGZGRWC48QMZ9MNZN	\N		Yuliia	Pavlenko	Fabryczna, 10		Katowice	pl		40-611	888435842	\N	2025-08-27 17:10:35.922+00	2025-08-27 17:10:35.922+00	\N
caaddr_01K3PVA8E8PRVTAX2B6ZN8CSW6	\N	\N	\N	\N	\N	\N	\N	us	\N	\N	\N	\N	2025-08-27 22:45:27.625+00	2025-08-27 22:45:27.625+00	\N
caaddr_01K3PVQFQS389A6ZVJKAB0E6VQ	\N		Yuliia	Pavlenko	Fabryczna, 10		Katowice	pl		40-611	888435842	\N	2025-08-27 22:52:41.083+00	2025-08-27 22:52:41.083+00	\N
caaddr_01K3PVQNE7J0MEV43WHSVEJ5GA	\N		Yuliia	Pavlenko	Fabryczna, 10		Katowice	pl		40-611	888435842	\N	2025-08-27 22:52:46.92+00	2025-08-27 22:52:46.92+00	\N
caaddr_01K3PXFRMF8W0V17B2JPYS1DNK	\N	\N	\N	\N	\N	\N	\N	us	\N	\N	\N	\N	2025-08-27 23:23:25.201+00	2025-08-27 23:23:25.201+00	\N
caaddr_01K3QSR59T448R9Q393DS0W8HY	\N		Yuliia	Pavlenko	Fabryczna, 10		Katowice	pl		40-611	888435842	\N	2025-08-28 07:37:20.443+00	2025-08-28 07:37:20.443+00	\N
caaddr_01K3QSRCXBSH61E14SDPEX4F9V	\N		Yuliia	Pavlenko	Fabryczna, 10		Katowice	pl		40-611	888435842	\N	2025-08-28 07:37:28.235+00	2025-08-28 07:37:28.235+00	\N
caaddr_01K3RAS3CVQZETVP1FDVQVNKHM	\N		Yuliia	Pavlenko	Fabryczna, 10		Katowice	pl		40-611	888435842	\N	2025-08-28 12:34:57.052+00	2025-08-28 12:34:57.052+00	\N
caaddr_01K3RASGZ9JPV5AYS978S02KH5	\N		Yuliia	Pavlenko	Fabryczna, 10		Katowice	pl		40-611	888435842	\N	2025-08-28 12:35:10.954+00	2025-08-28 12:35:10.954+00	\N
caaddr_01K469MYXNYD8F7JPS302M7MDF	\N	\N	\N	\N	\N	\N	\N	us	\N	\N	\N	\N	2025-09-02 22:44:34.877+00	2025-09-02 22:44:34.878+00	\N
caaddr_01K46A4VFHW4VCMKV6P60GY484	\N	test	test	test	test		test	us	test	12345	1234567890	\N	2025-09-02 22:53:15.635+00	2025-09-02 22:53:15.635+00	\N
caaddr_01K46A5264PNVXYG1XMPZMXA4D	\N	test	test	test	test		test	us	test	12345	1234567890	\N	2025-09-02 22:53:22.5+00	2025-09-02 22:53:22.5+00	\N
caaddr_01K46A6H3FY2SFGQVXMZ60GWXH	\N	test	test	test	test		test	us	test	12345	1234567890	\N	2025-09-02 22:54:10.544+00	2025-09-02 22:54:10.544+00	\N
\.


--
-- Data for Name: cart_cart_approval_approval; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.cart_cart_approval_approval (cart_id, approval_id, id, created_at, updated_at, deleted_at) FROM stdin;
\.


--
-- Data for Name: cart_cart_approval_approval_status; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.cart_cart_approval_approval_status (cart_id, approval_status_id, id, created_at, updated_at, deleted_at) FROM stdin;
\.


--
-- Data for Name: cart_line_item; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.cart_line_item (id, cart_id, title, subtitle, thumbnail, quantity, variant_id, product_id, product_title, product_description, product_subtitle, product_type, product_collection, product_handle, variant_sku, variant_barcode, variant_title, variant_option_values, requires_shipping, is_discountable, is_tax_inclusive, compare_at_unit_price, raw_compare_at_unit_price, unit_price, raw_unit_price, metadata, created_at, updated_at, deleted_at, product_type_id, is_custom_price, is_giftcard) FROM stdin;
cali_01K3K1NRN5CQXZX2QX0CFN33QS	cart_01K3K1NNVVFJYH7606XT3AB4PM	Gold from waw2	1000 / 5000	http://localhost:9000/static/1756206443175-istockphoto-119420106-612x612.jpg	2	variant_01K3K0ZBJCQJMWVPBB2QTC1CXY	prod_01K3K0ZAYA0A2F1SK0X6NFHV9Y	Gold from waw2	the popular one	newest	1000	gold collections 	gold-from-waw2	\N	\N	1000 / 5000	\N	t	t	t	\N	\N	10	{"value": "10", "precision": 20}	{}	2025-08-26 11:19:38.406+00	2025-08-26 11:19:46.812+00	\N	ptyp_01K3K010RX8RHKM77TM7GE15WA	f	f
cali_01K3K3W1HSPC4QENC7H6QYNX9D	cart_01K3K3VXXS93DE43WSQ3JXHF5W	Gold from waw2	1000 / 5000	http://localhost:9000/static/1756206443175-istockphoto-119420106-612x612.jpg	2	variant_01K3K0ZBJCQJMWVPBB2QTC1CXY	prod_01K3K0ZAYA0A2F1SK0X6NFHV9Y	Gold from waw2	the popular one	newest	1000	gold collections 	gold-from-waw2	\N	\N	1000 / 5000	\N	t	t	t	\N	\N	10	{"value": "10", "precision": 20}	{}	2025-08-26 11:58:01.273+00	2025-08-26 11:58:01.273+00	\N	ptyp_01K3K010RX8RHKM77TM7GE15WA	f	f
cali_01K3K53YDCY9BK4M525MSVW6TG	cart_01K3K53THVAMRM7XBKS2V4K8XE	gold spider	2000 / 4000	http://localhost:9000/static/1756210576191-spider-net-vector-background-260nw-154742033.webp	1	variant_01K3K4XFNBQ31FZT2HXP2NFMS1	prod_01K3K4XF173HMHH78RHCBTZKMB	gold spider		new spGold	1000	gold collections 	gold-spider	2000000	\N	2000 / 4000	\N	t	t	t	\N	\N	5	{"value": "5", "precision": 20}	{}	2025-08-26 12:19:48.781+00	2025-08-26 12:19:48.781+00	\N	ptyp_01K3K010RX8RHKM77TM7GE15WA	f	f
cali_01K3K54KG6A9GYWZW6CE6CYBKE	cart_01K3K53THVAMRM7XBKS2V4K8XE	Gold from waw2	1000 / 5000	http://localhost:9000/static/1756206443175-istockphoto-119420106-612x612.jpg	1	variant_01K3K0ZBJCQJMWVPBB2QTC1CXY	prod_01K3K0ZAYA0A2F1SK0X6NFHV9Y	Gold from waw2	the popular one	newest	1000	gold collections 	gold-from-waw2	\N	\N	1000 / 5000	\N	t	t	t	\N	\N	10	{"value": "10", "precision": 20}	{}	2025-08-26 12:20:10.375+00	2025-08-26 12:20:10.375+00	\N	ptyp_01K3K010RX8RHKM77TM7GE15WA	f	f
cali_01K3P7E864YH318QT5KM051HRQ	cart_01K3P7E5J5YDWTKX8FTSDPMRB4	Gold from waw2	1000 / 5000	http://localhost:9000/static/1756206443175-istockphoto-119420106-612x612.jpg	4	variant_01K3K0ZBJCQJMWVPBB2QTC1CXY	prod_01K3K0ZAYA0A2F1SK0X6NFHV9Y	Gold from waw2	the popular one	newest	1000	gold collections 	gold-from-waw2	\N	\N	1000 / 5000	\N	t	t	t	\N	\N	10	{"value": "10", "precision": 20}	{}	2025-08-27 16:58:06.918+00	2025-08-27 16:58:06.918+00	\N	ptyp_01K3K010RX8RHKM77TM7GE15WA	f	f
cali_01K3K6M052QNKYAC4CMTSEYTPV	cart_01K3K6KXAFXGTZAS4RY4M2Y4MS	gold spider	2000 / 4000	http://localhost:9000/static/1756210576191-spider-net-vector-background-260nw-154742033.webp	3	variant_01K3K4XFNBQ31FZT2HXP2NFMS1	prod_01K3K4XF173HMHH78RHCBTZKMB	gold spider		new spGold	1000	gold collections 	gold-spider	2000000	\N	2000 / 4000	\N	t	t	t	\N	\N	5	{"value": "5", "precision": 20}	{}	2025-08-26 12:46:03.427+00	2025-08-26 12:47:37.218+00	\N	ptyp_01K3K010RX8RHKM77TM7GE15WA	f	f
cali_01K3K6VTH0Q8D19A1E6SWCK9SD	cart_01K3K6VRYM9NG51211HZN74054	Gold from waw2	1000 / 5000	http://localhost:9000/static/1756206443175-istockphoto-119420106-612x612.jpg	1	variant_01K3K0ZBJCQJMWVPBB2QTC1CXY	prod_01K3K0ZAYA0A2F1SK0X6NFHV9Y	Gold from waw2	the popular one	newest	1000	gold collections 	gold-from-waw2	\N	\N	1000 / 5000	\N	t	t	t	\N	\N	10	{"value": "10", "precision": 20}	{}	2025-08-26 12:50:19.821+00	2025-08-26 12:56:25.882+00	2025-08-26 12:56:25.879+00	ptyp_01K3K010RX8RHKM77TM7GE15WA	f	f
cali_01K3N4QCTJ6B3Q7JW6ED9DDZTA	cart_01K3N4PV5JCPZMDCE6C3YJNYMT	gold spider	2000 / 4000	http://localhost:9000/static/1756210576191-spider-net-vector-background-260nw-154742033.webp	2	variant_01K3K4XFNBQ31FZT2HXP2NFMS1	prod_01K3K4XF173HMHH78RHCBTZKMB	gold spider		new spGold	1000	gold collections 	gold-spider	2000000	\N	2000 / 4000	\N	t	t	t	\N	\N	5	{"value": "5", "precision": 20}	{}	2025-08-27 06:51:26.419+00	2025-08-27 06:51:26.419+00	\N	ptyp_01K3K010RX8RHKM77TM7GE15WA	f	f
cali_01K3P13AZFRQJPTE0C0GM0M4PA	cart_01K3P0M5JJ0X08TPYPP914F2NR	Gold from waw2	1000 / 5000	http://localhost:9000/static/1756206443175-istockphoto-119420106-612x612.jpg	1	variant_01K3K0ZBJCQJMWVPBB2QTC1CXY	prod_01K3K0ZAYA0A2F1SK0X6NFHV9Y	Gold from waw2	the popular one	newest	1000	gold collections 	gold-from-waw2	\N	\N	1000 / 5000	\N	t	t	t	\N	\N	10	{"value": "10", "precision": 20}	{}	2025-08-27 15:07:17.872+00	2025-08-27 16:29:12.003+00	2025-08-27 16:29:12.001+00	ptyp_01K3K010RX8RHKM77TM7GE15WA	f	f
cali_01K3P0MCTZVSD83JMGMNA21XZW	cart_01K3P0M5JJ0X08TPYPP914F2NR	gold spider	2000 / 4000	http://localhost:9000/static/1756210576191-spider-net-vector-background-260nw-154742033.webp	1	variant_01K3K4XFNBQ31FZT2HXP2NFMS1	prod_01K3K4XF173HMHH78RHCBTZKMB	gold spider		new spGold	1000	gold collections 	gold-spider	2000000	\N	2000 / 4000	\N	t	t	t	\N	\N	5	{"value": "5", "precision": 20}	{}	2025-08-27 14:59:08.256+00	2025-08-27 16:39:12.696+00	2025-08-27 16:39:12.694+00	ptyp_01K3K010RX8RHKM77TM7GE15WA	f	f
cali_01K3P6CBP0R79GSQRPJT6VSBXX	cart_01K3P0M5JJ0X08TPYPP914F2NR	Gold from waw2	1000 / 5000	http://localhost:9000/static/1756206443175-istockphoto-119420106-612x612.jpg	1	variant_01K3K0ZBJCQJMWVPBB2QTC1CXY	prod_01K3K0ZAYA0A2F1SK0X6NFHV9Y	Gold from waw2	the popular one	newest	1000	gold collections 	gold-from-waw2	\N	\N	1000 / 5000	\N	t	t	t	\N	\N	10	{"value": "10", "precision": 20}	{}	2025-08-27 16:39:36.385+00	2025-08-27 16:39:36.385+00	\N	ptyp_01K3K010RX8RHKM77TM7GE15WA	f	f
cali_01K3PB6BH95W0685ERDD0EW9N9	cart_01K3PB67MZXQACVP0PMCZSNQQ9	Coins	1000 / 2000 / 3000	http://localhost:9000/static/1756317364165-Gemini_Generated_Image_5zk2kl5zk2kl5zk2.png	8	variant_01K3PARCVX5AEA02GB06T6ZHAF	prod_01K3PARC73MB6ZDP065N7GGT1P	Coins		Gold Coins	Coins 	gold collections 	coins	\N	\N	1000 / 2000 / 3000	\N	t	t	t	\N	\N	0.2	{"value": "0.2", "precision": 20}	{}	2025-08-27 18:03:42.506+00	2025-08-27 18:04:08.122+00	2025-08-27 18:04:08.119+00	ptyp_01K3PAEEAHS87YHQM7R8B8BRNR	f	f
cali_01K3PBZ63F3P0JPC9FXM0Q42GF	cart_01K3PB67MZXQACVP0PMCZSNQQ9	Coins	variant 4	http://localhost:9000/static/1756317364165-Gemini_Generated_Image_5zk2kl5zk2kl5zk2.png	1	variant_01K3PBK40YV24M0CS590Z5BHHR	prod_01K3PARC73MB6ZDP065N7GGT1P	Coins	Gold Coins for gaming	Gold Coins	Coins 	gold collections 	coins	444	\N	variant 4	\N	t	t	t	\N	\N	2	{"value": "2", "precision": 20}	{}	2025-08-27 18:17:16.145+00	2025-08-27 22:44:57.793+00	2025-08-27 22:44:57.731+00	ptyp_01K3PAEEAHS87YHQM7R8B8BRNR	f	f
cali_01K3PB7FT91HG2HMHP0G5C614E	cart_01K3PB67MZXQACVP0PMCZSNQQ9	Coins	1000 / 2000 / 3000	http://localhost:9000/static/1756317364165-Gemini_Generated_Image_5zk2kl5zk2kl5zk2.png	2	variant_01K3PARCVX5AEA02GB06T6ZHAF	prod_01K3PARC73MB6ZDP065N7GGT1P	Coins		Gold Coins	Coins 	gold collections 	coins	\N	\N	1000 / 2000 / 3000	\N	t	t	t	\N	\N	0.2	{"value": "0.2", "precision": 20}	{}	2025-08-27 18:04:19.658+00	2025-08-27 18:13:57.642+00	2025-08-27 18:13:57.641+00	ptyp_01K3PAEEAHS87YHQM7R8B8BRNR	f	f
cali_01K3PBZ63GSZAZD9HAA9B629P2	cart_01K3PB67MZXQACVP0PMCZSNQQ9	Coins	1000 / 2000 / 3000	http://localhost:9000/static/1756317364165-Gemini_Generated_Image_5zk2kl5zk2kl5zk2.png	1	variant_01K3PARCVX5AEA02GB06T6ZHAF	prod_01K3PARC73MB6ZDP065N7GGT1P	Coins	Gold Coins for gaming	Gold Coins	Coins 	gold collections 	coins	\N	\N	1000 / 2000 / 3000	\N	t	t	t	\N	\N	0.2	{"value": "0.2", "precision": 20}	{}	2025-08-27 18:17:16.145+00	2025-08-27 22:45:05.531+00	2025-08-27 22:45:05.53+00	ptyp_01K3PAEEAHS87YHQM7R8B8BRNR	f	f
cali_01K3QSHVNQFPX9AVH56AGAZHMC	cart_01K3PXFRMG0J8C5E75RWBNA44R	WAW2 Gold	1000 / Europe	\N	1	variant_01K3PQRR0YFXSX84JEQ60ZQQX0	prod_01K3PQRQSJWEKBNQS5TX66BY82	WAW2 Gold	Official in-game currency for World at War 2. Fast and secure delivery.		digital	World at War 2 Products	waw2-gold	WAW2-1000-EU	\N	1000 / Europe	\N	t	t	t	\N	\N	1	{"value": "1", "precision": 20}	{}	2025-08-28 07:33:53.991+00	2025-08-28 07:33:53.991+00	\N	ptyp_01K3PNP0CBNPR6AR4TXMA9QQPJ	f	f
cali_01K3QSHVP4KYM324KP7VNJENTM	cart_01K3PXFRMG0J8C5E75RWBNA44R	WAW2 Gold	5000 / Europe	\N	1	variant_01K3PQRR113SDAYKEJFC5WJHH0	prod_01K3PQRQSJWEKBNQS5TX66BY82	WAW2 Gold	Official in-game currency for World at War 2. Fast and secure delivery.		digital	World at War 2 Products	waw2-gold	WAW2-5000-EU	\N	5000 / Europe	\N	t	t	t	\N	\N	4.5	{"value": "4.5", "precision": 20}	{}	2025-08-28 07:33:53.991+00	2025-08-28 07:33:53.991+00	\N	ptyp_01K3PNP0CBNPR6AR4TXMA9QQPJ	f	f
cali_01K3QSHVP6C2CMH6X2ZPS4D767	cart_01K3PXFRMG0J8C5E75RWBNA44R	WAW2 Gold	5000 / US	\N	1	variant_01K3PQRR1J2FTV9G89551RJK9J	prod_01K3PQRQSJWEKBNQS5TX66BY82	WAW2 Gold	Official in-game currency for World at War 2. Fast and secure delivery.		digital	World at War 2 Products	waw2-gold	WAW2-5000-US	\N	5000 / US	\N	t	t	t	\N	\N	8	{"value": "8", "precision": 20}	{}	2025-08-28 07:33:53.992+00	2025-08-28 07:33:53.992+00	\N	ptyp_01K3PNP0CBNPR6AR4TXMA9QQPJ	f	f
cali_01K3RAP3GKRE30KSG344PDK5F4	cart_01K3RANZYAGWXMDH9Q0SVW263N	WAW2 Power-up Pack	Default variant	\N	2	variant_01K3R7V8304P78G3GJ234P2E35	prod_01K3R7V7GWZSGEEYH9BEV3JB94	WAW2 Power-up Pack	A set of essential bonuses to improve your gaming experience in WAW2.		digital	World at War 2 Products	waw2-power-up-pack	WAW2-PUP-01	\N	Default variant	\N	t	t	t	\N	\N	4	{"value": "4", "precision": 20}	{}	2025-08-28 12:33:18.868+00	2025-08-28 12:33:18.868+00	\N	ptyp_01K3PNP0CBNPR6AR4TXMA9QQPJ	f	f
cali_01K3RAPCBAYV0JHTDEH945RQA9	cart_01K3RANZYAGWXMDH9Q0SVW263N	WAW2 Gold	1000 / Europe	\N	1	variant_01K3PQRR0YFXSX84JEQ60ZQQX0	prod_01K3PQRQSJWEKBNQS5TX66BY82	WAW2 Gold	Official in-game currency for World at War 2. Fast and secure delivery.		digital	World at War 2 Products	waw2-gold	WAW2-1000-EU	\N	1000 / Europe	\N	t	t	t	\N	\N	1	{"value": "1", "precision": 20}	{}	2025-08-28 12:33:27.915+00	2025-08-28 12:33:27.915+00	\N	ptyp_01K3PNP0CBNPR6AR4TXMA9QQPJ	f	f
cali_01K46A300JTNAB0SXK4JTKW17H	cart_01K469MYXP3N5C7HQYSXY9ZBMY	WOW Retail	PC / US / Alliance	http://localhost:9000/static/1756821126717-Gemini_Generated_Image_74qxcs74qxcs74qx.png	10000	variant_01K45B65SXYJNF4Q8CXWF43RSQ	prod_01K45B60NB35W28N7FDKDVPCQW	WOW Retail			Gaming currencies	WoW	wow-retail	\N	\N	PC / US / Alliance	\N	t	t	t	\N	\N	0.05	{"value": "0.05", "precision": 20}	{}	2025-09-02 22:52:14.739+00	2025-09-02 22:52:39.388+00	\N	ptyp_01K45964852NXR1ZB5VZNYKMAK	f	f
\.


--
-- Data for Name: cart_line_item_adjustment; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.cart_line_item_adjustment (id, description, promotion_id, code, amount, raw_amount, provider_id, metadata, created_at, updated_at, deleted_at, item_id) FROM stdin;
\.


--
-- Data for Name: cart_line_item_tax_line; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.cart_line_item_tax_line (id, description, tax_rate_id, code, rate, provider_id, metadata, created_at, updated_at, deleted_at, item_id) FROM stdin;
\.


--
-- Data for Name: cart_payment_collection; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.cart_payment_collection (cart_id, payment_collection_id, id, created_at, updated_at, deleted_at) FROM stdin;
cart_01K3K1NNVVFJYH7606XT3AB4PM	pay_col_01K3K1SSD7RNEHQ60YWADD4Z8E	capaycol_01K3K1SSFJPBWXR16B5ZPTT5FV	2025-08-26 11:21:50.321549+00	2025-08-26 11:21:50.321549+00	\N
cart_01K3K3VXXS93DE43WSQ3JXHF5W	pay_col_01K3K3YXT2KMZ894WDHJ8NG0HZ	capaycol_01K3K3YXV6GJ3ZKN52F2VG4FNW	2025-08-26 11:59:35.781179+00	2025-08-26 11:59:35.781179+00	\N
cart_01K3K53THVAMRM7XBKS2V4K8XE	pay_col_01K3K56P8F4S65WN00MSCK6H9D	capaycol_01K3K56P9JE7XYQVAZ8JD2YD1J	2025-08-26 12:21:18.76935+00	2025-08-26 12:21:18.76935+00	\N
cart_01K3K6KXAFXGTZAS4RY4M2Y4MS	pay_col_01K3K6RWPN2FP485W3GD4CF9BD	capaycol_01K3K6RWQHYKJYJK8DNKWPHYMW	2025-08-26 12:48:43.758997+00	2025-08-26 12:48:43.758997+00	\N
cart_01K3N4PV5JCPZMDCE6C3YJNYMT	pay_col_01K3N60E657361R46RHSRFJ9MP	capaycol_01K3N60E7Q6HXAER9A53SABC0R	2025-08-27 07:13:51.349339+00	2025-08-27 07:13:51.349339+00	\N
cart_01K3P0M5JJ0X08TPYPP914F2NR	pay_col_01K3P6S325NYKSDNCTZE3WNDKQ	capaycol_01K3P6S33FVMA7RDCPP1CAYA6Q	2025-08-27 16:46:33.5827+00	2025-08-27 16:46:33.5827+00	\N
cart_01K3P7E5J5YDWTKX8FTSDPMRB4	pay_col_01K3P85WK1NSED4YJDMP775Q50	capaycol_01K3P85WKPEZSDWB5RNTZ9TNMB	2025-08-27 17:11:01.493534+00	2025-08-27 17:11:01.493534+00	\N
cart_01K3PB67MZXQACVP0PMCZSNQQ9	pay_col_01K3PVRV83FJ5STB79X958WH85	capaycol_01K3PVRV9FH6Y37XFPKM6WYFE2	2025-08-27 22:53:25.676139+00	2025-08-27 22:53:25.676139+00	\N
cart_01K3PXFRMG0J8C5E75RWBNA44R	pay_col_01K3QTQNPY5KGDZJ0HF2VF4W6R	capaycol_01K3QTQNR2KNM157TRKVBEE9WF	2025-08-28 07:54:33.090197+00	2025-08-28 07:54:33.090197+00	\N
cart_01K3RANZYAGWXMDH9Q0SVW263N	pay_col_01K3RATHH3A1YBZWWT9SFMCHVP	capaycol_01K3RATHJHDA34072HQXZZVERX	2025-08-28 12:35:44.337281+00	2025-08-28 12:35:44.337281+00	\N
cart_01K469MYXP3N5C7HQYSXY9ZBMY	pay_col_01K46A7HVP7A53RDGYDKKSQQ6Q	capaycol_01K46A7HW7ZRFAWQKZ5NB5RTYY	2025-09-02 22:54:44.103114+00	2025-09-02 22:54:44.103114+00	\N
\.


--
-- Data for Name: cart_promotion; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.cart_promotion (cart_id, promotion_id, id, created_at, updated_at, deleted_at) FROM stdin;
\.


--
-- Data for Name: cart_shipping_method; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.cart_shipping_method (id, cart_id, name, description, amount, raw_amount, is_tax_inclusive, shipping_option_id, data, metadata, created_at, updated_at, deleted_at) FROM stdin;
casm_01K3K1RXX09TPYN9FY62E5N79Z	cart_01K3K1NNVVFJYH7606XT3AB4PM	Europe 	\N	10	{"value": "10", "precision": 20}	t	so_01K3K0GAE53B8WTBZ373KG20K4	{}	\N	2025-08-26 11:21:22.081+00	2025-08-26 11:21:22.081+00	\N
casm_01K3K3Y7CCW7ZQ6QR1MY9CXYAZ	cart_01K3K3VXXS93DE43WSQ3JXHF5W	Europe 	\N	10	{"value": "10", "precision": 20}	t	so_01K3K0J8XND6KKYMEJ6C6M2X8C	{}	\N	2025-08-26 11:59:12.78+00	2025-08-26 11:59:12.78+00	\N
casm_01K3K566VQ3VX6WTCYYXP60NDJ	cart_01K3K53THVAMRM7XBKS2V4K8XE	Europe 	\N	10	{"value": "10", "precision": 20}	t	so_01K3K0J8XND6KKYMEJ6C6M2X8C	{}	\N	2025-08-26 12:21:02.974+00	2025-08-26 12:21:02.974+00	\N
casm_01K3K6RFFW3AMYRMBK2RQPRFWY	cart_01K3K6KXAFXGTZAS4RY4M2Y4MS	First	\N	1	{"value": "1", "precision": 20}	t	so_01K3K5PSNBHEQ2Z73JPSF6KYFK	{}	\N	2025-08-26 12:48:30.205+00	2025-08-26 12:48:30.205+00	\N
casm_01K3N5ZGXDA92NGTNZH7N9ER6R	cart_01K3N4PV5JCPZMDCE6C3YJNYMT	First	\N	1	{"value": "1", "precision": 20}	t	so_01K3K5PSNBHEQ2Z73JPSF6KYFK	{}	\N	2025-08-27 07:13:21.326+00	2025-08-27 07:13:21.326+00	\N
casm_01K3P6RF4CE9FAV8K6XBPQT3N5	cart_01K3P0M5JJ0X08TPYPP914F2NR	First	\N	1	{"value": "1", "precision": 20}	t	so_01K3K5PSNBHEQ2Z73JPSF6KYFK	{}	\N	2025-08-27 16:46:13.133+00	2025-08-27 16:46:13.133+00	\N
casm_01K3P85A483WHXFZ4T2S0Z76XJ	cart_01K3P7E5J5YDWTKX8FTSDPMRB4	First	\N	1	{"value": "1", "precision": 20}	t	so_01K3K5PSNBHEQ2Z73JPSF6KYFK	{}	\N	2025-08-27 17:10:42.569+00	2025-08-27 17:10:42.569+00	\N
casm_01K3PVQX16ZP6BXB4VE3Z2FNYF	cart_01K3PB67MZXQACVP0PMCZSNQQ9	Mail	\N	1	{"value": "1", "precision": 20}	t	so_01K3PAD9DT4A3Q7YZKHE4VKX0A	{}	\N	2025-08-27 22:52:54.705+00	2025-08-27 22:52:54.705+00	\N
casm_01K3QTQ0M2HHSGDJ60RKVCG23N	cart_01K3PXFRMG0J8C5E75RWBNA44R	 Instant Delivery	\N	0	{"value": "0", "precision": 20}	t	so_01K3QSZRVZ78AQC2KZRCS6GFBR	{}	\N	2025-08-28 07:54:11.458+00	2025-08-28 07:54:11.458+00	\N
casm_01K3RASXHATBSJTBF2Y8XFJFXN	cart_01K3RANZYAGWXMDH9Q0SVW263N	 Instant Delivery	\N	0	{"value": "0", "precision": 20}	t	so_01K3QSZRVZ78AQC2KZRCS6GFBR	{}	\N	2025-08-28 12:35:23.823+00	2025-08-28 12:35:23.824+00	\N
casm_01K46A6MBK1KH7NJVXPWY5R77J	cart_01K469MYXP3N5C7HQYSXY9ZBMY	 Instant Delivery	\N	0	{"value": "0", "precision": 20}	t	so_01K3QSZRVZ78AQC2KZRCS6GFBR	{}	\N	2025-09-02 22:54:13.876+00	2025-09-02 22:54:13.876+00	\N
\.


--
-- Data for Name: cart_shipping_method_adjustment; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.cart_shipping_method_adjustment (id, description, promotion_id, code, amount, raw_amount, provider_id, metadata, created_at, updated_at, deleted_at, shipping_method_id) FROM stdin;
\.


--
-- Data for Name: cart_shipping_method_tax_line; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.cart_shipping_method_tax_line (id, description, tax_rate_id, code, rate, provider_id, metadata, created_at, updated_at, deleted_at, shipping_method_id) FROM stdin;
\.


--
-- Data for Name: company; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.company (id, name, phone, email, address, city, state, zip, country, logo_url, currency_code, spending_limit_reset_frequency, created_at, updated_at, deleted_at) FROM stdin;
comp_01K469R3N5HVDWTANYW1E2AH8M	test	\N	test@gmail.com	test	test	test	12345	Germany	\N	eur	monthly	2025-09-02 22:46:18.023+00	2025-09-02 22:46:18.023+00	\N
\.


--
-- Data for Name: company_company_approval_approval_settings; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.company_company_approval_approval_settings (company_id, approval_settings_id, id, created_at, updated_at, deleted_at) FROM stdin;
comp_01K469R3N5HVDWTANYW1E2AH8M	apprset_01K469R3Q1ZJA6RK7YE50RCMTR	link_01K469R3R7TV5THM7R406JDC4K	2025-09-02 22:46:18.117+00	2025-09-02 22:46:18.117+00	\N
\.


--
-- Data for Name: company_company_cart_cart; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.company_company_cart_cart (company_id, cart_id, id, created_at, updated_at, deleted_at) FROM stdin;
\.


--
-- Data for Name: company_company_customer_customer_group; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.company_company_customer_customer_group (company_id, customer_group_id, id, created_at, updated_at, deleted_at) FROM stdin;
\.


--
-- Data for Name: company_employee_customer_customer; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.company_employee_customer_customer (employee_id, customer_id, id, created_at, updated_at, deleted_at) FROM stdin;
emp_01K469R3YTYT8WVQ0CTJZ99MFC	cus_01K469QSHB3M9JP8JHDFXBD9NY	link_01K469R420SKNTT0H5RX6E48P3	2025-09-02 22:46:18.431755+00	2025-09-02 22:46:18.431755+00	\N
\.


--
-- Data for Name: credit_line; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.credit_line (id, cart_id, reference, reference_id, amount, raw_amount, metadata, created_at, updated_at, deleted_at) FROM stdin;
\.


--
-- Data for Name: currency; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.currency (code, symbol, symbol_native, decimal_digits, rounding, raw_rounding, name, created_at, updated_at, deleted_at) FROM stdin;
usd	$	$	2	0	{"value": "0", "precision": 20}	US Dollar	2025-08-26 09:56:10.551+00	2025-08-26 09:56:10.551+00	\N
cad	CA$	$	2	0	{"value": "0", "precision": 20}	Canadian Dollar	2025-08-26 09:56:10.553+00	2025-08-26 09:56:10.553+00	\N
eur	€	€	2	0	{"value": "0", "precision": 20}	Euro	2025-08-26 09:56:10.553+00	2025-08-26 09:56:10.553+00	\N
aed	AED	د.إ.‏	2	0	{"value": "0", "precision": 20}	United Arab Emirates Dirham	2025-08-26 09:56:10.553+00	2025-08-26 09:56:10.553+00	\N
afn	Af	؋	0	0	{"value": "0", "precision": 20}	Afghan Afghani	2025-08-26 09:56:10.553+00	2025-08-26 09:56:10.553+00	\N
all	ALL	Lek	0	0	{"value": "0", "precision": 20}	Albanian Lek	2025-08-26 09:56:10.553+00	2025-08-26 09:56:10.553+00	\N
amd	AMD	դր.	0	0	{"value": "0", "precision": 20}	Armenian Dram	2025-08-26 09:56:10.553+00	2025-08-26 09:56:10.553+00	\N
ars	AR$	$	2	0	{"value": "0", "precision": 20}	Argentine Peso	2025-08-26 09:56:10.553+00	2025-08-26 09:56:10.553+00	\N
aud	AU$	$	2	0	{"value": "0", "precision": 20}	Australian Dollar	2025-08-26 09:56:10.553+00	2025-08-26 09:56:10.553+00	\N
azn	man.	ман.	2	0	{"value": "0", "precision": 20}	Azerbaijani Manat	2025-08-26 09:56:10.553+00	2025-08-26 09:56:10.553+00	\N
bam	KM	KM	2	0	{"value": "0", "precision": 20}	Bosnia-Herzegovina Convertible Mark	2025-08-26 09:56:10.554+00	2025-08-26 09:56:10.554+00	\N
bdt	Tk	৳	2	0	{"value": "0", "precision": 20}	Bangladeshi Taka	2025-08-26 09:56:10.554+00	2025-08-26 09:56:10.554+00	\N
bgn	BGN	лв.	2	0	{"value": "0", "precision": 20}	Bulgarian Lev	2025-08-26 09:56:10.554+00	2025-08-26 09:56:10.554+00	\N
bhd	BD	د.ب.‏	3	0	{"value": "0", "precision": 20}	Bahraini Dinar	2025-08-26 09:56:10.554+00	2025-08-26 09:56:10.554+00	\N
bif	FBu	FBu	0	0	{"value": "0", "precision": 20}	Burundian Franc	2025-08-26 09:56:10.554+00	2025-08-26 09:56:10.554+00	\N
bnd	BN$	$	2	0	{"value": "0", "precision": 20}	Brunei Dollar	2025-08-26 09:56:10.554+00	2025-08-26 09:56:10.554+00	\N
bob	Bs	Bs	2	0	{"value": "0", "precision": 20}	Bolivian Boliviano	2025-08-26 09:56:10.554+00	2025-08-26 09:56:10.554+00	\N
brl	R$	R$	2	0	{"value": "0", "precision": 20}	Brazilian Real	2025-08-26 09:56:10.554+00	2025-08-26 09:56:10.554+00	\N
bwp	BWP	P	2	0	{"value": "0", "precision": 20}	Botswanan Pula	2025-08-26 09:56:10.555+00	2025-08-26 09:56:10.555+00	\N
byn	Br	руб.	2	0	{"value": "0", "precision": 20}	Belarusian Ruble	2025-08-26 09:56:10.555+00	2025-08-26 09:56:10.555+00	\N
bzd	BZ$	$	2	0	{"value": "0", "precision": 20}	Belize Dollar	2025-08-26 09:56:10.555+00	2025-08-26 09:56:10.555+00	\N
cdf	CDF	FrCD	2	0	{"value": "0", "precision": 20}	Congolese Franc	2025-08-26 09:56:10.555+00	2025-08-26 09:56:10.555+00	\N
chf	CHF	CHF	2	0.05	{"value": "0.05", "precision": 20}	Swiss Franc	2025-08-26 09:56:10.555+00	2025-08-26 09:56:10.555+00	\N
clp	CL$	$	0	0	{"value": "0", "precision": 20}	Chilean Peso	2025-08-26 09:56:10.555+00	2025-08-26 09:56:10.555+00	\N
cny	CN¥	CN¥	2	0	{"value": "0", "precision": 20}	Chinese Yuan	2025-08-26 09:56:10.555+00	2025-08-26 09:56:10.555+00	\N
cop	CO$	$	0	0	{"value": "0", "precision": 20}	Colombian Peso	2025-08-26 09:56:10.555+00	2025-08-26 09:56:10.555+00	\N
crc	₡	₡	0	0	{"value": "0", "precision": 20}	Costa Rican Colón	2025-08-26 09:56:10.555+00	2025-08-26 09:56:10.555+00	\N
cve	CV$	CV$	2	0	{"value": "0", "precision": 20}	Cape Verdean Escudo	2025-08-26 09:56:10.555+00	2025-08-26 09:56:10.555+00	\N
czk	Kč	Kč	2	0	{"value": "0", "precision": 20}	Czech Republic Koruna	2025-08-26 09:56:10.555+00	2025-08-26 09:56:10.555+00	\N
djf	Fdj	Fdj	0	0	{"value": "0", "precision": 20}	Djiboutian Franc	2025-08-26 09:56:10.555+00	2025-08-26 09:56:10.555+00	\N
dkk	Dkr	kr	2	0	{"value": "0", "precision": 20}	Danish Krone	2025-08-26 09:56:10.555+00	2025-08-26 09:56:10.555+00	\N
dop	RD$	RD$	2	0	{"value": "0", "precision": 20}	Dominican Peso	2025-08-26 09:56:10.556+00	2025-08-26 09:56:10.556+00	\N
dzd	DA	د.ج.‏	2	0	{"value": "0", "precision": 20}	Algerian Dinar	2025-08-26 09:56:10.556+00	2025-08-26 09:56:10.556+00	\N
eek	Ekr	kr	2	0	{"value": "0", "precision": 20}	Estonian Kroon	2025-08-26 09:56:10.556+00	2025-08-26 09:56:10.556+00	\N
egp	EGP	ج.م.‏	2	0	{"value": "0", "precision": 20}	Egyptian Pound	2025-08-26 09:56:10.556+00	2025-08-26 09:56:10.556+00	\N
ern	Nfk	Nfk	2	0	{"value": "0", "precision": 20}	Eritrean Nakfa	2025-08-26 09:56:10.556+00	2025-08-26 09:56:10.556+00	\N
etb	Br	Br	2	0	{"value": "0", "precision": 20}	Ethiopian Birr	2025-08-26 09:56:10.556+00	2025-08-26 09:56:10.556+00	\N
gbp	£	£	2	0	{"value": "0", "precision": 20}	British Pound Sterling	2025-08-26 09:56:10.556+00	2025-08-26 09:56:10.556+00	\N
gel	GEL	GEL	2	0	{"value": "0", "precision": 20}	Georgian Lari	2025-08-26 09:56:10.556+00	2025-08-26 09:56:10.556+00	\N
ghs	GH₵	GH₵	2	0	{"value": "0", "precision": 20}	Ghanaian Cedi	2025-08-26 09:56:10.556+00	2025-08-26 09:56:10.556+00	\N
gnf	FG	FG	0	0	{"value": "0", "precision": 20}	Guinean Franc	2025-08-26 09:56:10.556+00	2025-08-26 09:56:10.556+00	\N
gtq	GTQ	Q	2	0	{"value": "0", "precision": 20}	Guatemalan Quetzal	2025-08-26 09:56:10.556+00	2025-08-26 09:56:10.556+00	\N
hkd	HK$	$	2	0	{"value": "0", "precision": 20}	Hong Kong Dollar	2025-08-26 09:56:10.556+00	2025-08-26 09:56:10.556+00	\N
hnl	HNL	L	2	0	{"value": "0", "precision": 20}	Honduran Lempira	2025-08-26 09:56:10.557+00	2025-08-26 09:56:10.557+00	\N
hrk	kn	kn	2	0	{"value": "0", "precision": 20}	Croatian Kuna	2025-08-26 09:56:10.557+00	2025-08-26 09:56:10.557+00	\N
huf	Ft	Ft	0	0	{"value": "0", "precision": 20}	Hungarian Forint	2025-08-26 09:56:10.557+00	2025-08-26 09:56:10.557+00	\N
idr	Rp	Rp	0	0	{"value": "0", "precision": 20}	Indonesian Rupiah	2025-08-26 09:56:10.557+00	2025-08-26 09:56:10.557+00	\N
ils	₪	₪	2	0	{"value": "0", "precision": 20}	Israeli New Sheqel	2025-08-26 09:56:10.557+00	2025-08-26 09:56:10.557+00	\N
inr	Rs	₹	2	0	{"value": "0", "precision": 20}	Indian Rupee	2025-08-26 09:56:10.557+00	2025-08-26 09:56:10.557+00	\N
iqd	IQD	د.ع.‏	0	0	{"value": "0", "precision": 20}	Iraqi Dinar	2025-08-26 09:56:10.557+00	2025-08-26 09:56:10.557+00	\N
irr	IRR	﷼	0	0	{"value": "0", "precision": 20}	Iranian Rial	2025-08-26 09:56:10.557+00	2025-08-26 09:56:10.557+00	\N
isk	Ikr	kr	0	0	{"value": "0", "precision": 20}	Icelandic Króna	2025-08-26 09:56:10.557+00	2025-08-26 09:56:10.557+00	\N
jmd	J$	$	2	0	{"value": "0", "precision": 20}	Jamaican Dollar	2025-08-26 09:56:10.557+00	2025-08-26 09:56:10.557+00	\N
jod	JD	د.أ.‏	3	0	{"value": "0", "precision": 20}	Jordanian Dinar	2025-08-26 09:56:10.557+00	2025-08-26 09:56:10.557+00	\N
jpy	¥	￥	0	0	{"value": "0", "precision": 20}	Japanese Yen	2025-08-26 09:56:10.557+00	2025-08-26 09:56:10.557+00	\N
kes	Ksh	Ksh	2	0	{"value": "0", "precision": 20}	Kenyan Shilling	2025-08-26 09:56:10.557+00	2025-08-26 09:56:10.557+00	\N
khr	KHR	៛	2	0	{"value": "0", "precision": 20}	Cambodian Riel	2025-08-26 09:56:10.558+00	2025-08-26 09:56:10.558+00	\N
kmf	CF	FC	0	0	{"value": "0", "precision": 20}	Comorian Franc	2025-08-26 09:56:10.558+00	2025-08-26 09:56:10.558+00	\N
krw	₩	₩	0	0	{"value": "0", "precision": 20}	South Korean Won	2025-08-26 09:56:10.558+00	2025-08-26 09:56:10.558+00	\N
kwd	KD	د.ك.‏	3	0	{"value": "0", "precision": 20}	Kuwaiti Dinar	2025-08-26 09:56:10.558+00	2025-08-26 09:56:10.558+00	\N
kzt	KZT	тңг.	2	0	{"value": "0", "precision": 20}	Kazakhstani Tenge	2025-08-26 09:56:10.558+00	2025-08-26 09:56:10.558+00	\N
lbp	LB£	ل.ل.‏	0	0	{"value": "0", "precision": 20}	Lebanese Pound	2025-08-26 09:56:10.558+00	2025-08-26 09:56:10.558+00	\N
lkr	SLRs	SL Re	2	0	{"value": "0", "precision": 20}	Sri Lankan Rupee	2025-08-26 09:56:10.558+00	2025-08-26 09:56:10.558+00	\N
ltl	Lt	Lt	2	0	{"value": "0", "precision": 20}	Lithuanian Litas	2025-08-26 09:56:10.558+00	2025-08-26 09:56:10.558+00	\N
lvl	Ls	Ls	2	0	{"value": "0", "precision": 20}	Latvian Lats	2025-08-26 09:56:10.558+00	2025-08-26 09:56:10.558+00	\N
lyd	LD	د.ل.‏	3	0	{"value": "0", "precision": 20}	Libyan Dinar	2025-08-26 09:56:10.558+00	2025-08-26 09:56:10.558+00	\N
mad	MAD	د.م.‏	2	0	{"value": "0", "precision": 20}	Moroccan Dirham	2025-08-26 09:56:10.558+00	2025-08-26 09:56:10.558+00	\N
mdl	MDL	MDL	2	0	{"value": "0", "precision": 20}	Moldovan Leu	2025-08-26 09:56:10.559+00	2025-08-26 09:56:10.559+00	\N
mga	MGA	MGA	0	0	{"value": "0", "precision": 20}	Malagasy Ariary	2025-08-26 09:56:10.559+00	2025-08-26 09:56:10.559+00	\N
mkd	MKD	MKD	2	0	{"value": "0", "precision": 20}	Macedonian Denar	2025-08-26 09:56:10.559+00	2025-08-26 09:56:10.559+00	\N
mmk	MMK	K	0	0	{"value": "0", "precision": 20}	Myanma Kyat	2025-08-26 09:56:10.559+00	2025-08-26 09:56:10.559+00	\N
mnt	MNT	₮	0	0	{"value": "0", "precision": 20}	Mongolian Tugrig	2025-08-26 09:56:10.559+00	2025-08-26 09:56:10.559+00	\N
mop	MOP$	MOP$	2	0	{"value": "0", "precision": 20}	Macanese Pataca	2025-08-26 09:56:10.559+00	2025-08-26 09:56:10.559+00	\N
mur	MURs	MURs	0	0	{"value": "0", "precision": 20}	Mauritian Rupee	2025-08-26 09:56:10.559+00	2025-08-26 09:56:10.559+00	\N
mxn	MX$	$	2	0	{"value": "0", "precision": 20}	Mexican Peso	2025-08-26 09:56:10.559+00	2025-08-26 09:56:10.559+00	\N
myr	RM	RM	2	0	{"value": "0", "precision": 20}	Malaysian Ringgit	2025-08-26 09:56:10.559+00	2025-08-26 09:56:10.559+00	\N
mzn	MTn	MTn	2	0	{"value": "0", "precision": 20}	Mozambican Metical	2025-08-26 09:56:10.559+00	2025-08-26 09:56:10.559+00	\N
nad	N$	N$	2	0	{"value": "0", "precision": 20}	Namibian Dollar	2025-08-26 09:56:10.559+00	2025-08-26 09:56:10.559+00	\N
ngn	₦	₦	2	0	{"value": "0", "precision": 20}	Nigerian Naira	2025-08-26 09:56:10.559+00	2025-08-26 09:56:10.559+00	\N
nio	C$	C$	2	0	{"value": "0", "precision": 20}	Nicaraguan Córdoba	2025-08-26 09:56:10.559+00	2025-08-26 09:56:10.559+00	\N
nok	Nkr	kr	2	0	{"value": "0", "precision": 20}	Norwegian Krone	2025-08-26 09:56:10.559+00	2025-08-26 09:56:10.559+00	\N
npr	NPRs	नेरू	2	0	{"value": "0", "precision": 20}	Nepalese Rupee	2025-08-26 09:56:10.56+00	2025-08-26 09:56:10.56+00	\N
nzd	NZ$	$	2	0	{"value": "0", "precision": 20}	New Zealand Dollar	2025-08-26 09:56:10.56+00	2025-08-26 09:56:10.56+00	\N
omr	OMR	ر.ع.‏	3	0	{"value": "0", "precision": 20}	Omani Rial	2025-08-26 09:56:10.56+00	2025-08-26 09:56:10.56+00	\N
pab	B/.	B/.	2	0	{"value": "0", "precision": 20}	Panamanian Balboa	2025-08-26 09:56:10.56+00	2025-08-26 09:56:10.56+00	\N
pen	S/.	S/.	2	0	{"value": "0", "precision": 20}	Peruvian Nuevo Sol	2025-08-26 09:56:10.56+00	2025-08-26 09:56:10.56+00	\N
php	₱	₱	2	0	{"value": "0", "precision": 20}	Philippine Peso	2025-08-26 09:56:10.56+00	2025-08-26 09:56:10.56+00	\N
pkr	PKRs	₨	0	0	{"value": "0", "precision": 20}	Pakistani Rupee	2025-08-26 09:56:10.56+00	2025-08-26 09:56:10.56+00	\N
pln	zł	zł	2	0	{"value": "0", "precision": 20}	Polish Zloty	2025-08-26 09:56:10.56+00	2025-08-26 09:56:10.56+00	\N
pyg	₲	₲	0	0	{"value": "0", "precision": 20}	Paraguayan Guarani	2025-08-26 09:56:10.56+00	2025-08-26 09:56:10.56+00	\N
qar	QR	ر.ق.‏	2	0	{"value": "0", "precision": 20}	Qatari Rial	2025-08-26 09:56:10.56+00	2025-08-26 09:56:10.56+00	\N
ron	RON	RON	2	0	{"value": "0", "precision": 20}	Romanian Leu	2025-08-26 09:56:10.56+00	2025-08-26 09:56:10.56+00	\N
rsd	din.	дин.	0	0	{"value": "0", "precision": 20}	Serbian Dinar	2025-08-26 09:56:10.56+00	2025-08-26 09:56:10.56+00	\N
rub	RUB	₽.	2	0	{"value": "0", "precision": 20}	Russian Ruble	2025-08-26 09:56:10.56+00	2025-08-26 09:56:10.56+00	\N
rwf	RWF	FR	0	0	{"value": "0", "precision": 20}	Rwandan Franc	2025-08-26 09:56:10.56+00	2025-08-26 09:56:10.56+00	\N
sar	SR	ر.س.‏	2	0	{"value": "0", "precision": 20}	Saudi Riyal	2025-08-26 09:56:10.561+00	2025-08-26 09:56:10.561+00	\N
sdg	SDG	SDG	2	0	{"value": "0", "precision": 20}	Sudanese Pound	2025-08-26 09:56:10.561+00	2025-08-26 09:56:10.561+00	\N
sek	Skr	kr	2	0	{"value": "0", "precision": 20}	Swedish Krona	2025-08-26 09:56:10.561+00	2025-08-26 09:56:10.561+00	\N
sgd	S$	$	2	0	{"value": "0", "precision": 20}	Singapore Dollar	2025-08-26 09:56:10.561+00	2025-08-26 09:56:10.561+00	\N
sos	Ssh	Ssh	0	0	{"value": "0", "precision": 20}	Somali Shilling	2025-08-26 09:56:10.561+00	2025-08-26 09:56:10.561+00	\N
syp	SY£	ل.س.‏	0	0	{"value": "0", "precision": 20}	Syrian Pound	2025-08-26 09:56:10.561+00	2025-08-26 09:56:10.561+00	\N
thb	฿	฿	2	0	{"value": "0", "precision": 20}	Thai Baht	2025-08-26 09:56:10.561+00	2025-08-26 09:56:10.561+00	\N
tnd	DT	د.ت.‏	3	0	{"value": "0", "precision": 20}	Tunisian Dinar	2025-08-26 09:56:10.561+00	2025-08-26 09:56:10.561+00	\N
top	T$	T$	2	0	{"value": "0", "precision": 20}	Tongan Paʻanga	2025-08-26 09:56:10.561+00	2025-08-26 09:56:10.561+00	\N
try	₺	₺	2	0	{"value": "0", "precision": 20}	Turkish Lira	2025-08-26 09:56:10.561+00	2025-08-26 09:56:10.561+00	\N
ttd	TT$	$	2	0	{"value": "0", "precision": 20}	Trinidad and Tobago Dollar	2025-08-26 09:56:10.561+00	2025-08-26 09:56:10.561+00	\N
twd	NT$	NT$	2	0	{"value": "0", "precision": 20}	New Taiwan Dollar	2025-08-26 09:56:10.561+00	2025-08-26 09:56:10.561+00	\N
tzs	TSh	TSh	0	0	{"value": "0", "precision": 20}	Tanzanian Shilling	2025-08-26 09:56:10.561+00	2025-08-26 09:56:10.561+00	\N
uah	₴	₴	2	0	{"value": "0", "precision": 20}	Ukrainian Hryvnia	2025-08-26 09:56:10.562+00	2025-08-26 09:56:10.562+00	\N
ugx	USh	USh	0	0	{"value": "0", "precision": 20}	Ugandan Shilling	2025-08-26 09:56:10.562+00	2025-08-26 09:56:10.562+00	\N
uyu	$U	$	2	0	{"value": "0", "precision": 20}	Uruguayan Peso	2025-08-26 09:56:10.562+00	2025-08-26 09:56:10.562+00	\N
uzs	UZS	UZS	0	0	{"value": "0", "precision": 20}	Uzbekistan Som	2025-08-26 09:56:10.562+00	2025-08-26 09:56:10.562+00	\N
vef	Bs.F.	Bs.F.	2	0	{"value": "0", "precision": 20}	Venezuelan Bolívar	2025-08-26 09:56:10.562+00	2025-08-26 09:56:10.562+00	\N
vnd	₫	₫	0	0	{"value": "0", "precision": 20}	Vietnamese Dong	2025-08-26 09:56:10.562+00	2025-08-26 09:56:10.562+00	\N
xaf	FCFA	FCFA	0	0	{"value": "0", "precision": 20}	CFA Franc BEAC	2025-08-26 09:56:10.562+00	2025-08-26 09:56:10.562+00	\N
xof	CFA	CFA	0	0	{"value": "0", "precision": 20}	CFA Franc BCEAO	2025-08-26 09:56:10.562+00	2025-08-26 09:56:10.562+00	\N
yer	YR	ر.ي.‏	0	0	{"value": "0", "precision": 20}	Yemeni Rial	2025-08-26 09:56:10.562+00	2025-08-26 09:56:10.562+00	\N
zar	R	R	2	0	{"value": "0", "precision": 20}	South African Rand	2025-08-26 09:56:10.562+00	2025-08-26 09:56:10.562+00	\N
zmk	ZK	ZK	0	0	{"value": "0", "precision": 20}	Zambian Kwacha	2025-08-26 09:56:10.562+00	2025-08-26 09:56:10.562+00	\N
zwl	ZWL$	ZWL$	0	0	{"value": "0", "precision": 20}	Zimbabwean Dollar	2025-08-26 09:56:10.562+00	2025-08-26 09:56:10.562+00	\N
\.


--
-- Data for Name: customer; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.customer (id, company_name, first_name, last_name, email, phone, has_account, metadata, created_at, updated_at, deleted_at, created_by) FROM stdin;
cus_01K3K1GAWRWQ0NDF1ZBVQTHZ74		Yuliia	Pavlenko	yuliia.for.sms@gmail.com	888435842	t	\N	2025-08-26 11:16:40.474+00	2025-08-26 11:18:35.344+00	\N	\N
cus_01K469QSHB3M9JP8JHDFXBD9NY	test	test	tset	test@gmail.com	\N	t	\N	2025-09-02 22:46:07.661+00	2025-09-02 22:46:07.661+00	\N	\N
\.


--
-- Data for Name: customer_account_holder; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.customer_account_holder (customer_id, account_holder_id, id, created_at, updated_at, deleted_at) FROM stdin;
\.


--
-- Data for Name: customer_address; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.customer_address (id, customer_id, address_name, is_default_shipping, is_default_billing, company, first_name, last_name, address_1, address_2, city, country_code, province, postal_code, phone, metadata, created_at, updated_at, deleted_at) FROM stdin;
cuaddr_01K3K1HZJ4QRFMR20QKJZAJWAF	cus_01K3K1GAWRWQ0NDF1ZBVQTHZ74	\N	f	f		Yuliia	Pavlenko	Fabryczna, 10	3	Katowice	pl		40-611	888435842	\N	2025-08-26 11:17:34.412+00	2025-08-26 11:17:34.412+00	\N
\.


--
-- Data for Name: customer_group; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.customer_group (id, name, metadata, created_by, created_at, updated_at, deleted_at) FROM stdin;
cusgroup_01K3K752A62MXPXS96MAEEHTTV	 test	\N	user_01K3JX0JQSR29KEEDQWSS9Z8V2	2025-08-26 12:55:22.697+00	2025-08-26 12:55:22.697+00	\N
\.


--
-- Data for Name: customer_group_customer; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.customer_group_customer (id, customer_id, customer_group_id, metadata, created_at, updated_at, created_by, deleted_at) FROM stdin;
cusgc_01K3K75A6FJYJT8ABZ4RQEMYNK	cus_01K3K1GAWRWQ0NDF1ZBVQTHZ74	cusgroup_01K3K752A62MXPXS96MAEEHTTV	\N	2025-08-26 12:55:30.77+00	2025-08-26 12:55:30.77+00	\N	\N
\.


--
-- Data for Name: employee; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.employee (id, spending_limit, is_admin, company_id, raw_spending_limit, created_at, updated_at, deleted_at) FROM stdin;
emp_01K469R3YTYT8WVQ0CTJZ99MFC	0	t	comp_01K469R3N5HVDWTANYW1E2AH8M	{"value": "0", "precision": 20}	2025-09-02 22:46:18.332+00	2025-09-02 22:46:18.332+00	\N
\.


--
-- Data for Name: fulfillment; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.fulfillment (id, location_id, packed_at, shipped_at, delivered_at, canceled_at, data, provider_id, shipping_option_id, metadata, delivery_address_id, created_at, updated_at, deleted_at, marked_shipped_by, created_by, requires_shipping) FROM stdin;
ful_01K3K24JD8T11R77JAPP5YEDFA	sloc_01K3K05692RQ29DA6P54F5XCK1	2025-08-26 11:27:43.337+00	2025-08-26 11:28:12.531+00	2025-08-26 11:29:18.808+00	\N	{}	manual_manual	so_01K3K0GAE53B8WTBZ373KG20K4	\N	fuladdr_01K3K24JD7BTDZSWN31BR26639	2025-08-26 11:27:43.543+00	2025-08-26 11:29:18.979+00	\N	\N	\N	t
ful_01K3K4EMRVVFZAR52EV9W7V10B	sloc_01K3K05692RQ29DA6P54F5XCK1	2025-08-26 12:08:10.683+00	\N	2025-08-26 12:08:36.916+00	\N	{}	manual_manual	so_01K3K0J8XND6KKYMEJ6C6M2X8C	\N	fuladdr_01K3K4EMRS4DAMC58S3FFWYPTJ	2025-08-26 12:08:10.785+00	2025-08-26 12:08:36.984+00	\N	\N	\N	t
ful_01K3K5EYXWWRR88A4WAV405JP3	sloc_01K3K05692RQ29DA6P54F5XCK1	2025-08-26 12:25:49.628+00	\N	\N	\N	{}	manual_manual	so_01K3K0J8XND6KKYMEJ6C6M2X8C	\N	fuladdr_01K3K5EYXVVTNSFX8HAEQ0TAR3	2025-08-26 12:25:49.759+00	2025-08-26 12:25:49.759+00	\N	\N	\N	t
ful_01K3RB2E3HJN2CWN0852WH4YJN	sloc_01K3PR2QEWVGNACAR5VHNKVRHV	2025-08-28 12:40:02.827+00	\N	2025-08-28 12:40:13.067+00	\N	{}	manual_manual	so_01K3QSZRVZ78AQC2KZRCS6GFBR	\N	fuladdr_01K3RB2E3GAPSWY8D46QV1FTK1	2025-08-28 12:40:02.94+00	2025-08-28 12:40:13.148+00	\N	\N	\N	t
\.


--
-- Data for Name: fulfillment_address; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.fulfillment_address (id, company, first_name, last_name, address_1, address_2, city, country_code, province, postal_code, phone, metadata, created_at, updated_at, deleted_at) FROM stdin;
fuladdr_01K3K24JD7BTDZSWN31BR26639		Yuliia	Pavlenko	Fabryczna, 10		Katowice	pl		40-611	888435842	\N	2025-08-26 11:21:06.934+00	2025-08-26 11:21:06.934+00	\N
fuladdr_01K3K4EMRS4DAMC58S3FFWYPTJ		Yuliia	Pavlenko	Fabryczna, 10		Katowice	pl		40-611	888435842	\N	2025-08-26 11:58:51.201+00	2025-08-26 11:58:51.201+00	\N
fuladdr_01K3K5EYXVVTNSFX8HAEQ0TAR3		Yuliia	Pavlenko	Fabryczna, 10		Katowice	pl		40-611	888435842	\N	2025-08-26 12:20:46.198+00	2025-08-26 12:20:46.198+00	\N
fuladdr_01K3RB2E3GAPSWY8D46QV1FTK1		Yuliia	Pavlenko	Fabryczna, 10		Katowice	pl		40-611	888435842	\N	2025-08-28 12:34:57.052+00	2025-08-28 12:34:57.052+00	\N
\.


--
-- Data for Name: fulfillment_item; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.fulfillment_item (id, title, sku, barcode, quantity, raw_quantity, line_item_id, inventory_item_id, fulfillment_id, created_at, updated_at, deleted_at) FROM stdin;
fulit_01K3K24JCA0K23B02SPQ2H1KY4	1000 / 5000	1000000		2	{"value": "2", "precision": 20}	ordli_01K3K1T0FMV5TCEPJPQR63BSPN	iitem_01K3K0ZBR2JVR8AHT4ER1VKK54	ful_01K3K24JD8T11R77JAPP5YEDFA	2025-08-26 11:27:43.545+00	2025-08-26 11:27:43.545+00	\N
fulit_01K3K4EMRFQM3Z4VW7MTH9YX9D	1000 / 5000	1000000		2	{"value": "2", "precision": 20}	ordli_01K3K3Z3BKASC7KQ41BH5B4FRS	iitem_01K3K0ZBR2JVR8AHT4ER1VKK54	ful_01K3K4EMRVVFZAR52EV9W7V10B	2025-08-26 12:08:10.786+00	2025-08-26 12:08:10.786+00	\N
fulit_01K3K5EYXN2596KW7E880795Q9	1000 / 5000	1000000		3000	{"value": "3000", "precision": 20}	ordli_01K3K56YR7MTSSM6M7CAS96HKA	iitem_01K3K0ZBR2JVR8AHT4ER1VKK54	ful_01K3K5EYXWWRR88A4WAV405JP3	2025-08-26 12:25:49.762+00	2025-08-26 12:25:49.763+00	\N
fulit_01K3K5EYXPDJC39Y2SPEEB0ANW	variant 1	50000		2000	{"value": "2000", "precision": 20}	ordli_01K3K56YR7MTSSM6M7CAS96HKA	iitem_01K3K2M8PV07JS1W5VA3N8M7JJ	ful_01K3K5EYXWWRR88A4WAV405JP3	2025-08-26 12:25:49.766+00	2025-08-26 12:25:49.766+00	\N
fulit_01K3K5EYXR967VB2BJZA8E9Z3S	1000 / 5000	1000000		1	{"value": "1", "precision": 20}	ordli_01K3K56YRJ3KGZFA348A0DZSTH	iitem_01K3K0ZBR2JVR8AHT4ER1VKK54	ful_01K3K5EYXWWRR88A4WAV405JP3	2025-08-26 12:25:49.767+00	2025-08-26 12:25:49.767+00	\N
fulit_01K3RB2E3BT28312BP9BMSE0QY	Default variant	WAW2-PUP-01		2	{"value": "2", "precision": 20}	ordli_01K3RATSK7N5Y7KJDBWG4D14BX	iitem_01K3R7V8880T3CWY6KBKNJ33Q4	ful_01K3RB2E3HJN2CWN0852WH4YJN	2025-08-28 12:40:02.943+00	2025-08-28 12:40:02.943+00	\N
fulit_01K3RB2E3CG9BMMRVABBFGHG13	1000 / Europe	WAW2-1000-EU		1	{"value": "1", "precision": 20}	ordli_01K3RATSK84YA980GCGK2M4HZM	iitem_01K3PQRR8VB6V7D40C70ACWA1S	ful_01K3RB2E3HJN2CWN0852WH4YJN	2025-08-28 12:40:02.944+00	2025-08-28 12:40:02.944+00	\N
\.


--
-- Data for Name: fulfillment_label; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.fulfillment_label (id, tracking_number, tracking_url, label_url, fulfillment_id, created_at, updated_at, deleted_at) FROM stdin;
\.


--
-- Data for Name: fulfillment_provider; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.fulfillment_provider (id, is_enabled, created_at, updated_at, deleted_at) FROM stdin;
manual_manual	t	2025-08-26 09:56:11.643+00	2025-08-26 09:56:11.643+00	\N
\.


--
-- Data for Name: fulfillment_set; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.fulfillment_set (id, name, type, metadata, created_at, updated_at, deleted_at) FROM stdin;
fuset_01K3PX8QZ2NEJ9PDQD8PS41DPQ	Digital Warehouse shipping	shipping	\N	2025-08-27 23:19:35.14+00	2025-08-27 23:19:35.14+00	\N
fuset_01K3K05D6KP7Q02ESHF5RRPB8X	Warszawa gold pick up	pickup	\N	2025-08-26 10:53:13.812+00	2025-08-28 11:55:03.083+00	2025-08-28 11:55:03.082+00
fuset_01K3K0BK8VJ4WW8Y9CQMVA6FRA	Warszawa gold shipping	shipping	\N	2025-08-26 10:56:36.639+00	2025-08-28 11:55:03.209+00	2025-08-28 11:55:03.082+00
\.


--
-- Data for Name: geo_zone; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.geo_zone (id, type, country_code, province_code, city, service_zone_id, postal_expression, metadata, created_at, updated_at, deleted_at) FROM stdin;
fgz_01K3PXA1G67YNZWR7YJK47PX13	country	af	\N	\N	serzo_01K3PXA22JX07FXNJ3H4WTM2G9	\N	\N	2025-08-27 23:20:18.285+00	2025-08-27 23:20:18.285+00	\N
fgz_01K3PXA1G7XY3J9VT0CKY9PJG8	country	al	\N	\N	serzo_01K3PXA22JX07FXNJ3H4WTM2G9	\N	\N	2025-08-27 23:20:18.285+00	2025-08-27 23:20:18.286+00	\N
fgz_01K3PXA1G8E4W8TZFT6DFRSZ08	country	dz	\N	\N	serzo_01K3PXA22JX07FXNJ3H4WTM2G9	\N	\N	2025-08-27 23:20:18.286+00	2025-08-27 23:20:18.286+00	\N
fgz_01K3PXA1G8GERXKTN5ZM4P2MGN	country	as	\N	\N	serzo_01K3PXA22JX07FXNJ3H4WTM2G9	\N	\N	2025-08-27 23:20:18.286+00	2025-08-27 23:20:18.286+00	\N
fgz_01K3PXA1G8WVPKPRXT4MTXZNRT	country	ad	\N	\N	serzo_01K3PXA22JX07FXNJ3H4WTM2G9	\N	\N	2025-08-27 23:20:18.286+00	2025-08-27 23:20:18.286+00	\N
fgz_01K3PXA1G9GV2TFWRTHPPMKFW9	country	ao	\N	\N	serzo_01K3PXA22JX07FXNJ3H4WTM2G9	\N	\N	2025-08-27 23:20:18.286+00	2025-08-27 23:20:18.286+00	\N
fgz_01K3PXA1G9H5NY25SGM9Y70CT8	country	ai	\N	\N	serzo_01K3PXA22JX07FXNJ3H4WTM2G9	\N	\N	2025-08-27 23:20:18.286+00	2025-08-27 23:20:18.286+00	\N
fgz_01K3PXA1G9B6KNYGD0SC0AHMSD	country	aq	\N	\N	serzo_01K3PXA22JX07FXNJ3H4WTM2G9	\N	\N	2025-08-27 23:20:18.286+00	2025-08-27 23:20:18.286+00	\N
fgz_01K3PXA1GA4BGVS3H46XEQYQYX	country	ag	\N	\N	serzo_01K3PXA22JX07FXNJ3H4WTM2G9	\N	\N	2025-08-27 23:20:18.286+00	2025-08-27 23:20:18.286+00	\N
fgz_01K3PXA1GA1YEGFBTTN9P5AJCD	country	ar	\N	\N	serzo_01K3PXA22JX07FXNJ3H4WTM2G9	\N	\N	2025-08-27 23:20:18.286+00	2025-08-27 23:20:18.286+00	\N
fgz_01K3PXA1GAAZSSE8GN8C6TZ6YV	country	am	\N	\N	serzo_01K3PXA22JX07FXNJ3H4WTM2G9	\N	\N	2025-08-27 23:20:18.286+00	2025-08-27 23:20:18.286+00	\N
fgz_01K3PXA1GRCNHSX15GCN50Q93N	country	aw	\N	\N	serzo_01K3PXA22JX07FXNJ3H4WTM2G9	\N	\N	2025-08-27 23:20:18.286+00	2025-08-27 23:20:18.286+00	\N
fgz_01K3PXA1GR6MRHN4W0ERHBAPBP	country	au	\N	\N	serzo_01K3PXA22JX07FXNJ3H4WTM2G9	\N	\N	2025-08-27 23:20:18.286+00	2025-08-27 23:20:18.286+00	\N
fgz_01K3PXA1GSWP7J5R31NE88HYNC	country	at	\N	\N	serzo_01K3PXA22JX07FXNJ3H4WTM2G9	\N	\N	2025-08-27 23:20:18.286+00	2025-08-27 23:20:18.286+00	\N
fgz_01K3PXA1GS3T3EY9MCFBE0QYAM	country	az	\N	\N	serzo_01K3PXA22JX07FXNJ3H4WTM2G9	\N	\N	2025-08-27 23:20:18.286+00	2025-08-27 23:20:18.286+00	\N
fgz_01K3PXA1GTNAFGXKWS7QX7ADE2	country	bs	\N	\N	serzo_01K3PXA22JX07FXNJ3H4WTM2G9	\N	\N	2025-08-27 23:20:18.286+00	2025-08-27 23:20:18.286+00	\N
fgz_01K3PXA1GTT50820GPKPDDCVJP	country	bh	\N	\N	serzo_01K3PXA22JX07FXNJ3H4WTM2G9	\N	\N	2025-08-27 23:20:18.286+00	2025-08-27 23:20:18.286+00	\N
fgz_01K3PXA1GVSJH5EE6FTQ3HKYRJ	country	bd	\N	\N	serzo_01K3PXA22JX07FXNJ3H4WTM2G9	\N	\N	2025-08-27 23:20:18.286+00	2025-08-27 23:20:18.286+00	\N
fgz_01K3PXA1GV02KMV1SMPAP5Z1J6	country	bb	\N	\N	serzo_01K3PXA22JX07FXNJ3H4WTM2G9	\N	\N	2025-08-27 23:20:18.286+00	2025-08-27 23:20:18.286+00	\N
fgz_01K3PXA1GWE5B9TED79FR42CEJ	country	by	\N	\N	serzo_01K3PXA22JX07FXNJ3H4WTM2G9	\N	\N	2025-08-27 23:20:18.286+00	2025-08-27 23:20:18.286+00	\N
fgz_01K3PXA1HB69ETJG1PRTA7ATBV	country	be	\N	\N	serzo_01K3PXA22JX07FXNJ3H4WTM2G9	\N	\N	2025-08-27 23:20:18.286+00	2025-08-27 23:20:18.286+00	\N
fgz_01K3PXA1HCN2BBQN6BZ6WZR7KV	country	bz	\N	\N	serzo_01K3PXA22JX07FXNJ3H4WTM2G9	\N	\N	2025-08-27 23:20:18.286+00	2025-08-27 23:20:18.286+00	\N
fgz_01K3PXA1HDT8FMXJSN176EBXKF	country	bj	\N	\N	serzo_01K3PXA22JX07FXNJ3H4WTM2G9	\N	\N	2025-08-27 23:20:18.286+00	2025-08-27 23:20:18.286+00	\N
fgz_01K3PXA1HE37NW4R9AVVMPYF8H	country	bm	\N	\N	serzo_01K3PXA22JX07FXNJ3H4WTM2G9	\N	\N	2025-08-27 23:20:18.286+00	2025-08-27 23:20:18.286+00	\N
fgz_01K3PXA1HE90863HTM8NK7AGN2	country	bt	\N	\N	serzo_01K3PXA22JX07FXNJ3H4WTM2G9	\N	\N	2025-08-27 23:20:18.286+00	2025-08-27 23:20:18.286+00	\N
fgz_01K3PXA1HE3QDPPDM5GMYPH921	country	bo	\N	\N	serzo_01K3PXA22JX07FXNJ3H4WTM2G9	\N	\N	2025-08-27 23:20:18.286+00	2025-08-27 23:20:18.286+00	\N
fgz_01K3PXA1HFSC1591ZZH3SAC6YG	country	bq	\N	\N	serzo_01K3PXA22JX07FXNJ3H4WTM2G9	\N	\N	2025-08-27 23:20:18.286+00	2025-08-27 23:20:18.286+00	\N
fgz_01K3PXA1HF2M2F2YK8A344C3CJ	country	ba	\N	\N	serzo_01K3PXA22JX07FXNJ3H4WTM2G9	\N	\N	2025-08-27 23:20:18.286+00	2025-08-27 23:20:18.286+00	\N
fgz_01K3PXA1HQJPWAG653RX2B657C	country	bw	\N	\N	serzo_01K3PXA22JX07FXNJ3H4WTM2G9	\N	\N	2025-08-27 23:20:18.286+00	2025-08-27 23:20:18.286+00	\N
fgz_01K3PXA1HS7Y32JHN8R8XTFQAA	country	bv	\N	\N	serzo_01K3PXA22JX07FXNJ3H4WTM2G9	\N	\N	2025-08-27 23:20:18.286+00	2025-08-27 23:20:18.286+00	\N
fgz_01K3PXA1HV071WZ44A4FAC8QFW	country	br	\N	\N	serzo_01K3PXA22JX07FXNJ3H4WTM2G9	\N	\N	2025-08-27 23:20:18.287+00	2025-08-27 23:20:18.287+00	\N
fgz_01K3PXA1HWETZWTQXVJCQGSF90	country	io	\N	\N	serzo_01K3PXA22JX07FXNJ3H4WTM2G9	\N	\N	2025-08-27 23:20:18.287+00	2025-08-27 23:20:18.287+00	\N
fgz_01K3PXA1HX9D7D9Y22JXR5SJ9E	country	bn	\N	\N	serzo_01K3PXA22JX07FXNJ3H4WTM2G9	\N	\N	2025-08-27 23:20:18.287+00	2025-08-27 23:20:18.287+00	\N
fgz_01K3PXA1HXXMXT2PMEHCKX18SB	country	bg	\N	\N	serzo_01K3PXA22JX07FXNJ3H4WTM2G9	\N	\N	2025-08-27 23:20:18.287+00	2025-08-27 23:20:18.287+00	\N
fgz_01K3PXA1HYE0HZ5G3ZTK55W1N8	country	bf	\N	\N	serzo_01K3PXA22JX07FXNJ3H4WTM2G9	\N	\N	2025-08-27 23:20:18.287+00	2025-08-27 23:20:18.287+00	\N
fgz_01K3PXA1HYATQ4N9FW8B3ATGX3	country	bi	\N	\N	serzo_01K3PXA22JX07FXNJ3H4WTM2G9	\N	\N	2025-08-27 23:20:18.287+00	2025-08-27 23:20:18.287+00	\N
fgz_01K3PXA1HYGHBTT1R58YBK6MCN	country	kh	\N	\N	serzo_01K3PXA22JX07FXNJ3H4WTM2G9	\N	\N	2025-08-27 23:20:18.287+00	2025-08-27 23:20:18.287+00	\N
fgz_01K3PXA1HY3899KN42BB8FN1W7	country	cm	\N	\N	serzo_01K3PXA22JX07FXNJ3H4WTM2G9	\N	\N	2025-08-27 23:20:18.287+00	2025-08-27 23:20:18.287+00	\N
fgz_01K3PXA1HZY778YHVN0BFP0SXH	country	ca	\N	\N	serzo_01K3PXA22JX07FXNJ3H4WTM2G9	\N	\N	2025-08-27 23:20:18.287+00	2025-08-27 23:20:18.287+00	\N
fgz_01K3PXA1HZ2NWK8S6WQRHJMSNN	country	cv	\N	\N	serzo_01K3PXA22JX07FXNJ3H4WTM2G9	\N	\N	2025-08-27 23:20:18.287+00	2025-08-27 23:20:18.287+00	\N
fgz_01K3PXA1HZ762ZE7JGVR50SA85	country	ky	\N	\N	serzo_01K3PXA22JX07FXNJ3H4WTM2G9	\N	\N	2025-08-27 23:20:18.287+00	2025-08-27 23:20:18.287+00	\N
fgz_01K3PXA1HZ0Y6AP52Q27BNKHQ9	country	cf	\N	\N	serzo_01K3PXA22JX07FXNJ3H4WTM2G9	\N	\N	2025-08-27 23:20:18.287+00	2025-08-27 23:20:18.287+00	\N
fgz_01K3PXA1J05RSCQQ2ZQT7H0SB2	country	td	\N	\N	serzo_01K3PXA22JX07FXNJ3H4WTM2G9	\N	\N	2025-08-27 23:20:18.287+00	2025-08-27 23:20:18.287+00	\N
fgz_01K3PXA1J0D5XN31S29G852YAN	country	cl	\N	\N	serzo_01K3PXA22JX07FXNJ3H4WTM2G9	\N	\N	2025-08-27 23:20:18.287+00	2025-08-27 23:20:18.287+00	\N
fgz_01K3PXA1J1HB31EC2N32WZNW01	country	cn	\N	\N	serzo_01K3PXA22JX07FXNJ3H4WTM2G9	\N	\N	2025-08-27 23:20:18.287+00	2025-08-27 23:20:18.287+00	\N
fgz_01K3PXA1J3137EM25RBTC64QVZ	country	cx	\N	\N	serzo_01K3PXA22JX07FXNJ3H4WTM2G9	\N	\N	2025-08-27 23:20:18.287+00	2025-08-27 23:20:18.287+00	\N
fgz_01K3PXA1JDBWAY15GB7PWX09HJ	country	cc	\N	\N	serzo_01K3PXA22JX07FXNJ3H4WTM2G9	\N	\N	2025-08-27 23:20:18.287+00	2025-08-27 23:20:18.287+00	\N
fgz_01K3PXA1JE1P97Q13P53ANCJ1P	country	co	\N	\N	serzo_01K3PXA22JX07FXNJ3H4WTM2G9	\N	\N	2025-08-27 23:20:18.287+00	2025-08-27 23:20:18.287+00	\N
fgz_01K3PXA1JE7PG77ERZSV0AE37S	country	km	\N	\N	serzo_01K3PXA22JX07FXNJ3H4WTM2G9	\N	\N	2025-08-27 23:20:18.287+00	2025-08-27 23:20:18.287+00	\N
fgz_01K3PXA1JF7X6C8SWQWDGF6T0F	country	cg	\N	\N	serzo_01K3PXA22JX07FXNJ3H4WTM2G9	\N	\N	2025-08-27 23:20:18.287+00	2025-08-27 23:20:18.287+00	\N
fgz_01K3PXA1JFY6293KGT3DTF47G5	country	cd	\N	\N	serzo_01K3PXA22JX07FXNJ3H4WTM2G9	\N	\N	2025-08-27 23:20:18.288+00	2025-08-27 23:20:18.288+00	\N
fgz_01K3PXA1JF17KJBV9A9HKE1S35	country	ck	\N	\N	serzo_01K3PXA22JX07FXNJ3H4WTM2G9	\N	\N	2025-08-27 23:20:18.288+00	2025-08-27 23:20:18.288+00	\N
fgz_01K3PXA1K0ZWPPVXXP2H370X6N	country	cr	\N	\N	serzo_01K3PXA22JX07FXNJ3H4WTM2G9	\N	\N	2025-08-27 23:20:18.288+00	2025-08-27 23:20:18.288+00	\N
fgz_01K3PXA1K10R2Y6NDJY3CSAFEH	country	ci	\N	\N	serzo_01K3PXA22JX07FXNJ3H4WTM2G9	\N	\N	2025-08-27 23:20:18.288+00	2025-08-27 23:20:18.288+00	\N
fgz_01K3PXA1K166KRW3EM6N3CRQVN	country	hr	\N	\N	serzo_01K3PXA22JX07FXNJ3H4WTM2G9	\N	\N	2025-08-27 23:20:18.288+00	2025-08-27 23:20:18.288+00	\N
fgz_01K3PXA1K2KDTWVDD9KEH9PNXS	country	cu	\N	\N	serzo_01K3PXA22JX07FXNJ3H4WTM2G9	\N	\N	2025-08-27 23:20:18.288+00	2025-08-27 23:20:18.288+00	\N
fgz_01K3PXA1K23K433DG5HCMEW1X6	country	cw	\N	\N	serzo_01K3PXA22JX07FXNJ3H4WTM2G9	\N	\N	2025-08-27 23:20:18.288+00	2025-08-27 23:20:18.288+00	\N
fgz_01K3PXA1K8V3ZV5X7GQMJ2M2R8	country	cy	\N	\N	serzo_01K3PXA22JX07FXNJ3H4WTM2G9	\N	\N	2025-08-27 23:20:18.288+00	2025-08-27 23:20:18.288+00	\N
fgz_01K3PXA1K8MN8HNZ87CRWQGXQ7	country	cz	\N	\N	serzo_01K3PXA22JX07FXNJ3H4WTM2G9	\N	\N	2025-08-27 23:20:18.288+00	2025-08-27 23:20:18.288+00	\N
fgz_01K3PXA1K8PSP2HWC48KFRVZXK	country	dk	\N	\N	serzo_01K3PXA22JX07FXNJ3H4WTM2G9	\N	\N	2025-08-27 23:20:18.288+00	2025-08-27 23:20:18.288+00	\N
fgz_01K3PXA1K8VEEPNF5Y571QHY60	country	dj	\N	\N	serzo_01K3PXA22JX07FXNJ3H4WTM2G9	\N	\N	2025-08-27 23:20:18.288+00	2025-08-27 23:20:18.288+00	\N
fgz_01K3PXA1K9Y6B4WEZNXHTRPA44	country	dm	\N	\N	serzo_01K3PXA22JX07FXNJ3H4WTM2G9	\N	\N	2025-08-27 23:20:18.288+00	2025-08-27 23:20:18.288+00	\N
fgz_01K3PXA1K92A62V06WPFP18EWR	country	do	\N	\N	serzo_01K3PXA22JX07FXNJ3H4WTM2G9	\N	\N	2025-08-27 23:20:18.288+00	2025-08-27 23:20:18.288+00	\N
fgz_01K3PXA1K9MMQPTCTDA6195EB3	country	ec	\N	\N	serzo_01K3PXA22JX07FXNJ3H4WTM2G9	\N	\N	2025-08-27 23:20:18.288+00	2025-08-27 23:20:18.288+00	\N
fgz_01K3PXA1K9HMADP46RHZZ03RNF	country	eg	\N	\N	serzo_01K3PXA22JX07FXNJ3H4WTM2G9	\N	\N	2025-08-27 23:20:18.288+00	2025-08-27 23:20:18.288+00	\N
fgz_01K3PXA1KMWZV2MKZRAM06MFVE	country	sv	\N	\N	serzo_01K3PXA22JX07FXNJ3H4WTM2G9	\N	\N	2025-08-27 23:20:18.288+00	2025-08-27 23:20:18.288+00	\N
fgz_01K3PXA1KP2YKMNWYCG2C6DF6X	country	gq	\N	\N	serzo_01K3PXA22JX07FXNJ3H4WTM2G9	\N	\N	2025-08-27 23:20:18.288+00	2025-08-27 23:20:18.288+00	\N
fgz_01K3PXA1M3M3HT7SE8H9XXEVAG	country	er	\N	\N	serzo_01K3PXA22JX07FXNJ3H4WTM2G9	\N	\N	2025-08-27 23:20:18.288+00	2025-08-27 23:20:18.288+00	\N
fgz_01K3PXA1M4B6FAHNSY76M0M03W	country	ee	\N	\N	serzo_01K3PXA22JX07FXNJ3H4WTM2G9	\N	\N	2025-08-27 23:20:18.289+00	2025-08-27 23:20:18.289+00	\N
fgz_01K3PXA1M4DB6FFKNTZGX98J47	country	et	\N	\N	serzo_01K3PXA22JX07FXNJ3H4WTM2G9	\N	\N	2025-08-27 23:20:18.289+00	2025-08-27 23:20:18.289+00	\N
fgz_01K3PXA1M547FRH2APSF6P9SPJ	country	fk	\N	\N	serzo_01K3PXA22JX07FXNJ3H4WTM2G9	\N	\N	2025-08-27 23:20:18.289+00	2025-08-27 23:20:18.289+00	\N
fgz_01K3PXA1M5ZAX8C2E1YWSPQR3S	country	fo	\N	\N	serzo_01K3PXA22JX07FXNJ3H4WTM2G9	\N	\N	2025-08-27 23:20:18.289+00	2025-08-27 23:20:18.289+00	\N
fgz_01K3PXA1M6D5A9WFE2S38G6M7Z	country	fj	\N	\N	serzo_01K3PXA22JX07FXNJ3H4WTM2G9	\N	\N	2025-08-27 23:20:18.289+00	2025-08-27 23:20:18.289+00	\N
fgz_01K3PXA1M7R0QDMGT0QYYPYZGF	country	fi	\N	\N	serzo_01K3PXA22JX07FXNJ3H4WTM2G9	\N	\N	2025-08-27 23:20:18.289+00	2025-08-27 23:20:18.289+00	\N
fgz_01K3PXA1M8QBRXTX3FRJ0M94J8	country	fr	\N	\N	serzo_01K3PXA22JX07FXNJ3H4WTM2G9	\N	\N	2025-08-27 23:20:18.289+00	2025-08-27 23:20:18.289+00	\N
fgz_01K3PXA1M8Q72P90W5MYVGSBNY	country	gf	\N	\N	serzo_01K3PXA22JX07FXNJ3H4WTM2G9	\N	\N	2025-08-27 23:20:18.289+00	2025-08-27 23:20:18.289+00	\N
fgz_01K3PXA1M9N5QJ4ZFDY0H0NDTE	country	pf	\N	\N	serzo_01K3PXA22JX07FXNJ3H4WTM2G9	\N	\N	2025-08-27 23:20:18.289+00	2025-08-27 23:20:18.289+00	\N
fgz_01K3PXA1M9S7AWYNRQX3GNPF9P	country	tf	\N	\N	serzo_01K3PXA22JX07FXNJ3H4WTM2G9	\N	\N	2025-08-27 23:20:18.289+00	2025-08-27 23:20:18.289+00	\N
fgz_01K3PXA1MJKZR9J9ZEJHM03JX9	country	ga	\N	\N	serzo_01K3PXA22JX07FXNJ3H4WTM2G9	\N	\N	2025-08-27 23:20:18.289+00	2025-08-27 23:20:18.289+00	\N
fgz_01K3PXA1MKTFNKK7FPFZSC3H7B	country	gm	\N	\N	serzo_01K3PXA22JX07FXNJ3H4WTM2G9	\N	\N	2025-08-27 23:20:18.289+00	2025-08-27 23:20:18.289+00	\N
fgz_01K3PXA1MKACHXK0MN0SPQS5GC	country	ge	\N	\N	serzo_01K3PXA22JX07FXNJ3H4WTM2G9	\N	\N	2025-08-27 23:20:18.289+00	2025-08-27 23:20:18.289+00	\N
fgz_01K3PXA1MMW1KXK4Y70VM6GRB9	country	de	\N	\N	serzo_01K3PXA22JX07FXNJ3H4WTM2G9	\N	\N	2025-08-27 23:20:18.289+00	2025-08-27 23:20:18.289+00	\N
fgz_01K3PXA1MQQJQ0ZVA031SV39HM	country	gh	\N	\N	serzo_01K3PXA22JX07FXNJ3H4WTM2G9	\N	\N	2025-08-27 23:20:18.289+00	2025-08-27 23:20:18.289+00	\N
fgz_01K3PXA1MRD7X390YD6Z2H1PY0	country	gi	\N	\N	serzo_01K3PXA22JX07FXNJ3H4WTM2G9	\N	\N	2025-08-27 23:20:18.289+00	2025-08-27 23:20:18.289+00	\N
fgz_01K3PXA1MT0GKAK45TKMQNWEAY	country	gr	\N	\N	serzo_01K3PXA22JX07FXNJ3H4WTM2G9	\N	\N	2025-08-27 23:20:18.289+00	2025-08-27 23:20:18.289+00	\N
fgz_01K3PXA1MVCFZAY7KMYCFF9B71	country	gl	\N	\N	serzo_01K3PXA22JX07FXNJ3H4WTM2G9	\N	\N	2025-08-27 23:20:18.289+00	2025-08-27 23:20:18.289+00	\N
fgz_01K3PXA1MV932Z916TDRMJ25Z1	country	gd	\N	\N	serzo_01K3PXA22JX07FXNJ3H4WTM2G9	\N	\N	2025-08-27 23:20:18.289+00	2025-08-27 23:20:18.289+00	\N
fgz_01K3PXA1MV12DB2H2VA169C8M2	country	gp	\N	\N	serzo_01K3PXA22JX07FXNJ3H4WTM2G9	\N	\N	2025-08-27 23:20:18.289+00	2025-08-27 23:20:18.289+00	\N
fgz_01K3PXA1N7ACPF01YX2RYVWY9S	country	gu	\N	\N	serzo_01K3PXA22JX07FXNJ3H4WTM2G9	\N	\N	2025-08-27 23:20:18.289+00	2025-08-27 23:20:18.289+00	\N
fgz_01K3PXA1N85R6HK02KZW85AC8K	country	gt	\N	\N	serzo_01K3PXA22JX07FXNJ3H4WTM2G9	\N	\N	2025-08-27 23:20:18.289+00	2025-08-27 23:20:18.289+00	\N
fgz_01K3PXA1N8C6A7MC480BHFMH45	country	gg	\N	\N	serzo_01K3PXA22JX07FXNJ3H4WTM2G9	\N	\N	2025-08-27 23:20:18.289+00	2025-08-27 23:20:18.289+00	\N
fgz_01K3PXA1N8T3XNART65WXC87H4	country	gn	\N	\N	serzo_01K3PXA22JX07FXNJ3H4WTM2G9	\N	\N	2025-08-27 23:20:18.289+00	2025-08-27 23:20:18.289+00	\N
fgz_01K3PXA1N98TV4WD75T8CN63G7	country	gw	\N	\N	serzo_01K3PXA22JX07FXNJ3H4WTM2G9	\N	\N	2025-08-27 23:20:18.289+00	2025-08-27 23:20:18.289+00	\N
fgz_01K3PXA1NAFKS1BP2K93SVSNPF	country	gy	\N	\N	serzo_01K3PXA22JX07FXNJ3H4WTM2G9	\N	\N	2025-08-27 23:20:18.289+00	2025-08-27 23:20:18.289+00	\N
fgz_01K3PXA1NAEDN46XX5451MP2GP	country	ht	\N	\N	serzo_01K3PXA22JX07FXNJ3H4WTM2G9	\N	\N	2025-08-27 23:20:18.289+00	2025-08-27 23:20:18.289+00	\N
fgz_01K3PXA1NA6Y0QCFCST62WGGBW	country	hm	\N	\N	serzo_01K3PXA22JX07FXNJ3H4WTM2G9	\N	\N	2025-08-27 23:20:18.289+00	2025-08-27 23:20:18.289+00	\N
fgz_01K3PXA1NB0YBYG7KVQADQVDQK	country	va	\N	\N	serzo_01K3PXA22JX07FXNJ3H4WTM2G9	\N	\N	2025-08-27 23:20:18.289+00	2025-08-27 23:20:18.289+00	\N
fgz_01K3PXA1NBRR09V47WX5E6MZXZ	country	hn	\N	\N	serzo_01K3PXA22JX07FXNJ3H4WTM2G9	\N	\N	2025-08-27 23:20:18.29+00	2025-08-27 23:20:18.29+00	\N
fgz_01K3PXA1NPSC3PMJNKJDRS93K1	country	hk	\N	\N	serzo_01K3PXA22JX07FXNJ3H4WTM2G9	\N	\N	2025-08-27 23:20:18.29+00	2025-08-27 23:20:18.29+00	\N
fgz_01K3PXA1NR4WMQYRAVWJ5JPBDG	country	hu	\N	\N	serzo_01K3PXA22JX07FXNJ3H4WTM2G9	\N	\N	2025-08-27 23:20:18.29+00	2025-08-27 23:20:18.29+00	\N
fgz_01K3PXA1NRTEWBPPR83VBDS5GC	country	is	\N	\N	serzo_01K3PXA22JX07FXNJ3H4WTM2G9	\N	\N	2025-08-27 23:20:18.29+00	2025-08-27 23:20:18.29+00	\N
fgz_01K3PXA1NSXZZPVC1X989717KD	country	in	\N	\N	serzo_01K3PXA22JX07FXNJ3H4WTM2G9	\N	\N	2025-08-27 23:20:18.29+00	2025-08-27 23:20:18.29+00	\N
fgz_01K3PXA1NS70RE2EFFS1RMV7GT	country	id	\N	\N	serzo_01K3PXA22JX07FXNJ3H4WTM2G9	\N	\N	2025-08-27 23:20:18.29+00	2025-08-27 23:20:18.29+00	\N
fgz_01K3PXA1NTVWTJD9VN6KNMBEWE	country	ir	\N	\N	serzo_01K3PXA22JX07FXNJ3H4WTM2G9	\N	\N	2025-08-27 23:20:18.294+00	2025-08-27 23:20:18.294+00	\N
fgz_01K3PXA1NTE6TJ1J07XN0VTWZH	country	iq	\N	\N	serzo_01K3PXA22JX07FXNJ3H4WTM2G9	\N	\N	2025-08-27 23:20:18.301+00	2025-08-27 23:20:18.301+00	\N
fgz_01K3PXA1NX5R24S1N92JMW4ZMD	country	ie	\N	\N	serzo_01K3PXA22JX07FXNJ3H4WTM2G9	\N	\N	2025-08-27 23:20:18.301+00	2025-08-27 23:20:18.301+00	\N
fgz_01K3PXA1NZSCTV3B0R2E0WVDYW	country	im	\N	\N	serzo_01K3PXA22JX07FXNJ3H4WTM2G9	\N	\N	2025-08-27 23:20:18.301+00	2025-08-27 23:20:18.301+00	\N
fgz_01K3PXA1P07D3XYXX4H6D6R8CP	country	il	\N	\N	serzo_01K3PXA22JX07FXNJ3H4WTM2G9	\N	\N	2025-08-27 23:20:18.301+00	2025-08-27 23:20:18.301+00	\N
fgz_01K3PXA1P15BC9Q7K7N0TB91M7	country	it	\N	\N	serzo_01K3PXA22JX07FXNJ3H4WTM2G9	\N	\N	2025-08-27 23:20:18.301+00	2025-08-27 23:20:18.301+00	\N
fgz_01K3PXA1PCEK3S4RRKVGTW4W7P	country	jm	\N	\N	serzo_01K3PXA22JX07FXNJ3H4WTM2G9	\N	\N	2025-08-27 23:20:18.301+00	2025-08-27 23:20:18.301+00	\N
fgz_01K3PXA1PDJPSCW0XR45MAAM00	country	jp	\N	\N	serzo_01K3PXA22JX07FXNJ3H4WTM2G9	\N	\N	2025-08-27 23:20:18.301+00	2025-08-27 23:20:18.301+00	\N
fgz_01K3PXA1PDCBRR0VGSVJ8RK37B	country	je	\N	\N	serzo_01K3PXA22JX07FXNJ3H4WTM2G9	\N	\N	2025-08-27 23:20:18.301+00	2025-08-27 23:20:18.301+00	\N
fgz_01K3PXA1PEHJR295CXTJECJB6M	country	jo	\N	\N	serzo_01K3PXA22JX07FXNJ3H4WTM2G9	\N	\N	2025-08-27 23:20:18.301+00	2025-08-27 23:20:18.301+00	\N
fgz_01K3PXA1PFZ0YTH6MRKRR5C4JM	country	kz	\N	\N	serzo_01K3PXA22JX07FXNJ3H4WTM2G9	\N	\N	2025-08-27 23:20:18.301+00	2025-08-27 23:20:18.301+00	\N
fgz_01K3PXA1PG0TGF4ZC6HSXFW768	country	ke	\N	\N	serzo_01K3PXA22JX07FXNJ3H4WTM2G9	\N	\N	2025-08-27 23:20:18.301+00	2025-08-27 23:20:18.301+00	\N
fgz_01K3PXA1PHFW8FMJ12514SC39J	country	ki	\N	\N	serzo_01K3PXA22JX07FXNJ3H4WTM2G9	\N	\N	2025-08-27 23:20:18.301+00	2025-08-27 23:20:18.301+00	\N
fgz_01K3PXA1R1R19R25RKAQK9ZQKV	country	kp	\N	\N	serzo_01K3PXA22JX07FXNJ3H4WTM2G9	\N	\N	2025-08-27 23:20:18.301+00	2025-08-27 23:20:18.301+00	\N
fgz_01K3PXA1R2Y5GRF4HV4WQ2222Q	country	kr	\N	\N	serzo_01K3PXA22JX07FXNJ3H4WTM2G9	\N	\N	2025-08-27 23:20:18.301+00	2025-08-27 23:20:18.301+00	\N
fgz_01K3PXA1R3FZE6VSVXFHT8ZNFY	country	xk	\N	\N	serzo_01K3PXA22JX07FXNJ3H4WTM2G9	\N	\N	2025-08-27 23:20:18.301+00	2025-08-27 23:20:18.301+00	\N
fgz_01K3PXA1R3RP8X5ZKEHTJPFERX	country	kw	\N	\N	serzo_01K3PXA22JX07FXNJ3H4WTM2G9	\N	\N	2025-08-27 23:20:18.301+00	2025-08-27 23:20:18.301+00	\N
fgz_01K3PXA1R46M1T3T4ARNYRGXMV	country	kg	\N	\N	serzo_01K3PXA22JX07FXNJ3H4WTM2G9	\N	\N	2025-08-27 23:20:18.301+00	2025-08-27 23:20:18.301+00	\N
fgz_01K3PXA1R4ZV1TVSH3ZCZQEMVE	country	la	\N	\N	serzo_01K3PXA22JX07FXNJ3H4WTM2G9	\N	\N	2025-08-27 23:20:18.301+00	2025-08-27 23:20:18.301+00	\N
fgz_01K3PXA1R4HBJAM1YKPG5JS087	country	lv	\N	\N	serzo_01K3PXA22JX07FXNJ3H4WTM2G9	\N	\N	2025-08-27 23:20:18.302+00	2025-08-27 23:20:18.302+00	\N
fgz_01K3PXA1R50NRKQTJF7QQSXFMF	country	lb	\N	\N	serzo_01K3PXA22JX07FXNJ3H4WTM2G9	\N	\N	2025-08-27 23:20:18.302+00	2025-08-27 23:20:18.302+00	\N
fgz_01K3PXA1R510RGKWHDSY60HG9X	country	ls	\N	\N	serzo_01K3PXA22JX07FXNJ3H4WTM2G9	\N	\N	2025-08-27 23:20:18.302+00	2025-08-27 23:20:18.302+00	\N
fgz_01K3PXA1R5P16HZKN9X4B5CN7S	country	lr	\N	\N	serzo_01K3PXA22JX07FXNJ3H4WTM2G9	\N	\N	2025-08-27 23:20:18.302+00	2025-08-27 23:20:18.302+00	\N
fgz_01K3PXA1R6C76RK8JJ9C47A05R	country	ly	\N	\N	serzo_01K3PXA22JX07FXNJ3H4WTM2G9	\N	\N	2025-08-27 23:20:18.302+00	2025-08-27 23:20:18.302+00	\N
fgz_01K3PXA1R8FYEG58M2QX8AC9MN	country	li	\N	\N	serzo_01K3PXA22JX07FXNJ3H4WTM2G9	\N	\N	2025-08-27 23:20:18.302+00	2025-08-27 23:20:18.302+00	\N
fgz_01K3PXA1RJZS5DRKT79W5X9GJE	country	lt	\N	\N	serzo_01K3PXA22JX07FXNJ3H4WTM2G9	\N	\N	2025-08-27 23:20:18.302+00	2025-08-27 23:20:18.302+00	\N
fgz_01K3PXA1RKK8JDSSK6Z738EDHQ	country	lu	\N	\N	serzo_01K3PXA22JX07FXNJ3H4WTM2G9	\N	\N	2025-08-27 23:20:18.302+00	2025-08-27 23:20:18.302+00	\N
fgz_01K3PXA1RKZR6B0X2YNEC5ZAEQ	country	mo	\N	\N	serzo_01K3PXA22JX07FXNJ3H4WTM2G9	\N	\N	2025-08-27 23:20:18.302+00	2025-08-27 23:20:18.302+00	\N
fgz_01K3PXA1RKBWQZFAEJTDRPT6XC	country	mg	\N	\N	serzo_01K3PXA22JX07FXNJ3H4WTM2G9	\N	\N	2025-08-27 23:20:18.302+00	2025-08-27 23:20:18.302+00	\N
fgz_01K3PXA1RMQH797KJ0JKYGAMZG	country	mw	\N	\N	serzo_01K3PXA22JX07FXNJ3H4WTM2G9	\N	\N	2025-08-27 23:20:18.302+00	2025-08-27 23:20:18.302+00	\N
fgz_01K3PXA1RMCXTR9H528FRVV2FJ	country	my	\N	\N	serzo_01K3PXA22JX07FXNJ3H4WTM2G9	\N	\N	2025-08-27 23:20:18.303+00	2025-08-27 23:20:18.303+00	\N
fgz_01K3PXA1RNJ8SC18FTXFZD19E0	country	mv	\N	\N	serzo_01K3PXA22JX07FXNJ3H4WTM2G9	\N	\N	2025-08-27 23:20:18.303+00	2025-08-27 23:20:18.303+00	\N
fgz_01K3PXA1RP6HKFSSHMHH9XQ5T8	country	ml	\N	\N	serzo_01K3PXA22JX07FXNJ3H4WTM2G9	\N	\N	2025-08-27 23:20:18.303+00	2025-08-27 23:20:18.303+00	\N
fgz_01K3PXA1RP9JQRKMZF71Z0WRRE	country	mt	\N	\N	serzo_01K3PXA22JX07FXNJ3H4WTM2G9	\N	\N	2025-08-27 23:20:18.303+00	2025-08-27 23:20:18.303+00	\N
fgz_01K3PXA1RP2CTZZV3Z0ZVA9MRT	country	mh	\N	\N	serzo_01K3PXA22JX07FXNJ3H4WTM2G9	\N	\N	2025-08-27 23:20:18.303+00	2025-08-27 23:20:18.303+00	\N
fgz_01K3PXA1RPQBY2V22FF1D84DET	country	mq	\N	\N	serzo_01K3PXA22JX07FXNJ3H4WTM2G9	\N	\N	2025-08-27 23:20:18.303+00	2025-08-27 23:20:18.303+00	\N
fgz_01K3PXA1RQXMWHGFWC5HY9PQZS	country	mr	\N	\N	serzo_01K3PXA22JX07FXNJ3H4WTM2G9	\N	\N	2025-08-27 23:20:18.303+00	2025-08-27 23:20:18.303+00	\N
fgz_01K3PXA1RQ4GK0D5JP33B7H6MY	country	mu	\N	\N	serzo_01K3PXA22JX07FXNJ3H4WTM2G9	\N	\N	2025-08-27 23:20:18.303+00	2025-08-27 23:20:18.303+00	\N
fgz_01K3PXA1S2TFJGRAW42S7DSN3Q	country	yt	\N	\N	serzo_01K3PXA22JX07FXNJ3H4WTM2G9	\N	\N	2025-08-27 23:20:18.303+00	2025-08-27 23:20:18.303+00	\N
fgz_01K3PXA1S4NP05Y3BJTZ680S37	country	mx	\N	\N	serzo_01K3PXA22JX07FXNJ3H4WTM2G9	\N	\N	2025-08-27 23:20:18.303+00	2025-08-27 23:20:18.303+00	\N
fgz_01K3PXA1S5Y6HA7STHHFDC6DEF	country	fm	\N	\N	serzo_01K3PXA22JX07FXNJ3H4WTM2G9	\N	\N	2025-08-27 23:20:18.303+00	2025-08-27 23:20:18.303+00	\N
fgz_01K3PXA1S74DWV57MQR857F24D	country	md	\N	\N	serzo_01K3PXA22JX07FXNJ3H4WTM2G9	\N	\N	2025-08-27 23:20:18.303+00	2025-08-27 23:20:18.303+00	\N
fgz_01K3PXA1S8JBMZRKCMEG415KCW	country	mc	\N	\N	serzo_01K3PXA22JX07FXNJ3H4WTM2G9	\N	\N	2025-08-27 23:20:18.303+00	2025-08-27 23:20:18.303+00	\N
fgz_01K3PXA1SJM02B09AJ3G5JP0S0	country	mn	\N	\N	serzo_01K3PXA22JX07FXNJ3H4WTM2G9	\N	\N	2025-08-27 23:20:18.303+00	2025-08-27 23:20:18.303+00	\N
fgz_01K3PXA1SJSCYSTNN42Q1RY2EM	country	me	\N	\N	serzo_01K3PXA22JX07FXNJ3H4WTM2G9	\N	\N	2025-08-27 23:20:18.303+00	2025-08-27 23:20:18.303+00	\N
fgz_01K3PXA1SKNP88V9EBVR9PPD3C	country	ms	\N	\N	serzo_01K3PXA22JX07FXNJ3H4WTM2G9	\N	\N	2025-08-27 23:20:18.303+00	2025-08-27 23:20:18.303+00	\N
fgz_01K3PXA1SM5234FX9FG2MHA06D	country	ma	\N	\N	serzo_01K3PXA22JX07FXNJ3H4WTM2G9	\N	\N	2025-08-27 23:20:18.303+00	2025-08-27 23:20:18.303+00	\N
fgz_01K3PXA1SN2BAJW18J5HVZN27G	country	mz	\N	\N	serzo_01K3PXA22JX07FXNJ3H4WTM2G9	\N	\N	2025-08-27 23:20:18.303+00	2025-08-27 23:20:18.303+00	\N
fgz_01K3PXA1TG9KYX532RKG1V55SE	country	mm	\N	\N	serzo_01K3PXA22JX07FXNJ3H4WTM2G9	\N	\N	2025-08-27 23:20:18.303+00	2025-08-27 23:20:18.303+00	\N
fgz_01K3PXA1TJY9NKC39CRHX3RZ3F	country	na	\N	\N	serzo_01K3PXA22JX07FXNJ3H4WTM2G9	\N	\N	2025-08-27 23:20:18.303+00	2025-08-27 23:20:18.303+00	\N
fgz_01K3PXA1TKVXN9SX1ZQGJVBV29	country	nr	\N	\N	serzo_01K3PXA22JX07FXNJ3H4WTM2G9	\N	\N	2025-08-27 23:20:18.303+00	2025-08-27 23:20:18.303+00	\N
fgz_01K3PXA1TMF7K7YVW1Z6D1S0YE	country	np	\N	\N	serzo_01K3PXA22JX07FXNJ3H4WTM2G9	\N	\N	2025-08-27 23:20:18.303+00	2025-08-27 23:20:18.303+00	\N
fgz_01K3PXA1TNQT45D7NJBKKZ82PC	country	nl	\N	\N	serzo_01K3PXA22JX07FXNJ3H4WTM2G9	\N	\N	2025-08-27 23:20:18.303+00	2025-08-27 23:20:18.303+00	\N
fgz_01K3PXA1TNWZP84EVWF868BW5A	country	nc	\N	\N	serzo_01K3PXA22JX07FXNJ3H4WTM2G9	\N	\N	2025-08-27 23:20:18.303+00	2025-08-27 23:20:18.303+00	\N
fgz_01K3PXA1TN55GBPGQQ6WZ6ZDEG	country	nz	\N	\N	serzo_01K3PXA22JX07FXNJ3H4WTM2G9	\N	\N	2025-08-27 23:20:18.303+00	2025-08-27 23:20:18.303+00	\N
fgz_01K3PXA1TPK3GHGT6GJN3MX5SY	country	ni	\N	\N	serzo_01K3PXA22JX07FXNJ3H4WTM2G9	\N	\N	2025-08-27 23:20:18.303+00	2025-08-27 23:20:18.303+00	\N
fgz_01K3PXA1TPCCFM5SX4MWYB2FQ5	country	ne	\N	\N	serzo_01K3PXA22JX07FXNJ3H4WTM2G9	\N	\N	2025-08-27 23:20:18.304+00	2025-08-27 23:20:18.304+00	\N
fgz_01K3PXA1TPDRNF4YRZR09G2T92	country	ng	\N	\N	serzo_01K3PXA22JX07FXNJ3H4WTM2G9	\N	\N	2025-08-27 23:20:18.304+00	2025-08-27 23:20:18.304+00	\N
fgz_01K3PXA1TQBQ0G27CDJ3MDAZNZ	country	nu	\N	\N	serzo_01K3PXA22JX07FXNJ3H4WTM2G9	\N	\N	2025-08-27 23:20:18.304+00	2025-08-27 23:20:18.304+00	\N
fgz_01K3PXA1VJGA86X8TEWQHMPXH8	country	nf	\N	\N	serzo_01K3PXA22JX07FXNJ3H4WTM2G9	\N	\N	2025-08-27 23:20:18.304+00	2025-08-27 23:20:18.304+00	\N
fgz_01K3PXA1VJA8MWQY5901PYBXC5	country	mk	\N	\N	serzo_01K3PXA22JX07FXNJ3H4WTM2G9	\N	\N	2025-08-27 23:20:18.304+00	2025-08-27 23:20:18.304+00	\N
fgz_01K3PXA1VKPMF4RSK4RD11Y6MC	country	mp	\N	\N	serzo_01K3PXA22JX07FXNJ3H4WTM2G9	\N	\N	2025-08-27 23:20:18.304+00	2025-08-27 23:20:18.304+00	\N
fgz_01K3PXA1VMVRFF7B6NR2RD59AD	country	no	\N	\N	serzo_01K3PXA22JX07FXNJ3H4WTM2G9	\N	\N	2025-08-27 23:20:18.304+00	2025-08-27 23:20:18.304+00	\N
fgz_01K3PXA1VN312HJCQK1HYV45CV	country	om	\N	\N	serzo_01K3PXA22JX07FXNJ3H4WTM2G9	\N	\N	2025-08-27 23:20:18.304+00	2025-08-27 23:20:18.304+00	\N
fgz_01K3PXA1VN8V3F3F351A899PZB	country	pk	\N	\N	serzo_01K3PXA22JX07FXNJ3H4WTM2G9	\N	\N	2025-08-27 23:20:18.304+00	2025-08-27 23:20:18.304+00	\N
fgz_01K3PXA1VPC9GPEYAP3VKA9YPA	country	pw	\N	\N	serzo_01K3PXA22JX07FXNJ3H4WTM2G9	\N	\N	2025-08-27 23:20:18.304+00	2025-08-27 23:20:18.304+00	\N
fgz_01K3PXA1VPDQ87S672SSWFP0B5	country	ps	\N	\N	serzo_01K3PXA22JX07FXNJ3H4WTM2G9	\N	\N	2025-08-27 23:20:18.304+00	2025-08-27 23:20:18.304+00	\N
fgz_01K3PXA1VPH01C8N4K7PM39SWR	country	pa	\N	\N	serzo_01K3PXA22JX07FXNJ3H4WTM2G9	\N	\N	2025-08-27 23:20:18.304+00	2025-08-27 23:20:18.304+00	\N
fgz_01K3PXA1VQ7YJ0XPZVED01N2C2	country	pg	\N	\N	serzo_01K3PXA22JX07FXNJ3H4WTM2G9	\N	\N	2025-08-27 23:20:18.304+00	2025-08-27 23:20:18.304+00	\N
fgz_01K3PXA1VRJTKXR0HMAHQQRE2M	country	py	\N	\N	serzo_01K3PXA22JX07FXNJ3H4WTM2G9	\N	\N	2025-08-27 23:20:18.304+00	2025-08-27 23:20:18.304+00	\N
fgz_01K3PXA1VSQS35ZAY1BX8RJ6R8	country	pe	\N	\N	serzo_01K3PXA22JX07FXNJ3H4WTM2G9	\N	\N	2025-08-27 23:20:18.304+00	2025-08-27 23:20:18.304+00	\N
fgz_01K3PXA1W4G53JTYS8WXSZX0ZC	country	ph	\N	\N	serzo_01K3PXA22JX07FXNJ3H4WTM2G9	\N	\N	2025-08-27 23:20:18.304+00	2025-08-27 23:20:18.304+00	\N
fgz_01K3PXA1W896V3S3NHG1VV2K6G	country	pn	\N	\N	serzo_01K3PXA22JX07FXNJ3H4WTM2G9	\N	\N	2025-08-27 23:20:18.304+00	2025-08-27 23:20:18.304+00	\N
fgz_01K3PXA1W9NW4MW23QB4QTR1Q7	country	pl	\N	\N	serzo_01K3PXA22JX07FXNJ3H4WTM2G9	\N	\N	2025-08-27 23:20:18.304+00	2025-08-27 23:20:18.304+00	\N
fgz_01K3PXA1W985H32F0DH6SHD9RH	country	pt	\N	\N	serzo_01K3PXA22JX07FXNJ3H4WTM2G9	\N	\N	2025-08-27 23:20:18.304+00	2025-08-27 23:20:18.304+00	\N
fgz_01K3PXA1W92E6SS0GM2AHTVCFS	country	pr	\N	\N	serzo_01K3PXA22JX07FXNJ3H4WTM2G9	\N	\N	2025-08-27 23:20:18.304+00	2025-08-27 23:20:18.304+00	\N
fgz_01K3PXA1WAAT6X47CFFKYW1786	country	qa	\N	\N	serzo_01K3PXA22JX07FXNJ3H4WTM2G9	\N	\N	2025-08-27 23:20:18.304+00	2025-08-27 23:20:18.304+00	\N
fgz_01K3PXA1WEKHPNAJGRTB5MKEPK	country	re	\N	\N	serzo_01K3PXA22JX07FXNJ3H4WTM2G9	\N	\N	2025-08-27 23:20:18.304+00	2025-08-27 23:20:18.304+00	\N
fgz_01K3PXA1WFXMRA49DYHDSVMG9Y	country	ro	\N	\N	serzo_01K3PXA22JX07FXNJ3H4WTM2G9	\N	\N	2025-08-27 23:20:18.304+00	2025-08-27 23:20:18.304+00	\N
fgz_01K3PXA1WFX8NNJ7F5M43P70DE	country	ru	\N	\N	serzo_01K3PXA22JX07FXNJ3H4WTM2G9	\N	\N	2025-08-27 23:20:18.304+00	2025-08-27 23:20:18.304+00	\N
fgz_01K3PXA1WMKE2PVP859RE0WEDA	country	rw	\N	\N	serzo_01K3PXA22JX07FXNJ3H4WTM2G9	\N	\N	2025-08-27 23:20:18.304+00	2025-08-27 23:20:18.304+00	\N
fgz_01K3PXA1WMJKC167R3QC1AX0KZ	country	bl	\N	\N	serzo_01K3PXA22JX07FXNJ3H4WTM2G9	\N	\N	2025-08-27 23:20:18.304+00	2025-08-27 23:20:18.304+00	\N
fgz_01K3PXA1WNYR73TCKPSKPW490M	country	sh	\N	\N	serzo_01K3PXA22JX07FXNJ3H4WTM2G9	\N	\N	2025-08-27 23:20:18.304+00	2025-08-27 23:20:18.304+00	\N
fgz_01K3PXA1WQSKHFXJW0FCB94ANS	country	kn	\N	\N	serzo_01K3PXA22JX07FXNJ3H4WTM2G9	\N	\N	2025-08-27 23:20:18.305+00	2025-08-27 23:20:18.305+00	\N
fgz_01K3PXA1WSET2Z5RG87A3PEXB0	country	lc	\N	\N	serzo_01K3PXA22JX07FXNJ3H4WTM2G9	\N	\N	2025-08-27 23:20:18.305+00	2025-08-27 23:20:18.305+00	\N
fgz_01K3PXA1X45K3VHYN5HT951WFG	country	mf	\N	\N	serzo_01K3PXA22JX07FXNJ3H4WTM2G9	\N	\N	2025-08-27 23:20:18.305+00	2025-08-27 23:20:18.305+00	\N
fgz_01K3PXA1X4Z297CF33YGYKHV4G	country	pm	\N	\N	serzo_01K3PXA22JX07FXNJ3H4WTM2G9	\N	\N	2025-08-27 23:20:18.305+00	2025-08-27 23:20:18.305+00	\N
fgz_01K3PXA1X5NVBQAGYQRSDQ75PA	country	vc	\N	\N	serzo_01K3PXA22JX07FXNJ3H4WTM2G9	\N	\N	2025-08-27 23:20:18.305+00	2025-08-27 23:20:18.305+00	\N
fgz_01K3PXA1X582XJ56Q4K1G9S9NF	country	ws	\N	\N	serzo_01K3PXA22JX07FXNJ3H4WTM2G9	\N	\N	2025-08-27 23:20:18.305+00	2025-08-27 23:20:18.305+00	\N
fgz_01K3PXA1X9FBPA9TR8KPQM6HDF	country	sm	\N	\N	serzo_01K3PXA22JX07FXNJ3H4WTM2G9	\N	\N	2025-08-27 23:20:18.305+00	2025-08-27 23:20:18.305+00	\N
fgz_01K3PXA1XMQ8AYCFEGP9RHNM0Y	country	st	\N	\N	serzo_01K3PXA22JX07FXNJ3H4WTM2G9	\N	\N	2025-08-27 23:20:18.305+00	2025-08-27 23:20:18.305+00	\N
fgz_01K3PXA1XN8DF16X4CCPEZKK1Q	country	sa	\N	\N	serzo_01K3PXA22JX07FXNJ3H4WTM2G9	\N	\N	2025-08-27 23:20:18.305+00	2025-08-27 23:20:18.305+00	\N
fgz_01K3PXA1XP9B3KDT1RCXCP38F0	country	sn	\N	\N	serzo_01K3PXA22JX07FXNJ3H4WTM2G9	\N	\N	2025-08-27 23:20:18.305+00	2025-08-27 23:20:18.305+00	\N
fgz_01K3PXA1XPPC073G6P7Z3E6ZKP	country	rs	\N	\N	serzo_01K3PXA22JX07FXNJ3H4WTM2G9	\N	\N	2025-08-27 23:20:18.305+00	2025-08-27 23:20:18.305+00	\N
fgz_01K3PXA1XQB5WQFKKM7PGJM7F4	country	sc	\N	\N	serzo_01K3PXA22JX07FXNJ3H4WTM2G9	\N	\N	2025-08-27 23:20:18.305+00	2025-08-27 23:20:18.305+00	\N
fgz_01K3PXA1XQ46SCB72NV37P6ZC8	country	sl	\N	\N	serzo_01K3PXA22JX07FXNJ3H4WTM2G9	\N	\N	2025-08-27 23:20:18.305+00	2025-08-27 23:20:18.305+00	\N
fgz_01K3PXA1Y0AT66TGD8QTDN5PAY	country	sg	\N	\N	serzo_01K3PXA22JX07FXNJ3H4WTM2G9	\N	\N	2025-08-27 23:20:18.305+00	2025-08-27 23:20:18.305+00	\N
fgz_01K3PXA1Y1VF84BF3YKF2GCJJP	country	sx	\N	\N	serzo_01K3PXA22JX07FXNJ3H4WTM2G9	\N	\N	2025-08-27 23:20:18.305+00	2025-08-27 23:20:18.305+00	\N
fgz_01K3PXA1Y36MT6G930TMTQZJF1	country	sk	\N	\N	serzo_01K3PXA22JX07FXNJ3H4WTM2G9	\N	\N	2025-08-27 23:20:18.305+00	2025-08-27 23:20:18.305+00	\N
fgz_01K3PXA1Y9Q71KTGWQE8Y80FKM	country	si	\N	\N	serzo_01K3PXA22JX07FXNJ3H4WTM2G9	\N	\N	2025-08-27 23:20:18.305+00	2025-08-27 23:20:18.305+00	\N
fgz_01K3PXA1YH51D3V47F2XXF0VV9	country	sb	\N	\N	serzo_01K3PXA22JX07FXNJ3H4WTM2G9	\N	\N	2025-08-27 23:20:18.306+00	2025-08-27 23:20:18.306+00	\N
fgz_01K3PXA1YKJM0X0ZBFBQ163MXK	country	so	\N	\N	serzo_01K3PXA22JX07FXNJ3H4WTM2G9	\N	\N	2025-08-27 23:20:18.306+00	2025-08-27 23:20:18.306+00	\N
fgz_01K3PXA1YNBR5495FDTJ956SCT	country	za	\N	\N	serzo_01K3PXA22JX07FXNJ3H4WTM2G9	\N	\N	2025-08-27 23:20:18.306+00	2025-08-27 23:20:18.306+00	\N
fgz_01K3PXA1YQKDHX6AHCFQE389TG	country	gs	\N	\N	serzo_01K3PXA22JX07FXNJ3H4WTM2G9	\N	\N	2025-08-27 23:20:18.306+00	2025-08-27 23:20:18.306+00	\N
fgz_01K3PXA1YSDC5EHRDX70ZF81NS	country	ss	\N	\N	serzo_01K3PXA22JX07FXNJ3H4WTM2G9	\N	\N	2025-08-27 23:20:18.306+00	2025-08-27 23:20:18.306+00	\N
fgz_01K3PXA1Z3H4XSZEC8F8649M6J	country	es	\N	\N	serzo_01K3PXA22JX07FXNJ3H4WTM2G9	\N	\N	2025-08-27 23:20:18.306+00	2025-08-27 23:20:18.306+00	\N
fgz_01K3PXA1ZRMFRYVW7H2X3Y6JD0	country	lk	\N	\N	serzo_01K3PXA22JX07FXNJ3H4WTM2G9	\N	\N	2025-08-27 23:20:18.353+00	2025-08-27 23:20:18.353+00	\N
fgz_01K3PXA1ZSKRARY459QPDMFJ46	country	sd	\N	\N	serzo_01K3PXA22JX07FXNJ3H4WTM2G9	\N	\N	2025-08-27 23:20:18.354+00	2025-08-27 23:20:18.354+00	\N
fgz_01K3PXA1ZTF8R88P4N32W5ZZ5J	country	sr	\N	\N	serzo_01K3PXA22JX07FXNJ3H4WTM2G9	\N	\N	2025-08-27 23:20:18.354+00	2025-08-27 23:20:18.354+00	\N
fgz_01K3PXA1ZVJ546C80HB851BXCE	country	sj	\N	\N	serzo_01K3PXA22JX07FXNJ3H4WTM2G9	\N	\N	2025-08-27 23:20:18.354+00	2025-08-27 23:20:18.354+00	\N
fgz_01K3PXA1ZW5E2Z06WDGCQEMWTT	country	sz	\N	\N	serzo_01K3PXA22JX07FXNJ3H4WTM2G9	\N	\N	2025-08-27 23:20:18.354+00	2025-08-27 23:20:18.354+00	\N
fgz_01K3PXA1ZWQBBFBGJ1XV1YVWFT	country	se	\N	\N	serzo_01K3PXA22JX07FXNJ3H4WTM2G9	\N	\N	2025-08-27 23:20:18.354+00	2025-08-27 23:20:18.354+00	\N
fgz_01K3PXA1ZX96DYVY422RF0W7XA	country	ch	\N	\N	serzo_01K3PXA22JX07FXNJ3H4WTM2G9	\N	\N	2025-08-27 23:20:18.354+00	2025-08-27 23:20:18.354+00	\N
fgz_01K3PXA202805HP29E4HMBBAFD	country	sy	\N	\N	serzo_01K3PXA22JX07FXNJ3H4WTM2G9	\N	\N	2025-08-27 23:20:18.354+00	2025-08-27 23:20:18.354+00	\N
fgz_01K3PXA20459GB7WZ0KJ1D1G86	country	tw	\N	\N	serzo_01K3PXA22JX07FXNJ3H4WTM2G9	\N	\N	2025-08-27 23:20:18.354+00	2025-08-27 23:20:18.354+00	\N
fgz_01K3PXA204WC8XREM9Y9127DV7	country	tj	\N	\N	serzo_01K3PXA22JX07FXNJ3H4WTM2G9	\N	\N	2025-08-27 23:20:18.354+00	2025-08-27 23:20:18.354+00	\N
fgz_01K3PXA205X5BMC1JAAEVJKS07	country	tz	\N	\N	serzo_01K3PXA22JX07FXNJ3H4WTM2G9	\N	\N	2025-08-27 23:20:18.354+00	2025-08-27 23:20:18.354+00	\N
fgz_01K3PXA206F4NMMCDB08Z1EXN8	country	th	\N	\N	serzo_01K3PXA22JX07FXNJ3H4WTM2G9	\N	\N	2025-08-27 23:20:18.354+00	2025-08-27 23:20:18.354+00	\N
fgz_01K3PXA20794TF7B8H823E5XQX	country	tl	\N	\N	serzo_01K3PXA22JX07FXNJ3H4WTM2G9	\N	\N	2025-08-27 23:20:18.354+00	2025-08-27 23:20:18.354+00	\N
fgz_01K3PXA207EPVRAX8S33VMJW30	country	tg	\N	\N	serzo_01K3PXA22JX07FXNJ3H4WTM2G9	\N	\N	2025-08-27 23:20:18.354+00	2025-08-27 23:20:18.354+00	\N
fgz_01K3PXA20GAAS70RBV16MZY4S4	country	tk	\N	\N	serzo_01K3PXA22JX07FXNJ3H4WTM2G9	\N	\N	2025-08-27 23:20:18.354+00	2025-08-27 23:20:18.354+00	\N
fgz_01K3PXA20M3R69FR2AMRJV6AHN	country	to	\N	\N	serzo_01K3PXA22JX07FXNJ3H4WTM2G9	\N	\N	2025-08-27 23:20:18.354+00	2025-08-27 23:20:18.354+00	\N
fgz_01K3PXA20MY050BM6SH04P3NHS	country	tt	\N	\N	serzo_01K3PXA22JX07FXNJ3H4WTM2G9	\N	\N	2025-08-27 23:20:18.354+00	2025-08-27 23:20:18.354+00	\N
fgz_01K3PXA20N8S426J3SB4FHDGAX	country	tn	\N	\N	serzo_01K3PXA22JX07FXNJ3H4WTM2G9	\N	\N	2025-08-27 23:20:18.365+00	2025-08-27 23:20:18.365+00	\N
fgz_01K3PXA210BHCHP409H2C5X5CV	country	tr	\N	\N	serzo_01K3PXA22JX07FXNJ3H4WTM2G9	\N	\N	2025-08-27 23:20:18.365+00	2025-08-27 23:20:18.365+00	\N
fgz_01K3PXA211T9870WC884BYAT8X	country	tm	\N	\N	serzo_01K3PXA22JX07FXNJ3H4WTM2G9	\N	\N	2025-08-27 23:20:18.365+00	2025-08-27 23:20:18.365+00	\N
fgz_01K3PXA212WHEKJJA88NBK6EPR	country	tc	\N	\N	serzo_01K3PXA22JX07FXNJ3H4WTM2G9	\N	\N	2025-08-27 23:20:18.365+00	2025-08-27 23:20:18.365+00	\N
fgz_01K3PXA214WMSGXR811931RWXZ	country	tv	\N	\N	serzo_01K3PXA22JX07FXNJ3H4WTM2G9	\N	\N	2025-08-27 23:20:18.365+00	2025-08-27 23:20:18.365+00	\N
fgz_01K3PXA2157HHDQ1AWQQHFQZN5	country	ug	\N	\N	serzo_01K3PXA22JX07FXNJ3H4WTM2G9	\N	\N	2025-08-27 23:20:18.365+00	2025-08-27 23:20:18.365+00	\N
fgz_01K3PXA215W7VBSSEF4QV4P7S5	country	ua	\N	\N	serzo_01K3PXA22JX07FXNJ3H4WTM2G9	\N	\N	2025-08-27 23:20:18.365+00	2025-08-27 23:20:18.365+00	\N
fgz_01K3PXA215YG752ZX2TTEQJSB5	country	ae	\N	\N	serzo_01K3PXA22JX07FXNJ3H4WTM2G9	\N	\N	2025-08-27 23:20:18.365+00	2025-08-27 23:20:18.365+00	\N
fgz_01K3PXA216CPCQ3YXA8B452T37	country	gb	\N	\N	serzo_01K3PXA22JX07FXNJ3H4WTM2G9	\N	\N	2025-08-27 23:20:18.365+00	2025-08-27 23:20:18.365+00	\N
fgz_01K3PXA216B6TBN23R1YJQJ50H	country	us	\N	\N	serzo_01K3PXA22JX07FXNJ3H4WTM2G9	\N	\N	2025-08-27 23:20:18.365+00	2025-08-27 23:20:18.365+00	\N
fgz_01K3PXA21GVZ67VXBRY3CGXHNK	country	um	\N	\N	serzo_01K3PXA22JX07FXNJ3H4WTM2G9	\N	\N	2025-08-27 23:20:18.365+00	2025-08-27 23:20:18.365+00	\N
fgz_01K3PXA21HQFEJJEMHS0D2WV49	country	uy	\N	\N	serzo_01K3PXA22JX07FXNJ3H4WTM2G9	\N	\N	2025-08-27 23:20:18.365+00	2025-08-27 23:20:18.365+00	\N
fgz_01K3PXA21MJVA6MKJZGG110SDV	country	uz	\N	\N	serzo_01K3PXA22JX07FXNJ3H4WTM2G9	\N	\N	2025-08-27 23:20:18.365+00	2025-08-27 23:20:18.365+00	\N
fgz_01K3PXA21N6YTSTVN5TP3SYVMV	country	vu	\N	\N	serzo_01K3PXA22JX07FXNJ3H4WTM2G9	\N	\N	2025-08-27 23:20:18.365+00	2025-08-27 23:20:18.365+00	\N
fgz_01K3PXA21NKS0P1X9JRES8CFP2	country	ve	\N	\N	serzo_01K3PXA22JX07FXNJ3H4WTM2G9	\N	\N	2025-08-27 23:20:18.365+00	2025-08-27 23:20:18.365+00	\N
fgz_01K3PXA21PP0KS697AJBAEN385	country	vn	\N	\N	serzo_01K3PXA22JX07FXNJ3H4WTM2G9	\N	\N	2025-08-27 23:20:18.365+00	2025-08-27 23:20:18.365+00	\N
fgz_01K3PXA21P10CYJK3WYGG64TAK	country	vg	\N	\N	serzo_01K3PXA22JX07FXNJ3H4WTM2G9	\N	\N	2025-08-27 23:20:18.365+00	2025-08-27 23:20:18.366+00	\N
fgz_01K3PXA21SKBH8YEG4VTVJ2N45	country	vi	\N	\N	serzo_01K3PXA22JX07FXNJ3H4WTM2G9	\N	\N	2025-08-27 23:20:18.366+00	2025-08-27 23:20:18.366+00	\N
fgz_01K3PXA229PWS309JGSWG7FXF2	country	wf	\N	\N	serzo_01K3PXA22JX07FXNJ3H4WTM2G9	\N	\N	2025-08-27 23:20:18.366+00	2025-08-27 23:20:18.366+00	\N
fgz_01K3PXA22AJYY2DYBKZNBR47QD	country	eh	\N	\N	serzo_01K3PXA22JX07FXNJ3H4WTM2G9	\N	\N	2025-08-27 23:20:18.366+00	2025-08-27 23:20:18.366+00	\N
fgz_01K3PXA22AYASA5T55T1737SNN	country	ye	\N	\N	serzo_01K3PXA22JX07FXNJ3H4WTM2G9	\N	\N	2025-08-27 23:20:18.366+00	2025-08-27 23:20:18.366+00	\N
fgz_01K3PXA22AFDBCF6999YHF7GVT	country	zm	\N	\N	serzo_01K3PXA22JX07FXNJ3H4WTM2G9	\N	\N	2025-08-27 23:20:18.366+00	2025-08-27 23:20:18.366+00	\N
fgz_01K3PXA22BZBPHGW18573654WQ	country	zw	\N	\N	serzo_01K3PXA22JX07FXNJ3H4WTM2G9	\N	\N	2025-08-27 23:20:18.366+00	2025-08-27 23:20:18.366+00	\N
fgz_01K3PXA22BP7H63P865114VXEA	country	ax	\N	\N	serzo_01K3PXA22JX07FXNJ3H4WTM2G9	\N	\N	2025-08-27 23:20:18.366+00	2025-08-27 23:20:18.366+00	\N
fgz_01K3K0A2R4MD1RRQN9MJ8ZFRBY	country	at	\N	\N	serzo_01K3K0A2V1RF9QZ3W3D1JPEQXQ	\N	\N	2025-08-26 10:55:47.061+00	2025-08-28 11:55:03.149+00	2025-08-28 11:55:03.082+00
fgz_01K3K0A2R5G1XTNM2Y7NYC2NCF	country	be	\N	\N	serzo_01K3K0A2V1RF9QZ3W3D1JPEQXQ	\N	\N	2025-08-26 10:55:47.08+00	2025-08-28 11:55:03.149+00	2025-08-28 11:55:03.082+00
fgz_01K3K0A2R6DHAE7NWVDK603SNW	country	bg	\N	\N	serzo_01K3K0A2V1RF9QZ3W3D1JPEQXQ	\N	\N	2025-08-26 10:55:47.081+00	2025-08-28 11:55:03.149+00	2025-08-28 11:55:03.082+00
fgz_01K3K0A2R7M42E8RETRM5NT1DC	country	hr	\N	\N	serzo_01K3K0A2V1RF9QZ3W3D1JPEQXQ	\N	\N	2025-08-26 10:55:47.081+00	2025-08-28 11:55:03.15+00	2025-08-28 11:55:03.082+00
fgz_01K3K0A2S1PHKW568VNWBDHJKZ	country	dk	\N	\N	serzo_01K3K0A2V1RF9QZ3W3D1JPEQXQ	\N	\N	2025-08-26 10:55:47.081+00	2025-08-28 11:55:03.15+00	2025-08-28 11:55:03.082+00
fgz_01K3K0A2S7V25XBT0K40XZ17KA	country	ee	\N	\N	serzo_01K3K0A2V1RF9QZ3W3D1JPEQXQ	\N	\N	2025-08-26 10:55:47.089+00	2025-08-28 11:55:03.15+00	2025-08-28 11:55:03.082+00
fgz_01K3K0A2STR1AR95YZBZ3V3DRW	country	fi	\N	\N	serzo_01K3K0A2V1RF9QZ3W3D1JPEQXQ	\N	\N	2025-08-26 10:55:47.09+00	2025-08-28 11:55:03.151+00	2025-08-28 11:55:03.082+00
fgz_01K3K0A2SV2D5C57STSKMNM1Y9	country	fr	\N	\N	serzo_01K3K0A2V1RF9QZ3W3D1JPEQXQ	\N	\N	2025-08-26 10:55:47.09+00	2025-08-28 11:55:03.151+00	2025-08-28 11:55:03.082+00
fgz_01K3K0A2SWDBQPBJK141FQXQ09	country	de	\N	\N	serzo_01K3K0A2V1RF9QZ3W3D1JPEQXQ	\N	\N	2025-08-26 10:55:47.09+00	2025-08-28 11:55:03.151+00	2025-08-28 11:55:03.082+00
fgz_01K3K0A2T9QG0V26F3355DH214	country	gr	\N	\N	serzo_01K3K0A2V1RF9QZ3W3D1JPEQXQ	\N	\N	2025-08-26 10:55:47.09+00	2025-08-28 11:55:03.151+00	2025-08-28 11:55:03.082+00
fgz_01K3K0A2TAX887CHNRD5PMJ2XC	country	ie	\N	\N	serzo_01K3K0A2V1RF9QZ3W3D1JPEQXQ	\N	\N	2025-08-26 10:55:47.091+00	2025-08-28 11:55:03.152+00	2025-08-28 11:55:03.082+00
fgz_01K3K0A2TA8FN9P56AEJPA5TD8	country	it	\N	\N	serzo_01K3K0A2V1RF9QZ3W3D1JPEQXQ	\N	\N	2025-08-26 10:55:47.091+00	2025-08-28 11:55:03.152+00	2025-08-28 11:55:03.082+00
fgz_01K3K0A2TBJ5KZGHNHB5TD0E00	country	xk	\N	\N	serzo_01K3K0A2V1RF9QZ3W3D1JPEQXQ	\N	\N	2025-08-26 10:55:47.091+00	2025-08-28 11:55:03.152+00	2025-08-28 11:55:03.082+00
fgz_01K3K0A2TC00ARFVNKZDDCMBFK	country	lv	\N	\N	serzo_01K3K0A2V1RF9QZ3W3D1JPEQXQ	\N	\N	2025-08-26 10:55:47.091+00	2025-08-28 11:55:03.153+00	2025-08-28 11:55:03.082+00
fgz_01K3K0A2TCNQPN34EHN0KVX014	country	md	\N	\N	serzo_01K3K0A2V1RF9QZ3W3D1JPEQXQ	\N	\N	2025-08-26 10:55:47.092+00	2025-08-28 11:55:03.153+00	2025-08-28 11:55:03.082+00
fgz_01K3K0A2TDXDDES14T21MXWAJ9	country	nl	\N	\N	serzo_01K3K0A2V1RF9QZ3W3D1JPEQXQ	\N	\N	2025-08-26 10:55:47.092+00	2025-08-28 11:55:03.153+00	2025-08-28 11:55:03.082+00
fgz_01K3K0A2TD26JJS6Y0PRM95JSC	country	pl	\N	\N	serzo_01K3K0A2V1RF9QZ3W3D1JPEQXQ	\N	\N	2025-08-26 10:55:47.092+00	2025-08-28 11:55:03.153+00	2025-08-28 11:55:03.082+00
fgz_01K3K0A2TE0YH138PK36PHZ21V	country	ro	\N	\N	serzo_01K3K0A2V1RF9QZ3W3D1JPEQXQ	\N	\N	2025-08-26 10:55:47.092+00	2025-08-28 11:55:03.153+00	2025-08-28 11:55:03.082+00
fgz_01K3K0A2TZ74FA4ZSC4QKQWK1P	country	ua	\N	\N	serzo_01K3K0A2V1RF9QZ3W3D1JPEQXQ	\N	\N	2025-08-26 10:55:47.092+00	2025-08-28 11:55:03.153+00	2025-08-28 11:55:03.082+00
fgz_01K3K0A2V0XNBYBJEA9V0W6W9K	country	gb	\N	\N	serzo_01K3K0A2V1RF9QZ3W3D1JPEQXQ	\N	\N	2025-08-26 10:55:47.092+00	2025-08-28 11:55:03.153+00	2025-08-28 11:55:03.082+00
fgz_01K3K0DZZ97S4S0BV5PM3G4K85	country	at	\N	\N	serzo_01K3K0E007ZTCDZWF3MZA0QSBM	\N	\N	2025-08-26 10:57:55.222+00	2025-08-28 11:55:03.257+00	2025-08-28 11:55:03.082+00
fgz_01K3K0DZZBG3MSTP46Q4CSQXTD	country	hr	\N	\N	serzo_01K3K0E007ZTCDZWF3MZA0QSBM	\N	\N	2025-08-26 10:57:55.223+00	2025-08-28 11:55:03.258+00	2025-08-28 11:55:03.082+00
fgz_01K3K0DZZBQ8M9DKD4SGP24TB7	country	ee	\N	\N	serzo_01K3K0E007ZTCDZWF3MZA0QSBM	\N	\N	2025-08-26 10:57:55.223+00	2025-08-28 11:55:03.258+00	2025-08-28 11:55:03.082+00
fgz_01K3K0DZZDD21Q3QFQ7TR3W1KH	country	fi	\N	\N	serzo_01K3K0E007ZTCDZWF3MZA0QSBM	\N	\N	2025-08-26 10:57:55.223+00	2025-08-28 11:55:03.259+00	2025-08-28 11:55:03.082+00
fgz_01K3K0DZZP0MDMTB291GHRVG3S	country	ie	\N	\N	serzo_01K3K0E007ZTCDZWF3MZA0QSBM	\N	\N	2025-08-26 10:57:55.223+00	2025-08-28 11:55:03.259+00	2025-08-28 11:55:03.082+00
fgz_01K3K0DZZPW8S3VH5K5YVT4T1G	country	nl	\N	\N	serzo_01K3K0E007ZTCDZWF3MZA0QSBM	\N	\N	2025-08-26 10:57:55.223+00	2025-08-28 11:55:03.26+00	2025-08-28 11:55:03.082+00
fgz_01K3K0DZZRGE32553R2CG26T9K	country	pl	\N	\N	serzo_01K3K0E007ZTCDZWF3MZA0QSBM	\N	\N	2025-08-26 10:57:55.223+00	2025-08-28 11:55:03.26+00	2025-08-28 11:55:03.082+00
fgz_01K3K0DZZTB0JKE7ZCV3M9SWSW	country	ua	\N	\N	serzo_01K3K0E007ZTCDZWF3MZA0QSBM	\N	\N	2025-08-26 10:57:55.223+00	2025-08-28 11:55:03.26+00	2025-08-28 11:55:03.082+00
fgz_01K3K0E0055G5XRA3ZCCWX81DS	country	gb	\N	\N	serzo_01K3K0E007ZTCDZWF3MZA0QSBM	\N	\N	2025-08-26 10:57:55.223+00	2025-08-28 11:55:03.26+00	2025-08-28 11:55:03.082+00
\.


--
-- Data for Name: image; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.image (id, url, metadata, created_at, updated_at, deleted_at, rank, product_id) FROM stdin;
img_01K3K2M81X2S9K9G4HVF62MRVA	http://localhost:9000/static/1756208176963-spider-net-vector-background-260nw-154742033.webp	\N	2025-08-26 11:36:17.217+00	2025-08-27 07:57:29.762+00	2025-08-27 07:57:29.699+00	0	prod_01K3K2M81RC3RXA0QAH7D38QK8
img_01K3K0ZAZ21DVPCXKZ92Z8FZHP	http://localhost:9000/static/1756206443175-istockphoto-119420106-612x612.jpg	\N	2025-08-26 11:07:23.507+00	2025-08-28 11:49:46.048+00	2025-08-28 11:49:45.974+00	0	prod_01K3K0ZAYA0A2F1SK0X6NFHV9Y
img_01K3K4XF1PY50XC7A4E6EMRQ9T	http://localhost:9000/static/1756210576191-spider-net-vector-background-260nw-154742033.webp	\N	2025-08-26 12:16:16.462+00	2025-08-28 11:49:50.332+00	2025-08-28 11:49:50.26+00	0	prod_01K3K4XF173HMHH78RHCBTZKMB
img_01K3PARC82AY7XT5PHERQMNC2Y	http://localhost:9000/static/1756317364165-Gemini_Generated_Image_5zk2kl5zk2kl5zk2.png	\N	2025-08-27 17:56:04.493+00	2025-08-28 11:49:55.055+00	2025-08-28 11:49:55.019+00	0	prod_01K3PARC73MB6ZDP065N7GGT1P
img_01K3R9C81S9FVKTZT8D6GTB4MV	http://localhost:9000/static/1756381718663-Gemini_Generated_Image_o1vwdfo1vwdfo1vw.png	\N	2025-08-28 12:10:27.261+00	2025-09-02 13:11:14.188+00	2025-09-02 13:11:14.1+00	0	prod_01K3R7V7GWZSGEEYH9BEV3JB94
img_01K3R9C81TZV84DJYZ5HKAQRJD	http://localhost:9000/static/1756383026749-Gemini_Generated_Image_q0uudeq0uudeq0uu.png	\N	2025-08-28 12:10:27.261+00	2025-09-02 13:11:14.189+00	2025-09-02 13:11:14.1+00	1	prod_01K3R7V7GWZSGEEYH9BEV3JB94
img_01K3PV0R1KMJRHN8GS8EBY691H	http://localhost:9000/static/1756334415613-waw2.png	\N	2025-08-27 22:40:15.925+00	2025-09-02 13:23:00.819+00	2025-09-02 13:23:00.761+00	0	prod_01K3PQRQSJWEKBNQS5TX66BY82
img_01K45B60PR2DXMVT2GDC686317	http://localhost:9000/static/1756821126717-Gemini_Generated_Image_74qxcs74qxcs74qx.png	\N	2025-09-02 13:52:07.981+00	2025-09-02 13:52:07.981+00	\N	0	prod_01K45B60NB35W28N7FDKDVPCQW
img_01K45CRZ0ACXKDH4W8KM27THTJ	http://localhost:9000/static/1756822796975-Gemini_Generated_Image_74qxcs74qxcs74qx.png	\N	2025-09-02 14:19:57.325+00	2025-09-02 14:19:57.325+00	\N	0	prod_01K45CRZ06HREGXFAPGH07W3FX
\.


--
-- Data for Name: inventory_item; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.inventory_item (id, created_at, updated_at, deleted_at, sku, origin_country, hs_code, mid_code, material, weight, length, height, width, requires_shipping, description, title, thumbnail, metadata) FROM stdin;
iitem_01K3JWY17M7FRYA9TS0Z6Z71JB	2025-08-26 09:56:46.453+00	2025-08-26 11:01:24.386+00	2025-08-26 11:01:24.381+00	WAW2-1000	\N	\N	\N	\N	\N	\N	\N	\N	t	1000 Gold	1000 Gold	\N	\N
iitem_01K3JWY17M5Z996JDQJNNRY7CZ	2025-08-26 09:56:46.454+00	2025-08-26 11:01:24.421+00	2025-08-26 11:01:24.381+00	WAW2-5000	\N	\N	\N	\N	\N	\N	\N	\N	t	5000 Gold	5000 Gold	\N	\N
iitem_01K3JWY1H4ER14N0HPKR8B5M9T	2025-08-26 09:56:46.757+00	2025-08-26 11:01:27.824+00	2025-08-26 11:01:27.824+00	FAFA-1000	\N	\N	\N	\N	\N	\N	\N	\N	t	1000 Gold	1000 Gold	\N	\N
iitem_01K3JWY1H4D79ANQ58VYR59CJD	2025-08-26 09:56:46.757+00	2025-08-26 11:01:27.855+00	2025-08-26 11:01:27.824+00	FAFA-5000	\N	\N	\N	\N	\N	\N	\N	\N	t	5000 Gold	5000 Gold	\N	\N
iitem_01K3K0ZBR2JVR8AHT4ER1VKK54	2025-08-26 11:07:24.292+00	2025-08-28 11:49:54.862+00	2025-08-28 11:49:54.859+00	1000000	\N	\N	\N	\N	\N	\N	\N	\N	t	1000 / 5000	1000 	\N	\N
iitem_01K3PBK44RQN7F3TNKXY98PPEA	2025-08-27 18:10:40.921+00	2025-08-28 11:49:54.901+00	2025-08-28 11:49:54.859+00	444	\N	\N	\N	\N	\N	\N	\N	\N	t	variant 4	variant 4	\N	\N
iitem_01K3K2M8PV07JS1W5VA3N8M7JJ	2025-08-26 11:36:17.884+00	2025-08-28 11:49:54.93+00	2025-08-28 11:49:54.859+00	50000	\N	\N	\N	\N	\N	\N	\N	\N	t	Default variant	variant 1	\N	\N
iitem_01K3PARD1KBVTGMYDP2XNKRC9S	2025-08-27 17:56:05.316+00	2025-08-28 11:49:54.945+00	2025-08-28 11:49:54.859+00	500000	\N	\N	\N	\N	\N	\N	\N	\N	t	1000 / 2000 / 3000	5000 	\N	\N
iitem_01K3R7V8880T3CWY6KBKNJ33Q4	2025-08-28 11:43:41.846+00	2025-09-02 13:11:13.921+00	2025-09-02 13:11:13.918+00	WAW2-PUP-01	\N	\N	\N	\N	\N	\N	\N	\N	t	Default variant	Default variant	\N	\N
iitem_01K3PQRR8VB6V7D40C70ACWA1S	2025-08-27 21:43:28.288+00	2025-09-02 13:22:18.888+00	2025-09-02 13:22:18.887+00	WAW2-1000-EU	\N	\N	\N	\N	\N	\N	\N	\N	t	1000 / Europe	1000 / Europe	\N	\N
iitem_01K3PQRR8WFBYY8ZMWBXG6XXKZ	2025-08-27 21:43:28.288+00	2025-09-02 13:22:22.279+00	2025-09-02 13:22:22.278+00	WAW2-5000-EU	\N	\N	\N	\N	\N	\N	\N	\N	t	5000 / Europe	5000 / Europe	\N	\N
iitem_01K3PQRR8YPD4CJ14MQ3XZB6YK	2025-08-27 21:43:28.289+00	2025-09-02 13:22:25.296+00	2025-09-02 13:22:25.296+00	WAW2-1000-US	\N	\N	\N	\N	\N	\N	\N	\N	t	1000 / US	1000 / US	\N	\N
iitem_01K3PQRR8ZKCSEQRFB0FHFDWER	2025-08-27 21:43:28.289+00	2025-09-02 13:22:28.46+00	2025-09-02 13:22:28.46+00	WAW2-5000-US	\N	\N	\N	\N	\N	\N	\N	\N	t	5000 / US	5000 / US	\N	\N
iitem_01K45B66R0X5T9T5VTVEQR80JB	2025-09-02 13:52:14.099+00	2025-09-02 13:52:14.099+00	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	t	PC / US / Alliance	PC / US / Alliance	\N	\N
iitem_01K45B66R1B49RA9GERGRXF4M0	2025-09-02 13:52:14.099+00	2025-09-02 13:52:14.099+00	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	t	Xbox / US / Alliance	Xbox / US / Alliance	\N	\N
iitem_01K45B66R2E7P6KJX63TZW9ZYW	2025-09-02 13:52:14.099+00	2025-09-02 13:52:14.1+00	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	t	PS4 / US / Alliance	PS4 / US / Alliance	\N	\N
iitem_01K45B66R291P662XB811VS1Z3	2025-09-02 13:52:14.1+00	2025-09-02 13:52:14.1+00	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	t	Mobile / US / Alliance	Mobile / US / Alliance	\N	\N
iitem_01K45B66R3DE6464Q9VWWJQJS4	2025-09-02 13:52:14.1+00	2025-09-02 13:52:14.1+00	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	t	PC / EU / Alliance	PC / EU / Alliance	\N	\N
iitem_01K45B66R4GH851P6FYHN4J6SW	2025-09-02 13:52:14.1+00	2025-09-02 13:52:14.1+00	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	t	Xbox / EU / Alliance	Xbox / EU / Alliance	\N	\N
iitem_01K45B66R4JPT4KWDXR2ZK63X7	2025-09-02 13:52:14.1+00	2025-09-02 13:52:14.1+00	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	t	PS4 / EU / Alliance	PS4 / EU / Alliance	\N	\N
iitem_01K45B66R541114GRXHV6GP8GW	2025-09-02 13:52:14.1+00	2025-09-02 13:52:14.1+00	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	t	Mobile / EU / Alliance	Mobile / EU / Alliance	\N	\N
iitem_01K45B66R531MV2P9E8J32HN2A	2025-09-02 13:52:14.1+00	2025-09-02 13:52:14.1+00	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	t	PC / US / Horde	PC / US / Horde	\N	\N
iitem_01K45B66RF6BDTXGHF3XDNJS42	2025-09-02 13:52:14.1+00	2025-09-02 13:52:14.1+00	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	t	PC / EU / Horde	PC / EU / Horde	\N	\N
iitem_01K45B66RG1Z1986031FFHY2CF	2025-09-02 13:52:14.1+00	2025-09-02 13:52:14.1+00	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	t	Xbox / US / Horde	Xbox / US / Horde	\N	\N
iitem_01K45B66RHRPX70SZ1QR883HFT	2025-09-02 13:52:14.1+00	2025-09-02 13:52:14.1+00	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	t	Xbox / EU / Horde	Xbox / EU / Horde	\N	\N
iitem_01K45B66RHZMSP9D1YT91QDD1P	2025-09-02 13:52:14.1+00	2025-09-02 13:52:14.1+00	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	t	PS4 / US / Horde	PS4 / US / Horde	\N	\N
iitem_01K45B66RJ1CHH8GNE7B34Z775	2025-09-02 13:52:14.1+00	2025-09-02 13:52:14.1+00	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	t	PS4 / EU / Horde	PS4 / EU / Horde	\N	\N
iitem_01K45B66RJFC3KDTYKMETBGAA1	2025-09-02 13:52:14.1+00	2025-09-02 13:52:14.1+00	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	t	Mobile / US / Horde	Mobile / US / Horde	\N	\N
iitem_01K45B66RJF7C5VH00G77QT211	2025-09-02 13:52:14.1+00	2025-09-02 13:52:14.1+00	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	t	Mobile / EU / Horde	Mobile / EU / Horde	\N	\N
iitem_01K45CS2M5M849WF65KRMBETVA	2025-09-02 14:20:01.045+00	2025-09-02 14:20:01.045+00	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	t	PC / EU / Horde	PC / EU / Horde	\N	\N
iitem_01K45CS2M5HQ90CPD5ZKVCXJKG	2025-09-02 14:20:01.045+00	2025-09-02 14:20:01.045+00	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	t	Xbox / EU / Horde	Xbox / EU / Horde	\N	\N
iitem_01K45CS2M67BX82RAFHRY0P47B	2025-09-02 14:20:01.045+00	2025-09-02 14:20:01.045+00	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	t	PS4 / EU / Horde	PS4 / EU / Horde	\N	\N
iitem_01K45CS2M62358QYF16HXWXPSX	2025-09-02 14:20:01.045+00	2025-09-02 14:20:01.045+00	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	t	PC / US / Alliance	PC / US / Alliance	\N	\N
iitem_01K45CS2M7KRYNTJENECDC9MTQ	2025-09-02 14:20:01.045+00	2025-09-02 14:20:01.045+00	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	t	PC / EU / Alliance	PC / EU / Alliance	\N	\N
iitem_01K45CS2MJV47015KWSASN02E7	2025-09-02 14:20:01.045+00	2025-09-02 14:20:01.045+00	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	t	Xbox / US / Alliance	Xbox / US / Alliance	\N	\N
iitem_01K45CS2MK5QQSK8AFSDH15KMM	2025-09-02 14:20:01.046+00	2025-09-02 14:20:01.046+00	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	t	Xbox / EU / Alliance	Xbox / EU / Alliance	\N	\N
iitem_01K45CS2MMR9WVXD5KG5GD35JJ	2025-09-02 14:20:01.046+00	2025-09-02 14:20:01.046+00	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	t	PS4 / US / Alliance	PS4 / US / Alliance	\N	\N
iitem_01K45CS2MMNW518SVMFA53WK27	2025-09-02 14:20:01.046+00	2025-09-02 14:20:01.046+00	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	t	PS4 / EU / Alliance	PS4 / EU / Alliance	\N	\N
\.


--
-- Data for Name: inventory_level; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.inventory_level (id, created_at, updated_at, deleted_at, inventory_item_id, location_id, stocked_quantity, reserved_quantity, incoming_quantity, metadata, raw_stocked_quantity, raw_reserved_quantity, raw_incoming_quantity) FROM stdin;
ilev_01K3PBKSHZCYCV5XB68JY7N530	2025-08-27 18:11:02.851+00	2025-08-28 11:49:54.929+00	2025-08-28 11:49:54.859+00	iitem_01K3PBK44RQN7F3TNKXY98PPEA	sloc_01K3K05692RQ29DA6P54F5XCK1	500000	0	0	\N	{"value": "500000", "precision": 20}	{"value": "0", "precision": 20}	{"value": "0", "precision": 20}
ilev_01K3PRGR2E0KPE67QCC7PYCZ74	2025-08-27 21:56:34.521+00	2025-09-02 13:22:22.296+00	2025-09-02 13:22:22.278+00	iitem_01K3PQRR8WFBYY8ZMWBXG6XXKZ	sloc_01K3PR2QEWVGNACAR5VHNKVRHV	500000	0	0	\N	{"value": "500000", "precision": 20}	{"value": "0", "precision": 20}	{"value": "0", "precision": 20}
ilev_01K3K2MYYAS2MGHY0T4HHAS7ZV	2025-08-26 11:36:40.651+00	2025-08-28 11:49:54.944+00	2025-08-28 11:49:54.859+00	iitem_01K3K2M8PV07JS1W5VA3N8M7JJ	sloc_01K3K05692RQ29DA6P54F5XCK1	48000	0	0	\N	{"value": "48000", "precision": 20}	{"value": "0", "precision": 20}	{"value": "0", "precision": 20}
ilev_01K3PAS8256PRTTXTA93JP53JD	2025-08-27 17:56:32.966+00	2025-08-28 11:49:54.962+00	2025-08-28 11:49:54.859+00	iitem_01K3PARD1KBVTGMYDP2XNKRC9S	sloc_01K3K05692RQ29DA6P54F5XCK1	50000000	0	0	\N	{"value": "50000000", "precision": 20}	{"value": "0", "precision": 20}	{"value": "0", "precision": 20}
ilev_01K3PRHH4FKGWNV434PF22RWVG	2025-08-27 21:57:00.176+00	2025-09-02 13:22:25.32+00	2025-09-02 13:22:25.296+00	iitem_01K3PQRR8YPD4CJ14MQ3XZB6YK	sloc_01K3PR2QEWVGNACAR5VHNKVRHV	1000000	0	0	\N	{"value": "1000000", "precision": 20}	{"value": "0", "precision": 20}	{"value": "0", "precision": 20}
ilev_01K3PRJD651FT8B6M9GP9KMRVQ	2025-08-27 21:57:28.902+00	2025-09-02 13:22:28.481+00	2025-09-02 13:22:28.46+00	iitem_01K3PQRR8ZKCSEQRFB0FHFDWER	sloc_01K3PR2QEWVGNACAR5VHNKVRHV	500000	0	0	\N	{"value": "500000", "precision": 20}	{"value": "0", "precision": 20}	{"value": "0", "precision": 20}
ilev_01K45BVZ0066NG5BB1G33G6NCW	2025-09-02 14:04:07.045+00	2025-09-02 14:07:07.335+00	\N	iitem_01K45B66R1B49RA9GERGRXF4M0	sloc_01K3PR2QEWVGNACAR5VHNKVRHV	10000000	0	0	\N	{"value": "10000000", "precision": 20}	{"value": "0", "precision": 20}	{"value": "0", "precision": 20}
ilev_01K45M1NCP6T6RA5GH6QA0WCKN	2025-09-02 16:27:02.427+00	2025-09-02 16:27:26.287+00	\N	iitem_01K45B66R3DE6464Q9VWWJQJS4	sloc_01K3PR2QEWVGNACAR5VHNKVRHV	10000000	0	0	\N	{"value": "10000000", "precision": 20}	{"value": "0", "precision": 20}	{"value": "0", "precision": 20}
ilev_01K3K10D8X1E1J16CT1MJC3N89	2025-08-26 11:07:58.623+00	2025-08-28 11:49:54.898+00	2025-08-28 11:49:54.859+00	iitem_01K3K0ZBR2JVR8AHT4ER1VKK54	sloc_01K3K05692RQ29DA6P54F5XCK1	996995	0	0	\N	{"value": "996995", "precision": 20}	{"value": "0", "precision": 20}	{"value": "0", "precision": 20}
ilev_01K3R7W33HETJ0TBQ0C7X4KFNP	2025-08-28 11:44:09.33+00	2025-09-02 13:11:13.991+00	2025-09-02 13:11:13.918+00	iitem_01K3R7V8880T3CWY6KBKNJ33Q4	sloc_01K3PR2QEWVGNACAR5VHNKVRHV	849998	0	0	\N	{"value": "849998", "precision": 20}	{"value": "0", "precision": 20}	{"value": "0", "precision": 20}
ilev_01K3PRFFRQ0J4WFKJ47WFRJT8Q	2025-08-27 21:55:53.239+00	2025-09-02 13:22:18.92+00	2025-09-02 13:22:18.887+00	iitem_01K3PQRR8VB6V7D40C70ACWA1S	sloc_01K3PR2QEWVGNACAR5VHNKVRHV	999999	0	0	\N	{"value": "999999", "precision": 20}	{"value": "0", "precision": 20}	{"value": "0", "precision": 20}
ilev_01K45CA4QQARRXK2EBK356FDBT	2025-09-02 14:11:51.68+00	2025-09-02 22:55:39.107+00	\N	iitem_01K45B66R0X5T9T5VTVEQR80JB	sloc_01K3PR2QEWVGNACAR5VHNKVRHV	10000000	10000	0	\N	{"value": "10000000", "precision": 20}	{"value": "10000", "precision": 20}	{"value": "0", "precision": 20}
\.


--
-- Data for Name: invite; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.invite (id, email, accepted, token, expires_at, metadata, created_at, updated_at, deleted_at) FROM stdin;
invite_01K3K5JBAA3R871H3R4Q08FKCT	yuliia.for.sms@gmail.com	f	eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpZCI6Imludml0ZV8wMUszSzVKQkFBM1I4NzFIM1I0UTA4RktDVCIsImVtYWlsIjoieXVsaWlhLmZvci5zbXNAZ21haWwuY29tIiwiaWF0IjoxNzU2MjExMjYwLCJleHAiOjE3NTYyOTc2NjAsImp0aSI6ImFjZDcyNDVlLTI3YzQtNGUyOS05NjhmLTU0ZjQ0YTMwMTdkZCJ9.rf6-KF2n_hgdmBhcZxdM0DgJ6YPGHjyiwGZdrut3nQw	2025-08-27 12:27:40.752+00	\N	2025-08-26 12:27:40.77+00	2025-08-26 12:27:40.779+00	\N
\.


--
-- Data for Name: link_module_migrations; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.link_module_migrations (id, table_name, link_descriptor, created_at) FROM stdin;
1	cart_payment_collection	{"toModel": "payment_collection", "toModule": "payment", "fromModel": "cart", "fromModule": "cart"}	2025-08-26 09:55:59.195199
3	location_fulfillment_set	{"toModel": "fulfillment_set", "toModule": "fulfillment", "fromModel": "location", "fromModule": "stock_location"}	2025-08-26 09:55:59.246919
4	cart_promotion	{"toModel": "promotions", "toModule": "promotion", "fromModel": "cart", "fromModule": "cart"}	2025-08-26 09:55:59.244741
5	order_cart	{"toModel": "cart", "toModule": "cart", "fromModel": "order", "fromModule": "order"}	2025-08-26 09:55:59.248696
6	order_fulfillment	{"toModel": "fulfillments", "toModule": "fulfillment", "fromModel": "order", "fromModule": "order"}	2025-08-26 09:55:59.25925
2	location_fulfillment_provider	{"toModel": "fulfillment_provider", "toModule": "fulfillment", "fromModel": "location", "fromModule": "stock_location"}	2025-08-26 09:55:59.251632
7	order_payment_collection	{"toModel": "payment_collection", "toModule": "payment", "fromModel": "order", "fromModule": "order"}	2025-08-26 09:55:59.270885
8	return_fulfillment	{"toModel": "fulfillments", "toModule": "fulfillment", "fromModel": "return", "fromModule": "order"}	2025-08-26 09:55:59.281557
10	product_sales_channel	{"toModel": "sales_channel", "toModule": "sales_channel", "fromModel": "product", "fromModule": "product"}	2025-08-26 09:55:59.283854
9	order_promotion	{"toModel": "promotion", "toModule": "promotion", "fromModel": "order", "fromModule": "order"}	2025-08-26 09:55:59.271284
11	product_variant_inventory_item	{"toModel": "inventory", "toModule": "inventory", "fromModel": "variant", "fromModule": "product"}	2025-08-26 09:55:59.334831
12	product_variant_price_set	{"toModel": "price_set", "toModule": "pricing", "fromModel": "variant", "fromModule": "product"}	2025-08-26 09:55:59.370813
13	publishable_api_key_sales_channel	{"toModel": "sales_channel", "toModule": "sales_channel", "fromModel": "api_key", "fromModule": "api_key"}	2025-08-26 09:55:59.380599
14	region_payment_provider	{"toModel": "payment_provider", "toModule": "payment", "fromModel": "region", "fromModule": "region"}	2025-08-26 09:55:59.384332
15	sales_channel_stock_location	{"toModel": "location", "toModule": "stock_location", "fromModel": "sales_channel", "fromModule": "sales_channel"}	2025-08-26 09:55:59.39881
16	shipping_option_price_set	{"toModel": "price_set", "toModule": "pricing", "fromModel": "shipping_option", "fromModule": "fulfillment"}	2025-08-26 09:55:59.421018
17	product_shipping_profile	{"toModel": "shipping_profile", "toModule": "fulfillment", "fromModel": "product", "fromModule": "product"}	2025-08-26 09:55:59.423218
18	customer_account_holder	{"toModel": "account_holder", "toModule": "payment", "fromModel": "customer", "fromModule": "customer"}	2025-08-26 09:55:59.425592
19	cart_cart_approval_approval_status	{"toModel": "approval_status", "toModule": "approval", "fromModel": "cart", "fromModule": "cart"}	2025-08-26 09:55:59.433824
20	cart_cart_approval_approval	{"toModel": "approval", "toModule": "approval", "fromModel": "cart", "fromModule": "cart"}	2025-08-26 09:55:59.437879
21	company_company_approval_approval_settings	{"toModel": "approval_settings", "toModule": "approval", "fromModel": "company", "fromModule": "company"}	2025-08-26 09:55:59.45528
22	company_company_cart_cart	{"toModel": "cart", "toModule": "cart", "fromModel": "company", "fromModule": "company"}	2025-08-26 09:55:59.489229
23	company_company_customer_customer_group	{"toModel": "customer_group", "toModule": "customer", "fromModel": "company", "fromModule": "company"}	2025-08-26 09:55:59.499189
24	company_employee_customer_customer	{"toModel": "customer", "toModule": "customer", "fromModel": "employee", "fromModule": "company"}	2025-08-26 09:55:59.500489
25	order_order_company_company	{"toModel": "company", "toModule": "company", "fromModel": "order", "fromModule": "order"}	2025-08-26 09:55:59.51592
\.


--
-- Data for Name: location_fulfillment_provider; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.location_fulfillment_provider (stock_location_id, fulfillment_provider_id, id, created_at, updated_at, deleted_at) FROM stdin;
sloc_01K3PR2QEWVGNACAR5VHNKVRHV	manual_manual	locfp_01K3QSY8GH3S3QQPF68XMWZVK2	2025-08-28 07:40:40.331726+00	2025-08-28 07:40:40.331726+00	\N
sloc_01K3K05692RQ29DA6P54F5XCK1	manual_manual	locfp_01K3K0EGN2V5M8AZRYVYYKQ1B7	2025-08-26 10:58:12.243038+00	2025-08-28 11:55:03.054+00	2025-08-28 11:55:03.053+00
\.


--
-- Data for Name: location_fulfillment_set; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.location_fulfillment_set (stock_location_id, fulfillment_set_id, id, created_at, updated_at, deleted_at) FROM stdin;
sloc_01K3PR2QEWVGNACAR5VHNKVRHV	fuset_01K3PX8QZ2NEJ9PDQD8PS41DPQ	locfs_01K3PX8R059XVG580D1ZWGMW0A	2025-08-27 23:19:35.172665+00	2025-08-27 23:19:35.172665+00	\N
sloc_01K3K05692RQ29DA6P54F5XCK1	fuset_01K3K05D6KP7Q02ESHF5RRPB8X	locfs_01K3K05D8Y0ZV7T0XDW5R9V9SF	2025-08-26 10:53:13.877861+00	2025-08-28 11:55:03.037+00	2025-08-28 11:55:03.032+00
sloc_01K3K05692RQ29DA6P54F5XCK1	fuset_01K3K0BK8VJ4WW8Y9CQMVA6FRA	locfs_01K3K0BKAFHA927R7PC5EMDAYQ	2025-08-26 10:56:36.686131+00	2025-08-28 11:55:03.037+00	2025-08-28 11:55:03.032+00
\.


--
-- Data for Name: message; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.message (id, text, item_id, admin_id, customer_id, quote_id, created_at, updated_at, deleted_at) FROM stdin;
mess_01K3K6XXEBVH9T4J3C44GT8K33	1111	ordli_01K3K6WDFJFJWG21DD296YH65B	\N	cus_01K3K1GAWRWQ0NDF1ZBVQTHZ74	quo_01K3K6WDZ4WEWMQMVGFWA1YK5K	2025-08-26 12:51:28.332+00	2025-08-26 12:51:28.332+00	\N
mess_01K3K6YCJCNM9ER14MKFYG6W7Q	1111	\N	\N	cus_01K3K1GAWRWQ0NDF1ZBVQTHZ74	quo_01K3K6WDZ4WEWMQMVGFWA1YK5K	2025-08-26 12:51:43.821+00	2025-08-26 12:51:43.821+00	\N
\.


--
-- Data for Name: mikro_orm_migrations; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.mikro_orm_migrations (id, name, executed_at) FROM stdin;
1	Migration20240307161216	2025-08-26 09:55:40.286048+00
2	Migration20241210073813	2025-08-26 09:55:40.286048+00
3	Migration20250106142624	2025-08-26 09:55:40.286048+00
4	Migration20250120110820	2025-08-26 09:55:40.286048+00
5	Migration20240307132720	2025-08-26 09:55:40.723396+00
6	Migration20240719123015	2025-08-26 09:55:40.723396+00
7	Migration20241213063611	2025-08-26 09:55:40.723396+00
8	InitialSetup20240401153642	2025-08-26 09:55:41.390356+00
9	Migration20240601111544	2025-08-26 09:55:41.390356+00
10	Migration202408271511	2025-08-26 09:55:41.390356+00
11	Migration20241122120331	2025-08-26 09:55:41.390356+00
12	Migration20241125090957	2025-08-26 09:55:41.390356+00
13	Migration20250411073236	2025-08-26 09:55:41.390356+00
14	Migration20250516081326	2025-08-26 09:55:41.390356+00
15	Migration20230929122253	2025-08-26 09:55:42.876588+00
16	Migration20240322094407	2025-08-26 09:55:42.876588+00
17	Migration20240322113359	2025-08-26 09:55:42.876588+00
18	Migration20240322120125	2025-08-26 09:55:42.876588+00
19	Migration20240626133555	2025-08-26 09:55:42.876588+00
20	Migration20240704094505	2025-08-26 09:55:42.876588+00
21	Migration20241127114534	2025-08-26 09:55:42.876588+00
22	Migration20241127223829	2025-08-26 09:55:42.876588+00
23	Migration20241128055359	2025-08-26 09:55:42.876588+00
24	Migration20241212190401	2025-08-26 09:55:42.876588+00
25	Migration20250408145122	2025-08-26 09:55:42.876588+00
26	Migration20250409122219	2025-08-26 09:55:42.876588+00
27	Migration20240227120221	2025-08-26 09:55:44.303399+00
28	Migration20240617102917	2025-08-26 09:55:44.303399+00
29	Migration20240624153824	2025-08-26 09:55:44.303399+00
30	Migration20241211061114	2025-08-26 09:55:44.303399+00
31	Migration20250113094144	2025-08-26 09:55:44.303399+00
32	Migration20250120110700	2025-08-26 09:55:44.303399+00
33	Migration20250226130616	2025-08-26 09:55:44.303399+00
34	Migration20240124154000	2025-08-26 09:55:45.426834+00
35	Migration20240524123112	2025-08-26 09:55:45.426834+00
36	Migration20240602110946	2025-08-26 09:55:45.426834+00
37	Migration20241211074630	2025-08-26 09:55:45.426834+00
38	Migration20240115152146	2025-08-26 09:55:45.964459+00
39	Migration20240222170223	2025-08-26 09:55:46.153952+00
40	Migration20240831125857	2025-08-26 09:55:46.153952+00
41	Migration20241106085918	2025-08-26 09:55:46.153952+00
42	Migration20241205095237	2025-08-26 09:55:46.153952+00
43	Migration20241216183049	2025-08-26 09:55:46.153952+00
44	Migration20241218091938	2025-08-26 09:55:46.153952+00
45	Migration20250120115059	2025-08-26 09:55:46.153952+00
46	Migration20250212131240	2025-08-26 09:55:46.153952+00
47	Migration20250326151602	2025-08-26 09:55:46.153952+00
48	Migration20240205173216	2025-08-26 09:55:47.232119+00
49	Migration20240624200006	2025-08-26 09:55:47.232119+00
50	Migration20250120110744	2025-08-26 09:55:47.232119+00
51	InitialSetup20240221144943	2025-08-26 09:55:47.606528+00
52	Migration20240604080145	2025-08-26 09:55:47.606528+00
53	Migration20241205122700	2025-08-26 09:55:47.606528+00
54	InitialSetup20240227075933	2025-08-26 09:55:47.878905+00
55	Migration20240621145944	2025-08-26 09:55:47.878905+00
56	Migration20241206083313	2025-08-26 09:55:47.878905+00
57	Migration20240227090331	2025-08-26 09:55:48.278872+00
58	Migration20240710135844	2025-08-26 09:55:48.278872+00
59	Migration20240924114005	2025-08-26 09:55:48.278872+00
60	Migration20241212052837	2025-08-26 09:55:48.278872+00
61	InitialSetup20240228133303	2025-08-26 09:55:48.874523+00
62	Migration20240624082354	2025-08-26 09:55:48.874523+00
63	Migration20240225134525	2025-08-26 09:55:49.103668+00
64	Migration20240806072619	2025-08-26 09:55:49.103668+00
65	Migration20241211151053	2025-08-26 09:55:49.103668+00
66	Migration20250115160517	2025-08-26 09:55:49.103668+00
67	Migration20250120110552	2025-08-26 09:55:49.103668+00
68	Migration20250123122334	2025-08-26 09:55:49.103668+00
69	Migration20250206105639	2025-08-26 09:55:49.103668+00
70	Migration20250207132723	2025-08-26 09:55:49.103668+00
71	Migration20240219102530	2025-08-26 09:55:49.926536+00
72	Migration20240604100512	2025-08-26 09:55:49.926536+00
73	Migration20240715102100	2025-08-26 09:55:49.926536+00
74	Migration20240715174100	2025-08-26 09:55:49.926536+00
75	Migration20240716081800	2025-08-26 09:55:49.926536+00
76	Migration20240801085921	2025-08-26 09:55:49.926536+00
77	Migration20240821164505	2025-08-26 09:55:49.926536+00
78	Migration20240821170920	2025-08-26 09:55:49.926536+00
79	Migration20240827133639	2025-08-26 09:55:49.926536+00
80	Migration20240902195921	2025-08-26 09:55:49.926536+00
81	Migration20240913092514	2025-08-26 09:55:49.926536+00
82	Migration20240930122627	2025-08-26 09:55:49.926536+00
83	Migration20241014142943	2025-08-26 09:55:49.926536+00
84	Migration20241106085223	2025-08-26 09:55:49.926536+00
85	Migration20241129124827	2025-08-26 09:55:49.926536+00
86	Migration20241217162224	2025-08-26 09:55:49.926536+00
87	Migration20250326151554	2025-08-26 09:55:49.926536+00
88	Migration20250522181137	2025-08-26 09:55:49.926536+00
89	Migration20240205025928	2025-08-26 09:55:51.996552+00
90	Migration20240529080336	2025-08-26 09:55:51.996552+00
91	Migration20241202100304	2025-08-26 09:55:51.996552+00
92	Migration20240214033943	2025-08-26 09:55:52.608568+00
93	Migration20240703095850	2025-08-26 09:55:52.608568+00
94	Migration20241202103352	2025-08-26 09:55:52.608568+00
95	Migration20240311145700_InitialSetupMigration	2025-08-26 09:55:53.024941+00
96	Migration20240821170957	2025-08-26 09:55:53.024941+00
97	Migration20240917161003	2025-08-26 09:55:53.024941+00
98	Migration20241217110416	2025-08-26 09:55:53.024941+00
99	Migration20250113122235	2025-08-26 09:55:53.024941+00
100	Migration20250120115002	2025-08-26 09:55:53.024941+00
101	Migration20240509083918_InitialSetupMigration	2025-08-26 09:55:54.469833+00
102	Migration20240628075401	2025-08-26 09:55:54.469833+00
103	Migration20240830094712	2025-08-26 09:55:54.469833+00
104	Migration20250120110514	2025-08-26 09:55:54.469833+00
105	Migration20231228143900	2025-08-26 09:55:55.339754+00
106	Migration20241206123341	2025-08-26 09:55:55.339754+00
107	Migration20250120111059	2025-08-26 09:55:55.339754+00
108	Migration20250128174354	2025-08-26 09:55:55.339754+00
109	Migration20250505101505	2025-08-26 09:55:55.339754+00
110	Migration20240930144912	2025-08-26 09:55:56.261736+00
111	Migration20241001085304	2025-08-26 09:55:56.261736+00
112	Migration20241014114520	2025-08-26 09:55:56.261736+00
113	Migration20250107125154	2025-08-26 09:55:56.261736+00
114	Migration20241010104109	2025-08-26 09:55:56.601884+00
115	Migration20250107125203	2025-08-26 09:55:56.601884+00
116	Migration20250107125144	2025-08-26 09:55:56.883015+00
117	Migration20250108113324	2025-08-26 09:55:56.883015+00
118	Migration20250113133737	2025-08-26 09:55:56.883015+00
119	Migration20250115144941	2025-08-26 09:55:56.883015+00
120	Migration20250130105122	2025-08-26 09:55:56.883015+00
\.


--
-- Data for Name: notification; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.notification (id, "to", channel, template, data, trigger_type, resource_id, resource_type, receiver_id, original_notification_id, idempotency_key, external_id, provider_id, created_at, updated_at, deleted_at, status) FROM stdin;
\.


--
-- Data for Name: notification_provider; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.notification_provider (id, handle, name, is_enabled, channels, created_at, updated_at, deleted_at) FROM stdin;
local	local	local	t	{feed}	2025-08-26 09:56:11.808+00	2025-08-26 09:56:11.808+00	\N
\.


--
-- Data for Name: order; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public."order" (id, region_id, display_id, customer_id, version, sales_channel_id, status, is_draft_order, email, currency_code, shipping_address_id, billing_address_id, no_notification, metadata, created_at, updated_at, deleted_at, canceled_at) FROM stdin;
order_01K3K1T0F7ECBA3R5F79S90YAS	reg_01K3JZWG37V3F73P9FS34RHM1S	1	cus_01K3K1GAWRWQ0NDF1ZBVQTHZ74	4	sc_01K3JXK91A0709VH2529PCXFX4	pending	f	yuliia.for.sms@gmail.com	eur	caaddr_01K3K1RF3NCA8K6RFV9CKNNX12	caaddr_01K3K1RNT0YE0Q06Y8SQT19J08	f	{}	2025-08-26 11:21:57.499+00	2025-08-26 11:29:19.265+00	\N	\N
order_01K3K3Z3BH3Z15A3GY22MY11NN	reg_01K3JZWG37V3F73P9FS34RHM1S	2	cus_01K3K1GAWRWQ0NDF1ZBVQTHZ74	3	sc_01K3JXK91A0709VH2529PCXFX4	pending	f	yuliia.for.sms@gmail.com	eur	caaddr_01K3K3XJA096HZS6523S4TM1JA	caaddr_01K3K3XZ9PP60WW4Q0CTSAB49Y	f	{}	2025-08-26 11:59:41.433+00	2025-08-26 12:08:37.117+00	\N	\N
order_01K3K56YR52ZEEQ9DC3PCDXYVJ	reg_01K3JZWG37V3F73P9FS34RHM1S	3	cus_01K3K1GAWRWQ0NDF1ZBVQTHZ74	2	sc_01K3JXK91A0709VH2529PCXFX4	pending	f	yuliia.for.sms@gmail.com	eur	caaddr_01K3K55PFGVNEBZEBX4KJ8E10J	caaddr_01K3K55YHZC5E44A7DHXR1HTDC	f	{}	2025-08-26 12:21:27.446+00	2025-08-26 12:25:52+00	\N	\N
order_01K3K6WDFGF32SZ8GZX1D9XKTX	reg_01K3JZWG37V3F73P9FS34RHM1S	5	cus_01K3K1GAWRWQ0NDF1ZBVQTHZ74	1	sc_01K3JXK91A0709VH2529PCXFX4	draft	t	yuliia.for.sms@gmail.com	eur	\N	\N	\N	\N	2025-08-26 12:50:39.22+00	2025-08-26 12:50:39.22+00	\N	\N
order_01K3N60QG9347CXHNSCWNMDHSF	reg_01K3JZWG37V3F73P9FS34RHM1S	6	cus_01K3K1GAWRWQ0NDF1ZBVQTHZ74	1	sc_01K3JXK91A0709VH2529PCXFX4	pending	f	yuliia.for.sms@gmail.com	eur	caaddr_01K3N5Z2PFAFTAG7X3W1NB4RST	caaddr_01K3N5Z9C03JSQKZF4GW368QJN	f	{}	2025-08-27 07:14:00.853+00	2025-08-27 07:14:00.853+00	\N	\N
order_01K3K6SNVBP9DD8Z3NXVKQ6JTP	reg_01K3JZWG37V3F73P9FS34RHM1S	4	cus_01K3K1GAWRWQ0NDF1ZBVQTHZ74	2	sc_01K3JXK91A0709VH2529PCXFX4	canceled	f	yuliia.for.sms@gmail.com	eur	caaddr_01K3K6R2KBZXKZWYXNSH7PQ298	caaddr_01K3K6R90PZT2NWNFFZAYYXQR2	f	{}	2025-08-26 12:49:09.495+00	2025-08-27 10:01:16.026+00	\N	2025-08-27 10:01:16.021+00
order_01K3P6T2R90Y3E2F1VV64NHK1H	reg_01K3JZWG37V3F73P9FS34RHM1S	7	cus_01K3K1GAWRWQ0NDF1ZBVQTHZ74	1	sc_01K3JXK91A0709VH2529PCXFX4	pending	f	yuliia.for.sms@gmail.com	eur	caaddr_01K3P6QQ67SV046XCHRPSB0M0H	caaddr_01K3P6R7HXNFPZFP4XANBB1A9A	f	{}	2025-08-27 16:47:06.003+00	2025-08-27 16:47:06.003+00	\N	\N
order_01K3P8B2CFSZJJ9DCWJVNF9W2C	reg_01K3JZWG37V3F73P9FS34RHM1S	8	cus_01K3K1GAWRWQ0NDF1ZBVQTHZ74	1	sc_01K3JXK91A0709VH2529PCXFX4	pending	f	yuliia.for.sms@gmail.com	eur	caaddr_01K3P840N9M5PD9C86CG11QX7G	caaddr_01K3P853MEGZGRWC48QMZ9MNZN	f	{}	2025-08-27 17:13:51.258+00	2025-08-27 17:13:51.258+00	\N	\N
order_01K3PVS1QG183N2DQNJH23Q21P	reg_01K3JZWG37V3F73P9FS34RHM1S	9	cus_01K3K1GAWRWQ0NDF1ZBVQTHZ74	1	sc_01K3JXK91A0709VH2529PCXFX4	pending	f	yuliia.for.sms@gmail.com	eur	caaddr_01K3PVQFQS389A6ZVJKAB0E6VQ	caaddr_01K3PVQNE7J0MEV43WHSVEJ5GA	f	{}	2025-08-27 22:53:32.276+00	2025-08-27 22:53:32.276+00	\N	\N
order_01K3R6RT5NQX1TMHQBPDFFXBTF	reg_01K3JZWG37V3F73P9FS34RHM1S	10	cus_01K3K1GAWRWQ0NDF1ZBVQTHZ74	1	sc_01K3PMX8F7CAP5WVWEZY85A67W	pending	f	yuliia.for.sms@gmail.com	eur	caaddr_01K3QSR59T448R9Q393DS0W8HY	caaddr_01K3QSRCXBSH61E14SDPEX4F9V	f	{}	2025-08-28 11:24:53.334+00	2025-08-28 11:24:53.334+00	\N	\N
order_01K3RATSK48C3QC78PH0MTR68Q	reg_01K3JZWG37V3F73P9FS34RHM1S	11	cus_01K3K1GAWRWQ0NDF1ZBVQTHZ74	3	sc_01K3PMX8F7CAP5WVWEZY85A67W	pending	f	yuliia.for.sms@gmail.com	eur	caaddr_01K3RAS3CVQZETVP1FDVQVNKHM	caaddr_01K3RASGZ9JPV5AYS978S02KH5	f	{}	2025-08-28 12:35:52.563+00	2025-08-28 12:40:13.246+00	\N	\N
order_01K46A97DA4J7FYDFCT4R925AG	reg_01K3PSBQ648NC2JHPKNC9NZ9Q8	12	cus_01K469QSHB3M9JP8JHDFXBD9NY	1	sc_01K45M8PV28V92Q48QMENCQ4W6	pending	f	test@gmail.com	usd	caaddr_01K46A4VFHW4VCMKV6P60GY484	caaddr_01K46A6H3FY2SFGQVXMZ60GWXH	f	{}	2025-09-02 22:55:38.926+00	2025-09-02 22:55:38.926+00	\N	\N
\.


--
-- Data for Name: order_address; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.order_address (id, customer_id, company, first_name, last_name, address_1, address_2, city, country_code, province, postal_code, phone, metadata, created_at, updated_at, deleted_at) FROM stdin;
caaddr_01K3K1RNT0YE0Q06Y8SQT19J08	\N		Yuliia	Pavlenko	Fabryczna, 10		Katowice	pl		40-611	888435842	\N	2025-08-26 11:21:13.793+00	2025-08-26 11:21:13.793+00	\N
caaddr_01K3K1RF3NCA8K6RFV9CKNNX12	\N		Yuliia	Pavlenko	Fabryczna, 10		Katowice	pl		40-611	888435842	\N	2025-08-26 11:21:06.934+00	2025-08-26 11:21:06.934+00	\N
caaddr_01K3K3XZ9PP60WW4Q0CTSAB49Y	\N		Yuliia	Pavlenko	Fabryczna, 10		Katowice	pl		40-611	888435842	\N	2025-08-26 11:59:04.502+00	2025-08-26 11:59:04.502+00	\N
caaddr_01K3K3XJA096HZS6523S4TM1JA	\N		Yuliia	Pavlenko	Fabryczna, 10		Katowice	pl		40-611	888435842	\N	2025-08-26 11:58:51.201+00	2025-08-26 11:58:51.201+00	\N
caaddr_01K3K55YHZC5E44A7DHXR1HTDC	\N		Yuliia	Pavlenko	Fabryczna, 10		Katowice	pl		40-611	888435842	\N	2025-08-26 12:20:54.464+00	2025-08-26 12:20:54.464+00	\N
caaddr_01K3K55PFGVNEBZEBX4KJ8E10J	\N		Yuliia	Pavlenko	Fabryczna, 10		Katowice	pl		40-611	888435842	\N	2025-08-26 12:20:46.198+00	2025-08-26 12:20:46.198+00	\N
caaddr_01K3K6R90PZT2NWNFFZAYYXQR2	\N		Yuliia	Pavlenko	Fabryczna, 10		Katowice	pl		40-611	888435842	\N	2025-08-26 12:48:23.575+00	2025-08-26 12:48:23.575+00	\N
caaddr_01K3K6R2KBZXKZWYXNSH7PQ298	\N		Yuliia	Pavlenko	Fabryczna, 10		Katowice	pl		40-611	888435842	\N	2025-08-26 12:48:17.004+00	2025-08-26 12:48:17.004+00	\N
caaddr_01K3N5Z9C03JSQKZF4GW368QJN	\N		Yuliia	Pavlenko	Fabryczna, 10		Katowice	pl		40-611	888435842	\N	2025-08-27 07:13:13.601+00	2025-08-27 07:13:13.601+00	\N
caaddr_01K3N5Z2PFAFTAG7X3W1NB4RST	\N		Yuliia	Pavlenko	Fabryczna, 10		Katowice	pl		40-611	888435842	\N	2025-08-27 07:13:06.768+00	2025-08-27 07:13:06.769+00	\N
caaddr_01K3P6R7HXNFPZFP4XANBB1A9A	\N		Yuliia	Pavlenko	Fabryczna, 10		Katowice	pl		40-611	888435842	\N	2025-08-27 16:46:05.374+00	2025-08-27 16:46:05.374+00	\N
caaddr_01K3P6QQ67SV046XCHRPSB0M0H	\N		Yuliia	Pavlenko	Fabryczna, 10		Katowice	pl		40-611	888435842	\N	2025-08-27 16:45:48.618+00	2025-08-27 16:45:48.618+00	\N
caaddr_01K3P853MEGZGRWC48QMZ9MNZN	\N		Yuliia	Pavlenko	Fabryczna, 10		Katowice	pl		40-611	888435842	\N	2025-08-27 17:10:35.922+00	2025-08-27 17:10:35.922+00	\N
caaddr_01K3P840N9M5PD9C86CG11QX7G	\N		Yuliia	Pavlenko	Fabryczna, 10		Katowice	pl		40-611	888435842	\N	2025-08-27 17:10:00.106+00	2025-08-27 17:10:00.106+00	\N
caaddr_01K3PVQNE7J0MEV43WHSVEJ5GA	\N		Yuliia	Pavlenko	Fabryczna, 10		Katowice	pl		40-611	888435842	\N	2025-08-27 22:52:46.92+00	2025-08-27 22:52:46.92+00	\N
caaddr_01K3PVQFQS389A6ZVJKAB0E6VQ	\N		Yuliia	Pavlenko	Fabryczna, 10		Katowice	pl		40-611	888435842	\N	2025-08-27 22:52:41.083+00	2025-08-27 22:52:41.083+00	\N
caaddr_01K3QSRCXBSH61E14SDPEX4F9V	\N		Yuliia	Pavlenko	Fabryczna, 10		Katowice	pl		40-611	888435842	\N	2025-08-28 07:37:28.235+00	2025-08-28 07:37:28.235+00	\N
caaddr_01K3QSR59T448R9Q393DS0W8HY	\N		Yuliia	Pavlenko	Fabryczna, 10		Katowice	pl		40-611	888435842	\N	2025-08-28 07:37:20.443+00	2025-08-28 07:37:20.443+00	\N
caaddr_01K3RASGZ9JPV5AYS978S02KH5	\N		Yuliia	Pavlenko	Fabryczna, 10		Katowice	pl		40-611	888435842	\N	2025-08-28 12:35:10.954+00	2025-08-28 12:35:10.954+00	\N
caaddr_01K3RAS3CVQZETVP1FDVQVNKHM	\N		Yuliia	Pavlenko	Fabryczna, 10		Katowice	pl		40-611	888435842	\N	2025-08-28 12:34:57.052+00	2025-08-28 12:34:57.052+00	\N
caaddr_01K46A6H3FY2SFGQVXMZ60GWXH	\N	test	test	test	test		test	us	test	12345	1234567890	\N	2025-09-02 22:54:10.544+00	2025-09-02 22:54:10.544+00	\N
caaddr_01K46A4VFHW4VCMKV6P60GY484	\N	test	test	test	test		test	us	test	12345	1234567890	\N	2025-09-02 22:53:15.635+00	2025-09-02 22:53:15.635+00	\N
\.


--
-- Data for Name: order_cart; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.order_cart (order_id, cart_id, id, created_at, updated_at, deleted_at) FROM stdin;
order_01K3K1T0F7ECBA3R5F79S90YAS	cart_01K3K1NNVVFJYH7606XT3AB4PM	ordercart_01K3K1T1AGH72KAZMBY5PRGVW5	2025-08-26 11:21:58.352117+00	2025-08-26 11:21:58.352117+00	\N
order_01K3K3Z3BH3Z15A3GY22MY11NN	cart_01K3K3VXXS93DE43WSQ3JXHF5W	ordercart_01K3K3Z411B1SBTRW2ZE2A6EKC	2025-08-26 11:59:42.112665+00	2025-08-26 11:59:42.112665+00	\N
order_01K3K56YR52ZEEQ9DC3PCDXYVJ	cart_01K3K53THVAMRM7XBKS2V4K8XE	ordercart_01K3K56ZK7D6R4Q7KJGW4RKGQ3	2025-08-26 12:21:28.292622+00	2025-08-26 12:21:28.292622+00	\N
order_01K3K6SNVBP9DD8Z3NXVKQ6JTP	cart_01K3K6KXAFXGTZAS4RY4M2Y4MS	ordercart_01K3K6SPMESH4TZ82FD0BA5WEQ	2025-08-26 12:49:10.283645+00	2025-08-26 12:49:10.283645+00	\N
order_01K3N60QG9347CXHNSCWNMDHSF	cart_01K3N4PV5JCPZMDCE6C3YJNYMT	ordercart_01K3N60R7SZXSJRGG53BXFMX7P	2025-08-27 07:14:01.591848+00	2025-08-27 07:14:01.591848+00	\N
order_01K3P6T2R90Y3E2F1VV64NHK1H	cart_01K3P0M5JJ0X08TPYPP914F2NR	ordercart_01K3P6T3CPQP85VPCP5DXQE8DC	2025-08-27 16:47:06.644154+00	2025-08-27 16:47:06.644154+00	\N
order_01K3P8B2CFSZJJ9DCWJVNF9W2C	cart_01K3P7E5J5YDWTKX8FTSDPMRB4	ordercart_01K3P8B35Z68C02HJGW8WYJ8JD	2025-08-27 17:13:52.061448+00	2025-08-27 17:13:52.061448+00	\N
order_01K3PVS1QG183N2DQNJH23Q21P	cart_01K3PB67MZXQACVP0PMCZSNQQ9	ordercart_01K3PVS2CFY756G12KTJ1KYT4G	2025-08-27 22:53:32.941955+00	2025-08-27 22:53:32.941955+00	\N
order_01K3R6RT5NQX1TMHQBPDFFXBTF	cart_01K3PXFRMG0J8C5E75RWBNA44R	ordercart_01K3R6RTZAWVD7N6ZMS27DKXY5	2025-08-28 11:24:54.121878+00	2025-08-28 11:24:54.121878+00	\N
order_01K3RATSK48C3QC78PH0MTR68Q	cart_01K3RANZYAGWXMDH9Q0SVW263N	ordercart_01K3RATT7Z1R4WFFBK93WFN4WH	2025-08-28 12:35:53.2153+00	2025-08-28 12:35:53.2153+00	\N
order_01K46A97DA4J7FYDFCT4R925AG	cart_01K469MYXP3N5C7HQYSXY9ZBMY	ordercart_01K46A97K50YB64EWNE6F1P2PW	2025-09-02 22:55:39.102659+00	2025-09-02 22:55:39.102659+00	\N
\.


--
-- Data for Name: order_change; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.order_change (id, order_id, version, description, status, internal_note, created_by, requested_by, requested_at, confirmed_by, confirmed_at, declined_by, declined_reason, metadata, declined_at, canceled_by, canceled_at, created_at, updated_at, change_type, deleted_at, return_id, claim_id, exchange_id) FROM stdin;
ordch_01K3K24M0N62FVWE403V68ZG7N	order_01K3K1T0F7ECBA3R5F79S90YAS	2	\N	confirmed	\N	\N	\N	\N	\N	2025-08-26 11:27:45.396+00	\N	\N	\N	\N	\N	\N	2025-08-26 11:27:45.188+00	2025-08-26 11:27:45.478+00	\N	\N	\N	\N	\N
ordch_01K3K25EV504YPFE22MFKCA038	order_01K3K1T0F7ECBA3R5F79S90YAS	3	\N	confirmed	\N	\N	\N	\N	\N	2025-08-26 11:28:12.982+00	\N	\N	\N	\N	\N	\N	2025-08-26 11:28:12.66+00	2025-08-26 11:28:13.06+00	\N	\N	\N	\N	\N
ordch_01K3K27FE5DK3E7EKHNBBFYM4F	order_01K3K1T0F7ECBA3R5F79S90YAS	4	\N	confirmed	\N	\N	\N	\N	\N	2025-08-26 11:29:18.866+00	\N	\N	\N	\N	\N	\N	2025-08-26 11:29:18.802+00	2025-08-26 11:29:19.012+00	\N	\N	\N	\N	\N
ordch_01K3K4ENJM73JXYJAY5B1Z3WCX	order_01K3K3Z3BH3Z15A3GY22MY11NN	2	\N	confirmed	\N	\N	\N	\N	\N	2025-08-26 12:08:11.906+00	\N	\N	\N	\N	\N	\N	2025-08-26 12:08:11.609+00	2025-08-26 12:08:12.021+00	\N	\N	\N	\N	\N
ordch_01K3K4FEAG9V41CAFY0W2E9Z2Z	order_01K3K3Z3BH3Z15A3GY22MY11NN	3	\N	confirmed	\N	\N	\N	\N	\N	2025-08-26 12:08:36.993+00	\N	\N	\N	\N	\N	\N	2025-08-26 12:08:36.945+00	2025-08-26 12:08:37.012+00	\N	\N	\N	\N	\N
ordch_01K3K5EZYC8G8PWCHV3TBPD91R	order_01K3K56YR52ZEEQ9DC3PCDXYVJ	2	\N	confirmed	\N	\N	\N	\N	\N	2025-08-26 12:25:51.125+00	\N	\N	\N	\N	\N	\N	2025-08-26 12:25:50.832+00	2025-08-26 12:25:51.306+00	\N	\N	\N	\N	\N
ordch_01K3K6WDX725SHSWETPY35J1S0	order_01K3K6WDFGF32SZ8GZX1D9XKTX	2		pending		\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	2025-08-26 12:50:39.66+00	2025-08-26 12:50:39.66+00	edit	\N	\N	\N	\N
ordch_01K3NFJZ5TGRF8H51HA9BFQ8HV	order_01K3K6SNVBP9DD8Z3NXVKQ6JTP	2	\N	confirmed	\N	\N	\N	\N	\N	2025-08-27 10:01:15.8+00	\N	\N	\N	\N	\N	\N	2025-08-27 10:01:15.707+00	2025-08-27 10:01:15.816+00	credit_line	\N	\N	\N	\N
ordch_01K3RB2F1GCYNK1A0MG83QKJMV	order_01K3RATSK48C3QC78PH0MTR68Q	2	\N	confirmed	\N	\N	\N	\N	\N	2025-08-28 12:40:04.054+00	\N	\N	\N	\N	\N	\N	2025-08-28 12:40:03.894+00	2025-08-28 12:40:04.108+00	\N	\N	\N	\N	\N
ordch_01K3RB2R19KG0SVPDBGX6B8KJF	order_01K3RATSK48C3QC78PH0MTR68Q	3	\N	confirmed	\N	\N	\N	\N	\N	2025-08-28 12:40:13.156+00	\N	\N	\N	\N	\N	\N	2025-08-28 12:40:13.098+00	2025-08-28 12:40:13.17+00	\N	\N	\N	\N	\N
\.


--
-- Data for Name: order_change_action; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.order_change_action (id, order_id, version, ordering, order_change_id, reference, reference_id, action, details, amount, raw_amount, internal_note, applied, created_at, updated_at, deleted_at, return_id, claim_id, exchange_id) FROM stdin;
ordchact_01K3K24M0MH4S8RXVQ44623NQH	order_01K3K1T0F7ECBA3R5F79S90YAS	2	1	ordch_01K3K24M0N62FVWE403V68ZG7N	fulfillment	ful_01K3K24JD8T11R77JAPP5YEDFA	FULFILL_ITEM	{"quantity": 2, "reference_id": "ordli_01K3K1T0FMV5TCEPJPQR63BSPN"}	\N	\N	\N	t	2025-08-26 11:27:45.19+00	2025-08-26 11:27:46.144+00	\N	\N	\N	\N
ordchact_01K3K25EV4X2GEZDMP9GEQH4GJ	order_01K3K1T0F7ECBA3R5F79S90YAS	3	2	ordch_01K3K25EV504YPFE22MFKCA038	fulfillment	ful_01K3K24JD8T11R77JAPP5YEDFA	SHIP_ITEM	{"quantity": "2", "reference_id": "ordli_01K3K1T0FMV5TCEPJPQR63BSPN"}	\N	\N	\N	t	2025-08-26 11:28:12.66+00	2025-08-26 11:28:13.456+00	\N	\N	\N	\N
ordchact_01K3K27FE5P0J6N583SBGEJND8	order_01K3K1T0F7ECBA3R5F79S90YAS	4	3	ordch_01K3K27FE5DK3E7EKHNBBFYM4F	fulfillment	ful_01K3K24JD8T11R77JAPP5YEDFA	DELIVER_ITEM	{"quantity": "2", "reference_id": "ordli_01K3K1T0FMV5TCEPJPQR63BSPN"}	\N	\N	\N	t	2025-08-26 11:29:18.803+00	2025-08-26 11:29:19.266+00	\N	\N	\N	\N
ordchact_01K3K4ENJK7P923JEYV3E4J3FA	order_01K3K3Z3BH3Z15A3GY22MY11NN	2	4	ordch_01K3K4ENJM73JXYJAY5B1Z3WCX	fulfillment	ful_01K3K4EMRVVFZAR52EV9W7V10B	FULFILL_ITEM	{"quantity": 2, "reference_id": "ordli_01K3K3Z3BKASC7KQ41BH5B4FRS"}	\N	\N	\N	t	2025-08-26 12:08:11.611+00	2025-08-26 12:08:12.734+00	\N	\N	\N	\N
ordchact_01K3K4FEAFNEV749WJQ6N271BG	order_01K3K3Z3BH3Z15A3GY22MY11NN	3	5	ordch_01K3K4FEAG9V41CAFY0W2E9Z2Z	fulfillment	ful_01K3K4EMRVVFZAR52EV9W7V10B	DELIVER_ITEM	{"quantity": "2", "reference_id": "ordli_01K3K3Z3BKASC7KQ41BH5B4FRS"}	\N	\N	\N	t	2025-08-26 12:08:36.945+00	2025-08-26 12:08:37.117+00	\N	\N	\N	\N
ordchact_01K3K5EZY9HB048MPPETD9QSCB	order_01K3K56YR52ZEEQ9DC3PCDXYVJ	2	6	ordch_01K3K5EZYC8G8PWCHV3TBPD91R	fulfillment	ful_01K3K5EYXWWRR88A4WAV405JP3	FULFILL_ITEM	{"quantity": 1, "reference_id": "ordli_01K3K56YR7MTSSM6M7CAS96HKA"}	\N	\N	\N	t	2025-08-26 12:25:50.834+00	2025-08-26 12:25:52.001+00	\N	\N	\N	\N
ordchact_01K3K5EZYBEJ2K28W7N8182RBY	order_01K3K56YR52ZEEQ9DC3PCDXYVJ	2	7	ordch_01K3K5EZYC8G8PWCHV3TBPD91R	fulfillment	ful_01K3K5EYXWWRR88A4WAV405JP3	FULFILL_ITEM	{"quantity": 1, "reference_id": "ordli_01K3K56YRJ3KGZFA348A0DZSTH"}	\N	\N	\N	t	2025-08-26 12:25:50.834+00	2025-08-26 12:25:52.001+00	\N	\N	\N	\N
ordchact_01K3NFJZ71XNTE9PYWKSWC8HK4	order_01K3K6SNVBP9DD8Z3NXVKQ6JTP	2	8	ordch_01K3NFJZ5TGRF8H51HA9BFQ8HV	payment_collection	pay_col_01K3K6RWPN2FP485W3GD4CF9BD	CREDIT_LINE_ADD	{}	16	{"value": "16", "precision": 20}	\N	t	2025-08-27 10:01:15.746+00	2025-08-27 10:01:15.949+00	\N	\N	\N	\N
ordchact_01K3RB2F12AN7AHGQW5J0V4MGD	order_01K3RATSK48C3QC78PH0MTR68Q	2	9	ordch_01K3RB2F1GCYNK1A0MG83QKJMV	fulfillment	ful_01K3RB2E3HJN2CWN0852WH4YJN	FULFILL_ITEM	{"quantity": 2, "reference_id": "ordli_01K3RATSK7N5Y7KJDBWG4D14BX"}	\N	\N	\N	t	2025-08-28 12:40:03.896+00	2025-08-28 12:40:04.606+00	\N	\N	\N	\N
ordchact_01K3RB2F1FDQCC21FZG45JZCW8	order_01K3RATSK48C3QC78PH0MTR68Q	2	10	ordch_01K3RB2F1GCYNK1A0MG83QKJMV	fulfillment	ful_01K3RB2E3HJN2CWN0852WH4YJN	FULFILL_ITEM	{"quantity": 1, "reference_id": "ordli_01K3RATSK84YA980GCGK2M4HZM"}	\N	\N	\N	t	2025-08-28 12:40:03.899+00	2025-08-28 12:40:04.607+00	\N	\N	\N	\N
ordchact_01K3RB2R184ES149TRB339GR5D	order_01K3RATSK48C3QC78PH0MTR68Q	3	11	ordch_01K3RB2R19KG0SVPDBGX6B8KJF	fulfillment	ful_01K3RB2E3HJN2CWN0852WH4YJN	DELIVER_ITEM	{"quantity": "2", "reference_id": "ordli_01K3RATSK7N5Y7KJDBWG4D14BX"}	\N	\N	\N	t	2025-08-28 12:40:13.098+00	2025-08-28 12:40:13.246+00	\N	\N	\N	\N
ordchact_01K3RB2R19KDFFMXNQK7RW216W	order_01K3RATSK48C3QC78PH0MTR68Q	3	12	ordch_01K3RB2R19KG0SVPDBGX6B8KJF	fulfillment	ful_01K3RB2E3HJN2CWN0852WH4YJN	DELIVER_ITEM	{"quantity": "1", "reference_id": "ordli_01K3RATSK84YA980GCGK2M4HZM"}	\N	\N	\N	t	2025-08-28 12:40:13.098+00	2025-08-28 12:40:13.246+00	\N	\N	\N	\N
\.


--
-- Data for Name: order_claim; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.order_claim (id, order_id, return_id, order_version, display_id, type, no_notification, refund_amount, raw_refund_amount, metadata, created_at, updated_at, deleted_at, canceled_at, created_by) FROM stdin;
\.


--
-- Data for Name: order_claim_item; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.order_claim_item (id, claim_id, item_id, is_additional_item, reason, quantity, raw_quantity, note, metadata, created_at, updated_at, deleted_at) FROM stdin;
\.


--
-- Data for Name: order_claim_item_image; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.order_claim_item_image (id, claim_item_id, url, metadata, created_at, updated_at, deleted_at) FROM stdin;
\.


--
-- Data for Name: order_credit_line; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.order_credit_line (id, order_id, reference, reference_id, amount, raw_amount, metadata, created_at, updated_at, deleted_at) FROM stdin;
ordcl_01K3NFJZD2K8GTKGAQBCZ6A990	order_01K3K6SNVBP9DD8Z3NXVKQ6JTP	payment_collection	pay_col_01K3K6RWPN2FP485W3GD4CF9BD	16	{"value": "16", "precision": 20}	\N	2025-08-27 10:01:15.939+00	2025-08-27 10:01:15.939+00	\N
\.


--
-- Data for Name: order_exchange; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.order_exchange (id, order_id, return_id, order_version, display_id, no_notification, allow_backorder, difference_due, raw_difference_due, metadata, created_at, updated_at, deleted_at, canceled_at, created_by) FROM stdin;
\.


--
-- Data for Name: order_exchange_item; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.order_exchange_item (id, exchange_id, item_id, quantity, raw_quantity, note, metadata, created_at, updated_at, deleted_at) FROM stdin;
\.


--
-- Data for Name: order_fulfillment; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.order_fulfillment (order_id, fulfillment_id, id, created_at, updated_at, deleted_at) FROM stdin;
order_01K3K1T0F7ECBA3R5F79S90YAS	ful_01K3K24JD8T11R77JAPP5YEDFA	ordful_01K3K24KRGXH183R22DYA5Y4XA	2025-08-26 11:27:44.474002+00	2025-08-26 11:27:44.474002+00	\N
order_01K3K3Z3BH3Z15A3GY22MY11NN	ful_01K3K4EMRVVFZAR52EV9W7V10B	ordful_01K3K4ENA9F0K1C9YMTFBYT82T	2025-08-26 12:08:11.335591+00	2025-08-26 12:08:11.335591+00	\N
order_01K3K56YR52ZEEQ9DC3PCDXYVJ	ful_01K3K5EYXWWRR88A4WAV405JP3	ordful_01K3K5F0CF93EM6H5MVS4RZBMP	2025-08-26 12:25:51.245374+00	2025-08-26 12:25:51.245374+00	\N
order_01K3RATSK48C3QC78PH0MTR68Q	ful_01K3RB2E3HJN2CWN0852WH4YJN	ordful_01K3RB2ESD97T1MY476FCZ8EYX	2025-08-28 12:40:03.525996+00	2025-08-28 12:40:03.525996+00	\N
\.


--
-- Data for Name: order_item; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.order_item (id, order_id, version, item_id, quantity, raw_quantity, fulfilled_quantity, raw_fulfilled_quantity, shipped_quantity, raw_shipped_quantity, return_requested_quantity, raw_return_requested_quantity, return_received_quantity, raw_return_received_quantity, return_dismissed_quantity, raw_return_dismissed_quantity, written_off_quantity, raw_written_off_quantity, metadata, created_at, updated_at, deleted_at, delivered_quantity, raw_delivered_quantity, unit_price, raw_unit_price, compare_at_unit_price, raw_compare_at_unit_price) FROM stdin;
orditem_01K3K1T0FQC7T04W1W6THVSSYR	order_01K3K1T0F7ECBA3R5F79S90YAS	1	ordli_01K3K1T0FMV5TCEPJPQR63BSPN	2	{"value": "2", "precision": 20}	0	{"value": "0", "precision": 20}	0	{"value": "0", "precision": 20}	0	{"value": "0", "precision": 20}	0	{"value": "0", "precision": 20}	0	{"value": "0", "precision": 20}	0	{"value": "0", "precision": 20}	\N	2025-08-26 11:21:57.51+00	2025-08-26 11:21:57.51+00	\N	0	{"value": "0", "precision": 20}	\N	\N	\N	\N
orditem_01K3K24MQZKRZ0SWF3MM7JQ17G	order_01K3K1T0F7ECBA3R5F79S90YAS	2	ordli_01K3K1T0FMV5TCEPJPQR63BSPN	2	{"value": "2", "precision": 20}	2	{"value": "2", "precision": 20}	0	{"value": "0", "precision": 20}	0	{"value": "0", "precision": 20}	0	{"value": "0", "precision": 20}	0	{"value": "0", "precision": 20}	0	{"value": "0", "precision": 20}	\N	2025-08-26 11:27:46.129+00	2025-08-26 11:27:46.129+00	\N	0	{"value": "0", "precision": 20}	10	{"value": "10", "precision": 20}	\N	\N
orditem_01K3K25FGNJDX7M74EBWSDJWZN	order_01K3K1T0F7ECBA3R5F79S90YAS	3	ordli_01K3K1T0FMV5TCEPJPQR63BSPN	2	{"value": "2", "precision": 20}	2	{"value": "2", "precision": 20}	2	{"value": "2", "precision": 20}	0	{"value": "0", "precision": 20}	0	{"value": "0", "precision": 20}	0	{"value": "0", "precision": 20}	0	{"value": "0", "precision": 20}	\N	2025-08-26 11:28:13.443+00	2025-08-26 11:28:13.443+00	\N	0	{"value": "0", "precision": 20}	10	{"value": "10", "precision": 20}	\N	\N
orditem_01K3K27FV1ZCTKNQK8SA30AMED	order_01K3K1T0F7ECBA3R5F79S90YAS	4	ordli_01K3K1T0FMV5TCEPJPQR63BSPN	2	{"value": "2", "precision": 20}	2	{"value": "2", "precision": 20}	2	{"value": "2", "precision": 20}	0	{"value": "0", "precision": 20}	0	{"value": "0", "precision": 20}	0	{"value": "0", "precision": 20}	0	{"value": "0", "precision": 20}	\N	2025-08-26 11:29:19.264+00	2025-08-26 11:29:19.264+00	\N	2	{"value": "2", "precision": 20}	10	{"value": "10", "precision": 20}	\N	\N
orditem_01K3K3Z3BMXYFYZ4B4X87NR2HY	order_01K3K3Z3BH3Z15A3GY22MY11NN	1	ordli_01K3K3Z3BKASC7KQ41BH5B4FRS	2	{"value": "2", "precision": 20}	0	{"value": "0", "precision": 20}	0	{"value": "0", "precision": 20}	0	{"value": "0", "precision": 20}	0	{"value": "0", "precision": 20}	0	{"value": "0", "precision": 20}	0	{"value": "0", "precision": 20}	\N	2025-08-26 11:59:41.436+00	2025-08-26 11:59:41.436+00	\N	0	{"value": "0", "precision": 20}	\N	\N	\N	\N
orditem_01K3K4EPCJYS526MDAAYPPKFT6	order_01K3K3Z3BH3Z15A3GY22MY11NN	2	ordli_01K3K3Z3BKASC7KQ41BH5B4FRS	2	{"value": "2", "precision": 20}	2	{"value": "2", "precision": 20}	0	{"value": "0", "precision": 20}	0	{"value": "0", "precision": 20}	0	{"value": "0", "precision": 20}	0	{"value": "0", "precision": 20}	0	{"value": "0", "precision": 20}	\N	2025-08-26 12:08:12.711+00	2025-08-26 12:08:12.711+00	\N	0	{"value": "0", "precision": 20}	10	{"value": "10", "precision": 20}	\N	\N
orditem_01K3K4FEF1BVQYAWA3RG0KPKHR	order_01K3K3Z3BH3Z15A3GY22MY11NN	3	ordli_01K3K3Z3BKASC7KQ41BH5B4FRS	2	{"value": "2", "precision": 20}	2	{"value": "2", "precision": 20}	0	{"value": "0", "precision": 20}	0	{"value": "0", "precision": 20}	0	{"value": "0", "precision": 20}	0	{"value": "0", "precision": 20}	0	{"value": "0", "precision": 20}	\N	2025-08-26 12:08:37.116+00	2025-08-26 12:08:37.116+00	\N	2	{"value": "2", "precision": 20}	10	{"value": "10", "precision": 20}	\N	\N
orditem_01K3K56YRKBGY8D9HC11ZK0R9Z	order_01K3K56YR52ZEEQ9DC3PCDXYVJ	1	ordli_01K3K56YR7MTSSM6M7CAS96HKA	1	{"value": "1", "precision": 20}	0	{"value": "0", "precision": 20}	0	{"value": "0", "precision": 20}	0	{"value": "0", "precision": 20}	0	{"value": "0", "precision": 20}	0	{"value": "0", "precision": 20}	0	{"value": "0", "precision": 20}	\N	2025-08-26 12:21:27.447+00	2025-08-26 12:21:27.447+00	\N	0	{"value": "0", "precision": 20}	\N	\N	\N	\N
orditem_01K3K56YRMXP2PX39X00295KM7	order_01K3K56YR52ZEEQ9DC3PCDXYVJ	1	ordli_01K3K56YRJ3KGZFA348A0DZSTH	1	{"value": "1", "precision": 20}	0	{"value": "0", "precision": 20}	0	{"value": "0", "precision": 20}	0	{"value": "0", "precision": 20}	0	{"value": "0", "precision": 20}	0	{"value": "0", "precision": 20}	0	{"value": "0", "precision": 20}	\N	2025-08-26 12:21:27.447+00	2025-08-26 12:21:27.447+00	\N	0	{"value": "0", "precision": 20}	\N	\N	\N	\N
orditem_01K3K5F0Y3YX91RK6KM6J42H8W	order_01K3K56YR52ZEEQ9DC3PCDXYVJ	2	ordli_01K3K56YR7MTSSM6M7CAS96HKA	1	{"value": "1", "precision": 20}	1	{"value": "1", "precision": 20}	0	{"value": "0", "precision": 20}	0	{"value": "0", "precision": 20}	0	{"value": "0", "precision": 20}	0	{"value": "0", "precision": 20}	0	{"value": "0", "precision": 20}	\N	2025-08-26 12:25:51.996+00	2025-08-26 12:25:51.996+00	\N	0	{"value": "0", "precision": 20}	5	{"value": "5", "precision": 20}	\N	\N
orditem_01K3K5F0YEJ7C20S4F265MMW2Y	order_01K3K56YR52ZEEQ9DC3PCDXYVJ	2	ordli_01K3K56YRJ3KGZFA348A0DZSTH	1	{"value": "1", "precision": 20}	1	{"value": "1", "precision": 20}	0	{"value": "0", "precision": 20}	0	{"value": "0", "precision": 20}	0	{"value": "0", "precision": 20}	0	{"value": "0", "precision": 20}	0	{"value": "0", "precision": 20}	\N	2025-08-26 12:25:51.997+00	2025-08-26 12:25:51.997+00	\N	0	{"value": "0", "precision": 20}	10	{"value": "10", "precision": 20}	\N	\N
orditem_01K3K6SNVN1423RD6A329QXFKA	order_01K3K6SNVBP9DD8Z3NXVKQ6JTP	1	ordli_01K3K6SNVEQ237YE733NBRQZ47	3	{"value": "3", "precision": 20}	0	{"value": "0", "precision": 20}	0	{"value": "0", "precision": 20}	0	{"value": "0", "precision": 20}	0	{"value": "0", "precision": 20}	0	{"value": "0", "precision": 20}	0	{"value": "0", "precision": 20}	\N	2025-08-26 12:49:09.498+00	2025-08-26 12:49:09.498+00	\N	0	{"value": "0", "precision": 20}	\N	\N	\N	\N
orditem_01K3K6WDFJPEC5FASBKZMAZFXS	order_01K3K6WDFGF32SZ8GZX1D9XKTX	1	ordli_01K3K6WDFJFJWG21DD296YH65B	1	{"value": "1", "precision": 20}	0	{"value": "0", "precision": 20}	0	{"value": "0", "precision": 20}	0	{"value": "0", "precision": 20}	0	{"value": "0", "precision": 20}	0	{"value": "0", "precision": 20}	0	{"value": "0", "precision": 20}	\N	2025-08-26 12:50:39.22+00	2025-08-26 12:50:39.22+00	\N	0	{"value": "0", "precision": 20}	\N	\N	\N	\N
orditem_01K3N60QGGXRMJ48QE1QMK46KP	order_01K3N60QG9347CXHNSCWNMDHSF	1	ordli_01K3N60QGDSZS2F39RETYG5HT5	2	{"value": "2", "precision": 20}	0	{"value": "0", "precision": 20}	0	{"value": "0", "precision": 20}	0	{"value": "0", "precision": 20}	0	{"value": "0", "precision": 20}	0	{"value": "0", "precision": 20}	0	{"value": "0", "precision": 20}	\N	2025-08-27 07:14:00.854+00	2025-08-27 07:14:00.854+00	\N	0	{"value": "0", "precision": 20}	\N	\N	\N	\N
orditem_01K3NFJZCHG3DSNP3HCCV65YDW	order_01K3K6SNVBP9DD8Z3NXVKQ6JTP	2	ordli_01K3K6SNVEQ237YE733NBRQZ47	3	{"value": "3", "precision": 20}	0	{"value": "0", "precision": 20}	0	{"value": "0", "precision": 20}	0	{"value": "0", "precision": 20}	0	{"value": "0", "precision": 20}	0	{"value": "0", "precision": 20}	0	{"value": "0", "precision": 20}	\N	2025-08-27 10:01:15.924+00	2025-08-27 10:01:15.924+00	\N	0	{"value": "0", "precision": 20}	5	{"value": "5", "precision": 20}	\N	\N
orditem_01K3P6T2RCRR6JKMRGC32SV44X	order_01K3P6T2R90Y3E2F1VV64NHK1H	1	ordli_01K3P6T2RBZ8WVJGBKK6DQTT31	1	{"value": "1", "precision": 20}	0	{"value": "0", "precision": 20}	0	{"value": "0", "precision": 20}	0	{"value": "0", "precision": 20}	0	{"value": "0", "precision": 20}	0	{"value": "0", "precision": 20}	0	{"value": "0", "precision": 20}	\N	2025-08-27 16:47:06.005+00	2025-08-27 16:47:06.006+00	\N	0	{"value": "0", "precision": 20}	\N	\N	\N	\N
orditem_01K3P8B2CQMBJS71W50MK5XM8J	order_01K3P8B2CFSZJJ9DCWJVNF9W2C	1	ordli_01K3P8B2CN4F4D4QGBMYGHXNEX	4	{"value": "4", "precision": 20}	0	{"value": "0", "precision": 20}	0	{"value": "0", "precision": 20}	0	{"value": "0", "precision": 20}	0	{"value": "0", "precision": 20}	0	{"value": "0", "precision": 20}	0	{"value": "0", "precision": 20}	\N	2025-08-27 17:13:51.259+00	2025-08-27 17:13:51.259+00	\N	0	{"value": "0", "precision": 20}	\N	\N	\N	\N
orditem_01K3R6RT665BM8B58NNCVVYAAH	order_01K3R6RT5NQX1TMHQBPDFFXBTF	1	ordli_01K3R6RT63VQGR4VH10DD7DP0B	1	{"value": "1", "precision": 20}	0	{"value": "0", "precision": 20}	0	{"value": "0", "precision": 20}	0	{"value": "0", "precision": 20}	0	{"value": "0", "precision": 20}	0	{"value": "0", "precision": 20}	0	{"value": "0", "precision": 20}	\N	2025-08-28 11:24:53.336+00	2025-08-28 11:24:53.336+00	\N	0	{"value": "0", "precision": 20}	\N	\N	\N	\N
orditem_01K3R6RT6J4E1RK8NMB8MNXGAA	order_01K3R6RT5NQX1TMHQBPDFFXBTF	1	ordli_01K3R6RT642G7BTY98YFPJWHKZ	1	{"value": "1", "precision": 20}	0	{"value": "0", "precision": 20}	0	{"value": "0", "precision": 20}	0	{"value": "0", "precision": 20}	0	{"value": "0", "precision": 20}	0	{"value": "0", "precision": 20}	0	{"value": "0", "precision": 20}	\N	2025-08-28 11:24:53.346+00	2025-08-28 11:24:53.346+00	\N	0	{"value": "0", "precision": 20}	\N	\N	\N	\N
orditem_01K3R6RT6K32ZDN9XG6EPGTMRK	order_01K3R6RT5NQX1TMHQBPDFFXBTF	1	ordli_01K3R6RT64JGKAS806VC0Y113G	1	{"value": "1", "precision": 20}	0	{"value": "0", "precision": 20}	0	{"value": "0", "precision": 20}	0	{"value": "0", "precision": 20}	0	{"value": "0", "precision": 20}	0	{"value": "0", "precision": 20}	0	{"value": "0", "precision": 20}	\N	2025-08-28 11:24:53.346+00	2025-08-28 11:24:53.346+00	\N	0	{"value": "0", "precision": 20}	\N	\N	\N	\N
orditem_01K3RATSKFRZQP46YYHW95VWG9	order_01K3RATSK48C3QC78PH0MTR68Q	1	ordli_01K3RATSK7N5Y7KJDBWG4D14BX	2	{"value": "2", "precision": 20}	0	{"value": "0", "precision": 20}	0	{"value": "0", "precision": 20}	0	{"value": "0", "precision": 20}	0	{"value": "0", "precision": 20}	0	{"value": "0", "precision": 20}	0	{"value": "0", "precision": 20}	\N	2025-08-28 12:35:52.564+00	2025-08-28 12:35:52.564+00	\N	0	{"value": "0", "precision": 20}	\N	\N	\N	\N
orditem_01K3RATSKGYCTY39K7DJBQTW0K	order_01K3RATSK48C3QC78PH0MTR68Q	1	ordli_01K3RATSK84YA980GCGK2M4HZM	1	{"value": "1", "precision": 20}	0	{"value": "0", "precision": 20}	0	{"value": "0", "precision": 20}	0	{"value": "0", "precision": 20}	0	{"value": "0", "precision": 20}	0	{"value": "0", "precision": 20}	0	{"value": "0", "precision": 20}	\N	2025-08-28 12:35:52.565+00	2025-08-28 12:35:52.565+00	\N	0	{"value": "0", "precision": 20}	\N	\N	\N	\N
orditem_01K3RB2FM1B7PBAENYN3MJ29HP	order_01K3RATSK48C3QC78PH0MTR68Q	2	ordli_01K3RATSK7N5Y7KJDBWG4D14BX	2	{"value": "2", "precision": 20}	2	{"value": "2", "precision": 20}	0	{"value": "0", "precision": 20}	0	{"value": "0", "precision": 20}	0	{"value": "0", "precision": 20}	0	{"value": "0", "precision": 20}	0	{"value": "0", "precision": 20}	\N	2025-08-28 12:40:04.604+00	2025-08-28 12:40:04.604+00	\N	0	{"value": "0", "precision": 20}	4	{"value": "4", "precision": 20}	\N	\N
orditem_01K3RB2FM84VNC4TB8JSQWYJ2W	order_01K3RATSK48C3QC78PH0MTR68Q	2	ordli_01K3RATSK84YA980GCGK2M4HZM	1	{"value": "1", "precision": 20}	1	{"value": "1", "precision": 20}	0	{"value": "0", "precision": 20}	0	{"value": "0", "precision": 20}	0	{"value": "0", "precision": 20}	0	{"value": "0", "precision": 20}	0	{"value": "0", "precision": 20}	\N	2025-08-28 12:40:04.605+00	2025-08-28 12:40:04.605+00	\N	0	{"value": "0", "precision": 20}	1	{"value": "1", "precision": 20}	\N	\N
orditem_01K3RB2R520BJJV94MADKDZ10Q	order_01K3RATSK48C3QC78PH0MTR68Q	3	ordli_01K3RATSK7N5Y7KJDBWG4D14BX	2	{"value": "2", "precision": 20}	2	{"value": "2", "precision": 20}	0	{"value": "0", "precision": 20}	0	{"value": "0", "precision": 20}	0	{"value": "0", "precision": 20}	0	{"value": "0", "precision": 20}	0	{"value": "0", "precision": 20}	\N	2025-08-28 12:40:13.246+00	2025-08-28 12:40:13.246+00	\N	2	{"value": "2", "precision": 20}	4	{"value": "4", "precision": 20}	\N	\N
orditem_01K3RB2R53NEVK39E1HEJ1MKCB	order_01K3RATSK48C3QC78PH0MTR68Q	3	ordli_01K3RATSK84YA980GCGK2M4HZM	1	{"value": "1", "precision": 20}	1	{"value": "1", "precision": 20}	0	{"value": "0", "precision": 20}	0	{"value": "0", "precision": 20}	0	{"value": "0", "precision": 20}	0	{"value": "0", "precision": 20}	0	{"value": "0", "precision": 20}	\N	2025-08-28 12:40:13.246+00	2025-08-28 12:40:13.246+00	\N	1	{"value": "1", "precision": 20}	1	{"value": "1", "precision": 20}	\N	\N
orditem_01K46A97DDXQJQNHRWSFG7VQCG	order_01K46A97DA4J7FYDFCT4R925AG	1	ordli_01K46A97DCVR2EFZQ3R1B90MC6	10000	{"value": "10000", "precision": 20}	0	{"value": "0", "precision": 20}	0	{"value": "0", "precision": 20}	0	{"value": "0", "precision": 20}	0	{"value": "0", "precision": 20}	0	{"value": "0", "precision": 20}	0	{"value": "0", "precision": 20}	\N	2025-09-02 22:55:38.927+00	2025-09-02 22:55:38.927+00	\N	0	{"value": "0", "precision": 20}	\N	\N	\N	\N
\.


--
-- Data for Name: order_line_item; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.order_line_item (id, totals_id, title, subtitle, thumbnail, variant_id, product_id, product_title, product_description, product_subtitle, product_type, product_collection, product_handle, variant_sku, variant_barcode, variant_title, variant_option_values, requires_shipping, is_discountable, is_tax_inclusive, compare_at_unit_price, raw_compare_at_unit_price, unit_price, raw_unit_price, metadata, created_at, updated_at, deleted_at, is_custom_price, product_type_id, is_giftcard) FROM stdin;
ordli_01K3K1T0FMV5TCEPJPQR63BSPN	\N	Gold from waw2	1000 / 5000	http://localhost:9000/static/1756206443175-istockphoto-119420106-612x612.jpg	variant_01K3K0ZBJCQJMWVPBB2QTC1CXY	prod_01K3K0ZAYA0A2F1SK0X6NFHV9Y	Gold from waw2	the popular one	newest	1000	gold collections 	gold-from-waw2	\N	\N	1000 / 5000	\N	t	t	t	\N	\N	10	{"value": "10", "precision": 20}	{}	2025-08-26 11:21:57.5+00	2025-08-26 11:21:57.5+00	\N	f	ptyp_01K3K010RX8RHKM77TM7GE15WA	f
ordli_01K3K3Z3BKASC7KQ41BH5B4FRS	\N	Gold from waw2	1000 / 5000	http://localhost:9000/static/1756206443175-istockphoto-119420106-612x612.jpg	variant_01K3K0ZBJCQJMWVPBB2QTC1CXY	prod_01K3K0ZAYA0A2F1SK0X6NFHV9Y	Gold from waw2	the popular one	newest	1000	gold collections 	gold-from-waw2	\N	\N	1000 / 5000	\N	t	t	t	\N	\N	10	{"value": "10", "precision": 20}	{}	2025-08-26 11:59:41.435+00	2025-08-26 11:59:41.435+00	\N	f	ptyp_01K3K010RX8RHKM77TM7GE15WA	f
ordli_01K3K56YR7MTSSM6M7CAS96HKA	\N	gold spider	2000 / 4000	http://localhost:9000/static/1756210576191-spider-net-vector-background-260nw-154742033.webp	variant_01K3K4XFNBQ31FZT2HXP2NFMS1	prod_01K3K4XF173HMHH78RHCBTZKMB	gold spider		new spGold	1000	gold collections 	gold-spider	2000000	\N	2000 / 4000	\N	t	t	t	\N	\N	5	{"value": "5", "precision": 20}	{}	2025-08-26 12:21:27.446+00	2025-08-26 12:21:27.446+00	\N	f	ptyp_01K3K010RX8RHKM77TM7GE15WA	f
ordli_01K3K56YRJ3KGZFA348A0DZSTH	\N	Gold from waw2	1000 / 5000	http://localhost:9000/static/1756206443175-istockphoto-119420106-612x612.jpg	variant_01K3K0ZBJCQJMWVPBB2QTC1CXY	prod_01K3K0ZAYA0A2F1SK0X6NFHV9Y	Gold from waw2	the popular one	newest	1000	gold collections 	gold-from-waw2	\N	\N	1000 / 5000	\N	t	t	t	\N	\N	10	{"value": "10", "precision": 20}	{}	2025-08-26 12:21:27.446+00	2025-08-26 12:21:27.446+00	\N	f	ptyp_01K3K010RX8RHKM77TM7GE15WA	f
ordli_01K3K6SNVEQ237YE733NBRQZ47	\N	gold spider	2000 / 4000	http://localhost:9000/static/1756210576191-spider-net-vector-background-260nw-154742033.webp	variant_01K3K4XFNBQ31FZT2HXP2NFMS1	prod_01K3K4XF173HMHH78RHCBTZKMB	gold spider		new spGold	1000	gold collections 	gold-spider	2000000	\N	2000 / 4000	\N	t	t	t	\N	\N	5	{"value": "5", "precision": 20}	{}	2025-08-26 12:49:09.496+00	2025-08-26 12:49:09.496+00	\N	f	ptyp_01K3K010RX8RHKM77TM7GE15WA	f
ordli_01K3K6WDFJFJWG21DD296YH65B	\N	Gold from waw2	1000 / 5000	http://localhost:9000/static/1756206443175-istockphoto-119420106-612x612.jpg	variant_01K3K0ZBJCQJMWVPBB2QTC1CXY	prod_01K3K0ZAYA0A2F1SK0X6NFHV9Y	Gold from waw2	the popular one	newest	1000	gold collections 	gold-from-waw2	\N	\N	1000 / 5000	\N	t	t	t	\N	\N	10	{"value": "10", "precision": 20}	{}	2025-08-26 12:50:39.22+00	2025-08-26 12:50:39.22+00	\N	t	ptyp_01K3K010RX8RHKM77TM7GE15WA	f
ordli_01K3N60QGDSZS2F39RETYG5HT5	\N	gold spider	2000 / 4000	http://localhost:9000/static/1756210576191-spider-net-vector-background-260nw-154742033.webp	variant_01K3K4XFNBQ31FZT2HXP2NFMS1	prod_01K3K4XF173HMHH78RHCBTZKMB	gold spider		new spGold	1000	gold collections 	gold-spider	2000000	\N	2000 / 4000	\N	t	t	t	\N	\N	5	{"value": "5", "precision": 20}	{}	2025-08-27 07:14:00.854+00	2025-08-27 07:14:00.854+00	\N	f	ptyp_01K3K010RX8RHKM77TM7GE15WA	f
ordli_01K3P6T2RBZ8WVJGBKK6DQTT31	\N	Gold from waw2	1000 / 5000	http://localhost:9000/static/1756206443175-istockphoto-119420106-612x612.jpg	variant_01K3K0ZBJCQJMWVPBB2QTC1CXY	prod_01K3K0ZAYA0A2F1SK0X6NFHV9Y	Gold from waw2	the popular one	newest	1000	gold collections 	gold-from-waw2	\N	\N	1000 / 5000	\N	t	t	t	\N	\N	10	{"value": "10", "precision": 20}	{}	2025-08-27 16:47:06.005+00	2025-08-27 16:47:06.005+00	\N	f	ptyp_01K3K010RX8RHKM77TM7GE15WA	f
ordli_01K3P8B2CN4F4D4QGBMYGHXNEX	\N	Gold from waw2	1000 / 5000	http://localhost:9000/static/1756206443175-istockphoto-119420106-612x612.jpg	variant_01K3K0ZBJCQJMWVPBB2QTC1CXY	prod_01K3K0ZAYA0A2F1SK0X6NFHV9Y	Gold from waw2	the popular one	newest	1000	gold collections 	gold-from-waw2	\N	\N	1000 / 5000	\N	t	t	t	\N	\N	10	{"value": "10", "precision": 20}	{}	2025-08-27 17:13:51.259+00	2025-08-27 17:13:51.259+00	\N	f	ptyp_01K3K010RX8RHKM77TM7GE15WA	f
ordli_01K3R6RT63VQGR4VH10DD7DP0B	\N	WAW2 Gold	1000 / Europe	\N	variant_01K3PQRR0YFXSX84JEQ60ZQQX0	prod_01K3PQRQSJWEKBNQS5TX66BY82	WAW2 Gold	Official in-game currency for World at War 2. Fast and secure delivery.		digital	World at War 2 Products	waw2-gold	WAW2-1000-EU	\N	1000 / Europe	\N	t	t	t	\N	\N	1	{"value": "1", "precision": 20}	{}	2025-08-28 11:24:53.335+00	2025-08-28 11:24:53.335+00	\N	f	ptyp_01K3PNP0CBNPR6AR4TXMA9QQPJ	f
ordli_01K3R6RT642G7BTY98YFPJWHKZ	\N	WAW2 Gold	5000 / Europe	\N	variant_01K3PQRR113SDAYKEJFC5WJHH0	prod_01K3PQRQSJWEKBNQS5TX66BY82	WAW2 Gold	Official in-game currency for World at War 2. Fast and secure delivery.		digital	World at War 2 Products	waw2-gold	WAW2-5000-EU	\N	5000 / Europe	\N	t	t	t	\N	\N	4.5	{"value": "4.5", "precision": 20}	{}	2025-08-28 11:24:53.335+00	2025-08-28 11:24:53.335+00	\N	f	ptyp_01K3PNP0CBNPR6AR4TXMA9QQPJ	f
ordli_01K3R6RT64JGKAS806VC0Y113G	\N	WAW2 Gold	5000 / US	\N	variant_01K3PQRR1J2FTV9G89551RJK9J	prod_01K3PQRQSJWEKBNQS5TX66BY82	WAW2 Gold	Official in-game currency for World at War 2. Fast and secure delivery.		digital	World at War 2 Products	waw2-gold	WAW2-5000-US	\N	5000 / US	\N	t	t	t	\N	\N	8	{"value": "8", "precision": 20}	{}	2025-08-28 11:24:53.335+00	2025-08-28 11:24:53.335+00	\N	f	ptyp_01K3PNP0CBNPR6AR4TXMA9QQPJ	f
ordli_01K3RATSK7N5Y7KJDBWG4D14BX	\N	WAW2 Power-up Pack	Default variant	\N	variant_01K3R7V8304P78G3GJ234P2E35	prod_01K3R7V7GWZSGEEYH9BEV3JB94	WAW2 Power-up Pack	A set of essential bonuses to improve your gaming experience in WAW2.		digital	World at War 2 Products	waw2-power-up-pack	WAW2-PUP-01	\N	Default variant	\N	t	t	t	\N	\N	4	{"value": "4", "precision": 20}	{}	2025-08-28 12:35:52.564+00	2025-08-28 12:35:52.564+00	\N	f	ptyp_01K3PNP0CBNPR6AR4TXMA9QQPJ	f
ordli_01K3RATSK84YA980GCGK2M4HZM	\N	WAW2 Gold	1000 / Europe	\N	variant_01K3PQRR0YFXSX84JEQ60ZQQX0	prod_01K3PQRQSJWEKBNQS5TX66BY82	WAW2 Gold	Official in-game currency for World at War 2. Fast and secure delivery.		digital	World at War 2 Products	waw2-gold	WAW2-1000-EU	\N	1000 / Europe	\N	t	t	t	\N	\N	1	{"value": "1", "precision": 20}	{}	2025-08-28 12:35:52.564+00	2025-08-28 12:35:52.564+00	\N	f	ptyp_01K3PNP0CBNPR6AR4TXMA9QQPJ	f
ordli_01K46A97DCVR2EFZQ3R1B90MC6	\N	WOW Retail	PC / US / Alliance	http://localhost:9000/static/1756821126717-Gemini_Generated_Image_74qxcs74qxcs74qx.png	variant_01K45B65SXYJNF4Q8CXWF43RSQ	prod_01K45B60NB35W28N7FDKDVPCQW	WOW Retail			Gaming currencies	WoW	wow-retail	\N	\N	PC / US / Alliance	\N	t	t	t	\N	\N	0.05	{"value": "0.05", "precision": 20}	{}	2025-09-02 22:55:38.927+00	2025-09-02 22:55:38.927+00	\N	f	ptyp_01K45964852NXR1ZB5VZNYKMAK	f
\.


--
-- Data for Name: order_line_item_adjustment; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.order_line_item_adjustment (id, description, promotion_id, code, amount, raw_amount, provider_id, created_at, updated_at, item_id, deleted_at) FROM stdin;
\.


--
-- Data for Name: order_line_item_tax_line; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.order_line_item_tax_line (id, description, tax_rate_id, code, rate, raw_rate, provider_id, created_at, updated_at, item_id, deleted_at) FROM stdin;
\.


--
-- Data for Name: order_order_company_company; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.order_order_company_company (order_id, company_id, id, created_at, updated_at, deleted_at) FROM stdin;
\.


--
-- Data for Name: order_payment_collection; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.order_payment_collection (order_id, payment_collection_id, id, created_at, updated_at, deleted_at) FROM stdin;
order_01K3K1T0F7ECBA3R5F79S90YAS	pay_col_01K3K1SSD7RNEHQ60YWADD4Z8E	ordpay_01K3K1T1B4F0M3W82JQVXZ81DK	2025-08-26 11:21:58.370805+00	2025-08-26 11:21:58.370805+00	\N
order_01K3K3Z3BH3Z15A3GY22MY11NN	pay_col_01K3K3YXT2KMZ894WDHJ8NG0HZ	ordpay_01K3K3Z41XSMNWC21BN7BNNPFZ	2025-08-26 11:59:42.134079+00	2025-08-26 11:59:42.134079+00	\N
order_01K3K56YR52ZEEQ9DC3PCDXYVJ	pay_col_01K3K56P8F4S65WN00MSCK6H9D	ordpay_01K3K56ZKBKB795RBVYYCAMBVG	2025-08-26 12:21:28.299054+00	2025-08-26 12:21:28.299054+00	\N
order_01K3K6SNVBP9DD8Z3NXVKQ6JTP	pay_col_01K3K6RWPN2FP485W3GD4CF9BD	ordpay_01K3K6SPMKR0X7GKK2K55PW5ZF	2025-08-26 12:49:10.291086+00	2025-08-26 12:49:10.291086+00	\N
order_01K3N60QG9347CXHNSCWNMDHSF	pay_col_01K3N60E657361R46RHSRFJ9MP	ordpay_01K3N60R95TE9V1R3XW564CRKZ	2025-08-27 07:14:01.635712+00	2025-08-27 07:14:01.635712+00	\N
order_01K3P6T2R90Y3E2F1VV64NHK1H	pay_col_01K3P6S325NYKSDNCTZE3WNDKQ	ordpay_01K3P6T3D8NSCMYXP8E34RCBYP	2025-08-27 16:47:06.66339+00	2025-08-27 16:47:06.66339+00	\N
order_01K3P8B2CFSZJJ9DCWJVNF9W2C	pay_col_01K3P85WK1NSED4YJDMP775Q50	ordpay_01K3P8B377V1ZYK1B0YKRERMR9	2025-08-27 17:13:52.098066+00	2025-08-27 17:13:52.098066+00	\N
order_01K3PVS1QG183N2DQNJH23Q21P	pay_col_01K3PVRV83FJ5STB79X958WH85	ordpay_01K3PVS2DY96CPBC6GTRF66V9D	2025-08-27 22:53:32.989542+00	2025-08-27 22:53:32.989542+00	\N
order_01K3R6RT5NQX1TMHQBPDFFXBTF	pay_col_01K3QTQNPY5KGDZJ0HF2VF4W6R	ordpay_01K3R6RV03V5Q8KMSKSP8SBD18	2025-08-28 11:24:54.145674+00	2025-08-28 11:24:54.145674+00	\N
order_01K3RATSK48C3QC78PH0MTR68Q	pay_col_01K3RATHH3A1YBZWWT9SFMCHVP	ordpay_01K3RATT8TW37VQ335RCM8X587	2025-08-28 12:35:53.239373+00	2025-08-28 12:35:53.239373+00	\N
order_01K46A97DA4J7FYDFCT4R925AG	pay_col_01K46A7HVP7A53RDGYDKKSQQ6Q	ordpay_01K46A97KB51FP5HZM7P22FBM3	2025-09-02 22:55:39.111827+00	2025-09-02 22:55:39.111827+00	\N
\.


--
-- Data for Name: order_promotion; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.order_promotion (order_id, promotion_id, id, created_at, updated_at, deleted_at) FROM stdin;
\.


--
-- Data for Name: order_shipping; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.order_shipping (id, order_id, version, shipping_method_id, created_at, updated_at, deleted_at, return_id, claim_id, exchange_id) FROM stdin;
ordspmv_01K3K1T0F5Y49BDK3JWRE9SB1Q	order_01K3K1T0F7ECBA3R5F79S90YAS	1	ordsm_01K3K1T0F5M1W22RAPVX69V936	2025-08-26 11:21:57.513+00	2025-08-26 11:21:57.513+00	\N	\N	\N	\N
ordspmv_01K3K24MRVJ2NWWQH0S6BEP7XR	order_01K3K1T0F7ECBA3R5F79S90YAS	2	ordsm_01K3K1T0F5M1W22RAPVX69V936	2025-08-26 11:21:57.513+00	2025-08-26 11:21:57.513+00	\N	\N	\N	\N
ordspmv_01K3K25FH4V5KA6SSP0WW51P1H	order_01K3K1T0F7ECBA3R5F79S90YAS	3	ordsm_01K3K1T0F5M1W22RAPVX69V936	2025-08-26 11:21:57.513+00	2025-08-26 11:21:57.513+00	\N	\N	\N	\N
ordspmv_01K3K27FV4E7A7KQ32SDK8HMV1	order_01K3K1T0F7ECBA3R5F79S90YAS	4	ordsm_01K3K1T0F5M1W22RAPVX69V936	2025-08-26 11:21:57.513+00	2025-08-26 11:21:57.513+00	\N	\N	\N	\N
ordspmv_01K3K3Z3BGZJ1SJHMC8XGM57PG	order_01K3K3Z3BH3Z15A3GY22MY11NN	1	ordsm_01K3K3Z3BGWDBY0S0TTRSM2MDC	2025-08-26 11:59:41.439+00	2025-08-26 11:59:41.439+00	\N	\N	\N	\N
ordspmv_01K3K4EPCW1SS013Q0H6F2D3NJ	order_01K3K3Z3BH3Z15A3GY22MY11NN	2	ordsm_01K3K3Z3BGWDBY0S0TTRSM2MDC	2025-08-26 11:59:41.439+00	2025-08-26 11:59:41.439+00	\N	\N	\N	\N
ordspmv_01K3K4FEF4BD0EDS653VYA7JX1	order_01K3K3Z3BH3Z15A3GY22MY11NN	3	ordsm_01K3K3Z3BGWDBY0S0TTRSM2MDC	2025-08-26 11:59:41.439+00	2025-08-26 11:59:41.439+00	\N	\N	\N	\N
ordspmv_01K3K56YR42N239VQKVFGC8V8C	order_01K3K56YR52ZEEQ9DC3PCDXYVJ	1	ordsm_01K3K56YR4QYD35NA3H2CVX35B	2025-08-26 12:21:27.447+00	2025-08-26 12:21:27.447+00	\N	\N	\N	\N
ordspmv_01K3K5F0YJSQ0VBK56SP6NZERF	order_01K3K56YR52ZEEQ9DC3PCDXYVJ	2	ordsm_01K3K56YR4QYD35NA3H2CVX35B	2025-08-26 12:21:27.447+00	2025-08-26 12:21:27.447+00	\N	\N	\N	\N
ordspmv_01K3K6SNVA04RZYEFK623MGCS5	order_01K3K6SNVBP9DD8Z3NXVKQ6JTP	1	ordsm_01K3K6SNV9XQPTKMX6G6V5JX9T	2025-08-26 12:49:09.499+00	2025-08-26 12:49:09.499+00	\N	\N	\N	\N
ordspmv_01K3N60QG8WWESB8P2TKJS53SQ	order_01K3N60QG9347CXHNSCWNMDHSF	1	ordsm_01K3N60QG8SSGTGXCD5VQTYB3W	2025-08-27 07:14:00.856+00	2025-08-27 07:14:00.856+00	\N	\N	\N	\N
ordspmv_01K3NFJZCZ67NGBNM9DWMMAW4Q	order_01K3K6SNVBP9DD8Z3NXVKQ6JTP	2	ordsm_01K3K6SNV9XQPTKMX6G6V5JX9T	2025-08-26 12:49:09.499+00	2025-08-26 12:49:09.499+00	\N	\N	\N	\N
ordspmv_01K3P6T2R8NTKBKXMF80307M3D	order_01K3P6T2R90Y3E2F1VV64NHK1H	1	ordsm_01K3P6T2R82JP28HBDBWHFGNQT	2025-08-27 16:47:06.007+00	2025-08-27 16:47:06.007+00	\N	\N	\N	\N
ordspmv_01K3P8B2CDD0QASCKHMVVR4B04	order_01K3P8B2CFSZJJ9DCWJVNF9W2C	1	ordsm_01K3P8B2CDWX1SW79D3FNZ01NF	2025-08-27 17:13:51.26+00	2025-08-27 17:13:51.26+00	\N	\N	\N	\N
ordspmv_01K3PVS1QDEXYVYX1HY6WQVY86	order_01K3PVS1QG183N2DQNJH23Q21P	1	ordsm_01K3PVS1QCAS8WB40AJW6842SR	2025-08-27 22:53:32.278+00	2025-08-27 22:53:32.278+00	\N	\N	\N	\N
ordspmv_01K3R6RT5KGEGM45K2STH4NC2Y	order_01K3R6RT5NQX1TMHQBPDFFXBTF	1	ordsm_01K3R6RT5KCDXK0PBF1P0RX9HF	2025-08-28 11:24:53.348+00	2025-08-28 11:24:53.348+00	\N	\N	\N	\N
ordspmv_01K3RATSK331WPPGW5BT3Q57WB	order_01K3RATSK48C3QC78PH0MTR68Q	1	ordsm_01K3RATSK3W4TK1ZQEK0KQ291A	2025-08-28 12:35:52.565+00	2025-08-28 12:35:52.565+00	\N	\N	\N	\N
ordspmv_01K3RB2FMHAPP8S3HBPY7NMB3Z	order_01K3RATSK48C3QC78PH0MTR68Q	2	ordsm_01K3RATSK3W4TK1ZQEK0KQ291A	2025-08-28 12:35:52.565+00	2025-08-28 12:35:52.565+00	\N	\N	\N	\N
ordspmv_01K3RB2R55A26X6Y6KAP40EXNP	order_01K3RATSK48C3QC78PH0MTR68Q	3	ordsm_01K3RATSK3W4TK1ZQEK0KQ291A	2025-08-28 12:35:52.565+00	2025-08-28 12:35:52.565+00	\N	\N	\N	\N
ordspmv_01K46A97D99ZNNZH2XXER5KCSS	order_01K46A97DA4J7FYDFCT4R925AG	1	ordsm_01K46A97D9XRWPGG31GHW4C05H	2025-09-02 22:55:38.928+00	2025-09-02 22:55:38.928+00	\N	\N	\N	\N
\.


--
-- Data for Name: order_shipping_method; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.order_shipping_method (id, name, description, amount, raw_amount, is_tax_inclusive, shipping_option_id, data, metadata, created_at, updated_at, deleted_at, is_custom_amount) FROM stdin;
ordsm_01K3K1T0F5M1W22RAPVX69V936	Europe 	\N	10	{"value": "10", "precision": 20}	t	so_01K3K0GAE53B8WTBZ373KG20K4	{}	\N	2025-08-26 11:21:57.513+00	2025-08-26 11:21:57.513+00	\N	f
ordsm_01K3K3Z3BGWDBY0S0TTRSM2MDC	Europe 	\N	10	{"value": "10", "precision": 20}	t	so_01K3K0J8XND6KKYMEJ6C6M2X8C	{}	\N	2025-08-26 11:59:41.438+00	2025-08-26 11:59:41.438+00	\N	f
ordsm_01K3K56YR4QYD35NA3H2CVX35B	Europe 	\N	10	{"value": "10", "precision": 20}	t	so_01K3K0J8XND6KKYMEJ6C6M2X8C	{}	\N	2025-08-26 12:21:27.447+00	2025-08-26 12:21:27.447+00	\N	f
ordsm_01K3K6SNV9XQPTKMX6G6V5JX9T	First	\N	1	{"value": "1", "precision": 20}	t	so_01K3K5PSNBHEQ2Z73JPSF6KYFK	{}	\N	2025-08-26 12:49:09.498+00	2025-08-26 12:49:09.498+00	\N	f
ordsm_01K3N60QG8SSGTGXCD5VQTYB3W	First	\N	1	{"value": "1", "precision": 20}	t	so_01K3K5PSNBHEQ2Z73JPSF6KYFK	{}	\N	2025-08-27 07:14:00.855+00	2025-08-27 07:14:00.855+00	\N	f
ordsm_01K3P6T2R82JP28HBDBWHFGNQT	First	\N	1	{"value": "1", "precision": 20}	t	so_01K3K5PSNBHEQ2Z73JPSF6KYFK	{}	\N	2025-08-27 16:47:06.007+00	2025-08-27 16:47:06.007+00	\N	f
ordsm_01K3P8B2CDWX1SW79D3FNZ01NF	First	\N	1	{"value": "1", "precision": 20}	t	so_01K3K5PSNBHEQ2Z73JPSF6KYFK	{}	\N	2025-08-27 17:13:51.26+00	2025-08-27 17:13:51.26+00	\N	f
ordsm_01K3PVS1QCAS8WB40AJW6842SR	Mail	\N	1	{"value": "1", "precision": 20}	t	so_01K3PAD9DT4A3Q7YZKHE4VKX0A	{}	\N	2025-08-27 22:53:32.278+00	2025-08-27 22:53:32.278+00	\N	f
ordsm_01K3R6RT5KCDXK0PBF1P0RX9HF	 Instant Delivery	\N	0	{"value": "0", "precision": 20}	t	so_01K3QSZRVZ78AQC2KZRCS6GFBR	{}	\N	2025-08-28 11:24:53.347+00	2025-08-28 11:24:53.347+00	\N	f
ordsm_01K3RATSK3W4TK1ZQEK0KQ291A	 Instant Delivery	\N	0	{"value": "0", "precision": 20}	t	so_01K3QSZRVZ78AQC2KZRCS6GFBR	{}	\N	2025-08-28 12:35:52.565+00	2025-08-28 12:35:52.565+00	\N	f
ordsm_01K46A97D9XRWPGG31GHW4C05H	 Instant Delivery	\N	0	{"value": "0", "precision": 20}	t	so_01K3QSZRVZ78AQC2KZRCS6GFBR	{}	\N	2025-09-02 22:55:38.928+00	2025-09-02 22:55:38.928+00	\N	f
\.


--
-- Data for Name: order_shipping_method_adjustment; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.order_shipping_method_adjustment (id, description, promotion_id, code, amount, raw_amount, provider_id, created_at, updated_at, shipping_method_id, deleted_at) FROM stdin;
\.


--
-- Data for Name: order_shipping_method_tax_line; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.order_shipping_method_tax_line (id, description, tax_rate_id, code, rate, raw_rate, provider_id, created_at, updated_at, shipping_method_id, deleted_at) FROM stdin;
\.


--
-- Data for Name: order_summary; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.order_summary (id, order_id, version, totals, created_at, updated_at, deleted_at) FROM stdin;
ordsum_01K3K1T0EZTNCJKR5JJH5B2QP4	order_01K3K1T0F7ECBA3R5F79S90YAS	1	{"paid_total": 30, "raw_paid_total": {"value": "30", "precision": 20}, "refunded_total": 0, "accounting_total": 30, "credit_line_total": 0, "transaction_total": 30, "pending_difference": 0, "raw_refunded_total": {"value": "0", "precision": 20}, "current_order_total": 30, "original_order_total": 30, "raw_accounting_total": {"value": "30", "precision": 20}, "raw_credit_line_total": {"value": "0", "precision": 20}, "raw_transaction_total": {"value": "30", "precision": 20}, "raw_pending_difference": {"value": "0", "precision": 20}, "raw_current_order_total": {"value": "30", "precision": 20}, "raw_original_order_total": {"value": "30", "precision": 20}}	2025-08-26 11:21:57.512+00	2025-08-26 11:24:02.305+00	\N
ordsum_01K3K24MRDSJ9NJB4D1WG9P819	order_01K3K1T0F7ECBA3R5F79S90YAS	2	{"paid_total": 30, "raw_paid_total": {"value": "30", "precision": 20}, "refunded_total": 0, "accounting_total": 30, "credit_line_total": 0, "transaction_total": 30, "pending_difference": 0, "raw_refunded_total": {"value": "0", "precision": 20}, "current_order_total": 30, "original_order_total": 30, "raw_accounting_total": {"value": "30", "precision": 20}, "raw_credit_line_total": {"value": "0", "precision": 20}, "raw_transaction_total": {"value": "30", "precision": 20}, "raw_pending_difference": {"value": "0", "precision": 20}, "raw_current_order_total": {"value": "30", "precision": 20}, "raw_original_order_total": {"value": "30", "precision": 20}}	2025-08-26 11:27:46.131+00	2025-08-26 11:27:46.131+00	\N
ordsum_01K3K25FH23PRAY35YMEKMTJ0M	order_01K3K1T0F7ECBA3R5F79S90YAS	3	{"paid_total": 30, "raw_paid_total": {"value": "30", "precision": 20}, "refunded_total": 0, "accounting_total": 30, "credit_line_total": 0, "transaction_total": 30, "pending_difference": 0, "raw_refunded_total": {"value": "0", "precision": 20}, "current_order_total": 30, "original_order_total": 30, "raw_accounting_total": {"value": "30", "precision": 20}, "raw_credit_line_total": {"value": "0", "precision": 20}, "raw_transaction_total": {"value": "30", "precision": 20}, "raw_pending_difference": {"value": "0", "precision": 20}, "raw_current_order_total": {"value": "30", "precision": 20}, "raw_original_order_total": {"value": "30", "precision": 20}}	2025-08-26 11:28:13.443+00	2025-08-26 11:28:13.443+00	\N
ordsum_01K3K27FV37ZSEPVMG2CCYJ5WA	order_01K3K1T0F7ECBA3R5F79S90YAS	4	{"paid_total": 30, "raw_paid_total": {"value": "30", "precision": 20}, "refunded_total": 0, "accounting_total": 30, "credit_line_total": 0, "transaction_total": 30, "pending_difference": 0, "raw_refunded_total": {"value": "0", "precision": 20}, "current_order_total": 30, "original_order_total": 30, "raw_accounting_total": {"value": "30", "precision": 20}, "raw_credit_line_total": {"value": "0", "precision": 20}, "raw_transaction_total": {"value": "30", "precision": 20}, "raw_pending_difference": {"value": "0", "precision": 20}, "raw_current_order_total": {"value": "30", "precision": 20}, "raw_original_order_total": {"value": "30", "precision": 20}}	2025-08-26 11:29:19.265+00	2025-08-26 11:29:19.265+00	\N
ordsum_01K3K3Z3BF9XKZBBFNP2DMNFTW	order_01K3K3Z3BH3Z15A3GY22MY11NN	1	{"paid_total": 30, "raw_paid_total": {"value": "30", "precision": 20}, "refunded_total": 0, "accounting_total": 30, "credit_line_total": 0, "transaction_total": 30, "pending_difference": 0, "raw_refunded_total": {"value": "0", "precision": 20}, "current_order_total": 30, "original_order_total": 30, "raw_accounting_total": {"value": "30", "precision": 20}, "raw_credit_line_total": {"value": "0", "precision": 20}, "raw_transaction_total": {"value": "30", "precision": 20}, "raw_pending_difference": {"value": "0", "precision": 20}, "raw_current_order_total": {"value": "30", "precision": 20}, "raw_original_order_total": {"value": "30", "precision": 20}}	2025-08-26 11:59:41.436+00	2025-08-26 12:07:45.57+00	\N
ordsum_01K3K4EPCTX3A3BBWBAYT4N5GV	order_01K3K3Z3BH3Z15A3GY22MY11NN	2	{"paid_total": 30, "raw_paid_total": {"value": "30", "precision": 20}, "refunded_total": 0, "accounting_total": 30, "credit_line_total": 0, "transaction_total": 30, "pending_difference": 0, "raw_refunded_total": {"value": "0", "precision": 20}, "current_order_total": 30, "original_order_total": 30, "raw_accounting_total": {"value": "30", "precision": 20}, "raw_credit_line_total": {"value": "0", "precision": 20}, "raw_transaction_total": {"value": "30", "precision": 20}, "raw_pending_difference": {"value": "0", "precision": 20}, "raw_current_order_total": {"value": "30", "precision": 20}, "raw_original_order_total": {"value": "30", "precision": 20}}	2025-08-26 12:08:12.72+00	2025-08-26 12:08:12.72+00	\N
ordsum_01K3K4FEF37MCAA1AKT2CD9M5D	order_01K3K3Z3BH3Z15A3GY22MY11NN	3	{"paid_total": 30, "raw_paid_total": {"value": "30", "precision": 20}, "refunded_total": 0, "accounting_total": 30, "credit_line_total": 0, "transaction_total": 30, "pending_difference": 0, "raw_refunded_total": {"value": "0", "precision": 20}, "current_order_total": 30, "original_order_total": 30, "raw_accounting_total": {"value": "30", "precision": 20}, "raw_credit_line_total": {"value": "0", "precision": 20}, "raw_transaction_total": {"value": "30", "precision": 20}, "raw_pending_difference": {"value": "0", "precision": 20}, "raw_current_order_total": {"value": "30", "precision": 20}, "raw_original_order_total": {"value": "30", "precision": 20}}	2025-08-26 12:08:37.116+00	2025-08-26 12:08:37.116+00	\N
ordsum_01K3K56YR2D448FZ8XSFQPG26V	order_01K3K56YR52ZEEQ9DC3PCDXYVJ	1	{"paid_total": 25, "raw_paid_total": {"value": "25", "precision": 20}, "refunded_total": 0, "accounting_total": 25, "credit_line_total": 0, "transaction_total": 25, "pending_difference": 0, "raw_refunded_total": {"value": "0", "precision": 20}, "current_order_total": 25, "original_order_total": 25, "raw_accounting_total": {"value": "25", "precision": 20}, "raw_credit_line_total": {"value": "0", "precision": 20}, "raw_transaction_total": {"value": "25", "precision": 20}, "raw_pending_difference": {"value": "0", "precision": 20}, "raw_current_order_total": {"value": "25", "precision": 20}, "raw_original_order_total": {"value": "25", "precision": 20}}	2025-08-26 12:21:27.447+00	2025-08-26 12:25:01.755+00	\N
ordsum_01K3K5F0YG65TZQ57T3QM6P7EA	order_01K3K56YR52ZEEQ9DC3PCDXYVJ	2	{"paid_total": 25, "raw_paid_total": {"value": "25", "precision": 20}, "refunded_total": 0, "accounting_total": 25, "credit_line_total": 0, "transaction_total": 25, "pending_difference": 0, "raw_refunded_total": {"value": "0", "precision": 20}, "current_order_total": 25, "original_order_total": 25, "raw_accounting_total": {"value": "25", "precision": 20}, "raw_credit_line_total": {"value": "0", "precision": 20}, "raw_transaction_total": {"value": "25", "precision": 20}, "raw_pending_difference": {"value": "0", "precision": 20}, "raw_current_order_total": {"value": "25", "precision": 20}, "raw_original_order_total": {"value": "25", "precision": 20}}	2025-08-26 12:25:51.998+00	2025-08-26 12:25:51.998+00	\N
ordsum_01K3K6SNV86RBRR24JE69Q78N0	order_01K3K6SNVBP9DD8Z3NXVKQ6JTP	1	{"paid_total": 0, "raw_paid_total": {"value": "0", "precision": 20}, "refunded_total": 0, "accounting_total": 16, "credit_line_total": 0, "transaction_total": 0, "pending_difference": 16, "raw_refunded_total": {"value": "0", "precision": 20}, "current_order_total": 16, "original_order_total": 16, "raw_accounting_total": {"value": "16", "precision": 20}, "raw_credit_line_total": {"value": "0", "precision": 20}, "raw_transaction_total": {"value": "0", "precision": 20}, "raw_pending_difference": {"value": "16", "precision": 20}, "raw_current_order_total": {"value": "16", "precision": 20}, "raw_original_order_total": {"value": "16", "precision": 20}}	2025-08-26 12:49:09.498+00	2025-08-26 12:49:09.498+00	\N
ordsum_01K3K6WDF608YTNY5248XGC8ES	order_01K3K6WDFGF32SZ8GZX1D9XKTX	1	{"paid_total": 0, "raw_paid_total": {"value": "0", "precision": 20}, "refunded_total": 0, "accounting_total": 10, "credit_line_total": 0, "transaction_total": 0, "pending_difference": 10, "raw_refunded_total": {"value": "0", "precision": 20}, "current_order_total": 10, "original_order_total": 10, "raw_accounting_total": {"value": "10", "precision": 20}, "raw_credit_line_total": {"value": "0", "precision": 20}, "raw_transaction_total": {"value": "0", "precision": 20}, "raw_pending_difference": {"value": "10", "precision": 20}, "raw_current_order_total": {"value": "10", "precision": 20}, "raw_original_order_total": {"value": "10", "precision": 20}}	2025-08-26 12:50:39.22+00	2025-08-26 12:50:39.221+00	\N
ordsum_01K3N60QG6V0Q4K1392F5X1Q71	order_01K3N60QG9347CXHNSCWNMDHSF	1	{"paid_total": 11, "raw_paid_total": {"value": "11", "precision": 20}, "refunded_total": 0, "accounting_total": 11, "credit_line_total": 0, "transaction_total": 11, "pending_difference": 0, "raw_refunded_total": {"value": "0", "precision": 20}, "current_order_total": 11, "original_order_total": 11, "raw_accounting_total": {"value": "11", "precision": 20}, "raw_credit_line_total": {"value": "0", "precision": 20}, "raw_transaction_total": {"value": "11", "precision": 20}, "raw_pending_difference": {"value": "0", "precision": 20}, "raw_current_order_total": {"value": "11", "precision": 20}, "raw_original_order_total": {"value": "11", "precision": 20}}	2025-08-27 07:14:00.855+00	2025-08-27 10:00:57.947+00	\N
ordsum_01K3NFJZCTDY4H4Q0NC3P9CV88	order_01K3K6SNVBP9DD8Z3NXVKQ6JTP	2	{"paid_total": 0, "raw_paid_total": {"value": "0", "precision": 20}, "refunded_total": 0, "accounting_total": 0, "credit_line_total": 16, "transaction_total": 0, "pending_difference": 0, "raw_refunded_total": {"value": "0", "precision": 20}, "current_order_total": 0, "original_order_total": 16, "raw_accounting_total": {"value": "0", "precision": 20}, "raw_credit_line_total": {"value": "16", "precision": 20}, "raw_transaction_total": {"value": "0", "precision": 20}, "raw_pending_difference": {"value": "0", "precision": 20}, "raw_current_order_total": {"value": "0", "precision": 20}, "raw_original_order_total": {"value": "16", "precision": 20}}	2025-08-27 10:01:15.932+00	2025-08-27 10:01:15.932+00	\N
ordsum_01K3P6T2R4A550TQQVW1SC17TQ	order_01K3P6T2R90Y3E2F1VV64NHK1H	1	{"paid_total": 0, "raw_paid_total": {"value": "0", "precision": 20}, "refunded_total": 0, "accounting_total": 11, "credit_line_total": 0, "transaction_total": 0, "pending_difference": 11, "raw_refunded_total": {"value": "0", "precision": 20}, "current_order_total": 11, "original_order_total": 11, "raw_accounting_total": {"value": "11", "precision": 20}, "raw_credit_line_total": {"value": "0", "precision": 20}, "raw_transaction_total": {"value": "0", "precision": 20}, "raw_pending_difference": {"value": "11", "precision": 20}, "raw_current_order_total": {"value": "11", "precision": 20}, "raw_original_order_total": {"value": "11", "precision": 20}}	2025-08-27 16:47:06.006+00	2025-08-27 16:47:06.007+00	\N
ordsum_01K3P8B2CCQ13D1NA55YJ1JJC4	order_01K3P8B2CFSZJJ9DCWJVNF9W2C	1	{"paid_total": 0, "raw_paid_total": {"value": "0", "precision": 20}, "refunded_total": 0, "accounting_total": 41, "credit_line_total": 0, "transaction_total": 0, "pending_difference": 41, "raw_refunded_total": {"value": "0", "precision": 20}, "current_order_total": 41, "original_order_total": 41, "raw_accounting_total": {"value": "41", "precision": 20}, "raw_credit_line_total": {"value": "0", "precision": 20}, "raw_transaction_total": {"value": "0", "precision": 20}, "raw_pending_difference": {"value": "41", "precision": 20}, "raw_current_order_total": {"value": "41", "precision": 20}, "raw_original_order_total": {"value": "41", "precision": 20}}	2025-08-27 17:13:51.259+00	2025-08-27 17:13:51.259+00	\N
ordsum_01K3PVS1Q6YZF14KRP1885C7J3	order_01K3PVS1QG183N2DQNJH23Q21P	1	{"paid_total": 0, "raw_paid_total": {"value": "0", "precision": 20}, "refunded_total": 0, "accounting_total": 1, "credit_line_total": 0, "transaction_total": 0, "pending_difference": 1, "raw_refunded_total": {"value": "0", "precision": 20}, "current_order_total": 1, "original_order_total": 1, "raw_accounting_total": {"value": "1", "precision": 20}, "raw_credit_line_total": {"value": "0", "precision": 20}, "raw_transaction_total": {"value": "0", "precision": 20}, "raw_pending_difference": {"value": "1", "precision": 20}, "raw_current_order_total": {"value": "1", "precision": 20}, "raw_original_order_total": {"value": "1", "precision": 20}}	2025-08-27 22:53:32.277+00	2025-08-27 22:53:32.277+00	\N
ordsum_01K3R6RT5717EQ4JJFYQFRCGFB	order_01K3R6RT5NQX1TMHQBPDFFXBTF	1	{"paid_total": 0, "raw_paid_total": {"value": "0", "precision": 20}, "refunded_total": 0, "accounting_total": 13.5, "credit_line_total": 0, "transaction_total": 0, "pending_difference": 13.5, "raw_refunded_total": {"value": "0", "precision": 20}, "current_order_total": 13.5, "original_order_total": 13.5, "raw_accounting_total": {"value": "13.5", "precision": 20}, "raw_credit_line_total": {"value": "0", "precision": 20}, "raw_transaction_total": {"value": "0", "precision": 20}, "raw_pending_difference": {"value": "13.5", "precision": 20}, "raw_current_order_total": {"value": "13.5", "precision": 20}, "raw_original_order_total": {"value": "13.5", "precision": 20}}	2025-08-28 11:24:53.347+00	2025-08-28 11:24:53.347+00	\N
ordsum_01K3RATSJXW4DZRGVKAKHXT9Q5	order_01K3RATSK48C3QC78PH0MTR68Q	1	{"paid_total": 9, "raw_paid_total": {"value": "9", "precision": 20}, "refunded_total": 0, "accounting_total": 9, "credit_line_total": 0, "transaction_total": 9, "pending_difference": 0, "raw_refunded_total": {"value": "0", "precision": 20}, "current_order_total": 9, "original_order_total": 9, "raw_accounting_total": {"value": "9", "precision": 20}, "raw_credit_line_total": {"value": "0", "precision": 20}, "raw_transaction_total": {"value": "9", "precision": 20}, "raw_pending_difference": {"value": "0", "precision": 20}, "raw_current_order_total": {"value": "9", "precision": 20}, "raw_original_order_total": {"value": "9", "precision": 20}}	2025-08-28 12:35:52.565+00	2025-08-28 12:39:48.189+00	\N
ordsum_01K3RB2FMCR7SGD6PY8MYY5B51	order_01K3RATSK48C3QC78PH0MTR68Q	2	{"paid_total": 9, "raw_paid_total": {"value": "9", "precision": 20}, "refunded_total": 0, "accounting_total": 9, "credit_line_total": 0, "transaction_total": 9, "pending_difference": 0, "raw_refunded_total": {"value": "0", "precision": 20}, "current_order_total": 9, "original_order_total": 9, "raw_accounting_total": {"value": "9", "precision": 20}, "raw_credit_line_total": {"value": "0", "precision": 20}, "raw_transaction_total": {"value": "9", "precision": 20}, "raw_pending_difference": {"value": "0", "precision": 20}, "raw_current_order_total": {"value": "9", "precision": 20}, "raw_original_order_total": {"value": "9", "precision": 20}}	2025-08-28 12:40:04.605+00	2025-08-28 12:40:04.605+00	\N
ordsum_01K3RB2R54V49F5C6BFHRSFYWM	order_01K3RATSK48C3QC78PH0MTR68Q	3	{"paid_total": 9, "raw_paid_total": {"value": "9", "precision": 20}, "refunded_total": 0, "accounting_total": 9, "credit_line_total": 0, "transaction_total": 9, "pending_difference": 0, "raw_refunded_total": {"value": "0", "precision": 20}, "current_order_total": 9, "original_order_total": 9, "raw_accounting_total": {"value": "9", "precision": 20}, "raw_credit_line_total": {"value": "0", "precision": 20}, "raw_transaction_total": {"value": "9", "precision": 20}, "raw_pending_difference": {"value": "0", "precision": 20}, "raw_current_order_total": {"value": "9", "precision": 20}, "raw_original_order_total": {"value": "9", "precision": 20}}	2025-08-28 12:40:13.246+00	2025-08-28 12:40:13.246+00	\N
ordsum_01K46A97D814SA6WAPJEM66KNH	order_01K46A97DA4J7FYDFCT4R925AG	1	{"paid_total": 0, "raw_paid_total": {"value": "0", "precision": 20}, "refunded_total": 0, "accounting_total": 500, "credit_line_total": 0, "transaction_total": 0, "pending_difference": 500, "raw_refunded_total": {"value": "0", "precision": 20}, "current_order_total": 500, "original_order_total": 500, "raw_accounting_total": {"value": "500", "precision": 20}, "raw_credit_line_total": {"value": "0", "precision": 20}, "raw_transaction_total": {"value": "0", "precision": 20}, "raw_pending_difference": {"value": "500", "precision": 20}, "raw_current_order_total": {"value": "500", "precision": 20}, "raw_original_order_total": {"value": "500", "precision": 20}}	2025-09-02 22:55:38.927+00	2025-09-02 22:55:38.927+00	\N
\.


--
-- Data for Name: order_transaction; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.order_transaction (id, order_id, version, amount, raw_amount, currency_code, reference, reference_id, created_at, updated_at, deleted_at, return_id, claim_id, exchange_id) FROM stdin;
ordtrx_01K3K1XT94QSCZCPJ4XBF9KE51	order_01K3K1T0F7ECBA3R5F79S90YAS	1	30	{"value": "30", "precision": 20}	eur	capture	capt_01K3K1XT18G94V6W8QXA04RNJN	2025-08-26 11:24:02.213+00	2025-08-26 11:24:02.213+00	\N	\N	\N	\N
ordtrx_01K3K4DW1H0R631M14PWAKK7XK	order_01K3K3Z3BH3Z15A3GY22MY11NN	1	30	{"value": "30", "precision": 20}	eur	capture	capt_01K3K4DVWAMWHMNMQ0AMXQJR92	2025-08-26 12:07:45.457+00	2025-08-26 12:07:45.457+00	\N	\N	\N	\N
ordtrx_01K3K5DFZZ5WE50GHZZMWZY70F	order_01K3K56YR52ZEEQ9DC3PCDXYVJ	1	25	{"value": "25", "precision": 20}	eur	capture	capt_01K3K5DFVQEGGB105S73TDN768	2025-08-26 12:25:01.696+00	2025-08-26 12:25:01.696+00	\N	\N	\N	\N
ordtrx_01K3NFJDSHGGYZE1NYBWC4NRVD	order_01K3N60QG9347CXHNSCWNMDHSF	1	11	{"value": "11", "precision": 20}	eur	capture	capt_01K3NFJDMASG3J9PSWR3KWTN4S	2025-08-27 10:00:57.906+00	2025-08-27 10:00:57.906+00	\N	\N	\N	\N
ordtrx_01K3RB1ZMN8DY0PK1PEDAB2X71	order_01K3RATSK48C3QC78PH0MTR68Q	1	9	{"value": "9", "precision": 20}	eur	capture	capt_01K3RB1ZEX1GEVWFJ7Z2H9DWTA	2025-08-28 12:39:48.119+00	2025-08-28 12:39:48.119+00	\N	\N	\N	\N
\.


--
-- Data for Name: payment; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.payment (id, amount, raw_amount, currency_code, provider_id, data, created_at, updated_at, deleted_at, captured_at, canceled_at, payment_collection_id, payment_session_id, metadata) FROM stdin;
pay_01K3K1T1NZ81VHH8BF7G4PC0MG	30	{"value": "30", "precision": 20}	eur	pp_system_default	{}	2025-08-26 11:21:58.727+00	2025-08-26 11:24:02.024+00	\N	2025-08-26 11:24:01.987+00	\N	pay_col_01K3K1SSD7RNEHQ60YWADD4Z8E	payses_01K3K1SSNJBDMKVEDJYB5DS7N5	\N
pay_01K3K3Z4BAEAP9F5ZQ85FA7T7V	30	{"value": "30", "precision": 20}	eur	pp_system_default	{}	2025-08-26 11:59:42.443+00	2025-08-26 12:07:45.342+00	\N	2025-08-26 12:07:45.304+00	\N	pay_col_01K3K3YXT2KMZ894WDHJ8NG0HZ	payses_01K3K3YY20VXVSGVPVM84BY394	\N
pay_01K3K5708EPFBS7JVXJWSD06JH	25	{"value": "25", "precision": 20}	eur	pp_system_default	{}	2025-08-26 12:21:28.976+00	2025-08-26 12:25:01.59+00	\N	2025-08-26 12:25:01.569+00	\N	pay_col_01K3K56P8F4S65WN00MSCK6H9D	payses_01K3K56PJ4ANBMTEATE27Q9FED	\N
pay_01K3N60RVAMYTC7DYNA9K1J1RQ	11	{"value": "11", "precision": 20}	eur	pp_system_default	{}	2025-08-27 07:14:02.222+00	2025-08-27 10:00:57.784+00	\N	2025-08-27 10:00:57.767+00	\N	pay_col_01K3N60E657361R46RHSRFJ9MP	payses_01K3N60EGBC55N8CZCB06A1990	\N
pay_01K3K6SQ0M5ESW4RA52ZGTTRSB	16	{"value": "16", "precision": 20}	eur	pp_system_default	{}	2025-08-26 12:49:10.677+00	2025-08-27 10:01:15.608+00	\N	\N	2025-08-27 10:01:15.555+00	pay_col_01K3K6RWPN2FP485W3GD4CF9BD	payses_01K3K6RWXRBVDAEYYPX7NJXP4Y	\N
pay_01K3P6T3XV916AJNQ7VXFAH1NN	11	{"value": "11", "precision": 20}	eur	pp_system_default	{}	2025-08-27 16:47:07.196+00	2025-08-27 16:47:07.196+00	\N	\N	\N	pay_col_01K3P6S325NYKSDNCTZE3WNDKQ	payses_01K3P6S39J5QM0VSPQXKDVY9MG	\N
pay_01K3P8B3HTN4WN2VEA52BR4RKZ	41	{"value": "41", "precision": 20}	eur	pp_system_default	{}	2025-08-27 17:13:52.451+00	2025-08-27 17:13:52.451+00	\N	\N	\N	pay_col_01K3P85WK1NSED4YJDMP775Q50	payses_01K3P85WTBR1V58YZQY9268060	\N
pay_01K3PVS2RWVVCTCYR3FVCPPFFB	1	{"value": "1", "precision": 20}	eur	pp_system_default	{}	2025-08-27 22:53:33.342+00	2025-08-27 22:53:33.342+00	\N	\N	\N	pay_col_01K3PVRV83FJ5STB79X958WH85	payses_01K3PVRVGTS0Q1QJPXXPDF0SNT	\N
pay_01K3R6RVB4EZ8CW4QMPPAVV0F6	13.5	{"value": "13.5", "precision": 20}	eur	pp_system_default	{}	2025-08-28 11:24:54.501+00	2025-08-28 11:24:54.501+00	\N	\N	\N	pay_col_01K3QTQNPY5KGDZJ0HF2VF4W6R	payses_01K3QTQNZCNV6WXGF22M99W2XX	\N
pay_01K3RATTMMF71BWHV99GXJB8RM	9	{"value": "9", "precision": 20}	eur	pp_system_default	{}	2025-08-28 12:35:53.621+00	2025-08-28 12:39:47.977+00	\N	2025-08-28 12:39:47.956+00	\N	pay_col_01K3RATHH3A1YBZWWT9SFMCHVP	payses_01K3RATHSBQAF8JEYY799XS1H3	\N
pay_01K46A97QRKV3S3C04VCB5H196	500	{"value": "500", "precision": 20}	usd	pp_system_default	{}	2025-09-02 22:55:39.257+00	2025-09-02 22:55:39.257+00	\N	\N	\N	pay_col_01K46A7HVP7A53RDGYDKKSQQ6Q	payses_01K46A7HYGQYE1SRQFXEJWQ7ZN	\N
\.


--
-- Data for Name: payment_collection; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.payment_collection (id, currency_code, amount, raw_amount, authorized_amount, raw_authorized_amount, captured_amount, raw_captured_amount, refunded_amount, raw_refunded_amount, created_at, updated_at, deleted_at, completed_at, status, metadata) FROM stdin;
pay_col_01K3K1SSD7RNEHQ60YWADD4Z8E	eur	30	{"value": "30", "precision": 20}	30	{"value": "30", "precision": 20}	30	{"value": "30", "precision": 20}	0	{"value": "0", "precision": 20}	2025-08-26 11:21:50.247+00	2025-08-26 11:24:02.095+00	\N	2025-08-26 11:24:02.08+00	completed	\N
pay_col_01K3K3YXT2KMZ894WDHJ8NG0HZ	eur	30	{"value": "30", "precision": 20}	30	{"value": "30", "precision": 20}	30	{"value": "30", "precision": 20}	0	{"value": "0", "precision": 20}	2025-08-26 11:59:35.747+00	2025-08-26 12:07:45.396+00	\N	2025-08-26 12:07:45.386+00	completed	\N
pay_col_01K3K56P8F4S65WN00MSCK6H9D	eur	25	{"value": "25", "precision": 20}	25	{"value": "25", "precision": 20}	25	{"value": "25", "precision": 20}	0	{"value": "0", "precision": 20}	2025-08-26 12:21:18.736+00	2025-08-26 12:25:01.635+00	\N	2025-08-26 12:25:01.625+00	completed	\N
pay_col_01K3N60E657361R46RHSRFJ9MP	eur	11	{"value": "11", "precision": 20}	11	{"value": "11", "precision": 20}	11	{"value": "11", "precision": 20}	0	{"value": "0", "precision": 20}	2025-08-27 07:13:51.302+00	2025-08-27 10:00:57.829+00	\N	2025-08-27 10:00:57.82+00	completed	\N
pay_col_01K3K6RWPN2FP485W3GD4CF9BD	eur	16	{"value": "16", "precision": 20}	16	{"value": "16", "precision": 20}	0	{"value": "0", "precision": 20}	0	{"value": "0", "precision": 20}	2025-08-26 12:48:43.734+00	2025-08-27 10:01:15.994+00	\N	\N	canceled	\N
pay_col_01K3P6S325NYKSDNCTZE3WNDKQ	eur	11	{"value": "11", "precision": 20}	11	{"value": "11", "precision": 20}	0	{"value": "0", "precision": 20}	0	{"value": "0", "precision": 20}	2025-08-27 16:46:33.546+00	2025-08-27 16:47:07.311+00	\N	\N	authorized	\N
pay_col_01K3P85WK1NSED4YJDMP775Q50	eur	41	{"value": "41", "precision": 20}	41	{"value": "41", "precision": 20}	0	{"value": "0", "precision": 20}	0	{"value": "0", "precision": 20}	2025-08-27 17:11:01.474+00	2025-08-27 17:13:52.496+00	\N	\N	authorized	\N
pay_col_01K3PVRV83FJ5STB79X958WH85	eur	1	{"value": "1", "precision": 20}	1	{"value": "1", "precision": 20}	0	{"value": "0", "precision": 20}	0	{"value": "0", "precision": 20}	2025-08-27 22:53:25.635+00	2025-08-27 22:53:33.44+00	\N	\N	authorized	\N
pay_col_01K3QTQNPY5KGDZJ0HF2VF4W6R	eur	13.5	{"value": "13.5", "precision": 20}	13.5	{"value": "13.5", "precision": 20}	0	{"value": "0", "precision": 20}	0	{"value": "0", "precision": 20}	2025-08-28 07:54:33.055+00	2025-08-28 11:24:54.581+00	\N	\N	authorized	\N
pay_col_01K3RATHH3A1YBZWWT9SFMCHVP	eur	9	{"value": "9", "precision": 20}	9	{"value": "9", "precision": 20}	9	{"value": "9", "precision": 20}	0	{"value": "0", "precision": 20}	2025-08-28 12:35:44.292+00	2025-08-28 12:39:48.04+00	\N	2025-08-28 12:39:48.029+00	completed	\N
pay_col_01K46A7HVP7A53RDGYDKKSQQ6Q	usd	500	{"value": "500", "precision": 20}	500	{"value": "500", "precision": 20}	0	{"value": "0", "precision": 20}	0	{"value": "0", "precision": 20}	2025-09-02 22:54:44.087+00	2025-09-02 22:55:39.317+00	\N	\N	authorized	\N
\.


--
-- Data for Name: payment_collection_payment_providers; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.payment_collection_payment_providers (payment_collection_id, payment_provider_id) FROM stdin;
\.


--
-- Data for Name: payment_provider; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.payment_provider (id, is_enabled, created_at, updated_at, deleted_at) FROM stdin;
pp_system_default	t	2025-08-26 09:56:10.854+00	2025-08-26 09:56:10.854+00	\N
\.


--
-- Data for Name: payment_session; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.payment_session (id, currency_code, amount, raw_amount, provider_id, data, context, status, authorized_at, payment_collection_id, metadata, created_at, updated_at, deleted_at) FROM stdin;
payses_01K3K1SSNJBDMKVEDJYB5DS7N5	eur	30	{"value": "30", "precision": 20}	pp_system_default	{}	{"customer": {"id": "cus_01K3K1GAWRWQ0NDF1ZBVQTHZ74", "email": "yuliia.for.sms@gmail.com", "phone": "888435842", "metadata": null, "addresses": [{"id": "cuaddr_01K3K1HZJ4QRFMR20QKJZAJWAF", "city": "Katowice", "phone": "888435842", "company": "", "metadata": null, "province": "", "address_1": "Fabryczna, 10", "address_2": "3", "last_name": "Pavlenko", "created_at": "2025-08-26T11:17:34.412Z", "deleted_at": null, "first_name": "Yuliia", "updated_at": "2025-08-26T11:17:34.412Z", "customer_id": "cus_01K3K1GAWRWQ0NDF1ZBVQTHZ74", "postal_code": "40-611", "address_name": null, "country_code": "pl", "is_default_billing": false, "is_default_shipping": false}], "last_name": "Pavlenko", "first_name": "Yuliia", "company_name": "", "account_holders": [], "billing_address": {"id": "cuaddr_01K3K1HZJ4QRFMR20QKJZAJWAF", "city": "Katowice", "phone": "888435842", "company": "", "metadata": null, "province": "", "address_1": "Fabryczna, 10", "address_2": "3", "last_name": "Pavlenko", "created_at": "2025-08-26T11:17:34.412Z", "deleted_at": null, "first_name": "Yuliia", "updated_at": "2025-08-26T11:17:34.412Z", "customer_id": "cus_01K3K1GAWRWQ0NDF1ZBVQTHZ74", "postal_code": "40-611", "address_name": null, "country_code": "pl", "is_default_billing": false, "is_default_shipping": false}}}	authorized	2025-08-26 11:21:58.698+00	pay_col_01K3K1SSD7RNEHQ60YWADD4Z8E	\N	2025-08-26 11:21:50.515+00	2025-08-26 11:21:58.737+00	\N
payses_01K3K3YY20VXVSGVPVM84BY394	eur	30	{"value": "30", "precision": 20}	pp_system_default	{}	{"customer": {"id": "cus_01K3K1GAWRWQ0NDF1ZBVQTHZ74", "email": "yuliia.for.sms@gmail.com", "phone": "888435842", "metadata": null, "addresses": [{"id": "cuaddr_01K3K1HZJ4QRFMR20QKJZAJWAF", "city": "Katowice", "phone": "888435842", "company": "", "metadata": null, "province": "", "address_1": "Fabryczna, 10", "address_2": "3", "last_name": "Pavlenko", "created_at": "2025-08-26T11:17:34.412Z", "deleted_at": null, "first_name": "Yuliia", "updated_at": "2025-08-26T11:17:34.412Z", "customer_id": "cus_01K3K1GAWRWQ0NDF1ZBVQTHZ74", "postal_code": "40-611", "address_name": null, "country_code": "pl", "is_default_billing": false, "is_default_shipping": false}], "last_name": "Pavlenko", "first_name": "Yuliia", "company_name": "", "account_holders": [], "billing_address": {"id": "cuaddr_01K3K1HZJ4QRFMR20QKJZAJWAF", "city": "Katowice", "phone": "888435842", "company": "", "metadata": null, "province": "", "address_1": "Fabryczna, 10", "address_2": "3", "last_name": "Pavlenko", "created_at": "2025-08-26T11:17:34.412Z", "deleted_at": null, "first_name": "Yuliia", "updated_at": "2025-08-26T11:17:34.412Z", "customer_id": "cus_01K3K1GAWRWQ0NDF1ZBVQTHZ74", "postal_code": "40-611", "address_name": null, "country_code": "pl", "is_default_billing": false, "is_default_shipping": false}}}	authorized	2025-08-26 11:59:42.411+00	pay_col_01K3K3YXT2KMZ894WDHJ8NG0HZ	\N	2025-08-26 11:59:36.001+00	2025-08-26 11:59:42.444+00	\N
payses_01K3K56PJ4ANBMTEATE27Q9FED	eur	25	{"value": "25", "precision": 20}	pp_system_default	{}	{"customer": {"id": "cus_01K3K1GAWRWQ0NDF1ZBVQTHZ74", "email": "yuliia.for.sms@gmail.com", "phone": "888435842", "metadata": null, "addresses": [{"id": "cuaddr_01K3K1HZJ4QRFMR20QKJZAJWAF", "city": "Katowice", "phone": "888435842", "company": "", "metadata": null, "province": "", "address_1": "Fabryczna, 10", "address_2": "3", "last_name": "Pavlenko", "created_at": "2025-08-26T11:17:34.412Z", "deleted_at": null, "first_name": "Yuliia", "updated_at": "2025-08-26T11:17:34.412Z", "customer_id": "cus_01K3K1GAWRWQ0NDF1ZBVQTHZ74", "postal_code": "40-611", "address_name": null, "country_code": "pl", "is_default_billing": false, "is_default_shipping": false}], "last_name": "Pavlenko", "first_name": "Yuliia", "company_name": "", "account_holders": [], "billing_address": {"id": "cuaddr_01K3K1HZJ4QRFMR20QKJZAJWAF", "city": "Katowice", "phone": "888435842", "company": "", "metadata": null, "province": "", "address_1": "Fabryczna, 10", "address_2": "3", "last_name": "Pavlenko", "created_at": "2025-08-26T11:17:34.412Z", "deleted_at": null, "first_name": "Yuliia", "updated_at": "2025-08-26T11:17:34.412Z", "customer_id": "cus_01K3K1GAWRWQ0NDF1ZBVQTHZ74", "postal_code": "40-611", "address_name": null, "country_code": "pl", "is_default_billing": false, "is_default_shipping": false}}}	authorized	2025-08-26 12:21:28.911+00	pay_col_01K3K56P8F4S65WN00MSCK6H9D	\N	2025-08-26 12:21:19.045+00	2025-08-26 12:21:28.977+00	\N
payses_01K3K6RWXRBVDAEYYPX7NJXP4Y	eur	16	{"value": "16", "precision": 20}	pp_system_default	{}	{"customer": {"id": "cus_01K3K1GAWRWQ0NDF1ZBVQTHZ74", "email": "yuliia.for.sms@gmail.com", "phone": "888435842", "metadata": null, "addresses": [{"id": "cuaddr_01K3K1HZJ4QRFMR20QKJZAJWAF", "city": "Katowice", "phone": "888435842", "company": "", "metadata": null, "province": "", "address_1": "Fabryczna, 10", "address_2": "3", "last_name": "Pavlenko", "created_at": "2025-08-26T11:17:34.412Z", "deleted_at": null, "first_name": "Yuliia", "updated_at": "2025-08-26T11:17:34.412Z", "customer_id": "cus_01K3K1GAWRWQ0NDF1ZBVQTHZ74", "postal_code": "40-611", "address_name": null, "country_code": "pl", "is_default_billing": false, "is_default_shipping": false}], "last_name": "Pavlenko", "first_name": "Yuliia", "company_name": "", "account_holders": [], "billing_address": {"id": "cuaddr_01K3K1HZJ4QRFMR20QKJZAJWAF", "city": "Katowice", "phone": "888435842", "company": "", "metadata": null, "province": "", "address_1": "Fabryczna, 10", "address_2": "3", "last_name": "Pavlenko", "created_at": "2025-08-26T11:17:34.412Z", "deleted_at": null, "first_name": "Yuliia", "updated_at": "2025-08-26T11:17:34.412Z", "customer_id": "cus_01K3K1GAWRWQ0NDF1ZBVQTHZ74", "postal_code": "40-611", "address_name": null, "country_code": "pl", "is_default_billing": false, "is_default_shipping": false}}}	authorized	2025-08-26 12:49:10.667+00	pay_col_01K3K6RWPN2FP485W3GD4CF9BD	\N	2025-08-26 12:48:43.961+00	2025-08-26 12:49:10.677+00	\N
payses_01K3N60EGBC55N8CZCB06A1990	eur	11	{"value": "11", "precision": 20}	pp_system_default	{}	{"customer": {"id": "cus_01K3K1GAWRWQ0NDF1ZBVQTHZ74", "email": "yuliia.for.sms@gmail.com", "phone": "888435842", "metadata": null, "addresses": [{"id": "cuaddr_01K3K1HZJ4QRFMR20QKJZAJWAF", "city": "Katowice", "phone": "888435842", "company": "", "metadata": null, "province": "", "address_1": "Fabryczna, 10", "address_2": "3", "last_name": "Pavlenko", "created_at": "2025-08-26T11:17:34.412Z", "deleted_at": null, "first_name": "Yuliia", "updated_at": "2025-08-26T11:17:34.412Z", "customer_id": "cus_01K3K1GAWRWQ0NDF1ZBVQTHZ74", "postal_code": "40-611", "address_name": null, "country_code": "pl", "is_default_billing": false, "is_default_shipping": false}], "last_name": "Pavlenko", "first_name": "Yuliia", "company_name": "", "account_holders": [], "billing_address": {"id": "cuaddr_01K3K1HZJ4QRFMR20QKJZAJWAF", "city": "Katowice", "phone": "888435842", "company": "", "metadata": null, "province": "", "address_1": "Fabryczna, 10", "address_2": "3", "last_name": "Pavlenko", "created_at": "2025-08-26T11:17:34.412Z", "deleted_at": null, "first_name": "Yuliia", "updated_at": "2025-08-26T11:17:34.412Z", "customer_id": "cus_01K3K1GAWRWQ0NDF1ZBVQTHZ74", "postal_code": "40-611", "address_name": null, "country_code": "pl", "is_default_billing": false, "is_default_shipping": false}}}	authorized	2025-08-27 07:14:02.189+00	pay_col_01K3N60E657361R46RHSRFJ9MP	\N	2025-08-27 07:13:51.628+00	2025-08-27 07:14:02.231+00	\N
payses_01K46A7HYGQYE1SRQFXEJWQ7ZN	usd	500	{"value": "500", "precision": 20}	pp_system_default	{}	{"customer": {"id": "cus_01K469QSHB3M9JP8JHDFXBD9NY", "email": "test@gmail.com", "phone": null, "metadata": null, "addresses": [], "last_name": "tset", "first_name": "test", "company_name": "test", "account_holders": []}}	authorized	2025-09-02 22:55:39.242+00	pay_col_01K46A7HVP7A53RDGYDKKSQQ6Q	\N	2025-09-02 22:54:44.176+00	2025-09-02 22:55:39.258+00	\N
payses_01K3P6S39J5QM0VSPQXKDVY9MG	eur	11	{"value": "11", "precision": 20}	pp_system_default	{}	{"customer": {"id": "cus_01K3K1GAWRWQ0NDF1ZBVQTHZ74", "email": "yuliia.for.sms@gmail.com", "phone": "888435842", "metadata": null, "addresses": [{"id": "cuaddr_01K3K1HZJ4QRFMR20QKJZAJWAF", "city": "Katowice", "phone": "888435842", "company": "", "metadata": null, "province": "", "address_1": "Fabryczna, 10", "address_2": "3", "last_name": "Pavlenko", "created_at": "2025-08-26T11:17:34.412Z", "deleted_at": null, "first_name": "Yuliia", "updated_at": "2025-08-26T11:17:34.412Z", "customer_id": "cus_01K3K1GAWRWQ0NDF1ZBVQTHZ74", "postal_code": "40-611", "address_name": null, "country_code": "pl", "is_default_billing": false, "is_default_shipping": false}], "last_name": "Pavlenko", "first_name": "Yuliia", "company_name": "", "account_holders": [], "billing_address": {"id": "cuaddr_01K3K1HZJ4QRFMR20QKJZAJWAF", "city": "Katowice", "phone": "888435842", "company": "", "metadata": null, "province": "", "address_1": "Fabryczna, 10", "address_2": "3", "last_name": "Pavlenko", "created_at": "2025-08-26T11:17:34.412Z", "deleted_at": null, "first_name": "Yuliia", "updated_at": "2025-08-26T11:17:34.412Z", "customer_id": "cus_01K3K1GAWRWQ0NDF1ZBVQTHZ74", "postal_code": "40-611", "address_name": null, "country_code": "pl", "is_default_billing": false, "is_default_shipping": false}}}	authorized	2025-08-27 16:47:07.178+00	pay_col_01K3P6S325NYKSDNCTZE3WNDKQ	\N	2025-08-27 16:46:33.779+00	2025-08-27 16:47:07.196+00	\N
payses_01K3P85WTBR1V58YZQY9268060	eur	41	{"value": "41", "precision": 20}	pp_system_default	{}	{"customer": {"id": "cus_01K3K1GAWRWQ0NDF1ZBVQTHZ74", "email": "yuliia.for.sms@gmail.com", "phone": "888435842", "metadata": null, "addresses": [{"id": "cuaddr_01K3K1HZJ4QRFMR20QKJZAJWAF", "city": "Katowice", "phone": "888435842", "company": "", "metadata": null, "province": "", "address_1": "Fabryczna, 10", "address_2": "3", "last_name": "Pavlenko", "created_at": "2025-08-26T11:17:34.412Z", "deleted_at": null, "first_name": "Yuliia", "updated_at": "2025-08-26T11:17:34.412Z", "customer_id": "cus_01K3K1GAWRWQ0NDF1ZBVQTHZ74", "postal_code": "40-611", "address_name": null, "country_code": "pl", "is_default_billing": false, "is_default_shipping": false}], "last_name": "Pavlenko", "first_name": "Yuliia", "company_name": "", "account_holders": [], "billing_address": {"id": "cuaddr_01K3K1HZJ4QRFMR20QKJZAJWAF", "city": "Katowice", "phone": "888435842", "company": "", "metadata": null, "province": "", "address_1": "Fabryczna, 10", "address_2": "3", "last_name": "Pavlenko", "created_at": "2025-08-26T11:17:34.412Z", "deleted_at": null, "first_name": "Yuliia", "updated_at": "2025-08-26T11:17:34.412Z", "customer_id": "cus_01K3K1GAWRWQ0NDF1ZBVQTHZ74", "postal_code": "40-611", "address_name": null, "country_code": "pl", "is_default_billing": false, "is_default_shipping": false}}}	authorized	2025-08-27 17:13:52.423+00	pay_col_01K3P85WK1NSED4YJDMP775Q50	\N	2025-08-27 17:11:01.708+00	2025-08-27 17:13:52.452+00	\N
payses_01K3PVRVGTS0Q1QJPXXPDF0SNT	eur	1	{"value": "1", "precision": 20}	pp_system_default	{}	{"customer": {"id": "cus_01K3K1GAWRWQ0NDF1ZBVQTHZ74", "email": "yuliia.for.sms@gmail.com", "phone": "888435842", "metadata": null, "addresses": [{"id": "cuaddr_01K3K1HZJ4QRFMR20QKJZAJWAF", "city": "Katowice", "phone": "888435842", "company": "", "metadata": null, "province": "", "address_1": "Fabryczna, 10", "address_2": "3", "last_name": "Pavlenko", "created_at": "2025-08-26T11:17:34.412Z", "deleted_at": null, "first_name": "Yuliia", "updated_at": "2025-08-26T11:17:34.412Z", "customer_id": "cus_01K3K1GAWRWQ0NDF1ZBVQTHZ74", "postal_code": "40-611", "address_name": null, "country_code": "pl", "is_default_billing": false, "is_default_shipping": false}], "last_name": "Pavlenko", "first_name": "Yuliia", "company_name": "", "account_holders": [], "billing_address": {"id": "cuaddr_01K3K1HZJ4QRFMR20QKJZAJWAF", "city": "Katowice", "phone": "888435842", "company": "", "metadata": null, "province": "", "address_1": "Fabryczna, 10", "address_2": "3", "last_name": "Pavlenko", "created_at": "2025-08-26T11:17:34.412Z", "deleted_at": null, "first_name": "Yuliia", "updated_at": "2025-08-26T11:17:34.412Z", "customer_id": "cus_01K3K1GAWRWQ0NDF1ZBVQTHZ74", "postal_code": "40-611", "address_name": null, "country_code": "pl", "is_default_billing": false, "is_default_shipping": false}}}	authorized	2025-08-27 22:53:33.312+00	pay_col_01K3PVRV83FJ5STB79X958WH85	\N	2025-08-27 22:53:25.915+00	2025-08-27 22:53:33.343+00	\N
payses_01K3QTQNZCNV6WXGF22M99W2XX	eur	13.5	{"value": "13.5", "precision": 20}	pp_system_default	{}	{"customer": {"id": "cus_01K3K1GAWRWQ0NDF1ZBVQTHZ74", "email": "yuliia.for.sms@gmail.com", "phone": "888435842", "metadata": null, "addresses": [{"id": "cuaddr_01K3K1HZJ4QRFMR20QKJZAJWAF", "city": "Katowice", "phone": "888435842", "company": "", "metadata": null, "province": "", "address_1": "Fabryczna, 10", "address_2": "3", "last_name": "Pavlenko", "created_at": "2025-08-26T11:17:34.412Z", "deleted_at": null, "first_name": "Yuliia", "updated_at": "2025-08-26T11:17:34.412Z", "customer_id": "cus_01K3K1GAWRWQ0NDF1ZBVQTHZ74", "postal_code": "40-611", "address_name": null, "country_code": "pl", "is_default_billing": false, "is_default_shipping": false}], "last_name": "Pavlenko", "first_name": "Yuliia", "company_name": "", "account_holders": [], "billing_address": {"id": "cuaddr_01K3K1HZJ4QRFMR20QKJZAJWAF", "city": "Katowice", "phone": "888435842", "company": "", "metadata": null, "province": "", "address_1": "Fabryczna, 10", "address_2": "3", "last_name": "Pavlenko", "created_at": "2025-08-26T11:17:34.412Z", "deleted_at": null, "first_name": "Yuliia", "updated_at": "2025-08-26T11:17:34.412Z", "customer_id": "cus_01K3K1GAWRWQ0NDF1ZBVQTHZ74", "postal_code": "40-611", "address_name": null, "country_code": "pl", "is_default_billing": false, "is_default_shipping": false}}}	authorized	2025-08-28 11:24:54.486+00	pay_col_01K3QTQNPY5KGDZJ0HF2VF4W6R	\N	2025-08-28 07:54:33.325+00	2025-08-28 11:24:54.503+00	\N
payses_01K3RATHSBQAF8JEYY799XS1H3	eur	9	{"value": "9", "precision": 20}	pp_system_default	{}	{"customer": {"id": "cus_01K3K1GAWRWQ0NDF1ZBVQTHZ74", "email": "yuliia.for.sms@gmail.com", "phone": "888435842", "metadata": null, "addresses": [{"id": "cuaddr_01K3K1HZJ4QRFMR20QKJZAJWAF", "city": "Katowice", "phone": "888435842", "company": "", "metadata": null, "province": "", "address_1": "Fabryczna, 10", "address_2": "3", "last_name": "Pavlenko", "created_at": "2025-08-26T11:17:34.412Z", "deleted_at": null, "first_name": "Yuliia", "updated_at": "2025-08-26T11:17:34.412Z", "customer_id": "cus_01K3K1GAWRWQ0NDF1ZBVQTHZ74", "postal_code": "40-611", "address_name": null, "country_code": "pl", "is_default_billing": false, "is_default_shipping": false}], "last_name": "Pavlenko", "first_name": "Yuliia", "company_name": "", "account_holders": [], "billing_address": {"id": "cuaddr_01K3K1HZJ4QRFMR20QKJZAJWAF", "city": "Katowice", "phone": "888435842", "company": "", "metadata": null, "province": "", "address_1": "Fabryczna, 10", "address_2": "3", "last_name": "Pavlenko", "created_at": "2025-08-26T11:17:34.412Z", "deleted_at": null, "first_name": "Yuliia", "updated_at": "2025-08-26T11:17:34.412Z", "customer_id": "cus_01K3K1GAWRWQ0NDF1ZBVQTHZ74", "postal_code": "40-611", "address_name": null, "country_code": "pl", "is_default_billing": false, "is_default_shipping": false}}}	authorized	2025-08-28 12:35:53.594+00	pay_col_01K3RATHH3A1YBZWWT9SFMCHVP	\N	2025-08-28 12:35:44.556+00	2025-08-28 12:35:53.626+00	\N
\.


--
-- Data for Name: price; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.price (id, title, price_set_id, currency_code, raw_amount, rules_count, created_at, updated_at, deleted_at, price_list_id, amount, min_quantity, max_quantity) FROM stdin;
price_01K3JWY19RE5KTAEWTQY5Z3FRS	\N	pset_01K3JWY19RBZQ4VWS5EJHF3HFY	usdt	{"value": "1000", "precision": 20}	0	2025-08-26 09:56:46.523+00	2025-08-26 11:01:24.631+00	2025-08-26 11:01:24.615+00	\N	1000	\N	\N
price_01K3JWY19TSDQMB70HZ84W5ZYE	\N	pset_01K3JWY19TSP1ZN4XVDPK6NCQ0	usdt	{"value": "4500", "precision": 20}	0	2025-08-26 09:56:46.524+00	2025-08-26 11:01:24.673+00	2025-08-26 11:01:24.615+00	\N	4500	\N	\N
price_01K3JWY1JWC350D2ENE51JXTJH	\N	pset_01K3JWY1JX9CC74DPY72A064J3	usdt	{"value": "1200", "precision": 20}	0	2025-08-26 09:56:46.814+00	2025-08-26 11:01:27.981+00	2025-08-26 11:01:27.968+00	\N	1200	\N	\N
price_01K3JWY1JXR4M8EBCDHNV1KD1K	\N	pset_01K3JWY1JX09EF5Q61P3QSE9M8	usdt	{"value": "5000", "precision": 20}	0	2025-08-26 09:56:46.814+00	2025-08-26 11:01:28.016+00	2025-08-26 11:01:27.968+00	\N	5000	\N	\N
price_01K3K2M901G6ZAFSVQ1RQCP1S8	\N	pset_01K3K2M904F49HY1SRR96YY59Y	eur	{"value": "2", "precision": 20}	0	2025-08-26 11:36:18.194+00	2025-08-27 07:57:29.822+00	2025-08-27 07:57:29.793+00	\N	2	\N	\N
price_01K3K2M903DSJJ5FDGD1A8PQPN	\N	pset_01K3K2M904F49HY1SRR96YY59Y	eur	{"value": "2", "precision": 20}	1	2025-08-26 11:36:18.195+00	2025-08-27 07:57:29.822+00	2025-08-27 07:57:29.793+00	\N	2	\N	\N
price_01K3QTAM0Y2V756BTJYRW8QDT7	\N	pset_01K3QSZRZ36FA8BHGZMVHDF11H	usd	{"value": "0", "precision": 20}	0	2025-08-28 07:47:25.262447+00	2025-08-28 07:47:25.262447+00	\N	\N	0	\N	\N
price_01K3QTAM1212XFP19DQQ7JYGHY	\N	pset_01K3QSZRZ36FA8BHGZMVHDF11H	eur	{"value": "0", "precision": 20}	0	2025-08-28 07:47:25.262447+00	2025-08-28 07:47:25.262447+00	\N	\N	0	\N	\N
price_01K3PBK4AJDZZAQGCVH01DT81D	\N	pset_01K3PBK4AND5GJG7H6K42XWDW1	eur	{"value": "4", "precision": 20}	0	2025-08-27 18:10:41.122+00	2025-08-28 11:49:55.146+00	2025-08-28 11:49:55.057+00	\N	4	\N	\N
price_01K3PBK4AMKCK3KBQQGH4QRFCG	\N	pset_01K3PBK4AND5GJG7H6K42XWDW1	eur	{"value": "2", "precision": 20}	1	2025-08-27 18:10:41.122+00	2025-08-28 11:49:55.146+00	2025-08-28 11:49:55.057+00	\N	2	\N	\N
price_01K3QTAM1GZYW691RVQVAKA5CJ	\N	pset_01K3QSZRZ36FA8BHGZMVHDF11H	eur	{"value": "0", "precision": 20}	1	2025-08-28 07:47:25.262447+00	2025-08-28 07:47:25.262447+00	\N	\N	0	\N	\N
price_01K3QTAM1HG3GFQFX9J4NSF660	\N	pset_01K3QSZRZ36FA8BHGZMVHDF11H	usd	{"value": "0", "precision": 20}	1	2025-08-28 07:47:25.262447+00	2025-08-28 07:47:25.262447+00	\N	\N	0	\N	\N
price_01K3K0ZC02BEQ149RY2Y4NWVPS	\N	pset_01K3K0ZC0DQXQ1XQ893F8Q38P3	eur	{"value": "10", "precision": 20}	0	2025-08-26 11:07:24.56+00	2025-08-28 11:49:46.107+00	2025-08-28 11:49:46.068+00	\N	10	\N	\N
price_01K3K0ZC0CBY6J5HMXFSWW0G1Q	\N	pset_01K3K0ZC0DQXQ1XQ893F8Q38P3	eur	{"value": "10", "precision": 20}	1	2025-08-26 11:07:24.56+00	2025-08-28 11:49:46.107+00	2025-08-28 11:49:46.068+00	\N	10	\N	\N
price_01K3K4XG4DD6HS2ZSZ81ASVD3J	\N	pset_01K3K4XG4FC8T619W49S5QYB1C	eur	{"value": "5", "precision": 20}	0	2025-08-26 12:16:17.554+00	2025-08-28 11:49:50.365+00	2025-08-28 11:49:50.335+00	\N	5	\N	\N
price_01K3PARD8TZBMVBJSK6H03HSMJ	\N	pset_01K3PARD8XWWDS99YREW9HMC8A	eur	{"value": "1", "precision": 20}	0	2025-08-27 17:56:05.535+00	2025-08-28 11:49:55.081+00	2025-08-28 11:49:55.057+00	\N	1	\N	\N
price_01K3PARD8W6H8B3D7TT8H9C973	\N	pset_01K3PARD8XWWDS99YREW9HMC8A	eur	{"value": "0.2", "precision": 20}	1	2025-08-27 17:56:05.536+00	2025-08-28 11:49:55.082+00	2025-08-28 11:49:55.057+00	\N	0.2	\N	\N
price_01K3K0GAMWAC69V77QXSRYQXP7	\N	pset_01K3K0GAN1VQBRQJFSASVEDEP5	eur	{"value": "10", "precision": 20}	0	2025-08-26 10:59:11.652+00	2025-08-28 11:55:03.452+00	2025-08-28 11:55:03.425+00	\N	10	\N	\N
price_01K3K0GAN0Q7CQW2A7QZ5T67N2	\N	pset_01K3K0GAN1VQBRQJFSASVEDEP5	eur	{"value": "10", "precision": 20}	1	2025-08-26 10:59:11.664+00	2025-08-28 11:55:03.452+00	2025-08-28 11:55:03.425+00	\N	10	\N	\N
price_01K3K0J902W5DK7WHJSVRC9F5G	\N	pset_01K3K0J907JGCC9967Y5KH6DTR	eur	{"value": "10", "precision": 20}	0	2025-08-26 11:00:15.499+00	2025-08-28 11:55:03.511+00	2025-08-28 11:55:03.425+00	\N	10	\N	\N
price_01K3K0J906HE1S1R7XZG78TPW5	\N	pset_01K3K0J907JGCC9967Y5KH6DTR	eur	{"value": "10", "precision": 20}	1	2025-08-26 11:00:15.499+00	2025-08-28 11:55:03.511+00	2025-08-28 11:55:03.425+00	\N	10	\N	\N
price_01K3K5PT6ZJG5RQBGQDZJW7WEG	\N	pset_01K3K5PT71T1Y6D8MWN9JC7A4Q	eur	{"value": "1", "precision": 20}	0	2025-08-26 12:30:07.131+00	2025-08-28 11:55:03.556+00	2025-08-28 11:55:03.425+00	\N	1	\N	\N
price_01K3K5PT714R9C8BAQ4AR5EAM1	\N	pset_01K3K5PT71T1Y6D8MWN9JC7A4Q	eur	{"value": "1", "precision": 20}	1	2025-08-26 12:30:07.131+00	2025-08-28 11:55:03.556+00	2025-08-28 11:55:03.425+00	\N	1	\N	\N
price_01K3K5SDEDMGEA8KHDAG6BFMFX	\N	pset_01K3K5SDEH3QTMJ8QWA3CKG668	eur	{"value": "2", "precision": 20}	0	2025-08-26 12:31:32.307+00	2025-08-28 11:55:03.582+00	2025-08-28 11:55:03.425+00	\N	2	\N	\N
price_01K3K5SDEF9KQ0ABG82GEDRQ07	\N	pset_01K3K5SDEH3QTMJ8QWA3CKG668	eur	{"value": "2", "precision": 20}	1	2025-08-26 12:31:32.307+00	2025-08-28 11:55:03.582+00	2025-08-28 11:55:03.425+00	\N	2	\N	\N
price_01K3R7V8GXA68PJBV9E9Y1ERND	\N	pset_01K3R7V8HE6H2ZAMWHJSSDKSCK	usd	{"value": "5", "precision": 20}	0	2025-08-28 11:43:42.141+00	2025-09-02 13:11:14.242+00	2025-09-02 13:11:14.197+00	\N	5	\N	\N
price_01K3R7V8GYNC5667W8ZHJB4HTM	\N	pset_01K3R7V8HE6H2ZAMWHJSSDKSCK	eur	{"value": "4", "precision": 20}	0	2025-08-28 11:43:42.142+00	2025-09-02 13:11:14.242+00	2025-09-02 13:11:14.197+00	\N	4	\N	\N
price_01K3R7V8H10DRRP28ZX6F0618Z	\N	pset_01K3R7V8HE6H2ZAMWHJSSDKSCK	eur	{"value": "4", "precision": 20}	1	2025-08-28 11:43:42.142+00	2025-09-02 13:11:14.244+00	2025-09-02 13:11:14.197+00	\N	4	\N	\N
price_01K3R7V8HCFSHCXWQ5W3M3C1SS	\N	pset_01K3R7V8HE6H2ZAMWHJSSDKSCK	usd	{"value": "5", "precision": 20}	1	2025-08-28 11:43:42.142+00	2025-09-02 13:11:14.245+00	2025-09-02 13:11:14.197+00	\N	5	\N	\N
price_01K3PQRRKAJHEGX987M1C8CCRM	\N	pset_01K3PQRRKBMVR3ZTWB4CFFGSGS	eur	{"value": "1", "precision": 20}	0	2025-08-27 21:43:28.639+00	2025-09-02 13:23:00.917+00	2025-09-02 13:23:00.891+00	\N	1	\N	\N
price_01K3PQRRKCMNKCEBZF53Y1FX6S	\N	pset_01K3PQRRKC8GH4CNXE7MKQY5QD	eur	{"value": "4.5", "precision": 20}	0	2025-08-27 21:43:28.647+00	2025-09-02 13:23:00.96+00	2025-09-02 13:23:00.891+00	\N	4.5	\N	\N
price_01K3PQRRKGE9J5Y1JWKBXDC4XY	\N	pset_01K3PQRRKGYA44HR0ANSCFYNJM	eur	{"value": "2", "precision": 20}	0	2025-08-27 21:43:28.648+00	2025-09-02 13:23:00.984+00	2025-09-02 13:23:00.891+00	\N	2	\N	\N
price_01K3PQRRKN0TMHX740DCJ0S37S	\N	pset_01K3PQRRKPNJTMYD8RYQ0X874E	eur	{"value": "8", "precision": 20}	0	2025-08-27 21:43:28.649+00	2025-09-02 13:23:01.025+00	2025-09-02 13:23:00.891+00	\N	8	\N	\N
price_01K3PAD9NSG62KT6S1V9WSYB3M	\N	pset_01K3PAD9P77VDSGQDKBGTXPCZ6	eur	{"value": "2", "precision": 20}	0	2025-08-27 17:50:01.422+00	2025-08-28 11:55:03.605+00	2025-08-28 11:55:03.425+00	\N	2	\N	\N
price_01K3PAD9P66B1E1C3Z6KY9T9JJ	\N	pset_01K3PAD9P77VDSGQDKBGTXPCZ6	eur	{"value": "1", "precision": 20}	1	2025-08-27 17:50:01.425+00	2025-08-28 11:55:03.605+00	2025-08-28 11:55:03.425+00	\N	1	\N	\N
price_01K45B67BAJ5WTAY9FSC775A3X	\N	pset_01K45B67BAVZKYQSBB6B0WRKQJ	usd	{"value": "10", "precision": 20}	0	2025-09-02 13:52:15.022+00	2025-09-02 13:52:15.022+00	\N	\N	10	\N	\N
price_01K45B67BB2M7TMCT9R3Q3F3FC	\N	pset_01K45B67BB8WHCJJS8YJ3E3XTX	usd	{"value": "10", "precision": 20}	0	2025-09-02 13:52:15.022+00	2025-09-02 13:52:15.022+00	\N	\N	10	\N	\N
price_01K45B67BCYFADXP2XV8FMAVBD	\N	pset_01K45B67BCVX6TKQ695QMWTNA9	usd	{"value": "10", "precision": 20}	0	2025-09-02 13:52:15.022+00	2025-09-02 13:52:15.022+00	\N	\N	10	\N	\N
price_01K45B67BC9QSHR7ST8J9YB3WJ	\N	pset_01K45B67BDHQT5WHMBVH8NCM34	usd	{"value": "10", "precision": 20}	0	2025-09-02 13:52:15.022+00	2025-09-02 13:52:15.022+00	\N	\N	10	\N	\N
price_01K45B67BDJNVC55BFZMAE6GTH	\N	pset_01K45B67BEP1RQ76NBTB575AQH	usd	{"value": "10", "precision": 20}	0	2025-09-02 13:52:15.022+00	2025-09-02 13:52:15.022+00	\N	\N	10	\N	\N
price_01K45B67BST68NF528MGFRJMHX	\N	pset_01K45B67BXZ9ANH5J4N52DCVM1	usd	{"value": "10", "precision": 20}	0	2025-09-02 13:52:15.022+00	2025-09-02 13:52:15.022+00	\N	\N	10	\N	\N
price_01K45B67BS1TB4M28B74V99J4A	\N	pset_01K45B67BXZ9ANH5J4N52DCVM1	eur	{"value": "8", "precision": 20}	0	2025-09-02 13:52:15.022+00	2025-09-02 13:52:15.022+00	\N	\N	8	\N	\N
price_01K45B67BVHW4SV4VH9CRD14FG	\N	pset_01K45B67BXZ9ANH5J4N52DCVM1	eur	{"value": "8", "precision": 20}	1	2025-09-02 13:52:15.022+00	2025-09-02 13:52:15.022+00	\N	\N	8	\N	\N
price_01K45B67BW5RYF872Y0KJ2BJG4	\N	pset_01K45B67BXZ9ANH5J4N52DCVM1	usd	{"value": "10", "precision": 20}	1	2025-09-02 13:52:15.022+00	2025-09-02 13:52:15.022+00	\N	\N	10	\N	\N
price_01K45B67BXCHMTSX70S3G1AJHQ	\N	pset_01K45B67CBT41E5DZYPT0BK7G3	usd	{"value": "10", "precision": 20}	0	2025-09-02 13:52:15.03+00	2025-09-02 13:52:15.03+00	\N	\N	10	\N	\N
price_01K45B67C9K0KKAEPYBQJJ0REE	\N	pset_01K45B67CBT41E5DZYPT0BK7G3	eur	{"value": "8", "precision": 20}	0	2025-09-02 13:52:15.03+00	2025-09-02 13:52:15.03+00	\N	\N	8	\N	\N
price_01K45B67CA6WM80YR4F2BQM71Y	\N	pset_01K45B67CBT41E5DZYPT0BK7G3	eur	{"value": "8", "precision": 20}	1	2025-09-02 13:52:15.03+00	2025-09-02 13:52:15.03+00	\N	\N	8	\N	\N
price_01K45B67CBGFJ4PA5B13N3WK15	\N	pset_01K45B67CBT41E5DZYPT0BK7G3	usd	{"value": "10", "precision": 20}	1	2025-09-02 13:52:15.03+00	2025-09-02 13:52:15.03+00	\N	\N	10	\N	\N
price_01K45B67CC358YQ4NHGEH5R8F0	\N	pset_01K45B67CSSN7ZR3KAE4KAJSSM	usd	{"value": "10", "precision": 20}	0	2025-09-02 13:52:15.03+00	2025-09-02 13:52:15.03+00	\N	\N	10	\N	\N
price_01K45B67CC5KN4HSPVP23XQAAQ	\N	pset_01K45B67CSSN7ZR3KAE4KAJSSM	eur	{"value": "8", "precision": 20}	0	2025-09-02 13:52:15.031+00	2025-09-02 13:52:15.031+00	\N	\N	8	\N	\N
price_01K45B67CEP8NTZXK5NVEJ7PJC	\N	pset_01K45B67CSSN7ZR3KAE4KAJSSM	eur	{"value": "8", "precision": 20}	1	2025-09-02 13:52:15.031+00	2025-09-02 13:52:15.031+00	\N	\N	8	\N	\N
price_01K45B67CSR8F8GQVCSH6TBSM5	\N	pset_01K45B67CSSN7ZR3KAE4KAJSSM	usd	{"value": "10", "precision": 20}	1	2025-09-02 13:52:15.031+00	2025-09-02 13:52:15.031+00	\N	\N	10	\N	\N
price_01K45B67CTGPCCS2VTVJG0GRNX	\N	pset_01K45B67CXZBESSM9Z7TY0Q0CT	usd	{"value": "10", "precision": 20}	0	2025-09-02 13:52:15.031+00	2025-09-02 13:52:15.031+00	\N	\N	10	\N	\N
price_01K45B67CTGHZPJ2TBDPH4JY49	\N	pset_01K45B67CXZBESSM9Z7TY0Q0CT	eur	{"value": "8", "precision": 20}	0	2025-09-02 13:52:15.031+00	2025-09-02 13:52:15.031+00	\N	\N	8	\N	\N
price_01K45B67CVVSJ3NK9G2TBSEV93	\N	pset_01K45B67CXZBESSM9Z7TY0Q0CT	eur	{"value": "8", "precision": 20}	1	2025-09-02 13:52:15.031+00	2025-09-02 13:52:15.031+00	\N	\N	8	\N	\N
price_01K45B67CXW2A3ZKXJECGZ0FY6	\N	pset_01K45B67CXZBESSM9Z7TY0Q0CT	usd	{"value": "10", "precision": 20}	1	2025-09-02 13:52:15.031+00	2025-09-02 13:52:15.031+00	\N	\N	10	\N	\N
price_01K45B67D9Y1BPASNP6X601S5T	\N	pset_01K45B67DC116NN95HQ4NQ383C	usd	{"value": "10", "precision": 20}	0	2025-09-02 13:52:15.031+00	2025-09-02 13:52:15.031+00	\N	\N	10	\N	\N
price_01K45B67D9TTPKJSPTS4RXZCE0	\N	pset_01K45B67DC116NN95HQ4NQ383C	eur	{"value": "8", "precision": 20}	0	2025-09-02 13:52:15.031+00	2025-09-02 13:52:15.031+00	\N	\N	8	\N	\N
price_01K45B67DAB1R3R435A9XGJ73A	\N	pset_01K45B67DC116NN95HQ4NQ383C	eur	{"value": "8", "precision": 20}	1	2025-09-02 13:52:15.031+00	2025-09-02 13:52:15.031+00	\N	\N	8	\N	\N
price_01K45B67DBTM4GWHDDZKNKBB5X	\N	pset_01K45B67DC116NN95HQ4NQ383C	usd	{"value": "10", "precision": 20}	1	2025-09-02 13:52:15.037+00	2025-09-02 13:52:15.037+00	\N	\N	10	\N	\N
price_01K45B67DCX5J2VF1NV1B9A6N6	\N	pset_01K45B67DT941J49HDHZ4JECFZ	usd	{"value": "10", "precision": 20}	0	2025-09-02 13:52:15.037+00	2025-09-02 13:52:15.037+00	\N	\N	10	\N	\N
price_01K45B67DCR41BD96SCCBSRYTJ	\N	pset_01K45B67DT941J49HDHZ4JECFZ	eur	{"value": "8", "precision": 20}	0	2025-09-02 13:52:15.037+00	2025-09-02 13:52:15.037+00	\N	\N	8	\N	\N
price_01K45B67DSNWH9MJKR6QCCWC8W	\N	pset_01K45B67DT941J49HDHZ4JECFZ	eur	{"value": "8", "precision": 20}	1	2025-09-02 13:52:15.037+00	2025-09-02 13:52:15.037+00	\N	\N	8	\N	\N
price_01K45B67DSCZMRPXB8TFT8R6XK	\N	pset_01K45B67DT941J49HDHZ4JECFZ	usd	{"value": "10", "precision": 20}	1	2025-09-02 13:52:15.037+00	2025-09-02 13:52:15.037+00	\N	\N	10	\N	\N
price_01K45B67DTRA7DJFBNBXVQ5BK8	\N	pset_01K45B67DXXGW9W86XGP4AJYMG	usd	{"value": "10", "precision": 20}	0	2025-09-02 13:52:15.037+00	2025-09-02 13:52:15.037+00	\N	\N	10	\N	\N
price_01K45B67DV64W8RKSXD0ZAKCZ4	\N	pset_01K45B67DXXGW9W86XGP4AJYMG	eur	{"value": "8", "precision": 20}	0	2025-09-02 13:52:15.037+00	2025-09-02 13:52:15.037+00	\N	\N	8	\N	\N
price_01K45B67DV7JNA136FGNE0KV5Z	\N	pset_01K45B67DXXGW9W86XGP4AJYMG	eur	{"value": "8", "precision": 20}	1	2025-09-02 13:52:15.037+00	2025-09-02 13:52:15.037+00	\N	\N	8	\N	\N
price_01K45B67DWK1C30834VDYZ257B	\N	pset_01K45B67DXXGW9W86XGP4AJYMG	usd	{"value": "10", "precision": 20}	1	2025-09-02 13:52:15.037+00	2025-09-02 13:52:15.037+00	\N	\N	10	\N	\N
price_01K45B67MVERHG1PE4RDC5H2Z6	\N	pset_01K45B67MYJHXG4ZHVPWFBV397	usd	{"value": "10", "precision": 20}	0	2025-09-02 13:52:15.037+00	2025-09-02 13:52:15.037+00	\N	\N	10	\N	\N
price_01K45B67MWQHFDJ7YBK1XC4QPF	\N	pset_01K45B67MYJHXG4ZHVPWFBV397	eur	{"value": "8", "precision": 20}	0	2025-09-02 13:52:15.037+00	2025-09-02 13:52:15.037+00	\N	\N	8	\N	\N
price_01K45B67MXGYT06H92G2FZ7BCD	\N	pset_01K45B67MYJHXG4ZHVPWFBV397	eur	{"value": "8", "precision": 20}	1	2025-09-02 13:52:15.037+00	2025-09-02 13:52:15.037+00	\N	\N	8	\N	\N
price_01K45B67MXNFYN6HWE0A1CH2TY	\N	pset_01K45B67MYJHXG4ZHVPWFBV397	usd	{"value": "10", "precision": 20}	1	2025-09-02 13:52:15.037+00	2025-09-02 13:52:15.037+00	\N	\N	10	\N	\N
price_01K45B67MYWVQV7X0X82JV56MP	\N	pset_01K45B67N1CHSW426TXXT9YFTJ	usd	{"value": "10", "precision": 20}	0	2025-09-02 13:52:15.037+00	2025-09-02 13:52:15.037+00	\N	\N	10	\N	\N
price_01K45B67MZ2R1YMM31WYY601Q1	\N	pset_01K45B67N1CHSW426TXXT9YFTJ	eur	{"value": "8", "precision": 20}	0	2025-09-02 13:52:15.037+00	2025-09-02 13:52:15.037+00	\N	\N	8	\N	\N
price_01K45B67N0V679CXHFD5W2B9B9	\N	pset_01K45B67N1CHSW426TXXT9YFTJ	eur	{"value": "8", "precision": 20}	1	2025-09-02 13:52:15.038+00	2025-09-02 13:52:15.038+00	\N	\N	8	\N	\N
price_01K45B67N088JQ5WVF9NFD1616	\N	pset_01K45B67N1CHSW426TXXT9YFTJ	usd	{"value": "10", "precision": 20}	1	2025-09-02 13:52:15.038+00	2025-09-02 13:52:15.038+00	\N	\N	10	\N	\N
price_01K45B67B95VSD1DW2SND77Y65	\N	pset_01K45B67B9X2KW8N9EQX1Q77GG	usd	{"value": "0.05", "precision": 20}	0	2025-09-02 13:52:15.022+00	2025-09-02 13:52:15.022+00	\N	\N	0.05	\N	\N
price_01K45C43M6QQEY7WHQ95JBAQH6	\N	pset_01K45B67B9X2KW8N9EQX1Q77GG	eur	{"value": "0.04", "precision": 20}	0	2025-09-02 14:08:33.809493+00	2025-09-02 14:08:33.809493+00	\N	\N	0.04	\N	\N
price_01K45C43MEC4C7E7GRJ0NZ8NMQ	\N	pset_01K45B67B9X2KW8N9EQX1Q77GG	eur	{"value": "0.04", "precision": 20}	1	2025-09-02 14:08:33.809493+00	2025-09-02 14:08:33.809493+00	\N	\N	0.04	\N	\N
price_01K45C43MF2VAVZW2EY6EHBDPZ	\N	pset_01K45B67B9X2KW8N9EQX1Q77GG	usd	{"value": "0.05", "precision": 20}	1	2025-09-02 14:08:33.809493+00	2025-09-02 14:08:33.809493+00	\N	\N	0.05	\N	\N
price_01K45B67AWM74PZP8QNVM4YSNT	\N	pset_01K45B67AXWBER1W2GV6NSG6GY	usd	{"value": "0.05", "precision": 20}	0	2025-09-02 13:52:15.021+00	2025-09-02 13:52:15.021+00	\N	\N	0.05	\N	\N
price_01K45B67AXQKC1GZ1G4330SBES	\N	pset_01K45B67AXWBER1W2GV6NSG6GY	eur	{"value": "0.04", "precision": 20}	0	2025-09-02 13:52:15.022+00	2025-09-02 13:52:15.022+00	\N	\N	0.04	\N	\N
price_01K45C91K1HXG0Y1WD4ZEBHA7N	\N	pset_01K45B67AXWBER1W2GV6NSG6GY	eur	{"value": "0.04", "precision": 20}	1	2025-09-02 14:11:15.576786+00	2025-09-02 14:11:15.576786+00	\N	\N	0.04	\N	\N
price_01K45C91K544X960APXZ6MEKZX	\N	pset_01K45B67AXWBER1W2GV6NSG6GY	usd	{"value": "0.05", "precision": 20}	1	2025-09-02 14:11:15.576786+00	2025-09-02 14:11:15.576786+00	\N	\N	0.05	\N	\N
\.


--
-- Data for Name: price_list; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.price_list (id, status, starts_at, ends_at, rules_count, title, description, type, created_at, updated_at, deleted_at) FROM stdin;
\.


--
-- Data for Name: price_list_rule; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.price_list_rule (id, price_list_id, created_at, updated_at, deleted_at, value, attribute) FROM stdin;
\.


--
-- Data for Name: price_preference; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.price_preference (id, attribute, value, is_tax_inclusive, created_at, updated_at, deleted_at) FROM stdin;
prpref_01K3JXSQSQBP11CZHHSDZ63TFK	region_id	reg_01K3JXSPXQ140W60TNGMTN6JJF	t	2025-08-26 10:11:54.295+00	2025-08-26 10:11:54.295+00	\N
prpref_01K3JWY0R209PWKT7RS2YA827D	currency_code	eur	t	2025-08-26 09:56:45.955+00	2025-08-26 10:43:29.529+00	\N
prpref_01K3JZWG81KZM30115F2PB93XB	region_id	reg_01K3JZWG37V3F73P9FS34RHM1S	t	2025-08-26 10:48:22.017+00	2025-08-26 10:48:22.017+00	\N
prpref_01K3PS651CN8ZJPNQA76RSCQMC	currency_code	usd	t	2025-08-27 22:08:15.917+00	2025-08-27 22:08:35.727+00	\N
prpref_01K3PSBQD16TG6547WXDGB33RY	region_id	reg_01K3PSBQ648NC2JHPKNC9NZ9Q8	t	2025-08-27 22:11:18.564+00	2025-08-27 22:11:18.564+00	\N
\.


--
-- Data for Name: price_rule; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.price_rule (id, value, priority, price_id, created_at, updated_at, deleted_at, attribute, operator) FROM stdin;
prule_01K3K2M902SNK8EZ0BM7N06GRS	reg_01K3JZWG37V3F73P9FS34RHM1S	0	price_01K3K2M903DSJJ5FDGD1A8PQPN	2025-08-26 11:36:18.195+00	2025-08-27 07:57:29.844+00	2025-08-27 07:57:29.793+00	region_id	eq
prule_01K3QTAM3WN1X3J9CJEHE78FMT	reg_01K3JZWG37V3F73P9FS34RHM1S	0	price_01K3QTAM1GZYW691RVQVAKA5CJ	2025-08-28 07:47:25.262447+00	2025-08-28 07:47:25.262447+00	\N	region_id	eq
prule_01K3QTAM4G028JRWAW00M0417Z	reg_01K3PSBQ648NC2JHPKNC9NZ9Q8	0	price_01K3QTAM1HG3GFQFX9J4NSF660	2025-08-28 07:47:25.262447+00	2025-08-28 07:47:25.262447+00	\N	region_id	eq
prule_01K3PBED1C8W8QC69CE7P91R4N	reg_01K3JZWG37V3F73P9FS34RHM1S	0	price_01K3K0ZC0CBY6J5HMXFSWW0G1Q	2025-08-27 18:08:06.030481+00	2025-08-28 11:49:46.143+00	2025-08-28 11:49:46.068+00	region_id	eq
prule_01K3PARD8VXJF3TDS4KK5C9FEV	reg_01K3JZWG37V3F73P9FS34RHM1S	0	price_01K3PARD8W6H8B3D7TT8H9C973	2025-08-27 17:56:05.536+00	2025-08-28 11:49:55.13+00	2025-08-28 11:49:55.057+00	region_id	eq
prule_01K3PBK4AKQ7ZP1XK24DE40MTA	reg_01K3JZWG37V3F73P9FS34RHM1S	0	price_01K3PBK4AMKCK3KBQQGH4QRFCG	2025-08-27 18:10:41.123+00	2025-08-28 11:49:55.159+00	2025-08-28 11:49:55.057+00	region_id	eq
prule_01K3K0GAMZ2NB7XDR6NTYKX1GR	reg_01K3JZWG37V3F73P9FS34RHM1S	0	price_01K3K0GAN0Q7CQW2A7QZ5T67N2	2025-08-26 10:59:11.665+00	2025-08-28 11:55:03.483+00	2025-08-28 11:55:03.425+00	region_id	eq
prule_01K3K0J905077PHQGPZMNME645	reg_01K3JZWG37V3F73P9FS34RHM1S	0	price_01K3K0J906HE1S1R7XZG78TPW5	2025-08-26 11:00:15.499+00	2025-08-28 11:55:03.536+00	2025-08-28 11:55:03.425+00	region_id	eq
prule_01K3K5PT70KCWEV8QE5XQMVNZC	reg_01K3JZWG37V3F73P9FS34RHM1S	0	price_01K3K5PT714R9C8BAQ4AR5EAM1	2025-08-26 12:30:07.131+00	2025-08-28 11:55:03.566+00	2025-08-28 11:55:03.425+00	region_id	eq
prule_01K3K5SDEFEQNHXNN1WYVTNM7X	reg_01K3JZWG37V3F73P9FS34RHM1S	0	price_01K3K5SDEF9KQ0ABG82GEDRQ07	2025-08-26 12:31:32.307+00	2025-08-28 11:55:03.592+00	2025-08-28 11:55:03.425+00	region_id	eq
prule_01K3PAD9NZ2Z5ZEWH7MQPB8M26	reg_01K3JZWG37V3F73P9FS34RHM1S	0	price_01K3PAD9P66B1E1C3Z6KY9T9JJ	2025-08-27 17:50:01.426+00	2025-08-28 11:55:03.621+00	2025-08-28 11:55:03.425+00	region_id	eq
prule_01K3R94F2S6YPQXH0YD7ANSB2N	reg_01K3JZWG37V3F73P9FS34RHM1S	0	price_01K3R7V8H10DRRP28ZX6F0618Z	2025-08-28 12:06:12.190422+00	2025-09-02 13:11:14.315+00	2025-09-02 13:11:14.197+00	region_id	eq
prule_01K3R94F30V7E6KDP3DKT5TZQ4	reg_01K3PSBQ648NC2JHPKNC9NZ9Q8	0	price_01K3R7V8HCFSHCXWQ5W3M3C1SS	2025-08-28 12:06:12.190422+00	2025-09-02 13:11:14.315+00	2025-09-02 13:11:14.197+00	region_id	eq
prule_01K45B67BTNMQ7EJPKCYRNEGY9	reg_01K3JZWG37V3F73P9FS34RHM1S	0	price_01K45B67BVHW4SV4VH9CRD14FG	2025-09-02 13:52:15.022+00	2025-09-02 13:52:15.022+00	\N	region_id	eq
prule_01K45B67BW2J88TDF5F6GW475W	reg_01K3PSBQ648NC2JHPKNC9NZ9Q8	0	price_01K45B67BW5RYF872Y0KJ2BJG4	2025-09-02 13:52:15.03+00	2025-09-02 13:52:15.03+00	\N	region_id	eq
prule_01K45B67C96E2HTN1D6M2ZEAXG	reg_01K3JZWG37V3F73P9FS34RHM1S	0	price_01K45B67CA6WM80YR4F2BQM71Y	2025-09-02 13:52:15.03+00	2025-09-02 13:52:15.03+00	\N	region_id	eq
prule_01K45B67CBMQWWX4KJ5HVGNNVC	reg_01K3PSBQ648NC2JHPKNC9NZ9Q8	0	price_01K45B67CBGFJ4PA5B13N3WK15	2025-09-02 13:52:15.03+00	2025-09-02 13:52:15.03+00	\N	region_id	eq
prule_01K45B67CDC9TRAPWZWWDQE7DC	reg_01K3JZWG37V3F73P9FS34RHM1S	0	price_01K45B67CEP8NTZXK5NVEJ7PJC	2025-09-02 13:52:15.031+00	2025-09-02 13:52:15.031+00	\N	region_id	eq
prule_01K45B67CRS6M1PSHPMF50JTKH	reg_01K3PSBQ648NC2JHPKNC9NZ9Q8	0	price_01K45B67CSR8F8GQVCSH6TBSM5	2025-09-02 13:52:15.031+00	2025-09-02 13:52:15.031+00	\N	region_id	eq
prule_01K45B67CV0B21ADHZKG0HX6ER	reg_01K3JZWG37V3F73P9FS34RHM1S	0	price_01K45B67CVVSJ3NK9G2TBSEV93	2025-09-02 13:52:15.031+00	2025-09-02 13:52:15.031+00	\N	region_id	eq
prule_01K45B67CWAVV1KBFMBNCZCZP5	reg_01K3PSBQ648NC2JHPKNC9NZ9Q8	0	price_01K45B67CXW2A3ZKXJECGZ0FY6	2025-09-02 13:52:15.031+00	2025-09-02 13:52:15.031+00	\N	region_id	eq
prule_01K45B67DAEE8FEPAXR71H42YR	reg_01K3JZWG37V3F73P9FS34RHM1S	0	price_01K45B67DAB1R3R435A9XGJ73A	2025-09-02 13:52:15.036+00	2025-09-02 13:52:15.036+00	\N	region_id	eq
prule_01K45B67DB1YDMFZMH08HSXWSA	reg_01K3PSBQ648NC2JHPKNC9NZ9Q8	0	price_01K45B67DBTM4GWHDDZKNKBB5X	2025-09-02 13:52:15.037+00	2025-09-02 13:52:15.037+00	\N	region_id	eq
prule_01K45B67DD72636GZPFBCYBFHM	reg_01K3JZWG37V3F73P9FS34RHM1S	0	price_01K45B67DSNWH9MJKR6QCCWC8W	2025-09-02 13:52:15.037+00	2025-09-02 13:52:15.037+00	\N	region_id	eq
prule_01K45B67DS8FST9R4FRGDQY2FG	reg_01K3PSBQ648NC2JHPKNC9NZ9Q8	0	price_01K45B67DSCZMRPXB8TFT8R6XK	2025-09-02 13:52:15.037+00	2025-09-02 13:52:15.037+00	\N	region_id	eq
prule_01K45B67DVB8XA2JW3Y9EYPYGV	reg_01K3JZWG37V3F73P9FS34RHM1S	0	price_01K45B67DV7JNA136FGNE0KV5Z	2025-09-02 13:52:15.037+00	2025-09-02 13:52:15.037+00	\N	region_id	eq
prule_01K45B67DWVF0CTSDY3QJQFZXD	reg_01K3PSBQ648NC2JHPKNC9NZ9Q8	0	price_01K45B67DWK1C30834VDYZ257B	2025-09-02 13:52:15.037+00	2025-09-02 13:52:15.037+00	\N	region_id	eq
prule_01K45B67MW71ECSEGFWYYTYPBA	reg_01K3JZWG37V3F73P9FS34RHM1S	0	price_01K45B67MXGYT06H92G2FZ7BCD	2025-09-02 13:52:15.037+00	2025-09-02 13:52:15.037+00	\N	region_id	eq
prule_01K45B67MXMQ223D9TYPSVY61B	reg_01K3PSBQ648NC2JHPKNC9NZ9Q8	0	price_01K45B67MXNFYN6HWE0A1CH2TY	2025-09-02 13:52:15.037+00	2025-09-02 13:52:15.037+00	\N	region_id	eq
prule_01K45B67MZZ0TK9J9337WBZ5DK	reg_01K3JZWG37V3F73P9FS34RHM1S	0	price_01K45B67N0V679CXHFD5W2B9B9	2025-09-02 13:52:15.038+00	2025-09-02 13:52:15.038+00	\N	region_id	eq
prule_01K45B67N05J5D7WS0FTJ3MVRZ	reg_01K3PSBQ648NC2JHPKNC9NZ9Q8	0	price_01K45B67N088JQ5WVF9NFD1616	2025-09-02 13:52:15.038+00	2025-09-02 13:52:15.038+00	\N	region_id	eq
prule_01K45C43Q1KG63SRJE3X4MT7CP	reg_01K3JZWG37V3F73P9FS34RHM1S	0	price_01K45C43MEC4C7E7GRJ0NZ8NMQ	2025-09-02 14:08:33.809493+00	2025-09-02 14:08:33.809493+00	\N	region_id	eq
prule_01K45C43Q34BSZDPPWVBB4B1DR	reg_01K3PSBQ648NC2JHPKNC9NZ9Q8	0	price_01K45C43MF2VAVZW2EY6EHBDPZ	2025-09-02 14:08:33.809493+00	2025-09-02 14:08:33.809493+00	\N	region_id	eq
prule_01K45C91PT6BNEPZ3PA7V00PD2	reg_01K3JZWG37V3F73P9FS34RHM1S	0	price_01K45C91K1HXG0Y1WD4ZEBHA7N	2025-09-02 14:11:15.576786+00	2025-09-02 14:11:15.576786+00	\N	region_id	eq
prule_01K45C91PYGGVGQ0TSKNSV0S2V	reg_01K3PSBQ648NC2JHPKNC9NZ9Q8	0	price_01K45C91K544X960APXZ6MEKZX	2025-09-02 14:11:15.576786+00	2025-09-02 14:11:15.576786+00	\N	region_id	eq
\.


--
-- Data for Name: price_set; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.price_set (id, created_at, updated_at, deleted_at) FROM stdin;
pset_01K3JWY19RBZQ4VWS5EJHF3HFY	2025-08-26 09:56:46.523+00	2025-08-26 11:01:24.615+00	2025-08-26 11:01:24.615+00
pset_01K3JWY19TSP1ZN4XVDPK6NCQ0	2025-08-26 09:56:46.523+00	2025-08-26 11:01:24.652+00	2025-08-26 11:01:24.615+00
pset_01K3JWY1JX9CC74DPY72A064J3	2025-08-26 09:56:46.814+00	2025-08-26 11:01:27.968+00	2025-08-26 11:01:27.968+00
pset_01K3JWY1JX09EF5Q61P3QSE9M8	2025-08-26 09:56:46.814+00	2025-08-26 11:01:28+00	2025-08-26 11:01:27.968+00
pset_01K3K2M904F49HY1SRR96YY59Y	2025-08-26 11:36:18.193+00	2025-08-27 07:57:29.795+00	2025-08-27 07:57:29.793+00
pset_01K3PN3QEWZNQ6XWZM8GQY9GB9	2025-08-27 20:57:02.173+00	2025-08-27 21:00:54.358+00	2025-08-27 21:00:54.358+00
pset_01K3PNWQ6AXGCM9EC0BYC63NQW	2025-08-27 21:10:41.099+00	2025-08-27 21:18:28.425+00	2025-08-27 21:18:28.425+00
pset_01K3QSZRZ36FA8BHGZMVHDF11H	2025-08-28 07:41:29.958+00	2025-08-28 07:41:29.958+00	\N
pset_01K3K0ZC0DQXQ1XQ893F8Q38P3	2025-08-26 11:07:24.559+00	2025-08-28 11:49:46.068+00	2025-08-28 11:49:46.068+00
pset_01K3K4XG4FC8T619W49S5QYB1C	2025-08-26 12:16:17.553+00	2025-08-28 11:49:50.336+00	2025-08-28 11:49:50.335+00
pset_01K3PARD8XWWDS99YREW9HMC8A	2025-08-27 17:56:05.535+00	2025-08-28 11:49:55.058+00	2025-08-28 11:49:55.057+00
pset_01K3PBK4AND5GJG7H6K42XWDW1	2025-08-27 18:10:41.122+00	2025-08-28 11:49:55.13+00	2025-08-28 11:49:55.057+00
pset_01K3K0GAN1VQBRQJFSASVEDEP5	2025-08-26 10:59:11.651+00	2025-08-28 11:55:03.426+00	2025-08-28 11:55:03.425+00
pset_01K3K0J907JGCC9967Y5KH6DTR	2025-08-26 11:00:15.498+00	2025-08-28 11:55:03.483+00	2025-08-28 11:55:03.425+00
pset_01K3K5PT71T1Y6D8MWN9JC7A4Q	2025-08-26 12:30:07.13+00	2025-08-28 11:55:03.536+00	2025-08-28 11:55:03.425+00
pset_01K3K5SDEH3QTMJ8QWA3CKG668	2025-08-26 12:31:32.306+00	2025-08-28 11:55:03.567+00	2025-08-28 11:55:03.425+00
pset_01K3PAD9P77VDSGQDKBGTXPCZ6	2025-08-27 17:50:01.419+00	2025-08-28 11:55:03.593+00	2025-08-28 11:55:03.425+00
pset_01K3R7V8HE6H2ZAMWHJSSDKSCK	2025-08-28 11:43:42.14+00	2025-09-02 13:11:14.2+00	2025-09-02 13:11:14.197+00
pset_01K3PQRRKBMVR3ZTWB4CFFGSGS	2025-08-27 21:43:28.635+00	2025-09-02 13:23:00.891+00	2025-09-02 13:23:00.891+00
pset_01K3PQRRKC8GH4CNXE7MKQY5QD	2025-08-27 21:43:28.638+00	2025-09-02 13:23:00.937+00	2025-09-02 13:23:00.891+00
pset_01K3PQRRKGYA44HR0ANSCFYNJM	2025-08-27 21:43:28.638+00	2025-09-02 13:23:00.97+00	2025-09-02 13:23:00.891+00
pset_01K3PQRRKPNJTMYD8RYQ0X874E	2025-08-27 21:43:28.638+00	2025-09-02 13:23:01.004+00	2025-09-02 13:23:00.891+00
pset_01K45B67BAVZKYQSBB6B0WRKQJ	2025-09-02 13:52:15.021+00	2025-09-02 13:52:15.021+00	\N
pset_01K45B67BB8WHCJJS8YJ3E3XTX	2025-09-02 13:52:15.021+00	2025-09-02 13:52:15.021+00	\N
pset_01K45B67BCVX6TKQ695QMWTNA9	2025-09-02 13:52:15.021+00	2025-09-02 13:52:15.021+00	\N
pset_01K45B67BDHQT5WHMBVH8NCM34	2025-09-02 13:52:15.021+00	2025-09-02 13:52:15.021+00	\N
pset_01K45B67BEP1RQ76NBTB575AQH	2025-09-02 13:52:15.021+00	2025-09-02 13:52:15.021+00	\N
pset_01K45B67BXZ9ANH5J4N52DCVM1	2025-09-02 13:52:15.021+00	2025-09-02 13:52:15.021+00	\N
pset_01K45B67CBT41E5DZYPT0BK7G3	2025-09-02 13:52:15.021+00	2025-09-02 13:52:15.021+00	\N
pset_01K45B67CSSN7ZR3KAE4KAJSSM	2025-09-02 13:52:15.021+00	2025-09-02 13:52:15.021+00	\N
pset_01K45B67CXZBESSM9Z7TY0Q0CT	2025-09-02 13:52:15.021+00	2025-09-02 13:52:15.021+00	\N
pset_01K45B67DC116NN95HQ4NQ383C	2025-09-02 13:52:15.021+00	2025-09-02 13:52:15.021+00	\N
pset_01K45B67DT941J49HDHZ4JECFZ	2025-09-02 13:52:15.021+00	2025-09-02 13:52:15.021+00	\N
pset_01K45B67DXXGW9W86XGP4AJYMG	2025-09-02 13:52:15.021+00	2025-09-02 13:52:15.021+00	\N
pset_01K45B67MYJHXG4ZHVPWFBV397	2025-09-02 13:52:15.021+00	2025-09-02 13:52:15.021+00	\N
pset_01K45B67N1CHSW426TXXT9YFTJ	2025-09-02 13:52:15.021+00	2025-09-02 13:52:15.021+00	\N
pset_01K45B67B9X2KW8N9EQX1Q77GG	2025-09-02 13:52:15.021+00	2025-09-02 13:52:15.021+00	\N
pset_01K45B67AXWBER1W2GV6NSG6GY	2025-09-02 13:52:15.012+00	2025-09-02 13:52:15.012+00	\N
pset_01K45CS549C08M0698220E15PW	2025-09-02 14:20:03.612+00	2025-09-02 14:20:03.612+00	\N
pset_01K45CS54ADCRWF18VG1JCSM8S	2025-09-02 14:20:03.613+00	2025-09-02 14:20:03.613+00	\N
pset_01K45CS54BM1AA651RFQ80TZNQ	2025-09-02 14:20:03.613+00	2025-09-02 14:20:03.613+00	\N
pset_01K45CS54BKK8BAQATBG354AGZ	2025-09-02 14:20:03.613+00	2025-09-02 14:20:03.613+00	\N
pset_01K45CS54C31QPP1G77VSX8MQ4	2025-09-02 14:20:03.613+00	2025-09-02 14:20:03.613+00	\N
pset_01K45CS54CVJJQDXJCARPTMRBD	2025-09-02 14:20:03.613+00	2025-09-02 14:20:03.613+00	\N
pset_01K45CS54RRQ40A52GFXD8N8TC	2025-09-02 14:20:03.613+00	2025-09-02 14:20:03.613+00	\N
pset_01K45CS54SFZJ273JHHJ00CB11	2025-09-02 14:20:03.613+00	2025-09-02 14:20:03.613+00	\N
pset_01K45CS54SB43AQ3ZKW1BRJ8VF	2025-09-02 14:20:03.613+00	2025-09-02 14:20:03.613+00	\N
pset_01K45CS54T8YD3GCK7YSQHNMYV	2025-09-02 14:20:03.613+00	2025-09-02 14:20:03.613+00	\N
pset_01K45CS54T811YCKBBM2VQ3YNJ	2025-09-02 14:20:03.613+00	2025-09-02 14:20:03.613+00	\N
pset_01K45CS54V8WFCWAR349H406P4	2025-09-02 14:20:03.613+00	2025-09-02 14:20:03.613+00	\N
\.


--
-- Data for Name: product; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.product (id, title, handle, subtitle, description, is_giftcard, status, thumbnail, weight, length, height, width, origin_country, hs_code, mid_code, material, collection_id, type_id, discountable, external_id, created_at, updated_at, deleted_at, metadata) FROM stdin;
prod_01K3JWY11VZHXAM8KQAHA475B0	WAW2 Gold	waw2-gold	\N	Gold for WAW2 Game	f	published	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	t	\N	2025-08-26 09:56:46.276+00	2025-08-26 11:01:24.491+00	2025-08-26 11:01:24.486+00	\N
prod_01K3JWY1DYFSGNCXVAY65E5CNG	FAFA Gold	fafa-gold	\N	Gold for FAFA Game	f	published	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	t	\N	2025-08-26 09:56:46.656+00	2025-08-26 11:01:27.929+00	2025-08-26 11:01:27.928+00	\N
prod_01K3K2M81RC3RXA0QAH7D38QK8	spider gold	spider-gold	new spGold	new	f	draft	http://localhost:9000/static/1756208176963-spider-net-vector-background-260nw-154742033.webp	\N	\N	\N	\N	\N	\N	\N	\N	pcol_01K3K0NJYG2MR5J4HXPV58K4TR	ptyp_01K3K010RX8RHKM77TM7GE15WA	f	\N	2025-08-26 11:36:17.215+00	2025-08-27 07:57:29.71+00	2025-08-27 07:57:29.699+00	\N
prod_01K3PN3PNPF0EGZP57R22Y0CSF	WAW2 Gold	waw2-gold		Official in-game currency for World at War 2. Fast and secure delivery.	f	published	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	t	\N	2025-08-27 20:57:01.377+00	2025-08-27 21:00:54.249+00	2025-08-27 21:00:54.245+00	\N
prod_01K3PNWPDNJEH7298AR2N99ZK3	WAW2 Gold	waw2-gold		Official in-game currency for World at War 2. Fast and secure delivery.	f	published	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	ptyp_01K3PNP0CBNPR6AR4TXMA9QQPJ	t	\N	2025-08-27 21:10:40.315+00	2025-08-27 21:43:20.452+00	2025-08-27 21:43:20.45+00	\N
prod_01K3K0ZAYA0A2F1SK0X6NFHV9Y	Gold from waw2	gold-from-waw2	newest	the popular one	f	published	http://localhost:9000/static/1756206443175-istockphoto-119420106-612x612.jpg	\N	\N	\N	\N	\N	\N	\N	\N	pcol_01K3K0NJYG2MR5J4HXPV58K4TR	ptyp_01K3K010RX8RHKM77TM7GE15WA	t	\N	2025-08-26 11:07:23.5+00	2025-08-28 11:49:45.975+00	2025-08-28 11:49:45.974+00	\N
prod_01K3K4XF173HMHH78RHCBTZKMB	gold spider	gold-spider	new spGold		f	published	http://localhost:9000/static/1756210576191-spider-net-vector-background-260nw-154742033.webp	\N	\N	\N	\N	\N	\N	\N	\N	pcol_01K3K0NJYG2MR5J4HXPV58K4TR	ptyp_01K3K010RX8RHKM77TM7GE15WA	t	\N	2025-08-26 12:16:16.453+00	2025-08-28 11:49:50.261+00	2025-08-28 11:49:50.26+00	\N
prod_01K3PARC73MB6ZDP065N7GGT1P	Coins	coins	Gold Coins	Gold Coins for gaming	f	published	http://localhost:9000/static/1756317364165-Gemini_Generated_Image_5zk2kl5zk2kl5zk2.png	\N	\N	\N	\N	\N	\N	\N	\N	pcol_01K3K0NJYG2MR5J4HXPV58K4TR	ptyp_01K3PAEEAHS87YHQM7R8B8BRNR	t	\N	2025-08-27 17:56:04.486+00	2025-08-28 11:49:55.02+00	2025-08-28 11:49:55.019+00	\N
prod_01K3R7V7GWZSGEEYH9BEV3JB94	WAW2 Power-up Pack	waw2-power-up-pack		A set of essential bonuses to improve your gaming experience in WAW2.	f	published	\N	\N	\N	\N	\N	\N	\N	\N	\N	pcol_01K3PTFBDP2R2A3PWZ4R8GH6AQ	ptyp_01K3PNP0CBNPR6AR4TXMA9QQPJ	t	\N	2025-08-28 11:43:41.123+00	2025-09-02 13:11:14.106+00	2025-09-02 13:11:14.1+00	\N
prod_01K3PQRQSJWEKBNQS5TX66BY82	WAW2 Gold	waw2-gold		Official in-game currency for World at War 2. Fast and secure delivery.	f	published	\N	\N	\N	\N	\N	\N	\N	\N	\N	pcol_01K3PTFBDP2R2A3PWZ4R8GH6AQ	ptyp_01K3PNP0CBNPR6AR4TXMA9QQPJ	t	\N	2025-08-27 21:43:27.803+00	2025-09-02 13:23:00.764+00	2025-09-02 13:23:00.761+00	\N
prod_01K45CRZ06HREGXFAPGH07W3FX	WoW Classic Addon	wow-classic-addon		WoW Classic Addon Gold	f	published	http://localhost:9000/static/1756822796975-Gemini_Generated_Image_74qxcs74qxcs74qx.png	\N	\N	\N	\N	\N	\N	\N	\N	pcol_01K459SJNVG92NK50Y72R8EDZD	ptyp_01K45964852NXR1ZB5VZNYKMAK	t	\N	2025-09-02 14:19:57.323+00	2025-09-02 14:19:57.323+00	\N	\N
prod_01K45B60NB35W28N7FDKDVPCQW	WOW Retail	wow-retail			f	published	http://localhost:9000/static/1756821126717-Gemini_Generated_Image_74qxcs74qxcs74qx.png	\N	\N	\N	\N	\N	\N	\N	\N	pcol_01K459SJNVG92NK50Y72R8EDZD	ptyp_01K45964852NXR1ZB5VZNYKMAK	t	\N	2025-09-02 13:52:07.953+00	2025-09-02 23:43:57.992+00	\N	{"NotVisible": {}, "OutOfStock": {"sc_01K45M8PV28V92Q48QMENCQ4W6": true}}
\.


--
-- Data for Name: product_category; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.product_category (id, name, description, handle, mpath, is_active, is_internal, rank, parent_category_id, created_at, updated_at, deleted_at, metadata) FROM stdin;
pcat_01K3K0PYZZNHH38W93Q1P52HT1	Gold 	Gold from ..	gold-	pcat_01K3K0PYZZNHH38W93Q1P52HT1	t	f	0	\N	2025-08-26 11:02:49.09+00	2025-08-28 11:51:11.896+00	2025-08-28 11:51:11.896+00	\N
pcat_01K3PTTD24SRWFM2W9HRDFVABJ	Currency		сurrency	pcat_01K3PTRENKAJPANQ8S65GTSXJG.pcat_01K3PTTD24SRWFM2W9HRDFVABJ	t	f	0	pcat_01K3PTRENKAJPANQ8S65GTSXJG	2025-08-27 22:36:48.069+00	2025-09-02 13:24:06.304+00	2025-09-02 13:24:06.304+00	\N
pcat_01K3PTRENKAJPANQ8S65GTSXJG	WAW2		waw2	pcat_01K3PTRENKAJPANQ8S65GTSXJG	f	f	0	\N	2025-08-27 22:35:44.18+00	2025-09-02 13:24:09.525+00	2025-09-02 13:24:09.52+00	\N
pcat_01K459QQ07DV2MA77VH9BXX791	Currencies 	Gaming currencies	currencies 	pcat_01K459QQ07DV2MA77VH9BXX791	t	f	0	\N	2025-09-02 13:26:50.634+00	2025-09-02 13:26:50.634+00	\N	\N
\.


--
-- Data for Name: product_category_product; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.product_category_product (product_id, product_category_id) FROM stdin;
prod_01K3K0ZAYA0A2F1SK0X6NFHV9Y	pcat_01K3K0PYZZNHH38W93Q1P52HT1
prod_01K3K2M81RC3RXA0QAH7D38QK8	pcat_01K3K0PYZZNHH38W93Q1P52HT1
prod_01K3K4XF173HMHH78RHCBTZKMB	pcat_01K3K0PYZZNHH38W93Q1P52HT1
prod_01K3PARC73MB6ZDP065N7GGT1P	pcat_01K3K0PYZZNHH38W93Q1P52HT1
prod_01K3PQRQSJWEKBNQS5TX66BY82	pcat_01K3PTRENKAJPANQ8S65GTSXJG
prod_01K3PQRQSJWEKBNQS5TX66BY82	pcat_01K3PTTD24SRWFM2W9HRDFVABJ
prod_01K3R7V7GWZSGEEYH9BEV3JB94	pcat_01K3PTRENKAJPANQ8S65GTSXJG
prod_01K45B60NB35W28N7FDKDVPCQW	pcat_01K459QQ07DV2MA77VH9BXX791
prod_01K45CRZ06HREGXFAPGH07W3FX	pcat_01K459QQ07DV2MA77VH9BXX791
\.


--
-- Data for Name: product_collection; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.product_collection (id, title, handle, metadata, created_at, updated_at, deleted_at) FROM stdin;
pcol_01K3K0NJYG2MR5J4HXPV58K4TR	gold	gold-collections-	\N	2025-08-26 11:02:03.971162+00	2025-08-28 11:50:47.152+00	2025-08-28 11:50:47.152+00
pcol_01K3PTFBDP2R2A3PWZ4R8GH6AQ	World at War 2 Products	waw2-products	\N	2025-08-27 22:30:45.920664+00	2025-09-02 13:23:21.005+00	2025-09-02 13:23:21.004+00
pcol_01K459SJNVG92NK50Y72R8EDZD	WoW	wow	\N	2025-09-02 13:27:51.736536+00	2025-09-02 13:27:51.736536+00	\N
pcol_01K459TDGKTZZ0PBEP17VPBTF9	FIFA	fifa	\N	2025-09-02 13:28:19.217323+00	2025-09-02 13:28:19.217323+00	\N
\.


--
-- Data for Name: product_option; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.product_option (id, title, product_id, metadata, created_at, updated_at, deleted_at) FROM stdin;
opt_01K3JWY12363GZ3QHDAFBNK2FQ	Amount	prod_01K3JWY11VZHXAM8KQAHA475B0	\N	2025-08-26 09:56:46.277+00	2025-08-26 11:01:24.563+00	2025-08-26 11:01:24.486+00
opt_01K3JWY1DZV6M0CTVEK8Z0DN9P	Amount	prod_01K3JWY1DYFSGNCXVAY65E5CNG	\N	2025-08-26 09:56:46.656+00	2025-08-26 11:01:27.966+00	2025-08-26 11:01:27.928+00
opt_01K3K2M81WMYQCWJ5V4JVNSM91	Default option	prod_01K3K2M81RC3RXA0QAH7D38QK8	\N	2025-08-26 11:36:17.216+00	2025-08-27 07:57:29.762+00	2025-08-27 07:57:29.699+00
opt_01K3K32YZ7Y3N527D1BQGDWMY5	2	prod_01K3K2M81RC3RXA0QAH7D38QK8	\N	2025-08-26 11:44:19.432+00	2025-08-27 07:57:29.762+00	2025-08-27 07:57:29.699+00
opt_01K3PN3PNXXVGJVMSN2DDFAM09	Default option	prod_01K3PN3PNPF0EGZP57R22Y0CSF	\N	2025-08-27 20:57:01.38+00	2025-08-27 21:00:54.337+00	2025-08-27 21:00:54.245+00
opt_01K3PNWPDS0S2SV7JYCJDMSR4M	Default option	prod_01K3PNWPDNJEH7298AR2N99ZK3	\N	2025-08-27 21:10:40.317+00	2025-08-27 21:43:20.49+00	2025-08-27 21:43:20.45+00
opt_01K3PNYPDZK9VNRHN3YNHVDY2Z	Amount	prod_01K3PNWPDNJEH7298AR2N99ZK3	\N	2025-08-27 21:11:45.858+00	2025-08-27 21:43:20.49+00	2025-08-27 21:43:20.45+00
opt_01K3PP0HXZC1G45DJAJ91VSJ6Q	Server	prod_01K3PNWPDNJEH7298AR2N99ZK3	\N	2025-08-27 21:12:46.789+00	2025-08-27 21:43:20.491+00	2025-08-27 21:43:20.45+00
opt_01K3K0ZAYQTG2W3KQ31149JBJ7	Gold 2	prod_01K3K0ZAYA0A2F1SK0X6NFHV9Y	\N	2025-08-26 11:07:23.507+00	2025-08-28 11:49:46.049+00	2025-08-28 11:49:45.974+00
opt_01K3K0ZAYSTV42YM7P5H1Y15S4	Gold 3	prod_01K3K0ZAYA0A2F1SK0X6NFHV9Y	\N	2025-08-26 11:07:23.507+00	2025-08-28 11:49:46.049+00	2025-08-28 11:49:45.974+00
opt_01K3K4XF1J8FBP5PWZPFXZ1N2B	1	prod_01K3K4XF173HMHH78RHCBTZKMB	\N	2025-08-26 12:16:16.457+00	2025-08-28 11:49:50.332+00	2025-08-28 11:49:50.26+00
opt_01K3K4XF1N28C58VG9E029GPFT	2	prod_01K3K4XF173HMHH78RHCBTZKMB	\N	2025-08-26 12:16:16.461+00	2025-08-28 11:49:50.333+00	2025-08-28 11:49:50.26+00
opt_01K3PARC7H9P71VAXXEQF2S1HV	1	prod_01K3PARC73MB6ZDP065N7GGT1P	\N	2025-08-27 17:56:04.487+00	2025-08-28 11:49:55.055+00	2025-08-28 11:49:55.019+00
opt_01K3PARC7JP1P2K1SHNV56SE9T	2	prod_01K3PARC73MB6ZDP065N7GGT1P	\N	2025-08-27 17:56:04.489+00	2025-08-28 11:49:55.055+00	2025-08-28 11:49:55.019+00
opt_01K3PARC7K1NF3NG4MHWSRD5B4	3	prod_01K3PARC73MB6ZDP065N7GGT1P	\N	2025-08-27 17:56:04.492+00	2025-08-28 11:49:55.055+00	2025-08-28 11:49:55.019+00
opt_01K3PBHQPBZQGJ1ZX110WZZS9C	4	prod_01K3PARC73MB6ZDP065N7GGT1P	\N	2025-08-27 18:09:55.421+00	2025-08-28 11:49:55.055+00	2025-08-28 11:49:55.019+00
opt_01K3R7V7HF26THJSFVDDNW0BX4	Default option	prod_01K3R7V7GWZSGEEYH9BEV3JB94	\N	2025-08-28 11:43:41.126+00	2025-09-02 13:11:14.189+00	2025-09-02 13:11:14.1+00
opt_01K3PQRQSP89MR3R9GC99VM004	Amount	prod_01K3PQRQSJWEKBNQS5TX66BY82	\N	2025-08-27 21:43:27.803+00	2025-09-02 13:23:00.819+00	2025-09-02 13:23:00.761+00
opt_01K3PQRQSSV3DE51MM52HK9A7B	Server	prod_01K3PQRQSJWEKBNQS5TX66BY82	\N	2025-08-27 21:43:27.805+00	2025-09-02 13:23:00.819+00	2025-09-02 13:23:00.761+00
opt_01K45B60P3HQ5AX0RYYH0SYX7N	Platform 	prod_01K45B60NB35W28N7FDKDVPCQW	\N	2025-09-02 13:52:07.972+00	2025-09-02 13:52:07.972+00	\N
opt_01K45B60P5928TF2N8Z2PA76TB	Server	prod_01K45B60NB35W28N7FDKDVPCQW	\N	2025-09-02 13:52:07.978+00	2025-09-02 13:52:07.978+00	\N
opt_01K45B60PCTP5K28T16BKK4QKN	Faction	prod_01K45B60NB35W28N7FDKDVPCQW	\N	2025-09-02 13:52:07.98+00	2025-09-02 13:52:07.98+00	\N
opt_01K45CRZ08S204YEA6HQVH29D2	Platform 	prod_01K45CRZ06HREGXFAPGH07W3FX	\N	2025-09-02 14:19:57.324+00	2025-09-02 14:19:57.324+00	\N
opt_01K45CRZ0835HTEF063YM1YN6H	Server	prod_01K45CRZ06HREGXFAPGH07W3FX	\N	2025-09-02 14:19:57.324+00	2025-09-02 14:19:57.324+00	\N
opt_01K45CRZ0949R4B3QA52RBFQHK	Faction	prod_01K45CRZ06HREGXFAPGH07W3FX	\N	2025-09-02 14:19:57.324+00	2025-09-02 14:19:57.324+00	\N
\.


--
-- Data for Name: product_option_value; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.product_option_value (id, value, option_id, metadata, created_at, updated_at, deleted_at) FROM stdin;
optval_01K3JWY121VFQ4MCKCXM0C3X9C	1000	opt_01K3JWY12363GZ3QHDAFBNK2FQ	\N	2025-08-26 09:56:46.278+00	2025-08-26 11:01:24.608+00	2025-08-26 11:01:24.486+00
optval_01K3JWY12199Z30246VM7JHBK4	5000	opt_01K3JWY12363GZ3QHDAFBNK2FQ	\N	2025-08-26 09:56:46.278+00	2025-08-26 11:01:24.608+00	2025-08-26 11:01:24.486+00
optval_01K3JWY1DZWVSCSQ5TEM77W1SD	1000	opt_01K3JWY1DZV6M0CTVEK8Z0DN9P	\N	2025-08-26 09:56:46.656+00	2025-08-26 11:01:27.984+00	2025-08-26 11:01:27.928+00
optval_01K3JWY1DZAPT856YF7Z955J3B	5000	opt_01K3JWY1DZV6M0CTVEK8Z0DN9P	\N	2025-08-26 09:56:46.657+00	2025-08-26 11:01:27.984+00	2025-08-26 11:01:27.928+00
optval_01K3K2M81VXGDPNJMZK3Z9YWT5	Default option value	opt_01K3K2M81WMYQCWJ5V4JVNSM91	\N	2025-08-26 11:36:17.216+00	2025-08-27 07:57:29.806+00	2025-08-27 07:57:29.699+00
optval_01K3K32YZ7DK03NC1V0D91B73J	2000	opt_01K3K32YZ7Y3N527D1BQGDWMY5	\N	2025-08-26 11:44:19.432+00	2025-08-27 07:57:29.805+00	2025-08-27 07:57:29.699+00
optval_01K3PN3PNS4V3PSX0KZ2C50R5G	Default option value	opt_01K3PN3PNXXVGJVMSN2DDFAM09	\N	2025-08-27 20:57:01.38+00	2025-08-27 21:00:54.382+00	2025-08-27 21:00:54.245+00
optval_01K3PNWPDQ4SKH8A68YE3CT4AS	Default option value	opt_01K3PNWPDS0S2SV7JYCJDMSR4M	\N	2025-08-27 21:10:40.319+00	2025-08-27 21:43:20.532+00	2025-08-27 21:43:20.45+00
optval_01K3PNYPDX8P89CSYZX9BRGY0P	1000	opt_01K3PNYPDZK9VNRHN3YNHVDY2Z	\N	2025-08-27 21:11:45.859+00	2025-08-27 21:43:20.53+00	2025-08-27 21:43:20.45+00
optval_01K3PNYPDYYRJA94Z071JF0307	5000	opt_01K3PNYPDZK9VNRHN3YNHVDY2Z	\N	2025-08-27 21:11:45.859+00	2025-08-27 21:43:20.531+00	2025-08-27 21:43:20.45+00
optval_01K3PP0HXVJA61CSP0FVZK9Y75	Europe	opt_01K3PP0HXZC1G45DJAJ91VSJ6Q	\N	2025-08-27 21:12:46.79+00	2025-08-27 21:43:20.531+00	2025-08-27 21:43:20.45+00
optval_01K3PP0HXXFXE3JWWAKSN78W52	US	opt_01K3PP0HXZC1G45DJAJ91VSJ6Q	\N	2025-08-27 21:12:46.79+00	2025-08-27 21:43:20.532+00	2025-08-27 21:43:20.45+00
optval_01K3K0ZAYP6QEQ24FHHGBMNAZ1	1000	opt_01K3K0ZAYQTG2W3KQ31149JBJ7	\N	2025-08-26 11:07:23.507+00	2025-08-28 11:49:46.118+00	2025-08-28 11:49:45.974+00
optval_01K3K0ZAYRJAH48VSC4BY5420G	5000	opt_01K3K0ZAYSTV42YM7P5H1Y15S4	\N	2025-08-26 11:07:23.507+00	2025-08-28 11:49:46.117+00	2025-08-28 11:49:45.974+00
optval_01K3K4XF1EKVTWAEG8Q3HWQ9FE	2000	opt_01K3K4XF1J8FBP5PWZPFXZ1N2B	\N	2025-08-26 12:16:16.458+00	2025-08-28 11:49:50.393+00	2025-08-28 11:49:50.26+00
optval_01K3K4XF1MJ88YPXGM9JV66ARJ	4000	opt_01K3K4XF1N28C58VG9E029GPFT	\N	2025-08-26 12:16:16.462+00	2025-08-28 11:49:50.393+00	2025-08-28 11:49:50.26+00
optval_01K3PARC7GW5NMQQPP0PAMPSC7	1000	opt_01K3PARC7H9P71VAXXEQF2S1HV	\N	2025-08-27 17:56:04.488+00	2025-08-28 11:49:55.124+00	2025-08-28 11:49:55.019+00
optval_01K3PARC7J3TEH3V9KFCZSRQGG	2000	opt_01K3PARC7JP1P2K1SHNV56SE9T	\N	2025-08-27 17:56:04.491+00	2025-08-28 11:49:55.123+00	2025-08-28 11:49:55.019+00
optval_01K3PARC7K581YJP601ST8E6V5	3000	opt_01K3PARC7K1NF3NG4MHWSRD5B4	\N	2025-08-27 17:56:04.493+00	2025-08-28 11:49:55.124+00	2025-08-28 11:49:55.019+00
optval_01K3PBHQPAPA8JTWHW6P1P21JF	4000	opt_01K3PBHQPBZQGJ1ZX110WZZS9C	\N	2025-08-27 18:09:55.424+00	2025-08-28 11:49:55.124+00	2025-08-28 11:49:55.019+00
optval_01K3R7V7H4G64XFT33G4BHQ276	Default option value	opt_01K3R7V7HF26THJSFVDDNW0BX4	\N	2025-08-28 11:43:41.126+00	2025-09-02 13:11:14.287+00	2025-09-02 13:11:14.1+00
optval_01K3PQRQSMBGX1VS4KX7QVJNKE	1000	opt_01K3PQRQSP89MR3R9GC99VM004	\N	2025-08-27 21:43:27.804+00	2025-09-02 13:23:00.883+00	2025-09-02 13:23:00.761+00
optval_01K3PQRQSP93NZP2TYP8Q835HV	5000	opt_01K3PQRQSP89MR3R9GC99VM004	\N	2025-08-27 21:43:27.804+00	2025-09-02 13:23:00.884+00	2025-09-02 13:23:00.761+00
optval_01K3PQRQSQEQH0W01075SY9T7W	Europe	opt_01K3PQRQSSV3DE51MM52HK9A7B	\N	2025-08-27 21:43:27.805+00	2025-09-02 13:23:00.88+00	2025-09-02 13:23:00.761+00
optval_01K3PQRQSR8JN66AM9M5BHXQ08	US	opt_01K3PQRQSSV3DE51MM52HK9A7B	\N	2025-08-27 21:43:27.806+00	2025-09-02 13:23:00.881+00	2025-09-02 13:23:00.761+00
optval_01K45B60NS9FYF92QD78Y3YF12	PC	opt_01K45B60P3HQ5AX0RYYH0SYX7N	\N	2025-09-02 13:52:07.973+00	2025-09-02 13:52:07.973+00	\N
optval_01K45B60NYF3WCYD43CNKQKF8A	Xbox	opt_01K45B60P3HQ5AX0RYYH0SYX7N	\N	2025-09-02 13:52:07.973+00	2025-09-02 13:52:07.973+00	\N
optval_01K45B60P2NW1GYH2C4SPA764C	PS4	opt_01K45B60P3HQ5AX0RYYH0SYX7N	\N	2025-09-02 13:52:07.977+00	2025-09-02 13:52:07.977+00	\N
optval_01K45B60P383E08CS2J7CWKDFE	Mobile	opt_01K45B60P3HQ5AX0RYYH0SYX7N	\N	2025-09-02 13:52:07.977+00	2025-09-02 13:52:07.977+00	\N
optval_01K45B60P44A04CK968REPN8CG	US	opt_01K45B60P5928TF2N8Z2PA76TB	\N	2025-09-02 13:52:07.978+00	2025-09-02 13:52:07.978+00	\N
optval_01K45B60P55H8738YQ3DSZFYSW	EU	opt_01K45B60P5928TF2N8Z2PA76TB	\N	2025-09-02 13:52:07.978+00	2025-09-02 13:52:07.978+00	\N
optval_01K45B60P91NHAEJEDYMXZ9RAK	Alliance	opt_01K45B60PCTP5K28T16BKK4QKN	\N	2025-09-02 13:52:07.98+00	2025-09-02 13:52:07.98+00	\N
optval_01K45B60PB8TSYT3X85C4JHKBZ	Horde	opt_01K45B60PCTP5K28T16BKK4QKN	\N	2025-09-02 13:52:07.981+00	2025-09-02 13:52:07.981+00	\N
optval_01K45CRZ07XFV670TB51R447WA	PC	opt_01K45CRZ08S204YEA6HQVH29D2	\N	2025-09-02 14:19:57.324+00	2025-09-02 14:19:57.324+00	\N
optval_01K45CRZ07RDJDE6J1N1M88T1V	Xbox	opt_01K45CRZ08S204YEA6HQVH29D2	\N	2025-09-02 14:19:57.324+00	2025-09-02 14:19:57.324+00	\N
optval_01K45CRZ07VYZTX6KTAREJXPTR	PS4	opt_01K45CRZ08S204YEA6HQVH29D2	\N	2025-09-02 14:19:57.324+00	2025-09-02 14:19:57.324+00	\N
optval_01K45CRZ08XCHCTT3WJTGQDDMJ	US	opt_01K45CRZ0835HTEF063YM1YN6H	\N	2025-09-02 14:19:57.324+00	2025-09-02 14:19:57.324+00	\N
optval_01K45CRZ080BSEK2W5Z0XCPSE8	EU	opt_01K45CRZ0835HTEF063YM1YN6H	\N	2025-09-02 14:19:57.324+00	2025-09-02 14:19:57.324+00	\N
optval_01K45CRZ092F9SRHZHJMR0RG20	Horde	opt_01K45CRZ0949R4B3QA52RBFQHK	\N	2025-09-02 14:19:57.324+00	2025-09-02 14:19:57.324+00	\N
optval_01K45CRZ095QWVWZAM6PN6G8Z8	Alliance	opt_01K45CRZ0949R4B3QA52RBFQHK	\N	2025-09-02 14:19:57.324+00	2025-09-02 14:19:57.324+00	\N
\.


--
-- Data for Name: product_sales_channel; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.product_sales_channel (product_id, sales_channel_id, id, created_at, updated_at, deleted_at) FROM stdin;
prod_01K3JWY1DYFSGNCXVAY65E5CNG	sc_01K3JWY0YSCXSX5JGB4B4E0CT6	prodsc_01K3JWY1ESAMAVKK2CR1KQX5NR	2025-08-26 09:56:46.678211+00	2025-08-26 10:08:48.58+00	2025-08-26 10:08:48.577+00
prod_01K3JWY11VZHXAM8KQAHA475B0	sc_01K3JWY0Y96G4DCFNT490Q5GMR	prodsc_01K3JWY13G2Q7HK20VPQPWDVBD	2025-08-26 09:56:46.318324+00	2025-08-26 10:09:00.475+00	2025-08-26 10:09:00.474+00
prod_01K3K2M81RC3RXA0QAH7D38QK8	sc_01K3JXK91A0709VH2529PCXFX4	prodsc_01K3K2M8924XF0J67SYBSKY8MD	2025-08-26 11:36:17.431596+00	2025-08-27 07:57:29.722+00	2025-08-27 07:57:29.719+00
prod_01K3PN3PNPF0EGZP57R22Y0CSF	sc_01K3PMX8F7CAP5WVWEZY85A67W	prodsc_01K3PN3PVY0ZJ0GYBPS1AM9T6V	2025-08-27 20:57:01.563812+00	2025-08-27 21:00:54.262+00	2025-08-27 21:00:54.261+00
prod_01K3K0ZAYA0A2F1SK0X6NFHV9Y	sc_01K3JXK91A0709VH2529PCXFX4	prodsc_01K3K0ZB5PC0NFEXG4GBWA9Y3Y	2025-08-26 11:07:23.698096+00	2025-08-28 11:49:46.019+00	2025-08-28 11:49:46.018+00
prod_01K3K4XF173HMHH78RHCBTZKMB	sc_01K3JXK91A0709VH2529PCXFX4	prodsc_01K3K4XF7Z5SFGHYTA62CPH4NP	2025-08-26 12:16:16.635599+00	2025-08-28 11:49:50.284+00	2025-08-28 11:49:50.281+00
prod_01K3K4XF173HMHH78RHCBTZKMB	sc_01K3JWY0MXTAQKDC9TYGCKG5GC	prodsc_01K3K4XF802CNEDQ04TGJWF9W9	2025-08-26 12:16:16.635599+00	2025-08-28 11:49:50.286+00	2025-08-28 11:49:50.281+00
prod_01K3PARC73MB6ZDP065N7GGT1P	sc_01K3JXK91A0709VH2529PCXFX4	prodsc_01K3PARCF4YJCP9GJ01F6KV28G	2025-08-27 17:56:04.704399+00	2025-08-28 11:49:55.029+00	2025-08-28 11:49:55.028+00
prod_01K3R7V7GWZSGEEYH9BEV3JB94	sc_01K3PMX8F7CAP5WVWEZY85A67W	prodsc_01K3R7V7R337ET11EWB9FFFFYK	2025-08-28 11:43:41.311287+00	2025-09-02 13:11:14.137+00	2025-09-02 13:11:14.136+00
prod_01K3PQRQSJWEKBNQS5TX66BY82	sc_01K3PMX8F7CAP5WVWEZY85A67W	prodsc_01K3PREZFJC6JS344FVZ9P3PK8	2025-08-27 21:55:36.560598+00	2025-09-02 13:11:50.641+00	2025-09-02 13:11:50.64+00
prod_01K45B60NB35W28N7FDKDVPCQW	sc_01K42JH4NCD30BP6PJGM6D69FZ	prodsc_01K45B63GZH81P8DX21V41TKBZ	2025-09-02 13:52:10.782035+00	2025-09-02 13:52:10.782035+00	\N
prod_01K45CRZ06HREGXFAPGH07W3FX	sc_01K42JH4NCD30BP6PJGM6D69FZ	prodsc_01K45CRZ56WYQCATJP6NV6HA71	2025-09-02 14:19:57.445754+00	2025-09-02 14:19:57.445754+00	\N
prod_01K45CRZ06HREGXFAPGH07W3FX	sc_01K45M8PV28V92Q48QMENCQ4W6	prodsc_01K45M942MV03YRMVWD3D8T8XH	2025-09-02 16:31:06.818328+00	2025-09-02 16:31:06.818328+00	\N
prod_01K45B60NB35W28N7FDKDVPCQW	sc_01K45M8PV28V92Q48QMENCQ4W6	prodsc_01K45MC0XAF5SBHV16AV63C0RQ	2025-09-02 16:32:41.885928+00	2025-09-02 16:32:41.885928+00	\N
\.


--
-- Data for Name: product_shipping_profile; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.product_shipping_profile (product_id, shipping_profile_id, id, created_at, updated_at, deleted_at) FROM stdin;
prod_01K3K2M81RC3RXA0QAH7D38QK8	sp_01K3JWX5RNJXZ6ESD5Z1B18S5R	prodsp_01K3K2M8BTK5ZQQ0HNFF03QWZ7	2025-08-26 11:36:17.52905+00	2025-08-27 07:57:29.744+00	2025-08-27 07:57:29.743+00
prod_01K3K0ZAYA0A2F1SK0X6NFHV9Y	sp_01K3JWX5RNJXZ6ESD5Z1B18S5R	prodsp_01K3K0ZB9W5E4HN69P8CZ2SV3F	2025-08-26 11:07:23.834763+00	2025-08-28 11:49:46.029+00	2025-08-28 11:49:46.028+00
prod_01K3K4XF173HMHH78RHCBTZKMB	sp_01K3JWX5RNJXZ6ESD5Z1B18S5R	prodsp_01K3K4XFD8P3SCERZREFFYR601	2025-08-26 12:16:16.804832+00	2025-08-28 11:49:50.309+00	2025-08-28 11:49:50.308+00
prod_01K3PARC73MB6ZDP065N7GGT1P	sp_01K3JWX5RNJXZ6ESD5Z1B18S5R	prodsp_01K3PARCM36X23RJX4KFTFYDY7	2025-08-27 17:56:04.864283+00	2025-08-28 11:49:55.039+00	2025-08-28 11:49:55.038+00
prod_01K3R7V7GWZSGEEYH9BEV3JB94	sp_01K3R3VN0XQDFKZ485F8BPD89N	prodsp_01K3R7V7VZ6GBZ7ZVJPK98YQ83	2025-08-28 11:43:41.437332+00	2025-09-02 13:11:14.155+00	2025-09-02 13:11:14.153+00
prod_01K3PQRQSJWEKBNQS5TX66BY82	sp_01K3R3VN0XQDFKZ485F8BPD89N	prodsp_01K3R4F4PYJ56K5C7SECQ4J79V	2025-08-28 10:44:39.261191+00	2025-09-02 13:23:00.825+00	2025-09-02 13:23:00.823+00
prod_01K45B60NB35W28N7FDKDVPCQW	sp_01K3R3VN0XQDFKZ485F8BPD89N	prodsp_01K45B63Z38WJ26PRYFNFM2WTQ	2025-09-02 13:52:11.226426+00	2025-09-02 13:52:11.226426+00	\N
prod_01K45CRZ06HREGXFAPGH07W3FX	sp_01K3R3VN0XQDFKZ485F8BPD89N	prodsp_01K45CRZPZADBK9TANH2S89NPM	2025-09-02 14:19:58.046431+00	2025-09-02 14:19:58.046431+00	\N
\.


--
-- Data for Name: product_tag; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.product_tag (id, value, metadata, created_at, updated_at, deleted_at) FROM stdin;
ptag_01K3PT7DNMESEPT3H2Y3TWTJPA	Bestseller	\N	2025-08-27 22:26:26.11+00	2025-08-27 22:26:26.11+00	\N
ptag_01K3K028ZGMGX159PA6WS672NH	gold	\N	2025-08-26 10:51:31.187+00	2025-08-28 11:54:49.68+00	2025-08-28 11:54:49.68+00
ptag_01K3PAEY79CME5PQT2BF31QY1F	Coins 	\N	2025-08-27 17:50:55.21+00	2025-08-28 11:54:55.384+00	2025-08-28 11:54:55.384+00
ptag_01K4597009HJA46YFNYQDG63QH	WOW	\N	2025-09-02 13:17:42.804+00	2025-09-02 13:17:42.804+00	\N
ptag_01K3PT5V76ZC0638W2SNNE68KN	WAW2	\N	2025-08-27 22:25:34.446+00	2025-09-02 13:17:51.838+00	2025-09-02 13:17:51.837+00
ptag_01K3PT6MQ7368ZF6ZCVYYKARY0	Gold	\N	2025-08-27 22:26:00.552+00	2025-09-02 13:17:57.58+00	2025-09-02 13:17:57.58+00
ptag_01K4597QC274QJFS9MZKN9XJZ8	FIFA	\N	2025-09-02 13:18:06.723+00	2025-09-02 13:18:06.723+00	\N
\.


--
-- Data for Name: product_tags; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.product_tags (product_id, product_tag_id) FROM stdin;
prod_01K3K0ZAYA0A2F1SK0X6NFHV9Y	ptag_01K3K028ZGMGX159PA6WS672NH
prod_01K3K2M81RC3RXA0QAH7D38QK8	ptag_01K3K028ZGMGX159PA6WS672NH
prod_01K3K4XF173HMHH78RHCBTZKMB	ptag_01K3K028ZGMGX159PA6WS672NH
prod_01K3PARC73MB6ZDP065N7GGT1P	ptag_01K3PAEY79CME5PQT2BF31QY1F
prod_01K3PQRQSJWEKBNQS5TX66BY82	ptag_01K3PT5V76ZC0638W2SNNE68KN
prod_01K3PQRQSJWEKBNQS5TX66BY82	ptag_01K3PT6MQ7368ZF6ZCVYYKARY0
prod_01K3PQRQSJWEKBNQS5TX66BY82	ptag_01K3PT7DNMESEPT3H2Y3TWTJPA
prod_01K3R7V7GWZSGEEYH9BEV3JB94	ptag_01K3PT5V76ZC0638W2SNNE68KN
prod_01K3R7V7GWZSGEEYH9BEV3JB94	ptag_01K3PT7DNMESEPT3H2Y3TWTJPA
prod_01K45B60NB35W28N7FDKDVPCQW	ptag_01K4597009HJA46YFNYQDG63QH
prod_01K45B60NB35W28N7FDKDVPCQW	ptag_01K3PT7DNMESEPT3H2Y3TWTJPA
prod_01K45CRZ06HREGXFAPGH07W3FX	ptag_01K4597009HJA46YFNYQDG63QH
\.


--
-- Data for Name: product_type; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.product_type (id, value, metadata, created_at, updated_at, deleted_at) FROM stdin;
ptyp_01K3PAEEAHS87YHQM7R8B8BRNR	Coins 	\N	2025-08-27 17:50:38.93+00	2025-08-28 11:54:33.314+00	2025-08-28 11:54:33.314+00
ptyp_01K3K01V27FTME8K00YTMKQANR	5000	\N	2025-08-26 10:51:16.936+00	2025-08-28 11:54:37.741+00	2025-08-28 11:54:37.74+00
ptyp_01K3K010RX8RHKM77TM7GE15WA	1000	\N	2025-08-26 10:50:50.024+00	2025-08-28 11:54:41.189+00	2025-08-28 11:54:41.188+00
ptyp_01K45964852NXR1ZB5VZNYKMAK	Gaming currencies	\N	2025-09-02 13:17:14.375+00	2025-09-02 13:17:14.375+00	\N
ptyp_01K3PNP0CBNPR6AR4TXMA9QQPJ	digital	\N	2025-08-27 21:07:01.132+00	2025-09-02 13:17:24.708+00	2025-09-02 13:17:24.707+00
\.


--
-- Data for Name: product_variant; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.product_variant (id, title, sku, barcode, ean, upc, allow_backorder, manage_inventory, hs_code, origin_country, mid_code, material, weight, length, height, width, metadata, variant_rank, product_id, created_at, updated_at, deleted_at) FROM stdin;
variant_01K3JWY15VB7YZNTH758XFQCV2	1000 Gold	WAW2-1000	\N	\N	\N	f	t	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	prod_01K3JWY11VZHXAM8KQAHA475B0	2025-08-26 09:56:46.396+00	2025-08-26 11:01:24.562+00	2025-08-26 11:01:24.486+00
variant_01K3JWY15WD5DEN9VGJW5PSZ9D	5000 Gold	WAW2-5000	\N	\N	\N	f	t	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	prod_01K3JWY11VZHXAM8KQAHA475B0	2025-08-26 09:56:46.397+00	2025-08-26 11:01:24.562+00	2025-08-26 11:01:24.486+00
variant_01K3JWY1G3NYWJ3H5EN83C26TP	1000 Gold	FAFA-1000	\N	\N	\N	f	t	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	prod_01K3JWY1DYFSGNCXVAY65E5CNG	2025-08-26 09:56:46.725+00	2025-08-26 11:01:27.966+00	2025-08-26 11:01:27.928+00
variant_01K3JWY1G40HKZS59Y9PTC0C24	5000 Gold	FAFA-5000	\N	\N	\N	f	t	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	prod_01K3JWY1DYFSGNCXVAY65E5CNG	2025-08-26 09:56:46.725+00	2025-08-26 11:01:27.966+00	2025-08-26 11:01:27.928+00
variant_01K3K2M8H568MMXF81913W511D	Default variant	\N	\N	\N	\N	f	t	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	prod_01K3K2M81RC3RXA0QAH7D38QK8	2025-08-26 11:36:17.711+00	2025-08-27 07:57:29.761+00	2025-08-27 07:57:29.699+00
variant_01K3PN3Q5AXE1CZ0Z2YJC4STXN	Default variant	\N	\N	\N	\N	f	f	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	prod_01K3PN3PNPF0EGZP57R22Y0CSF	2025-08-27 20:57:01.872+00	2025-08-27 21:00:54.336+00	2025-08-27 21:00:54.245+00
variant_01K3PNWPSG9SYR65THR17WJ27G	Default variant	\N	\N	\N	\N	f	f	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	prod_01K3PNWPDNJEH7298AR2N99ZK3	2025-08-27 21:10:40.693+00	2025-08-27 21:43:20.49+00	2025-08-27 21:43:20.45+00
variant_01K3K0ZBJCQJMWVPBB2QTC1CXY	1000 / 5000	\N	\N	\N	\N	f	t	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	prod_01K3K0ZAYA0A2F1SK0X6NFHV9Y	2025-08-26 11:07:24.109+00	2025-08-28 11:49:46.048+00	2025-08-28 11:49:45.974+00
variant_01K3K4XFNBQ31FZT2HXP2NFMS1	2000 / 4000	2000000	\N	\N	\N	f	t	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	prod_01K3K4XF173HMHH78RHCBTZKMB	2025-08-26 12:16:17.076+00	2025-08-28 11:49:50.332+00	2025-08-28 11:49:50.26+00
variant_01K3PARCVX5AEA02GB06T6ZHAF	1000 / 2000 / 3000	\N	\N	\N	\N	t	t	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	prod_01K3PARC73MB6ZDP065N7GGT1P	2025-08-27 17:56:05.119+00	2025-08-28 11:49:55.055+00	2025-08-28 11:49:55.019+00
variant_01K3PBK40YV24M0CS590Z5BHHR	variant 4	444	\N	\N	\N	f	t	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	prod_01K3PARC73MB6ZDP065N7GGT1P	2025-08-27 18:10:40.801+00	2025-08-28 11:49:55.055+00	2025-08-28 11:49:55.019+00
variant_01K3R7V8304P78G3GJ234P2E35	Default variant	WAW2-PUP-01	\N	\N	\N	f	t	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	prod_01K3R7V7GWZSGEEYH9BEV3JB94	2025-08-28 11:43:41.666+00	2025-09-02 13:11:14.188+00	2025-09-02 13:11:14.1+00
variant_01K3PQRR0YFXSX84JEQ60ZQQX0	1000 / Europe	WAW2-1000-EU	\N	\N	\N	f	t	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	prod_01K3PQRQSJWEKBNQS5TX66BY82	2025-08-27 21:43:28.052+00	2025-09-02 13:23:00.818+00	2025-09-02 13:23:00.761+00
variant_01K3PQRR113SDAYKEJFC5WJHH0	5000 / Europe	WAW2-5000-EU	\N	\N	\N	f	t	\N	\N	\N	\N	\N	\N	\N	\N	\N	1	prod_01K3PQRQSJWEKBNQS5TX66BY82	2025-08-27 21:43:28.052+00	2025-09-02 13:23:00.818+00	2025-09-02 13:23:00.761+00
variant_01K3PQRR19JH3MTDF27B9CS2M1	1000 / US	WAW2-1000-US	\N	\N	\N	f	t	\N	\N	\N	\N	\N	\N	\N	\N	\N	2	prod_01K3PQRQSJWEKBNQS5TX66BY82	2025-08-27 21:43:28.052+00	2025-09-02 13:23:00.818+00	2025-09-02 13:23:00.761+00
variant_01K3PQRR1J2FTV9G89551RJK9J	5000 / US	WAW2-5000-US	\N	\N	\N	f	t	\N	\N	\N	\N	\N	\N	\N	\N	\N	3	prod_01K3PQRQSJWEKBNQS5TX66BY82	2025-08-27 21:43:28.053+00	2025-09-02 13:23:00.819+00	2025-09-02 13:23:00.761+00
variant_01K45B65VR9CGFJDG6ZZKMJEPS	PC / EU / Alliance	\N	\N	\N	\N	f	t	\N	\N	\N	\N	\N	\N	\N	\N	\N	4	prod_01K45B60NB35W28N7FDKDVPCQW	2025-09-02 13:52:13.255+00	2025-09-02 13:52:13.255+00	\N
variant_01K45B65VTP7S0BTZF0V2VMR1P	Xbox / EU / Alliance	\N	\N	\N	\N	f	t	\N	\N	\N	\N	\N	\N	\N	\N	\N	5	prod_01K45B60NB35W28N7FDKDVPCQW	2025-09-02 13:52:13.256+00	2025-09-02 13:52:13.256+00	\N
variant_01K45B65VVVR8T01N4027D7937	PS4 / EU / Alliance	\N	\N	\N	\N	f	t	\N	\N	\N	\N	\N	\N	\N	\N	\N	6	prod_01K45B60NB35W28N7FDKDVPCQW	2025-09-02 13:52:13.256+00	2025-09-02 13:52:13.256+00	\N
variant_01K45B65VXJKHRWG6X90QBQPHM	Mobile / EU / Alliance	\N	\N	\N	\N	f	t	\N	\N	\N	\N	\N	\N	\N	\N	\N	7	prod_01K45B60NB35W28N7FDKDVPCQW	2025-09-02 13:52:13.256+00	2025-09-02 13:52:13.256+00	\N
variant_01K45B65WC393D7G2N583HBK1W	PC / US / Horde	\N	\N	\N	\N	f	t	\N	\N	\N	\N	\N	\N	\N	\N	\N	8	prod_01K45B60NB35W28N7FDKDVPCQW	2025-09-02 13:52:13.256+00	2025-09-02 13:52:13.256+00	\N
variant_01K45B65WTZ5PGH6AS9MMZF9SM	PC / EU / Horde	\N	\N	\N	\N	f	t	\N	\N	\N	\N	\N	\N	\N	\N	\N	9	prod_01K45B60NB35W28N7FDKDVPCQW	2025-09-02 13:52:13.256+00	2025-09-02 13:52:13.256+00	\N
variant_01K45B65WVWSY0PNJBTR77XAEJ	Xbox / US / Horde	\N	\N	\N	\N	f	t	\N	\N	\N	\N	\N	\N	\N	\N	\N	10	prod_01K45B60NB35W28N7FDKDVPCQW	2025-09-02 13:52:13.257+00	2025-09-02 13:52:13.257+00	\N
variant_01K45B65WYMA2CKE6TXKHQ8MN3	Xbox / EU / Horde	\N	\N	\N	\N	f	t	\N	\N	\N	\N	\N	\N	\N	\N	\N	11	prod_01K45B60NB35W28N7FDKDVPCQW	2025-09-02 13:52:13.257+00	2025-09-02 13:52:13.257+00	\N
variant_01K45B65X99Y8XASH6M30CE474	PS4 / US / Horde	\N	\N	\N	\N	f	t	\N	\N	\N	\N	\N	\N	\N	\N	\N	12	prod_01K45B60NB35W28N7FDKDVPCQW	2025-09-02 13:52:13.257+00	2025-09-02 13:52:13.257+00	\N
variant_01K45B65XASQ1XPWMZB1ZVKJXF	PS4 / EU / Horde	\N	\N	\N	\N	f	t	\N	\N	\N	\N	\N	\N	\N	\N	\N	13	prod_01K45B60NB35W28N7FDKDVPCQW	2025-09-02 13:52:13.257+00	2025-09-02 13:52:13.257+00	\N
variant_01K45B65XC6RS4EN6BEKJC49EE	Mobile / US / Horde	\N	\N	\N	\N	f	t	\N	\N	\N	\N	\N	\N	\N	\N	\N	14	prod_01K45B60NB35W28N7FDKDVPCQW	2025-09-02 13:52:13.257+00	2025-09-02 13:52:13.257+00	\N
variant_01K45B65XDB0PB28C51TW9H9TZ	Mobile / EU / Horde	\N	\N	\N	\N	f	t	\N	\N	\N	\N	\N	\N	\N	\N	\N	15	prod_01K45B60NB35W28N7FDKDVPCQW	2025-09-02 13:52:13.257+00	2025-09-02 13:52:13.257+00	\N
variant_01K45CS00Q7XVJNZGGH70V7Y85	PC / EU / Horde	\N	\N	\N	\N	f	t	\N	\N	\N	\N	\N	\N	\N	\N	\N	3	prod_01K45CRZ06HREGXFAPGH07W3FX	2025-09-02 14:19:58.787+00	2025-09-02 14:19:58.787+00	\N
variant_01K45CS014PC79MDETYY29FATC	Xbox / EU / Horde	\N	\N	\N	\N	f	t	\N	\N	\N	\N	\N	\N	\N	\N	\N	4	prod_01K45CRZ06HREGXFAPGH07W3FX	2025-09-02 14:19:58.787+00	2025-09-02 14:19:58.787+00	\N
variant_01K45CS015JDY5KMZHZRZZFDDH	PS4 / EU / Horde	\N	\N	\N	\N	f	t	\N	\N	\N	\N	\N	\N	\N	\N	\N	5	prod_01K45CRZ06HREGXFAPGH07W3FX	2025-09-02 14:19:58.787+00	2025-09-02 14:19:58.787+00	\N
variant_01K45CS017BWTDTGAC64RW9FYZ	PC / US / Alliance	\N	\N	\N	\N	f	t	\N	\N	\N	\N	\N	\N	\N	\N	\N	6	prod_01K45CRZ06HREGXFAPGH07W3FX	2025-09-02 14:19:58.787+00	2025-09-02 14:19:58.787+00	\N
variant_01K45CS019BPFGXJDEFEVSZH4H	PC / EU / Alliance	\N	\N	\N	\N	f	t	\N	\N	\N	\N	\N	\N	\N	\N	\N	7	prod_01K45CRZ06HREGXFAPGH07W3FX	2025-09-02 14:19:58.787+00	2025-09-02 14:19:58.787+00	\N
variant_01K45CS01MSGCNTEN8AXZ1NJM9	Xbox / US / Alliance	\N	\N	\N	\N	f	t	\N	\N	\N	\N	\N	\N	\N	\N	\N	8	prod_01K45CRZ06HREGXFAPGH07W3FX	2025-09-02 14:19:58.787+00	2025-09-02 14:19:58.787+00	\N
variant_01K45CS01NRZ64AYT1CGM9GAS7	Xbox / EU / Alliance	\N	\N	\N	\N	f	t	\N	\N	\N	\N	\N	\N	\N	\N	\N	9	prod_01K45CRZ06HREGXFAPGH07W3FX	2025-09-02 14:19:58.788+00	2025-09-02 14:19:58.788+00	\N
variant_01K45CS01PCGK5WRD13QW60541	PS4 / US / Alliance	\N	\N	\N	\N	f	t	\N	\N	\N	\N	\N	\N	\N	\N	\N	10	prod_01K45CRZ06HREGXFAPGH07W3FX	2025-09-02 14:19:58.788+00	2025-09-02 14:19:58.788+00	\N
variant_01K45CS0DZB3GZ7Z8MP3X1S2WZ	PS4 / EU / Alliance	\N	\N	\N	\N	f	t	\N	\N	\N	\N	\N	\N	\N	\N	\N	11	prod_01K45CRZ06HREGXFAPGH07W3FX	2025-09-02 14:19:58.788+00	2025-09-02 14:19:58.788+00	\N
variant_01K45CS00NMEQWVM7JBEX2564R	PS4 / US / Horde	\N	\N	\N	\N	f	t	\N	\N	\N	\N	\N	\N	\N	\N	\N	2	prod_01K45CRZ06HREGXFAPGH07W3FX	2025-09-02 14:19:58.787+00	2025-09-02 14:19:58.787+00	\N
variant_01K45CS009W7R5YW43KJ5J7GN9	Xbox / US / Horde	\N	\N	\N	\N	f	t	\N	\N	\N	\N	\N	\N	\N	\N	\N	1	prod_01K45CRZ06HREGXFAPGH07W3FX	2025-09-02 14:19:58.787+00	2025-09-02 14:19:58.787+00	\N
variant_01K45CS007M4J2D9XAZTRHEQV1	PC / US / Horde	\N	\N	\N	\N	f	t	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	prod_01K45CRZ06HREGXFAPGH07W3FX	2025-09-02 14:19:58.786+00	2025-09-02 14:19:58.786+00	\N
variant_01K45B65SXYJNF4Q8CXWF43RSQ	PC / US / Alliance	\N	\N	\N	\N	f	t	\N	\N	\N	\N	\N	\N	\N	\N	{"NotVisible": {"sc_01K45M8PV28V92Q48QMENCQ4W6": true}, "OutOfStock": {"sc_01K45M8PV28V92Q48QMENCQ4W6": true}}	1	prod_01K45B60NB35W28N7FDKDVPCQW	2025-09-02 13:52:13.241+00	2025-09-02 23:40:49.846+00	\N
variant_01K45B65V79B1HA3NQPW476XCN	Xbox / US / Alliance	\N	\N	\N	\N	f	t	\N	\N	\N	\N	\N	\N	\N	\N	{"NotVisible": {"sc_01K45M8PV28V92Q48QMENCQ4W6": true}, "OutOfStock": {"sc_01K45M8PV28V92Q48QMENCQ4W6": true}}	2	prod_01K45B60NB35W28N7FDKDVPCQW	2025-09-02 13:52:13.242+00	2025-09-02 23:40:52.014+00	\N
variant_01K45B65VB488PKXTR0JG37T83	Mobile / US / Alliance	\N	\N	\N	\N	f	t	\N	\N	\N	\N	\N	\N	\N	\N	{"NotVisible": {"sc_01K45M8PV28V92Q48QMENCQ4W6": true}, "OutOfStock": {"sc_01K45M8PV28V92Q48QMENCQ4W6": true}}	4	prod_01K45B60NB35W28N7FDKDVPCQW	2025-09-02 13:52:13.244+00	2025-09-02 23:43:55.945+00	\N
variant_01K45B65V8QAYKX9MZP04S6R7T	PS4 / US / Alliance	\N	\N	\N	\N	f	t	\N	\N	\N	\N	\N	\N	\N	\N	{"NotVisible": {"sc_01K45M8PV28V92Q48QMENCQ4W6": true}, "OutOfStock": {"sc_01K45M8PV28V92Q48QMENCQ4W6": true}}	3	prod_01K45B60NB35W28N7FDKDVPCQW	2025-09-02 13:52:13.243+00	2025-09-02 23:43:53.787+00	\N
\.


--
-- Data for Name: product_variant_inventory_item; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.product_variant_inventory_item (variant_id, inventory_item_id, id, required_quantity, created_at, updated_at, deleted_at) FROM stdin;
variant_01K3JWY15VB7YZNTH758XFQCV2	iitem_01K3JWY17M7FRYA9TS0Z6Z71JB	pvitem_01K3JWY18Z2TQZVSNTNF4S8QS3	1	2025-08-26 09:56:46.494266+00	2025-08-26 11:01:24.451+00	2025-08-26 11:01:24.449+00
variant_01K3JWY15WD5DEN9VGJW5PSZ9D	iitem_01K3JWY17M5Z996JDQJNNRY7CZ	pvitem_01K3JWY1900Y8YVVNGJ465SX8X	1	2025-08-26 09:56:46.494266+00	2025-08-26 11:01:24.452+00	2025-08-26 11:01:24.449+00
variant_01K3JWY1G3NYWJ3H5EN83C26TP	iitem_01K3JWY1H4ER14N0HPKR8B5M9T	pvitem_01K3JWY1JCKV541XR5EQX5E803	1	2025-08-26 09:56:46.795552+00	2025-08-26 11:01:27.89+00	2025-08-26 11:01:27.889+00
variant_01K3JWY1G40HKZS59Y9PTC0C24	iitem_01K3JWY1H4D79ANQ58VYR59CJD	pvitem_01K3JWY1JCK681YJVC31Y5XTW2	1	2025-08-26 09:56:46.795552+00	2025-08-26 11:01:27.89+00	2025-08-26 11:01:27.889+00
variant_01K3K2M8H568MMXF81913W511D	iitem_01K3K2M8PV07JS1W5VA3N8M7JJ	pvitem_01K3K2M8X6YW19KD0D0088S0BQ	1	2025-08-26 11:36:18.085466+00	2025-08-27 07:57:29.716+00	2025-08-27 07:57:29.714+00
variant_01K3K0ZBJCQJMWVPBB2QTC1CXY	iitem_01K3K0ZBR2JVR8AHT4ER1VKK54	pvitem_01K3K0ZBYFJTD9AHJB4EY7BCCK	1	2025-08-26 11:07:24.477857+00	2025-08-28 11:49:46.012+00	2025-08-28 11:49:46.011+00
variant_01K3K4XFNBQ31FZT2HXP2NFMS1	iitem_01K3K0ZBR2JVR8AHT4ER1VKK54	pvitem_01K3K4XFZRS4FWQ0AB9Y11W20C	3000	2025-08-26 12:16:17.392953+00	2025-08-28 11:49:50.273+00	2025-08-28 11:49:50.273+00
variant_01K3K4XFNBQ31FZT2HXP2NFMS1	iitem_01K3K2M8PV07JS1W5VA3N8M7JJ	pvitem_01K3K4XFZT9VQWP3JQM5TZ07XE	2000	2025-08-26 12:16:17.392953+00	2025-08-28 11:49:50.274+00	2025-08-28 11:49:50.273+00
variant_01K3PARCVX5AEA02GB06T6ZHAF	iitem_01K3K0ZBR2JVR8AHT4ER1VKK54	pvitem_01K3PAWEC13KVM69J6ZKCS593C	6000	2025-08-27 17:58:17.724385+00	2025-08-28 11:49:54.983+00	2025-08-28 11:49:54.983+00
variant_01K3PARCVX5AEA02GB06T6ZHAF	iitem_01K3K2M8PV07JS1W5VA3N8M7JJ	pvitem_01K3PAWEC2G86ZY3724F4ST12Q	7000	2025-08-27 17:58:17.724385+00	2025-08-28 11:49:54.983+00	2025-08-28 11:49:54.983+00
variant_01K3PARCVX5AEA02GB06T6ZHAF	iitem_01K3PARD1KBVTGMYDP2XNKRC9S	pvitem_01K3PAWECPTC66DAGGXC4Z00KR	2000	2025-08-27 17:56:05.452466+00	2025-08-28 11:49:54.983+00	2025-08-28 11:49:54.983+00
variant_01K3PBK40YV24M0CS590Z5BHHR	iitem_01K3PBK44RQN7F3TNKXY98PPEA	pvitem_01K3PBK48KSC3KNNX3T6XCY52V	1	2025-08-27 18:10:41.042069+00	2025-08-28 11:49:54.984+00	2025-08-28 11:49:54.983+00
variant_01K3R7V8304P78G3GJ234P2E35	iitem_01K3R7V8880T3CWY6KBKNJ33Q4	pvitem_01K3R7V8DZW93PD85X6MZJBV3G	1	2025-08-28 11:43:42.005517+00	2025-09-02 13:11:14.028+00	2025-09-02 13:11:14.025+00
variant_01K3PQRR0YFXSX84JEQ60ZQQX0	iitem_01K3PQRR8VB6V7D40C70ACWA1S	pvitem_01K3PQRRF8G10JPTYMH7Y4GB1X	1	2025-08-27 21:43:28.485641+00	2025-09-02 13:22:18.961+00	2025-09-02 13:22:18.96+00
variant_01K3PQRR113SDAYKEJFC5WJHH0	iitem_01K3PQRR8WFBYY8ZMWBXG6XXKZ	pvitem_01K3PQRRFQ0BENMBQFW661EXEA	1	2025-08-27 21:43:28.485641+00	2025-09-02 13:22:22.328+00	2025-09-02 13:22:22.327+00
variant_01K3PQRR19JH3MTDF27B9CS2M1	iitem_01K3PQRR8YPD4CJ14MQ3XZB6YK	pvitem_01K3PQRRFSDY0SS02CVMS2K4GR	1	2025-08-27 21:43:28.485641+00	2025-09-02 13:22:25.352+00	2025-09-02 13:22:25.351+00
variant_01K3PQRR1J2FTV9G89551RJK9J	iitem_01K3PQRR8ZKCSEQRFB0FHFDWER	pvitem_01K3PQRRFTGX425YEM7BA1GR25	1	2025-08-27 21:43:28.485641+00	2025-09-02 13:22:28.527+00	2025-09-02 13:22:28.527+00
variant_01K45B65SXYJNF4Q8CXWF43RSQ	iitem_01K45B66R0X5T9T5VTVEQR80JB	pvitem_01K45B674XP3HV5M10B6JJEQ8S	1	2025-09-02 13:52:14.49269+00	2025-09-02 13:52:14.49269+00	\N
variant_01K45B65V79B1HA3NQPW476XCN	iitem_01K45B66R1B49RA9GERGRXF4M0	pvitem_01K45B674YKKYB0Z6KVVNWP1E2	1	2025-09-02 13:52:14.49269+00	2025-09-02 13:52:14.49269+00	\N
variant_01K45B65V8QAYKX9MZP04S6R7T	iitem_01K45B66R2E7P6KJX63TZW9ZYW	pvitem_01K45B674Z51T2NQWS7BC9NJBN	1	2025-09-02 13:52:14.49269+00	2025-09-02 13:52:14.49269+00	\N
variant_01K45B65VB488PKXTR0JG37T83	iitem_01K45B66R291P662XB811VS1Z3	pvitem_01K45B674ZDTFRDMP2FRF79B8H	1	2025-09-02 13:52:14.49269+00	2025-09-02 13:52:14.49269+00	\N
variant_01K45B65VR9CGFJDG6ZZKMJEPS	iitem_01K45B66R3DE6464Q9VWWJQJS4	pvitem_01K45B67507ZMKYRMGESQHQMFY	1	2025-09-02 13:52:14.49269+00	2025-09-02 13:52:14.49269+00	\N
variant_01K45B65VTP7S0BTZF0V2VMR1P	iitem_01K45B66R4GH851P6FYHN4J6SW	pvitem_01K45B6750X4J1YFTT1S43X7VR	1	2025-09-02 13:52:14.49269+00	2025-09-02 13:52:14.49269+00	\N
variant_01K45B65VVVR8T01N4027D7937	iitem_01K45B66R4JPT4KWDXR2ZK63X7	pvitem_01K45B6750ME287HYGB4BCA75W	1	2025-09-02 13:52:14.49269+00	2025-09-02 13:52:14.49269+00	\N
variant_01K45B65VXJKHRWG6X90QBQPHM	iitem_01K45B66R541114GRXHV6GP8GW	pvitem_01K45B6751MJ9R37P8AKG895DQ	1	2025-09-02 13:52:14.49269+00	2025-09-02 13:52:14.49269+00	\N
variant_01K45B65WC393D7G2N583HBK1W	iitem_01K45B66R531MV2P9E8J32HN2A	pvitem_01K45B6751C260XXT24J5SE0CF	1	2025-09-02 13:52:14.49269+00	2025-09-02 13:52:14.49269+00	\N
variant_01K45B65WTZ5PGH6AS9MMZF9SM	iitem_01K45B66RF6BDTXGHF3XDNJS42	pvitem_01K45B6752ZYBBACSQ47FQ1QMJ	1	2025-09-02 13:52:14.49269+00	2025-09-02 13:52:14.49269+00	\N
variant_01K45B65WVWSY0PNJBTR77XAEJ	iitem_01K45B66RG1Z1986031FFHY2CF	pvitem_01K45B6752PHB1EPGR25YV8NCM	1	2025-09-02 13:52:14.49269+00	2025-09-02 13:52:14.49269+00	\N
variant_01K45B65WYMA2CKE6TXKHQ8MN3	iitem_01K45B66RHRPX70SZ1QR883HFT	pvitem_01K45B6752AQBKG5GR825RH6YA	1	2025-09-02 13:52:14.49269+00	2025-09-02 13:52:14.49269+00	\N
variant_01K45B65X99Y8XASH6M30CE474	iitem_01K45B66RHZMSP9D1YT91QDD1P	pvitem_01K45B6753WDJQ588W9DJRNQX4	1	2025-09-02 13:52:14.49269+00	2025-09-02 13:52:14.49269+00	\N
variant_01K45B65XASQ1XPWMZB1ZVKJXF	iitem_01K45B66RJ1CHH8GNE7B34Z775	pvitem_01K45B6753RX0D4RK071ZGWSGQ	1	2025-09-02 13:52:14.49269+00	2025-09-02 13:52:14.49269+00	\N
variant_01K45B65XC6RS4EN6BEKJC49EE	iitem_01K45B66RJFC3KDTYKMETBGAA1	pvitem_01K45B6753CMRAAW6FQGAWC0DV	1	2025-09-02 13:52:14.49269+00	2025-09-02 13:52:14.49269+00	\N
variant_01K45B65XDB0PB28C51TW9H9TZ	iitem_01K45B66RJF7C5VH00G77QT211	pvitem_01K45B675449RAKZW1T05N34XE	1	2025-09-02 13:52:14.49269+00	2025-09-02 13:52:14.49269+00	\N
variant_01K45CS00Q7XVJNZGGH70V7Y85	iitem_01K45CS2M5M849WF65KRMBETVA	pvitem_01K45CS2XF38XQT550PFBB5C8K	1	2025-09-02 14:20:01.325621+00	2025-09-02 14:20:01.325621+00	\N
variant_01K45CS014PC79MDETYY29FATC	iitem_01K45CS2M5HQ90CPD5ZKVCXJKG	pvitem_01K45CS2XG0HJK9D4WA64N3JRJ	1	2025-09-02 14:20:01.325621+00	2025-09-02 14:20:01.325621+00	\N
variant_01K45CS015JDY5KMZHZRZZFDDH	iitem_01K45CS2M67BX82RAFHRY0P47B	pvitem_01K45CS2XH4MZT7VJH7HFMY3SC	1	2025-09-02 14:20:01.325621+00	2025-09-02 14:20:01.325621+00	\N
variant_01K45CS017BWTDTGAC64RW9FYZ	iitem_01K45CS2M62358QYF16HXWXPSX	pvitem_01K45CS2XJE0CD579M2T98FSXX	1	2025-09-02 14:20:01.325621+00	2025-09-02 14:20:01.325621+00	\N
variant_01K45CS019BPFGXJDEFEVSZH4H	iitem_01K45CS2M7KRYNTJENECDC9MTQ	pvitem_01K45CS2XY8FNQMF9NFDBE7RDK	1	2025-09-02 14:20:01.325621+00	2025-09-02 14:20:01.325621+00	\N
variant_01K45CS01MSGCNTEN8AXZ1NJM9	iitem_01K45CS2MJV47015KWSASN02E7	pvitem_01K45CS2XZ1W7HWWDEPV25HG5F	1	2025-09-02 14:20:01.325621+00	2025-09-02 14:20:01.325621+00	\N
variant_01K45CS01NRZ64AYT1CGM9GAS7	iitem_01K45CS2MK5QQSK8AFSDH15KMM	pvitem_01K45CS2XZ8TNFP8MD5JJADMKD	1	2025-09-02 14:20:01.325621+00	2025-09-02 14:20:01.325621+00	\N
variant_01K45CS01PCGK5WRD13QW60541	iitem_01K45CS2MMR9WVXD5KG5GD35JJ	pvitem_01K45CS2Y06436ZMGH0D6YF8HT	1	2025-09-02 14:20:01.325621+00	2025-09-02 14:20:01.325621+00	\N
variant_01K45CS0DZB3GZ7Z8MP3X1S2WZ	iitem_01K45CS2MMNW518SVMFA53WK27	pvitem_01K45CS2Y12ER8KJ60SE97RW1R	1	2025-09-02 14:20:01.325621+00	2025-09-02 14:20:01.325621+00	\N
\.


--
-- Data for Name: product_variant_option; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.product_variant_option (variant_id, option_value_id) FROM stdin;
variant_01K3JWY15VB7YZNTH758XFQCV2	optval_01K3JWY121VFQ4MCKCXM0C3X9C
variant_01K3JWY15WD5DEN9VGJW5PSZ9D	optval_01K3JWY12199Z30246VM7JHBK4
variant_01K3JWY1G3NYWJ3H5EN83C26TP	optval_01K3JWY1DZWVSCSQ5TEM77W1SD
variant_01K3JWY1G40HKZS59Y9PTC0C24	optval_01K3JWY1DZAPT856YF7Z955J3B
variant_01K3K0ZBJCQJMWVPBB2QTC1CXY	optval_01K3K0ZAYP6QEQ24FHHGBMNAZ1
variant_01K3K0ZBJCQJMWVPBB2QTC1CXY	optval_01K3K0ZAYRJAH48VSC4BY5420G
variant_01K3K2M8H568MMXF81913W511D	optval_01K3K2M81VXGDPNJMZK3Z9YWT5
variant_01K3K4XFNBQ31FZT2HXP2NFMS1	optval_01K3K4XF1EKVTWAEG8Q3HWQ9FE
variant_01K3K4XFNBQ31FZT2HXP2NFMS1	optval_01K3K4XF1MJ88YPXGM9JV66ARJ
variant_01K3PARCVX5AEA02GB06T6ZHAF	optval_01K3PARC7GW5NMQQPP0PAMPSC7
variant_01K3PARCVX5AEA02GB06T6ZHAF	optval_01K3PARC7J3TEH3V9KFCZSRQGG
variant_01K3PARCVX5AEA02GB06T6ZHAF	optval_01K3PARC7K581YJP601ST8E6V5
variant_01K3PBK40YV24M0CS590Z5BHHR	optval_01K3PARC7GW5NMQQPP0PAMPSC7
variant_01K3PBK40YV24M0CS590Z5BHHR	optval_01K3PARC7J3TEH3V9KFCZSRQGG
variant_01K3PBK40YV24M0CS590Z5BHHR	optval_01K3PARC7K581YJP601ST8E6V5
variant_01K3PBK40YV24M0CS590Z5BHHR	optval_01K3PBHQPAPA8JTWHW6P1P21JF
variant_01K3PN3Q5AXE1CZ0Z2YJC4STXN	optval_01K3PN3PNS4V3PSX0KZ2C50R5G
variant_01K3PNWPSG9SYR65THR17WJ27G	optval_01K3PNWPDQ4SKH8A68YE3CT4AS
variant_01K3PQRR0YFXSX84JEQ60ZQQX0	optval_01K3PQRQSMBGX1VS4KX7QVJNKE
variant_01K3PQRR0YFXSX84JEQ60ZQQX0	optval_01K3PQRQSQEQH0W01075SY9T7W
variant_01K3PQRR113SDAYKEJFC5WJHH0	optval_01K3PQRQSP93NZP2TYP8Q835HV
variant_01K3PQRR113SDAYKEJFC5WJHH0	optval_01K3PQRQSQEQH0W01075SY9T7W
variant_01K3PQRR19JH3MTDF27B9CS2M1	optval_01K3PQRQSMBGX1VS4KX7QVJNKE
variant_01K3PQRR19JH3MTDF27B9CS2M1	optval_01K3PQRQSR8JN66AM9M5BHXQ08
variant_01K3PQRR1J2FTV9G89551RJK9J	optval_01K3PQRQSP93NZP2TYP8Q835HV
variant_01K3PQRR1J2FTV9G89551RJK9J	optval_01K3PQRQSR8JN66AM9M5BHXQ08
variant_01K3R7V8304P78G3GJ234P2E35	optval_01K3R7V7H4G64XFT33G4BHQ276
variant_01K45B65SXYJNF4Q8CXWF43RSQ	optval_01K45B60NS9FYF92QD78Y3YF12
variant_01K45B65SXYJNF4Q8CXWF43RSQ	optval_01K45B60P44A04CK968REPN8CG
variant_01K45B65SXYJNF4Q8CXWF43RSQ	optval_01K45B60P91NHAEJEDYMXZ9RAK
variant_01K45B65V79B1HA3NQPW476XCN	optval_01K45B60NYF3WCYD43CNKQKF8A
variant_01K45B65V79B1HA3NQPW476XCN	optval_01K45B60P44A04CK968REPN8CG
variant_01K45B65V79B1HA3NQPW476XCN	optval_01K45B60P91NHAEJEDYMXZ9RAK
variant_01K45B65V8QAYKX9MZP04S6R7T	optval_01K45B60P2NW1GYH2C4SPA764C
variant_01K45B65V8QAYKX9MZP04S6R7T	optval_01K45B60P44A04CK968REPN8CG
variant_01K45B65V8QAYKX9MZP04S6R7T	optval_01K45B60P91NHAEJEDYMXZ9RAK
variant_01K45B65VB488PKXTR0JG37T83	optval_01K45B60P383E08CS2J7CWKDFE
variant_01K45B65VB488PKXTR0JG37T83	optval_01K45B60P44A04CK968REPN8CG
variant_01K45B65VB488PKXTR0JG37T83	optval_01K45B60P91NHAEJEDYMXZ9RAK
variant_01K45B65VR9CGFJDG6ZZKMJEPS	optval_01K45B60NS9FYF92QD78Y3YF12
variant_01K45B65VR9CGFJDG6ZZKMJEPS	optval_01K45B60P55H8738YQ3DSZFYSW
variant_01K45B65VR9CGFJDG6ZZKMJEPS	optval_01K45B60P91NHAEJEDYMXZ9RAK
variant_01K45B65VTP7S0BTZF0V2VMR1P	optval_01K45B60NYF3WCYD43CNKQKF8A
variant_01K45B65VTP7S0BTZF0V2VMR1P	optval_01K45B60P55H8738YQ3DSZFYSW
variant_01K45B65VTP7S0BTZF0V2VMR1P	optval_01K45B60P91NHAEJEDYMXZ9RAK
variant_01K45B65VVVR8T01N4027D7937	optval_01K45B60P2NW1GYH2C4SPA764C
variant_01K45B65VVVR8T01N4027D7937	optval_01K45B60P55H8738YQ3DSZFYSW
variant_01K45B65VVVR8T01N4027D7937	optval_01K45B60P91NHAEJEDYMXZ9RAK
variant_01K45B65VXJKHRWG6X90QBQPHM	optval_01K45B60P383E08CS2J7CWKDFE
variant_01K45B65VXJKHRWG6X90QBQPHM	optval_01K45B60P55H8738YQ3DSZFYSW
variant_01K45B65VXJKHRWG6X90QBQPHM	optval_01K45B60P91NHAEJEDYMXZ9RAK
variant_01K45B65WC393D7G2N583HBK1W	optval_01K45B60NS9FYF92QD78Y3YF12
variant_01K45B65WC393D7G2N583HBK1W	optval_01K45B60P44A04CK968REPN8CG
variant_01K45B65WC393D7G2N583HBK1W	optval_01K45B60PB8TSYT3X85C4JHKBZ
variant_01K45B65WTZ5PGH6AS9MMZF9SM	optval_01K45B60NS9FYF92QD78Y3YF12
variant_01K45B65WTZ5PGH6AS9MMZF9SM	optval_01K45B60P55H8738YQ3DSZFYSW
variant_01K45B65WTZ5PGH6AS9MMZF9SM	optval_01K45B60PB8TSYT3X85C4JHKBZ
variant_01K45B65WVWSY0PNJBTR77XAEJ	optval_01K45B60NYF3WCYD43CNKQKF8A
variant_01K45B65WVWSY0PNJBTR77XAEJ	optval_01K45B60P44A04CK968REPN8CG
variant_01K45B65WVWSY0PNJBTR77XAEJ	optval_01K45B60PB8TSYT3X85C4JHKBZ
variant_01K45B65WYMA2CKE6TXKHQ8MN3	optval_01K45B60NYF3WCYD43CNKQKF8A
variant_01K45B65WYMA2CKE6TXKHQ8MN3	optval_01K45B60P55H8738YQ3DSZFYSW
variant_01K45B65WYMA2CKE6TXKHQ8MN3	optval_01K45B60PB8TSYT3X85C4JHKBZ
variant_01K45B65X99Y8XASH6M30CE474	optval_01K45B60P2NW1GYH2C4SPA764C
variant_01K45B65X99Y8XASH6M30CE474	optval_01K45B60P44A04CK968REPN8CG
variant_01K45B65X99Y8XASH6M30CE474	optval_01K45B60PB8TSYT3X85C4JHKBZ
variant_01K45B65XASQ1XPWMZB1ZVKJXF	optval_01K45B60P2NW1GYH2C4SPA764C
variant_01K45B65XASQ1XPWMZB1ZVKJXF	optval_01K45B60P55H8738YQ3DSZFYSW
variant_01K45B65XASQ1XPWMZB1ZVKJXF	optval_01K45B60PB8TSYT3X85C4JHKBZ
variant_01K45B65XC6RS4EN6BEKJC49EE	optval_01K45B60P383E08CS2J7CWKDFE
variant_01K45B65XC6RS4EN6BEKJC49EE	optval_01K45B60P44A04CK968REPN8CG
variant_01K45B65XC6RS4EN6BEKJC49EE	optval_01K45B60PB8TSYT3X85C4JHKBZ
variant_01K45B65XDB0PB28C51TW9H9TZ	optval_01K45B60P383E08CS2J7CWKDFE
variant_01K45B65XDB0PB28C51TW9H9TZ	optval_01K45B60P55H8738YQ3DSZFYSW
variant_01K45B65XDB0PB28C51TW9H9TZ	optval_01K45B60PB8TSYT3X85C4JHKBZ
variant_01K45CS007M4J2D9XAZTRHEQV1	optval_01K45CRZ07XFV670TB51R447WA
variant_01K45CS007M4J2D9XAZTRHEQV1	optval_01K45CRZ08XCHCTT3WJTGQDDMJ
variant_01K45CS007M4J2D9XAZTRHEQV1	optval_01K45CRZ092F9SRHZHJMR0RG20
variant_01K45CS009W7R5YW43KJ5J7GN9	optval_01K45CRZ07RDJDE6J1N1M88T1V
variant_01K45CS009W7R5YW43KJ5J7GN9	optval_01K45CRZ08XCHCTT3WJTGQDDMJ
variant_01K45CS009W7R5YW43KJ5J7GN9	optval_01K45CRZ092F9SRHZHJMR0RG20
variant_01K45CS00NMEQWVM7JBEX2564R	optval_01K45CRZ07VYZTX6KTAREJXPTR
variant_01K45CS00NMEQWVM7JBEX2564R	optval_01K45CRZ08XCHCTT3WJTGQDDMJ
variant_01K45CS00NMEQWVM7JBEX2564R	optval_01K45CRZ092F9SRHZHJMR0RG20
variant_01K45CS00Q7XVJNZGGH70V7Y85	optval_01K45CRZ07XFV670TB51R447WA
variant_01K45CS00Q7XVJNZGGH70V7Y85	optval_01K45CRZ080BSEK2W5Z0XCPSE8
variant_01K45CS00Q7XVJNZGGH70V7Y85	optval_01K45CRZ092F9SRHZHJMR0RG20
variant_01K45CS014PC79MDETYY29FATC	optval_01K45CRZ07RDJDE6J1N1M88T1V
variant_01K45CS014PC79MDETYY29FATC	optval_01K45CRZ080BSEK2W5Z0XCPSE8
variant_01K45CS014PC79MDETYY29FATC	optval_01K45CRZ092F9SRHZHJMR0RG20
variant_01K45CS015JDY5KMZHZRZZFDDH	optval_01K45CRZ07VYZTX6KTAREJXPTR
variant_01K45CS015JDY5KMZHZRZZFDDH	optval_01K45CRZ080BSEK2W5Z0XCPSE8
variant_01K45CS015JDY5KMZHZRZZFDDH	optval_01K45CRZ092F9SRHZHJMR0RG20
variant_01K45CS017BWTDTGAC64RW9FYZ	optval_01K45CRZ07XFV670TB51R447WA
variant_01K45CS017BWTDTGAC64RW9FYZ	optval_01K45CRZ08XCHCTT3WJTGQDDMJ
variant_01K45CS017BWTDTGAC64RW9FYZ	optval_01K45CRZ095QWVWZAM6PN6G8Z8
variant_01K45CS019BPFGXJDEFEVSZH4H	optval_01K45CRZ07XFV670TB51R447WA
variant_01K45CS019BPFGXJDEFEVSZH4H	optval_01K45CRZ080BSEK2W5Z0XCPSE8
variant_01K45CS019BPFGXJDEFEVSZH4H	optval_01K45CRZ095QWVWZAM6PN6G8Z8
variant_01K45CS01MSGCNTEN8AXZ1NJM9	optval_01K45CRZ07RDJDE6J1N1M88T1V
variant_01K45CS01MSGCNTEN8AXZ1NJM9	optval_01K45CRZ08XCHCTT3WJTGQDDMJ
variant_01K45CS01MSGCNTEN8AXZ1NJM9	optval_01K45CRZ095QWVWZAM6PN6G8Z8
variant_01K45CS01NRZ64AYT1CGM9GAS7	optval_01K45CRZ07RDJDE6J1N1M88T1V
variant_01K45CS01NRZ64AYT1CGM9GAS7	optval_01K45CRZ080BSEK2W5Z0XCPSE8
variant_01K45CS01NRZ64AYT1CGM9GAS7	optval_01K45CRZ095QWVWZAM6PN6G8Z8
variant_01K45CS01PCGK5WRD13QW60541	optval_01K45CRZ07VYZTX6KTAREJXPTR
variant_01K45CS01PCGK5WRD13QW60541	optval_01K45CRZ08XCHCTT3WJTGQDDMJ
variant_01K45CS01PCGK5WRD13QW60541	optval_01K45CRZ095QWVWZAM6PN6G8Z8
variant_01K45CS0DZB3GZ7Z8MP3X1S2WZ	optval_01K45CRZ07VYZTX6KTAREJXPTR
variant_01K45CS0DZB3GZ7Z8MP3X1S2WZ	optval_01K45CRZ080BSEK2W5Z0XCPSE8
variant_01K45CS0DZB3GZ7Z8MP3X1S2WZ	optval_01K45CRZ095QWVWZAM6PN6G8Z8
\.


--
-- Data for Name: product_variant_price_set; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.product_variant_price_set (variant_id, price_set_id, id, created_at, updated_at, deleted_at) FROM stdin;
variant_01K3JWY15VB7YZNTH758XFQCV2	pset_01K3JWY19RBZQ4VWS5EJHF3HFY	pvps_01K3JWY1BYSPH6QEYTF4F0T79S	2025-08-26 09:56:46.58983+00	2025-08-26 11:01:24.539+00	2025-08-26 11:01:24.534+00
variant_01K3JWY15WD5DEN9VGJW5PSZ9D	pset_01K3JWY19TSP1ZN4XVDPK6NCQ0	pvps_01K3JWY1C0M9CK6XAQ9KG3K6SC	2025-08-26 09:56:46.58983+00	2025-08-26 11:01:24.539+00	2025-08-26 11:01:24.534+00
variant_01K3JWY1G3NYWJ3H5EN83C26TP	pset_01K3JWY1JX9CC74DPY72A064J3	pvps_01K3JWY1M3FV0CVMR876TZ6722	2025-08-26 09:56:46.85147+00	2025-08-26 11:01:27.945+00	2025-08-26 11:01:27.944+00
variant_01K3JWY1G40HKZS59Y9PTC0C24	pset_01K3JWY1JX09EF5Q61P3QSE9M8	pvps_01K3JWY1M4RER7QHYGGQNE0WW5	2025-08-26 09:56:46.85147+00	2025-08-26 11:01:27.946+00	2025-08-26 11:01:27.944+00
variant_01K3K2M8H568MMXF81913W511D	pset_01K3K2M904F49HY1SRR96YY59Y	pvps_01K3K2M984EKVX2TYNDBK3GXEK	2025-08-26 11:36:18.434604+00	2025-08-27 07:57:29.739+00	2025-08-27 07:57:29.738+00
variant_01K3PN3Q5AXE1CZ0Z2YJC4STXN	pset_01K3PN3QEWZNQ6XWZM8GQY9GB9	pvps_01K3PN3QQC8FSX05X9R00M69E6	2025-08-27 20:57:02.442832+00	2025-08-27 21:00:54.271+00	2025-08-27 21:00:54.27+00
variant_01K3PNWPSG9SYR65THR17WJ27G	pset_01K3PNWQ6AXGCM9EC0BYC63NQW	pvps_01K3PNWQG07M9CJ6GQ3AV0V208	2025-08-27 21:10:41.403789+00	2025-08-27 21:18:28.39+00	2025-08-27 21:18:28.384+00
variant_01K3K0ZBJCQJMWVPBB2QTC1CXY	pset_01K3K0ZC0DQXQ1XQ893F8Q38P3	pvps_01K3K0ZC5T3HB7DVTQRE712YVR	2025-08-26 11:07:24.729362+00	2025-08-28 11:49:46.016+00	2025-08-28 11:49:46.015+00
variant_01K3K4XFNBQ31FZT2HXP2NFMS1	pset_01K3K4XG4FC8T619W49S5QYB1C	pvps_01K3K4XGDFN2C8SX209P01D9B2	2025-08-26 12:16:17.837781+00	2025-08-28 11:49:50.279+00	2025-08-28 11:49:50.278+00
variant_01K3PARCVX5AEA02GB06T6ZHAF	pset_01K3PARD8XWWDS99YREW9HMC8A	pvps_01K3PARDFEH807MKYSB249S0SY	2025-08-27 17:56:05.736005+00	2025-08-28 11:49:55.024+00	2025-08-28 11:49:55.023+00
variant_01K3PBK40YV24M0CS590Z5BHHR	pset_01K3PBK4AND5GJG7H6K42XWDW1	pvps_01K3PBK4K3HENMCF3P6YFXMRB4	2025-08-27 18:10:41.370195+00	2025-08-28 11:49:55.024+00	2025-08-28 11:49:55.023+00
variant_01K3R7V8304P78G3GJ234P2E35	pset_01K3R7V8HE6H2ZAMWHJSSDKSCK	pvps_01K3R7V8SEDE7WCKFV461GG2BT	2025-08-28 11:43:42.373287+00	2025-09-02 13:11:14.116+00	2025-09-02 13:11:14.114+00
variant_01K3PQRR0YFXSX84JEQ60ZQQX0	pset_01K3PQRRKBMVR3ZTWB4CFFGSGS	pvps_01K3PQRRWE4SGRB8TCDQ73TMXT	2025-08-27 21:43:28.907422+00	2025-09-02 13:23:00.796+00	2025-09-02 13:23:00.795+00
variant_01K3PQRR113SDAYKEJFC5WJHH0	pset_01K3PQRRKC8GH4CNXE7MKQY5QD	pvps_01K3PQRRWGFQHJZ4MRY7HXBQVV	2025-08-27 21:43:28.907422+00	2025-09-02 13:23:00.796+00	2025-09-02 13:23:00.795+00
variant_01K3PQRR19JH3MTDF27B9CS2M1	pset_01K3PQRRKGYA44HR0ANSCFYNJM	pvps_01K3PQRRWGJ94GSJVNJ03ZMR0F	2025-08-27 21:43:28.907422+00	2025-09-02 13:23:00.796+00	2025-09-02 13:23:00.795+00
variant_01K3PQRR1J2FTV9G89551RJK9J	pset_01K3PQRRKPNJTMYD8RYQ0X874E	pvps_01K3PQRRWJT1W5YBP5V6YPT2Z2	2025-08-27 21:43:28.907422+00	2025-09-02 13:23:00.796+00	2025-09-02 13:23:00.795+00
variant_01K45B65SXYJNF4Q8CXWF43RSQ	pset_01K45B67AXWBER1W2GV6NSG6GY	pvps_01K45B68Q5CNE5J40PWYHQRAKG	2025-09-02 13:52:16.096582+00	2025-09-02 13:52:16.096582+00	\N
variant_01K45B65V79B1HA3NQPW476XCN	pset_01K45B67B9X2KW8N9EQX1Q77GG	pvps_01K45B68QP26YAGH31MXJ9ZNM2	2025-09-02 13:52:16.096582+00	2025-09-02 13:52:16.096582+00	\N
variant_01K45B65V8QAYKX9MZP04S6R7T	pset_01K45B67BAVZKYQSBB6B0WRKQJ	pvps_01K45B68RCTC86PTYX7VP8V2BZ	2025-09-02 13:52:16.096582+00	2025-09-02 13:52:16.096582+00	\N
variant_01K45B65VB488PKXTR0JG37T83	pset_01K45B67BB8WHCJJS8YJ3E3XTX	pvps_01K45B68RD8YNH7HMZM1EY52WF	2025-09-02 13:52:16.096582+00	2025-09-02 13:52:16.096582+00	\N
variant_01K45B65VR9CGFJDG6ZZKMJEPS	pset_01K45B67BCVX6TKQ695QMWTNA9	pvps_01K45B68REQEF296W2TWA0F9BC	2025-09-02 13:52:16.096582+00	2025-09-02 13:52:16.096582+00	\N
variant_01K45B65VTP7S0BTZF0V2VMR1P	pset_01K45B67BDHQT5WHMBVH8NCM34	pvps_01K45B68RMFRFR3PFWD0GQZK8B	2025-09-02 13:52:16.096582+00	2025-09-02 13:52:16.096582+00	\N
variant_01K45B65VVVR8T01N4027D7937	pset_01K45B67BEP1RQ76NBTB575AQH	pvps_01K45B68RNPDXWSSTKX7CW1P00	2025-09-02 13:52:16.096582+00	2025-09-02 13:52:16.096582+00	\N
variant_01K45B65VXJKHRWG6X90QBQPHM	pset_01K45B67BXZ9ANH5J4N52DCVM1	pvps_01K45B68RSEH3QV9K45KK0WCM7	2025-09-02 13:52:16.096582+00	2025-09-02 13:52:16.096582+00	\N
variant_01K45B65WC393D7G2N583HBK1W	pset_01K45B67CBT41E5DZYPT0BK7G3	pvps_01K45B68RT6JZSE0PTKJ2QX56X	2025-09-02 13:52:16.096582+00	2025-09-02 13:52:16.096582+00	\N
variant_01K45B65WTZ5PGH6AS9MMZF9SM	pset_01K45B67CSSN7ZR3KAE4KAJSSM	pvps_01K45B68RT0D85EPBM7BNX3NZD	2025-09-02 13:52:16.096582+00	2025-09-02 13:52:16.096582+00	\N
variant_01K45B65WVWSY0PNJBTR77XAEJ	pset_01K45B67CXZBESSM9Z7TY0Q0CT	pvps_01K45B68RVENDBXKB56ZN76F1J	2025-09-02 13:52:16.096582+00	2025-09-02 13:52:16.096582+00	\N
variant_01K45B65WYMA2CKE6TXKHQ8MN3	pset_01K45B67DC116NN95HQ4NQ383C	pvps_01K45B68RVCQ201HSTGYV8JTPJ	2025-09-02 13:52:16.096582+00	2025-09-02 13:52:16.096582+00	\N
variant_01K45B65X99Y8XASH6M30CE474	pset_01K45B67DT941J49HDHZ4JECFZ	pvps_01K45B68RW973VGW673DTCV0DK	2025-09-02 13:52:16.096582+00	2025-09-02 13:52:16.096582+00	\N
variant_01K45B65XASQ1XPWMZB1ZVKJXF	pset_01K45B67DXXGW9W86XGP4AJYMG	pvps_01K45B68RWFM2HG1AANJ8MQJ7P	2025-09-02 13:52:16.096582+00	2025-09-02 13:52:16.096582+00	\N
variant_01K45B65XC6RS4EN6BEKJC49EE	pset_01K45B67MYJHXG4ZHVPWFBV397	pvps_01K45B68RWD58V3NV7NC713DKW	2025-09-02 13:52:16.096582+00	2025-09-02 13:52:16.096582+00	\N
variant_01K45B65XDB0PB28C51TW9H9TZ	pset_01K45B67N1CHSW426TXXT9YFTJ	pvps_01K45B68RWBMCTE7YVA7MWRGNK	2025-09-02 13:52:16.096582+00	2025-09-02 13:52:16.096582+00	\N
variant_01K45CS007M4J2D9XAZTRHEQV1	pset_01K45CS549C08M0698220E15PW	pvps_01K45CS5S1BHCQ6ZP9D7WDJHGV	2025-09-02 14:20:04.255923+00	2025-09-02 14:20:04.255923+00	\N
variant_01K45CS009W7R5YW43KJ5J7GN9	pset_01K45CS54ADCRWF18VG1JCSM8S	pvps_01K45CS5S2B40KFZ17TAF4C2A7	2025-09-02 14:20:04.255923+00	2025-09-02 14:20:04.255923+00	\N
variant_01K45CS00NMEQWVM7JBEX2564R	pset_01K45CS54BM1AA651RFQ80TZNQ	pvps_01K45CS5S31KWG34XNYVRK43FC	2025-09-02 14:20:04.255923+00	2025-09-02 14:20:04.255923+00	\N
variant_01K45CS00Q7XVJNZGGH70V7Y85	pset_01K45CS54BKK8BAQATBG354AGZ	pvps_01K45CS5S43AXDY69HQCQYDS2B	2025-09-02 14:20:04.255923+00	2025-09-02 14:20:04.255923+00	\N
variant_01K45CS014PC79MDETYY29FATC	pset_01K45CS54C31QPP1G77VSX8MQ4	pvps_01K45CS5S5V473HBKS7HBVB8K7	2025-09-02 14:20:04.255923+00	2025-09-02 14:20:04.255923+00	\N
variant_01K45CS015JDY5KMZHZRZZFDDH	pset_01K45CS54CVJJQDXJCARPTMRBD	pvps_01K45CS5S5ZJWMCXB3YTDN0H5S	2025-09-02 14:20:04.255923+00	2025-09-02 14:20:04.255923+00	\N
variant_01K45CS017BWTDTGAC64RW9FYZ	pset_01K45CS54RRQ40A52GFXD8N8TC	pvps_01K45CS5S63Y07N2DYSTTJZJ5C	2025-09-02 14:20:04.255923+00	2025-09-02 14:20:04.255923+00	\N
variant_01K45CS019BPFGXJDEFEVSZH4H	pset_01K45CS54SFZJ273JHHJ00CB11	pvps_01K45CS5SG2GVEQPKPGC596394	2025-09-02 14:20:04.255923+00	2025-09-02 14:20:04.255923+00	\N
variant_01K45CS01MSGCNTEN8AXZ1NJM9	pset_01K45CS54SB43AQ3ZKW1BRJ8VF	pvps_01K45CS5SHF1173KR4GTG17KNE	2025-09-02 14:20:04.255923+00	2025-09-02 14:20:04.255923+00	\N
variant_01K45CS01NRZ64AYT1CGM9GAS7	pset_01K45CS54T8YD3GCK7YSQHNMYV	pvps_01K45CS5SJ3HW1GDJD2TF1KZNX	2025-09-02 14:20:04.255923+00	2025-09-02 14:20:04.255923+00	\N
variant_01K45CS01PCGK5WRD13QW60541	pset_01K45CS54T811YCKBBM2VQ3YNJ	pvps_01K45CS5SKJ5CCBG8Z4TXEECM6	2025-09-02 14:20:04.255923+00	2025-09-02 14:20:04.255923+00	\N
variant_01K45CS0DZB3GZ7Z8MP3X1S2WZ	pset_01K45CS54V8WFCWAR349H406P4	pvps_01K45CS5SM2PEFXPXWTCSY6ACA	2025-09-02 14:20:04.255923+00	2025-09-02 14:20:04.255923+00	\N
\.


--
-- Data for Name: promotion; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.promotion (id, code, campaign_id, is_automatic, type, created_at, updated_at, deleted_at, status) FROM stdin;
\.


--
-- Data for Name: promotion_application_method; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.promotion_application_method (id, value, raw_value, max_quantity, apply_to_quantity, buy_rules_min_quantity, type, target_type, allocation, promotion_id, created_at, updated_at, deleted_at, currency_code) FROM stdin;
\.


--
-- Data for Name: promotion_campaign; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.promotion_campaign (id, name, description, campaign_identifier, starts_at, ends_at, created_at, updated_at, deleted_at) FROM stdin;
\.


--
-- Data for Name: promotion_campaign_budget; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.promotion_campaign_budget (id, type, campaign_id, "limit", raw_limit, used, raw_used, created_at, updated_at, deleted_at, currency_code) FROM stdin;
\.


--
-- Data for Name: promotion_promotion_rule; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.promotion_promotion_rule (promotion_id, promotion_rule_id) FROM stdin;
\.


--
-- Data for Name: promotion_rule; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.promotion_rule (id, description, attribute, operator, created_at, updated_at, deleted_at) FROM stdin;
\.


--
-- Data for Name: promotion_rule_value; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.promotion_rule_value (id, promotion_rule_id, value, created_at, updated_at, deleted_at) FROM stdin;
\.


--
-- Data for Name: provider_identity; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.provider_identity (id, entity_id, provider, auth_identity_id, user_metadata, provider_metadata, created_at, updated_at, deleted_at) FROM stdin;
01K3JX0JYNR8DC3MJ8Z788WH75	admin@test.com	emailpass	authid_01K3JX0JYQD9KAARR4C8ZD1EH1	\N	{"password": "c2NyeXB0AA8AAAAIAAAAAXTvuSU4GFYs5d+JTLspniZpgTh1h5eOu3eQfX+eDg4bCi0r7cLUeY6KTslrQsGa/6zZZ43chD/P+CDFPL4Rgg1wCYxhYNsymy4+Z5cesZt3"}	2025-08-26 09:58:10.136+00	2025-08-26 09:58:10.136+00	\N
01K3K1GANVSCKS57JSJGWYCJBN	yuliia.for.sms@gmail.com	emailpass	authid_01K3K1GANX6YZYHSDY8G7M8Y7K	\N	{"password": "c2NyeXB0AA8AAAAIAAAAAcxHVI97tZUTgkHbtAKGBaADnV0n8hklLJRVPDASZv2ykWiuIVYasw74yvCCHSV9I5h8QREi8ZAfH5CTJAjOCz8nKUmc0du19rsuXEdwANN0"}	2025-08-26 11:16:40.257+00	2025-08-26 11:16:40.257+00	\N
01K4651G188RTZHK8D256ERAVD	influencer@test.com	emailpass	authid_01K4651G197588CAA6ZDSW69F8	\N	{"password": "c2NyeXB0AA8AAAAIAAAAAQqJgwYu4ZCsQuJ7OtyRhHg1c5Mqxz7zQhZstkrdvlQdIuhsv1Qbjqy8jzaT0PhPo+MfJppFMokOPgY/5AfhvDuR+Rp0j3zpqqKFL1X4G2an"}	2025-09-02 21:24:02.729+00	2025-09-02 21:24:02.729+00	\N
01K469QS4G0KARYVFEBS8VJW23	test@gmail.com	emailpass	authid_01K469QS4MV8VNZVFG5N89724A	{"role": "company_admin"}	{"password": "c2NyeXB0AA8AAAAIAAAAAVwiRXl2fxatmDC0VxxvTEZe4NQmrkhpflpCoRo7NwPop3C9g5OG9JM/jEZ78l9dJ88I1atO4RbjeJ7miq0I3Xw6HZ0infwm9bAjmHVyps02"}	2025-09-02 22:46:07.256+00	2025-09-02 22:46:18.531+00	\N
\.


--
-- Data for Name: publishable_api_key_sales_channel; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.publishable_api_key_sales_channel (publishable_key_id, sales_channel_id, id, created_at, updated_at, deleted_at) FROM stdin;
apk_01K3K12XZRJG271F8V6G0TRJVN	sc_01K3JXK91A0709VH2529PCXFX4	pksc_01K3K139T6JMSYBNZP7HJ55C1Z	2025-08-26 11:09:33.380226+00	2025-08-28 11:54:24.653+00	2025-08-28 11:54:24.651+00
apk_01K3PSFCFAWYPA1SED823104PP	sc_01K3PMX8F7CAP5WVWEZY85A67W	pksc_01K3PSFS9KGHV3CVDNX8YZHHGT	2025-08-27 22:13:31.567364+00	2025-09-02 13:11:50.681+00	2025-09-02 13:11:50.644+00
apk_01K459EFHFXM7RQ0F83VPQT9W6	sc_01K42JH4NCD30BP6PJGM6D69FZ	pksc_01K459EX7GWTW2J4NTJDVK8W4A	2025-09-02 13:22:02.094405+00	2025-09-02 13:22:02.094405+00	\N
apk_01K468JQVT09H6JZ0GJSK90JPZ	sc_01K45M8PV28V92Q48QMENCQ4W6	pksc_01K468TDPJCZ71KZ5240WPCN3H	2025-09-02 22:30:05.26429+00	2025-09-02 22:30:05.26429+00	\N
\.


--
-- Data for Name: quote; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.quote (id, status, customer_id, draft_order_id, order_change_id, cart_id, created_at, updated_at, deleted_at) FROM stdin;
quo_01K3K6WDZ4WEWMQMVGFWA1YK5K	pending_merchant	cus_01K3K1GAWRWQ0NDF1ZBVQTHZ74	order_01K3K6WDFGF32SZ8GZX1D9XKTX	ordch_01K3K6WDX725SHSWETPY35J1S0	cart_01K3K6VRYM9NG51211HZN74054	2025-08-26 12:50:39.717+00	2025-08-26 12:50:39.717+00	\N
\.


--
-- Data for Name: refund; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.refund (id, amount, raw_amount, payment_id, created_at, updated_at, deleted_at, created_by, metadata, refund_reason_id, note) FROM stdin;
\.


--
-- Data for Name: refund_reason; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.refund_reason (id, label, description, metadata, created_at, updated_at, deleted_at) FROM stdin;
\.


--
-- Data for Name: region; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.region (id, name, currency_code, metadata, created_at, updated_at, deleted_at, automatic_taxes) FROM stdin;
reg_01K3JWY0S7EC5DDJXGKN197Y1Z	Arabic	usdt	\N	2025-08-26 09:56:46.044+00	2025-08-26 10:10:21.132+00	2025-08-26 10:10:21.129+00	t
reg_01K3JWY0VXJ6T41GYJF2TVFC82	USA	usdt	\N	2025-08-26 09:56:46.093+00	2025-08-26 10:10:39.195+00	2025-08-26 10:10:39.195+00	t
reg_01K3JWY0X49WXCTSNBFKHA02CG	Europe	usdt	\N	2025-08-26 09:56:46.133+00	2025-08-26 10:10:49.763+00	2025-08-26 10:10:49.762+00	t
reg_01K3JXSPXQ140W60TNGMTN6JJF	USA	eur	\N	2025-08-26 10:11:53.765+00	2025-08-26 10:43:16.512+00	2025-08-26 10:43:16.511+00	t
reg_01K3JZWG37V3F73P9FS34RHM1S	Europe	eur	\N	2025-08-26 10:48:21.904+00	2025-08-26 10:48:21.904+00	\N	t
reg_01K3PSBQ648NC2JHPKNC9NZ9Q8	US	usd	\N	2025-08-27 22:11:18.413+00	2025-08-27 22:11:18.413+00	\N	t
\.


--
-- Data for Name: region_country; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.region_country (iso_2, iso_3, num_code, name, display_name, region_id, metadata, created_at, updated_at, deleted_at) FROM stdin;
at	aut	040	AUSTRIA	Austria	reg_01K3JZWG37V3F73P9FS34RHM1S	\N	2025-08-26 09:56:10.026+00	2025-08-26 10:48:21.906+00	\N
be	bel	056	BELGIUM	Belgium	reg_01K3JZWG37V3F73P9FS34RHM1S	\N	2025-08-26 09:56:10.034+00	2025-08-26 10:48:21.913+00	\N
hr	hrv	191	CROATIA	Croatia	reg_01K3JZWG37V3F73P9FS34RHM1S	\N	2025-08-26 09:56:10.036+00	2025-08-26 10:48:21.915+00	\N
cz	cze	203	CZECH REPUBLIC	Czech Republic	reg_01K3JZWG37V3F73P9FS34RHM1S	\N	2025-08-26 09:56:10.036+00	2025-08-26 10:48:21.914+00	\N
dk	dnk	208	DENMARK	Denmark	reg_01K3JZWG37V3F73P9FS34RHM1S	\N	2025-08-26 09:56:10.036+00	2025-08-26 10:48:21.914+00	\N
ee	est	233	ESTONIA	Estonia	reg_01K3JZWG37V3F73P9FS34RHM1S	\N	2025-08-26 09:56:10.037+00	2025-08-26 10:48:21.914+00	\N
fi	fin	246	FINLAND	Finland	reg_01K3JZWG37V3F73P9FS34RHM1S	\N	2025-08-26 09:56:10.037+00	2025-08-26 10:48:21.915+00	\N
hu	hun	348	HUNGARY	Hungary	reg_01K3JZWG37V3F73P9FS34RHM1S	\N	2025-08-26 09:56:10.038+00	2025-08-26 10:48:21.915+00	\N
it	ita	380	ITALY	Italy	reg_01K3JZWG37V3F73P9FS34RHM1S	\N	2025-08-26 09:56:10.038+00	2025-08-26 10:48:21.915+00	\N
lv	lva	428	LATVIA	Latvia	reg_01K3JZWG37V3F73P9FS34RHM1S	\N	2025-08-26 09:56:10.039+00	2025-08-26 10:48:21.915+00	\N
md	mda	498	MOLDOVA, REPUBLIC OF	Moldova, Republic of	reg_01K3JZWG37V3F73P9FS34RHM1S	\N	2025-08-26 09:56:10.04+00	2025-08-26 10:48:21.915+00	\N
nl	nld	528	NETHERLANDS	Netherlands	reg_01K3JZWG37V3F73P9FS34RHM1S	\N	2025-08-26 09:56:10.04+00	2025-08-26 10:48:21.915+00	\N
pl	pol	616	POLAND	Poland	reg_01K3JZWG37V3F73P9FS34RHM1S	\N	2025-08-26 09:56:10.041+00	2025-08-26 10:48:21.915+00	\N
ro	rom	642	ROMANIA	Romania	reg_01K3JZWG37V3F73P9FS34RHM1S	\N	2025-08-26 09:56:10.041+00	2025-08-26 10:48:21.915+00	\N
rs	srb	688	SERBIA	Serbia	reg_01K3JZWG37V3F73P9FS34RHM1S	\N	2025-08-26 09:56:10.042+00	2025-08-26 10:48:21.916+00	\N
sk	svk	703	SLOVAKIA	Slovakia	reg_01K3JZWG37V3F73P9FS34RHM1S	\N	2025-08-26 09:56:10.042+00	2025-08-26 10:48:21.916+00	\N
si	svn	705	SLOVENIA	Slovenia	reg_01K3JZWG37V3F73P9FS34RHM1S	\N	2025-08-26 09:56:10.042+00	2025-08-26 10:48:21.916+00	\N
es	esp	724	SPAIN	Spain	reg_01K3JZWG37V3F73P9FS34RHM1S	\N	2025-08-26 09:56:10.042+00	2025-08-26 10:48:21.914+00	\N
se	swe	752	SWEDEN	Sweden	reg_01K3JZWG37V3F73P9FS34RHM1S	\N	2025-08-26 09:56:10.043+00	2025-08-26 10:48:21.916+00	\N
ch	che	756	SWITZERLAND	Switzerland	reg_01K3JZWG37V3F73P9FS34RHM1S	\N	2025-08-26 09:56:10.043+00	2025-08-26 10:48:21.914+00	\N
af	afg	004	AFGHANISTAN	Afghanistan	reg_01K3JXSPXQ140W60TNGMTN6JJF	\N	2025-08-26 09:56:10.014+00	2025-08-26 10:11:53.767+00	\N
al	alb	008	ALBANIA	Albania	reg_01K3JXSPXQ140W60TNGMTN6JJF	\N	2025-08-26 09:56:10.019+00	2025-08-26 10:11:53.767+00	\N
dz	dza	012	ALGERIA	Algeria	reg_01K3JXSPXQ140W60TNGMTN6JJF	\N	2025-08-26 09:56:10.019+00	2025-08-26 10:11:53.799+00	\N
as	asm	016	AMERICAN SAMOA	American Samoa	reg_01K3JXSPXQ140W60TNGMTN6JJF	\N	2025-08-26 09:56:10.019+00	2025-08-26 10:11:53.768+00	\N
ad	and	020	ANDORRA	Andorra	reg_01K3JXSPXQ140W60TNGMTN6JJF	\N	2025-08-26 09:56:10.019+00	2025-08-26 10:11:53.766+00	\N
ao	ago	024	ANGOLA	Angola	reg_01K3JXSPXQ140W60TNGMTN6JJF	\N	2025-08-26 09:56:10.019+00	2025-08-26 10:11:53.767+00	\N
ai	aia	660	ANGUILLA	Anguilla	reg_01K3JXSPXQ140W60TNGMTN6JJF	\N	2025-08-26 09:56:10.02+00	2025-08-26 10:11:53.767+00	\N
aq	ata	010	ANTARCTICA	Antarctica	reg_01K3JXSPXQ140W60TNGMTN6JJF	\N	2025-08-26 09:56:10.021+00	2025-08-26 10:11:53.768+00	\N
ag	atg	028	ANTIGUA AND BARBUDA	Antigua and Barbuda	reg_01K3JXSPXQ140W60TNGMTN6JJF	\N	2025-08-26 09:56:10.021+00	2025-08-26 10:11:53.767+00	\N
ru	rus	643	RUSSIAN FEDERATION	Russian Federation	reg_01K3JXSPXQ140W60TNGMTN6JJF	\N	2025-08-26 09:56:10.041+00	2025-08-26 10:11:53.859+00	\N
rw	rwa	646	RWANDA	Rwanda	reg_01K3JXSPXQ140W60TNGMTN6JJF	\N	2025-08-26 09:56:10.041+00	2025-08-26 10:11:53.871+00	\N
bl	blm	652	SAINT BARTHÉLEMY	Saint Barthélemy	reg_01K3JXSPXQ140W60TNGMTN6JJF	\N	2025-08-26 09:56:10.041+00	2025-08-26 10:11:53.796+00	\N
ar	arg	032	ARGENTINA	Argentina	reg_01K3JXSPXQ140W60TNGMTN6JJF	\N	2025-08-26 09:56:10.022+00	2025-08-26 10:11:53.768+00	\N
am	arm	051	ARMENIA	Armenia	reg_01K3JXSPXQ140W60TNGMTN6JJF	\N	2025-08-26 09:56:10.023+00	2025-08-26 10:11:53.767+00	\N
aw	abw	533	ARUBA	Aruba	reg_01K3JXSPXQ140W60TNGMTN6JJF	\N	2025-08-26 09:56:10.025+00	2025-08-26 10:11:53.779+00	\N
au	aus	036	AUSTRALIA	Australia	reg_01K3JXSPXQ140W60TNGMTN6JJF	\N	2025-08-26 09:56:10.025+00	2025-08-26 10:11:53.778+00	\N
az	aze	031	AZERBAIJAN	Azerbaijan	reg_01K3JXSPXQ140W60TNGMTN6JJF	\N	2025-08-26 09:56:10.026+00	2025-08-26 10:11:53.779+00	\N
bs	bhs	044	BAHAMAS	Bahamas	reg_01K3JXSPXQ140W60TNGMTN6JJF	\N	2025-08-26 09:56:10.026+00	2025-08-26 10:11:53.796+00	\N
bh	bhr	048	BAHRAIN	Bahrain	reg_01K3JXSPXQ140W60TNGMTN6JJF	\N	2025-08-26 09:56:10.026+00	2025-08-26 10:11:53.795+00	\N
bd	bgd	050	BANGLADESH	Bangladesh	reg_01K3JXSPXQ140W60TNGMTN6JJF	\N	2025-08-26 09:56:10.026+00	2025-08-26 10:11:53.783+00	\N
bb	brb	052	BARBADOS	Barbados	reg_01K3JXSPXQ140W60TNGMTN6JJF	\N	2025-08-26 09:56:10.027+00	2025-08-26 10:11:53.782+00	\N
by	blr	112	BELARUS	Belarus	reg_01K3JXSPXQ140W60TNGMTN6JJF	\N	2025-08-26 09:56:10.027+00	2025-08-26 10:11:53.797+00	\N
bz	blz	084	BELIZE	Belize	reg_01K3JXSPXQ140W60TNGMTN6JJF	\N	2025-08-26 09:56:10.034+00	2025-08-26 10:11:53.797+00	\N
bj	ben	204	BENIN	Benin	reg_01K3JXSPXQ140W60TNGMTN6JJF	\N	2025-08-26 09:56:10.034+00	2025-08-26 10:11:53.796+00	\N
bm	bmu	060	BERMUDA	Bermuda	reg_01K3JXSPXQ140W60TNGMTN6JJF	\N	2025-08-26 09:56:10.034+00	2025-08-26 10:11:53.796+00	\N
bt	btn	064	BHUTAN	Bhutan	reg_01K3JXSPXQ140W60TNGMTN6JJF	\N	2025-08-26 09:56:10.034+00	2025-08-26 10:11:53.796+00	\N
bo	bol	068	BOLIVIA	Bolivia	reg_01K3JXSPXQ140W60TNGMTN6JJF	\N	2025-08-26 09:56:10.034+00	2025-08-26 10:11:53.796+00	\N
bq	bes	535	BONAIRE, SINT EUSTATIUS AND SABA	Bonaire, Sint Eustatius and Saba	reg_01K3JXSPXQ140W60TNGMTN6JJF	\N	2025-08-26 09:56:10.034+00	2025-08-26 10:11:53.796+00	\N
ba	bih	070	BOSNIA AND HERZEGOVINA	Bosnia and Herzegovina	reg_01K3JXSPXQ140W60TNGMTN6JJF	\N	2025-08-26 09:56:10.034+00	2025-08-26 10:11:53.781+00	\N
bw	bwa	072	BOTSWANA	Botswana	reg_01K3JXSPXQ140W60TNGMTN6JJF	\N	2025-08-26 09:56:10.034+00	2025-08-26 10:11:53.797+00	\N
bv	bvd	074	BOUVET ISLAND	Bouvet Island	reg_01K3JXSPXQ140W60TNGMTN6JJF	\N	2025-08-26 09:56:10.034+00	2025-08-26 10:11:53.796+00	\N
br	bra	076	BRAZIL	Brazil	reg_01K3JXSPXQ140W60TNGMTN6JJF	\N	2025-08-26 09:56:10.035+00	2025-08-26 10:11:53.796+00	\N
io	iot	086	BRITISH INDIAN OCEAN TERRITORY	British Indian Ocean Territory	reg_01K3JXSPXQ140W60TNGMTN6JJF	\N	2025-08-26 09:56:10.035+00	2025-08-26 10:11:53.813+00	\N
bn	brn	096	BRUNEI DARUSSALAM	Brunei Darussalam	reg_01K3JXSPXQ140W60TNGMTN6JJF	\N	2025-08-26 09:56:10.035+00	2025-08-26 10:11:53.796+00	\N
bg	bgr	100	BULGARIA	Bulgaria	reg_01K3JXSPXQ140W60TNGMTN6JJF	\N	2025-08-26 09:56:10.035+00	2025-08-26 10:11:53.795+00	\N
bf	bfa	854	BURKINA FASO	Burkina Faso	reg_01K3JXSPXQ140W60TNGMTN6JJF	\N	2025-08-26 09:56:10.035+00	2025-08-26 10:11:53.795+00	\N
bi	bdi	108	BURUNDI	Burundi	reg_01K3JXSPXQ140W60TNGMTN6JJF	\N	2025-08-26 09:56:10.035+00	2025-08-26 10:11:53.795+00	\N
kh	khm	116	CAMBODIA	Cambodia	reg_01K3JXSPXQ140W60TNGMTN6JJF	\N	2025-08-26 09:56:10.035+00	2025-08-26 10:11:53.814+00	\N
cm	cmr	120	CAMEROON	Cameroon	reg_01K3JXSPXQ140W60TNGMTN6JJF	\N	2025-08-26 09:56:10.035+00	2025-08-26 10:11:53.797+00	\N
ca	can	124	CANADA	Canada	reg_01K3JXSPXQ140W60TNGMTN6JJF	\N	2025-08-26 09:56:10.035+00	2025-08-26 10:11:53.797+00	\N
cv	cpv	132	CAPE VERDE	Cape Verde	reg_01K3JXSPXQ140W60TNGMTN6JJF	\N	2025-08-26 09:56:10.035+00	2025-08-26 10:11:53.798+00	\N
ky	cym	136	CAYMAN ISLANDS	Cayman Islands	reg_01K3JXSPXQ140W60TNGMTN6JJF	\N	2025-08-26 09:56:10.035+00	2025-08-26 10:11:53.815+00	\N
cf	caf	140	CENTRAL AFRICAN REPUBLIC	Central African Republic	reg_01K3JXSPXQ140W60TNGMTN6JJF	\N	2025-08-26 09:56:10.035+00	2025-08-26 10:11:53.797+00	\N
td	tcd	148	CHAD	Chad	reg_01K3JXSPXQ140W60TNGMTN6JJF	\N	2025-08-26 09:56:10.035+00	2025-08-26 10:11:53.875+00	\N
cl	chl	152	CHILE	Chile	reg_01K3JXSPXQ140W60TNGMTN6JJF	\N	2025-08-26 09:56:10.035+00	2025-08-26 10:11:53.797+00	\N
cn	chn	156	CHINA	China	reg_01K3JXSPXQ140W60TNGMTN6JJF	\N	2025-08-26 09:56:10.035+00	2025-08-26 10:11:53.797+00	\N
cx	cxr	162	CHRISTMAS ISLAND	Christmas Island	reg_01K3JXSPXQ140W60TNGMTN6JJF	\N	2025-08-26 09:56:10.035+00	2025-08-26 10:11:53.798+00	\N
cc	cck	166	COCOS (KEELING) ISLANDS	Cocos (Keeling) Islands	reg_01K3JXSPXQ140W60TNGMTN6JJF	\N	2025-08-26 09:56:10.035+00	2025-08-26 10:11:53.797+00	\N
co	col	170	COLOMBIA	Colombia	reg_01K3JXSPXQ140W60TNGMTN6JJF	\N	2025-08-26 09:56:10.035+00	2025-08-26 10:11:53.798+00	\N
km	com	174	COMOROS	Comoros	reg_01K3JXSPXQ140W60TNGMTN6JJF	\N	2025-08-26 09:56:10.036+00	2025-08-26 10:11:53.814+00	\N
cg	cog	178	CONGO	Congo	reg_01K3JXSPXQ140W60TNGMTN6JJF	\N	2025-08-26 09:56:10.036+00	2025-08-26 10:11:53.797+00	\N
cd	cod	180	CONGO, THE DEMOCRATIC REPUBLIC OF THE	Congo, the Democratic Republic of the	reg_01K3JXSPXQ140W60TNGMTN6JJF	\N	2025-08-26 09:56:10.036+00	2025-08-26 10:11:53.797+00	\N
ck	cok	184	COOK ISLANDS	Cook Islands	reg_01K3JXSPXQ140W60TNGMTN6JJF	\N	2025-08-26 09:56:10.036+00	2025-08-26 10:11:53.797+00	\N
cr	cri	188	COSTA RICA	Costa Rica	reg_01K3JXSPXQ140W60TNGMTN6JJF	\N	2025-08-26 09:56:10.036+00	2025-08-26 10:11:53.798+00	\N
ci	civ	384	COTE D'IVOIRE	Cote D'Ivoire	reg_01K3JXSPXQ140W60TNGMTN6JJF	\N	2025-08-26 09:56:10.036+00	2025-08-26 10:11:53.797+00	\N
cu	cub	192	CUBA	Cuba	reg_01K3JXSPXQ140W60TNGMTN6JJF	\N	2025-08-26 09:56:10.036+00	2025-08-26 10:11:53.798+00	\N
cw	cuw	531	CURAÇAO	Curaçao	reg_01K3JXSPXQ140W60TNGMTN6JJF	\N	2025-08-26 09:56:10.036+00	2025-08-26 10:11:53.798+00	\N
cy	cyp	196	CYPRUS	Cyprus	reg_01K3JXSPXQ140W60TNGMTN6JJF	\N	2025-08-26 09:56:10.036+00	2025-08-26 10:11:53.798+00	\N
dj	dji	262	DJIBOUTI	Djibouti	reg_01K3JXSPXQ140W60TNGMTN6JJF	\N	2025-08-26 09:56:10.036+00	2025-08-26 10:11:53.798+00	\N
dm	dma	212	DOMINICA	Dominica	reg_01K3JXSPXQ140W60TNGMTN6JJF	\N	2025-08-26 09:56:10.036+00	2025-08-26 10:11:53.798+00	\N
do	dom	214	DOMINICAN REPUBLIC	Dominican Republic	reg_01K3JXSPXQ140W60TNGMTN6JJF	\N	2025-08-26 09:56:10.036+00	2025-08-26 10:11:53.799+00	\N
ec	ecu	218	ECUADOR	Ecuador	reg_01K3JXSPXQ140W60TNGMTN6JJF	\N	2025-08-26 09:56:10.036+00	2025-08-26 10:11:53.799+00	\N
eg	egy	818	EGYPT	Egypt	reg_01K3JXSPXQ140W60TNGMTN6JJF	\N	2025-08-26 09:56:10.036+00	2025-08-26 10:11:53.799+00	\N
sv	slv	222	EL SALVADOR	El Salvador	reg_01K3JXSPXQ140W60TNGMTN6JJF	\N	2025-08-26 09:56:10.036+00	2025-08-26 10:11:53.874+00	\N
gq	gnq	226	EQUATORIAL GUINEA	Equatorial Guinea	reg_01K3JXSPXQ140W60TNGMTN6JJF	\N	2025-08-26 09:56:10.036+00	2025-08-26 10:11:53.812+00	\N
er	eri	232	ERITREA	Eritrea	reg_01K3JXSPXQ140W60TNGMTN6JJF	\N	2025-08-26 09:56:10.036+00	2025-08-26 10:11:53.799+00	\N
et	eth	231	ETHIOPIA	Ethiopia	reg_01K3JXSPXQ140W60TNGMTN6JJF	\N	2025-08-26 09:56:10.037+00	2025-08-26 10:11:53.799+00	\N
fk	flk	238	FALKLAND ISLANDS (MALVINAS)	Falkland Islands (Malvinas)	reg_01K3JXSPXQ140W60TNGMTN6JJF	\N	2025-08-26 09:56:10.037+00	2025-08-26 10:11:53.8+00	\N
fo	fro	234	FAROE ISLANDS	Faroe Islands	reg_01K3JXSPXQ140W60TNGMTN6JJF	\N	2025-08-26 09:56:10.037+00	2025-08-26 10:11:53.8+00	\N
fj	fji	242	FIJI	Fiji	reg_01K3JXSPXQ140W60TNGMTN6JJF	\N	2025-08-26 09:56:10.037+00	2025-08-26 10:11:53.799+00	\N
gf	guf	254	FRENCH GUIANA	French Guiana	reg_01K3JXSPXQ140W60TNGMTN6JJF	\N	2025-08-26 09:56:10.037+00	2025-08-26 10:11:53.811+00	\N
pf	pyf	258	FRENCH POLYNESIA	French Polynesia	reg_01K3JXSPXQ140W60TNGMTN6JJF	\N	2025-08-26 09:56:10.037+00	2025-08-26 10:11:53.857+00	\N
tf	atf	260	FRENCH SOUTHERN TERRITORIES	French Southern Territories	reg_01K3JXSPXQ140W60TNGMTN6JJF	\N	2025-08-26 09:56:10.037+00	2025-08-26 10:11:53.875+00	\N
ga	gab	266	GABON	Gabon	reg_01K3JXSPXQ140W60TNGMTN6JJF	\N	2025-08-26 09:56:10.037+00	2025-08-26 10:11:53.8+00	\N
gm	gmb	270	GAMBIA	Gambia	reg_01K3JXSPXQ140W60TNGMTN6JJF	\N	2025-08-26 09:56:10.037+00	2025-08-26 10:11:53.812+00	\N
ge	geo	268	GEORGIA	Georgia	reg_01K3JXSPXQ140W60TNGMTN6JJF	\N	2025-08-26 09:56:10.037+00	2025-08-26 10:11:53.811+00	\N
gh	gha	288	GHANA	Ghana	reg_01K3JXSPXQ140W60TNGMTN6JJF	\N	2025-08-26 09:56:10.037+00	2025-08-26 10:11:53.811+00	\N
gi	gib	292	GIBRALTAR	Gibraltar	reg_01K3JXSPXQ140W60TNGMTN6JJF	\N	2025-08-26 09:56:10.037+00	2025-08-26 10:11:53.812+00	\N
gr	grc	300	GREECE	Greece	reg_01K3JXSPXQ140W60TNGMTN6JJF	\N	2025-08-26 09:56:10.037+00	2025-08-26 10:11:53.812+00	\N
gl	grl	304	GREENLAND	Greenland	reg_01K3JXSPXQ140W60TNGMTN6JJF	\N	2025-08-26 09:56:10.037+00	2025-08-26 10:11:53.812+00	\N
gd	grd	308	GRENADA	Grenada	reg_01K3JXSPXQ140W60TNGMTN6JJF	\N	2025-08-26 09:56:10.037+00	2025-08-26 10:11:53.811+00	\N
gp	glp	312	GUADELOUPE	Guadeloupe	reg_01K3JXSPXQ140W60TNGMTN6JJF	\N	2025-08-26 09:56:10.037+00	2025-08-26 10:11:53.812+00	\N
gu	gum	316	GUAM	Guam	reg_01K3JXSPXQ140W60TNGMTN6JJF	\N	2025-08-26 09:56:10.037+00	2025-08-26 10:11:53.812+00	\N
gt	gtm	320	GUATEMALA	Guatemala	reg_01K3JXSPXQ140W60TNGMTN6JJF	\N	2025-08-26 09:56:10.037+00	2025-08-26 10:11:53.812+00	\N
gg	ggy	831	GUERNSEY	Guernsey	reg_01K3JXSPXQ140W60TNGMTN6JJF	\N	2025-08-26 09:56:10.037+00	2025-08-26 10:11:53.811+00	\N
gn	gin	324	GUINEA	Guinea	reg_01K3JXSPXQ140W60TNGMTN6JJF	\N	2025-08-26 09:56:10.037+00	2025-08-26 10:11:53.812+00	\N
gw	gnb	624	GUINEA-BISSAU	Guinea-Bissau	reg_01K3JXSPXQ140W60TNGMTN6JJF	\N	2025-08-26 09:56:10.038+00	2025-08-26 10:11:53.812+00	\N
gy	guy	328	GUYANA	Guyana	reg_01K3JXSPXQ140W60TNGMTN6JJF	\N	2025-08-26 09:56:10.038+00	2025-08-26 10:11:53.812+00	\N
ht	hti	332	HAITI	Haiti	reg_01K3JXSPXQ140W60TNGMTN6JJF	\N	2025-08-26 09:56:10.038+00	2025-08-26 10:11:53.813+00	\N
hm	hmd	334	HEARD ISLAND AND MCDONALD ISLANDS	Heard Island And Mcdonald Islands	reg_01K3JXSPXQ140W60TNGMTN6JJF	\N	2025-08-26 09:56:10.038+00	2025-08-26 10:11:53.813+00	\N
va	vat	336	HOLY SEE (VATICAN CITY STATE)	Holy See (Vatican City State)	reg_01K3JXSPXQ140W60TNGMTN6JJF	\N	2025-08-26 09:56:10.038+00	2025-08-26 10:11:53.889+00	\N
hn	hnd	340	HONDURAS	Honduras	reg_01K3JXSPXQ140W60TNGMTN6JJF	\N	2025-08-26 09:56:10.038+00	2025-08-26 10:11:53.813+00	\N
hk	hkg	344	HONG KONG	Hong Kong	reg_01K3JXSPXQ140W60TNGMTN6JJF	\N	2025-08-26 09:56:10.038+00	2025-08-26 10:11:53.812+00	\N
is	isl	352	ICELAND	Iceland	reg_01K3JXSPXQ140W60TNGMTN6JJF	\N	2025-08-26 09:56:10.038+00	2025-08-26 10:11:53.814+00	\N
in	ind	356	INDIA	India	reg_01K3JXSPXQ140W60TNGMTN6JJF	\N	2025-08-26 09:56:10.038+00	2025-08-26 10:11:53.813+00	\N
id	idn	360	INDONESIA	Indonesia	reg_01K3JXSPXQ140W60TNGMTN6JJF	\N	2025-08-26 09:56:10.038+00	2025-08-26 10:11:53.813+00	\N
ir	irn	364	IRAN, ISLAMIC REPUBLIC OF	Iran, Islamic Republic of	reg_01K3JXSPXQ140W60TNGMTN6JJF	\N	2025-08-26 09:56:10.038+00	2025-08-26 10:11:53.813+00	\N
iq	irq	368	IRAQ	Iraq	reg_01K3JXSPXQ140W60TNGMTN6JJF	\N	2025-08-26 09:56:10.038+00	2025-08-26 10:11:53.813+00	\N
ie	irl	372	IRELAND	Ireland	reg_01K3JXSPXQ140W60TNGMTN6JJF	\N	2025-08-26 09:56:10.038+00	2025-08-26 10:11:53.813+00	\N
im	imn	833	ISLE OF MAN	Isle Of Man	reg_01K3JXSPXQ140W60TNGMTN6JJF	\N	2025-08-26 09:56:10.038+00	2025-08-26 10:11:53.813+00	\N
il	isr	376	ISRAEL	Israel	reg_01K3JXSPXQ140W60TNGMTN6JJF	\N	2025-08-26 09:56:10.038+00	2025-08-26 10:11:53.813+00	\N
jm	jam	388	JAMAICA	Jamaica	reg_01K3JXSPXQ140W60TNGMTN6JJF	\N	2025-08-26 09:56:10.038+00	2025-08-26 10:11:53.814+00	\N
jp	jpn	392	JAPAN	Japan	reg_01K3JXSPXQ140W60TNGMTN6JJF	\N	2025-08-26 09:56:10.038+00	2025-08-26 10:11:53.814+00	\N
je	jey	832	JERSEY	Jersey	reg_01K3JXSPXQ140W60TNGMTN6JJF	\N	2025-08-26 09:56:10.038+00	2025-08-26 10:11:53.814+00	\N
jo	jor	400	JORDAN	Jordan	reg_01K3JXSPXQ140W60TNGMTN6JJF	\N	2025-08-26 09:56:10.038+00	2025-08-26 10:11:53.814+00	\N
kz	kaz	398	KAZAKHSTAN	Kazakhstan	reg_01K3JXSPXQ140W60TNGMTN6JJF	\N	2025-08-26 09:56:10.038+00	2025-08-26 10:11:53.815+00	\N
ke	ken	404	KENYA	Kenya	reg_01K3JXSPXQ140W60TNGMTN6JJF	\N	2025-08-26 09:56:10.038+00	2025-08-26 10:11:53.814+00	\N
ki	kir	296	KIRIBATI	Kiribati	reg_01K3JXSPXQ140W60TNGMTN6JJF	\N	2025-08-26 09:56:10.038+00	2025-08-26 10:11:53.814+00	\N
kp	prk	408	KOREA, DEMOCRATIC PEOPLE'S REPUBLIC OF	Korea, Democratic People's Republic of	reg_01K3JXSPXQ140W60TNGMTN6JJF	\N	2025-08-26 09:56:10.038+00	2025-08-26 10:11:53.815+00	\N
kr	kor	410	KOREA, REPUBLIC OF	Korea, Republic of	reg_01K3JXSPXQ140W60TNGMTN6JJF	\N	2025-08-26 09:56:10.038+00	2025-08-26 10:11:53.815+00	\N
xk	xkx	900	KOSOVO	Kosovo	reg_01K3JXSPXQ140W60TNGMTN6JJF	\N	2025-08-26 09:56:10.039+00	2025-08-26 10:11:53.89+00	\N
kw	kwt	414	KUWAIT	Kuwait	reg_01K3JXSPXQ140W60TNGMTN6JJF	\N	2025-08-26 09:56:10.039+00	2025-08-26 10:11:53.815+00	\N
kg	kgz	417	KYRGYZSTAN	Kyrgyzstan	reg_01K3JXSPXQ140W60TNGMTN6JJF	\N	2025-08-26 09:56:10.039+00	2025-08-26 10:11:53.814+00	\N
la	lao	418	LAO PEOPLE'S DEMOCRATIC REPUBLIC	Lao People's Democratic Republic	reg_01K3JXSPXQ140W60TNGMTN6JJF	\N	2025-08-26 09:56:10.039+00	2025-08-26 10:11:53.815+00	\N
lb	lbn	422	LEBANON	Lebanon	reg_01K3JXSPXQ140W60TNGMTN6JJF	\N	2025-08-26 09:56:10.039+00	2025-08-26 10:11:53.826+00	\N
ls	lso	426	LESOTHO	Lesotho	reg_01K3JXSPXQ140W60TNGMTN6JJF	\N	2025-08-26 09:56:10.039+00	2025-08-26 10:11:53.827+00	\N
lr	lbr	430	LIBERIA	Liberia	reg_01K3JXSPXQ140W60TNGMTN6JJF	\N	2025-08-26 09:56:10.039+00	2025-08-26 10:11:53.826+00	\N
ly	lby	434	LIBYA	Libya	reg_01K3JXSPXQ140W60TNGMTN6JJF	\N	2025-08-26 09:56:10.039+00	2025-08-26 10:11:53.827+00	\N
li	lie	438	LIECHTENSTEIN	Liechtenstein	reg_01K3JXSPXQ140W60TNGMTN6JJF	\N	2025-08-26 09:56:10.039+00	2025-08-26 10:11:53.826+00	\N
lt	ltu	440	LITHUANIA	Lithuania	reg_01K3JXSPXQ140W60TNGMTN6JJF	\N	2025-08-26 09:56:10.039+00	2025-08-26 10:11:53.827+00	\N
lu	lux	442	LUXEMBOURG	Luxembourg	reg_01K3JXSPXQ140W60TNGMTN6JJF	\N	2025-08-26 09:56:10.039+00	2025-08-26 10:11:53.827+00	\N
mo	mac	446	MACAO	Macao	reg_01K3JXSPXQ140W60TNGMTN6JJF	\N	2025-08-26 09:56:10.039+00	2025-08-26 10:11:53.828+00	\N
mg	mdg	450	MADAGASCAR	Madagascar	reg_01K3JXSPXQ140W60TNGMTN6JJF	\N	2025-08-26 09:56:10.039+00	2025-08-26 10:11:53.827+00	\N
mw	mwi	454	MALAWI	Malawi	reg_01K3JXSPXQ140W60TNGMTN6JJF	\N	2025-08-26 09:56:10.039+00	2025-08-26 10:11:53.828+00	\N
my	mys	458	MALAYSIA	Malaysia	reg_01K3JXSPXQ140W60TNGMTN6JJF	\N	2025-08-26 09:56:10.039+00	2025-08-26 10:11:53.829+00	\N
mv	mdv	462	MALDIVES	Maldives	reg_01K3JXSPXQ140W60TNGMTN6JJF	\N	2025-08-26 09:56:10.039+00	2025-08-26 10:11:53.828+00	\N
ml	mli	466	MALI	Mali	reg_01K3JXSPXQ140W60TNGMTN6JJF	\N	2025-08-26 09:56:10.039+00	2025-08-26 10:11:53.828+00	\N
mt	mlt	470	MALTA	Malta	reg_01K3JXSPXQ140W60TNGMTN6JJF	\N	2025-08-26 09:56:10.039+00	2025-08-26 10:11:53.828+00	\N
mh	mhl	584	MARSHALL ISLANDS	Marshall Islands	reg_01K3JXSPXQ140W60TNGMTN6JJF	\N	2025-08-26 09:56:10.039+00	2025-08-26 10:11:53.827+00	\N
mq	mtq	474	MARTINIQUE	Martinique	reg_01K3JXSPXQ140W60TNGMTN6JJF	\N	2025-08-26 09:56:10.039+00	2025-08-26 10:11:53.828+00	\N
mr	mrt	478	MAURITANIA	Mauritania	reg_01K3JXSPXQ140W60TNGMTN6JJF	\N	2025-08-26 09:56:10.039+00	2025-08-26 10:11:53.828+00	\N
mu	mus	480	MAURITIUS	Mauritius	reg_01K3JXSPXQ140W60TNGMTN6JJF	\N	2025-08-26 09:56:10.039+00	2025-08-26 10:11:53.828+00	\N
yt	myt	175	MAYOTTE	Mayotte	reg_01K3JXSPXQ140W60TNGMTN6JJF	\N	2025-08-26 09:56:10.04+00	2025-08-26 10:11:53.89+00	\N
mx	mex	484	MEXICO	Mexico	reg_01K3JXSPXQ140W60TNGMTN6JJF	\N	2025-08-26 09:56:10.04+00	2025-08-26 10:11:53.829+00	\N
fm	fsm	583	MICRONESIA, FEDERATED STATES OF	Micronesia, Federated States of	reg_01K3JXSPXQ140W60TNGMTN6JJF	\N	2025-08-26 09:56:10.04+00	2025-08-26 10:11:53.8+00	\N
mc	mco	492	MONACO	Monaco	reg_01K3JXSPXQ140W60TNGMTN6JJF	\N	2025-08-26 09:56:10.04+00	2025-08-26 10:11:53.827+00	\N
mn	mng	496	MONGOLIA	Mongolia	reg_01K3JXSPXQ140W60TNGMTN6JJF	\N	2025-08-26 09:56:10.04+00	2025-08-26 10:11:53.828+00	\N
me	mne	499	MONTENEGRO	Montenegro	reg_01K3JXSPXQ140W60TNGMTN6JJF	\N	2025-08-26 09:56:10.04+00	2025-08-26 10:11:53.827+00	\N
ms	msr	500	MONTSERRAT	Montserrat	reg_01K3JXSPXQ140W60TNGMTN6JJF	\N	2025-08-26 09:56:10.04+00	2025-08-26 10:11:53.828+00	\N
ma	mar	504	MOROCCO	Morocco	reg_01K3JXSPXQ140W60TNGMTN6JJF	\N	2025-08-26 09:56:10.04+00	2025-08-26 10:11:53.827+00	\N
mz	moz	508	MOZAMBIQUE	Mozambique	reg_01K3JXSPXQ140W60TNGMTN6JJF	\N	2025-08-26 09:56:10.04+00	2025-08-26 10:11:53.854+00	\N
mm	mmr	104	MYANMAR	Myanmar	reg_01K3JXSPXQ140W60TNGMTN6JJF	\N	2025-08-26 09:56:10.04+00	2025-08-26 10:11:53.828+00	\N
na	nam	516	NAMIBIA	Namibia	reg_01K3JXSPXQ140W60TNGMTN6JJF	\N	2025-08-26 09:56:10.04+00	2025-08-26 10:11:53.854+00	\N
nr	nru	520	NAURU	Nauru	reg_01K3JXSPXQ140W60TNGMTN6JJF	\N	2025-08-26 09:56:10.04+00	2025-08-26 10:11:53.856+00	\N
np	npl	524	NEPAL	Nepal	reg_01K3JXSPXQ140W60TNGMTN6JJF	\N	2025-08-26 09:56:10.04+00	2025-08-26 10:11:53.856+00	\N
nc	ncl	540	NEW CALEDONIA	New Caledonia	reg_01K3JXSPXQ140W60TNGMTN6JJF	\N	2025-08-26 09:56:10.04+00	2025-08-26 10:11:53.854+00	\N
nz	nzl	554	NEW ZEALAND	New Zealand	reg_01K3JXSPXQ140W60TNGMTN6JJF	\N	2025-08-26 09:56:10.04+00	2025-08-26 10:11:53.856+00	\N
ni	nic	558	NICARAGUA	Nicaragua	reg_01K3JXSPXQ140W60TNGMTN6JJF	\N	2025-08-26 09:56:10.04+00	2025-08-26 10:11:53.855+00	\N
ne	ner	562	NIGER	Niger	reg_01K3JXSPXQ140W60TNGMTN6JJF	\N	2025-08-26 09:56:10.04+00	2025-08-26 10:11:53.855+00	\N
ng	nga	566	NIGERIA	Nigeria	reg_01K3JXSPXQ140W60TNGMTN6JJF	\N	2025-08-26 09:56:10.04+00	2025-08-26 10:11:53.855+00	\N
nu	niu	570	NIUE	Niue	reg_01K3JXSPXQ140W60TNGMTN6JJF	\N	2025-08-26 09:56:10.04+00	2025-08-26 10:11:53.856+00	\N
nf	nfk	574	NORFOLK ISLAND	Norfolk Island	reg_01K3JXSPXQ140W60TNGMTN6JJF	\N	2025-08-26 09:56:10.04+00	2025-08-26 10:11:53.855+00	\N
mk	mkd	807	NORTH MACEDONIA	North Macedonia	reg_01K3JXSPXQ140W60TNGMTN6JJF	\N	2025-08-26 09:56:10.04+00	2025-08-26 10:11:53.827+00	\N
mp	mnp	580	NORTHERN MARIANA ISLANDS	Northern Mariana Islands	reg_01K3JXSPXQ140W60TNGMTN6JJF	\N	2025-08-26 09:56:10.04+00	2025-08-26 10:11:53.828+00	\N
no	nor	578	NORWAY	Norway	reg_01K3JXSPXQ140W60TNGMTN6JJF	\N	2025-08-26 09:56:10.04+00	2025-08-26 10:11:53.855+00	\N
om	omn	512	OMAN	Oman	reg_01K3JXSPXQ140W60TNGMTN6JJF	\N	2025-08-26 09:56:10.04+00	2025-08-26 10:11:53.856+00	\N
pk	pak	586	PAKISTAN	Pakistan	reg_01K3JXSPXQ140W60TNGMTN6JJF	\N	2025-08-26 09:56:10.04+00	2025-08-26 10:11:53.857+00	\N
pw	plw	585	PALAU	Palau	reg_01K3JXSPXQ140W60TNGMTN6JJF	\N	2025-08-26 09:56:10.04+00	2025-08-26 10:11:53.858+00	\N
ps	pse	275	PALESTINIAN TERRITORY, OCCUPIED	Palestinian Territory, Occupied	reg_01K3JXSPXQ140W60TNGMTN6JJF	\N	2025-08-26 09:56:10.04+00	2025-08-26 10:11:53.858+00	\N
pa	pan	591	PANAMA	Panama	reg_01K3JXSPXQ140W60TNGMTN6JJF	\N	2025-08-26 09:56:10.04+00	2025-08-26 10:11:53.856+00	\N
pg	png	598	PAPUA NEW GUINEA	Papua New Guinea	reg_01K3JXSPXQ140W60TNGMTN6JJF	\N	2025-08-26 09:56:10.04+00	2025-08-26 10:11:53.857+00	\N
py	pry	600	PARAGUAY	Paraguay	reg_01K3JXSPXQ140W60TNGMTN6JJF	\N	2025-08-26 09:56:10.04+00	2025-08-26 10:11:53.858+00	\N
pe	per	604	PERU	Peru	reg_01K3JXSPXQ140W60TNGMTN6JJF	\N	2025-08-26 09:56:10.04+00	2025-08-26 10:11:53.857+00	\N
ph	phl	608	PHILIPPINES	Philippines	reg_01K3JXSPXQ140W60TNGMTN6JJF	\N	2025-08-26 09:56:10.04+00	2025-08-26 10:11:53.857+00	\N
pn	pcn	612	PITCAIRN	Pitcairn	reg_01K3JXSPXQ140W60TNGMTN6JJF	\N	2025-08-26 09:56:10.041+00	2025-08-26 10:11:53.857+00	\N
pt	prt	620	PORTUGAL	Portugal	reg_01K3JXSPXQ140W60TNGMTN6JJF	\N	2025-08-26 09:56:10.041+00	2025-08-26 10:11:53.858+00	\N
pr	pri	630	PUERTO RICO	Puerto Rico	reg_01K3JXSPXQ140W60TNGMTN6JJF	\N	2025-08-26 09:56:10.041+00	2025-08-26 10:11:53.858+00	\N
qa	qat	634	QATAR	Qatar	reg_01K3JXSPXQ140W60TNGMTN6JJF	\N	2025-08-26 09:56:10.041+00	2025-08-26 10:11:53.858+00	\N
re	reu	638	REUNION	Reunion	reg_01K3JXSPXQ140W60TNGMTN6JJF	\N	2025-08-26 09:56:10.041+00	2025-08-26 10:11:53.858+00	\N
sh	shn	654	SAINT HELENA	Saint Helena	reg_01K3JXSPXQ140W60TNGMTN6JJF	\N	2025-08-26 09:56:10.041+00	2025-08-26 10:11:53.872+00	\N
kn	kna	659	SAINT KITTS AND NEVIS	Saint Kitts and Nevis	reg_01K3JXSPXQ140W60TNGMTN6JJF	\N	2025-08-26 09:56:10.041+00	2025-08-26 10:11:53.814+00	\N
lc	lca	662	SAINT LUCIA	Saint Lucia	reg_01K3JXSPXQ140W60TNGMTN6JJF	\N	2025-08-26 09:56:10.041+00	2025-08-26 10:11:53.826+00	\N
mf	maf	663	SAINT MARTIN (FRENCH PART)	Saint Martin (French part)	reg_01K3JXSPXQ140W60TNGMTN6JJF	\N	2025-08-26 09:56:10.041+00	2025-08-26 10:11:53.827+00	\N
pm	spm	666	SAINT PIERRE AND MIQUELON	Saint Pierre and Miquelon	reg_01K3JXSPXQ140W60TNGMTN6JJF	\N	2025-08-26 09:56:10.041+00	2025-08-26 10:11:53.857+00	\N
vc	vct	670	SAINT VINCENT AND THE GRENADINES	Saint Vincent and the Grenadines	reg_01K3JXSPXQ140W60TNGMTN6JJF	\N	2025-08-26 09:56:10.041+00	2025-08-26 10:11:53.889+00	\N
ws	wsm	882	SAMOA	Samoa	reg_01K3JXSPXQ140W60TNGMTN6JJF	\N	2025-08-26 09:56:10.042+00	2025-08-26 10:11:53.889+00	\N
sm	smr	674	SAN MARINO	San Marino	reg_01K3JXSPXQ140W60TNGMTN6JJF	\N	2025-08-26 09:56:10.042+00	2025-08-26 10:11:53.873+00	\N
st	stp	678	SAO TOME AND PRINCIPE	Sao Tome and Principe	reg_01K3JXSPXQ140W60TNGMTN6JJF	\N	2025-08-26 09:56:10.042+00	2025-08-26 10:11:53.874+00	\N
sn	sen	686	SENEGAL	Senegal	reg_01K3JXSPXQ140W60TNGMTN6JJF	\N	2025-08-26 09:56:10.042+00	2025-08-26 10:11:53.873+00	\N
sc	syc	690	SEYCHELLES	Seychelles	reg_01K3JXSPXQ140W60TNGMTN6JJF	\N	2025-08-26 09:56:10.042+00	2025-08-26 10:11:53.872+00	\N
sl	sle	694	SIERRA LEONE	Sierra Leone	reg_01K3JXSPXQ140W60TNGMTN6JJF	\N	2025-08-26 09:56:10.042+00	2025-08-26 10:11:53.873+00	\N
sg	sgp	702	SINGAPORE	Singapore	reg_01K3JXSPXQ140W60TNGMTN6JJF	\N	2025-08-26 09:56:10.042+00	2025-08-26 10:11:53.872+00	\N
sx	sxm	534	SINT MAARTEN	Sint Maarten	reg_01K3JXSPXQ140W60TNGMTN6JJF	\N	2025-08-26 09:56:10.042+00	2025-08-26 10:11:53.874+00	\N
sb	slb	090	SOLOMON ISLANDS	Solomon Islands	reg_01K3JXSPXQ140W60TNGMTN6JJF	\N	2025-08-26 09:56:10.042+00	2025-08-26 10:11:53.872+00	\N
so	som	706	SOMALIA	Somalia	reg_01K3JXSPXQ140W60TNGMTN6JJF	\N	2025-08-26 09:56:10.042+00	2025-08-26 10:11:53.873+00	\N
za	zaf	710	SOUTH AFRICA	South Africa	reg_01K3JXSPXQ140W60TNGMTN6JJF	\N	2025-08-26 09:56:10.042+00	2025-08-26 10:11:53.89+00	\N
gs	sgs	239	SOUTH GEORGIA AND THE SOUTH SANDWICH ISLANDS	South Georgia and the South Sandwich Islands	reg_01K3JXSPXQ140W60TNGMTN6JJF	\N	2025-08-26 09:56:10.042+00	2025-08-26 10:11:53.812+00	\N
ss	ssd	728	SOUTH SUDAN	South Sudan	reg_01K3JXSPXQ140W60TNGMTN6JJF	\N	2025-08-26 09:56:10.042+00	2025-08-26 10:11:53.873+00	\N
lk	lka	144	SRI LANKA	Sri Lanka	reg_01K3JXSPXQ140W60TNGMTN6JJF	\N	2025-08-26 09:56:10.042+00	2025-08-26 10:11:53.826+00	\N
sd	sdn	729	SUDAN	Sudan	reg_01K3JXSPXQ140W60TNGMTN6JJF	\N	2025-08-26 09:56:10.042+00	2025-08-26 10:11:53.872+00	\N
sr	sur	740	SURINAME	Suriname	reg_01K3JXSPXQ140W60TNGMTN6JJF	\N	2025-08-26 09:56:10.042+00	2025-08-26 10:11:53.873+00	\N
sj	sjm	744	SVALBARD AND JAN MAYEN	Svalbard and Jan Mayen	reg_01K3JXSPXQ140W60TNGMTN6JJF	\N	2025-08-26 09:56:10.042+00	2025-08-26 10:11:53.872+00	\N
sz	swz	748	SWAZILAND	Swaziland	reg_01K3JXSPXQ140W60TNGMTN6JJF	\N	2025-08-26 09:56:10.042+00	2025-08-26 10:11:53.875+00	\N
sy	syr	760	SYRIAN ARAB REPUBLIC	Syrian Arab Republic	reg_01K3JXSPXQ140W60TNGMTN6JJF	\N	2025-08-26 09:56:10.043+00	2025-08-26 10:11:53.874+00	\N
tw	twn	158	TAIWAN, PROVINCE OF CHINA	Taiwan, Province of China	reg_01K3JXSPXQ140W60TNGMTN6JJF	\N	2025-08-26 09:56:10.043+00	2025-08-26 10:11:53.888+00	\N
tj	tjk	762	TAJIKISTAN	Tajikistan	reg_01K3JXSPXQ140W60TNGMTN6JJF	\N	2025-08-26 09:56:10.043+00	2025-08-26 10:11:53.887+00	\N
tz	tza	834	TANZANIA, UNITED REPUBLIC OF	Tanzania, United Republic of	reg_01K3JXSPXQ140W60TNGMTN6JJF	\N	2025-08-26 09:56:10.043+00	2025-08-26 10:11:53.888+00	\N
th	tha	764	THAILAND	Thailand	reg_01K3JXSPXQ140W60TNGMTN6JJF	\N	2025-08-26 09:56:10.043+00	2025-08-26 10:11:53.887+00	\N
tl	tls	626	TIMOR LESTE	Timor Leste	reg_01K3JXSPXQ140W60TNGMTN6JJF	\N	2025-08-26 09:56:10.043+00	2025-08-26 10:11:53.887+00	\N
tg	tgo	768	TOGO	Togo	reg_01K3JXSPXQ140W60TNGMTN6JJF	\N	2025-08-26 09:56:10.043+00	2025-08-26 10:11:53.887+00	\N
tk	tkl	772	TOKELAU	Tokelau	reg_01K3JXSPXQ140W60TNGMTN6JJF	\N	2025-08-26 09:56:10.043+00	2025-08-26 10:11:53.887+00	\N
to	ton	776	TONGA	Tonga	reg_01K3JXSPXQ140W60TNGMTN6JJF	\N	2025-08-26 09:56:10.043+00	2025-08-26 10:11:53.887+00	\N
tt	tto	780	TRINIDAD AND TOBAGO	Trinidad and Tobago	reg_01K3JXSPXQ140W60TNGMTN6JJF	\N	2025-08-26 09:56:10.043+00	2025-08-26 10:11:53.887+00	\N
tn	tun	788	TUNISIA	Tunisia	reg_01K3JXSPXQ140W60TNGMTN6JJF	\N	2025-08-26 09:56:10.043+00	2025-08-26 10:11:53.887+00	\N
tr	tur	792	TURKEY	Turkey	reg_01K3JXSPXQ140W60TNGMTN6JJF	\N	2025-08-26 09:56:10.043+00	2025-08-26 10:11:53.887+00	\N
tm	tkm	795	TURKMENISTAN	Turkmenistan	reg_01K3JXSPXQ140W60TNGMTN6JJF	\N	2025-08-26 09:56:10.043+00	2025-08-26 10:11:53.887+00	\N
tc	tca	796	TURKS AND CAICOS ISLANDS	Turks and Caicos Islands	reg_01K3JXSPXQ140W60TNGMTN6JJF	\N	2025-08-26 09:56:10.043+00	2025-08-26 10:11:53.875+00	\N
tv	tuv	798	TUVALU	Tuvalu	reg_01K3JXSPXQ140W60TNGMTN6JJF	\N	2025-08-26 09:56:10.044+00	2025-08-26 10:11:53.888+00	\N
ug	uga	800	UGANDA	Uganda	reg_01K3JXSPXQ140W60TNGMTN6JJF	\N	2025-08-26 09:56:10.044+00	2025-08-26 10:11:53.888+00	\N
um	umi	581	UNITED STATES MINOR OUTLYING ISLANDS	United States Minor Outlying Islands	reg_01K3JXSPXQ140W60TNGMTN6JJF	\N	2025-08-26 09:56:10.044+00	2025-08-26 10:11:53.888+00	\N
uy	ury	858	URUGUAY	Uruguay	reg_01K3JXSPXQ140W60TNGMTN6JJF	\N	2025-08-26 09:56:10.044+00	2025-08-26 10:11:53.888+00	\N
uz	uzb	860	UZBEKISTAN	Uzbekistan	reg_01K3JXSPXQ140W60TNGMTN6JJF	\N	2025-08-26 09:56:10.044+00	2025-08-26 10:11:53.888+00	\N
vu	vut	548	VANUATU	Vanuatu	reg_01K3JXSPXQ140W60TNGMTN6JJF	\N	2025-08-26 09:56:10.044+00	2025-08-26 10:11:53.889+00	\N
ve	ven	862	VENEZUELA	Venezuela	reg_01K3JXSPXQ140W60TNGMTN6JJF	\N	2025-08-26 09:56:10.044+00	2025-08-26 10:11:53.889+00	\N
vn	vnm	704	VIET NAM	Viet Nam	reg_01K3JXSPXQ140W60TNGMTN6JJF	\N	2025-08-26 09:56:10.044+00	2025-08-26 10:11:53.889+00	\N
vg	vgb	092	VIRGIN ISLANDS, BRITISH	Virgin Islands, British	reg_01K3JXSPXQ140W60TNGMTN6JJF	\N	2025-08-26 09:56:10.044+00	2025-08-26 10:11:53.889+00	\N
vi	vir	850	VIRGIN ISLANDS, U.S.	Virgin Islands, U.S.	reg_01K3JXSPXQ140W60TNGMTN6JJF	\N	2025-08-26 09:56:10.044+00	2025-08-26 10:11:53.889+00	\N
wf	wlf	876	WALLIS AND FUTUNA	Wallis and Futuna	reg_01K3JXSPXQ140W60TNGMTN6JJF	\N	2025-08-26 09:56:10.044+00	2025-08-26 10:11:53.889+00	\N
eh	esh	732	WESTERN SAHARA	Western Sahara	reg_01K3JXSPXQ140W60TNGMTN6JJF	\N	2025-08-26 09:56:10.045+00	2025-08-26 10:11:53.799+00	\N
ye	yem	887	YEMEN	Yemen	reg_01K3JXSPXQ140W60TNGMTN6JJF	\N	2025-08-26 09:56:10.045+00	2025-08-26 10:11:53.89+00	\N
zm	zmb	894	ZAMBIA	Zambia	reg_01K3JXSPXQ140W60TNGMTN6JJF	\N	2025-08-26 09:56:10.045+00	2025-08-26 10:11:53.89+00	\N
zw	zwe	716	ZIMBABWE	Zimbabwe	reg_01K3JXSPXQ140W60TNGMTN6JJF	\N	2025-08-26 09:56:10.045+00	2025-08-26 10:11:53.89+00	\N
ax	ala	248	ÅLAND ISLANDS	Åland Islands	reg_01K3JXSPXQ140W60TNGMTN6JJF	\N	2025-08-26 09:56:10.045+00	2025-08-26 10:11:53.779+00	\N
sa	sau	682	SAUDI ARABIA	Saudi Arabia	reg_01K3JXSPXQ140W60TNGMTN6JJF	\N	2025-08-26 09:56:10.042+00	2025-08-26 10:11:53.871+00	\N
ae	are	784	UNITED ARAB EMIRATES	United Arab Emirates	reg_01K3JXSPXQ140W60TNGMTN6JJF	\N	2025-08-26 09:56:10.044+00	2025-08-26 10:11:53.767+00	\N
ua	ukr	804	UKRAINE	Ukraine	reg_01K3JZWG37V3F73P9FS34RHM1S	\N	2025-08-26 09:56:10.044+00	2025-08-26 10:48:21.916+00	\N
fr	fra	250	FRANCE	France	reg_01K3JZWG37V3F73P9FS34RHM1S	\N	2025-08-26 09:56:10.037+00	2025-08-26 10:48:21.915+00	\N
de	deu	276	GERMANY	Germany	reg_01K3JZWG37V3F73P9FS34RHM1S	\N	2025-08-26 09:56:10.037+00	2025-08-26 10:48:21.914+00	\N
gb	gbr	826	UNITED KINGDOM	United Kingdom	reg_01K3JZWG37V3F73P9FS34RHM1S	\N	2025-08-26 09:56:10.044+00	2025-08-26 10:48:21.915+00	\N
us	usa	840	UNITED STATES	United States	reg_01K3PSBQ648NC2JHPKNC9NZ9Q8	\N	2025-08-26 09:56:10.044+00	2025-08-27 22:11:18.415+00	\N
\.


--
-- Data for Name: region_payment_provider; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.region_payment_provider (region_id, payment_provider_id, id, created_at, updated_at, deleted_at) FROM stdin;
reg_01K3JXSPXQ140W60TNGMTN6JJF	pp_system_default	regpp_01K3JXSQV6BKSXRSY0K0930C5N	2025-08-26 10:11:54.326603+00	2025-08-26 10:43:16.675+00	2025-08-26 10:43:16.672+00
reg_01K3JZWG37V3F73P9FS34RHM1S	pp_system_default	regpp_01K3JZWG8X4Y4J1ASHFERRMFM9	2025-08-26 10:48:22.035982+00	2025-08-26 10:48:22.035982+00	\N
reg_01K3PSBQ648NC2JHPKNC9NZ9Q8	pp_system_default	regpp_01K3PSBQDZA5JGPH1VRM79BS5X	2025-08-27 22:11:18.581272+00	2025-08-27 22:11:18.581272+00	\N
\.


--
-- Data for Name: reservation_item; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.reservation_item (id, created_at, updated_at, deleted_at, line_item_id, location_id, quantity, external_id, description, created_by, metadata, inventory_item_id, allow_backorder, raw_quantity) FROM stdin;
resitem_01K3K1T12VHBDKFPMM221HM050	2025-08-26 11:21:58.146+00	2025-08-28 11:49:54.899+00	2025-08-28 11:49:54.859+00	ordli_01K3K1T0FMV5TCEPJPQR63BSPN	sloc_01K3K05692RQ29DA6P54F5XCK1	2	\N	\N	\N	\N	iitem_01K3K0ZBR2JVR8AHT4ER1VKK54	f	{"value": "2", "precision": 20}
resitem_01K3K3Z3T7BHYWE96V9P13ZYQV	2025-08-26 11:59:41.919+00	2025-08-28 11:49:54.899+00	2025-08-28 11:49:54.859+00	ordli_01K3K3Z3BKASC7KQ41BH5B4FRS	sloc_01K3K05692RQ29DA6P54F5XCK1	2	\N	\N	\N	\N	iitem_01K3K0ZBR2JVR8AHT4ER1VKK54	f	{"value": "2", "precision": 20}
resitem_01K3K56ZA4YT23F74E0DCNJWZV	2025-08-26 12:21:28.027+00	2025-08-28 11:49:54.899+00	2025-08-28 11:49:54.859+00	ordli_01K3K56YR7MTSSM6M7CAS96HKA	sloc_01K3K05692RQ29DA6P54F5XCK1	3000	\N	\N	\N	\N	iitem_01K3K0ZBR2JVR8AHT4ER1VKK54	f	{"value": "3000", "precision": 20}
resitem_01K3K56ZA6EBZYE6QD8J7T3KM2	2025-08-26 12:21:28.027+00	2025-08-28 11:49:54.899+00	2025-08-28 11:49:54.859+00	ordli_01K3K56YRJ3KGZFA348A0DZSTH	sloc_01K3K05692RQ29DA6P54F5XCK1	1	\N	\N	\N	\N	iitem_01K3K0ZBR2JVR8AHT4ER1VKK54	f	{"value": "1", "precision": 20}
resitem_01K3K6SPAPYKP5V1054TD1T02G	2025-08-26 12:49:10.011+00	2025-08-28 11:49:54.899+00	2025-08-28 11:49:54.859+00	ordli_01K3K6SNVEQ237YE733NBRQZ47	sloc_01K3K05692RQ29DA6P54F5XCK1	9000	\N	\N	\N	\N	iitem_01K3K0ZBR2JVR8AHT4ER1VKK54	f	{"value": "9000", "precision": 20}
resitem_01K3P8B2V260CRZTTC97T41WZZ	2025-08-27 17:13:51.736+00	2025-08-28 11:49:54.9+00	2025-08-28 11:49:54.859+00	ordli_01K3P8B2CN4F4D4QGBMYGHXNEX	sloc_01K3K05692RQ29DA6P54F5XCK1	4	\N	\N	\N	\N	iitem_01K3K0ZBR2JVR8AHT4ER1VKK54	f	{"value": "4", "precision": 20}
resitem_01K3P6T35P2CNPGKJ7T2T2A33W	2025-08-27 16:47:06.444+00	2025-08-28 11:49:54.9+00	2025-08-28 11:49:54.859+00	ordli_01K3P6T2RBZ8WVJGBKK6DQTT31	sloc_01K3K05692RQ29DA6P54F5XCK1	1	\N	\N	\N	\N	iitem_01K3K0ZBR2JVR8AHT4ER1VKK54	f	{"value": "1", "precision": 20}
resitem_01K3K56ZA5SCJB7H45S55HRYAC	2025-08-26 12:21:28.027+00	2025-08-28 11:49:54.944+00	2025-08-28 11:49:54.859+00	ordli_01K3K56YR7MTSSM6M7CAS96HKA	sloc_01K3K05692RQ29DA6P54F5XCK1	2000	\N	\N	\N	\N	iitem_01K3K2M8PV07JS1W5VA3N8M7JJ	f	{"value": "2000", "precision": 20}
resitem_01K3K6SPAPJSAHCFTPY18Q20SW	2025-08-26 12:49:10.011+00	2025-08-28 11:49:54.944+00	2025-08-28 11:49:54.859+00	ordli_01K3K6SNVEQ237YE733NBRQZ47	sloc_01K3K05692RQ29DA6P54F5XCK1	6000	\N	\N	\N	\N	iitem_01K3K2M8PV07JS1W5VA3N8M7JJ	f	{"value": "6000", "precision": 20}
resitem_01K3N60QZ89AA7H7HDZVX7CAM3	2025-08-27 07:14:01.343+00	2025-08-28 11:49:54.944+00	2025-08-28 11:49:54.859+00	ordli_01K3N60QGDSZS2F39RETYG5HT5	sloc_01K3K05692RQ29DA6P54F5XCK1	4000	\N	\N	\N	\N	iitem_01K3K2M8PV07JS1W5VA3N8M7JJ	f	{"value": "4000", "precision": 20}
resitem_01K3R6RTQXHPXQ7W2M017P0TJM	2025-08-28 11:24:53.903+00	2025-09-02 13:22:18.92+00	2025-09-02 13:22:18.887+00	ordli_01K3R6RT63VQGR4VH10DD7DP0B	sloc_01K3PR2QEWVGNACAR5VHNKVRHV	1	\N	\N	\N	\N	iitem_01K3PQRR8VB6V7D40C70ACWA1S	f	{"value": "1", "precision": 20}
resitem_01K3R6RTQXJCFV8AR2C8Q957VA	2025-08-28 11:24:53.904+00	2025-09-02 13:22:22.296+00	2025-09-02 13:22:22.278+00	ordli_01K3R6RT642G7BTY98YFPJWHKZ	sloc_01K3PR2QEWVGNACAR5VHNKVRHV	1	\N	\N	\N	\N	iitem_01K3PQRR8WFBYY8ZMWBXG6XXKZ	f	{"value": "1", "precision": 20}
resitem_01K3R6RTQYMNJAQKHPKQ1F64HF	2025-08-28 11:24:53.904+00	2025-09-02 13:22:28.481+00	2025-09-02 13:22:28.46+00	ordli_01K3R6RT64JGKAS806VC0Y113G	sloc_01K3PR2QEWVGNACAR5VHNKVRHV	1	\N	\N	\N	\N	iitem_01K3PQRR8ZKCSEQRFB0FHFDWER	f	{"value": "1", "precision": 20}
resitem_01K3N60QZ7564CCJ136QMEX90G	2025-08-27 07:14:01.341+00	2025-08-28 11:49:54.9+00	2025-08-28 11:49:54.859+00	ordli_01K3N60QGDSZS2F39RETYG5HT5	sloc_01K3K05692RQ29DA6P54F5XCK1	6000	\N	\N	\N	\N	iitem_01K3K0ZBR2JVR8AHT4ER1VKK54	f	{"value": "6000", "precision": 20}
resitem_01K3RATT1H04V8TJ40CFGNMAJV	2025-08-28 12:35:53.034+00	2025-09-02 13:11:13.991+00	2025-09-02 13:11:13.918+00	ordli_01K3RATSK7N5Y7KJDBWG4D14BX	sloc_01K3PR2QEWVGNACAR5VHNKVRHV	2	\N	\N	\N	\N	iitem_01K3R7V8880T3CWY6KBKNJ33Q4	f	{"value": "2", "precision": 20}
resitem_01K3RATT1JNCKC4CZNWC67E24Q	2025-08-28 12:35:53.034+00	2025-09-02 13:22:18.921+00	2025-09-02 13:22:18.887+00	ordli_01K3RATSK84YA980GCGK2M4HZM	sloc_01K3PR2QEWVGNACAR5VHNKVRHV	1	\N	\N	\N	\N	iitem_01K3PQRR8VB6V7D40C70ACWA1S	f	{"value": "1", "precision": 20}
resitem_01K46A97JN9RTZSNHVHBR25BD0	2025-09-02 22:55:39.107+00	2025-09-02 22:55:39.107+00	\N	ordli_01K46A97DCVR2EFZQ3R1B90MC6	sloc_01K3PR2QEWVGNACAR5VHNKVRHV	10000	\N	\N	\N	\N	iitem_01K45B66R0X5T9T5VTVEQR80JB	f	{"value": "10000", "precision": 20}
\.


--
-- Data for Name: return; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.return (id, order_id, claim_id, exchange_id, order_version, display_id, status, no_notification, refund_amount, raw_refund_amount, metadata, created_at, updated_at, deleted_at, received_at, canceled_at, location_id, requested_at, created_by) FROM stdin;
\.


--
-- Data for Name: return_fulfillment; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.return_fulfillment (return_id, fulfillment_id, id, created_at, updated_at, deleted_at) FROM stdin;
\.


--
-- Data for Name: return_item; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.return_item (id, return_id, reason_id, item_id, quantity, raw_quantity, received_quantity, raw_received_quantity, note, metadata, created_at, updated_at, deleted_at, damaged_quantity, raw_damaged_quantity) FROM stdin;
\.


--
-- Data for Name: return_reason; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.return_reason (id, value, label, description, metadata, parent_return_reason_id, created_at, updated_at, deleted_at) FROM stdin;
\.


--
-- Data for Name: sales_channel; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.sales_channel (id, name, description, is_disabled, metadata, created_at, updated_at, deleted_at) FROM stdin;
sc_01K3JWY0YSCXSX5JGB4B4E0CT6	FAFA Storefront	\N	f	\N	2025-08-26 09:56:46.169+00	2025-08-26 10:08:48.412+00	2025-08-26 10:08:48.41+00
sc_01K3JWY0Y96G4DCFNT490Q5GMR	WAW2 Storefront	\N	f	\N	2025-08-26 09:56:46.153+00	2025-08-26 10:09:00.376+00	2025-08-26 10:09:00.376+00
sc_01K3JXK91A0709VH2529PCXFX4	Gaming sales	Sales golds	f	\N	2025-08-26 10:08:22.572+00	2025-08-28 11:54:24.591+00	2025-08-28 11:54:24.591+00
sc_01K3PMX8F7CAP5WVWEZY85A67W	WAW2	Sales channel for all WAW2 products	f	\N	2025-08-27 20:53:30.222+00	2025-09-02 13:11:50.562+00	2025-09-02 13:11:50.56+00
sc_01K3JWY0MXTAQKDC9TYGCKG5GC	Default Sales Channel	Created by Medusa	f	\N	2025-08-26 09:56:45.854+00	2025-09-02 13:12:04.08+00	2025-09-02 13:12:04.08+00
sc_01K42JH4NCD30BP6PJGM6D69FZ	Gaming Store	Default sales channel for gaming currencies.	f	\N	2025-09-01 12:02:49.135+00	2025-09-02 13:15:40.984+00	\N
sc_01K45M8PV28V92Q48QMENCQ4W6	test	test	f	\N	2025-09-02 16:30:53.283+00	2025-09-02 16:30:53.283+00	\N
sc_01K46G3KYFRCFRS9855X7DB68V	Default Sales Channel	\N	f	\N	2025-09-03 00:37:26.607+00	2025-09-03 00:37:26.607+00	\N
\.


--
-- Data for Name: sales_channel_stock_location; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.sales_channel_stock_location (sales_channel_id, stock_location_id, id, created_at, updated_at, deleted_at) FROM stdin;
sc_01K3JXK91A0709VH2529PCXFX4	sloc_01K3K05692RQ29DA6P54F5XCK1	scloc_01K3K0E7XTWXKYQCFVRDY2EVJ1	2025-08-26 10:58:03.321398+00	2025-08-28 11:54:24.659+00	2025-08-28 11:54:24.657+00
sc_01K3PMX8F7CAP5WVWEZY85A67W	sloc_01K3PR2QEWVGNACAR5VHNKVRHV	scloc_01K3PR6CVX4QCE4R5FR9192MQR	2025-08-27 21:50:55.356465+00	2025-09-02 13:11:50.693+00	2025-09-02 13:11:50.689+00
sc_01K45M8PV28V92Q48QMENCQ4W6	sloc_01K3PR2QEWVGNACAR5VHNKVRHV	scloc_01K46A6CTJA0737PVEY2SPQSHV	2025-09-02 22:54:06.161731+00	2025-09-02 22:54:06.161731+00	\N
\.


--
-- Data for Name: script_migrations; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.script_migrations (id, script_name, created_at, finished_at) FROM stdin;
1	migrate-product-shipping-profile.js	2025-08-26 09:56:18.267726+00	2025-08-26 09:56:18.34962+00
2	migrate-tax-region-provider.js	2025-08-26 09:56:18.366538+00	2025-08-26 09:56:18.439214+00
\.


--
-- Data for Name: service_zone; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.service_zone (id, name, metadata, fulfillment_set_id, created_at, updated_at, deleted_at) FROM stdin;
serzo_01K3PXA22JX07FXNJ3H4WTM2G9	Digital Delivery	\N	fuset_01K3PX8QZ2NEJ9PDQD8PS41DPQ	2025-08-27 23:20:18.284+00	2025-08-27 23:20:18.285+00	\N
serzo_01K3K0A2V1RF9QZ3W3D1JPEQXQ	PL	\N	fuset_01K3K05D6KP7Q02ESHF5RRPB8X	2025-08-26 10:55:47.058+00	2025-08-28 11:55:03.104+00	2025-08-28 11:55:03.082+00
serzo_01K3K0E007ZTCDZWF3MZA0QSBM	Europe 	\N	fuset_01K3K0BK8VJ4WW8Y9CQMVA6FRA	2025-08-26 10:57:55.222+00	2025-08-28 11:55:03.234+00	2025-08-28 11:55:03.082+00
\.


--
-- Data for Name: shipping_option; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.shipping_option (id, name, price_type, service_zone_id, shipping_profile_id, provider_id, data, metadata, shipping_option_type_id, created_at, updated_at, deleted_at) FROM stdin;
so_01K3QSZRVZ78AQC2KZRCS6GFBR	 Instant Delivery	flat	serzo_01K3PXA22JX07FXNJ3H4WTM2G9	sp_01K3R3VN0XQDFKZ485F8BPD89N	manual_manual	{"id": "manual-fulfillment"}	\N	sotype_01K3QSZRVNCHC7D1Q9EYHYD9S6	2025-08-28 07:41:29.858+00	2025-08-28 11:24:10.509+00	\N
so_01K3K0J8XND6KKYMEJ6C6M2X8C	Europe 	flat	serzo_01K3K0A2V1RF9QZ3W3D1JPEQXQ	sp_01K3JWX5RNJXZ6ESD5Z1B18S5R	manual_manual	{"id": "manual-fulfillment"}	\N	sotype_01K3K0J8X54975QR624HQ9TXFH	2025-08-26 11:00:15.416+00	2025-08-28 11:55:03.155+00	2025-08-28 11:55:03.082+00
so_01K3K0GAE53B8WTBZ373KG20K4	Europe 	flat	serzo_01K3K0E007ZTCDZWF3MZA0QSBM	sp_01K3JWX5RNJXZ6ESD5Z1B18S5R	manual_manual	{"id": "manual-fulfillment"}	\N	sotype_01K3K0GADMXPS44CP385YWQ91K	2025-08-26 10:59:11.443+00	2025-08-28 11:55:03.274+00	2025-08-28 11:55:03.082+00
so_01K3K5PSNBHEQ2Z73JPSF6KYFK	First	flat	serzo_01K3K0E007ZTCDZWF3MZA0QSBM	sp_01K3JWX5RNJXZ6ESD5Z1B18S5R	manual_manual	{"id": "manual-fulfillment"}	\N	sotype_01K3K5PSN8KVHZDYEACRV850CD	2025-08-26 12:30:06.509+00	2025-08-28 11:55:03.274+00	2025-08-28 11:55:03.082+00
so_01K3K5SDBBS9WJBY8CCVTP18EN	return to 	flat	serzo_01K3K0E007ZTCDZWF3MZA0QSBM	sp_01K3JWX5RNJXZ6ESD5Z1B18S5R	manual_manual	{"id": "manual-fulfillment-return", "is_return": true}	\N	sotype_01K3K5SDAXNDRGR6RE5YN4WKYJ	2025-08-26 12:31:32.205+00	2025-08-28 11:55:03.274+00	2025-08-28 11:55:03.082+00
so_01K3PAD9DT4A3Q7YZKHE4VKX0A	Mail	flat	serzo_01K3K0E007ZTCDZWF3MZA0QSBM	sp_01K3JWX5RNJXZ6ESD5Z1B18S5R	manual_manual	{"id": "manual-fulfillment"}	\N	sotype_01K3PAD9DPXS3DGAST54CDM53G	2025-08-27 17:50:01.177+00	2025-08-28 11:55:03.274+00	2025-08-28 11:55:03.082+00
\.


--
-- Data for Name: shipping_option_price_set; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.shipping_option_price_set (shipping_option_id, price_set_id, id, created_at, updated_at, deleted_at) FROM stdin;
so_01K3QSZRVZ78AQC2KZRCS6GFBR	pset_01K3QSZRZ36FA8BHGZMVHDF11H	sops_01K3QSZS428H7CGRACC7JBTBHR	2025-08-28 07:41:30.112201+00	2025-08-28 07:41:30.112201+00	\N
so_01K3K0GAE53B8WTBZ373KG20K4	pset_01K3K0GAN1VQBRQJFSASVEDEP5	sops_01K3K0GAXVBF4FPCJ0PSP0B422	2025-08-26 10:59:11.929809+00	2025-08-28 11:55:03.393+00	2025-08-28 11:55:03.392+00
so_01K3K0J8XND6KKYMEJ6C6M2X8C	pset_01K3K0J907JGCC9967Y5KH6DTR	sops_01K3K0J966AZZF8MBXDE4BE458	2025-08-26 11:00:15.675461+00	2025-08-28 11:55:03.393+00	2025-08-28 11:55:03.392+00
so_01K3K5PSNBHEQ2Z73JPSF6KYFK	pset_01K3K5PT71T1Y6D8MWN9JC7A4Q	sops_01K3K5PV7RAY707GY4F2XQDFPE	2025-08-26 12:30:08.117389+00	2025-08-28 11:55:03.393+00	2025-08-28 11:55:03.392+00
so_01K3K5SDBBS9WJBY8CCVTP18EN	pset_01K3K5SDEH3QTMJ8QWA3CKG668	sops_01K3K5SDK9VV9NDXWWP3JY4QPP	2025-08-26 12:31:32.451171+00	2025-08-28 11:55:03.393+00	2025-08-28 11:55:03.392+00
so_01K3PAD9DT4A3Q7YZKHE4VKX0A	pset_01K3PAD9P77VDSGQDKBGTXPCZ6	sops_01K3PAD9Y8SJ3A578CDB5ZMHZ0	2025-08-27 17:50:01.664385+00	2025-08-28 11:55:03.393+00	2025-08-28 11:55:03.392+00
\.


--
-- Data for Name: shipping_option_rule; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.shipping_option_rule (id, attribute, operator, value, shipping_option_id, created_at, updated_at, deleted_at) FROM stdin;
sorul_01K3QSZRVPJE7H7HCQQAP7K1HM	is_return	eq	"false"	so_01K3QSZRVZ78AQC2KZRCS6GFBR	2025-08-28 07:41:29.858+00	2025-08-28 07:41:29.858+00	\N
sorul_01K3QSZRVY6SQTWSH8VCVESP3G	enabled_in_store	eq	"true"	so_01K3QSZRVZ78AQC2KZRCS6GFBR	2025-08-28 07:41:29.859+00	2025-08-28 07:41:29.859+00	\N
sorul_01K3K0J8XJ8JHFASSAE2B3H9ZZ	is_return	eq	"false"	so_01K3K0J8XND6KKYMEJ6C6M2X8C	2025-08-26 11:00:15.417+00	2025-08-28 11:55:03.192+00	2025-08-28 11:55:03.082+00
sorul_01K3K0J8XJ1Y6AV9C1CJYS62C0	enabled_in_store	eq	"true"	so_01K3K0J8XND6KKYMEJ6C6M2X8C	2025-08-26 11:00:15.417+00	2025-08-28 11:55:03.201+00	2025-08-28 11:55:03.082+00
sorul_01K3K0GAE3P9G4WEGNJM2WMD42	is_return	eq	"false"	so_01K3K0GAE53B8WTBZ373KG20K4	2025-08-26 10:59:11.444+00	2025-08-28 11:55:03.366+00	2025-08-28 11:55:03.082+00
sorul_01K3K0GAE40Z3BH9PXF2ZWT7ZD	enabled_in_store	eq	"true"	so_01K3K0GAE53B8WTBZ373KG20K4	2025-08-26 10:59:11.445+00	2025-08-28 11:55:03.366+00	2025-08-28 11:55:03.082+00
sorul_01K3K5PSN9DDHV3A9BFG9JX1C2	is_return	eq	"false"	so_01K3K5PSNBHEQ2Z73JPSF6KYFK	2025-08-26 12:30:06.52+00	2025-08-28 11:55:03.357+00	2025-08-28 11:55:03.082+00
sorul_01K3K5PSNATC5Q1ZZMC9NKG5ET	enabled_in_store	eq	"true"	so_01K3K5PSNBHEQ2Z73JPSF6KYFK	2025-08-26 12:30:06.52+00	2025-08-28 11:55:03.357+00	2025-08-28 11:55:03.082+00
sorul_01K3K5SDB90YF9XBT7MDYVYYS2	is_return	eq	"true"	so_01K3K5SDBBS9WJBY8CCVTP18EN	2025-08-26 12:31:32.206+00	2025-08-28 11:55:03.364+00	2025-08-28 11:55:03.082+00
sorul_01K3K5SDBA7MWVKEBYPPMBY879	enabled_in_store	eq	"true"	so_01K3K5SDBBS9WJBY8CCVTP18EN	2025-08-26 12:31:32.206+00	2025-08-28 11:55:03.365+00	2025-08-28 11:55:03.082+00
sorul_01K3PAD9DQ17DS7XYSE8EGFGXH	is_return	eq	"false"	so_01K3PAD9DT4A3Q7YZKHE4VKX0A	2025-08-27 17:50:01.179+00	2025-08-28 11:55:03.365+00	2025-08-28 11:55:03.082+00
sorul_01K3PAD9DS70NTBWHE86TGBFJ8	enabled_in_store	eq	"true"	so_01K3PAD9DT4A3Q7YZKHE4VKX0A	2025-08-27 17:50:01.18+00	2025-08-28 11:55:03.365+00	2025-08-28 11:55:03.082+00
\.


--
-- Data for Name: shipping_option_type; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.shipping_option_type (id, label, description, code, created_at, updated_at, deleted_at) FROM stdin;
sotype_01K3QSZRVNCHC7D1Q9EYHYD9S6	Type label	Type description	type-code	2025-08-28 07:41:29.857+00	2025-08-28 07:41:29.857+00	\N
sotype_01K3K0J8X54975QR624HQ9TXFH	Type label	Type description	type-code	2025-08-26 11:00:15.416+00	2025-08-28 11:55:03.192+00	2025-08-28 11:55:03.082+00
sotype_01K3K0GADMXPS44CP385YWQ91K	Type label	Type description	type-code	2025-08-26 10:59:11.442+00	2025-08-28 11:55:03.366+00	2025-08-28 11:55:03.082+00
sotype_01K3K5PSN8KVHZDYEACRV850CD	Type label	Type description	type-code	2025-08-26 12:30:06.509+00	2025-08-28 11:55:03.357+00	2025-08-28 11:55:03.082+00
sotype_01K3K5SDAXNDRGR6RE5YN4WKYJ	Type label	Type description	type-code	2025-08-26 12:31:32.205+00	2025-08-28 11:55:03.363+00	2025-08-28 11:55:03.082+00
sotype_01K3PAD9DPXS3DGAST54CDM53G	Type label	Type description	type-code	2025-08-27 17:50:01.163+00	2025-08-28 11:55:03.365+00	2025-08-28 11:55:03.082+00
\.


--
-- Data for Name: shipping_profile; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.shipping_profile (id, name, type, metadata, created_at, updated_at, deleted_at) FROM stdin;
sp_01K3R3VN0XQDFKZ485F8BPD89N	Digital Goods	default	\N	2025-08-28 10:34:00.608+00	2025-08-28 10:34:00.608+00	\N
sp_01K3JWX5RNJXZ6ESD5Z1B18S5R	Default Shipping Profile	default	\N	2025-08-26 09:56:18.33+00	2025-09-02 13:19:52.485+00	2025-09-02 13:19:52.484+00
\.


--
-- Data for Name: stock_location; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.stock_location (id, created_at, updated_at, deleted_at, name, address_id, metadata) FROM stdin;
sloc_01K3JWY0ZWFTT6BDDS9221S2BP	2025-08-26 09:56:46.206+00	2025-08-26 10:51:47.193+00	2025-08-26 10:51:47.18+00	Primary Warehouse	laddr_01K3JWY0ZVNEJR9WBMYXXBH7MG	\N
sloc_01K3PR2QEWVGNACAR5VHNKVRHV	2025-08-27 21:48:55.133+00	2025-08-27 21:48:55.133+00	\N	Digital Warehouse	laddr_01K3PR2QESN99HN27SHVDQMEFG	\N
sloc_01K3K05692RQ29DA6P54F5XCK1	2025-08-26 10:53:06.729+00	2025-08-28 11:55:02.982+00	2025-08-28 11:55:02.972+00	Warszawa gold	laddr_01K3K0568R3NTS5W9BPW4NMWKT	\N
\.


--
-- Data for Name: stock_location_address; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.stock_location_address (id, created_at, updated_at, deleted_at, address_1, address_2, company, city, country_code, phone, province, postal_code, metadata) FROM stdin;
laddr_01K3JWY0ZVNEJR9WBMYXXBH7MG	2025-08-26 09:56:46.205+00	2025-08-26 10:51:47.24+00	2025-08-26 10:51:47.18+00	Frankfurt Warehouse	\N	\N	Frankfurt	de	\N	\N	60311	\N
laddr_01K3PR2QESN99HN27SHVDQMEFG	2025-08-27 21:48:55.133+00	2025-08-27 21:48:55.133+00	\N	Digital Services				de				\N
laddr_01K3K0568R3NTS5W9BPW4NMWKT	2025-08-26 10:53:06.729+00	2025-08-28 11:55:02.997+00	2025-08-28 11:55:02.972+00	Fabryczna, 21	3	Gold currency 	Warsaw 	pl	888435842		40-615	\N
\.


--
-- Data for Name: store; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.store (id, name, default_sales_channel_id, default_region_id, default_location_id, metadata, created_at, updated_at, deleted_at) FROM stdin;
store_01K3JWY0P6HV36VB1PJSQ594N6	Gaming Store	sc_01K46G3KYFRCFRS9855X7DB68V	reg_01K3JZWG37V3F73P9FS34RHM1S	sloc_01K3PR2QEWVGNACAR5VHNKVRHV	\N	2025-08-26 09:56:45.88982+00	2025-08-26 09:56:45.88982+00	\N
\.


--
-- Data for Name: store_currency; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.store_currency (id, currency_code, is_default, store_id, created_at, updated_at, deleted_at) FROM stdin;
stocur_01K46GK0XW8HPFZEMYGKAZJBY4	eur	t	store_01K3JWY0P6HV36VB1PJSQ594N6	2025-09-03 00:45:51.413963+00	2025-09-03 00:45:51.413963+00	\N
stocur_01K46GK0XWB41W63X3XP03EMD3	usd	f	store_01K3JWY0P6HV36VB1PJSQ594N6	2025-09-03 00:45:51.413963+00	2025-09-03 00:45:51.413963+00	\N
\.


--
-- Data for Name: tax_provider; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.tax_provider (id, is_enabled, created_at, updated_at, deleted_at) FROM stdin;
tp_system	t	2025-08-26 09:56:10.458+00	2025-08-26 09:56:10.458+00	\N
\.


--
-- Data for Name: tax_rate; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.tax_rate (id, rate, code, name, is_default, is_combinable, tax_region_id, metadata, created_at, updated_at, created_by, deleted_at) FROM stdin;
txr_01K3JZZHXQB5C753K7CMFPYBJN	20	1	uk tax	t	f	txreg_01K3JZZHWPF1M17YZVNBVNFC6Y	\N	2025-08-26 10:50:02.042+00	2025-08-27 22:11:50.661+00	user_01K3JX0JQSR29KEEDQWSS9Z8V2	2025-08-27 22:11:50.642+00
\.


--
-- Data for Name: tax_rate_rule; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.tax_rate_rule (id, tax_rate_id, reference_id, reference, metadata, created_at, updated_at, created_by, deleted_at) FROM stdin;
\.


--
-- Data for Name: tax_region; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.tax_region (id, provider_id, country_code, province_code, parent_id, metadata, created_at, updated_at, created_by, deleted_at) FROM stdin;
txreg_01K3JZZHWPF1M17YZVNBVNFC6Y	tp_system	gb	\N	\N	\N	2025-08-26 10:50:02.007+00	2025-08-27 22:11:50.644+00	user_01K3JX0JQSR29KEEDQWSS9Z8V2	2025-08-27 22:11:50.642+00
\.


--
-- Data for Name: user; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public."user" (id, first_name, last_name, email, avatar_url, metadata, created_at, updated_at, deleted_at) FROM stdin;
user_01K3JX0JQSR29KEEDQWSS9Z8V2	\N	\N	admin@test.com	\N	\N	2025-08-26 09:58:09.914+00	2025-08-26 09:58:09.914+00	\N
user_01K4651FWB7DQKNKD5ZFKBDW0C	\N	\N	influencer@test.com	\N	\N	2025-09-02 21:24:02.572+00	2025-09-02 21:24:02.572+00	\N
\.


--
-- Data for Name: workflow_execution; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.workflow_execution (id, workflow_id, transaction_id, execution, context, state, created_at, updated_at, deleted_at, retention_time, run_id) FROM stdin;
wf_exec_01K46A96YNKWDQH40ECD06523C	complete-cart	cart_01K469MYXP3N5C7HQYSXY9ZBMY	{"runId": "01K46A96XYXRCE01BB8F96EBQK", "state": "done", "steps": {"_root": {"id": "_root", "next": ["_root.acquire-lock-step"]}, "_root.acquire-lock-step": {"id": "_root.acquire-lock-step", "next": ["_root.acquire-lock-step.use-query-graph-step"], "uuid": "01K469GCYF45JMSWCK01KC5AHW", "depth": 1, "invoke": {"state": "done", "status": "ok"}, "attempts": 1, "failures": 0, "startedAt": 1756853738492, "compensate": {"state": "dormant", "status": "idle"}, "definition": {"uuid": "01K469GCYF45JMSWCK01KC5AHW", "action": "acquire-lock-step", "noCompensation": false}, "stepFailed": false, "lastAttempt": 1756853738492, "saveResponse": true}, "_root.acquire-lock-step.use-query-graph-step": {"id": "_root.acquire-lock-step.use-query-graph-step", "next": ["_root.acquire-lock-step.use-query-graph-step.cart-query"], "uuid": "01K469GCYGEF7EV17K5B87N14M", "depth": 2, "invoke": {"state": "done", "status": "ok"}, "attempts": 1, "failures": 0, "startedAt": 1756853738515, "compensate": {"state": "dormant", "status": "idle"}, "definition": {"uuid": "01K469GCYGEF7EV17K5B87N14M", "action": "use-query-graph-step", "noCompensation": true}, "stepFailed": false, "lastAttempt": 1756853738515, "saveResponse": true}, "_root.acquire-lock-step.use-query-graph-step.cart-query": {"id": "_root.acquire-lock-step.use-query-graph-step.cart-query", "next": ["_root.acquire-lock-step.use-query-graph-step.cart-query.validate-cart-payments"], "uuid": "01K469GCYGDJ3ACEKES455DFEF", "depth": 3, "invoke": {"state": "done", "status": "ok"}, "attempts": 1, "failures": 0, "startedAt": 1756853738544, "compensate": {"state": "dormant", "status": "idle"}, "definition": {"name": "cart-query", "uuid": "01K469GCYGDJ3ACEKES455DFEF", "async": false, "action": "cart-query", "noCompensation": true, "compensateAsync": false}, "stepFailed": false, "lastAttempt": 1756853738544, "saveResponse": true}, "_root.acquire-lock-step.use-query-graph-step.cart-query.validate-cart-payments": {"id": "_root.acquire-lock-step.use-query-graph-step.cart-query.validate-cart-payments", "next": ["_root.acquire-lock-step.use-query-graph-step.cart-query.validate-cart-payments.compensate-payment-if-needed"], "uuid": "01K469GCYG2CVMF351R8AYQFC1", "depth": 4, "invoke": {"state": "done", "status": "ok"}, "attempts": 1, "failures": 0, "startedAt": 1756853738658, "compensate": {"state": "dormant", "status": "idle"}, "definition": {"uuid": "01K469GCYG2CVMF351R8AYQFC1", "action": "validate-cart-payments", "noCompensation": true}, "stepFailed": false, "lastAttempt": 1756853738658, "saveResponse": true}, "_root.acquire-lock-step.use-query-graph-step.cart-query.validate-cart-payments.compensate-payment-if-needed": {"id": "_root.acquire-lock-step.use-query-graph-step.cart-query.validate-cart-payments.compensate-payment-if-needed", "next": ["_root.acquire-lock-step.use-query-graph-step.cart-query.validate-cart-payments.compensate-payment-if-needed.validate"], "uuid": "01K469GCYHG245GKT378T4FYYY", "depth": 5, "invoke": {"state": "done", "status": "ok"}, "attempts": 1, "failures": 0, "startedAt": 1756853738695, "compensate": {"state": "dormant", "status": "idle"}, "definition": {"uuid": "01K469GCYHG245GKT378T4FYYY", "action": "compensate-payment-if-needed", "noCompensation": false}, "stepFailed": false, "lastAttempt": 1756853738695, "saveResponse": true}, "_root.acquire-lock-step.use-query-graph-step.cart-query.validate-cart-payments.compensate-payment-if-needed.validate": {"id": "_root.acquire-lock-step.use-query-graph-step.cart-query.validate-cart-payments.compensate-payment-if-needed.validate", "next": ["_root.acquire-lock-step.use-query-graph-step.cart-query.validate-cart-payments.compensate-payment-if-needed.validate.shipping-options-query"], "uuid": "01K469GCYHXJK3K976RD8G1RVF", "depth": 6, "invoke": {"state": "done", "status": "ok"}, "attempts": 1, "failures": 0, "startedAt": 1756853738720, "compensate": {"state": "dormant", "status": "idle"}, "definition": {"uuid": "01K469GCYHXJK3K976RD8G1RVF", "action": "validate", "noCompensation": false}, "stepFailed": false, "lastAttempt": 1756853738720, "saveResponse": true}, "_root.acquire-lock-step.use-query-graph-step.cart-query.validate-cart-payments.compensate-payment-if-needed.validate.shipping-options-query": {"id": "_root.acquire-lock-step.use-query-graph-step.cart-query.validate-cart-payments.compensate-payment-if-needed.validate.shipping-options-query", "next": ["_root.acquire-lock-step.use-query-graph-step.cart-query.validate-cart-payments.compensate-payment-if-needed.validate.shipping-options-query.validate-shipping"], "uuid": "01K469GCYH1XW1ZHN2PKWS30YF", "depth": 7, "invoke": {"state": "done", "status": "ok"}, "attempts": 1, "failures": 0, "startedAt": 1756853738792, "compensate": {"state": "dormant", "status": "idle"}, "definition": {"name": "shipping-options-query", "uuid": "01K469GCYH1XW1ZHN2PKWS30YF", "async": false, "action": "shipping-options-query", "noCompensation": true, "compensateAsync": false}, "stepFailed": false, "lastAttempt": 1756853738792, "saveResponse": true}, "_root.acquire-lock-step.use-query-graph-step.cart-query.validate-cart-payments.compensate-payment-if-needed.validate.shipping-options-query.validate-shipping": {"id": "_root.acquire-lock-step.use-query-graph-step.cart-query.validate-cart-payments.compensate-payment-if-needed.validate.shipping-options-query.validate-shipping", "next": ["_root.acquire-lock-step.use-query-graph-step.cart-query.validate-cart-payments.compensate-payment-if-needed.validate.shipping-options-query.validate-shipping.create-orders"], "uuid": "01K469GCYJVY3QR5TZJ1HZ6ES2", "depth": 8, "invoke": {"state": "done", "status": "ok"}, "attempts": 1, "failures": 0, "startedAt": 1756853738837, "compensate": {"state": "dormant", "status": "idle"}, "definition": {"uuid": "01K469GCYJVY3QR5TZJ1HZ6ES2", "action": "validate-shipping", "noCompensation": true}, "stepFailed": false, "lastAttempt": 1756853738837, "saveResponse": true}, "_root.acquire-lock-step.use-query-graph-step.cart-query.validate-cart-payments.compensate-payment-if-needed.validate.shipping-options-query.validate-shipping.create-orders": {"id": "_root.acquire-lock-step.use-query-graph-step.cart-query.validate-cart-payments.compensate-payment-if-needed.validate.shipping-options-query.validate-shipping.create-orders", "next": ["_root.acquire-lock-step.use-query-graph-step.cart-query.validate-cart-payments.compensate-payment-if-needed.validate.shipping-options-query.validate-shipping.create-orders.create-remote-links", "_root.acquire-lock-step.use-query-graph-step.cart-query.validate-cart-payments.compensate-payment-if-needed.validate.shipping-options-query.validate-shipping.create-orders.update-carts", "_root.acquire-lock-step.use-query-graph-step.cart-query.validate-cart-payments.compensate-payment-if-needed.validate.shipping-options-query.validate-shipping.create-orders.reserve-inventory-step", "_root.acquire-lock-step.use-query-graph-step.cart-query.validate-cart-payments.compensate-payment-if-needed.validate.shipping-options-query.validate-shipping.create-orders.register-usage", "_root.acquire-lock-step.use-query-graph-step.cart-query.validate-cart-payments.compensate-payment-if-needed.validate.shipping-options-query.validate-shipping.create-orders.emit-event-step"], "uuid": "01K469GCYJAZJ24GZ4VYY97XMR", "depth": 9, "invoke": {"state": "done", "status": "ok"}, "attempts": 1, "failures": 0, "startedAt": 1756853738883, "compensate": {"state": "dormant", "status": "idle"}, "definition": {"uuid": "01K469GCYJAZJ24GZ4VYY97XMR", "action": "create-orders", "noCompensation": false}, "stepFailed": false, "lastAttempt": 1756853738883, "saveResponse": true}, "_root.acquire-lock-step.use-query-graph-step.cart-query.validate-cart-payments.compensate-payment-if-needed.validate.shipping-options-query.validate-shipping.create-orders.update-carts": {"id": "_root.acquire-lock-step.use-query-graph-step.cart-query.validate-cart-payments.compensate-payment-if-needed.validate.shipping-options-query.validate-shipping.create-orders.update-carts", "next": [], "uuid": "01K469GCYMYJ4KCMYC21TJXKGT", "depth": 10, "invoke": {"state": "done", "status": "ok"}, "attempts": 1, "failures": 0, "startedAt": 1756853739020, "compensate": {"state": "dormant", "status": "idle"}, "definition": {"uuid": "01K469GCYMYJ4KCMYC21TJXKGT", "action": "update-carts", "noCompensation": false}, "stepFailed": false, "lastAttempt": 1756853739020, "saveResponse": true}, "_root.acquire-lock-step.use-query-graph-step.cart-query.validate-cart-payments.compensate-payment-if-needed.validate.shipping-options-query.validate-shipping.create-orders.register-usage": {"id": "_root.acquire-lock-step.use-query-graph-step.cart-query.validate-cart-payments.compensate-payment-if-needed.validate.shipping-options-query.validate-shipping.create-orders.register-usage", "next": [], "uuid": "01K469GCYM0Y9RQZTQV62VR9DV", "depth": 10, "invoke": {"state": "done", "status": "ok"}, "attempts": 1, "failures": 0, "startedAt": 1756853739020, "compensate": {"state": "dormant", "status": "idle"}, "definition": {"uuid": "01K469GCYM0Y9RQZTQV62VR9DV", "action": "register-usage", "noCompensation": false}, "stepFailed": false, "lastAttempt": 1756853739020, "saveResponse": true}, "_root.acquire-lock-step.use-query-graph-step.cart-query.validate-cart-payments.compensate-payment-if-needed.validate.shipping-options-query.validate-shipping.create-orders.emit-event-step": {"id": "_root.acquire-lock-step.use-query-graph-step.cart-query.validate-cart-payments.compensate-payment-if-needed.validate.shipping-options-query.validate-shipping.create-orders.emit-event-step", "next": ["_root.acquire-lock-step.use-query-graph-step.cart-query.validate-cart-payments.compensate-payment-if-needed.validate.shipping-options-query.validate-shipping.create-orders.emit-event-step.beforePaymentAuthorization"], "uuid": "01K469GCYMHWNKHKFBWK5G0S26", "depth": 10, "invoke": {"state": "done", "status": "ok"}, "attempts": 1, "failures": 0, "startedAt": 1756853739020, "compensate": {"state": "dormant", "status": "idle"}, "definition": {"uuid": "01K469GCYMHWNKHKFBWK5G0S26", "action": "emit-event-step", "noCompensation": false}, "stepFailed": false, "lastAttempt": 1756853739020, "saveResponse": true}, "_root.acquire-lock-step.use-query-graph-step.cart-query.validate-cart-payments.compensate-payment-if-needed.validate.shipping-options-query.validate-shipping.create-orders.create-remote-links": {"id": "_root.acquire-lock-step.use-query-graph-step.cart-query.validate-cart-payments.compensate-payment-if-needed.validate.shipping-options-query.validate-shipping.create-orders.create-remote-links", "next": [], "uuid": "01K469GCYKMT599B8RBGBPPH7R", "depth": 10, "invoke": {"state": "done", "status": "ok"}, "attempts": 1, "failures": 0, "startedAt": 1756853739020, "compensate": {"state": "dormant", "status": "idle"}, "definition": {"uuid": "01K469GCYKMT599B8RBGBPPH7R", "action": "create-remote-links", "noCompensation": false}, "stepFailed": false, "lastAttempt": 1756853739020, "saveResponse": true}, "_root.acquire-lock-step.use-query-graph-step.cart-query.validate-cart-payments.compensate-payment-if-needed.validate.shipping-options-query.validate-shipping.create-orders.reserve-inventory-step": {"id": "_root.acquire-lock-step.use-query-graph-step.cart-query.validate-cart-payments.compensate-payment-if-needed.validate.shipping-options-query.validate-shipping.create-orders.reserve-inventory-step", "next": [], "uuid": "01K469GCYMMSP5WR8CM1RNZFQK", "depth": 10, "invoke": {"state": "done", "status": "ok"}, "attempts": 1, "failures": 0, "startedAt": 1756853739020, "compensate": {"state": "dormant", "status": "idle"}, "definition": {"uuid": "01K469GCYMMSP5WR8CM1RNZFQK", "action": "reserve-inventory-step", "noCompensation": false}, "stepFailed": false, "lastAttempt": 1756853739020, "saveResponse": true}, "_root.acquire-lock-step.use-query-graph-step.cart-query.validate-cart-payments.compensate-payment-if-needed.validate.shipping-options-query.validate-shipping.create-orders.emit-event-step.beforePaymentAuthorization": {"id": "_root.acquire-lock-step.use-query-graph-step.cart-query.validate-cart-payments.compensate-payment-if-needed.validate.shipping-options-query.validate-shipping.create-orders.emit-event-step.beforePaymentAuthorization", "next": ["_root.acquire-lock-step.use-query-graph-step.cart-query.validate-cart-payments.compensate-payment-if-needed.validate.shipping-options-query.validate-shipping.create-orders.emit-event-step.beforePaymentAuthorization.authorize-payment-session-step"], "uuid": "01K469GCYN3G7XB2PAH60T2K06", "depth": 11, "invoke": {"state": "done", "status": "ok"}, "attempts": 1, "failures": 0, "startedAt": 1756853739145, "compensate": {"state": "dormant", "status": "idle"}, "definition": {"uuid": "01K469GCYN3G7XB2PAH60T2K06", "action": "beforePaymentAuthorization", "noCompensation": false}, "stepFailed": false, "lastAttempt": 1756853739145, "saveResponse": true}, "_root.acquire-lock-step.use-query-graph-step.cart-query.validate-cart-payments.compensate-payment-if-needed.validate.shipping-options-query.validate-shipping.create-orders.emit-event-step.beforePaymentAuthorization.authorize-payment-session-step": {"id": "_root.acquire-lock-step.use-query-graph-step.cart-query.validate-cart-payments.compensate-payment-if-needed.validate.shipping-options-query.validate-shipping.create-orders.emit-event-step.beforePaymentAuthorization.authorize-payment-session-step", "next": ["_root.acquire-lock-step.use-query-graph-step.cart-query.validate-cart-payments.compensate-payment-if-needed.validate.shipping-options-query.validate-shipping.create-orders.emit-event-step.beforePaymentAuthorization.authorize-payment-session-step.add-order-transaction"], "uuid": "01K469GCYNTKX44Y5A6MGT7BGZ", "depth": 12, "invoke": {"state": "done", "status": "ok"}, "attempts": 1, "failures": 0, "startedAt": 1756853739178, "compensate": {"state": "dormant", "status": "idle"}, "definition": {"uuid": "01K469GCYNTKX44Y5A6MGT7BGZ", "action": "authorize-payment-session-step", "noCompensation": false}, "stepFailed": false, "lastAttempt": 1756853739178, "saveResponse": true}, "_root.acquire-lock-step.use-query-graph-step.cart-query.validate-cart-payments.compensate-payment-if-needed.validate.shipping-options-query.validate-shipping.create-orders.emit-event-step.beforePaymentAuthorization.authorize-payment-session-step.add-order-transaction": {"id": "_root.acquire-lock-step.use-query-graph-step.cart-query.validate-cart-payments.compensate-payment-if-needed.validate.shipping-options-query.validate-shipping.create-orders.emit-event-step.beforePaymentAuthorization.authorize-payment-session-step.add-order-transaction", "next": ["_root.acquire-lock-step.use-query-graph-step.cart-query.validate-cart-payments.compensate-payment-if-needed.validate.shipping-options-query.validate-shipping.create-orders.emit-event-step.beforePaymentAuthorization.authorize-payment-session-step.add-order-transaction.orderCreated"], "uuid": "01K469GCYPDWZ3GYVM87WNTS13", "depth": 13, "invoke": {"state": "done", "status": "ok"}, "attempts": 1, "failures": 0, "startedAt": 1756853739388, "compensate": {"state": "dormant", "status": "idle"}, "definition": {"uuid": "01K469GCYPDWZ3GYVM87WNTS13", "action": "add-order-transaction", "noCompensation": false}, "stepFailed": false, "lastAttempt": 1756853739388, "saveResponse": true}, "_root.acquire-lock-step.use-query-graph-step.cart-query.validate-cart-payments.compensate-payment-if-needed.validate.shipping-options-query.validate-shipping.create-orders.emit-event-step.beforePaymentAuthorization.authorize-payment-session-step.add-order-transaction.orderCreated": {"id": "_root.acquire-lock-step.use-query-graph-step.cart-query.validate-cart-payments.compensate-payment-if-needed.validate.shipping-options-query.validate-shipping.create-orders.emit-event-step.beforePaymentAuthorization.authorize-payment-session-step.add-order-transaction.orderCreated", "next": ["_root.acquire-lock-step.use-query-graph-step.cart-query.validate-cart-payments.compensate-payment-if-needed.validate.shipping-options-query.validate-shipping.create-orders.emit-event-step.beforePaymentAuthorization.authorize-payment-session-step.add-order-transaction.orderCreated.create-order"], "uuid": "01K469GCYQPEKW4CFA17DBMG78", "depth": 14, "invoke": {"state": "done", "status": "ok"}, "attempts": 1, "failures": 0, "startedAt": 1756853739423, "compensate": {"state": "dormant", "status": "idle"}, "definition": {"uuid": "01K469GCYQPEKW4CFA17DBMG78", "action": "orderCreated", "noCompensation": false}, "stepFailed": false, "lastAttempt": 1756853739423, "saveResponse": true}, "_root.acquire-lock-step.use-query-graph-step.cart-query.validate-cart-payments.compensate-payment-if-needed.validate.shipping-options-query.validate-shipping.create-orders.emit-event-step.beforePaymentAuthorization.authorize-payment-session-step.add-order-transaction.orderCreated.create-order": {"id": "_root.acquire-lock-step.use-query-graph-step.cart-query.validate-cart-payments.compensate-payment-if-needed.validate.shipping-options-query.validate-shipping.create-orders.emit-event-step.beforePaymentAuthorization.authorize-payment-session-step.add-order-transaction.orderCreated.create-order", "next": ["_root.acquire-lock-step.use-query-graph-step.cart-query.validate-cart-payments.compensate-payment-if-needed.validate.shipping-options-query.validate-shipping.create-orders.emit-event-step.beforePaymentAuthorization.authorize-payment-session-step.add-order-transaction.orderCreated.create-order.release-lock-step"], "uuid": "01K469GCYQAJ2J8AN4TB9ZNGFJ", "depth": 15, "invoke": {"state": "done", "status": "ok"}, "attempts": 1, "failures": 0, "startedAt": 1756853739453, "compensate": {"state": "dormant", "status": "idle"}, "definition": {"uuid": "01K469GCYQAJ2J8AN4TB9ZNGFJ", "action": "create-order", "noCompensation": true}, "stepFailed": false, "lastAttempt": 1756853739453, "saveResponse": true}, "_root.acquire-lock-step.use-query-graph-step.cart-query.validate-cart-payments.compensate-payment-if-needed.validate.shipping-options-query.validate-shipping.create-orders.emit-event-step.beforePaymentAuthorization.authorize-payment-session-step.add-order-transaction.orderCreated.create-order.release-lock-step": {"id": "_root.acquire-lock-step.use-query-graph-step.cart-query.validate-cart-payments.compensate-payment-if-needed.validate.shipping-options-query.validate-shipping.create-orders.emit-event-step.beforePaymentAuthorization.authorize-payment-session-step.add-order-transaction.orderCreated.create-order.release-lock-step", "next": [], "uuid": "01K469GCYQK9MK4ZRSJNBVDNJF", "depth": 16, "invoke": {"state": "done", "status": "ok"}, "attempts": 1, "failures": 0, "startedAt": 1756853739492, "compensate": {"state": "dormant", "status": "idle"}, "definition": {"uuid": "01K469GCYQK9MK4ZRSJNBVDNJF", "action": "release-lock-step", "noCompensation": true}, "stepFailed": false, "lastAttempt": 1756853739492, "saveResponse": true}}, "modelId": "complete-cart", "options": {"name": "complete-cart", "store": true, "idempotent": false, "retentionTime": 259200}, "metadata": {"sourcePath": "/server/node_modules/@medusajs/core-flows/dist/cart/workflows/complete-cart.js", "eventGroupId": "01K46A96TNKD67C9T1BVEEEGX3"}, "startedAt": 1756853738473, "definition": {"next": {"next": {"name": "cart-query", "next": {"next": {"next": {"next": {"name": "shipping-options-query", "next": {"next": {"next": [{"uuid": "01K469GCYKMT599B8RBGBPPH7R", "action": "create-remote-links", "noCompensation": false}, {"uuid": "01K469GCYMYJ4KCMYC21TJXKGT", "action": "update-carts", "noCompensation": false}, {"uuid": "01K469GCYMMSP5WR8CM1RNZFQK", "action": "reserve-inventory-step", "noCompensation": false}, {"uuid": "01K469GCYM0Y9RQZTQV62VR9DV", "action": "register-usage", "noCompensation": false}, {"next": {"next": {"next": {"next": {"next": {"next": {"uuid": "01K469GCYQK9MK4ZRSJNBVDNJF", "action": "release-lock-step", "noCompensation": true}, "uuid": "01K469GCYQAJ2J8AN4TB9ZNGFJ", "action": "create-order", "noCompensation": true}, "uuid": "01K469GCYQPEKW4CFA17DBMG78", "action": "orderCreated", "noCompensation": false}, "uuid": "01K469GCYPDWZ3GYVM87WNTS13", "action": "add-order-transaction", "noCompensation": false}, "uuid": "01K469GCYNTKX44Y5A6MGT7BGZ", "action": "authorize-payment-session-step", "noCompensation": false}, "uuid": "01K469GCYN3G7XB2PAH60T2K06", "action": "beforePaymentAuthorization", "noCompensation": false}, "uuid": "01K469GCYMHWNKHKFBWK5G0S26", "action": "emit-event-step", "noCompensation": false}], "uuid": "01K469GCYJAZJ24GZ4VYY97XMR", "action": "create-orders", "noCompensation": false}, "uuid": "01K469GCYJVY3QR5TZJ1HZ6ES2", "action": "validate-shipping", "noCompensation": true}, "uuid": "01K469GCYH1XW1ZHN2PKWS30YF", "async": false, "action": "shipping-options-query", "noCompensation": true, "compensateAsync": false}, "uuid": "01K469GCYHXJK3K976RD8G1RVF", "action": "validate", "noCompensation": false}, "uuid": "01K469GCYHG245GKT378T4FYYY", "action": "compensate-payment-if-needed", "noCompensation": false}, "uuid": "01K469GCYG2CVMF351R8AYQFC1", "action": "validate-cart-payments", "noCompensation": true}, "uuid": "01K469GCYGDJ3ACEKES455DFEF", "async": false, "action": "cart-query", "noCompensation": true, "compensateAsync": false}, "uuid": "01K469GCYGEF7EV17K5B87N14M", "action": "use-query-graph-step", "noCompensation": true}, "uuid": "01K469GCYF45JMSWCK01KC5AHW", "action": "acquire-lock-step", "noCompensation": false}, "timedOutAt": null, "hasAsyncSteps": false, "transactionId": "cart_01K469MYXP3N5C7HQYSXY9ZBMY", "hasFailedSteps": false, "hasSkippedSteps": false, "hasWaitingSteps": false, "hasRevertedSteps": false, "hasSkippedOnFailureSteps": false}	{"data": {"invoke": {"validate": {"__type": "Symbol(WorkflowWorkflowData)", "output": {"__type": "Symbol(WorkflowStepResponse)"}}, "cart-query": {"__type": "Symbol(WorkflowWorkflowData)", "output": {"__type": "Symbol(WorkflowStepResponse)", "output": {"id": "cart_01K469MYXP3N5C7HQYSXY9ZBMY", "email": "test@gmail.com", "items": [{"id": "cali_01K46A300JTNAB0SXK4JTKW17H", "title": "WOW Retail", "total": 500, "cart_id": "cart_01K469MYXP3N5C7HQYSXY9ZBMY", "variant": {"id": "variant_01K45B65SXYJNF4Q8CXWF43RSQ", "product": {"id": "prod_01K45B60NB35W28N7FDKDVPCQW", "is_giftcard": false, "shipping_profile": {"id": "sp_01K3R3VN0XQDFKZ485F8BPD89N"}}, "product_id": "prod_01K45B60NB35W28N7FDKDVPCQW", "allow_backorder": false, "inventory_items": [{"inventory": {"id": "iitem_01K45B66R0X5T9T5VTVEQR80JB", "location_levels": [{"location_id": "sloc_01K3PR2QEWVGNACAR5VHNKVRHV", "stock_locations": [{"id": "sloc_01K3PR2QEWVGNACAR5VHNKVRHV", "name": "Digital Warehouse", "sales_channels": [{"id": "sc_01K45M8PV28V92Q48QMENCQ4W6", "name": "test"}]}], "stocked_quantity": 10000000, "reserved_quantity": 0, "raw_stocked_quantity": {"value": "10000000", "precision": 20}, "raw_reserved_quantity": {"value": "0", "precision": 20}}], "requires_shipping": true}, "variant_id": "variant_01K45B65SXYJNF4Q8CXWF43RSQ", "inventory_item_id": "iitem_01K45B66R0X5T9T5VTVEQR80JB", "required_quantity": 1}], "manage_inventory": true}, "metadata": {}, "quantity": 10000, "subtitle": "PC / US / Alliance", "subtotal": 500, "raw_total": {"value": "500", "precision": 20}, "tax_lines": [], "tax_total": 0, "thumbnail": "http://localhost:9000/static/1756821126717-Gemini_Generated_Image_74qxcs74qxcs74qx.png", "created_at": "2025-09-02T22:52:14.739Z", "deleted_at": null, "product_id": "prod_01K45B60NB35W28N7FDKDVPCQW", "unit_price": 0.05, "updated_at": "2025-09-02T22:52:39.388Z", "variant_id": "variant_01K45B65SXYJNF4Q8CXWF43RSQ", "adjustments": [], "is_giftcard": false, "variant_sku": null, "product_type": "Gaming currencies", "raw_subtotal": {"value": "500", "precision": 20}, "product_title": "WOW Retail", "raw_tax_total": {"value": "0", "precision": 20}, "variant_title": "PC / US / Alliance", "discount_total": 0, "original_total": 500, "product_handle": "wow-retail", "raw_unit_price": {"value": "0.05", "precision": 20}, "is_custom_price": false, "is_discountable": true, "product_type_id": "ptyp_01K45964852NXR1ZB5VZNYKMAK", "variant_barcode": null, "is_tax_inclusive": true, "product_subtitle": "", "discount_subtotal": 0, "requires_shipping": true, "discount_tax_total": 0, "original_tax_total": 0, "product_collection": "WoW", "raw_discount_total": {"value": "0", "precision": 20}, "raw_original_total": {"value": "500", "precision": 20}, "product_description": "", "compare_at_unit_price": null, "raw_discount_subtotal": {"value": "0", "precision": 20}, "variant_option_values": null, "raw_discount_tax_total": {"value": "0", "precision": 20}, "raw_original_tax_total": {"value": "0", "precision": 20}, "raw_compare_at_unit_price": null}], "total": 500, "region": {"id": "reg_01K3PSBQ648NC2JHPKNC9NZ9Q8", "name": "US", "metadata": null, "created_at": "2025-08-27T22:11:18.413Z", "deleted_at": null, "updated_at": "2025-08-27T22:11:18.413Z", "currency_code": "usd", "automatic_taxes": true}, "customer": {"id": "cus_01K469QSHB3M9JP8JHDFXBD9NY", "email": "test@gmail.com", "phone": null, "metadata": null, "last_name": "tset", "created_at": "2025-09-02T22:46:07.661Z", "created_by": null, "deleted_at": null, "first_name": "test", "updated_at": "2025-09-02T22:46:07.661Z", "has_account": true, "company_name": "test"}, "metadata": {}, "subtotal": 500, "raw_total": {"value": "500", "precision": 20}, "region_id": "reg_01K3PSBQ648NC2JHPKNC9NZ9Q8", "tax_total": 0, "created_at": "2025-09-02T22:44:34.880Z", "item_total": 500, "updated_at": "2025-09-02T22:54:10.544Z", "customer_id": "cus_01K469QSHB3M9JP8JHDFXBD9NY", "completed_at": null, "credit_lines": [], "raw_subtotal": {"value": "500", "precision": 20}, "currency_code": "usd", "item_subtotal": 500, "raw_tax_total": {"value": "0", "precision": 20}, "discount_total": 0, "item_tax_total": 0, "original_total": 500, "raw_item_total": {"value": "500", "precision": 20}, "shipping_total": 0, "billing_address": {"id": "caaddr_01K46A6H3FY2SFGQVXMZ60GWXH", "city": "test", "phone": "1234567890", "company": "test", "metadata": null, "province": "test", "address_1": "test", "address_2": "", "last_name": "test", "created_at": "2025-09-02T22:54:10.544Z", "deleted_at": null, "first_name": "test", "updated_at": "2025-09-02T22:54:10.544Z", "customer_id": null, "postal_code": "12345", "country_code": "us"}, "sales_channel_id": "sc_01K45M8PV28V92Q48QMENCQ4W6", "shipping_address": {"id": "caaddr_01K46A4VFHW4VCMKV6P60GY484", "city": "test", "phone": "1234567890", "company": "test", "metadata": null, "province": "test", "address_1": "test", "address_2": "", "last_name": "test", "created_at": "2025-09-02T22:53:15.635Z", "deleted_at": null, "first_name": "test", "updated_at": "2025-09-02T22:53:15.635Z", "customer_id": null, "postal_code": "12345", "country_code": "us"}, "shipping_methods": [{"id": "casm_01K46A6MBK1KH7NJVXPWY5R77J", "data": {}, "name": " Instant Delivery", "total": 0, "amount": 0, "cart_id": "cart_01K469MYXP3N5C7HQYSXY9ZBMY", "metadata": null, "subtotal": 0, "raw_total": {"value": "0", "precision": 20}, "tax_lines": [], "tax_total": 0, "created_at": "2025-09-02T22:54:13.876Z", "deleted_at": null, "raw_amount": {"value": "0", "precision": 20}, "updated_at": "2025-09-02T22:54:13.876Z", "adjustments": [], "description": null, "raw_subtotal": {"value": "0", "precision": 20}, "raw_tax_total": {"value": "0", "precision": 20}, "discount_total": 0, "original_total": 0, "is_tax_inclusive": true, "discount_subtotal": 0, "discount_tax_total": 0, "original_tax_total": 0, "raw_discount_total": {"value": "0", "precision": 20}, "raw_original_total": {"value": "0", "precision": 20}, "shipping_option_id": "so_01K3QSZRVZ78AQC2KZRCS6GFBR", "raw_discount_subtotal": {"value": "0", "precision": 20}, "raw_discount_tax_total": {"value": "0", "precision": 20}, "raw_original_tax_total": {"value": "0", "precision": 20}}], "raw_item_subtotal": {"value": "500", "precision": 20}, "shipping_subtotal": 0, "discount_tax_total": 0, "original_tax_total": 0, "payment_collection": {"id": "pay_col_01K46A7HVP7A53RDGYDKKSQQ6Q", "amount": 500, "status": "not_paid", "metadata": null, "created_at": "2025-09-02T22:54:44.087Z", "deleted_at": null, "raw_amount": {"value": "500", "precision": 20}, "updated_at": "2025-09-02T22:54:44.087Z", "completed_at": null, "currency_code": "usd", "captured_amount": null, "refunded_amount": null, "payment_sessions": [{"id": "payses_01K46A7HYGQYE1SRQFXEJWQ7ZN", "data": {}, "amount": 500, "status": "pending", "context": {"customer": {"id": "cus_01K469QSHB3M9JP8JHDFXBD9NY", "email": "test@gmail.com", "phone": null, "metadata": null, "addresses": [], "last_name": "tset", "first_name": "test", "company_name": "test", "account_holders": []}}, "metadata": null, "created_at": "2025-09-02T22:54:44.176Z", "deleted_at": null, "raw_amount": {"value": "500", "precision": 20}, "updated_at": "2025-09-02T22:54:44.176Z", "provider_id": "pp_system_default", "authorized_at": null, "currency_code": "usd", "payment_collection_id": "pay_col_01K46A7HVP7A53RDGYDKKSQQ6Q"}], "authorized_amount": null, "raw_captured_amount": null, "raw_refunded_amount": null, "raw_authorized_amount": null}, "raw_discount_total": {"value": "0", "precision": 20}, "raw_item_tax_total": {"value": "0", "precision": 20}, "raw_original_total": {"value": "500", "precision": 20}, "raw_shipping_total": {"value": "0", "precision": 20}, "shipping_tax_total": 0, "original_item_total": 500, "raw_shipping_subtotal": {"value": "0", "precision": 20}, "original_item_subtotal": 500, "raw_discount_tax_total": {"value": "0", "precision": 20}, "raw_original_tax_total": {"value": "0", "precision": 20}, "raw_shipping_tax_total": {"value": "0", "precision": 20}, "original_item_tax_total": 0, "original_shipping_total": 0, "raw_original_item_total": {"value": "500", "precision": 20}, "original_shipping_subtotal": 0, "raw_original_item_subtotal": {"value": "500", "precision": 20}, "original_shipping_tax_total": 0, "raw_original_item_tax_total": {"value": "0", "precision": 20}, "raw_original_shipping_total": {"value": "0", "precision": 20}, "raw_original_shipping_subtotal": {"value": "0", "precision": 20}, "raw_original_shipping_tax_total": {"value": "0", "precision": 20}}, "compensateInput": {"id": "cart_01K469MYXP3N5C7HQYSXY9ZBMY", "email": "test@gmail.com", "items": [{"id": "cali_01K46A300JTNAB0SXK4JTKW17H", "title": "WOW Retail", "total": 500, "cart_id": "cart_01K469MYXP3N5C7HQYSXY9ZBMY", "variant": {"id": "variant_01K45B65SXYJNF4Q8CXWF43RSQ", "product": {"id": "prod_01K45B60NB35W28N7FDKDVPCQW", "is_giftcard": false, "shipping_profile": {"id": "sp_01K3R3VN0XQDFKZ485F8BPD89N"}}, "product_id": "prod_01K45B60NB35W28N7FDKDVPCQW", "allow_backorder": false, "inventory_items": [{"inventory": {"id": "iitem_01K45B66R0X5T9T5VTVEQR80JB", "location_levels": [{"location_id": "sloc_01K3PR2QEWVGNACAR5VHNKVRHV", "stock_locations": [{"id": "sloc_01K3PR2QEWVGNACAR5VHNKVRHV", "name": "Digital Warehouse", "sales_channels": [{"id": "sc_01K45M8PV28V92Q48QMENCQ4W6", "name": "test"}]}], "stocked_quantity": 10000000, "reserved_quantity": 0, "raw_stocked_quantity": {"value": "10000000", "precision": 20}, "raw_reserved_quantity": {"value": "0", "precision": 20}}], "requires_shipping": true}, "variant_id": "variant_01K45B65SXYJNF4Q8CXWF43RSQ", "inventory_item_id": "iitem_01K45B66R0X5T9T5VTVEQR80JB", "required_quantity": 1}], "manage_inventory": true}, "metadata": {}, "quantity": 10000, "subtitle": "PC / US / Alliance", "subtotal": 500, "raw_total": {"value": "500", "precision": 20}, "tax_lines": [], "tax_total": 0, "thumbnail": "http://localhost:9000/static/1756821126717-Gemini_Generated_Image_74qxcs74qxcs74qx.png", "created_at": "2025-09-02T22:52:14.739Z", "deleted_at": null, "product_id": "prod_01K45B60NB35W28N7FDKDVPCQW", "unit_price": 0.05, "updated_at": "2025-09-02T22:52:39.388Z", "variant_id": "variant_01K45B65SXYJNF4Q8CXWF43RSQ", "adjustments": [], "is_giftcard": false, "variant_sku": null, "product_type": "Gaming currencies", "raw_subtotal": {"value": "500", "precision": 20}, "product_title": "WOW Retail", "raw_tax_total": {"value": "0", "precision": 20}, "variant_title": "PC / US / Alliance", "discount_total": 0, "original_total": 500, "product_handle": "wow-retail", "raw_unit_price": {"value": "0.05", "precision": 20}, "is_custom_price": false, "is_discountable": true, "product_type_id": "ptyp_01K45964852NXR1ZB5VZNYKMAK", "variant_barcode": null, "is_tax_inclusive": true, "product_subtitle": "", "discount_subtotal": 0, "requires_shipping": true, "discount_tax_total": 0, "original_tax_total": 0, "product_collection": "WoW", "raw_discount_total": {"value": "0", "precision": 20}, "raw_original_total": {"value": "500", "precision": 20}, "product_description": "", "compare_at_unit_price": null, "raw_discount_subtotal": {"value": "0", "precision": 20}, "variant_option_values": null, "raw_discount_tax_total": {"value": "0", "precision": 20}, "raw_original_tax_total": {"value": "0", "precision": 20}, "raw_compare_at_unit_price": null}], "total": 500, "region": {"id": "reg_01K3PSBQ648NC2JHPKNC9NZ9Q8", "name": "US", "metadata": null, "created_at": "2025-08-27T22:11:18.413Z", "deleted_at": null, "updated_at": "2025-08-27T22:11:18.413Z", "currency_code": "usd", "automatic_taxes": true}, "customer": {"id": "cus_01K469QSHB3M9JP8JHDFXBD9NY", "email": "test@gmail.com", "phone": null, "metadata": null, "last_name": "tset", "created_at": "2025-09-02T22:46:07.661Z", "created_by": null, "deleted_at": null, "first_name": "test", "updated_at": "2025-09-02T22:46:07.661Z", "has_account": true, "company_name": "test"}, "metadata": {}, "subtotal": 500, "raw_total": {"value": "500", "precision": 20}, "region_id": "reg_01K3PSBQ648NC2JHPKNC9NZ9Q8", "tax_total": 0, "created_at": "2025-09-02T22:44:34.880Z", "item_total": 500, "updated_at": "2025-09-02T22:54:10.544Z", "customer_id": "cus_01K469QSHB3M9JP8JHDFXBD9NY", "completed_at": null, "credit_lines": [], "raw_subtotal": {"value": "500", "precision": 20}, "currency_code": "usd", "item_subtotal": 500, "raw_tax_total": {"value": "0", "precision": 20}, "discount_total": 0, "item_tax_total": 0, "original_total": 500, "raw_item_total": {"value": "500", "precision": 20}, "shipping_total": 0, "billing_address": {"id": "caaddr_01K46A6H3FY2SFGQVXMZ60GWXH", "city": "test", "phone": "1234567890", "company": "test", "metadata": null, "province": "test", "address_1": "test", "address_2": "", "last_name": "test", "created_at": "2025-09-02T22:54:10.544Z", "deleted_at": null, "first_name": "test", "updated_at": "2025-09-02T22:54:10.544Z", "customer_id": null, "postal_code": "12345", "country_code": "us"}, "sales_channel_id": "sc_01K45M8PV28V92Q48QMENCQ4W6", "shipping_address": {"id": "caaddr_01K46A4VFHW4VCMKV6P60GY484", "city": "test", "phone": "1234567890", "company": "test", "metadata": null, "province": "test", "address_1": "test", "address_2": "", "last_name": "test", "created_at": "2025-09-02T22:53:15.635Z", "deleted_at": null, "first_name": "test", "updated_at": "2025-09-02T22:53:15.635Z", "customer_id": null, "postal_code": "12345", "country_code": "us"}, "shipping_methods": [{"id": "casm_01K46A6MBK1KH7NJVXPWY5R77J", "data": {}, "name": " Instant Delivery", "total": 0, "amount": 0, "cart_id": "cart_01K469MYXP3N5C7HQYSXY9ZBMY", "metadata": null, "subtotal": 0, "raw_total": {"value": "0", "precision": 20}, "tax_lines": [], "tax_total": 0, "created_at": "2025-09-02T22:54:13.876Z", "deleted_at": null, "raw_amount": {"value": "0", "precision": 20}, "updated_at": "2025-09-02T22:54:13.876Z", "adjustments": [], "description": null, "raw_subtotal": {"value": "0", "precision": 20}, "raw_tax_total": {"value": "0", "precision": 20}, "discount_total": 0, "original_total": 0, "is_tax_inclusive": true, "discount_subtotal": 0, "discount_tax_total": 0, "original_tax_total": 0, "raw_discount_total": {"value": "0", "precision": 20}, "raw_original_total": {"value": "0", "precision": 20}, "shipping_option_id": "so_01K3QSZRVZ78AQC2KZRCS6GFBR", "raw_discount_subtotal": {"value": "0", "precision": 20}, "raw_discount_tax_total": {"value": "0", "precision": 20}, "raw_original_tax_total": {"value": "0", "precision": 20}}], "raw_item_subtotal": {"value": "500", "precision": 20}, "shipping_subtotal": 0, "discount_tax_total": 0, "original_tax_total": 0, "payment_collection": {"id": "pay_col_01K46A7HVP7A53RDGYDKKSQQ6Q", "amount": 500, "status": "not_paid", "metadata": null, "created_at": "2025-09-02T22:54:44.087Z", "deleted_at": null, "raw_amount": {"value": "500", "precision": 20}, "updated_at": "2025-09-02T22:54:44.087Z", "completed_at": null, "currency_code": "usd", "captured_amount": null, "refunded_amount": null, "payment_sessions": [{"id": "payses_01K46A7HYGQYE1SRQFXEJWQ7ZN", "data": {}, "amount": 500, "status": "pending", "context": {"customer": {"id": "cus_01K469QSHB3M9JP8JHDFXBD9NY", "email": "test@gmail.com", "phone": null, "metadata": null, "addresses": [], "last_name": "tset", "first_name": "test", "company_name": "test", "account_holders": []}}, "metadata": null, "created_at": "2025-09-02T22:54:44.176Z", "deleted_at": null, "raw_amount": {"value": "500", "precision": 20}, "updated_at": "2025-09-02T22:54:44.176Z", "provider_id": "pp_system_default", "authorized_at": null, "currency_code": "usd", "payment_collection_id": "pay_col_01K46A7HVP7A53RDGYDKKSQQ6Q"}], "authorized_amount": null, "raw_captured_amount": null, "raw_refunded_amount": null, "raw_authorized_amount": null}, "raw_discount_total": {"value": "0", "precision": 20}, "raw_item_tax_total": {"value": "0", "precision": 20}, "raw_original_total": {"value": "500", "precision": 20}, "raw_shipping_total": {"value": "0", "precision": 20}, "shipping_tax_total": 0, "original_item_total": 500, "raw_shipping_subtotal": {"value": "0", "precision": 20}, "original_item_subtotal": 500, "raw_discount_tax_total": {"value": "0", "precision": 20}, "raw_original_tax_total": {"value": "0", "precision": 20}, "raw_shipping_tax_total": {"value": "0", "precision": 20}, "original_item_tax_total": 0, "original_shipping_total": 0, "raw_original_item_total": {"value": "500", "precision": 20}, "original_shipping_subtotal": 0, "raw_original_item_subtotal": {"value": "500", "precision": 20}, "original_shipping_tax_total": 0, "raw_original_item_tax_total": {"value": "0", "precision": 20}, "raw_original_shipping_total": {"value": "0", "precision": 20}, "raw_original_shipping_subtotal": {"value": "0", "precision": 20}, "raw_original_shipping_tax_total": {"value": "0", "precision": 20}}}}, "create-order": {"__type": "Symbol(WorkflowWorkflowData)", "output": {"__type": "Symbol(WorkflowStepResponse)", "output": {"id": "order_01K46A97DA4J7FYDFCT4R925AG", "email": "test@gmail.com", "items": [{"id": "ordli_01K46A97DCVR2EFZQ3R1B90MC6", "title": "WOW Retail", "detail": {"id": "orditem_01K46A97DDXQJQNHRWSFG7VQCG", "item_id": "ordli_01K46A97DCVR2EFZQ3R1B90MC6", "version": 1, "metadata": null, "order_id": "order_01K46A97DA4J7FYDFCT4R925AG", "quantity": 10000, "created_at": "2025-09-02T22:55:38.927Z", "deleted_at": null, "unit_price": null, "updated_at": "2025-09-02T22:55:38.927Z", "raw_quantity": {"value": "10000", "precision": 20}, "raw_unit_price": null, "shipped_quantity": 0, "delivered_quantity": 0, "fulfilled_quantity": 0, "raw_shipped_quantity": {"value": "0", "precision": 20}, "written_off_quantity": 0, "compare_at_unit_price": null, "raw_delivered_quantity": {"value": "0", "precision": 20}, "raw_fulfilled_quantity": {"value": "0", "precision": 20}, "raw_written_off_quantity": {"value": "0", "precision": 20}, "return_received_quantity": 0, "raw_compare_at_unit_price": null, "return_dismissed_quantity": 0, "return_requested_quantity": 0, "raw_return_received_quantity": {"value": "0", "precision": 20}, "raw_return_dismissed_quantity": {"value": "0", "precision": 20}, "raw_return_requested_quantity": {"value": "0", "precision": 20}}, "metadata": {}, "quantity": 10000, "subtitle": "PC / US / Alliance", "tax_lines": [], "thumbnail": "http://localhost:9000/static/1756821126717-Gemini_Generated_Image_74qxcs74qxcs74qx.png", "created_at": "2025-09-02T22:55:38.927Z", "deleted_at": null, "product_id": "prod_01K45B60NB35W28N7FDKDVPCQW", "unit_price": 0.05, "updated_at": "2025-09-02T22:55:38.927Z", "variant_id": "variant_01K45B65SXYJNF4Q8CXWF43RSQ", "adjustments": [], "is_giftcard": false, "variant_sku": null, "product_type": "Gaming currencies", "raw_quantity": {"value": "10000", "precision": 20}, "product_title": "WOW Retail", "variant_title": "PC / US / Alliance", "product_handle": "wow-retail", "raw_unit_price": {"value": "0.05", "precision": 20}, "is_custom_price": false, "is_discountable": true, "product_type_id": "ptyp_01K45964852NXR1ZB5VZNYKMAK", "variant_barcode": null, "is_tax_inclusive": true, "product_subtitle": "", "requires_shipping": true, "product_collection": "WoW", "product_description": "", "compare_at_unit_price": null, "variant_option_values": null, "raw_compare_at_unit_price": null}], "status": "pending", "summary": {"paid_total": 0, "raw_paid_total": {"value": "0", "precision": 20}, "refunded_total": 0, "accounting_total": 500, "credit_line_total": 0, "transaction_total": 0, "pending_difference": 500, "raw_refunded_total": {"value": "0", "precision": 20}, "current_order_total": 500, "original_order_total": 500, "raw_accounting_total": {"value": "500", "precision": 20}, "raw_credit_line_total": {"value": "0", "precision": 20}, "raw_transaction_total": {"value": "0", "precision": 20}, "raw_pending_difference": {"value": "500", "precision": 20}, "raw_current_order_total": {"value": "500", "precision": 20}, "raw_original_order_total": {"value": "500", "precision": 20}}, "version": 1, "metadata": {}, "region_id": "reg_01K3PSBQ648NC2JHPKNC9NZ9Q8", "created_at": "2025-09-02T22:55:38.926Z", "deleted_at": null, "display_id": 12, "updated_at": "2025-09-02T22:55:38.926Z", "canceled_at": null, "customer_id": "cus_01K469QSHB3M9JP8JHDFXBD9NY", "credit_lines": [], "transactions": [], "currency_code": "usd", "is_draft_order": false, "billing_address": {"id": "caaddr_01K46A6H3FY2SFGQVXMZ60GWXH", "city": "test", "phone": "1234567890", "company": "test", "metadata": null, "province": "test", "address_1": "test", "address_2": "", "last_name": "test", "created_at": "2025-09-02T22:54:10.544Z", "deleted_at": null, "first_name": "test", "updated_at": "2025-09-02T22:54:10.544Z", "customer_id": null, "postal_code": "12345", "country_code": "us"}, "no_notification": false, "sales_channel_id": "sc_01K45M8PV28V92Q48QMENCQ4W6", "shipping_address": {"id": "caaddr_01K46A4VFHW4VCMKV6P60GY484", "city": "test", "phone": "1234567890", "company": "test", "metadata": null, "province": "test", "address_1": "test", "address_2": "", "last_name": "test", "created_at": "2025-09-02T22:53:15.635Z", "deleted_at": null, "first_name": "test", "updated_at": "2025-09-02T22:53:15.635Z", "customer_id": null, "postal_code": "12345", "country_code": "us"}, "shipping_methods": [{"id": "ordsm_01K46A97D9XRWPGG31GHW4C05H", "data": {}, "name": " Instant Delivery", "amount": 0, "detail": {"id": "ordspmv_01K46A97D99ZNNZH2XXER5KCSS", "version": 1, "claim_id": null, "order_id": "order_01K46A97DA4J7FYDFCT4R925AG", "return_id": null, "created_at": "2025-09-02T22:55:38.928Z", "deleted_at": null, "updated_at": "2025-09-02T22:55:38.928Z", "exchange_id": null, "shipping_method_id": "ordsm_01K46A97D9XRWPGG31GHW4C05H"}, "metadata": null, "order_id": "order_01K46A97DA4J7FYDFCT4R925AG", "tax_lines": [], "created_at": "2025-09-02T22:55:38.928Z", "deleted_at": null, "raw_amount": {"value": "0", "precision": 20}, "updated_at": "2025-09-02T22:55:38.928Z", "adjustments": [], "description": null, "is_custom_amount": false, "is_tax_inclusive": true, "shipping_option_id": "so_01K3QSZRVZ78AQC2KZRCS6GFBR"}], "billing_address_id": "caaddr_01K46A6H3FY2SFGQVXMZ60GWXH", "shipping_address_id": "caaddr_01K46A4VFHW4VCMKV6P60GY484"}, "compensateInput": {"id": "order_01K46A97DA4J7FYDFCT4R925AG", "email": "test@gmail.com", "items": [{"id": "ordli_01K46A97DCVR2EFZQ3R1B90MC6", "title": "WOW Retail", "detail": {"id": "orditem_01K46A97DDXQJQNHRWSFG7VQCG", "item_id": "ordli_01K46A97DCVR2EFZQ3R1B90MC6", "version": 1, "metadata": null, "order_id": "order_01K46A97DA4J7FYDFCT4R925AG", "quantity": 10000, "created_at": "2025-09-02T22:55:38.927Z", "deleted_at": null, "unit_price": null, "updated_at": "2025-09-02T22:55:38.927Z", "raw_quantity": {"value": "10000", "precision": 20}, "raw_unit_price": null, "shipped_quantity": 0, "delivered_quantity": 0, "fulfilled_quantity": 0, "raw_shipped_quantity": {"value": "0", "precision": 20}, "written_off_quantity": 0, "compare_at_unit_price": null, "raw_delivered_quantity": {"value": "0", "precision": 20}, "raw_fulfilled_quantity": {"value": "0", "precision": 20}, "raw_written_off_quantity": {"value": "0", "precision": 20}, "return_received_quantity": 0, "raw_compare_at_unit_price": null, "return_dismissed_quantity": 0, "return_requested_quantity": 0, "raw_return_received_quantity": {"value": "0", "precision": 20}, "raw_return_dismissed_quantity": {"value": "0", "precision": 20}, "raw_return_requested_quantity": {"value": "0", "precision": 20}}, "metadata": {}, "quantity": 10000, "subtitle": "PC / US / Alliance", "tax_lines": [], "thumbnail": "http://localhost:9000/static/1756821126717-Gemini_Generated_Image_74qxcs74qxcs74qx.png", "created_at": "2025-09-02T22:55:38.927Z", "deleted_at": null, "product_id": "prod_01K45B60NB35W28N7FDKDVPCQW", "unit_price": 0.05, "updated_at": "2025-09-02T22:55:38.927Z", "variant_id": "variant_01K45B65SXYJNF4Q8CXWF43RSQ", "adjustments": [], "is_giftcard": false, "variant_sku": null, "product_type": "Gaming currencies", "raw_quantity": {"value": "10000", "precision": 20}, "product_title": "WOW Retail", "variant_title": "PC / US / Alliance", "product_handle": "wow-retail", "raw_unit_price": {"value": "0.05", "precision": 20}, "is_custom_price": false, "is_discountable": true, "product_type_id": "ptyp_01K45964852NXR1ZB5VZNYKMAK", "variant_barcode": null, "is_tax_inclusive": true, "product_subtitle": "", "requires_shipping": true, "product_collection": "WoW", "product_description": "", "compare_at_unit_price": null, "variant_option_values": null, "raw_compare_at_unit_price": null}], "status": "pending", "summary": {"paid_total": 0, "raw_paid_total": {"value": "0", "precision": 20}, "refunded_total": 0, "accounting_total": 500, "credit_line_total": 0, "transaction_total": 0, "pending_difference": 500, "raw_refunded_total": {"value": "0", "precision": 20}, "current_order_total": 500, "original_order_total": 500, "raw_accounting_total": {"value": "500", "precision": 20}, "raw_credit_line_total": {"value": "0", "precision": 20}, "raw_transaction_total": {"value": "0", "precision": 20}, "raw_pending_difference": {"value": "500", "precision": 20}, "raw_current_order_total": {"value": "500", "precision": 20}, "raw_original_order_total": {"value": "500", "precision": 20}}, "version": 1, "metadata": {}, "region_id": "reg_01K3PSBQ648NC2JHPKNC9NZ9Q8", "created_at": "2025-09-02T22:55:38.926Z", "deleted_at": null, "display_id": 12, "updated_at": "2025-09-02T22:55:38.926Z", "canceled_at": null, "customer_id": "cus_01K469QSHB3M9JP8JHDFXBD9NY", "credit_lines": [], "transactions": [], "currency_code": "usd", "is_draft_order": false, "billing_address": {"id": "caaddr_01K46A6H3FY2SFGQVXMZ60GWXH", "city": "test", "phone": "1234567890", "company": "test", "metadata": null, "province": "test", "address_1": "test", "address_2": "", "last_name": "test", "created_at": "2025-09-02T22:54:10.544Z", "deleted_at": null, "first_name": "test", "updated_at": "2025-09-02T22:54:10.544Z", "customer_id": null, "postal_code": "12345", "country_code": "us"}, "no_notification": false, "sales_channel_id": "sc_01K45M8PV28V92Q48QMENCQ4W6", "shipping_address": {"id": "caaddr_01K46A4VFHW4VCMKV6P60GY484", "city": "test", "phone": "1234567890", "company": "test", "metadata": null, "province": "test", "address_1": "test", "address_2": "", "last_name": "test", "created_at": "2025-09-02T22:53:15.635Z", "deleted_at": null, "first_name": "test", "updated_at": "2025-09-02T22:53:15.635Z", "customer_id": null, "postal_code": "12345", "country_code": "us"}, "shipping_methods": [{"id": "ordsm_01K46A97D9XRWPGG31GHW4C05H", "data": {}, "name": " Instant Delivery", "amount": 0, "detail": {"id": "ordspmv_01K46A97D99ZNNZH2XXER5KCSS", "version": 1, "claim_id": null, "order_id": "order_01K46A97DA4J7FYDFCT4R925AG", "return_id": null, "created_at": "2025-09-02T22:55:38.928Z", "deleted_at": null, "updated_at": "2025-09-02T22:55:38.928Z", "exchange_id": null, "shipping_method_id": "ordsm_01K46A97D9XRWPGG31GHW4C05H"}, "metadata": null, "order_id": "order_01K46A97DA4J7FYDFCT4R925AG", "tax_lines": [], "created_at": "2025-09-02T22:55:38.928Z", "deleted_at": null, "raw_amount": {"value": "0", "precision": 20}, "updated_at": "2025-09-02T22:55:38.928Z", "adjustments": [], "description": null, "is_custom_amount": false, "is_tax_inclusive": true, "shipping_option_id": "so_01K3QSZRVZ78AQC2KZRCS6GFBR"}], "billing_address_id": "caaddr_01K46A6H3FY2SFGQVXMZ60GWXH", "shipping_address_id": "caaddr_01K46A4VFHW4VCMKV6P60GY484"}}}, "orderCreated": {"__type": "Symbol(WorkflowWorkflowData)", "output": {"__type": "Symbol(WorkflowStepResponse)"}}, "update-carts": {"__type": "Symbol(WorkflowWorkflowData)", "output": {"__type": "Symbol(WorkflowStepResponse)", "output": [{"id": "cart_01K469MYXP3N5C7HQYSXY9ZBMY", "email": "test@gmail.com", "metadata": {}, "region_id": "reg_01K3PSBQ648NC2JHPKNC9NZ9Q8", "created_at": "2025-09-02T22:44:34.880Z", "deleted_at": null, "updated_at": "2025-09-02T22:55:39.100Z", "customer_id": "cus_01K469QSHB3M9JP8JHDFXBD9NY", "completed_at": "2025-09-02T22:55:39.052Z", "currency_code": "usd", "billing_address": {"id": "caaddr_01K46A6H3FY2SFGQVXMZ60GWXH"}, "sales_channel_id": "sc_01K45M8PV28V92Q48QMENCQ4W6", "shipping_address": {"id": "caaddr_01K46A4VFHW4VCMKV6P60GY484"}, "billing_address_id": "caaddr_01K46A6H3FY2SFGQVXMZ60GWXH", "shipping_address_id": "caaddr_01K46A4VFHW4VCMKV6P60GY484"}], "compensateInput": [{"id": "cart_01K469MYXP3N5C7HQYSXY9ZBMY", "email": "test@gmail.com", "metadata": {}, "region_id": "reg_01K3PSBQ648NC2JHPKNC9NZ9Q8", "customer_id": "cus_01K469QSHB3M9JP8JHDFXBD9NY", "completed_at": null, "currency_code": "usd", "sales_channel_id": "sc_01K45M8PV28V92Q48QMENCQ4W6"}]}}, "create-orders": {"__type": "Symbol(WorkflowWorkflowData)", "output": {"__type": "Symbol(WorkflowStepResponse)", "output": [{"id": "order_01K46A97DA4J7FYDFCT4R925AG", "email": "test@gmail.com", "items": [{"id": "ordli_01K46A97DCVR2EFZQ3R1B90MC6", "title": "WOW Retail", "detail": {"id": "orditem_01K46A97DDXQJQNHRWSFG7VQCG", "item_id": "ordli_01K46A97DCVR2EFZQ3R1B90MC6", "version": 1, "metadata": null, "order_id": "order_01K46A97DA4J7FYDFCT4R925AG", "quantity": 10000, "created_at": "2025-09-02T22:55:38.927Z", "deleted_at": null, "unit_price": null, "updated_at": "2025-09-02T22:55:38.927Z", "raw_quantity": {"value": "10000", "precision": 20}, "raw_unit_price": null, "shipped_quantity": 0, "delivered_quantity": 0, "fulfilled_quantity": 0, "raw_shipped_quantity": {"value": "0", "precision": 20}, "written_off_quantity": 0, "compare_at_unit_price": null, "raw_delivered_quantity": {"value": "0", "precision": 20}, "raw_fulfilled_quantity": {"value": "0", "precision": 20}, "raw_written_off_quantity": {"value": "0", "precision": 20}, "return_received_quantity": 0, "raw_compare_at_unit_price": null, "return_dismissed_quantity": 0, "return_requested_quantity": 0, "raw_return_received_quantity": {"value": "0", "precision": 20}, "raw_return_dismissed_quantity": {"value": "0", "precision": 20}, "raw_return_requested_quantity": {"value": "0", "precision": 20}}, "metadata": {}, "quantity": 10000, "subtitle": "PC / US / Alliance", "tax_lines": [], "thumbnail": "http://localhost:9000/static/1756821126717-Gemini_Generated_Image_74qxcs74qxcs74qx.png", "created_at": "2025-09-02T22:55:38.927Z", "deleted_at": null, "product_id": "prod_01K45B60NB35W28N7FDKDVPCQW", "unit_price": 0.05, "updated_at": "2025-09-02T22:55:38.927Z", "variant_id": "variant_01K45B65SXYJNF4Q8CXWF43RSQ", "adjustments": [], "is_giftcard": false, "variant_sku": null, "product_type": "Gaming currencies", "raw_quantity": {"value": "10000", "precision": 20}, "product_title": "WOW Retail", "variant_title": "PC / US / Alliance", "product_handle": "wow-retail", "raw_unit_price": {"value": "0.05", "precision": 20}, "is_custom_price": false, "is_discountable": true, "product_type_id": "ptyp_01K45964852NXR1ZB5VZNYKMAK", "variant_barcode": null, "is_tax_inclusive": true, "product_subtitle": "", "requires_shipping": true, "product_collection": "WoW", "product_description": "", "compare_at_unit_price": null, "variant_option_values": null, "raw_compare_at_unit_price": null}], "status": "pending", "summary": {"paid_total": 0, "raw_paid_total": {"value": "0", "precision": 20}, "refunded_total": 0, "accounting_total": 500, "credit_line_total": 0, "transaction_total": 0, "pending_difference": 500, "raw_refunded_total": {"value": "0", "precision": 20}, "current_order_total": 500, "original_order_total": 500, "raw_accounting_total": {"value": "500", "precision": 20}, "raw_credit_line_total": {"value": "0", "precision": 20}, "raw_transaction_total": {"value": "0", "precision": 20}, "raw_pending_difference": {"value": "500", "precision": 20}, "raw_current_order_total": {"value": "500", "precision": 20}, "raw_original_order_total": {"value": "500", "precision": 20}}, "version": 1, "metadata": {}, "region_id": "reg_01K3PSBQ648NC2JHPKNC9NZ9Q8", "created_at": "2025-09-02T22:55:38.926Z", "deleted_at": null, "display_id": 12, "updated_at": "2025-09-02T22:55:38.926Z", "canceled_at": null, "customer_id": "cus_01K469QSHB3M9JP8JHDFXBD9NY", "credit_lines": [], "transactions": [], "currency_code": "usd", "is_draft_order": false, "billing_address": {"id": "caaddr_01K46A6H3FY2SFGQVXMZ60GWXH", "city": "test", "phone": "1234567890", "company": "test", "metadata": null, "province": "test", "address_1": "test", "address_2": "", "last_name": "test", "created_at": "2025-09-02T22:54:10.544Z", "deleted_at": null, "first_name": "test", "updated_at": "2025-09-02T22:54:10.544Z", "customer_id": null, "postal_code": "12345", "country_code": "us"}, "no_notification": false, "sales_channel_id": "sc_01K45M8PV28V92Q48QMENCQ4W6", "shipping_address": {"id": "caaddr_01K46A4VFHW4VCMKV6P60GY484", "city": "test", "phone": "1234567890", "company": "test", "metadata": null, "province": "test", "address_1": "test", "address_2": "", "last_name": "test", "created_at": "2025-09-02T22:53:15.635Z", "deleted_at": null, "first_name": "test", "updated_at": "2025-09-02T22:53:15.635Z", "customer_id": null, "postal_code": "12345", "country_code": "us"}, "shipping_methods": [{"id": "ordsm_01K46A97D9XRWPGG31GHW4C05H", "data": {}, "name": " Instant Delivery", "amount": 0, "detail": {"id": "ordspmv_01K46A97D99ZNNZH2XXER5KCSS", "version": 1, "claim_id": null, "order_id": "order_01K46A97DA4J7FYDFCT4R925AG", "return_id": null, "created_at": "2025-09-02T22:55:38.928Z", "deleted_at": null, "updated_at": "2025-09-02T22:55:38.928Z", "exchange_id": null, "shipping_method_id": "ordsm_01K46A97D9XRWPGG31GHW4C05H"}, "metadata": null, "order_id": "order_01K46A97DA4J7FYDFCT4R925AG", "tax_lines": [], "created_at": "2025-09-02T22:55:38.928Z", "deleted_at": null, "raw_amount": {"value": "0", "precision": 20}, "updated_at": "2025-09-02T22:55:38.928Z", "adjustments": [], "description": null, "is_custom_amount": false, "is_tax_inclusive": true, "shipping_option_id": "so_01K3QSZRVZ78AQC2KZRCS6GFBR"}], "billing_address_id": "caaddr_01K46A6H3FY2SFGQVXMZ60GWXH", "shipping_address_id": "caaddr_01K46A4VFHW4VCMKV6P60GY484"}], "compensateInput": ["order_01K46A97DA4J7FYDFCT4R925AG"]}}, "register-usage": {"__type": "Symbol(WorkflowWorkflowData)", "output": {"__type": "Symbol(WorkflowStepResponse)", "output": null, "compensateInput": []}}, "emit-event-step": {"__type": "Symbol(WorkflowWorkflowData)"}, "acquire-lock-step": {"__type": "Symbol(WorkflowWorkflowData)", "output": {"__type": "Symbol(WorkflowStepResponse)", "compensateInput": {"keys": ["cart_01K469MYXP3N5C7HQYSXY9ZBMY"]}}}, "release-lock-step": {"__type": "Symbol(WorkflowWorkflowData)", "output": {"__type": "Symbol(WorkflowStepResponse)", "output": true, "compensateInput": true}}, "validate-shipping": {"__type": "Symbol(WorkflowWorkflowData)", "output": {"__type": "Symbol(WorkflowStepResponse)"}}, "create-remote-links": {"__type": "Symbol(WorkflowWorkflowData)", "output": {"__type": "Symbol(WorkflowStepResponse)", "output": [{"cart": {"cart_id": "cart_01K469MYXP3N5C7HQYSXY9ZBMY"}, "order": {"order_id": "order_01K46A97DA4J7FYDFCT4R925AG"}}, {"order": {"order_id": "order_01K46A97DA4J7FYDFCT4R925AG"}, "payment": {"payment_collection_id": "pay_col_01K46A7HVP7A53RDGYDKKSQQ6Q"}}], "compensateInput": [{"cart": {"cart_id": "cart_01K469MYXP3N5C7HQYSXY9ZBMY"}, "order": {"order_id": "order_01K46A97DA4J7FYDFCT4R925AG"}}, {"order": {"order_id": "order_01K46A97DA4J7FYDFCT4R925AG"}, "payment": {"payment_collection_id": "pay_col_01K46A7HVP7A53RDGYDKKSQQ6Q"}}]}}, "use-query-graph-step": {"__type": "Symbol(WorkflowWorkflowData)", "output": {"__type": "Symbol(WorkflowStepResponse)", "output": {"data": []}, "compensateInput": {"data": []}}}, "add-order-transaction": {"__type": "Symbol(WorkflowWorkflowData)", "output": {"__type": "Symbol(WorkflowStepResponse)", "output": null, "compensateInput": null}}, "reserve-inventory-step": {"__type": "Symbol(WorkflowWorkflowData)", "output": {"__type": "Symbol(WorkflowStepResponse)", "output": [{"id": "resitem_01K46A97JN9RTZSNHVHBR25BD0", "metadata": null, "quantity": 10000, "created_at": "2025-09-02T22:55:39.107Z", "created_by": null, "deleted_at": null, "updated_at": "2025-09-02T22:55:39.107Z", "description": null, "external_id": null, "location_id": "sloc_01K3PR2QEWVGNACAR5VHNKVRHV", "line_item_id": "ordli_01K46A97DCVR2EFZQ3R1B90MC6", "raw_quantity": {"value": "10000", "precision": 20}, "allow_backorder": false, "inventory_item_id": "iitem_01K45B66R0X5T9T5VTVEQR80JB"}], "compensateInput": {"reservations": ["resitem_01K46A97JN9RTZSNHVHBR25BD0"], "inventoryItemIds": ["iitem_01K45B66R0X5T9T5VTVEQR80JB"]}}}, "shipping-options-query": {"__type": "Symbol(WorkflowWorkflowData)", "output": {"__type": "Symbol(WorkflowStepResponse)", "output": [{"id": "so_01K3QSZRVZ78AQC2KZRCS6GFBR", "shipping_profile_id": "sp_01K3R3VN0XQDFKZ485F8BPD89N"}], "compensateInput": [{"id": "so_01K3QSZRVZ78AQC2KZRCS6GFBR", "shipping_profile_id": "sp_01K3R3VN0XQDFKZ485F8BPD89N"}]}}, "validate-cart-payments": {"__type": "Symbol(WorkflowWorkflowData)", "output": {"__type": "Symbol(WorkflowStepResponse)", "output": [{"id": "payses_01K46A7HYGQYE1SRQFXEJWQ7ZN", "data": {}, "amount": 500, "status": "pending", "context": {"customer": {"id": "cus_01K469QSHB3M9JP8JHDFXBD9NY", "email": "test@gmail.com", "phone": null, "metadata": null, "addresses": [], "last_name": "tset", "first_name": "test", "company_name": "test", "account_holders": []}}, "metadata": null, "created_at": "2025-09-02T22:54:44.176Z", "deleted_at": null, "raw_amount": {"value": "500", "precision": 20}, "updated_at": "2025-09-02T22:54:44.176Z", "provider_id": "pp_system_default", "authorized_at": null, "currency_code": "usd", "payment_collection_id": "pay_col_01K46A7HVP7A53RDGYDKKSQQ6Q"}], "compensateInput": [{"id": "payses_01K46A7HYGQYE1SRQFXEJWQ7ZN", "data": {}, "amount": 500, "status": "pending", "context": {"customer": {"id": "cus_01K469QSHB3M9JP8JHDFXBD9NY", "email": "test@gmail.com", "phone": null, "metadata": null, "addresses": [], "last_name": "tset", "first_name": "test", "company_name": "test", "account_holders": []}}, "metadata": null, "created_at": "2025-09-02T22:54:44.176Z", "deleted_at": null, "raw_amount": {"value": "500", "precision": 20}, "updated_at": "2025-09-02T22:54:44.176Z", "provider_id": "pp_system_default", "authorized_at": null, "currency_code": "usd", "payment_collection_id": "pay_col_01K46A7HVP7A53RDGYDKKSQQ6Q"}]}}, "beforePaymentAuthorization": {"__type": "Symbol(WorkflowWorkflowData)", "output": {"__type": "Symbol(WorkflowStepResponse)"}}, "compensate-payment-if-needed": {"__type": "Symbol(WorkflowWorkflowData)", "output": {"__type": "Symbol(WorkflowStepResponse)", "output": "payses_01K46A7HYGQYE1SRQFXEJWQ7ZN", "compensateInput": "payses_01K46A7HYGQYE1SRQFXEJWQ7ZN"}}, "authorize-payment-session-step": {"__type": "Symbol(WorkflowWorkflowData)", "output": {"__type": "Symbol(WorkflowStepResponse)", "output": {"id": "pay_01K46A97QRKV3S3C04VCB5H196", "data": {}, "amount": 500, "captures": [], "metadata": null, "created_at": "2025-09-02T22:55:39.257Z", "deleted_at": null, "raw_amount": {"value": "500", "precision": 20}, "updated_at": "2025-09-02T22:55:39.257Z", "canceled_at": null, "captured_at": null, "provider_id": "pp_system_default", "currency_code": "usd", "payment_collection": {"id": "pay_col_01K46A7HVP7A53RDGYDKKSQQ6Q"}, "payment_session_id": "payses_01K46A7HYGQYE1SRQFXEJWQ7ZN", "payment_collection_id": "pay_col_01K46A7HVP7A53RDGYDKKSQQ6Q"}, "compensateInput": {"id": "pay_01K46A97QRKV3S3C04VCB5H196", "data": {}, "amount": 500, "captures": [], "metadata": null, "created_at": "2025-09-02T22:55:39.257Z", "deleted_at": null, "raw_amount": {"value": "500", "precision": 20}, "updated_at": "2025-09-02T22:55:39.257Z", "canceled_at": null, "captured_at": null, "provider_id": "pp_system_default", "currency_code": "usd", "payment_collection": {"id": "pay_col_01K46A7HVP7A53RDGYDKKSQQ6Q"}, "payment_session_id": "payses_01K46A7HYGQYE1SRQFXEJWQ7ZN", "payment_collection_id": "pay_col_01K46A7HVP7A53RDGYDKKSQQ6Q"}}}}, "payload": {"id": "cart_01K469MYXP3N5C7HQYSXY9ZBMY"}, "compensate": {}}, "errors": []}	done	2025-09-02 22:55:38.453	2025-09-02 22:55:39.536	\N	259200	01K46A96XYXRCE01BB8F96EBQK
\.


--
-- Name: link_module_migrations_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.link_module_migrations_id_seq', 100, true);


--
-- Name: mikro_orm_migrations_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.mikro_orm_migrations_id_seq', 126, true);


--
-- Name: order_change_action_ordering_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.order_change_action_ordering_seq', 12, true);


--
-- Name: order_claim_display_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.order_claim_display_id_seq', 1, false);


--
-- Name: order_display_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.order_display_id_seq', 12, true);


--
-- Name: order_exchange_display_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.order_exchange_display_id_seq', 1, false);


--
-- Name: return_display_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.return_display_id_seq', 1, false);


--
-- Name: script_migrations_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.script_migrations_id_seq', 2, true);


--
-- Name: account_holder account_holder_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.account_holder
    ADD CONSTRAINT account_holder_pkey PRIMARY KEY (id);


--
-- Name: api_key api_key_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.api_key
    ADD CONSTRAINT api_key_pkey PRIMARY KEY (id);


--
-- Name: application_method_buy_rules application_method_buy_rules_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.application_method_buy_rules
    ADD CONSTRAINT application_method_buy_rules_pkey PRIMARY KEY (application_method_id, promotion_rule_id);


--
-- Name: application_method_target_rules application_method_target_rules_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.application_method_target_rules
    ADD CONSTRAINT application_method_target_rules_pkey PRIMARY KEY (application_method_id, promotion_rule_id);


--
-- Name: approval approval_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.approval
    ADD CONSTRAINT approval_pkey PRIMARY KEY (id);


--
-- Name: approval_settings approval_settings_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.approval_settings
    ADD CONSTRAINT approval_settings_pkey PRIMARY KEY (id);


--
-- Name: approval_status approval_status_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.approval_status
    ADD CONSTRAINT approval_status_pkey PRIMARY KEY (id);


--
-- Name: auth_identity auth_identity_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.auth_identity
    ADD CONSTRAINT auth_identity_pkey PRIMARY KEY (id);


--
-- Name: capture capture_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.capture
    ADD CONSTRAINT capture_pkey PRIMARY KEY (id);


--
-- Name: cart_address cart_address_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.cart_address
    ADD CONSTRAINT cart_address_pkey PRIMARY KEY (id);


--
-- Name: cart_cart_approval_approval cart_cart_approval_approval_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.cart_cart_approval_approval
    ADD CONSTRAINT cart_cart_approval_approval_pkey PRIMARY KEY (cart_id, approval_id);


--
-- Name: cart_cart_approval_approval_status cart_cart_approval_approval_status_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.cart_cart_approval_approval_status
    ADD CONSTRAINT cart_cart_approval_approval_status_pkey PRIMARY KEY (cart_id, approval_status_id);


--
-- Name: cart_line_item_adjustment cart_line_item_adjustment_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.cart_line_item_adjustment
    ADD CONSTRAINT cart_line_item_adjustment_pkey PRIMARY KEY (id);


--
-- Name: cart_line_item cart_line_item_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.cart_line_item
    ADD CONSTRAINT cart_line_item_pkey PRIMARY KEY (id);


--
-- Name: cart_line_item_tax_line cart_line_item_tax_line_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.cart_line_item_tax_line
    ADD CONSTRAINT cart_line_item_tax_line_pkey PRIMARY KEY (id);


--
-- Name: cart_payment_collection cart_payment_collection_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.cart_payment_collection
    ADD CONSTRAINT cart_payment_collection_pkey PRIMARY KEY (cart_id, payment_collection_id);


--
-- Name: cart cart_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.cart
    ADD CONSTRAINT cart_pkey PRIMARY KEY (id);


--
-- Name: cart_promotion cart_promotion_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.cart_promotion
    ADD CONSTRAINT cart_promotion_pkey PRIMARY KEY (cart_id, promotion_id);


--
-- Name: cart_shipping_method_adjustment cart_shipping_method_adjustment_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.cart_shipping_method_adjustment
    ADD CONSTRAINT cart_shipping_method_adjustment_pkey PRIMARY KEY (id);


--
-- Name: cart_shipping_method cart_shipping_method_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.cart_shipping_method
    ADD CONSTRAINT cart_shipping_method_pkey PRIMARY KEY (id);


--
-- Name: cart_shipping_method_tax_line cart_shipping_method_tax_line_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.cart_shipping_method_tax_line
    ADD CONSTRAINT cart_shipping_method_tax_line_pkey PRIMARY KEY (id);


--
-- Name: company_company_approval_approval_settings company_company_approval_approval_settings_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.company_company_approval_approval_settings
    ADD CONSTRAINT company_company_approval_approval_settings_pkey PRIMARY KEY (company_id, approval_settings_id);


--
-- Name: company_company_cart_cart company_company_cart_cart_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.company_company_cart_cart
    ADD CONSTRAINT company_company_cart_cart_pkey PRIMARY KEY (company_id, cart_id);


--
-- Name: company_company_customer_customer_group company_company_customer_customer_group_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.company_company_customer_customer_group
    ADD CONSTRAINT company_company_customer_customer_group_pkey PRIMARY KEY (company_id, customer_group_id);


--
-- Name: company_employee_customer_customer company_employee_customer_customer_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.company_employee_customer_customer
    ADD CONSTRAINT company_employee_customer_customer_pkey PRIMARY KEY (employee_id, customer_id);


--
-- Name: company company_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.company
    ADD CONSTRAINT company_pkey PRIMARY KEY (id);


--
-- Name: credit_line credit_line_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.credit_line
    ADD CONSTRAINT credit_line_pkey PRIMARY KEY (id);


--
-- Name: currency currency_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.currency
    ADD CONSTRAINT currency_pkey PRIMARY KEY (code);


--
-- Name: customer_account_holder customer_account_holder_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.customer_account_holder
    ADD CONSTRAINT customer_account_holder_pkey PRIMARY KEY (customer_id, account_holder_id);


--
-- Name: customer_address customer_address_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.customer_address
    ADD CONSTRAINT customer_address_pkey PRIMARY KEY (id);


--
-- Name: customer_group_customer customer_group_customer_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.customer_group_customer
    ADD CONSTRAINT customer_group_customer_pkey PRIMARY KEY (id);


--
-- Name: customer_group customer_group_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.customer_group
    ADD CONSTRAINT customer_group_pkey PRIMARY KEY (id);


--
-- Name: customer customer_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.customer
    ADD CONSTRAINT customer_pkey PRIMARY KEY (id);


--
-- Name: employee employee_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.employee
    ADD CONSTRAINT employee_pkey PRIMARY KEY (id);


--
-- Name: fulfillment_address fulfillment_address_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.fulfillment_address
    ADD CONSTRAINT fulfillment_address_pkey PRIMARY KEY (id);


--
-- Name: fulfillment_item fulfillment_item_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.fulfillment_item
    ADD CONSTRAINT fulfillment_item_pkey PRIMARY KEY (id);


--
-- Name: fulfillment_label fulfillment_label_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.fulfillment_label
    ADD CONSTRAINT fulfillment_label_pkey PRIMARY KEY (id);


--
-- Name: fulfillment fulfillment_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.fulfillment
    ADD CONSTRAINT fulfillment_pkey PRIMARY KEY (id);


--
-- Name: fulfillment_provider fulfillment_provider_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.fulfillment_provider
    ADD CONSTRAINT fulfillment_provider_pkey PRIMARY KEY (id);


--
-- Name: fulfillment_set fulfillment_set_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.fulfillment_set
    ADD CONSTRAINT fulfillment_set_pkey PRIMARY KEY (id);


--
-- Name: geo_zone geo_zone_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.geo_zone
    ADD CONSTRAINT geo_zone_pkey PRIMARY KEY (id);


--
-- Name: image image_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.image
    ADD CONSTRAINT image_pkey PRIMARY KEY (id);


--
-- Name: inventory_item inventory_item_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.inventory_item
    ADD CONSTRAINT inventory_item_pkey PRIMARY KEY (id);


--
-- Name: inventory_level inventory_level_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.inventory_level
    ADD CONSTRAINT inventory_level_pkey PRIMARY KEY (id);


--
-- Name: invite invite_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.invite
    ADD CONSTRAINT invite_pkey PRIMARY KEY (id);


--
-- Name: link_module_migrations link_module_migrations_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.link_module_migrations
    ADD CONSTRAINT link_module_migrations_pkey PRIMARY KEY (id);


--
-- Name: link_module_migrations link_module_migrations_table_name_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.link_module_migrations
    ADD CONSTRAINT link_module_migrations_table_name_key UNIQUE (table_name);


--
-- Name: location_fulfillment_provider location_fulfillment_provider_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.location_fulfillment_provider
    ADD CONSTRAINT location_fulfillment_provider_pkey PRIMARY KEY (stock_location_id, fulfillment_provider_id);


--
-- Name: location_fulfillment_set location_fulfillment_set_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.location_fulfillment_set
    ADD CONSTRAINT location_fulfillment_set_pkey PRIMARY KEY (stock_location_id, fulfillment_set_id);


--
-- Name: message message_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.message
    ADD CONSTRAINT message_pkey PRIMARY KEY (id);


--
-- Name: mikro_orm_migrations mikro_orm_migrations_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.mikro_orm_migrations
    ADD CONSTRAINT mikro_orm_migrations_pkey PRIMARY KEY (id);


--
-- Name: notification notification_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.notification
    ADD CONSTRAINT notification_pkey PRIMARY KEY (id);


--
-- Name: notification_provider notification_provider_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.notification_provider
    ADD CONSTRAINT notification_provider_pkey PRIMARY KEY (id);


--
-- Name: order_address order_address_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.order_address
    ADD CONSTRAINT order_address_pkey PRIMARY KEY (id);


--
-- Name: order_cart order_cart_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.order_cart
    ADD CONSTRAINT order_cart_pkey PRIMARY KEY (order_id, cart_id);


--
-- Name: order_change_action order_change_action_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.order_change_action
    ADD CONSTRAINT order_change_action_pkey PRIMARY KEY (id);


--
-- Name: order_change order_change_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.order_change
    ADD CONSTRAINT order_change_pkey PRIMARY KEY (id);


--
-- Name: order_claim_item_image order_claim_item_image_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.order_claim_item_image
    ADD CONSTRAINT order_claim_item_image_pkey PRIMARY KEY (id);


--
-- Name: order_claim_item order_claim_item_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.order_claim_item
    ADD CONSTRAINT order_claim_item_pkey PRIMARY KEY (id);


--
-- Name: order_claim order_claim_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.order_claim
    ADD CONSTRAINT order_claim_pkey PRIMARY KEY (id);


--
-- Name: order_credit_line order_credit_line_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.order_credit_line
    ADD CONSTRAINT order_credit_line_pkey PRIMARY KEY (id);


--
-- Name: order_exchange_item order_exchange_item_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.order_exchange_item
    ADD CONSTRAINT order_exchange_item_pkey PRIMARY KEY (id);


--
-- Name: order_exchange order_exchange_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.order_exchange
    ADD CONSTRAINT order_exchange_pkey PRIMARY KEY (id);


--
-- Name: order_fulfillment order_fulfillment_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.order_fulfillment
    ADD CONSTRAINT order_fulfillment_pkey PRIMARY KEY (order_id, fulfillment_id);


--
-- Name: order_item order_item_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.order_item
    ADD CONSTRAINT order_item_pkey PRIMARY KEY (id);


--
-- Name: order_line_item_adjustment order_line_item_adjustment_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.order_line_item_adjustment
    ADD CONSTRAINT order_line_item_adjustment_pkey PRIMARY KEY (id);


--
-- Name: order_line_item order_line_item_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.order_line_item
    ADD CONSTRAINT order_line_item_pkey PRIMARY KEY (id);


--
-- Name: order_line_item_tax_line order_line_item_tax_line_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.order_line_item_tax_line
    ADD CONSTRAINT order_line_item_tax_line_pkey PRIMARY KEY (id);


--
-- Name: order_order_company_company order_order_company_company_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.order_order_company_company
    ADD CONSTRAINT order_order_company_company_pkey PRIMARY KEY (order_id, company_id);


--
-- Name: order_payment_collection order_payment_collection_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.order_payment_collection
    ADD CONSTRAINT order_payment_collection_pkey PRIMARY KEY (order_id, payment_collection_id);


--
-- Name: order order_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public."order"
    ADD CONSTRAINT order_pkey PRIMARY KEY (id);


--
-- Name: order_promotion order_promotion_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.order_promotion
    ADD CONSTRAINT order_promotion_pkey PRIMARY KEY (order_id, promotion_id);


--
-- Name: order_shipping_method_adjustment order_shipping_method_adjustment_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.order_shipping_method_adjustment
    ADD CONSTRAINT order_shipping_method_adjustment_pkey PRIMARY KEY (id);


--
-- Name: order_shipping_method order_shipping_method_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.order_shipping_method
    ADD CONSTRAINT order_shipping_method_pkey PRIMARY KEY (id);


--
-- Name: order_shipping_method_tax_line order_shipping_method_tax_line_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.order_shipping_method_tax_line
    ADD CONSTRAINT order_shipping_method_tax_line_pkey PRIMARY KEY (id);


--
-- Name: order_shipping order_shipping_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.order_shipping
    ADD CONSTRAINT order_shipping_pkey PRIMARY KEY (id);


--
-- Name: order_summary order_summary_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.order_summary
    ADD CONSTRAINT order_summary_pkey PRIMARY KEY (id);


--
-- Name: order_transaction order_transaction_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.order_transaction
    ADD CONSTRAINT order_transaction_pkey PRIMARY KEY (id);


--
-- Name: payment_collection_payment_providers payment_collection_payment_providers_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.payment_collection_payment_providers
    ADD CONSTRAINT payment_collection_payment_providers_pkey PRIMARY KEY (payment_collection_id, payment_provider_id);


--
-- Name: payment_collection payment_collection_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.payment_collection
    ADD CONSTRAINT payment_collection_pkey PRIMARY KEY (id);


--
-- Name: payment payment_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.payment
    ADD CONSTRAINT payment_pkey PRIMARY KEY (id);


--
-- Name: payment_provider payment_provider_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.payment_provider
    ADD CONSTRAINT payment_provider_pkey PRIMARY KEY (id);


--
-- Name: payment_session payment_session_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.payment_session
    ADD CONSTRAINT payment_session_pkey PRIMARY KEY (id);


--
-- Name: price_list price_list_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.price_list
    ADD CONSTRAINT price_list_pkey PRIMARY KEY (id);


--
-- Name: price_list_rule price_list_rule_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.price_list_rule
    ADD CONSTRAINT price_list_rule_pkey PRIMARY KEY (id);


--
-- Name: price price_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.price
    ADD CONSTRAINT price_pkey PRIMARY KEY (id);


--
-- Name: price_preference price_preference_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.price_preference
    ADD CONSTRAINT price_preference_pkey PRIMARY KEY (id);


--
-- Name: price_rule price_rule_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.price_rule
    ADD CONSTRAINT price_rule_pkey PRIMARY KEY (id);


--
-- Name: price_set price_set_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.price_set
    ADD CONSTRAINT price_set_pkey PRIMARY KEY (id);


--
-- Name: product_category product_category_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.product_category
    ADD CONSTRAINT product_category_pkey PRIMARY KEY (id);


--
-- Name: product_category_product product_category_product_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.product_category_product
    ADD CONSTRAINT product_category_product_pkey PRIMARY KEY (product_id, product_category_id);


--
-- Name: product_collection product_collection_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.product_collection
    ADD CONSTRAINT product_collection_pkey PRIMARY KEY (id);


--
-- Name: product_option product_option_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.product_option
    ADD CONSTRAINT product_option_pkey PRIMARY KEY (id);


--
-- Name: product_option_value product_option_value_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.product_option_value
    ADD CONSTRAINT product_option_value_pkey PRIMARY KEY (id);


--
-- Name: product product_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.product
    ADD CONSTRAINT product_pkey PRIMARY KEY (id);


--
-- Name: product_sales_channel product_sales_channel_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.product_sales_channel
    ADD CONSTRAINT product_sales_channel_pkey PRIMARY KEY (product_id, sales_channel_id);


--
-- Name: product_shipping_profile product_shipping_profile_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.product_shipping_profile
    ADD CONSTRAINT product_shipping_profile_pkey PRIMARY KEY (product_id, shipping_profile_id);


--
-- Name: product_tag product_tag_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.product_tag
    ADD CONSTRAINT product_tag_pkey PRIMARY KEY (id);


--
-- Name: product_tags product_tags_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.product_tags
    ADD CONSTRAINT product_tags_pkey PRIMARY KEY (product_id, product_tag_id);


--
-- Name: product_type product_type_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.product_type
    ADD CONSTRAINT product_type_pkey PRIMARY KEY (id);


--
-- Name: product_variant_inventory_item product_variant_inventory_item_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.product_variant_inventory_item
    ADD CONSTRAINT product_variant_inventory_item_pkey PRIMARY KEY (variant_id, inventory_item_id);


--
-- Name: product_variant_option product_variant_option_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.product_variant_option
    ADD CONSTRAINT product_variant_option_pkey PRIMARY KEY (variant_id, option_value_id);


--
-- Name: product_variant product_variant_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.product_variant
    ADD CONSTRAINT product_variant_pkey PRIMARY KEY (id);


--
-- Name: product_variant_price_set product_variant_price_set_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.product_variant_price_set
    ADD CONSTRAINT product_variant_price_set_pkey PRIMARY KEY (variant_id, price_set_id);


--
-- Name: promotion_application_method promotion_application_method_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.promotion_application_method
    ADD CONSTRAINT promotion_application_method_pkey PRIMARY KEY (id);


--
-- Name: promotion_campaign_budget promotion_campaign_budget_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.promotion_campaign_budget
    ADD CONSTRAINT promotion_campaign_budget_pkey PRIMARY KEY (id);


--
-- Name: promotion_campaign promotion_campaign_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.promotion_campaign
    ADD CONSTRAINT promotion_campaign_pkey PRIMARY KEY (id);


--
-- Name: promotion promotion_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.promotion
    ADD CONSTRAINT promotion_pkey PRIMARY KEY (id);


--
-- Name: promotion_promotion_rule promotion_promotion_rule_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.promotion_promotion_rule
    ADD CONSTRAINT promotion_promotion_rule_pkey PRIMARY KEY (promotion_id, promotion_rule_id);


--
-- Name: promotion_rule promotion_rule_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.promotion_rule
    ADD CONSTRAINT promotion_rule_pkey PRIMARY KEY (id);


--
-- Name: promotion_rule_value promotion_rule_value_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.promotion_rule_value
    ADD CONSTRAINT promotion_rule_value_pkey PRIMARY KEY (id);


--
-- Name: provider_identity provider_identity_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.provider_identity
    ADD CONSTRAINT provider_identity_pkey PRIMARY KEY (id);


--
-- Name: publishable_api_key_sales_channel publishable_api_key_sales_channel_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.publishable_api_key_sales_channel
    ADD CONSTRAINT publishable_api_key_sales_channel_pkey PRIMARY KEY (publishable_key_id, sales_channel_id);


--
-- Name: quote quote_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.quote
    ADD CONSTRAINT quote_pkey PRIMARY KEY (id);


--
-- Name: refund refund_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.refund
    ADD CONSTRAINT refund_pkey PRIMARY KEY (id);


--
-- Name: refund_reason refund_reason_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.refund_reason
    ADD CONSTRAINT refund_reason_pkey PRIMARY KEY (id);


--
-- Name: region_country region_country_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.region_country
    ADD CONSTRAINT region_country_pkey PRIMARY KEY (iso_2);


--
-- Name: region_payment_provider region_payment_provider_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.region_payment_provider
    ADD CONSTRAINT region_payment_provider_pkey PRIMARY KEY (region_id, payment_provider_id);


--
-- Name: region region_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.region
    ADD CONSTRAINT region_pkey PRIMARY KEY (id);


--
-- Name: reservation_item reservation_item_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.reservation_item
    ADD CONSTRAINT reservation_item_pkey PRIMARY KEY (id);


--
-- Name: return_fulfillment return_fulfillment_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.return_fulfillment
    ADD CONSTRAINT return_fulfillment_pkey PRIMARY KEY (return_id, fulfillment_id);


--
-- Name: return_item return_item_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.return_item
    ADD CONSTRAINT return_item_pkey PRIMARY KEY (id);


--
-- Name: return return_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.return
    ADD CONSTRAINT return_pkey PRIMARY KEY (id);


--
-- Name: return_reason return_reason_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.return_reason
    ADD CONSTRAINT return_reason_pkey PRIMARY KEY (id);


--
-- Name: sales_channel sales_channel_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.sales_channel
    ADD CONSTRAINT sales_channel_pkey PRIMARY KEY (id);


--
-- Name: sales_channel_stock_location sales_channel_stock_location_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.sales_channel_stock_location
    ADD CONSTRAINT sales_channel_stock_location_pkey PRIMARY KEY (sales_channel_id, stock_location_id);


--
-- Name: script_migrations script_migrations_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.script_migrations
    ADD CONSTRAINT script_migrations_pkey PRIMARY KEY (id);


--
-- Name: service_zone service_zone_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.service_zone
    ADD CONSTRAINT service_zone_pkey PRIMARY KEY (id);


--
-- Name: shipping_option shipping_option_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.shipping_option
    ADD CONSTRAINT shipping_option_pkey PRIMARY KEY (id);


--
-- Name: shipping_option_price_set shipping_option_price_set_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.shipping_option_price_set
    ADD CONSTRAINT shipping_option_price_set_pkey PRIMARY KEY (shipping_option_id, price_set_id);


--
-- Name: shipping_option_rule shipping_option_rule_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.shipping_option_rule
    ADD CONSTRAINT shipping_option_rule_pkey PRIMARY KEY (id);


--
-- Name: shipping_option_type shipping_option_type_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.shipping_option_type
    ADD CONSTRAINT shipping_option_type_pkey PRIMARY KEY (id);


--
-- Name: shipping_profile shipping_profile_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.shipping_profile
    ADD CONSTRAINT shipping_profile_pkey PRIMARY KEY (id);


--
-- Name: stock_location_address stock_location_address_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.stock_location_address
    ADD CONSTRAINT stock_location_address_pkey PRIMARY KEY (id);


--
-- Name: stock_location stock_location_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.stock_location
    ADD CONSTRAINT stock_location_pkey PRIMARY KEY (id);


--
-- Name: store_currency store_currency_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.store_currency
    ADD CONSTRAINT store_currency_pkey PRIMARY KEY (id);


--
-- Name: store store_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.store
    ADD CONSTRAINT store_pkey PRIMARY KEY (id);


--
-- Name: tax_provider tax_provider_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.tax_provider
    ADD CONSTRAINT tax_provider_pkey PRIMARY KEY (id);


--
-- Name: tax_rate tax_rate_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.tax_rate
    ADD CONSTRAINT tax_rate_pkey PRIMARY KEY (id);


--
-- Name: tax_rate_rule tax_rate_rule_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.tax_rate_rule
    ADD CONSTRAINT tax_rate_rule_pkey PRIMARY KEY (id);


--
-- Name: tax_region tax_region_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.tax_region
    ADD CONSTRAINT tax_region_pkey PRIMARY KEY (id);


--
-- Name: user user_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public."user"
    ADD CONSTRAINT user_pkey PRIMARY KEY (id);


--
-- Name: workflow_execution workflow_execution_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.workflow_execution
    ADD CONSTRAINT workflow_execution_pkey PRIMARY KEY (workflow_id, transaction_id, run_id);


--
-- Name: IDX_account_holder_deleted_at; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_account_holder_deleted_at" ON public.account_holder USING btree (deleted_at) WHERE (deleted_at IS NULL);


--
-- Name: IDX_account_holder_id_5cb3a0c0; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_account_holder_id_5cb3a0c0" ON public.customer_account_holder USING btree (account_holder_id);


--
-- Name: IDX_account_holder_provider_id_external_id_unique; Type: INDEX; Schema: public; Owner: postgres
--

CREATE UNIQUE INDEX "IDX_account_holder_provider_id_external_id_unique" ON public.account_holder USING btree (provider_id, external_id) WHERE (deleted_at IS NULL);


--
-- Name: IDX_adjustment_item_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_adjustment_item_id" ON public.cart_line_item_adjustment USING btree (item_id) WHERE (deleted_at IS NULL);


--
-- Name: IDX_adjustment_shipping_method_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_adjustment_shipping_method_id" ON public.cart_shipping_method_adjustment USING btree (shipping_method_id) WHERE (deleted_at IS NULL);


--
-- Name: IDX_api_key_deleted_at; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_api_key_deleted_at" ON public.api_key USING btree (deleted_at) WHERE (deleted_at IS NULL);


--
-- Name: IDX_api_key_token_unique; Type: INDEX; Schema: public; Owner: postgres
--

CREATE UNIQUE INDEX "IDX_api_key_token_unique" ON public.api_key USING btree (token);


--
-- Name: IDX_api_key_type; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_api_key_type" ON public.api_key USING btree (type);


--
-- Name: IDX_application_method_allocation; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_application_method_allocation" ON public.promotion_application_method USING btree (allocation);


--
-- Name: IDX_application_method_target_type; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_application_method_target_type" ON public.promotion_application_method USING btree (target_type);


--
-- Name: IDX_application_method_type; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_application_method_type" ON public.promotion_application_method USING btree (type);


--
-- Name: IDX_approval_deleted_at; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_approval_deleted_at" ON public.approval USING btree (deleted_at) WHERE (deleted_at IS NULL);


--
-- Name: IDX_approval_id_6173ada0; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_approval_id_6173ada0" ON public.cart_cart_approval_approval USING btree (approval_id);


--
-- Name: IDX_approval_settings_deleted_at; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_approval_settings_deleted_at" ON public.approval_settings USING btree (deleted_at) WHERE (deleted_at IS NULL);


--
-- Name: IDX_approval_settings_id_-30aa2176; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_approval_settings_id_-30aa2176" ON public.company_company_approval_approval_settings USING btree (approval_settings_id);


--
-- Name: IDX_approval_status_deleted_at; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_approval_status_deleted_at" ON public.approval_status USING btree (deleted_at) WHERE (deleted_at IS NULL);


--
-- Name: IDX_approval_status_id_ad9c2dc3; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_approval_status_id_ad9c2dc3" ON public.cart_cart_approval_approval_status USING btree (approval_status_id);


--
-- Name: IDX_auth_identity_deleted_at; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_auth_identity_deleted_at" ON public.auth_identity USING btree (deleted_at) WHERE (deleted_at IS NULL);


--
-- Name: IDX_campaign_budget_type; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_campaign_budget_type" ON public.promotion_campaign_budget USING btree (type);


--
-- Name: IDX_capture_deleted_at; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_capture_deleted_at" ON public.capture USING btree (deleted_at);


--
-- Name: IDX_capture_payment_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_capture_payment_id" ON public.capture USING btree (payment_id) WHERE (deleted_at IS NULL);


--
-- Name: IDX_cart_address_deleted_at; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_cart_address_deleted_at" ON public.cart_address USING btree (deleted_at) WHERE (deleted_at IS NOT NULL);


--
-- Name: IDX_cart_billing_address_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_cart_billing_address_id" ON public.cart USING btree (billing_address_id) WHERE ((deleted_at IS NULL) AND (billing_address_id IS NOT NULL));


--
-- Name: IDX_cart_credit_line_reference_reference_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_cart_credit_line_reference_reference_id" ON public.credit_line USING btree (reference, reference_id) WHERE (deleted_at IS NOT NULL);


--
-- Name: IDX_cart_currency_code; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_cart_currency_code" ON public.cart USING btree (currency_code);


--
-- Name: IDX_cart_customer_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_cart_customer_id" ON public.cart USING btree (customer_id) WHERE ((deleted_at IS NULL) AND (customer_id IS NOT NULL));


--
-- Name: IDX_cart_deleted_at; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_cart_deleted_at" ON public.cart USING btree (deleted_at) WHERE (deleted_at IS NOT NULL);


--
-- Name: IDX_cart_id_-4a39f6c9; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_cart_id_-4a39f6c9" ON public.cart_payment_collection USING btree (cart_id);


--
-- Name: IDX_cart_id_-71069c16; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_cart_id_-71069c16" ON public.order_cart USING btree (cart_id);


--
-- Name: IDX_cart_id_-a9d4a70b; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_cart_id_-a9d4a70b" ON public.cart_promotion USING btree (cart_id);


--
-- Name: IDX_cart_id_6173ada0; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_cart_id_6173ada0" ON public.cart_cart_approval_approval USING btree (cart_id);


--
-- Name: IDX_cart_id_ad9c2dc3; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_cart_id_ad9c2dc3" ON public.cart_cart_approval_approval_status USING btree (cart_id);


--
-- Name: IDX_cart_id_ec91d584; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_cart_id_ec91d584" ON public.company_company_cart_cart USING btree (cart_id);


--
-- Name: IDX_cart_line_item_adjustment_deleted_at; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_cart_line_item_adjustment_deleted_at" ON public.cart_line_item_adjustment USING btree (deleted_at) WHERE (deleted_at IS NOT NULL);


--
-- Name: IDX_cart_line_item_adjustment_item_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_cart_line_item_adjustment_item_id" ON public.cart_line_item_adjustment USING btree (item_id) WHERE (deleted_at IS NULL);


--
-- Name: IDX_cart_line_item_cart_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_cart_line_item_cart_id" ON public.cart_line_item USING btree (cart_id) WHERE (deleted_at IS NULL);


--
-- Name: IDX_cart_line_item_deleted_at; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_cart_line_item_deleted_at" ON public.cart_line_item USING btree (deleted_at) WHERE (deleted_at IS NOT NULL);


--
-- Name: IDX_cart_line_item_tax_line_deleted_at; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_cart_line_item_tax_line_deleted_at" ON public.cart_line_item_tax_line USING btree (deleted_at) WHERE (deleted_at IS NOT NULL);


--
-- Name: IDX_cart_line_item_tax_line_item_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_cart_line_item_tax_line_item_id" ON public.cart_line_item_tax_line USING btree (item_id) WHERE (deleted_at IS NULL);


--
-- Name: IDX_cart_region_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_cart_region_id" ON public.cart USING btree (region_id) WHERE ((deleted_at IS NULL) AND (region_id IS NOT NULL));


--
-- Name: IDX_cart_sales_channel_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_cart_sales_channel_id" ON public.cart USING btree (sales_channel_id) WHERE ((deleted_at IS NULL) AND (sales_channel_id IS NOT NULL));


--
-- Name: IDX_cart_shipping_address_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_cart_shipping_address_id" ON public.cart USING btree (shipping_address_id) WHERE ((deleted_at IS NULL) AND (shipping_address_id IS NOT NULL));


--
-- Name: IDX_cart_shipping_method_adjustment_deleted_at; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_cart_shipping_method_adjustment_deleted_at" ON public.cart_shipping_method_adjustment USING btree (deleted_at) WHERE (deleted_at IS NOT NULL);


--
-- Name: IDX_cart_shipping_method_adjustment_shipping_method_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_cart_shipping_method_adjustment_shipping_method_id" ON public.cart_shipping_method_adjustment USING btree (shipping_method_id) WHERE (deleted_at IS NULL);


--
-- Name: IDX_cart_shipping_method_cart_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_cart_shipping_method_cart_id" ON public.cart_shipping_method USING btree (cart_id) WHERE (deleted_at IS NULL);


--
-- Name: IDX_cart_shipping_method_deleted_at; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_cart_shipping_method_deleted_at" ON public.cart_shipping_method USING btree (deleted_at) WHERE (deleted_at IS NOT NULL);


--
-- Name: IDX_cart_shipping_method_tax_line_deleted_at; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_cart_shipping_method_tax_line_deleted_at" ON public.cart_shipping_method_tax_line USING btree (deleted_at) WHERE (deleted_at IS NOT NULL);


--
-- Name: IDX_cart_shipping_method_tax_line_shipping_method_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_cart_shipping_method_tax_line_shipping_method_id" ON public.cart_shipping_method_tax_line USING btree (shipping_method_id) WHERE (deleted_at IS NULL);


--
-- Name: IDX_category_handle_unique; Type: INDEX; Schema: public; Owner: postgres
--

CREATE UNIQUE INDEX "IDX_category_handle_unique" ON public.product_category USING btree (handle) WHERE (deleted_at IS NULL);


--
-- Name: IDX_collection_handle_unique; Type: INDEX; Schema: public; Owner: postgres
--

CREATE UNIQUE INDEX "IDX_collection_handle_unique" ON public.product_collection USING btree (handle) WHERE (deleted_at IS NULL);


--
-- Name: IDX_company_deleted_at; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_company_deleted_at" ON public.company USING btree (deleted_at) WHERE (deleted_at IS NULL);


--
-- Name: IDX_company_id_-30aa2176; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_company_id_-30aa2176" ON public.company_company_approval_approval_settings USING btree (company_id);


--
-- Name: IDX_company_id_133374bc8; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_company_id_133374bc8" ON public.order_order_company_company USING btree (company_id);


--
-- Name: IDX_company_id_194bf6160; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_company_id_194bf6160" ON public.company_company_customer_customer_group USING btree (company_id);


--
-- Name: IDX_company_id_ec91d584; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_company_id_ec91d584" ON public.company_company_cart_cart USING btree (company_id);


--
-- Name: IDX_credit_line_cart_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_credit_line_cart_id" ON public.credit_line USING btree (cart_id) WHERE (deleted_at IS NULL);


--
-- Name: IDX_credit_line_deleted_at; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_credit_line_deleted_at" ON public.credit_line USING btree (deleted_at) WHERE (deleted_at IS NULL);


--
-- Name: IDX_customer_address_customer_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_customer_address_customer_id" ON public.customer_address USING btree (customer_id);


--
-- Name: IDX_customer_address_deleted_at; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_customer_address_deleted_at" ON public.customer_address USING btree (deleted_at) WHERE (deleted_at IS NULL);


--
-- Name: IDX_customer_address_unique_customer_billing; Type: INDEX; Schema: public; Owner: postgres
--

CREATE UNIQUE INDEX "IDX_customer_address_unique_customer_billing" ON public.customer_address USING btree (customer_id) WHERE (is_default_billing = true);


--
-- Name: IDX_customer_address_unique_customer_shipping; Type: INDEX; Schema: public; Owner: postgres
--

CREATE UNIQUE INDEX "IDX_customer_address_unique_customer_shipping" ON public.customer_address USING btree (customer_id) WHERE (is_default_shipping = true);


--
-- Name: IDX_customer_deleted_at; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_customer_deleted_at" ON public.customer USING btree (deleted_at) WHERE (deleted_at IS NULL);


--
-- Name: IDX_customer_email_has_account_unique; Type: INDEX; Schema: public; Owner: postgres
--

CREATE UNIQUE INDEX "IDX_customer_email_has_account_unique" ON public.customer USING btree (email, has_account) WHERE (deleted_at IS NULL);


--
-- Name: IDX_customer_group_customer_customer_group_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_customer_group_customer_customer_group_id" ON public.customer_group_customer USING btree (customer_group_id) WHERE (deleted_at IS NULL);


--
-- Name: IDX_customer_group_customer_customer_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_customer_group_customer_customer_id" ON public.customer_group_customer USING btree (customer_id);


--
-- Name: IDX_customer_group_customer_deleted_at; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_customer_group_customer_deleted_at" ON public.customer_group_customer USING btree (deleted_at) WHERE (deleted_at IS NULL);


--
-- Name: IDX_customer_group_deleted_at; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_customer_group_deleted_at" ON public.customer_group USING btree (deleted_at) WHERE (deleted_at IS NULL);


--
-- Name: IDX_customer_group_id_194bf6160; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_customer_group_id_194bf6160" ON public.company_company_customer_customer_group USING btree (customer_group_id);


--
-- Name: IDX_customer_group_name; Type: INDEX; Schema: public; Owner: postgres
--

CREATE UNIQUE INDEX "IDX_customer_group_name" ON public.customer_group USING btree (name) WHERE (deleted_at IS NULL);


--
-- Name: IDX_customer_group_name_unique; Type: INDEX; Schema: public; Owner: postgres
--

CREATE UNIQUE INDEX "IDX_customer_group_name_unique" ON public.customer_group USING btree (name) WHERE (deleted_at IS NULL);


--
-- Name: IDX_customer_id_5cb3a0c0; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_customer_id_5cb3a0c0" ON public.customer_account_holder USING btree (customer_id);


--
-- Name: IDX_customer_id_a0a7245d; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_customer_id_a0a7245d" ON public.company_employee_customer_customer USING btree (customer_id);


--
-- Name: IDX_deleted_at_-1d67bae40; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_deleted_at_-1d67bae40" ON public.publishable_api_key_sales_channel USING btree (deleted_at);


--
-- Name: IDX_deleted_at_-1e5992737; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_deleted_at_-1e5992737" ON public.location_fulfillment_provider USING btree (deleted_at);


--
-- Name: IDX_deleted_at_-30aa2176; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_deleted_at_-30aa2176" ON public.company_company_approval_approval_settings USING btree (deleted_at);


--
-- Name: IDX_deleted_at_-31ea43a; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_deleted_at_-31ea43a" ON public.return_fulfillment USING btree (deleted_at);


--
-- Name: IDX_deleted_at_-4a39f6c9; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_deleted_at_-4a39f6c9" ON public.cart_payment_collection USING btree (deleted_at);


--
-- Name: IDX_deleted_at_-71069c16; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_deleted_at_-71069c16" ON public.order_cart USING btree (deleted_at);


--
-- Name: IDX_deleted_at_-71518339; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_deleted_at_-71518339" ON public.order_promotion USING btree (deleted_at);


--
-- Name: IDX_deleted_at_-a9d4a70b; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_deleted_at_-a9d4a70b" ON public.cart_promotion USING btree (deleted_at);


--
-- Name: IDX_deleted_at_-e88adb96; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_deleted_at_-e88adb96" ON public.location_fulfillment_set USING btree (deleted_at);


--
-- Name: IDX_deleted_at_-e8d2543e; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_deleted_at_-e8d2543e" ON public.order_fulfillment USING btree (deleted_at);


--
-- Name: IDX_deleted_at_133374bc8; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_deleted_at_133374bc8" ON public.order_order_company_company USING btree (deleted_at);


--
-- Name: IDX_deleted_at_17a262437; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_deleted_at_17a262437" ON public.product_shipping_profile USING btree (deleted_at);


--
-- Name: IDX_deleted_at_17b4c4e35; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_deleted_at_17b4c4e35" ON public.product_variant_inventory_item USING btree (deleted_at);


--
-- Name: IDX_deleted_at_194bf6160; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_deleted_at_194bf6160" ON public.company_company_customer_customer_group USING btree (deleted_at);


--
-- Name: IDX_deleted_at_1c934dab0; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_deleted_at_1c934dab0" ON public.region_payment_provider USING btree (deleted_at);


--
-- Name: IDX_deleted_at_20b454295; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_deleted_at_20b454295" ON public.product_sales_channel USING btree (deleted_at);


--
-- Name: IDX_deleted_at_26d06f470; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_deleted_at_26d06f470" ON public.sales_channel_stock_location USING btree (deleted_at);


--
-- Name: IDX_deleted_at_52b23597; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_deleted_at_52b23597" ON public.product_variant_price_set USING btree (deleted_at);


--
-- Name: IDX_deleted_at_5cb3a0c0; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_deleted_at_5cb3a0c0" ON public.customer_account_holder USING btree (deleted_at);


--
-- Name: IDX_deleted_at_6173ada0; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_deleted_at_6173ada0" ON public.cart_cart_approval_approval USING btree (deleted_at);


--
-- Name: IDX_deleted_at_a0a7245d; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_deleted_at_a0a7245d" ON public.company_employee_customer_customer USING btree (deleted_at);


--
-- Name: IDX_deleted_at_ad9c2dc3; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_deleted_at_ad9c2dc3" ON public.cart_cart_approval_approval_status USING btree (deleted_at);


--
-- Name: IDX_deleted_at_ba32fa9c; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_deleted_at_ba32fa9c" ON public.shipping_option_price_set USING btree (deleted_at);


--
-- Name: IDX_deleted_at_ec91d584; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_deleted_at_ec91d584" ON public.company_company_cart_cart USING btree (deleted_at);


--
-- Name: IDX_deleted_at_f42b9949; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_deleted_at_f42b9949" ON public.order_payment_collection USING btree (deleted_at);


--
-- Name: IDX_employee_company_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_employee_company_id" ON public.employee USING btree (company_id) WHERE (deleted_at IS NULL);


--
-- Name: IDX_employee_deleted_at; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_employee_deleted_at" ON public.employee USING btree (deleted_at) WHERE (deleted_at IS NULL);


--
-- Name: IDX_employee_id_a0a7245d; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_employee_id_a0a7245d" ON public.company_employee_customer_customer USING btree (employee_id);


--
-- Name: IDX_fulfillment_address_deleted_at; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_fulfillment_address_deleted_at" ON public.fulfillment_address USING btree (deleted_at) WHERE (deleted_at IS NOT NULL);


--
-- Name: IDX_fulfillment_deleted_at; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_fulfillment_deleted_at" ON public.fulfillment USING btree (deleted_at) WHERE (deleted_at IS NOT NULL);


--
-- Name: IDX_fulfillment_id_-31ea43a; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_fulfillment_id_-31ea43a" ON public.return_fulfillment USING btree (fulfillment_id);


--
-- Name: IDX_fulfillment_id_-e8d2543e; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_fulfillment_id_-e8d2543e" ON public.order_fulfillment USING btree (fulfillment_id);


--
-- Name: IDX_fulfillment_item_deleted_at; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_fulfillment_item_deleted_at" ON public.fulfillment_item USING btree (deleted_at) WHERE (deleted_at IS NOT NULL);


--
-- Name: IDX_fulfillment_item_fulfillment_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_fulfillment_item_fulfillment_id" ON public.fulfillment_item USING btree (fulfillment_id) WHERE (deleted_at IS NULL);


--
-- Name: IDX_fulfillment_item_inventory_item_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_fulfillment_item_inventory_item_id" ON public.fulfillment_item USING btree (inventory_item_id) WHERE (deleted_at IS NULL);


--
-- Name: IDX_fulfillment_item_line_item_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_fulfillment_item_line_item_id" ON public.fulfillment_item USING btree (line_item_id) WHERE (deleted_at IS NULL);


--
-- Name: IDX_fulfillment_label_deleted_at; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_fulfillment_label_deleted_at" ON public.fulfillment_label USING btree (deleted_at) WHERE (deleted_at IS NOT NULL);


--
-- Name: IDX_fulfillment_label_fulfillment_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_fulfillment_label_fulfillment_id" ON public.fulfillment_label USING btree (fulfillment_id) WHERE (deleted_at IS NULL);


--
-- Name: IDX_fulfillment_location_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_fulfillment_location_id" ON public.fulfillment USING btree (location_id) WHERE (deleted_at IS NULL);


--
-- Name: IDX_fulfillment_provider_deleted_at; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_fulfillment_provider_deleted_at" ON public.fulfillment_provider USING btree (deleted_at) WHERE (deleted_at IS NULL);


--
-- Name: IDX_fulfillment_provider_id_-1e5992737; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_fulfillment_provider_id_-1e5992737" ON public.location_fulfillment_provider USING btree (fulfillment_provider_id);


--
-- Name: IDX_fulfillment_set_deleted_at; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_fulfillment_set_deleted_at" ON public.fulfillment_set USING btree (deleted_at) WHERE (deleted_at IS NOT NULL);


--
-- Name: IDX_fulfillment_set_id_-e88adb96; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_fulfillment_set_id_-e88adb96" ON public.location_fulfillment_set USING btree (fulfillment_set_id);


--
-- Name: IDX_fulfillment_set_name_unique; Type: INDEX; Schema: public; Owner: postgres
--

CREATE UNIQUE INDEX "IDX_fulfillment_set_name_unique" ON public.fulfillment_set USING btree (name) WHERE (deleted_at IS NULL);


--
-- Name: IDX_fulfillment_shipping_option_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_fulfillment_shipping_option_id" ON public.fulfillment USING btree (shipping_option_id) WHERE (deleted_at IS NULL);


--
-- Name: IDX_geo_zone_city; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_geo_zone_city" ON public.geo_zone USING btree (city) WHERE ((deleted_at IS NULL) AND (city IS NOT NULL));


--
-- Name: IDX_geo_zone_country_code; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_geo_zone_country_code" ON public.geo_zone USING btree (country_code) WHERE (deleted_at IS NULL);


--
-- Name: IDX_geo_zone_deleted_at; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_geo_zone_deleted_at" ON public.geo_zone USING btree (deleted_at) WHERE (deleted_at IS NOT NULL);


--
-- Name: IDX_geo_zone_province_code; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_geo_zone_province_code" ON public.geo_zone USING btree (province_code) WHERE ((deleted_at IS NULL) AND (province_code IS NOT NULL));


--
-- Name: IDX_geo_zone_service_zone_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_geo_zone_service_zone_id" ON public.geo_zone USING btree (service_zone_id) WHERE (deleted_at IS NULL);


--
-- Name: IDX_id_-1d67bae40; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_id_-1d67bae40" ON public.publishable_api_key_sales_channel USING btree (id);


--
-- Name: IDX_id_-1e5992737; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_id_-1e5992737" ON public.location_fulfillment_provider USING btree (id);


--
-- Name: IDX_id_-30aa2176; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_id_-30aa2176" ON public.company_company_approval_approval_settings USING btree (id);


--
-- Name: IDX_id_-31ea43a; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_id_-31ea43a" ON public.return_fulfillment USING btree (id);


--
-- Name: IDX_id_-4a39f6c9; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_id_-4a39f6c9" ON public.cart_payment_collection USING btree (id);


--
-- Name: IDX_id_-71069c16; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_id_-71069c16" ON public.order_cart USING btree (id);


--
-- Name: IDX_id_-71518339; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_id_-71518339" ON public.order_promotion USING btree (id);


--
-- Name: IDX_id_-a9d4a70b; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_id_-a9d4a70b" ON public.cart_promotion USING btree (id);


--
-- Name: IDX_id_-e88adb96; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_id_-e88adb96" ON public.location_fulfillment_set USING btree (id);


--
-- Name: IDX_id_-e8d2543e; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_id_-e8d2543e" ON public.order_fulfillment USING btree (id);


--
-- Name: IDX_id_133374bc8; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_id_133374bc8" ON public.order_order_company_company USING btree (id);


--
-- Name: IDX_id_17a262437; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_id_17a262437" ON public.product_shipping_profile USING btree (id);


--
-- Name: IDX_id_17b4c4e35; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_id_17b4c4e35" ON public.product_variant_inventory_item USING btree (id);


--
-- Name: IDX_id_194bf6160; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_id_194bf6160" ON public.company_company_customer_customer_group USING btree (id);


--
-- Name: IDX_id_1c934dab0; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_id_1c934dab0" ON public.region_payment_provider USING btree (id);


--
-- Name: IDX_id_20b454295; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_id_20b454295" ON public.product_sales_channel USING btree (id);


--
-- Name: IDX_id_26d06f470; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_id_26d06f470" ON public.sales_channel_stock_location USING btree (id);


--
-- Name: IDX_id_52b23597; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_id_52b23597" ON public.product_variant_price_set USING btree (id);


--
-- Name: IDX_id_5cb3a0c0; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_id_5cb3a0c0" ON public.customer_account_holder USING btree (id);


--
-- Name: IDX_id_6173ada0; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_id_6173ada0" ON public.cart_cart_approval_approval USING btree (id);


--
-- Name: IDX_id_a0a7245d; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_id_a0a7245d" ON public.company_employee_customer_customer USING btree (id);


--
-- Name: IDX_id_ad9c2dc3; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_id_ad9c2dc3" ON public.cart_cart_approval_approval_status USING btree (id);


--
-- Name: IDX_id_ba32fa9c; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_id_ba32fa9c" ON public.shipping_option_price_set USING btree (id);


--
-- Name: IDX_id_ec91d584; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_id_ec91d584" ON public.company_company_cart_cart USING btree (id);


--
-- Name: IDX_id_f42b9949; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_id_f42b9949" ON public.order_payment_collection USING btree (id);


--
-- Name: IDX_image_deleted_at; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_image_deleted_at" ON public.image USING btree (deleted_at) WHERE (deleted_at IS NULL);


--
-- Name: IDX_image_product_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_image_product_id" ON public.image USING btree (product_id) WHERE (deleted_at IS NULL);


--
-- Name: IDX_inventory_item_deleted_at; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_inventory_item_deleted_at" ON public.inventory_item USING btree (deleted_at) WHERE (deleted_at IS NOT NULL);


--
-- Name: IDX_inventory_item_id_17b4c4e35; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_inventory_item_id_17b4c4e35" ON public.product_variant_inventory_item USING btree (inventory_item_id);


--
-- Name: IDX_inventory_item_sku; Type: INDEX; Schema: public; Owner: postgres
--

CREATE UNIQUE INDEX "IDX_inventory_item_sku" ON public.inventory_item USING btree (sku) WHERE (deleted_at IS NULL);


--
-- Name: IDX_inventory_level_deleted_at; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_inventory_level_deleted_at" ON public.inventory_level USING btree (deleted_at) WHERE (deleted_at IS NOT NULL);


--
-- Name: IDX_inventory_level_inventory_item_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_inventory_level_inventory_item_id" ON public.inventory_level USING btree (inventory_item_id) WHERE (deleted_at IS NULL);


--
-- Name: IDX_inventory_level_item_location; Type: INDEX; Schema: public; Owner: postgres
--

CREATE UNIQUE INDEX "IDX_inventory_level_item_location" ON public.inventory_level USING btree (inventory_item_id, location_id) WHERE (deleted_at IS NULL);


--
-- Name: IDX_inventory_level_location_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_inventory_level_location_id" ON public.inventory_level USING btree (location_id) WHERE (deleted_at IS NULL);


--
-- Name: IDX_inventory_level_location_id_inventory_item_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE UNIQUE INDEX "IDX_inventory_level_location_id_inventory_item_id" ON public.inventory_level USING btree (inventory_item_id, location_id) WHERE (deleted_at IS NULL);


--
-- Name: IDX_invite_deleted_at; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_invite_deleted_at" ON public.invite USING btree (deleted_at) WHERE (deleted_at IS NOT NULL);


--
-- Name: IDX_invite_email_unique; Type: INDEX; Schema: public; Owner: postgres
--

CREATE UNIQUE INDEX "IDX_invite_email_unique" ON public.invite USING btree (email) WHERE (deleted_at IS NULL);


--
-- Name: IDX_invite_token; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_invite_token" ON public.invite USING btree (token) WHERE (deleted_at IS NULL);


--
-- Name: IDX_line_item_adjustment_promotion_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_line_item_adjustment_promotion_id" ON public.cart_line_item_adjustment USING btree (promotion_id) WHERE ((deleted_at IS NULL) AND (promotion_id IS NOT NULL));


--
-- Name: IDX_line_item_cart_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_line_item_cart_id" ON public.cart_line_item USING btree (cart_id) WHERE (deleted_at IS NULL);


--
-- Name: IDX_line_item_product_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_line_item_product_id" ON public.cart_line_item USING btree (product_id) WHERE ((deleted_at IS NULL) AND (product_id IS NOT NULL));


--
-- Name: IDX_line_item_product_type_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_line_item_product_type_id" ON public.cart_line_item USING btree (product_type_id) WHERE ((deleted_at IS NULL) AND (product_type_id IS NOT NULL));


--
-- Name: IDX_line_item_tax_line_tax_rate_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_line_item_tax_line_tax_rate_id" ON public.cart_line_item_tax_line USING btree (tax_rate_id) WHERE ((deleted_at IS NULL) AND (tax_rate_id IS NOT NULL));


--
-- Name: IDX_line_item_variant_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_line_item_variant_id" ON public.cart_line_item USING btree (variant_id) WHERE ((deleted_at IS NULL) AND (variant_id IS NOT NULL));


--
-- Name: IDX_message_deleted_at; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_message_deleted_at" ON public.message USING btree (deleted_at) WHERE (deleted_at IS NULL);


--
-- Name: IDX_message_quote_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_message_quote_id" ON public.message USING btree (quote_id) WHERE (deleted_at IS NULL);


--
-- Name: IDX_notification_deleted_at; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_notification_deleted_at" ON public.notification USING btree (deleted_at) WHERE (deleted_at IS NULL);


--
-- Name: IDX_notification_idempotency_key_unique; Type: INDEX; Schema: public; Owner: postgres
--

CREATE UNIQUE INDEX "IDX_notification_idempotency_key_unique" ON public.notification USING btree (idempotency_key) WHERE (deleted_at IS NULL);


--
-- Name: IDX_notification_provider_deleted_at; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_notification_provider_deleted_at" ON public.notification_provider USING btree (deleted_at) WHERE (deleted_at IS NULL);


--
-- Name: IDX_notification_provider_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_notification_provider_id" ON public.notification USING btree (provider_id);


--
-- Name: IDX_notification_receiver_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_notification_receiver_id" ON public.notification USING btree (receiver_id);


--
-- Name: IDX_option_product_id_title_unique; Type: INDEX; Schema: public; Owner: postgres
--

CREATE UNIQUE INDEX "IDX_option_product_id_title_unique" ON public.product_option USING btree (product_id, title) WHERE (deleted_at IS NULL);


--
-- Name: IDX_option_value_option_id_unique; Type: INDEX; Schema: public; Owner: postgres
--

CREATE UNIQUE INDEX "IDX_option_value_option_id_unique" ON public.product_option_value USING btree (option_id, value) WHERE (deleted_at IS NULL);


--
-- Name: IDX_order_address_customer_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_order_address_customer_id" ON public.order_address USING btree (customer_id);


--
-- Name: IDX_order_address_deleted_at; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_order_address_deleted_at" ON public.order_address USING btree (deleted_at) WHERE (deleted_at IS NULL);


--
-- Name: IDX_order_billing_address_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_order_billing_address_id" ON public."order" USING btree (billing_address_id) WHERE (deleted_at IS NULL);


--
-- Name: IDX_order_change_action_claim_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_order_change_action_claim_id" ON public.order_change_action USING btree (claim_id) WHERE ((claim_id IS NOT NULL) AND (deleted_at IS NULL));


--
-- Name: IDX_order_change_action_deleted_at; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_order_change_action_deleted_at" ON public.order_change_action USING btree (deleted_at);


--
-- Name: IDX_order_change_action_exchange_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_order_change_action_exchange_id" ON public.order_change_action USING btree (exchange_id) WHERE ((exchange_id IS NOT NULL) AND (deleted_at IS NULL));


--
-- Name: IDX_order_change_action_order_change_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_order_change_action_order_change_id" ON public.order_change_action USING btree (order_change_id);


--
-- Name: IDX_order_change_action_order_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_order_change_action_order_id" ON public.order_change_action USING btree (order_id);


--
-- Name: IDX_order_change_action_ordering; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_order_change_action_ordering" ON public.order_change_action USING btree (ordering);


--
-- Name: IDX_order_change_action_return_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_order_change_action_return_id" ON public.order_change_action USING btree (return_id) WHERE ((return_id IS NOT NULL) AND (deleted_at IS NULL));


--
-- Name: IDX_order_change_change_type; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_order_change_change_type" ON public.order_change USING btree (change_type);


--
-- Name: IDX_order_change_claim_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_order_change_claim_id" ON public.order_change USING btree (claim_id) WHERE ((claim_id IS NOT NULL) AND (deleted_at IS NULL));


--
-- Name: IDX_order_change_deleted_at; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_order_change_deleted_at" ON public.order_change USING btree (deleted_at);


--
-- Name: IDX_order_change_exchange_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_order_change_exchange_id" ON public.order_change USING btree (exchange_id) WHERE ((exchange_id IS NOT NULL) AND (deleted_at IS NULL));


--
-- Name: IDX_order_change_order_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_order_change_order_id" ON public.order_change USING btree (order_id);


--
-- Name: IDX_order_change_order_id_version; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_order_change_order_id_version" ON public.order_change USING btree (order_id, version);


--
-- Name: IDX_order_change_return_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_order_change_return_id" ON public.order_change USING btree (return_id) WHERE ((return_id IS NOT NULL) AND (deleted_at IS NULL));


--
-- Name: IDX_order_change_status; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_order_change_status" ON public.order_change USING btree (status);


--
-- Name: IDX_order_claim_deleted_at; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_order_claim_deleted_at" ON public.order_claim USING btree (deleted_at) WHERE (deleted_at IS NULL);


--
-- Name: IDX_order_claim_display_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_order_claim_display_id" ON public.order_claim USING btree (display_id) WHERE (deleted_at IS NULL);


--
-- Name: IDX_order_claim_item_claim_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_order_claim_item_claim_id" ON public.order_claim_item USING btree (claim_id) WHERE (deleted_at IS NULL);


--
-- Name: IDX_order_claim_item_deleted_at; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_order_claim_item_deleted_at" ON public.order_claim_item USING btree (deleted_at) WHERE (deleted_at IS NULL);


--
-- Name: IDX_order_claim_item_image_claim_item_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_order_claim_item_image_claim_item_id" ON public.order_claim_item_image USING btree (claim_item_id) WHERE (deleted_at IS NOT NULL);


--
-- Name: IDX_order_claim_item_image_deleted_at; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_order_claim_item_image_deleted_at" ON public.order_claim_item_image USING btree (deleted_at) WHERE (deleted_at IS NOT NULL);


--
-- Name: IDX_order_claim_item_item_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_order_claim_item_item_id" ON public.order_claim_item USING btree (item_id) WHERE (deleted_at IS NULL);


--
-- Name: IDX_order_claim_order_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_order_claim_order_id" ON public.order_claim USING btree (order_id) WHERE (deleted_at IS NULL);


--
-- Name: IDX_order_claim_return_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_order_claim_return_id" ON public.order_claim USING btree (return_id) WHERE ((return_id IS NOT NULL) AND (deleted_at IS NULL));


--
-- Name: IDX_order_credit_line_deleted_at; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_order_credit_line_deleted_at" ON public.order_credit_line USING btree (deleted_at) WHERE (deleted_at IS NOT NULL);


--
-- Name: IDX_order_credit_line_order_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_order_credit_line_order_id" ON public.order_credit_line USING btree (order_id) WHERE (deleted_at IS NOT NULL);


--
-- Name: IDX_order_currency_code; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_order_currency_code" ON public."order" USING btree (currency_code) WHERE (deleted_at IS NULL);


--
-- Name: IDX_order_customer_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_order_customer_id" ON public."order" USING btree (customer_id) WHERE (deleted_at IS NULL);


--
-- Name: IDX_order_deleted_at; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_order_deleted_at" ON public."order" USING btree (deleted_at);


--
-- Name: IDX_order_display_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_order_display_id" ON public."order" USING btree (display_id) WHERE (deleted_at IS NULL);


--
-- Name: IDX_order_exchange_deleted_at; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_order_exchange_deleted_at" ON public.order_exchange USING btree (deleted_at) WHERE (deleted_at IS NULL);


--
-- Name: IDX_order_exchange_display_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_order_exchange_display_id" ON public.order_exchange USING btree (display_id) WHERE (deleted_at IS NULL);


--
-- Name: IDX_order_exchange_item_deleted_at; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_order_exchange_item_deleted_at" ON public.order_exchange_item USING btree (deleted_at) WHERE (deleted_at IS NULL);


--
-- Name: IDX_order_exchange_item_exchange_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_order_exchange_item_exchange_id" ON public.order_exchange_item USING btree (exchange_id) WHERE (deleted_at IS NULL);


--
-- Name: IDX_order_exchange_item_item_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_order_exchange_item_item_id" ON public.order_exchange_item USING btree (item_id) WHERE (deleted_at IS NULL);


--
-- Name: IDX_order_exchange_order_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_order_exchange_order_id" ON public.order_exchange USING btree (order_id) WHERE (deleted_at IS NULL);


--
-- Name: IDX_order_exchange_return_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_order_exchange_return_id" ON public.order_exchange USING btree (return_id) WHERE ((return_id IS NOT NULL) AND (deleted_at IS NULL));


--
-- Name: IDX_order_id_-71069c16; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_order_id_-71069c16" ON public.order_cart USING btree (order_id);


--
-- Name: IDX_order_id_-71518339; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_order_id_-71518339" ON public.order_promotion USING btree (order_id);


--
-- Name: IDX_order_id_-e8d2543e; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_order_id_-e8d2543e" ON public.order_fulfillment USING btree (order_id);


--
-- Name: IDX_order_id_133374bc8; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_order_id_133374bc8" ON public.order_order_company_company USING btree (order_id);


--
-- Name: IDX_order_id_f42b9949; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_order_id_f42b9949" ON public.order_payment_collection USING btree (order_id);


--
-- Name: IDX_order_is_draft_order; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_order_is_draft_order" ON public."order" USING btree (is_draft_order) WHERE (deleted_at IS NULL);


--
-- Name: IDX_order_item_deleted_at; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_order_item_deleted_at" ON public.order_item USING btree (deleted_at) WHERE (deleted_at IS NOT NULL);


--
-- Name: IDX_order_item_item_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_order_item_item_id" ON public.order_item USING btree (item_id) WHERE (deleted_at IS NULL);


--
-- Name: IDX_order_item_order_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_order_item_order_id" ON public.order_item USING btree (order_id) WHERE (deleted_at IS NULL);


--
-- Name: IDX_order_item_order_id_version; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_order_item_order_id_version" ON public.order_item USING btree (order_id, version) WHERE (deleted_at IS NULL);


--
-- Name: IDX_order_line_item_adjustment_item_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_order_line_item_adjustment_item_id" ON public.order_line_item_adjustment USING btree (item_id) WHERE (deleted_at IS NULL);


--
-- Name: IDX_order_line_item_product_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_order_line_item_product_id" ON public.order_line_item USING btree (product_id) WHERE (deleted_at IS NULL);


--
-- Name: IDX_order_line_item_tax_line_item_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_order_line_item_tax_line_item_id" ON public.order_line_item_tax_line USING btree (item_id) WHERE (deleted_at IS NULL);


--
-- Name: IDX_order_line_item_variant_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_order_line_item_variant_id" ON public.order_line_item USING btree (variant_id) WHERE (deleted_at IS NULL);


--
-- Name: IDX_order_region_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_order_region_id" ON public."order" USING btree (region_id) WHERE (deleted_at IS NULL);


--
-- Name: IDX_order_shipping_address_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_order_shipping_address_id" ON public."order" USING btree (shipping_address_id) WHERE (deleted_at IS NULL);


--
-- Name: IDX_order_shipping_claim_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_order_shipping_claim_id" ON public.order_shipping USING btree (claim_id) WHERE ((claim_id IS NOT NULL) AND (deleted_at IS NULL));


--
-- Name: IDX_order_shipping_deleted_at; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_order_shipping_deleted_at" ON public.order_shipping USING btree (deleted_at) WHERE (deleted_at IS NOT NULL);


--
-- Name: IDX_order_shipping_exchange_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_order_shipping_exchange_id" ON public.order_shipping USING btree (exchange_id) WHERE ((exchange_id IS NOT NULL) AND (deleted_at IS NULL));


--
-- Name: IDX_order_shipping_item_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_order_shipping_item_id" ON public.order_shipping USING btree (shipping_method_id) WHERE (deleted_at IS NULL);


--
-- Name: IDX_order_shipping_method_adjustment_shipping_method_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_order_shipping_method_adjustment_shipping_method_id" ON public.order_shipping_method_adjustment USING btree (shipping_method_id) WHERE (deleted_at IS NULL);


--
-- Name: IDX_order_shipping_method_shipping_option_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_order_shipping_method_shipping_option_id" ON public.order_shipping_method USING btree (shipping_option_id) WHERE (deleted_at IS NULL);


--
-- Name: IDX_order_shipping_method_tax_line_shipping_method_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_order_shipping_method_tax_line_shipping_method_id" ON public.order_shipping_method_tax_line USING btree (shipping_method_id) WHERE (deleted_at IS NULL);


--
-- Name: IDX_order_shipping_order_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_order_shipping_order_id" ON public.order_shipping USING btree (order_id) WHERE (deleted_at IS NULL);


--
-- Name: IDX_order_shipping_order_id_version; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_order_shipping_order_id_version" ON public.order_shipping USING btree (order_id, version) WHERE (deleted_at IS NULL);


--
-- Name: IDX_order_shipping_return_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_order_shipping_return_id" ON public.order_shipping USING btree (return_id) WHERE ((return_id IS NOT NULL) AND (deleted_at IS NULL));


--
-- Name: IDX_order_summary_deleted_at; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_order_summary_deleted_at" ON public.order_summary USING btree (deleted_at) WHERE (deleted_at IS NOT NULL);


--
-- Name: IDX_order_summary_order_id_version; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_order_summary_order_id_version" ON public.order_summary USING btree (order_id, version) WHERE (deleted_at IS NULL);


--
-- Name: IDX_order_transaction_claim_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_order_transaction_claim_id" ON public.order_transaction USING btree (claim_id) WHERE ((claim_id IS NOT NULL) AND (deleted_at IS NULL));


--
-- Name: IDX_order_transaction_currency_code; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_order_transaction_currency_code" ON public.order_transaction USING btree (currency_code) WHERE (deleted_at IS NULL);


--
-- Name: IDX_order_transaction_exchange_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_order_transaction_exchange_id" ON public.order_transaction USING btree (exchange_id) WHERE ((exchange_id IS NOT NULL) AND (deleted_at IS NULL));


--
-- Name: IDX_order_transaction_order_id_version; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_order_transaction_order_id_version" ON public.order_transaction USING btree (order_id, version) WHERE (deleted_at IS NULL);


--
-- Name: IDX_order_transaction_reference_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_order_transaction_reference_id" ON public.order_transaction USING btree (reference_id) WHERE (deleted_at IS NULL);


--
-- Name: IDX_order_transaction_return_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_order_transaction_return_id" ON public.order_transaction USING btree (return_id) WHERE ((return_id IS NOT NULL) AND (deleted_at IS NULL));


--
-- Name: IDX_payment_collection_deleted_at; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_payment_collection_deleted_at" ON public.payment_collection USING btree (deleted_at) WHERE (deleted_at IS NOT NULL);


--
-- Name: IDX_payment_collection_id_-4a39f6c9; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_payment_collection_id_-4a39f6c9" ON public.cart_payment_collection USING btree (payment_collection_id);


--
-- Name: IDX_payment_collection_id_f42b9949; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_payment_collection_id_f42b9949" ON public.order_payment_collection USING btree (payment_collection_id);


--
-- Name: IDX_payment_deleted_at; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_payment_deleted_at" ON public.payment USING btree (deleted_at) WHERE (deleted_at IS NOT NULL);


--
-- Name: IDX_payment_payment_collection_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_payment_payment_collection_id" ON public.payment USING btree (payment_collection_id) WHERE (deleted_at IS NULL);


--
-- Name: IDX_payment_payment_session_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_payment_payment_session_id" ON public.payment USING btree (payment_session_id);


--
-- Name: IDX_payment_payment_session_id_unique; Type: INDEX; Schema: public; Owner: postgres
--

CREATE UNIQUE INDEX "IDX_payment_payment_session_id_unique" ON public.payment USING btree (payment_session_id) WHERE (deleted_at IS NULL);


--
-- Name: IDX_payment_provider_deleted_at; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_payment_provider_deleted_at" ON public.payment_provider USING btree (deleted_at) WHERE (deleted_at IS NULL);


--
-- Name: IDX_payment_provider_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_payment_provider_id" ON public.payment USING btree (provider_id) WHERE (deleted_at IS NULL);


--
-- Name: IDX_payment_provider_id_1c934dab0; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_payment_provider_id_1c934dab0" ON public.region_payment_provider USING btree (payment_provider_id);


--
-- Name: IDX_payment_session_deleted_at; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_payment_session_deleted_at" ON public.payment_session USING btree (deleted_at);


--
-- Name: IDX_payment_session_payment_collection_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_payment_session_payment_collection_id" ON public.payment_session USING btree (payment_collection_id) WHERE (deleted_at IS NULL);


--
-- Name: IDX_price_currency_code; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_price_currency_code" ON public.price USING btree (currency_code) WHERE (deleted_at IS NULL);


--
-- Name: IDX_price_deleted_at; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_price_deleted_at" ON public.price USING btree (deleted_at) WHERE (deleted_at IS NOT NULL);


--
-- Name: IDX_price_list_deleted_at; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_price_list_deleted_at" ON public.price_list USING btree (deleted_at) WHERE (deleted_at IS NOT NULL);


--
-- Name: IDX_price_list_rule_attribute; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_price_list_rule_attribute" ON public.price_list_rule USING btree (attribute) WHERE (deleted_at IS NULL);


--
-- Name: IDX_price_list_rule_deleted_at; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_price_list_rule_deleted_at" ON public.price_list_rule USING btree (deleted_at) WHERE (deleted_at IS NOT NULL);


--
-- Name: IDX_price_list_rule_price_list_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_price_list_rule_price_list_id" ON public.price_list_rule USING btree (price_list_id) WHERE (deleted_at IS NOT NULL);


--
-- Name: IDX_price_preference_attribute_value; Type: INDEX; Schema: public; Owner: postgres
--

CREATE UNIQUE INDEX "IDX_price_preference_attribute_value" ON public.price_preference USING btree (attribute, value) WHERE (deleted_at IS NULL);


--
-- Name: IDX_price_preference_deleted_at; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_price_preference_deleted_at" ON public.price_preference USING btree (deleted_at) WHERE (deleted_at IS NOT NULL);


--
-- Name: IDX_price_price_list_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_price_price_list_id" ON public.price USING btree (price_list_id) WHERE (deleted_at IS NULL);


--
-- Name: IDX_price_price_set_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_price_price_set_id" ON public.price USING btree (price_set_id) WHERE (deleted_at IS NULL);


--
-- Name: IDX_price_rule_attribute; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_price_rule_attribute" ON public.price_rule USING btree (attribute) WHERE (deleted_at IS NULL);


--
-- Name: IDX_price_rule_attribute_value; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_price_rule_attribute_value" ON public.price_rule USING btree (attribute, value) WHERE (deleted_at IS NULL);


--
-- Name: IDX_price_rule_deleted_at; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_price_rule_deleted_at" ON public.price_rule USING btree (deleted_at) WHERE (deleted_at IS NOT NULL);


--
-- Name: IDX_price_rule_operator; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_price_rule_operator" ON public.price_rule USING btree (operator);


--
-- Name: IDX_price_rule_operator_value; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_price_rule_operator_value" ON public.price_rule USING btree (operator, value) WHERE (deleted_at IS NULL);


--
-- Name: IDX_price_rule_price_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_price_rule_price_id" ON public.price_rule USING btree (price_id) WHERE (deleted_at IS NULL);


--
-- Name: IDX_price_rule_price_id_attribute_operator_unique; Type: INDEX; Schema: public; Owner: postgres
--

CREATE UNIQUE INDEX "IDX_price_rule_price_id_attribute_operator_unique" ON public.price_rule USING btree (price_id, attribute, operator) WHERE (deleted_at IS NULL);


--
-- Name: IDX_price_set_deleted_at; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_price_set_deleted_at" ON public.price_set USING btree (deleted_at) WHERE (deleted_at IS NOT NULL);


--
-- Name: IDX_price_set_id_52b23597; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_price_set_id_52b23597" ON public.product_variant_price_set USING btree (price_set_id);


--
-- Name: IDX_price_set_id_ba32fa9c; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_price_set_id_ba32fa9c" ON public.shipping_option_price_set USING btree (price_set_id);


--
-- Name: IDX_product_category_deleted_at; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_product_category_deleted_at" ON public.product_collection USING btree (deleted_at);


--
-- Name: IDX_product_category_parent_category_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_product_category_parent_category_id" ON public.product_category USING btree (parent_category_id) WHERE (deleted_at IS NULL);


--
-- Name: IDX_product_category_path; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_product_category_path" ON public.product_category USING btree (mpath) WHERE (deleted_at IS NULL);


--
-- Name: IDX_product_collection_deleted_at; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_product_collection_deleted_at" ON public.product_collection USING btree (deleted_at);


--
-- Name: IDX_product_collection_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_product_collection_id" ON public.product USING btree (collection_id) WHERE (deleted_at IS NULL);


--
-- Name: IDX_product_deleted_at; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_product_deleted_at" ON public.product USING btree (deleted_at);


--
-- Name: IDX_product_handle_unique; Type: INDEX; Schema: public; Owner: postgres
--

CREATE UNIQUE INDEX "IDX_product_handle_unique" ON public.product USING btree (handle) WHERE (deleted_at IS NULL);


--
-- Name: IDX_product_id_17a262437; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_product_id_17a262437" ON public.product_shipping_profile USING btree (product_id);


--
-- Name: IDX_product_id_20b454295; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_product_id_20b454295" ON public.product_sales_channel USING btree (product_id);


--
-- Name: IDX_product_image_url; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_product_image_url" ON public.image USING btree (url) WHERE (deleted_at IS NULL);


--
-- Name: IDX_product_option_deleted_at; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_product_option_deleted_at" ON public.product_option USING btree (deleted_at);


--
-- Name: IDX_product_option_product_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_product_option_product_id" ON public.product_option USING btree (product_id) WHERE (deleted_at IS NULL);


--
-- Name: IDX_product_option_value_deleted_at; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_product_option_value_deleted_at" ON public.product_option_value USING btree (deleted_at);


--
-- Name: IDX_product_option_value_option_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_product_option_value_option_id" ON public.product_option_value USING btree (option_id) WHERE (deleted_at IS NULL);


--
-- Name: IDX_product_tag_deleted_at; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_product_tag_deleted_at" ON public.product_tag USING btree (deleted_at);


--
-- Name: IDX_product_type_deleted_at; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_product_type_deleted_at" ON public.product_type USING btree (deleted_at);


--
-- Name: IDX_product_type_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_product_type_id" ON public.product USING btree (type_id) WHERE (deleted_at IS NULL);


--
-- Name: IDX_product_variant_barcode_unique; Type: INDEX; Schema: public; Owner: postgres
--

CREATE UNIQUE INDEX "IDX_product_variant_barcode_unique" ON public.product_variant USING btree (barcode) WHERE (deleted_at IS NULL);


--
-- Name: IDX_product_variant_deleted_at; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_product_variant_deleted_at" ON public.product_variant USING btree (deleted_at);


--
-- Name: IDX_product_variant_ean_unique; Type: INDEX; Schema: public; Owner: postgres
--

CREATE UNIQUE INDEX "IDX_product_variant_ean_unique" ON public.product_variant USING btree (ean) WHERE (deleted_at IS NULL);


--
-- Name: IDX_product_variant_id_product_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_product_variant_id_product_id" ON public.product_variant USING btree (id, product_id) WHERE (deleted_at IS NULL);


--
-- Name: IDX_product_variant_product_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_product_variant_product_id" ON public.product_variant USING btree (product_id) WHERE (deleted_at IS NULL);


--
-- Name: IDX_product_variant_sku_unique; Type: INDEX; Schema: public; Owner: postgres
--

CREATE UNIQUE INDEX "IDX_product_variant_sku_unique" ON public.product_variant USING btree (sku) WHERE (deleted_at IS NULL);


--
-- Name: IDX_product_variant_upc_unique; Type: INDEX; Schema: public; Owner: postgres
--

CREATE UNIQUE INDEX "IDX_product_variant_upc_unique" ON public.product_variant USING btree (upc) WHERE (deleted_at IS NULL);


--
-- Name: IDX_promotion_application_method_currency_code; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_promotion_application_method_currency_code" ON public.promotion_application_method USING btree (currency_code) WHERE (deleted_at IS NOT NULL);


--
-- Name: IDX_promotion_application_method_deleted_at; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_promotion_application_method_deleted_at" ON public.promotion_application_method USING btree (deleted_at) WHERE (deleted_at IS NULL);


--
-- Name: IDX_promotion_application_method_promotion_id_unique; Type: INDEX; Schema: public; Owner: postgres
--

CREATE UNIQUE INDEX "IDX_promotion_application_method_promotion_id_unique" ON public.promotion_application_method USING btree (promotion_id) WHERE (deleted_at IS NULL);


--
-- Name: IDX_promotion_campaign_budget_campaign_id_unique; Type: INDEX; Schema: public; Owner: postgres
--

CREATE UNIQUE INDEX "IDX_promotion_campaign_budget_campaign_id_unique" ON public.promotion_campaign_budget USING btree (campaign_id) WHERE (deleted_at IS NULL);


--
-- Name: IDX_promotion_campaign_budget_deleted_at; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_promotion_campaign_budget_deleted_at" ON public.promotion_campaign_budget USING btree (deleted_at) WHERE (deleted_at IS NULL);


--
-- Name: IDX_promotion_campaign_campaign_identifier_unique; Type: INDEX; Schema: public; Owner: postgres
--

CREATE UNIQUE INDEX "IDX_promotion_campaign_campaign_identifier_unique" ON public.promotion_campaign USING btree (campaign_identifier) WHERE (deleted_at IS NULL);


--
-- Name: IDX_promotion_campaign_deleted_at; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_promotion_campaign_deleted_at" ON public.promotion_campaign USING btree (deleted_at) WHERE (deleted_at IS NULL);


--
-- Name: IDX_promotion_campaign_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_promotion_campaign_id" ON public.promotion USING btree (campaign_id) WHERE (deleted_at IS NULL);


--
-- Name: IDX_promotion_deleted_at; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_promotion_deleted_at" ON public.promotion USING btree (deleted_at) WHERE (deleted_at IS NULL);


--
-- Name: IDX_promotion_id_-71518339; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_promotion_id_-71518339" ON public.order_promotion USING btree (promotion_id);


--
-- Name: IDX_promotion_id_-a9d4a70b; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_promotion_id_-a9d4a70b" ON public.cart_promotion USING btree (promotion_id);


--
-- Name: IDX_promotion_rule_attribute; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_promotion_rule_attribute" ON public.promotion_rule USING btree (attribute);


--
-- Name: IDX_promotion_rule_deleted_at; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_promotion_rule_deleted_at" ON public.promotion_rule USING btree (deleted_at) WHERE (deleted_at IS NULL);


--
-- Name: IDX_promotion_rule_operator; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_promotion_rule_operator" ON public.promotion_rule USING btree (operator);


--
-- Name: IDX_promotion_rule_value_deleted_at; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_promotion_rule_value_deleted_at" ON public.promotion_rule_value USING btree (deleted_at) WHERE (deleted_at IS NULL);


--
-- Name: IDX_promotion_rule_value_promotion_rule_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_promotion_rule_value_promotion_rule_id" ON public.promotion_rule_value USING btree (promotion_rule_id) WHERE (deleted_at IS NULL);


--
-- Name: IDX_promotion_status; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_promotion_status" ON public.promotion USING btree (status) WHERE (deleted_at IS NULL);


--
-- Name: IDX_promotion_type; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_promotion_type" ON public.promotion USING btree (type);


--
-- Name: IDX_provider_identity_auth_identity_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_provider_identity_auth_identity_id" ON public.provider_identity USING btree (auth_identity_id);


--
-- Name: IDX_provider_identity_deleted_at; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_provider_identity_deleted_at" ON public.provider_identity USING btree (deleted_at) WHERE (deleted_at IS NULL);


--
-- Name: IDX_provider_identity_provider_entity_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE UNIQUE INDEX "IDX_provider_identity_provider_entity_id" ON public.provider_identity USING btree (entity_id, provider);


--
-- Name: IDX_publishable_key_id_-1d67bae40; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_publishable_key_id_-1d67bae40" ON public.publishable_api_key_sales_channel USING btree (publishable_key_id);


--
-- Name: IDX_quote_deleted_at; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_quote_deleted_at" ON public.quote USING btree (deleted_at) WHERE (deleted_at IS NULL);


--
-- Name: IDX_refund_deleted_at; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_refund_deleted_at" ON public.refund USING btree (deleted_at);


--
-- Name: IDX_refund_payment_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_refund_payment_id" ON public.refund USING btree (payment_id) WHERE (deleted_at IS NULL);


--
-- Name: IDX_refund_reason_deleted_at; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_refund_reason_deleted_at" ON public.refund_reason USING btree (deleted_at) WHERE (deleted_at IS NULL);


--
-- Name: IDX_refund_refund_reason_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_refund_refund_reason_id" ON public.refund USING btree (refund_reason_id) WHERE (deleted_at IS NULL);


--
-- Name: IDX_region_country_deleted_at; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_region_country_deleted_at" ON public.region_country USING btree (deleted_at) WHERE (deleted_at IS NULL);


--
-- Name: IDX_region_country_region_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_region_country_region_id" ON public.region_country USING btree (region_id) WHERE (deleted_at IS NULL);


--
-- Name: IDX_region_country_region_id_iso_2_unique; Type: INDEX; Schema: public; Owner: postgres
--

CREATE UNIQUE INDEX "IDX_region_country_region_id_iso_2_unique" ON public.region_country USING btree (region_id, iso_2);


--
-- Name: IDX_region_deleted_at; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_region_deleted_at" ON public.region USING btree (deleted_at) WHERE (deleted_at IS NOT NULL);


--
-- Name: IDX_region_id_1c934dab0; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_region_id_1c934dab0" ON public.region_payment_provider USING btree (region_id);


--
-- Name: IDX_reservation_item_deleted_at; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_reservation_item_deleted_at" ON public.reservation_item USING btree (deleted_at) WHERE (deleted_at IS NOT NULL);


--
-- Name: IDX_reservation_item_inventory_item_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_reservation_item_inventory_item_id" ON public.reservation_item USING btree (inventory_item_id) WHERE (deleted_at IS NULL);


--
-- Name: IDX_reservation_item_line_item_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_reservation_item_line_item_id" ON public.reservation_item USING btree (line_item_id) WHERE (deleted_at IS NULL);


--
-- Name: IDX_reservation_item_location_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_reservation_item_location_id" ON public.reservation_item USING btree (location_id) WHERE (deleted_at IS NULL);


--
-- Name: IDX_return_claim_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_return_claim_id" ON public.return USING btree (claim_id) WHERE ((claim_id IS NOT NULL) AND (deleted_at IS NULL));


--
-- Name: IDX_return_display_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_return_display_id" ON public.return USING btree (display_id) WHERE (deleted_at IS NULL);


--
-- Name: IDX_return_exchange_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_return_exchange_id" ON public.return USING btree (exchange_id) WHERE ((exchange_id IS NOT NULL) AND (deleted_at IS NULL));


--
-- Name: IDX_return_id_-31ea43a; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_return_id_-31ea43a" ON public.return_fulfillment USING btree (return_id);


--
-- Name: IDX_return_item_deleted_at; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_return_item_deleted_at" ON public.return_item USING btree (deleted_at) WHERE (deleted_at IS NULL);


--
-- Name: IDX_return_item_item_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_return_item_item_id" ON public.return_item USING btree (item_id) WHERE (deleted_at IS NULL);


--
-- Name: IDX_return_item_reason_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_return_item_reason_id" ON public.return_item USING btree (reason_id) WHERE (deleted_at IS NULL);


--
-- Name: IDX_return_item_return_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_return_item_return_id" ON public.return_item USING btree (return_id) WHERE (deleted_at IS NULL);


--
-- Name: IDX_return_order_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_return_order_id" ON public.return USING btree (order_id) WHERE (deleted_at IS NULL);


--
-- Name: IDX_return_reason_value; Type: INDEX; Schema: public; Owner: postgres
--

CREATE UNIQUE INDEX "IDX_return_reason_value" ON public.return_reason USING btree (value) WHERE (deleted_at IS NULL);


--
-- Name: IDX_sales_channel_deleted_at; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_sales_channel_deleted_at" ON public.sales_channel USING btree (deleted_at);


--
-- Name: IDX_sales_channel_id_-1d67bae40; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_sales_channel_id_-1d67bae40" ON public.publishable_api_key_sales_channel USING btree (sales_channel_id);


--
-- Name: IDX_sales_channel_id_20b454295; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_sales_channel_id_20b454295" ON public.product_sales_channel USING btree (sales_channel_id);


--
-- Name: IDX_sales_channel_id_26d06f470; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_sales_channel_id_26d06f470" ON public.sales_channel_stock_location USING btree (sales_channel_id);


--
-- Name: IDX_service_zone_deleted_at; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_service_zone_deleted_at" ON public.service_zone USING btree (deleted_at) WHERE (deleted_at IS NOT NULL);


--
-- Name: IDX_service_zone_fulfillment_set_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_service_zone_fulfillment_set_id" ON public.service_zone USING btree (fulfillment_set_id) WHERE (deleted_at IS NULL);


--
-- Name: IDX_service_zone_name_unique; Type: INDEX; Schema: public; Owner: postgres
--

CREATE UNIQUE INDEX "IDX_service_zone_name_unique" ON public.service_zone USING btree (name) WHERE (deleted_at IS NULL);


--
-- Name: IDX_shipping_method_adjustment_promotion_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_shipping_method_adjustment_promotion_id" ON public.cart_shipping_method_adjustment USING btree (promotion_id) WHERE ((deleted_at IS NULL) AND (promotion_id IS NOT NULL));


--
-- Name: IDX_shipping_method_cart_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_shipping_method_cart_id" ON public.cart_shipping_method USING btree (cart_id) WHERE (deleted_at IS NULL);


--
-- Name: IDX_shipping_method_option_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_shipping_method_option_id" ON public.cart_shipping_method USING btree (shipping_option_id) WHERE ((deleted_at IS NULL) AND (shipping_option_id IS NOT NULL));


--
-- Name: IDX_shipping_method_tax_line_tax_rate_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_shipping_method_tax_line_tax_rate_id" ON public.cart_shipping_method_tax_line USING btree (tax_rate_id) WHERE ((deleted_at IS NULL) AND (tax_rate_id IS NOT NULL));


--
-- Name: IDX_shipping_option_deleted_at; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_shipping_option_deleted_at" ON public.shipping_option USING btree (deleted_at) WHERE (deleted_at IS NOT NULL);


--
-- Name: IDX_shipping_option_id_ba32fa9c; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_shipping_option_id_ba32fa9c" ON public.shipping_option_price_set USING btree (shipping_option_id);


--
-- Name: IDX_shipping_option_provider_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_shipping_option_provider_id" ON public.shipping_option USING btree (provider_id) WHERE (deleted_at IS NULL);


--
-- Name: IDX_shipping_option_rule_deleted_at; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_shipping_option_rule_deleted_at" ON public.shipping_option_rule USING btree (deleted_at) WHERE (deleted_at IS NOT NULL);


--
-- Name: IDX_shipping_option_rule_shipping_option_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_shipping_option_rule_shipping_option_id" ON public.shipping_option_rule USING btree (shipping_option_id) WHERE (deleted_at IS NULL);


--
-- Name: IDX_shipping_option_service_zone_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_shipping_option_service_zone_id" ON public.shipping_option USING btree (service_zone_id) WHERE (deleted_at IS NULL);


--
-- Name: IDX_shipping_option_shipping_profile_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_shipping_option_shipping_profile_id" ON public.shipping_option USING btree (shipping_profile_id) WHERE (deleted_at IS NULL);


--
-- Name: IDX_shipping_option_type_deleted_at; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_shipping_option_type_deleted_at" ON public.shipping_option_type USING btree (deleted_at) WHERE (deleted_at IS NOT NULL);


--
-- Name: IDX_shipping_profile_deleted_at; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_shipping_profile_deleted_at" ON public.shipping_profile USING btree (deleted_at) WHERE (deleted_at IS NOT NULL);


--
-- Name: IDX_shipping_profile_id_17a262437; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_shipping_profile_id_17a262437" ON public.product_shipping_profile USING btree (shipping_profile_id);


--
-- Name: IDX_shipping_profile_name_unique; Type: INDEX; Schema: public; Owner: postgres
--

CREATE UNIQUE INDEX "IDX_shipping_profile_name_unique" ON public.shipping_profile USING btree (name) WHERE (deleted_at IS NULL);


--
-- Name: IDX_single_default_region; Type: INDEX; Schema: public; Owner: postgres
--

CREATE UNIQUE INDEX "IDX_single_default_region" ON public.tax_rate USING btree (tax_region_id) WHERE ((is_default = true) AND (deleted_at IS NULL));


--
-- Name: IDX_stock_location_address_deleted_at; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_stock_location_address_deleted_at" ON public.stock_location_address USING btree (deleted_at) WHERE (deleted_at IS NOT NULL);


--
-- Name: IDX_stock_location_address_id_unique; Type: INDEX; Schema: public; Owner: postgres
--

CREATE UNIQUE INDEX "IDX_stock_location_address_id_unique" ON public.stock_location USING btree (address_id) WHERE (deleted_at IS NULL);


--
-- Name: IDX_stock_location_deleted_at; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_stock_location_deleted_at" ON public.stock_location USING btree (deleted_at) WHERE (deleted_at IS NOT NULL);


--
-- Name: IDX_stock_location_id_-1e5992737; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_stock_location_id_-1e5992737" ON public.location_fulfillment_provider USING btree (stock_location_id);


--
-- Name: IDX_stock_location_id_-e88adb96; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_stock_location_id_-e88adb96" ON public.location_fulfillment_set USING btree (stock_location_id);


--
-- Name: IDX_stock_location_id_26d06f470; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_stock_location_id_26d06f470" ON public.sales_channel_stock_location USING btree (stock_location_id);


--
-- Name: IDX_store_currency_deleted_at; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_store_currency_deleted_at" ON public.store_currency USING btree (deleted_at) WHERE (deleted_at IS NOT NULL);


--
-- Name: IDX_store_currency_store_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_store_currency_store_id" ON public.store_currency USING btree (store_id) WHERE (deleted_at IS NULL);


--
-- Name: IDX_store_deleted_at; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_store_deleted_at" ON public.store USING btree (deleted_at) WHERE (deleted_at IS NOT NULL);


--
-- Name: IDX_tag_value_unique; Type: INDEX; Schema: public; Owner: postgres
--

CREATE UNIQUE INDEX "IDX_tag_value_unique" ON public.product_tag USING btree (value) WHERE (deleted_at IS NULL);


--
-- Name: IDX_tax_line_item_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_tax_line_item_id" ON public.cart_line_item_tax_line USING btree (item_id) WHERE (deleted_at IS NULL);


--
-- Name: IDX_tax_line_shipping_method_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_tax_line_shipping_method_id" ON public.cart_shipping_method_tax_line USING btree (shipping_method_id) WHERE (deleted_at IS NULL);


--
-- Name: IDX_tax_provider_deleted_at; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_tax_provider_deleted_at" ON public.tax_provider USING btree (deleted_at) WHERE (deleted_at IS NULL);


--
-- Name: IDX_tax_rate_deleted_at; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_tax_rate_deleted_at" ON public.tax_rate USING btree (deleted_at) WHERE (deleted_at IS NOT NULL);


--
-- Name: IDX_tax_rate_rule_deleted_at; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_tax_rate_rule_deleted_at" ON public.tax_rate_rule USING btree (deleted_at) WHERE (deleted_at IS NOT NULL);


--
-- Name: IDX_tax_rate_rule_reference_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_tax_rate_rule_reference_id" ON public.tax_rate_rule USING btree (reference_id) WHERE (deleted_at IS NULL);


--
-- Name: IDX_tax_rate_rule_tax_rate_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_tax_rate_rule_tax_rate_id" ON public.tax_rate_rule USING btree (tax_rate_id) WHERE (deleted_at IS NULL);


--
-- Name: IDX_tax_rate_rule_unique_rate_reference; Type: INDEX; Schema: public; Owner: postgres
--

CREATE UNIQUE INDEX "IDX_tax_rate_rule_unique_rate_reference" ON public.tax_rate_rule USING btree (tax_rate_id, reference_id) WHERE (deleted_at IS NULL);


--
-- Name: IDX_tax_rate_tax_region_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_tax_rate_tax_region_id" ON public.tax_rate USING btree (tax_region_id) WHERE (deleted_at IS NULL);


--
-- Name: IDX_tax_region_deleted_at; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_tax_region_deleted_at" ON public.tax_region USING btree (deleted_at) WHERE (deleted_at IS NOT NULL);


--
-- Name: IDX_tax_region_parent_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_tax_region_parent_id" ON public.tax_region USING btree (parent_id);


--
-- Name: IDX_tax_region_provider_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_tax_region_provider_id" ON public.tax_region USING btree (provider_id) WHERE (deleted_at IS NULL);


--
-- Name: IDX_tax_region_unique_country_nullable_province; Type: INDEX; Schema: public; Owner: postgres
--

CREATE UNIQUE INDEX "IDX_tax_region_unique_country_nullable_province" ON public.tax_region USING btree (country_code) WHERE ((province_code IS NULL) AND (deleted_at IS NULL));


--
-- Name: IDX_tax_region_unique_country_province; Type: INDEX; Schema: public; Owner: postgres
--

CREATE UNIQUE INDEX "IDX_tax_region_unique_country_province" ON public.tax_region USING btree (country_code, province_code) WHERE (deleted_at IS NULL);


--
-- Name: IDX_type_value_unique; Type: INDEX; Schema: public; Owner: postgres
--

CREATE UNIQUE INDEX "IDX_type_value_unique" ON public.product_type USING btree (value) WHERE (deleted_at IS NULL);


--
-- Name: IDX_unique_promotion_code; Type: INDEX; Schema: public; Owner: postgres
--

CREATE UNIQUE INDEX "IDX_unique_promotion_code" ON public.promotion USING btree (code) WHERE (deleted_at IS NULL);


--
-- Name: IDX_user_deleted_at; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_user_deleted_at" ON public."user" USING btree (deleted_at) WHERE (deleted_at IS NOT NULL);


--
-- Name: IDX_user_email_unique; Type: INDEX; Schema: public; Owner: postgres
--

CREATE UNIQUE INDEX "IDX_user_email_unique" ON public."user" USING btree (email) WHERE (deleted_at IS NULL);


--
-- Name: IDX_variant_id_17b4c4e35; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_variant_id_17b4c4e35" ON public.product_variant_inventory_item USING btree (variant_id);


--
-- Name: IDX_variant_id_52b23597; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_variant_id_52b23597" ON public.product_variant_price_set USING btree (variant_id);


--
-- Name: IDX_workflow_execution_deleted_at; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_workflow_execution_deleted_at" ON public.workflow_execution USING btree (deleted_at) WHERE (deleted_at IS NULL);


--
-- Name: IDX_workflow_execution_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_workflow_execution_id" ON public.workflow_execution USING btree (id) WHERE (deleted_at IS NULL);


--
-- Name: IDX_workflow_execution_state; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_workflow_execution_state" ON public.workflow_execution USING btree (state) WHERE (deleted_at IS NULL);


--
-- Name: IDX_workflow_execution_transaction_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_workflow_execution_transaction_id" ON public.workflow_execution USING btree (transaction_id) WHERE (deleted_at IS NULL);


--
-- Name: IDX_workflow_execution_workflow_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_workflow_execution_workflow_id" ON public.workflow_execution USING btree (workflow_id) WHERE (deleted_at IS NULL);


--
-- Name: IDX_workflow_execution_workflow_id_transaction_id_run_id_unique; Type: INDEX; Schema: public; Owner: postgres
--

CREATE UNIQUE INDEX "IDX_workflow_execution_workflow_id_transaction_id_run_id_unique" ON public.workflow_execution USING btree (workflow_id, transaction_id, run_id) WHERE (deleted_at IS NULL);


--
-- Name: idx_script_name_unique; Type: INDEX; Schema: public; Owner: postgres
--

CREATE UNIQUE INDEX idx_script_name_unique ON public.script_migrations USING btree (script_name);


--
-- Name: tax_rate_rule FK_tax_rate_rule_tax_rate_id; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.tax_rate_rule
    ADD CONSTRAINT "FK_tax_rate_rule_tax_rate_id" FOREIGN KEY (tax_rate_id) REFERENCES public.tax_rate(id) ON DELETE CASCADE;


--
-- Name: tax_rate FK_tax_rate_tax_region_id; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.tax_rate
    ADD CONSTRAINT "FK_tax_rate_tax_region_id" FOREIGN KEY (tax_region_id) REFERENCES public.tax_region(id) ON DELETE CASCADE;


--
-- Name: tax_region FK_tax_region_parent_id; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.tax_region
    ADD CONSTRAINT "FK_tax_region_parent_id" FOREIGN KEY (parent_id) REFERENCES public.tax_region(id) ON DELETE CASCADE;


--
-- Name: tax_region FK_tax_region_provider_id; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.tax_region
    ADD CONSTRAINT "FK_tax_region_provider_id" FOREIGN KEY (provider_id) REFERENCES public.tax_provider(id) ON DELETE SET NULL;


--
-- Name: application_method_buy_rules application_method_buy_rules_application_method_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.application_method_buy_rules
    ADD CONSTRAINT application_method_buy_rules_application_method_id_foreign FOREIGN KEY (application_method_id) REFERENCES public.promotion_application_method(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: application_method_buy_rules application_method_buy_rules_promotion_rule_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.application_method_buy_rules
    ADD CONSTRAINT application_method_buy_rules_promotion_rule_id_foreign FOREIGN KEY (promotion_rule_id) REFERENCES public.promotion_rule(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: application_method_target_rules application_method_target_rules_application_method_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.application_method_target_rules
    ADD CONSTRAINT application_method_target_rules_application_method_id_foreign FOREIGN KEY (application_method_id) REFERENCES public.promotion_application_method(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: application_method_target_rules application_method_target_rules_promotion_rule_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.application_method_target_rules
    ADD CONSTRAINT application_method_target_rules_promotion_rule_id_foreign FOREIGN KEY (promotion_rule_id) REFERENCES public.promotion_rule(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: capture capture_payment_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.capture
    ADD CONSTRAINT capture_payment_id_foreign FOREIGN KEY (payment_id) REFERENCES public.payment(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: cart cart_billing_address_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.cart
    ADD CONSTRAINT cart_billing_address_id_foreign FOREIGN KEY (billing_address_id) REFERENCES public.cart_address(id) ON UPDATE CASCADE ON DELETE SET NULL;


--
-- Name: cart_line_item_adjustment cart_line_item_adjustment_item_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.cart_line_item_adjustment
    ADD CONSTRAINT cart_line_item_adjustment_item_id_foreign FOREIGN KEY (item_id) REFERENCES public.cart_line_item(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: cart_line_item cart_line_item_cart_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.cart_line_item
    ADD CONSTRAINT cart_line_item_cart_id_foreign FOREIGN KEY (cart_id) REFERENCES public.cart(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: cart_line_item_tax_line cart_line_item_tax_line_item_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.cart_line_item_tax_line
    ADD CONSTRAINT cart_line_item_tax_line_item_id_foreign FOREIGN KEY (item_id) REFERENCES public.cart_line_item(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: cart cart_shipping_address_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.cart
    ADD CONSTRAINT cart_shipping_address_id_foreign FOREIGN KEY (shipping_address_id) REFERENCES public.cart_address(id) ON UPDATE CASCADE ON DELETE SET NULL;


--
-- Name: cart_shipping_method_adjustment cart_shipping_method_adjustment_shipping_method_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.cart_shipping_method_adjustment
    ADD CONSTRAINT cart_shipping_method_adjustment_shipping_method_id_foreign FOREIGN KEY (shipping_method_id) REFERENCES public.cart_shipping_method(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: cart_shipping_method cart_shipping_method_cart_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.cart_shipping_method
    ADD CONSTRAINT cart_shipping_method_cart_id_foreign FOREIGN KEY (cart_id) REFERENCES public.cart(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: cart_shipping_method_tax_line cart_shipping_method_tax_line_shipping_method_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.cart_shipping_method_tax_line
    ADD CONSTRAINT cart_shipping_method_tax_line_shipping_method_id_foreign FOREIGN KEY (shipping_method_id) REFERENCES public.cart_shipping_method(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: credit_line credit_line_cart_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.credit_line
    ADD CONSTRAINT credit_line_cart_id_foreign FOREIGN KEY (cart_id) REFERENCES public.cart(id) ON UPDATE CASCADE;


--
-- Name: customer_address customer_address_customer_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.customer_address
    ADD CONSTRAINT customer_address_customer_id_foreign FOREIGN KEY (customer_id) REFERENCES public.customer(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: customer_group_customer customer_group_customer_customer_group_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.customer_group_customer
    ADD CONSTRAINT customer_group_customer_customer_group_id_foreign FOREIGN KEY (customer_group_id) REFERENCES public.customer_group(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: customer_group_customer customer_group_customer_customer_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.customer_group_customer
    ADD CONSTRAINT customer_group_customer_customer_id_foreign FOREIGN KEY (customer_id) REFERENCES public.customer(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: employee employee_company_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.employee
    ADD CONSTRAINT employee_company_id_foreign FOREIGN KEY (company_id) REFERENCES public.company(id) ON UPDATE CASCADE;


--
-- Name: fulfillment fulfillment_delivery_address_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.fulfillment
    ADD CONSTRAINT fulfillment_delivery_address_id_foreign FOREIGN KEY (delivery_address_id) REFERENCES public.fulfillment_address(id) ON UPDATE CASCADE ON DELETE SET NULL;


--
-- Name: fulfillment_item fulfillment_item_fulfillment_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.fulfillment_item
    ADD CONSTRAINT fulfillment_item_fulfillment_id_foreign FOREIGN KEY (fulfillment_id) REFERENCES public.fulfillment(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: fulfillment_label fulfillment_label_fulfillment_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.fulfillment_label
    ADD CONSTRAINT fulfillment_label_fulfillment_id_foreign FOREIGN KEY (fulfillment_id) REFERENCES public.fulfillment(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: fulfillment fulfillment_provider_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.fulfillment
    ADD CONSTRAINT fulfillment_provider_id_foreign FOREIGN KEY (provider_id) REFERENCES public.fulfillment_provider(id) ON UPDATE CASCADE ON DELETE SET NULL;


--
-- Name: fulfillment fulfillment_shipping_option_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.fulfillment
    ADD CONSTRAINT fulfillment_shipping_option_id_foreign FOREIGN KEY (shipping_option_id) REFERENCES public.shipping_option(id) ON UPDATE CASCADE ON DELETE SET NULL;


--
-- Name: geo_zone geo_zone_service_zone_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.geo_zone
    ADD CONSTRAINT geo_zone_service_zone_id_foreign FOREIGN KEY (service_zone_id) REFERENCES public.service_zone(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: image image_product_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.image
    ADD CONSTRAINT image_product_id_foreign FOREIGN KEY (product_id) REFERENCES public.product(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: inventory_level inventory_level_inventory_item_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.inventory_level
    ADD CONSTRAINT inventory_level_inventory_item_id_foreign FOREIGN KEY (inventory_item_id) REFERENCES public.inventory_item(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: message message_quote_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.message
    ADD CONSTRAINT message_quote_id_foreign FOREIGN KEY (quote_id) REFERENCES public.quote(id) ON UPDATE CASCADE;


--
-- Name: notification notification_provider_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.notification
    ADD CONSTRAINT notification_provider_id_foreign FOREIGN KEY (provider_id) REFERENCES public.notification_provider(id) ON UPDATE CASCADE ON DELETE SET NULL;


--
-- Name: order order_billing_address_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public."order"
    ADD CONSTRAINT order_billing_address_id_foreign FOREIGN KEY (billing_address_id) REFERENCES public.order_address(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: order_change_action order_change_action_order_change_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.order_change_action
    ADD CONSTRAINT order_change_action_order_change_id_foreign FOREIGN KEY (order_change_id) REFERENCES public.order_change(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: order_change order_change_order_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.order_change
    ADD CONSTRAINT order_change_order_id_foreign FOREIGN KEY (order_id) REFERENCES public."order"(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: order_credit_line order_credit_line_order_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.order_credit_line
    ADD CONSTRAINT order_credit_line_order_id_foreign FOREIGN KEY (order_id) REFERENCES public."order"(id) ON UPDATE CASCADE;


--
-- Name: order_item order_item_item_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.order_item
    ADD CONSTRAINT order_item_item_id_foreign FOREIGN KEY (item_id) REFERENCES public.order_line_item(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: order_item order_item_order_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.order_item
    ADD CONSTRAINT order_item_order_id_foreign FOREIGN KEY (order_id) REFERENCES public."order"(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: order_line_item_adjustment order_line_item_adjustment_item_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.order_line_item_adjustment
    ADD CONSTRAINT order_line_item_adjustment_item_id_foreign FOREIGN KEY (item_id) REFERENCES public.order_line_item(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: order_line_item_tax_line order_line_item_tax_line_item_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.order_line_item_tax_line
    ADD CONSTRAINT order_line_item_tax_line_item_id_foreign FOREIGN KEY (item_id) REFERENCES public.order_line_item(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: order_line_item order_line_item_totals_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.order_line_item
    ADD CONSTRAINT order_line_item_totals_id_foreign FOREIGN KEY (totals_id) REFERENCES public.order_item(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: order order_shipping_address_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public."order"
    ADD CONSTRAINT order_shipping_address_id_foreign FOREIGN KEY (shipping_address_id) REFERENCES public.order_address(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: order_shipping_method_adjustment order_shipping_method_adjustment_shipping_method_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.order_shipping_method_adjustment
    ADD CONSTRAINT order_shipping_method_adjustment_shipping_method_id_foreign FOREIGN KEY (shipping_method_id) REFERENCES public.order_shipping_method(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: order_shipping_method_tax_line order_shipping_method_tax_line_shipping_method_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.order_shipping_method_tax_line
    ADD CONSTRAINT order_shipping_method_tax_line_shipping_method_id_foreign FOREIGN KEY (shipping_method_id) REFERENCES public.order_shipping_method(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: order_shipping order_shipping_order_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.order_shipping
    ADD CONSTRAINT order_shipping_order_id_foreign FOREIGN KEY (order_id) REFERENCES public."order"(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: order_summary order_summary_order_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.order_summary
    ADD CONSTRAINT order_summary_order_id_foreign FOREIGN KEY (order_id) REFERENCES public."order"(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: order_transaction order_transaction_order_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.order_transaction
    ADD CONSTRAINT order_transaction_order_id_foreign FOREIGN KEY (order_id) REFERENCES public."order"(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: payment_collection_payment_providers payment_collection_payment_providers_payment_col_aa276_foreign; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.payment_collection_payment_providers
    ADD CONSTRAINT payment_collection_payment_providers_payment_col_aa276_foreign FOREIGN KEY (payment_collection_id) REFERENCES public.payment_collection(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: payment_collection_payment_providers payment_collection_payment_providers_payment_pro_2d555_foreign; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.payment_collection_payment_providers
    ADD CONSTRAINT payment_collection_payment_providers_payment_pro_2d555_foreign FOREIGN KEY (payment_provider_id) REFERENCES public.payment_provider(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: payment payment_payment_collection_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.payment
    ADD CONSTRAINT payment_payment_collection_id_foreign FOREIGN KEY (payment_collection_id) REFERENCES public.payment_collection(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: payment_session payment_session_payment_collection_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.payment_session
    ADD CONSTRAINT payment_session_payment_collection_id_foreign FOREIGN KEY (payment_collection_id) REFERENCES public.payment_collection(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: price_list_rule price_list_rule_price_list_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.price_list_rule
    ADD CONSTRAINT price_list_rule_price_list_id_foreign FOREIGN KEY (price_list_id) REFERENCES public.price_list(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: price price_price_list_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.price
    ADD CONSTRAINT price_price_list_id_foreign FOREIGN KEY (price_list_id) REFERENCES public.price_list(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: price price_price_set_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.price
    ADD CONSTRAINT price_price_set_id_foreign FOREIGN KEY (price_set_id) REFERENCES public.price_set(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: price_rule price_rule_price_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.price_rule
    ADD CONSTRAINT price_rule_price_id_foreign FOREIGN KEY (price_id) REFERENCES public.price(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: product_category product_category_parent_category_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.product_category
    ADD CONSTRAINT product_category_parent_category_id_foreign FOREIGN KEY (parent_category_id) REFERENCES public.product_category(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: product_category_product product_category_product_product_category_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.product_category_product
    ADD CONSTRAINT product_category_product_product_category_id_foreign FOREIGN KEY (product_category_id) REFERENCES public.product_category(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: product_category_product product_category_product_product_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.product_category_product
    ADD CONSTRAINT product_category_product_product_id_foreign FOREIGN KEY (product_id) REFERENCES public.product(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: product product_collection_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.product
    ADD CONSTRAINT product_collection_id_foreign FOREIGN KEY (collection_id) REFERENCES public.product_collection(id) ON UPDATE CASCADE ON DELETE SET NULL;


--
-- Name: product_option product_option_product_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.product_option
    ADD CONSTRAINT product_option_product_id_foreign FOREIGN KEY (product_id) REFERENCES public.product(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: product_option_value product_option_value_option_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.product_option_value
    ADD CONSTRAINT product_option_value_option_id_foreign FOREIGN KEY (option_id) REFERENCES public.product_option(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: product_tags product_tags_product_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.product_tags
    ADD CONSTRAINT product_tags_product_id_foreign FOREIGN KEY (product_id) REFERENCES public.product(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: product_tags product_tags_product_tag_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.product_tags
    ADD CONSTRAINT product_tags_product_tag_id_foreign FOREIGN KEY (product_tag_id) REFERENCES public.product_tag(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: product product_type_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.product
    ADD CONSTRAINT product_type_id_foreign FOREIGN KEY (type_id) REFERENCES public.product_type(id) ON UPDATE CASCADE ON DELETE SET NULL;


--
-- Name: product_variant_option product_variant_option_option_value_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.product_variant_option
    ADD CONSTRAINT product_variant_option_option_value_id_foreign FOREIGN KEY (option_value_id) REFERENCES public.product_option_value(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: product_variant_option product_variant_option_variant_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.product_variant_option
    ADD CONSTRAINT product_variant_option_variant_id_foreign FOREIGN KEY (variant_id) REFERENCES public.product_variant(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: product_variant product_variant_product_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.product_variant
    ADD CONSTRAINT product_variant_product_id_foreign FOREIGN KEY (product_id) REFERENCES public.product(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: promotion_application_method promotion_application_method_promotion_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.promotion_application_method
    ADD CONSTRAINT promotion_application_method_promotion_id_foreign FOREIGN KEY (promotion_id) REFERENCES public.promotion(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: promotion_campaign_budget promotion_campaign_budget_campaign_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.promotion_campaign_budget
    ADD CONSTRAINT promotion_campaign_budget_campaign_id_foreign FOREIGN KEY (campaign_id) REFERENCES public.promotion_campaign(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: promotion promotion_campaign_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.promotion
    ADD CONSTRAINT promotion_campaign_id_foreign FOREIGN KEY (campaign_id) REFERENCES public.promotion_campaign(id) ON UPDATE CASCADE ON DELETE SET NULL;


--
-- Name: promotion_promotion_rule promotion_promotion_rule_promotion_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.promotion_promotion_rule
    ADD CONSTRAINT promotion_promotion_rule_promotion_id_foreign FOREIGN KEY (promotion_id) REFERENCES public.promotion(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: promotion_promotion_rule promotion_promotion_rule_promotion_rule_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.promotion_promotion_rule
    ADD CONSTRAINT promotion_promotion_rule_promotion_rule_id_foreign FOREIGN KEY (promotion_rule_id) REFERENCES public.promotion_rule(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: promotion_rule_value promotion_rule_value_promotion_rule_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.promotion_rule_value
    ADD CONSTRAINT promotion_rule_value_promotion_rule_id_foreign FOREIGN KEY (promotion_rule_id) REFERENCES public.promotion_rule(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: provider_identity provider_identity_auth_identity_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.provider_identity
    ADD CONSTRAINT provider_identity_auth_identity_id_foreign FOREIGN KEY (auth_identity_id) REFERENCES public.auth_identity(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: refund refund_payment_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.refund
    ADD CONSTRAINT refund_payment_id_foreign FOREIGN KEY (payment_id) REFERENCES public.payment(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: region_country region_country_region_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.region_country
    ADD CONSTRAINT region_country_region_id_foreign FOREIGN KEY (region_id) REFERENCES public.region(id) ON UPDATE CASCADE ON DELETE SET NULL;


--
-- Name: reservation_item reservation_item_inventory_item_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.reservation_item
    ADD CONSTRAINT reservation_item_inventory_item_id_foreign FOREIGN KEY (inventory_item_id) REFERENCES public.inventory_item(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: return_reason return_reason_parent_return_reason_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.return_reason
    ADD CONSTRAINT return_reason_parent_return_reason_id_foreign FOREIGN KEY (parent_return_reason_id) REFERENCES public.return_reason(id);


--
-- Name: service_zone service_zone_fulfillment_set_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.service_zone
    ADD CONSTRAINT service_zone_fulfillment_set_id_foreign FOREIGN KEY (fulfillment_set_id) REFERENCES public.fulfillment_set(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: shipping_option shipping_option_provider_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.shipping_option
    ADD CONSTRAINT shipping_option_provider_id_foreign FOREIGN KEY (provider_id) REFERENCES public.fulfillment_provider(id) ON UPDATE CASCADE ON DELETE SET NULL;


--
-- Name: shipping_option_rule shipping_option_rule_shipping_option_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.shipping_option_rule
    ADD CONSTRAINT shipping_option_rule_shipping_option_id_foreign FOREIGN KEY (shipping_option_id) REFERENCES public.shipping_option(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: shipping_option shipping_option_service_zone_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.shipping_option
    ADD CONSTRAINT shipping_option_service_zone_id_foreign FOREIGN KEY (service_zone_id) REFERENCES public.service_zone(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: shipping_option shipping_option_shipping_option_type_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.shipping_option
    ADD CONSTRAINT shipping_option_shipping_option_type_id_foreign FOREIGN KEY (shipping_option_type_id) REFERENCES public.shipping_option_type(id) ON UPDATE CASCADE;


--
-- Name: shipping_option shipping_option_shipping_profile_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.shipping_option
    ADD CONSTRAINT shipping_option_shipping_profile_id_foreign FOREIGN KEY (shipping_profile_id) REFERENCES public.shipping_profile(id) ON UPDATE CASCADE ON DELETE SET NULL;


--
-- Name: stock_location stock_location_address_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.stock_location
    ADD CONSTRAINT stock_location_address_id_foreign FOREIGN KEY (address_id) REFERENCES public.stock_location_address(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: store_currency store_currency_store_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.store_currency
    ADD CONSTRAINT store_currency_store_id_foreign FOREIGN KEY (store_id) REFERENCES public.store(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- PostgreSQL database dump complete
--

\unrestrict 5ThbdagwPncrKrahsuMY49mATwwB3fJ3R0OcixHgaUbIUg8SJ5LMf80yFDb2y8f

