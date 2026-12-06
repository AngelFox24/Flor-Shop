--Estos son los queries para la creacion de la BD en remoto
CREATE TABLE IF NOT EXISTS public.subsidiaries
(
    id uuid NOT NULL,
    company_id uuid NOT NULL,
    subsidiary_cic text COLLATE pg_catalog."default" NOT NULL,
    name text COLLATE pg_catalog."default" NOT NULL,
    is_active boolean NOT NULL DEFAULT true,
    image_url text COLLATE pg_catalog."default",
    created_at timestamp with time zone NOT NULL,
    updated_at timestamp with time zone,
    CONSTRAINT subsidiaries_pkey PRIMARY KEY (id),
    CONSTRAINT "uq:subsidiaries.subsidiary_cic" UNIQUE (subsidiary_cic),
    CONSTRAINT subsidiaries_company_id_fkey FOREIGN KEY (company_id)
        REFERENCES public.companies (id) MATCH SIMPLE
        ON UPDATE NO ACTION
        ON DELETE CASCADE
)

CREATE TABLE IF NOT EXISTS public.subscriptions
(
    id uuid NOT NULL,
    subscription_cic text COLLATE pg_catalog."default" NOT NULL,
    company_id uuid NOT NULL,
    plan_id uuid NOT NULL,
    status text COLLATE pg_catalog."default" NOT NULL,
    start_at timestamp with time zone NOT NULL,
    end_at timestamp with time zone NOT NULL,
    cancel_at_period_end boolean NOT NULL DEFAULT false,
    created_at timestamp with time zone NOT NULL,
    updated_at timestamp with time zone,
    CONSTRAINT subscriptions_pkey PRIMARY KEY (id),
    CONSTRAINT "uq:subscriptions.subscription_cic" UNIQUE (subscription_cic),
    CONSTRAINT subscriptions_company_id_fkey FOREIGN KEY (company_id)
        REFERENCES public.companies (id) MATCH SIMPLE
        ON UPDATE NO ACTION
        ON DELETE RESTRICT,
    CONSTRAINT subscriptions_plan_id_fkey FOREIGN KEY (plan_id)
        REFERENCES public.plans (id) MATCH SIMPLE
        ON UPDATE NO ACTION
        ON DELETE RESTRICT
)

CREATE TABLE IF NOT EXISTS public.sales
(
    id uuid NOT NULL,
    payment_type text COLLATE pg_catalog."default" NOT NULL,
    sale_date date NOT NULL,
    total bigint NOT NULL,
    total_charged bigint NOT NULL,
    rounding_difference bigint NOT NULL DEFAULT 0,
    employee_subsidiary_id uuid NOT NULL,
    customer_id uuid,
    created_at timestamp with time zone NOT NULL,
    updated_at timestamp with time zone,
    CONSTRAINT sales_pkey PRIMARY KEY (id),
    CONSTRAINT sales_customer_id_fkey FOREIGN KEY (customer_id)
        REFERENCES public.customers (id) MATCH SIMPLE
        ON UPDATE NO ACTION
        ON DELETE SET NULL,
    CONSTRAINT sales_employee_subsidiary_id_fkey FOREIGN KEY (employee_subsidiary_id)
        REFERENCES public.employee_subsidiaries (id) MATCH SIMPLE
        ON UPDATE NO ACTION
        ON DELETE RESTRICT
)

CREATE TABLE IF NOT EXISTS public.sale_details
(
    id uuid NOT NULL,
    sale_id uuid NOT NULL,
    product_name text COLLATE pg_catalog."default" NOT NULL,
    bar_code text COLLATE pg_catalog."default" NOT NULL,
    quantity_sold bigint NOT NULL,
    subtotal bigint NOT NULL,
    unit_type text COLLATE pg_catalog."default" NOT NULL,
    unit_cost bigint NOT NULL,
    unit_price bigint NOT NULL,
    image_url text COLLATE pg_catalog."default",
    created_at timestamp with time zone NOT NULL,
    updated_at timestamp with time zone,
    CONSTRAINT sale_details_pkey PRIMARY KEY (id),
    CONSTRAINT sale_details_sale_id_fkey FOREIGN KEY (sale_id)
        REFERENCES public.sales (id) MATCH SIMPLE
        ON UPDATE NO ACTION
        ON DELETE CASCADE
)

