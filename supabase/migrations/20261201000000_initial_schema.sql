-- StockPilot initial schema
-- Tables, constraints, indexes, triggers, row level security,
-- atomic inventory/sale functions and storage policies.

create schema if not exists private;

-- ---------------------------------------------------------------------------
-- Generic helpers
-- ---------------------------------------------------------------------------

create or replace function private.set_updated_at()
returns trigger
language plpgsql
set search_path = ''
as $$
begin
  new.updated_at = now();
  return new;
end;
$$;

-- ---------------------------------------------------------------------------
-- Tables
-- ---------------------------------------------------------------------------

create table public.profiles (
  id uuid primary key references auth.users (id) on delete cascade,
  full_name text not null default '',
  email text,
  phone text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table public.businesses (
  id uuid primary key default gen_random_uuid(),
  name text not null check (char_length(trim(name)) between 2 and 120),
  currency_code text not null default 'NGN' check (currency_code ~ '^[A-Z]{3}$'),
  timezone text not null default 'Africa/Lagos',
  phone text,
  email text,
  address text,
  created_by uuid references auth.users (id) on delete set null default auth.uid(),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table public.business_members (
  id uuid primary key default gen_random_uuid(),
  business_id uuid not null references public.businesses (id) on delete cascade,
  user_id uuid not null references auth.users (id) on delete cascade,
  role text not null default 'owner' check (role in ('owner', 'staff')),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  unique (business_id, user_id)
);

create table public.categories (
  id uuid primary key default gen_random_uuid(),
  business_id uuid not null references public.businesses (id) on delete cascade,
  name text not null check (char_length(trim(name)) between 1 and 80),
  description text,
  created_by uuid references auth.users (id) on delete set null default auth.uid(),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  archived_at timestamptz,
  unique (business_id, name),
  unique (id, business_id)
);

create table public.suppliers (
  id uuid primary key default gen_random_uuid(),
  business_id uuid not null references public.businesses (id) on delete cascade,
  name text not null check (char_length(trim(name)) between 1 and 120),
  contact_person text,
  phone text,
  email text,
  address text,
  notes text,
  created_by uuid references auth.users (id) on delete set null default auth.uid(),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  archived_at timestamptz,
  unique (id, business_id)
);

create table public.customers (
  id uuid primary key default gen_random_uuid(),
  business_id uuid not null references public.businesses (id) on delete cascade,
  full_name text not null check (char_length(trim(full_name)) between 1 and 120),
  phone text,
  email text,
  address text,
  notes text,
  created_by uuid references auth.users (id) on delete set null default auth.uid(),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  archived_at timestamptz,
  unique (id, business_id)
);

create table public.products (
  id uuid primary key default gen_random_uuid(),
  business_id uuid not null references public.businesses (id) on delete cascade,
  category_id uuid,
  supplier_id uuid,
  name text not null check (char_length(trim(name)) between 1 and 160),
  description text,
  sku text not null check (char_length(trim(sku)) between 1 and 64),
  barcode text,
  unit text not null default 'pcs',
  cost_price numeric(14, 2) not null default 0 check (cost_price >= 0),
  selling_price numeric(14, 2) not null default 0 check (selling_price >= 0),
  stock_quantity integer not null default 0 check (stock_quantity >= 0),
  low_stock_threshold integer not null default 5 check (low_stock_threshold >= 0),
  is_low_stock boolean generated always as (stock_quantity <= low_stock_threshold) stored,
  status text not null default 'active' check (status in ('active', 'inactive')),
  image_path text,
  created_by uuid references auth.users (id) on delete set null default auth.uid(),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  archived_at timestamptz,
  unique (business_id, sku),
  unique (id, business_id),
  foreign key (category_id, business_id)
    references public.categories (id, business_id) on delete set null (category_id),
  foreign key (supplier_id, business_id)
    references public.suppliers (id, business_id) on delete set null (supplier_id)
);

create table public.sales (
  id uuid primary key default gen_random_uuid(),
  business_id uuid not null references public.businesses (id) on delete cascade,
  customer_id uuid,
  reference text not null,
  subtotal numeric(14, 2) not null check (subtotal >= 0),
  discount numeric(14, 2) not null default 0 check (discount >= 0),
  total numeric(14, 2) not null check (total >= 0),
  amount_received numeric(14, 2) check (amount_received is null or amount_received >= 0),
  payment_method text not null check (payment_method in ('cash', 'bank_transfer')),
  notes text,
  created_by uuid references auth.users (id) on delete set null default auth.uid(),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  unique (business_id, reference),
  unique (id, business_id),
  check (discount <= subtotal),
  check (total = subtotal - discount),
  foreign key (customer_id, business_id)
    references public.customers (id, business_id)
);

create table public.sale_items (
  id uuid primary key default gen_random_uuid(),
  sale_id uuid not null,
  business_id uuid not null references public.businesses (id) on delete cascade,
  product_id uuid not null,
  product_name text not null,
  sku text not null,
  unit_price numeric(14, 2) not null check (unit_price >= 0),
  cost_price numeric(14, 2) not null check (cost_price >= 0),
  quantity integer not null check (quantity > 0),
  line_total numeric(14, 2) not null check (line_total >= 0),
  created_at timestamptz not null default now(),
  foreign key (sale_id, business_id)
    references public.sales (id, business_id) on delete cascade,
  foreign key (product_id, business_id)
    references public.products (id, business_id)
);

create table public.inventory_movements (
  id uuid primary key default gen_random_uuid(),
  business_id uuid not null references public.businesses (id) on delete cascade,
  product_id uuid not null,
  movement_type text not null check (movement_type in ('stock_in', 'stock_out', 'adjustment', 'sale')),
  quantity_change integer not null check (quantity_change <> 0),
  quantity_before integer not null check (quantity_before >= 0),
  quantity_after integer not null check (quantity_after >= 0),
  reason text not null,
  notes text,
  sale_id uuid,
  created_by uuid references auth.users (id) on delete set null default auth.uid(),
  created_at timestamptz not null default now(),
  check (quantity_after = quantity_before + quantity_change),
  foreign key (product_id, business_id)
    references public.products (id, business_id) on delete cascade,
  foreign key (sale_id, business_id)
    references public.sales (id, business_id)
);

-- ---------------------------------------------------------------------------
-- Indexes
-- ---------------------------------------------------------------------------

create index business_members_user_idx on public.business_members (user_id);
create index categories_business_idx on public.categories (business_id);
create index suppliers_business_idx on public.suppliers (business_id);
create index customers_business_idx on public.customers (business_id);
create index products_business_idx on public.products (business_id);
create index products_category_idx on public.products (category_id);
create index products_supplier_idx on public.products (supplier_id);
create index products_low_stock_idx on public.products (business_id) where is_low_stock and archived_at is null;
create index sales_business_created_idx on public.sales (business_id, created_at desc);
create index sales_customer_idx on public.sales (customer_id);
create index sale_items_sale_idx on public.sale_items (sale_id);
create index sale_items_product_idx on public.sale_items (product_id);
create index inventory_movements_product_idx on public.inventory_movements (product_id, created_at desc);
create index inventory_movements_business_idx on public.inventory_movements (business_id, created_at desc);

-- ---------------------------------------------------------------------------
-- updated_at triggers
-- ---------------------------------------------------------------------------

create trigger profiles_updated_at before update on public.profiles
  for each row execute function private.set_updated_at();
create trigger businesses_updated_at before update on public.businesses
  for each row execute function private.set_updated_at();
create trigger business_members_updated_at before update on public.business_members
  for each row execute function private.set_updated_at();
create trigger categories_updated_at before update on public.categories
  for each row execute function private.set_updated_at();
create trigger suppliers_updated_at before update on public.suppliers
  for each row execute function private.set_updated_at();
create trigger customers_updated_at before update on public.customers
  for each row execute function private.set_updated_at();
create trigger products_updated_at before update on public.products
  for each row execute function private.set_updated_at();
create trigger sales_updated_at before update on public.sales
  for each row execute function private.set_updated_at();

-- ---------------------------------------------------------------------------
-- Profile bootstrap
-- ---------------------------------------------------------------------------

create or replace function private.handle_new_user()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  insert into public.profiles (id, full_name, email)
  values (new.id, coalesce(new.raw_user_meta_data ->> 'full_name', ''), new.email)
  on conflict (id) do nothing;
  return new;
end;
$$;

create trigger on_auth_user_created
  after insert on auth.users
  for each row execute function private.handle_new_user();

-- ---------------------------------------------------------------------------
-- Membership helpers (used by RLS policies)
-- ---------------------------------------------------------------------------

create or replace function private.is_business_member(p_business_id uuid)
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select exists (
    select 1
    from public.business_members m
    where m.business_id = p_business_id
      and m.user_id = (select auth.uid())
  );
$$;

create or replace function private.is_business_owner(p_business_id uuid)
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select exists (
    select 1
    from public.business_members m
    where m.business_id = p_business_id
      and m.user_id = (select auth.uid())
      and m.role = 'owner'
  );
$$;

create or replace function private.can_access_business_folder(p_folder text)
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select exists (
    select 1
    from public.business_members m
    where m.business_id::text = p_folder
      and m.user_id = (select auth.uid())
  );
$$;

-- ---------------------------------------------------------------------------
-- Inventory primitives
-- ---------------------------------------------------------------------------

-- Applies a signed stock change to a locked product row and records the
-- movement. Callers are responsible for authorisation.
create or replace function private.apply_stock_change(
  p_product_id uuid,
  p_quantity_change integer,
  p_movement_type text,
  p_reason text,
  p_notes text,
  p_sale_id uuid,
  p_user_id uuid,
  p_created_at timestamptz default now()
)
returns public.inventory_movements
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_product public.products;
  v_new_quantity integer;
  v_movement public.inventory_movements;
begin
  if p_quantity_change = 0 then
    raise exception 'INVALID_QUANTITY: Quantity change cannot be zero.' using errcode = '22023';
  end if;

  select * into v_product
  from public.products
  where id = p_product_id
  for update;

  if not found then
    raise exception 'PRODUCT_NOT_FOUND: Product does not exist.' using errcode = 'P0002';
  end if;

  v_new_quantity := v_product.stock_quantity + p_quantity_change;

  if v_new_quantity < 0 then
    raise exception 'INSUFFICIENT_STOCK: % has only % % in stock.',
      v_product.name, v_product.stock_quantity, v_product.unit
      using errcode = 'P0001';
  end if;

  update public.products
  set stock_quantity = v_new_quantity
  where id = p_product_id;

  insert into public.inventory_movements (
    business_id, product_id, movement_type, quantity_change,
    quantity_before, quantity_after, reason, notes, sale_id, created_by, created_at
  )
  values (
    v_product.business_id, p_product_id, p_movement_type, p_quantity_change,
    v_product.stock_quantity, v_new_quantity, p_reason, p_notes, p_sale_id, p_user_id, p_created_at
  )
  returning * into v_movement;

  return v_movement;
end;
$$;

-- Records the opening stock of newly created products as a movement.
create or replace function private.record_opening_stock()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  if new.stock_quantity > 0 then
    insert into public.inventory_movements (
      business_id, product_id, movement_type, quantity_change,
      quantity_before, quantity_after, reason, created_by, created_at
    )
    values (
      new.business_id, new.id, 'stock_in', new.stock_quantity,
      0, new.stock_quantity, 'Opening stock', new.created_by, new.created_at
    );
  end if;
  return new;
end;
$$;

create trigger products_opening_stock
  after insert on public.products
  for each row execute function private.record_opening_stock();

-- Creates a sale, its items and the corresponding inventory deductions in a
-- single transaction. Product prices are always read from the database.
create or replace function private.record_sale(
  p_business_id uuid,
  p_user_id uuid,
  p_items jsonb,
  p_payment_method text,
  p_customer_id uuid default null,
  p_discount numeric default 0,
  p_amount_received numeric default null,
  p_notes text default null,
  p_created_at timestamptz default now()
)
returns uuid
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_line record;
  v_product public.products;
  v_subtotal numeric(14, 2) := 0;
  v_discount numeric(14, 2) := coalesce(p_discount, 0);
  v_total numeric(14, 2);
  v_sale_id uuid;
  v_reference text;
  v_timezone text;
begin
  if p_payment_method not in ('cash', 'bank_transfer') then
    raise exception 'INVALID_PAYMENT_METHOD: Unsupported payment method.' using errcode = '22023';
  end if;

  if p_items is null or jsonb_typeof(p_items) <> 'array' or jsonb_array_length(p_items) = 0 then
    raise exception 'EMPTY_CART: A sale must contain at least one item.' using errcode = '22023';
  end if;

  if exists (
    select 1 from jsonb_array_elements(p_items) e
    where (e ->> 'product_id') is null
       or (e ->> 'quantity') is null
       or (e ->> 'quantity')::integer <= 0
  ) then
    raise exception 'INVALID_ITEM: Every item needs a product and a positive quantity.' using errcode = '22023';
  end if;

  if p_customer_id is not null and not exists (
    select 1 from public.customers
    where id = p_customer_id and business_id = p_business_id and archived_at is null
  ) then
    raise exception 'CUSTOMER_NOT_FOUND: The selected customer does not exist.' using errcode = 'P0002';
  end if;

  -- Lock every product in a deterministic order and validate stock first.
  for v_line in
    select (e ->> 'product_id')::uuid as product_id,
           sum((e ->> 'quantity')::integer)::integer as quantity
    from jsonb_array_elements(p_items) e
    group by 1
    order by 1
  loop
    select * into v_product
    from public.products
    where id = v_line.product_id and business_id = p_business_id
    for update;

    if not found then
      raise exception 'PRODUCT_NOT_FOUND: A product in the cart no longer exists.' using errcode = 'P0002';
    end if;

    if v_product.archived_at is not null or v_product.status <> 'active' then
      raise exception 'PRODUCT_UNAVAILABLE: % is not available for sale.', v_product.name using errcode = 'P0001';
    end if;

    if v_product.stock_quantity < v_line.quantity then
      raise exception 'INSUFFICIENT_STOCK: % has only % % in stock.',
        v_product.name, v_product.stock_quantity, v_product.unit
        using errcode = 'P0001';
    end if;

    v_subtotal := v_subtotal + v_product.selling_price * v_line.quantity;
  end loop;

  if v_discount < 0 or v_discount > v_subtotal then
    raise exception 'INVALID_DISCOUNT: Discount must be between zero and the subtotal.' using errcode = '22023';
  end if;

  v_total := v_subtotal - v_discount;

  if p_payment_method = 'cash' and p_amount_received is not null and p_amount_received < v_total then
    raise exception 'INSUFFICIENT_PAYMENT: Amount received is less than the total.' using errcode = '22023';
  end if;

  select timezone into v_timezone from public.businesses where id = p_business_id;
  v_reference := 'SP-' || to_char(p_created_at at time zone coalesce(v_timezone, 'UTC'), 'YYMMDD')
    || '-' || upper(substr(md5(gen_random_uuid()::text), 1, 6));

  insert into public.sales (
    business_id, customer_id, reference, subtotal, discount, total,
    amount_received, payment_method, notes, created_by, created_at, updated_at
  )
  values (
    p_business_id, p_customer_id, v_reference, v_subtotal, v_discount, v_total,
    p_amount_received, p_payment_method, nullif(trim(coalesce(p_notes, '')), ''),
    p_user_id, p_created_at, p_created_at
  )
  returning id into v_sale_id;

  for v_line in
    select (e ->> 'product_id')::uuid as product_id,
           sum((e ->> 'quantity')::integer)::integer as quantity
    from jsonb_array_elements(p_items) e
    group by 1
    order by 1
  loop
    select * into v_product from public.products where id = v_line.product_id;

    insert into public.sale_items (
      sale_id, business_id, product_id, product_name, sku,
      unit_price, cost_price, quantity, line_total, created_at
    )
    values (
      v_sale_id, p_business_id, v_product.id, v_product.name, v_product.sku,
      v_product.selling_price, v_product.cost_price, v_line.quantity,
      v_product.selling_price * v_line.quantity, p_created_at
    );

    perform private.apply_stock_change(
      v_product.id, -v_line.quantity, 'sale', 'Sale ' || v_reference,
      null, v_sale_id, p_user_id, p_created_at
    );
  end loop;

  return v_sale_id;
end;
$$;

-- ---------------------------------------------------------------------------
-- Public RPC functions
-- ---------------------------------------------------------------------------

create or replace function public.create_business(
  p_name text,
  p_currency_code text default 'NGN',
  p_phone text default null,
  p_email text default null,
  p_address text default null
)
returns public.businesses
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_user_id uuid := auth.uid();
  v_business public.businesses;
begin
  if v_user_id is null then
    raise exception 'NOT_AUTHENTICATED: Sign in to continue.' using errcode = '28000';
  end if;

  if char_length(trim(coalesce(p_name, ''))) < 2 then
    raise exception 'INVALID_BUSINESS_NAME: Business name must have at least 2 characters.' using errcode = '22023';
  end if;

  if exists (select 1 from public.business_members where user_id = v_user_id) then
    raise exception 'ALREADY_MEMBER: Your account already belongs to a business.' using errcode = '23505';
  end if;

  insert into public.businesses (name, currency_code, phone, email, address, created_by)
  values (
    trim(p_name), upper(coalesce(p_currency_code, 'NGN')),
    nullif(trim(coalesce(p_phone, '')), ''),
    nullif(trim(coalesce(p_email, '')), ''),
    nullif(trim(coalesce(p_address, '')), ''),
    v_user_id
  )
  returning * into v_business;

  insert into public.business_members (business_id, user_id, role)
  values (v_business.id, v_user_id, 'owner');

  return v_business;
end;
$$;

create or replace function public.adjust_stock(
  p_product_id uuid,
  p_movement_type text,
  p_quantity integer,
  p_reason text,
  p_notes text default null
)
returns public.inventory_movements
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_business_id uuid;
  v_archived_at timestamptz;
  v_change integer;
begin
  select business_id, archived_at into v_business_id, v_archived_at
  from public.products
  where id = p_product_id;

  if v_business_id is null or not private.is_business_member(v_business_id) then
    raise exception 'PRODUCT_NOT_FOUND: Product does not exist.' using errcode = 'P0002';
  end if;

  if v_archived_at is not null then
    raise exception 'PRODUCT_ARCHIVED: Archived products cannot be adjusted.' using errcode = 'P0001';
  end if;

  if char_length(trim(coalesce(p_reason, ''))) = 0 then
    raise exception 'REASON_REQUIRED: Provide a reason for this stock change.' using errcode = '22023';
  end if;

  v_change := case p_movement_type
    when 'stock_in' then abs(p_quantity)
    when 'stock_out' then -abs(p_quantity)
    when 'adjustment' then p_quantity
    else null
  end;

  if v_change is null then
    raise exception 'INVALID_MOVEMENT_TYPE: Unsupported movement type.' using errcode = '22023';
  end if;

  return private.apply_stock_change(
    p_product_id, v_change, p_movement_type, trim(p_reason),
    nullif(trim(coalesce(p_notes, '')), ''), null, auth.uid()
  );
end;
$$;

create or replace function public.create_sale(
  p_business_id uuid,
  p_items jsonb,
  p_payment_method text,
  p_customer_id uuid default null,
  p_discount numeric default 0,
  p_amount_received numeric default null,
  p_notes text default null
)
returns uuid
language plpgsql
security definer
set search_path = ''
as $$
begin
  if auth.uid() is null or not private.is_business_member(p_business_id) then
    raise exception 'FORBIDDEN: You do not have access to this business.' using errcode = '42501';
  end if;

  return private.record_sale(
    p_business_id, auth.uid(), p_items, p_payment_method,
    p_customer_id, p_discount, p_amount_received, p_notes, now()
  );
end;
$$;

create or replace function public.dashboard_summary(p_business_id uuid)
returns jsonb
language plpgsql
stable
security definer
set search_path = ''
as $$
declare
  v_timezone text;
  v_today_start timestamptz;
  v_result jsonb;
begin
  if not private.is_business_member(p_business_id) then
    raise exception 'FORBIDDEN: You do not have access to this business.' using errcode = '42501';
  end if;

  select timezone into v_timezone from public.businesses where id = p_business_id;
  v_today_start := date_trunc('day', now() at time zone v_timezone) at time zone v_timezone;

  select jsonb_build_object(
    'today_sales_total', coalesce((
      select sum(total) from public.sales
      where business_id = p_business_id and created_at >= v_today_start), 0),
    'today_sales_count', (
      select count(*) from public.sales
      where business_id = p_business_id and created_at >= v_today_start),
    'total_revenue', coalesce((
      select sum(total) from public.sales where business_id = p_business_id), 0),
    'total_sales_count', (
      select count(*) from public.sales where business_id = p_business_id),
    'total_products', (
      select count(*) from public.products
      where business_id = p_business_id and archived_at is null),
    'inventory_value', coalesce((
      select sum(cost_price * stock_quantity) from public.products
      where business_id = p_business_id and archived_at is null), 0),
    'low_stock_count', (
      select count(*) from public.products
      where business_id = p_business_id and archived_at is null
        and is_low_stock and stock_quantity > 0),
    'out_of_stock_count', (
      select count(*) from public.products
      where business_id = p_business_id and archived_at is null and stock_quantity = 0),
    'daily_sales', (
      select coalesce(jsonb_agg(jsonb_build_object('day', d.day, 'total', coalesce(s.total, 0)) order by d.day), '[]'::jsonb)
      from (
        select generate_series(
          (now() at time zone v_timezone)::date - 6,
          (now() at time zone v_timezone)::date,
          interval '1 day'
        )::date as day
      ) d
      left join (
        select (created_at at time zone v_timezone)::date as day, sum(total) as total
        from public.sales
        where business_id = p_business_id
          and created_at >= v_today_start - interval '6 days'
        group by 1
      ) s on s.day = d.day
    )
  ) into v_result;

  return v_result;
end;
$$;

-- ---------------------------------------------------------------------------
-- Privileges
-- ---------------------------------------------------------------------------

revoke all on schema private from public, anon;
grant usage on schema private to authenticated;
revoke all on all functions in schema private from public, anon, authenticated;
grant execute on function private.is_business_member(uuid) to authenticated;
grant execute on function private.is_business_owner(uuid) to authenticated;
grant execute on function private.can_access_business_folder(text) to authenticated;

revoke execute on function public.create_business(text, text, text, text, text) from public, anon;
revoke execute on function public.adjust_stock(uuid, text, integer, text, text) from public, anon;
revoke execute on function public.create_sale(uuid, jsonb, text, uuid, numeric, numeric, text) from public, anon;
revoke execute on function public.dashboard_summary(uuid) from public, anon;
grant execute on function public.create_business(text, text, text, text, text) to authenticated;
grant execute on function public.adjust_stock(uuid, text, integer, text, text) to authenticated;
grant execute on function public.create_sale(uuid, jsonb, text, uuid, numeric, numeric, text) to authenticated;
grant execute on function public.dashboard_summary(uuid) to authenticated;

revoke all on all tables in schema public from anon;

-- Businesses and memberships are created only through create_business().
revoke insert, delete on public.businesses from authenticated;
revoke insert, update, delete on public.business_members from authenticated;

-- Stock quantities change only through adjust_stock() and create_sale().
revoke update on public.products from authenticated;
grant update (
  category_id, supplier_id, name, description, sku, barcode, unit,
  cost_price, selling_price, low_stock_threshold, status, image_path, archived_at
) on public.products to authenticated;
revoke delete on public.products from authenticated;

-- Sales and movements are append-only and written by functions.
revoke insert, update, delete on public.sales from authenticated;
revoke insert, update, delete on public.sale_items from authenticated;
revoke insert, update, delete on public.inventory_movements from authenticated;

-- ---------------------------------------------------------------------------
-- Row level security
-- ---------------------------------------------------------------------------

alter table public.profiles enable row level security;
alter table public.businesses enable row level security;
alter table public.business_members enable row level security;
alter table public.categories enable row level security;
alter table public.suppliers enable row level security;
alter table public.customers enable row level security;
alter table public.products enable row level security;
alter table public.sales enable row level security;
alter table public.sale_items enable row level security;
alter table public.inventory_movements enable row level security;

create policy "Users read their own profile" on public.profiles
  for select to authenticated using (id = (select auth.uid()));
create policy "Users update their own profile" on public.profiles
  for update to authenticated
  using (id = (select auth.uid()))
  with check (id = (select auth.uid()));

create policy "Members read their businesses" on public.businesses
  for select to authenticated using (private.is_business_member(id));
create policy "Owners update their businesses" on public.businesses
  for update to authenticated
  using (private.is_business_owner(id))
  with check (private.is_business_owner(id));

create policy "Members read memberships of their businesses" on public.business_members
  for select to authenticated using (private.is_business_member(business_id));

create policy "Members read categories" on public.categories
  for select to authenticated using (private.is_business_member(business_id));
create policy "Members create categories" on public.categories
  for insert to authenticated
  with check (private.is_business_member(business_id) and created_by = (select auth.uid()));
create policy "Members update categories" on public.categories
  for update to authenticated
  using (private.is_business_member(business_id))
  with check (private.is_business_member(business_id));
create policy "Members delete categories" on public.categories
  for delete to authenticated using (private.is_business_member(business_id));

create policy "Members read suppliers" on public.suppliers
  for select to authenticated using (private.is_business_member(business_id));
create policy "Members create suppliers" on public.suppliers
  for insert to authenticated
  with check (private.is_business_member(business_id) and created_by = (select auth.uid()));
create policy "Members update suppliers" on public.suppliers
  for update to authenticated
  using (private.is_business_member(business_id))
  with check (private.is_business_member(business_id));

create policy "Members read customers" on public.customers
  for select to authenticated using (private.is_business_member(business_id));
create policy "Members create customers" on public.customers
  for insert to authenticated
  with check (private.is_business_member(business_id) and created_by = (select auth.uid()));
create policy "Members update customers" on public.customers
  for update to authenticated
  using (private.is_business_member(business_id))
  with check (private.is_business_member(business_id));

create policy "Members read products" on public.products
  for select to authenticated using (private.is_business_member(business_id));
create policy "Members create products" on public.products
  for insert to authenticated
  with check (private.is_business_member(business_id) and created_by = (select auth.uid()));
create policy "Members update products" on public.products
  for update to authenticated
  using (private.is_business_member(business_id))
  with check (private.is_business_member(business_id));

create policy "Members read sales" on public.sales
  for select to authenticated using (private.is_business_member(business_id));
create policy "Members read sale items" on public.sale_items
  for select to authenticated using (private.is_business_member(business_id));
create policy "Members read inventory movements" on public.inventory_movements
  for select to authenticated using (private.is_business_member(business_id));

-- ---------------------------------------------------------------------------
-- Storage: product images
-- Objects are stored as <business_id>/<product_id>/<file name>.
-- ---------------------------------------------------------------------------

insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values ('product-images', 'product-images', false, 5242880, array['image/jpeg', 'image/png', 'image/webp'])
on conflict (id) do nothing;

create policy "Members read product images" on storage.objects
  for select to authenticated
  using (bucket_id = 'product-images' and private.can_access_business_folder((storage.foldername(name))[1]));
create policy "Members upload product images" on storage.objects
  for insert to authenticated
  with check (bucket_id = 'product-images' and private.can_access_business_folder((storage.foldername(name))[1]));
create policy "Members update product images" on storage.objects
  for update to authenticated
  using (bucket_id = 'product-images' and private.can_access_business_folder((storage.foldername(name))[1]))
  with check (bucket_id = 'product-images' and private.can_access_business_folder((storage.foldername(name))[1]));
create policy "Members delete product images" on storage.objects
  for delete to authenticated
  using (bucket_id = 'product-images' and private.can_access_business_folder((storage.foldername(name))[1]));
