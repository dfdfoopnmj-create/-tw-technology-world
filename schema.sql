-- TW Technology World: starter database schema for Supabase
create table if not exists public.products (
  id uuid primary key default gen_random_uuid(),
  name text not null,
  description text,
  category text,
  price_iqd bigint not null check (price_iqd >= 0),
  image_urls text[] default '{}',
  stock integer not null default 0 check (stock >= 0),
  is_active boolean not null default true,
  created_at timestamptz not null default now()
);

create table if not exists public.orders (
  id uuid primary key default gen_random_uuid(),
  customer_name text not null,
  phone text not null,
  address text not null,
  total_iqd bigint not null check (total_iqd >= 0),
  payment_method text not null default 'cash_on_delivery',
  status text not null default 'new',
  created_at timestamptz not null default now()
);

create table if not exists public.order_items (
  id uuid primary key default gen_random_uuid(),
  order_id uuid not null references public.orders(id) on delete cascade,
  product_id text,
  product_name text not null,
  quantity integer not null check (quantity > 0),
  unit_price_iqd bigint not null check (unit_price_iqd >= 0)
);

-- IMPORTANT: Before production, enable Row Level Security (RLS), create
-- customer/admin policies, and never expose the service_role key in the app.
-- Admin access should be restricted to your own authenticated account.