CREATE TABLE IF NOT EXISTS public.roles
(
    id uuid NOT NULL,
    subsidiary_id uuid NOT NULL,
    role_cic text COLLATE pg_catalog."default" NOT NULL,
    role_name text COLLATE pg_catalog."default" NOT NULL,
    is_system_role boolean NOT NULL DEFAULT false,
    is_active boolean NOT NULL DEFAULT true,
    created_at timestamp with time zone NOT NULL,
    updated_at timestamp with time zone,
    CONSTRAINT roles_pkey PRIMARY KEY (id),
    CONSTRAINT "uq:roles.id+roles.subsidiary_id" UNIQUE (id, subsidiary_id),
    CONSTRAINT "uq:roles.role_cic" UNIQUE (role_cic),
    CONSTRAINT "uq:roles.subsidiary_id+roles.role_name" UNIQUE (subsidiary_id, role_name),
    CONSTRAINT roles_subsidiary_id_fkey FOREIGN KEY (subsidiary_id)
        REFERENCES public.subsidiaries (id) MATCH SIMPLE
        ON UPDATE NO ACTION
        ON DELETE CASCADE
)

CREATE TABLE IF NOT EXISTS public.role_permissions
(
    id uuid NOT NULL,
    role_id uuid NOT NULL,
    permission_id uuid NOT NULL,
    created_at timestamp with time zone NOT NULL,
    updated_at timestamp with time zone,
    CONSTRAINT role_permissions_pkey PRIMARY KEY (id),
    CONSTRAINT "uq:role_permissions.role_id+role_permissions.permission_id" UNIQUE (role_id, permission_id),
    CONSTRAINT role_permissions_permission_id_fkey FOREIGN KEY (permission_id)
        REFERENCES public.permissions (id) MATCH SIMPLE
        ON UPDATE NO ACTION
        ON DELETE CASCADE,
    CONSTRAINT role_permissions_role_id_fkey FOREIGN KEY (role_id)
        REFERENCES public.roles (id) MATCH SIMPLE
        ON UPDATE NO ACTION
        ON DELETE CASCADE
)

CREATE TABLE IF NOT EXISTS public.products
(
    id uuid NOT NULL,
    product_cic text COLLATE pg_catalog."default" NOT NULL,
    bar_code text COLLATE pg_catalog."default" NOT NULL,
    product_name text COLLATE pg_catalog."default" NOT NULL,
    unit_type text COLLATE pg_catalog."default" NOT NULL,
    image_url text COLLATE pg_catalog."default",
    company_id uuid NOT NULL,
    created_at timestamp with time zone NOT NULL,
    updated_at timestamp with time zone,
    CONSTRAINT products_pkey PRIMARY KEY (id),
    CONSTRAINT "uq:products.product_cic" UNIQUE (product_cic),
    CONSTRAINT products_company_id_fkey FOREIGN KEY (company_id)
        REFERENCES public.companies (id) MATCH SIMPLE
        ON UPDATE NO ACTION
        ON DELETE CASCADE
)

CREATE TABLE IF NOT EXISTS public.product_subsidiaries
(
    id uuid NOT NULL,
    product_id uuid NOT NULL,
    subsidiary_id uuid NOT NULL,
    is_active boolean NOT NULL DEFAULT true,
    expiration_date date,
    quantity_stock bigint NOT NULL DEFAULT 0,
    unit_cost bigint NOT NULL,
    unit_price bigint NOT NULL,
    created_at timestamp with time zone NOT NULL,
    updated_at timestamp with time zone,
    CONSTRAINT product_subsidiaries_pkey PRIMARY KEY (id),
    CONSTRAINT "uq:product_subsidiaries.product_id+product_subsidiaries.subsidi" UNIQUE (product_id, subsidiary_id),
    CONSTRAINT product_subsidiaries_product_id_fkey FOREIGN KEY (product_id)
        REFERENCES public.products (id) MATCH SIMPLE
        ON UPDATE NO ACTION
        ON DELETE CASCADE,
    CONSTRAINT product_subsidiaries_subsidiary_id_fkey FOREIGN KEY (subsidiary_id)
        REFERENCES public.subsidiaries (id) MATCH SIMPLE
        ON UPDATE NO ACTION
        ON DELETE CASCADE
)

CREATE TABLE IF NOT EXISTS public.plans
(
    id uuid NOT NULL,
    plan_cic text COLLATE pg_catalog."default" NOT NULL,
    name text COLLATE pg_catalog."default" NOT NULL,
    description text COLLATE pg_catalog."default" NOT NULL,
    price bigint NOT NULL,
    currency text COLLATE pg_catalog."default" NOT NULL,
    "interval" text COLLATE pg_catalog."default" NOT NULL,
    is_active boolean NOT NULL DEFAULT true,
    created_at timestamp with time zone NOT NULL,
    updated_at timestamp with time zone,
    CONSTRAINT plans_pkey PRIMARY KEY (id),
    CONSTRAINT "uq:plans.plan_cic" UNIQUE (plan_cic)
)

CREATE TABLE IF NOT EXISTS public.plan_features
(
    id uuid NOT NULL,
    plan_id uuid NOT NULL,
    key text COLLATE pg_catalog."default" NOT NULL,
    label text COLLATE pg_catalog."default" NOT NULL,
    is_web_visible boolean NOT NULL DEFAULT false,
    value_int bigint,
    value_string text COLLATE pg_catalog."default",
    value_bool boolean,
    created_at timestamp with time zone NOT NULL,
    updated_at timestamp with time zone,
    CONSTRAINT plan_features_pkey PRIMARY KEY (id),
    CONSTRAINT "uq:plan_features.plan_id+plan_features.key" UNIQUE (plan_id, key),
    CONSTRAINT plan_features_plan_id_fkey FOREIGN KEY (plan_id)
        REFERENCES public.plans (id) MATCH SIMPLE
        ON UPDATE NO ACTION
        ON DELETE CASCADE
)

CREATE TABLE IF NOT EXISTS public.permissions
(
    id uuid NOT NULL,
    permission_cic text COLLATE pg_catalog."default" NOT NULL,
    name text COLLATE pg_catalog."default" NOT NULL,
    key text COLLATE pg_catalog."default" NOT NULL,
    created_at timestamp with time zone NOT NULL,
    updated_at timestamp with time zone,
    CONSTRAINT permissions_pkey PRIMARY KEY (id),
    CONSTRAINT "uq:permissions.key" UNIQUE (key),
    CONSTRAINT "uq:permissions.permission_cic" UNIQUE (permission_cic)
)

CREATE TABLE IF NOT EXISTS public.employees
(
    id uuid NOT NULL,
    employee_cic text COLLATE pg_catalog."default" NOT NULL,
    name text COLLATE pg_catalog."default" NOT NULL,
    last_name text COLLATE pg_catalog."default" NOT NULL,
    phone_number text COLLATE pg_catalog."default",
    image_url text COLLATE pg_catalog."default",
    created_at timestamp with time zone NOT NULL,
    updated_at timestamp with time zone,
    CONSTRAINT employees_pkey PRIMARY KEY (id),
    CONSTRAINT "uq:employees.employee_cic" UNIQUE (employee_cic)
)

CREATE TABLE IF NOT EXISTS public.employee_subsidiaries
(
    id uuid NOT NULL,
    employee_id uuid NOT NULL,
    subsidiary_id uuid NOT NULL,
    role_id uuid NOT NULL,
    is_active boolean NOT NULL DEFAULT true,
    created_at timestamp with time zone NOT NULL,
    updated_at timestamp with time zone,
    CONSTRAINT employee_subsidiaries_pkey PRIMARY KEY (id),
    CONSTRAINT "uq:employee_subsidiaries.employee_id+employee_subsidiaries.subs" UNIQUE (employee_id, subsidiary_id),
    CONSTRAINT employee_subsidiaries_employee_id_fkey FOREIGN KEY (employee_id)
        REFERENCES public.employees (id) MATCH SIMPLE
        ON UPDATE NO ACTION
        ON DELETE CASCADE,
    CONSTRAINT employee_subsidiaries_subsidiary_id_fkey FOREIGN KEY (subsidiary_id)
        REFERENCES public.subsidiaries (id) MATCH SIMPLE
        ON UPDATE NO ACTION
        ON DELETE CASCADE,
    CONSTRAINT "fk:employee_subsidiaries.role_id+employee_subsidiaries.subsidia" FOREIGN KEY (role_id, subsidiary_id)
        REFERENCES public.roles (id, subsidiary_id) MATCH SIMPLE
        ON UPDATE NO ACTION
        ON DELETE RESTRICT
)

CREATE TABLE IF NOT EXISTS public.employee_identities
(
    id uuid NOT NULL,
    employee_id uuid NOT NULL,
    provider text COLLATE pg_catalog."default" NOT NULL,
    provider_id text COLLATE pg_catalog."default" NOT NULL,
    email text COLLATE pg_catalog."default" NOT NULL,
    created_at timestamp with time zone NOT NULL,
    updated_at timestamp with time zone,
    CONSTRAINT employee_identities_pkey PRIMARY KEY (id),
    CONSTRAINT "uq:employee_identities.provider+employee_identities.provider_id" UNIQUE (provider, provider_id),
    CONSTRAINT employee_identities_employee_id_fkey FOREIGN KEY (employee_id)
        REFERENCES public.employees (id) MATCH SIMPLE
        ON UPDATE NO ACTION
        ON DELETE CASCADE
)

CREATE TABLE IF NOT EXISTS public.customers
(
    id uuid NOT NULL,
    customer_cic text COLLATE pg_catalog."default" NOT NULL,
    is_active boolean NOT NULL DEFAULT true,
    name text COLLATE pg_catalog."default" NOT NULL,
    last_name text COLLATE pg_catalog."default",
    total_debt bigint NOT NULL DEFAULT 0,
    credit_score bigint NOT NULL DEFAULT 0,
    credit_days bigint NOT NULL DEFAULT 0,
    date_limit date NOT NULL,
    last_date_purchase date NOT NULL,
    first_date_purchase_with_credit date,
    phone_number text COLLATE pg_catalog."default",
    credit_limit bigint NOT NULL DEFAULT 0,
    is_credit_limit_active boolean NOT NULL DEFAULT false,
    is_credit_limit boolean NOT NULL DEFAULT false,
    is_date_limit_active boolean NOT NULL DEFAULT false,
    is_date_limit boolean NOT NULL DEFAULT false,
    image_url text COLLATE pg_catalog."default",
    company_id uuid NOT NULL,
    created_at timestamp with time zone NOT NULL,
    updated_at timestamp with time zone,
    CONSTRAINT customers_pkey PRIMARY KEY (id),
    CONSTRAINT "uq:customers.customer_cic" UNIQUE (customer_cic),
    CONSTRAINT customers_company_id_fkey FOREIGN KEY (company_id)
        REFERENCES public.companies (id) MATCH SIMPLE
        ON UPDATE NO ACTION
        ON DELETE CASCADE
)

CREATE TABLE IF NOT EXISTS public.companies
(
    id uuid NOT NULL,
    owner_employee_id uuid NOT NULL,
    company_cic text COLLATE pg_catalog."default" NOT NULL,
    company_name text COLLATE pg_catalog."default" NOT NULL,
    ruc text COLLATE pg_catalog."default" NOT NULL,
    created_at timestamp with time zone NOT NULL,
    updated_at timestamp with time zone,
    CONSTRAINT companies_pkey PRIMARY KEY (id),
    CONSTRAINT "uq:companies.company_cic" UNIQUE (company_cic),
    CONSTRAINT "uq:companies.ruc" UNIQUE (ruc),
    CONSTRAINT companies_owner_employee_id_fkey FOREIGN KEY (owner_employee_id)
        REFERENCES public.employees (id) MATCH SIMPLE
        ON UPDATE NO ACTION
        ON DELETE RESTRICT
)
