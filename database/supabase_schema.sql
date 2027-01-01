-- ============================================================================
-- Toko Emas Mekar — Supabase (PostgreSQL) Database Schema & Migration Script
-- ============================================================================
-- Petunjuk Penggunaan di Supabase:
-- 1. Buka dashboard Supabase (https://supabase.com/dashboard)
-- 2. Pilih project Anda -> Masuk ke menu "SQL Editor"
-- 3. Buat "New Query", paste seluruh isi file ini, lalu tekan tombol "Run"
--
-- Karakteristik Script Ini:
-- - 100% IDEMPOTENT & AMAN DIJALANKAN BERULANG KALI (Safe for re-running)
-- - Menyertakan ALTER TABLE IF NOT EXISTS untuk migrasi tabel yang sudah ada
-- - Menangani kolom checkout (shipping_method, payment_method, total_idr, dll.)
-- - Mengatasi error "column o.shipping_method does not exist" secara tuntas
-- - Dilengkapi RPC atomik create_checkout_order & verify_admin_credentials
-- - Dilengkapi RLS (Row Level Security) siap pakai untuk storefront & admin
-- ============================================================================

-- Ekstensi untuk UUID dan enkripsi password bcrypt
create extension if not exists "pgcrypto";

-- ----------------------------------------------------------------------------
-- 0. Helper Trigger: auto-update updated_at column
-- ----------------------------------------------------------------------------
create or replace function public.set_updated_at()
returns trigger
language plpgsql
as $$
begin
  new.updated_at = now();
  return new;
end;
$$;

-- ----------------------------------------------------------------------------
-- 1. Profiles (Role-based access linked to auth.users)
-- ----------------------------------------------------------------------------
create table if not exists public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  full_name text not null,
  email text unique not null,
  role text not null default 'staff' check (role in ('admin', 'staff', 'customer')),
  avatar_url text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

alter table public.profiles add column if not exists full_name text;
alter table public.profiles add column if not exists email text;
alter table public.profiles add column if not exists role text default 'staff';
alter table public.profiles add column if not exists avatar_url text;
alter table public.profiles add column if not exists created_at timestamptz default now();
alter table public.profiles add column if not exists updated_at timestamptz default now();

drop trigger if exists trg_profiles_updated_at on public.profiles;
create trigger trg_profiles_updated_at
  before update on public.profiles
  for each row execute function public.set_updated_at();

-- Fungsi is_admin untuk RLS
create or replace function public.is_admin()
returns boolean
language sql
stable
security definer
set search_path = public
as $$
  select coalesce(
    (
      select true
      from public.profiles
      where id = auth.uid()
        and role in ('admin', 'staff')
      limit 1
    ),
    false
  );
$$;

-- ----------------------------------------------------------------------------
-- 2. Admin Users (Akun Login Admin & Staf Toko Emas Mekar)
-- ----------------------------------------------------------------------------
create table if not exists public.admin_users (
  id uuid primary key default gen_random_uuid(),
  email text unique not null,
  password_hash text not null,
  full_name text not null,
  role text not null default 'admin' check (role in ('admin', 'staff', 'super_admin')),
  is_active boolean not null default true,
  last_login_at timestamptz,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

alter table public.admin_users add column if not exists email text;
alter table public.admin_users add column if not exists password_hash text;
alter table public.admin_users add column if not exists full_name text;
alter table public.admin_users add column if not exists role text default 'admin';
alter table public.admin_users add column if not exists is_active boolean default true;
alter table public.admin_users add column if not exists last_login_at timestamptz;
alter table public.admin_users add column if not exists created_at timestamptz default now();
alter table public.admin_users add column if not exists updated_at timestamptz default now();

drop trigger if exists trg_admin_users_updated_at on public.admin_users;
create trigger trg_admin_users_updated_at
  before update on public.admin_users
  for each row execute function public.set_updated_at();

-- RPC function: verifikasi login admin tanpa membocorkan hash password
drop function if exists public.verify_admin_credentials;
create or replace function public.verify_admin_credentials(
  p_email text,
  p_password text
)
returns table(
  id uuid,
  email text,
  full_name text,
  role text,
  is_active boolean
)
language plpgsql
security definer
set search_path = public
as $$
begin
  return query
  select u.id, u.email, u.full_name, u.role, u.is_active
  from public.admin_users u
  where lower(trim(u.email)) = lower(trim(p_email))
    and u.is_active = true
    and u.password_hash = crypt(p_password, u.password_hash);

  -- update last login timestamp if matched
  update public.admin_users
  set last_login_at = now()
  where lower(trim(public.admin_users.email)) = lower(trim(p_email))
    and public.admin_users.is_active = true
    and public.admin_users.password_hash = crypt(p_password, public.admin_users.password_hash);
end;
$$;

-- ----------------------------------------------------------------------------
-- 3. Categories (Kategori Perhiasan)
-- ----------------------------------------------------------------------------
create table if not exists public.categories (
  id uuid primary key default gen_random_uuid(),
  slug text unique not null,
  name text not null,
  filter_class text not null,
  icon_url text,
  sort_order integer not null default 0,
  created_at timestamptz not null default now()
);

alter table public.categories add column if not exists slug text;
alter table public.categories add column if not exists name text;
alter table public.categories add column if not exists filter_class text;
alter table public.categories add column if not exists icon_url text;
alter table public.categories add column if not exists sort_order integer default 0;

-- ----------------------------------------------------------------------------
-- 4. Products (Katalog Perhiasan)
-- ----------------------------------------------------------------------------
create table if not exists public.products (
  id uuid primary key default gen_random_uuid(),
  sku text unique not null,
  name text not null,
  slug text unique not null,
  category_id uuid references public.categories(id) on delete set null,
  weight_grams numeric(8,2) not null check (weight_grams > 0),
  karat text not null,
  material text not null check (material in ('Gold', 'Perak', 'Emas Putih', 'Permata')),
  stock_qty integer not null default 1 check (stock_qty >= 0),
  price_idr bigint not null check (price_idr >= 0),
  rating numeric(2,1) not null default 5.0 check (rating >= 0 and rating <= 5.0),
  image_url text,
  description text,
  is_featured boolean not null default false,
  is_active boolean not null default true,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

alter table public.products add column if not exists sku text;
alter table public.products add column if not exists name text;
alter table public.products add column if not exists slug text;
alter table public.products add column if not exists category_id uuid references public.categories(id) on delete set null;
alter table public.products add column if not exists weight_grams numeric(8,2) default 1.0;
alter table public.products add column if not exists karat text default '18k';
alter table public.products add column if not exists material text default 'Gold';
alter table public.products add column if not exists stock_qty integer default 1;
alter table public.products add column if not exists price_idr bigint default 0;
alter table public.products add column if not exists rating numeric(2,1) default 5.0;
alter table public.products add column if not exists image_url text;
alter table public.products add column if not exists description text;
alter table public.products add column if not exists is_featured boolean default false;
alter table public.products add column if not exists is_active boolean default true;
alter table public.products add column if not exists created_at timestamptz default now();
alter table public.products add column if not exists updated_at timestamptz default now();

create index if not exists idx_products_category on public.products(category_id);
create index if not exists idx_products_active on public.products(is_active);

drop trigger if exists trg_products_updated_at on public.products;
create trigger trg_products_updated_at
  before update on public.products
  for each row execute function public.set_updated_at();

-- ----------------------------------------------------------------------------
-- 5. Services (Jasa Custom & Jasa Cuci / Chrome)
-- ----------------------------------------------------------------------------
create table if not exists public.services (
  id uuid primary key default gen_random_uuid(),
  slug text unique not null,
  title text not null,
  summary text not null,
  description text not null,
  base_price_idr bigint not null default 0,
  estimated_duration text,
  image_url text,
  is_active boolean not null default true,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

alter table public.services add column if not exists slug text;
alter table public.services add column if not exists title text;
alter table public.services add column if not exists summary text;
alter table public.services add column if not exists description text;
alter table public.services add column if not exists base_price_idr bigint default 0;
alter table public.services add column if not exists estimated_duration text;
alter table public.services add column if not exists image_url text;
alter table public.services add column if not exists is_active boolean default true;
alter table public.services add column if not exists created_at timestamptz default now();
alter table public.services add column if not exists updated_at timestamptz default now();

drop trigger if exists trg_services_updated_at on public.services;
create trigger trg_services_updated_at
  before update on public.services
  for each row execute function public.set_updated_at();

-- ----------------------------------------------------------------------------
-- 6. Orders (Pesanan Toko, Checkout, Grosir, Custom & Cuci)
-- ----------------------------------------------------------------------------
create table if not exists public.orders (
  id uuid primary key default gen_random_uuid(),
  order_code text unique not null,
  customer_name text not null,
  customer_phone text not null,
  customer_email text,
  order_type text not null default 'Pembelian Katalog',
  shipping_method text not null default 'Ambil di Toko',
  shipping_address text,
  payment_method text not null default 'Bayar di Toko',
  payment_status text not null default 'unpaid',
  notes text,
  subtotal_idr bigint not null default 0,
  shipping_fee_idr bigint not null default 0,
  total_idr bigint not null default 0,
  status text not null default 'pending',
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

-- KUNCI: Migrasi protektif agar tabel yang sudah ada langsung memiliki seluruh kolom checkout
alter table public.orders add column if not exists order_code text;
alter table public.orders add column if not exists customer_name text;
alter table public.orders add column if not exists customer_phone text;
alter table public.orders add column if not exists customer_email text;
alter table public.orders add column if not exists order_type text not null default 'Pembelian Katalog';
alter table public.orders add column if not exists shipping_method text not null default 'Ambil di Toko';
alter table public.orders add column if not exists shipping_address text;
alter table public.orders add column if not exists payment_method text not null default 'Bayar di Toko';
alter table public.orders add column if not exists payment_status text not null default 'unpaid';
alter table public.orders add column if not exists notes text;
alter table public.orders add column if not exists subtotal_idr bigint not null default 0;
alter table public.orders add column if not exists shipping_fee_idr bigint not null default 0;
alter table public.orders add column if not exists total_idr bigint not null default 0;
alter table public.orders add column if not exists status text not null default 'pending';
alter table public.orders add column if not exists created_at timestamptz not null default now();
alter table public.orders add column if not exists updated_at timestamptz not null default now();

create index if not exists idx_orders_status on public.orders(status);
create index if not exists idx_orders_created_at on public.orders(created_at desc);

drop trigger if exists trg_orders_updated_at on public.orders;
create trigger trg_orders_updated_at
  before update on public.orders
  for each row execute function public.set_updated_at();

-- ----------------------------------------------------------------------------
-- 7. Order Items (Rincian Barang yang Dipesan)
-- ----------------------------------------------------------------------------
create table if not exists public.order_items (
  id uuid primary key default gen_random_uuid(),
  order_id uuid not null references public.orders(id) on delete cascade,
  product_id uuid references public.products(id) on delete set null,
  service_id uuid references public.services(id) on delete set null,
  item_name text not null,
  weight_grams numeric(8,2),
  karat text,
  material text,
  image_url text,
  quantity integer not null default 1,
  unit_price_idr bigint not null default 0,
  subtotal_idr bigint generated always as (quantity * unit_price_idr) stored
);

-- KUNCI: Migrasi protektif untuk kolom rincian barang
alter table public.order_items add column if not exists product_id uuid references public.products(id) on delete set null;
alter table public.order_items add column if not exists service_id uuid references public.services(id) on delete set null;
alter table public.order_items add column if not exists item_name text;
alter table public.order_items add column if not exists weight_grams numeric(8,2);
alter table public.order_items add column if not exists karat text;
alter table public.order_items add column if not exists material text;
alter table public.order_items add column if not exists image_url text;
alter table public.order_items add column if not exists quantity integer not null default 1;
alter table public.order_items add column if not exists unit_price_idr bigint not null default 0;

create index if not exists idx_order_items_order on public.order_items(order_id);

-- ----------------------------------------------------------------------------
-- 8. View: v_order_checkout_summary (Preview Lengkap Pesanan & Barang)
-- ----------------------------------------------------------------------------
-- Drop view terlebih dahulu untuk menghindari collision struktur kolom pada Postgres
drop view if exists public.v_order_checkout_summary cascade;

create view public.v_order_checkout_summary as
select
  o.id,
  o.order_code,
  o.customer_name,
  o.customer_phone,
  o.customer_email,
  o.order_type,
  o.shipping_method,
  o.shipping_address,
  o.payment_method,
  o.payment_status,
  o.subtotal_idr,
  o.shipping_fee_idr,
  o.total_idr,
  o.status,
  o.notes,
  o.created_at,
  coalesce(
    jsonb_agg(
      jsonb_build_object(
        'item_name', oi.item_name,
        'weight_grams', oi.weight_grams,
        'karat', oi.karat,
        'material', oi.material,
        'image_url', oi.image_url,
        'quantity', oi.quantity,
        'unit_price_idr', oi.unit_price_idr,
        'subtotal_idr', (oi.quantity * oi.unit_price_idr)
      )
    ) filter (where oi.id is not null),
    '[]'::jsonb
  ) as items_preview
from public.orders o
left join public.order_items oi on oi.order_id = o.id
group by o.id;

-- ----------------------------------------------------------------------------
-- 9. RPC Function: create_checkout_order (Transaksi Atomik Checkout)
-- ----------------------------------------------------------------------------
drop function if exists public.create_checkout_order;

create or replace function public.create_checkout_order(
  p_customer_name text,
  p_customer_phone text,
  p_customer_email text default null,
  p_order_type text default 'Pembelian Katalog',
  p_shipping_method text default 'Ambil di Toko',
  p_shipping_address text default null,
  p_payment_method text default 'Bayar di Toko',
  p_notes text default null,
  p_items jsonb default '[]'::jsonb
)
returns uuid
language plpgsql
security definer
set search_path = public
as $$
declare
  v_order_id uuid;
  v_order_code text;
  v_subtotal bigint := 0;
  v_shipping_fee bigint := 0;
  v_item jsonb;
begin
  if jsonb_array_length(coalesce(p_items, '[]'::jsonb)) = 0 then
    raise exception 'Keranjang checkout tidak boleh kosong';
  end if;

  v_order_code := 'ORD-' || to_char(now(), 'YYMMDD') || '-' || lpad((floor(random() * 9000 + 1000))::int::text, 4, '0');
  v_shipping_fee := case when p_shipping_method = 'Kurir Asuransi' then 25000 else 0 end;

  select coalesce(sum(((elem->>'quantity')::bigint) * ((elem->>'unit_price_idr')::bigint)), 0)
  into v_subtotal
  from jsonb_array_elements(p_items) as elem;

  insert into public.orders (
    order_code, customer_name, customer_phone, customer_email,
    order_type, shipping_method, shipping_address, payment_method,
    notes, subtotal_idr, shipping_fee_idr, total_idr, status, payment_status
  ) values (
    v_order_code, p_customer_name, p_customer_phone, p_customer_email,
    p_order_type, p_shipping_method, p_shipping_address, p_payment_method,
    p_notes, v_subtotal, v_shipping_fee, v_subtotal + v_shipping_fee, 'pending', 'unpaid'
  )
  returning id into v_order_id;

  for v_item in select * from jsonb_array_elements(p_items)
  loop
    insert into public.order_items (
      order_id, product_id, item_name, weight_grams, karat, material, image_url, quantity, unit_price_idr
    ) values (
      v_order_id,
      nullif(v_item->>'product_id', '')::uuid,
      coalesce(v_item->>'item_name', 'Perhiasan'),
      nullif(v_item->>'weight_grams', '')::numeric,
      v_item->>'karat',
      v_item->>'material',
      v_item->>'image_url',
      coalesce((v_item->>'quantity')::integer, 1),
      coalesce((v_item->>'unit_price_idr')::bigint, 0)
    );
  end loop;

  return v_order_id;
end;
$$;

-- ----------------------------------------------------------------------------
-- 10. Blog Posts (Publikasi & Artikel)
-- ----------------------------------------------------------------------------
create table if not exists public.blog_posts (
  id uuid primary key default gen_random_uuid(),
  slug text unique not null,
  title text not null,
  excerpt text not null,
  content text,
  image_url text,
  published_date date not null default current_date,
  is_published boolean not null default true,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

alter table public.blog_posts add column if not exists slug text;
alter table public.blog_posts add column if not exists title text;
alter table public.blog_posts add column if not exists excerpt text;
alter table public.blog_posts add column if not exists content text;
alter table public.blog_posts add column if not exists image_url text;
alter table public.blog_posts add column if not exists published_date date default current_date;
alter table public.blog_posts add column if not exists is_published boolean default true;
alter table public.blog_posts add column if not exists created_at timestamptz default now();
alter table public.blog_posts add column if not exists updated_at timestamptz default now();

drop trigger if exists trg_blog_posts_updated_at on public.blog_posts;
create trigger trg_blog_posts_updated_at
  before update on public.blog_posts
  for each row execute function public.set_updated_at();

-- ----------------------------------------------------------------------------
-- 11. Testimonials (Ulasan Pelanggan)
-- ----------------------------------------------------------------------------
create table if not exists public.testimonials (
  id uuid primary key default gen_random_uuid(),
  customer_name text not null,
  quote text not null,
  rating_percent integer not null default 100 check (rating_percent between 0 and 100),
  avatar_url text,
  is_published boolean not null default true,
  created_at timestamptz not null default now()
);

alter table public.testimonials add column if not exists customer_name text;
alter table public.testimonials add column if not exists quote text;
alter table public.testimonials add column if not exists rating_percent integer default 100;
alter table public.testimonials add column if not exists avatar_url text;
alter table public.testimonials add column if not exists is_published boolean default true;

-- ----------------------------------------------------------------------------
-- 12. FAQs (Pertanyaan yang Sering Diajukan)
-- ----------------------------------------------------------------------------
create table if not exists public.faqs (
  id uuid primary key default gen_random_uuid(),
  question text not null,
  answer text not null,
  sort_order integer not null default 0,
  is_published boolean not null default true,
  created_at timestamptz not null default now()
);

alter table public.faqs add column if not exists question text;
alter table public.faqs add column if not exists answer text;
alter table public.faqs add column if not exists sort_order integer default 0;
alter table public.faqs add column if not exists is_published boolean default true;

-- ----------------------------------------------------------------------------
-- 13. Team Members (Tim Toko Emas Mekar)
-- ----------------------------------------------------------------------------
create table if not exists public.team_members (
  id uuid primary key default gen_random_uuid(),
  full_name text not null,
  role_title text not null,
  photo_url text,
  facebook_url text,
  instagram_url text,
  youtube_url text,
  sort_order integer not null default 0,
  is_active boolean not null default true,
  created_at timestamptz not null default now()
);

alter table public.team_members add column if not exists full_name text;
alter table public.team_members add column if not exists role_title text;
alter table public.team_members add column if not exists photo_url text;
alter table public.team_members add column if not exists facebook_url text;
alter table public.team_members add column if not exists instagram_url text;
alter table public.team_members add column if not exists youtube_url text;
alter table public.team_members add column if not exists sort_order integer default 0;
alter table public.team_members add column if not exists is_active boolean default true;

-- ----------------------------------------------------------------------------
-- 14. Brand Partners (Mitra Perusahaan)
-- ----------------------------------------------------------------------------
create table if not exists public.brand_partners (
  id uuid primary key default gen_random_uuid(),
  name text not null,
  logo_url text not null,
  website_url text,
  sort_order integer not null default 0,
  is_active boolean not null default true,
  created_at timestamptz not null default now()
);

alter table public.brand_partners add column if not exists name text;
alter table public.brand_partners add column if not exists logo_url text;
alter table public.brand_partners add column if not exists website_url text;
alter table public.brand_partners add column if not exists sort_order integer default 0;
alter table public.brand_partners add column if not exists is_active boolean default true;

-- ----------------------------------------------------------------------------
-- 15. Newsletter Subscribers
-- ----------------------------------------------------------------------------
create table if not exists public.newsletter_subscribers (
  id uuid primary key default gen_random_uuid(),
  email text unique not null,
  source text not null default 'Website Footer',
  status text not null default 'active' check (status in ('active', 'unsubscribed')),
  subscribed_at timestamptz not null default now()
);

alter table public.newsletter_subscribers add column if not exists email text;
alter table public.newsletter_subscribers add column if not exists source text default 'Website Footer';
alter table public.newsletter_subscribers add column if not exists status text default 'active';

-- ----------------------------------------------------------------------------
-- 16. Store Settings (Pengaturan Toko, Jam Buka & Kadar Emas/Perak)
-- ----------------------------------------------------------------------------
create table if not exists public.store_settings (
  id integer primary key default 1 check (id = 1),
  store_name text not null default 'Toko Emas Mekar',
  tagline text not null default 'Kilau Kepercayaan, Investasi Berharga!',
  phone_display text not null default '+62 81256653063',
  whatsapp_url text not null default 'https://wa.me/+6281256653063',
  instagram_handle text not null default '@tokoemasmekar',
  instagram_url text not null default 'https://www.instagram.com/tokoemasmekar',
  opening_hours_id text not null default 'Senin - Minggu : 00:00 - 23:59 WITA',
  opening_hours_en text not null default 'Every Day 00:00 AM - 12:00 PM',
  gold_karats text[] not null default array['8K', '10K', '16K', '18K', '22K', '24K'],
  silver_purity text not null default '92,5% (925)',
  hero_featured_title text not null default 'Cincin Permata',
  maps_location_label text not null default 'Toko Emas Mekar — Google Maps',
  updated_at timestamptz not null default now()
);

alter table public.store_settings add column if not exists store_name text default 'Toko Emas Mekar';
alter table public.store_settings add column if not exists tagline text default 'Kilau Kepercayaan, Investasi Berharga!';
alter table public.store_settings add column if not exists phone_display text default '+62 81256653063';
alter table public.store_settings add column if not exists whatsapp_url text default 'https://wa.me/+6281256653063';
alter table public.store_settings add column if not exists instagram_handle text default '@tokoemasmekar';
alter table public.store_settings add column if not exists instagram_url text default 'https://www.instagram.com/tokoemasmekar';
alter table public.store_settings add column if not exists opening_hours_id text default 'Senin - Minggu : 00:00 - 23:59 WITA';
alter table public.store_settings add column if not exists opening_hours_en text default 'Every Day 00:00 AM - 12:00 PM';
alter table public.store_settings add column if not exists gold_karats text[] default array['8K', '10K', '16K', '18K', '22K', '24K'];
alter table public.store_settings add column if not exists silver_purity text default '92,5% (925)';
alter table public.store_settings add column if not exists hero_featured_title text default 'Cincin Permata';
alter table public.store_settings add column if not exists maps_location_label text default 'Toko Emas Mekar — Google Maps';
alter table public.store_settings add column if not exists updated_at timestamptz default now();

drop trigger if exists trg_store_settings_updated_at on public.store_settings;
create trigger trg_store_settings_updated_at
  before update on public.store_settings
  for each row execute function public.set_updated_at();

-- ============================================================================
-- ROW LEVEL SECURITY (RLS) POLICIES (Idempotent: drop before create)
-- ============================================================================
alter table public.profiles enable row level security;
alter table public.admin_users enable row level security;
alter table public.categories enable row level security;
alter table public.products enable row level security;
alter table public.services enable row level security;
alter table public.orders enable row level security;
alter table public.order_items enable row level security;
alter table public.blog_posts enable row level security;
alter table public.testimonials enable row level security;
alter table public.faqs enable row level security;
alter table public.team_members enable row level security;
alter table public.brand_partners enable row level security;
alter table public.newsletter_subscribers enable row level security;
alter table public.store_settings enable row level security;

-- Public read access for published storefront content
drop policy if exists "Public read categories" on public.categories;
create policy "Public read categories" on public.categories for select using (true);

drop policy if exists "Public read active products" on public.products;
create policy "Public read active products" on public.products for select using (is_active = true);

drop policy if exists "Public read active services" on public.services;
create policy "Public read active services" on public.services for select using (is_active = true);

drop policy if exists "Public read published blogs" on public.blog_posts;
create policy "Public read published blogs" on public.blog_posts for select using (is_published = true);

drop policy if exists "Public read published testimonials" on public.testimonials;
create policy "Public read published testimonials" on public.testimonials for select using (is_published = true);

drop policy if exists "Public read published faqs" on public.faqs;
create policy "Public read published faqs" on public.faqs for select using (is_published = true);

drop policy if exists "Public read active team" on public.team_members;
create policy "Public read active team" on public.team_members for select using (is_active = true);

drop policy if exists "Public read active partners" on public.brand_partners;
create policy "Public read active partners" on public.brand_partners for select using (is_active = true);

drop policy if exists "Public read store settings" on public.store_settings;
create policy "Public read store settings" on public.store_settings for select using (true);

-- Public insert access for customer checkout & newsletter signup
drop policy if exists "Public insert orders" on public.orders;
create policy "Public insert orders" on public.orders for insert with check (true);

drop policy if exists "Public insert order items" on public.order_items;
create policy "Public insert order items" on public.order_items for insert with check (true);

drop policy if exists "Public insert newsletter" on public.newsletter_subscribers;
create policy "Public insert newsletter" on public.newsletter_subscribers for insert with check (true);

-- Admin full access across all tables
drop policy if exists "Admins manage profiles" on public.profiles;
create policy "Admins manage profiles" on public.profiles for all using (public.is_admin());

drop policy if exists "Admins manage admin_users" on public.admin_users;
create policy "Admins manage admin_users" on public.admin_users for all using (public.is_admin());

drop policy if exists "Admins manage categories" on public.categories;
create policy "Admins manage categories" on public.categories for all using (public.is_admin());

drop policy if exists "Admins manage products" on public.products;
create policy "Admins manage products" on public.products for all using (public.is_admin());

drop policy if exists "Admins manage services" on public.services;
create policy "Admins manage services" on public.services for all using (public.is_admin());

drop policy if exists "Admins manage orders" on public.orders;
create policy "Admins manage orders" on public.orders for all using (public.is_admin());

drop policy if exists "Admins manage order items" on public.order_items;
create policy "Admins manage order items" on public.order_items for all using (public.is_admin());

drop policy if exists "Admins manage blogs" on public.blog_posts;
create policy "Admins manage blogs" on public.blog_posts for all using (public.is_admin());

drop policy if exists "Admins manage testimonials" on public.testimonials;
create policy "Admins manage testimonials" on public.testimonials for all using (public.is_admin());

drop policy if exists "Admins manage faqs" on public.faqs;
create policy "Admins manage faqs" on public.faqs for all using (public.is_admin());

drop policy if exists "Admins manage team" on public.team_members;
create policy "Admins manage team" on public.team_members for all using (public.is_admin());

drop policy if exists "Admins manage partners" on public.brand_partners;
create policy "Admins manage partners" on public.brand_partners for all using (public.is_admin());

drop policy if exists "Admins manage newsletter" on public.newsletter_subscribers;
create policy "Admins manage newsletter" on public.newsletter_subscribers for all using (public.is_admin());

drop policy if exists "Admins manage settings" on public.store_settings;
create policy "Admins manage settings" on public.store_settings for all using (public.is_admin());

-- ============================================================================
-- SEED DATA (Sesuai Konten Resmi Toko Emas Mekar, Aman Di-run Berulang Kali)
-- ============================================================================
insert into public.store_settings (id) values (1) on conflict (id) do nothing;

-- 1. Akun Admin Default (Email: admin@tokomekaremas.com | Password: admin123)
insert into public.admin_users (email, password_hash, full_name, role, is_active)
values (
  'admin@tokomekaremas.com',
  crypt('admin123', gen_salt('bf')),
  'Administrator Toko Mekar',
  'admin',
  true
)
on conflict (email) do update
set full_name = excluded.full_name,
    is_active = excluded.is_active,
    updated_at = now();

-- 2. Kategori Perhiasan
insert into public.categories (slug, name, filter_class, icon_url, sort_order) values
  ('cincin', 'Cincin', 'breakfast', 'assets/images/menu-2.png', 1),
  ('gelang', 'Gelang', 'lunch', 'assets/images/menu-3.png', 2),
  ('anting', 'Anting', 'dinner', 'assets/images/menu-4.png', 3)
on conflict (slug) do update
set name = excluded.name,
    filter_class = excluded.filter_class,
    icon_url = excluded.icon_url,
    sort_order = excluded.sort_order;

-- 3. Katalog Produk Perhiasan
insert into public.products (sku, name, slug, category_id, weight_grams, karat, material, stock_qty, price_idr, rating, image_url, is_featured)
values
  ('MK-CN-001', 'Cincin Couple', 'cincin-couple', (select id from public.categories where slug = 'cincin'), 15.00, '16k', 'Perak', 2, 300000, 5.0, 'assets/images/dish/publish1.jpg', true),
  ('MK-CN-002', 'Cincin Model Audi', 'cincin-model-audi', (select id from public.categories where slug = 'cincin'), 3.00, '16k', 'Gold', 1, 300000, 4.3, 'assets/images/dish/publish2.jpg', false),
  ('MK-GL-001', 'Gelang Kendi', 'gelang-kendi', (select id from public.categories where slug = 'gelang'), 3.00, '16k', 'Gold', 1, 300000, 4.0, 'assets/images/dish/publish3.jpg', false),
  ('MK-GL-002', 'Gelang SI.SE.SA Rolex', 'gelang-sisesa-rolex', (select id from public.categories where slug = 'gelang'), 15.00, '18k', 'Gold', 1, 300000, 4.5, 'assets/images/dish/publish4.jpg', true),
  ('MK-AT-001', 'Anting Bunga Mekar', 'anting-bunga-mekar', (select id from public.categories where slug = 'anting'), 5.00, '24k', 'Gold', 1, 300000, 5.0, 'assets/images/dish/publish5.jpg', true),
  ('MK-AT-002', 'Anting Klep Wavy', 'anting-klep-wavy', (select id from public.categories where slug = 'anting'), 5.00, '22k', 'Gold', 1, 300000, 5.0, 'assets/images/dish/publish6.jpg', false)
on conflict (sku) do update
set name = excluded.name,
    weight_grams = excluded.weight_grams,
    karat = excluded.karat,
    material = excluded.material,
    price_idr = excluded.price_idr,
    rating = excluded.rating,
    image_url = excluded.image_url,
    is_featured = excluded.is_featured,
    updated_at = now();

-- 4. Layanan Jasa
insert into public.services (slug, title, summary, description, base_price_idr, estimated_duration, image_url)
values
  ('jasa-custom', 'Jasa Custom', 'Perancangan perhiasan eksklusif sesuai desain, ukuran, dan kadar pilihan.', 'Toko Emas Mekar menghadirkan layanan Jasa Custom untuk perhiasan dengan sentuhan pribadi, mulai dari pemilihan bentuk, penentuan ukuran, kadar emas 8K/10K/18K/24K atau perak 925, hingga penambahan batu permata.', 350000, '3 - 7 Hari Kerja', 'assets/images/Jasa/custom.jpg'),
  ('jasa-cuci', 'Jasa Cuci', 'Pembersihan, pemolesan, servis, dan chrome emas serta perak.', 'Layanan Jasa Cuci Perhiasan menggunakan teknik khusus dan peralatan modern untuk mengembalikan kilau emas, berlian, perak, dan batu permata termasuk opsi pemolesan dan chrome.', 50000, '1 - 2 Jam', 'assets/images/Jasa/cuci.jpg')
on conflict (slug) do update
set title = excluded.title,
    summary = excluded.summary,
    description = excluded.description,
    base_price_idr = excluded.base_price_idr,
    estimated_duration = excluded.estimated_duration,
    image_url = excluded.image_url,
    updated_at = now();

-- 5. Artikel & Publikasi Blog
insert into public.blog_posts (slug, title, excerpt, image_url, published_date)
values
  ('cincin-couple', 'Cincin Couple', 'Cincin Couple, sepasang cincin eksklusif dengan desain unik, hanya tersedia dalam jumlah terbatas, simbol cinta dan komitmen yang istimewa untuk pasangan.', 'assets/images/blog/publish1.jpg', '2024-10-27'),
  ('gelang-sisesa-rolex', 'Gelang SI.SE.SA Rolex', 'Gelang SI.SE.SA Rolex adalah aksesori mewah yang menggabungkan desain elegan dan kualitas tinggi, cocok untuk mereka yang mengutamakan kemewahan dan gaya.', 'assets/images/blog/publish2.jpg', '2024-06-25'),
  ('cincin-model-audi', 'Cincin Model Audi', 'Cincin Model Audi adalah cincin dengan desain unik terinspirasi dari keanggunan dan gaya khas Audi. Memadukan kesan modern dan elegan.', 'assets/images/blog/publish3.jpg', '2024-06-25')
on conflict (slug) do update
set title = excluded.title,
    excerpt = excluded.excerpt,
    image_url = excluded.image_url,
    published_date = excluded.published_date,
    updated_at = now();

-- 6. Testimoni (Idempotent via where not exists)
insert into public.testimonials (customer_name, quote, rating_percent)
select 'Rina Sulastri', 'Pengalaman berbelanja di Emas Mekar sangat menyenangkan! Pelayanan yang ramah dan informatif.', 85
where not exists (select 1 from public.testimonials where customer_name = 'Rina Sulastri');

insert into public.testimonials (customer_name, quote, rating_percent)
select 'Andi Pratama', 'Toko Emas Mekar selalu memberikan yang terbaik. Harga yang kompetitif dan desain yang elegan.', 80
where not exists (select 1 from public.testimonials where customer_name = 'Andi Pratama');

insert into public.testimonials (customer_name, quote, rating_percent)
select 'Mira Trisna', 'Emas Mekar adalah tempat terbaik untuk membeli perhiasan emas. Saya membeli kalung dan gelang di sini.', 89
where not exists (select 1 from public.testimonials where customer_name = 'Mira Trisna');

insert into public.testimonials (customer_name, quote, rating_percent)
select 'Budiono Siregar', 'Saya sudah beberapa kali membeli perhiasan di Emas Mekar, dan selalu puas.', 100
where not exists (select 1 from public.testimonials where customer_name = 'Budiono Siregar');

-- 7. FAQs (Idempotent via where not exists)
insert into public.faqs (question, answer, sort_order)
select 'Apakah bisa beli eceran atau harus grosir?', 'Anda bisa membeli eceran atau grosiran di toko kami.', 1
where not exists (select 1 from public.faqs where question = 'Apakah bisa beli eceran atau harus grosir?');

insert into public.faqs (question, answer, sort_order)
select 'Apakah disini bisa custom model sendiri?', 'Bisa, kami membuka layanan custom yang sesuai dengan model yang diinginkan.', 2
where not exists (select 1 from public.faqs where question = 'Apakah disini bisa custom model sendiri?');

insert into public.faqs (question, answer, sort_order)
select 'Apakah toko ini terpercaya?', 'Sangat terpercaya karena tenaga kami telah teruji dengan pengalaman belasan tahun di bidangnya.', 3
where not exists (select 1 from public.faqs where question = 'Apakah toko ini terpercaya?');

insert into public.faqs (question, answer, sort_order)
select 'Apakah tersedia disemua platform?', 'Kami memiliki 2 platform resmi melalui Instagram dan WhatsApp.', 4
where not exists (select 1 from public.faqs where question = 'Apakah tersedia disemua platform?');

insert into public.faqs (question, answer, sort_order)
select 'Apakah ada jasa servis dan lain-lain atau hanya custom saja?', 'Kami melayani jasa servis, chrome emas, perak, serta jasa cuci perhiasan.', 5
where not exists (select 1 from public.faqs where question = 'Apakah ada jasa servis dan lain-lain atau hanya custom saja?');

insert into public.faqs (question, answer, sort_order)
select 'Berapa kadar yang digunakan untuk emas dan perak?', 'Kadar emas yang kami gunakan adalah 8K, 10K, 16K, 18K, hingga 24K, sedangkan perak menggunakan kadar 92,5% (925).', 6
where not exists (select 1 from public.faqs where question = 'Berapa kadar yang digunakan untuk emas dan perak?');

-- 8. Tim Toko Emas Mekar (Idempotent via where not exists)
insert into public.team_members (full_name, role_title, photo_url, facebook_url, instagram_url, youtube_url, sort_order)
select 'Marita Araouf Prasetyo', 'CO - Founder', 'assets/images/Tim/prasetyo.jpg', '#', '#', '#', 1
where not exists (select 1 from public.team_members where full_name = 'Marita Araouf Prasetyo');

insert into public.team_members (full_name, role_title, photo_url, facebook_url, instagram_url, youtube_url, sort_order)
select 'Mahrus Mahbubi', 'UI/UX', 'assets/images/Tim/oby.jpg', '#', '#', '#', 2
where not exists (select 1 from public.team_members where full_name = 'Mahrus Mahbubi');

insert into public.team_members (full_name, role_title, photo_url, facebook_url, instagram_url, youtube_url, sort_order)
select 'Khairy Zhafran H. Kastella', 'Frontend', 'assets/images/Tim/night.png', 'https://www.facebook.com/khairy.zhafran.315', 'https://www.instagram.com/catfun0202', 'https://www.youtube.com/@khairyzhafran7018', 3
where not exists (select 1 from public.team_members where full_name = 'Khairy Zhafran H. Kastella');

insert into public.team_members (full_name, role_title, photo_url, facebook_url, instagram_url, youtube_url, sort_order)
select 'Deysen', 'Backend', 'assets/images/Tim/deysen.jpeg', '#', '#', '#', 4
where not exists (select 1 from public.team_members where full_name = 'Deysen');

insert into public.team_members (full_name, role_title, photo_url, facebook_url, instagram_url, youtube_url, sort_order)
select 'M. Asfar Aslam', 'Quality Assurance', 'assets/images/Tim/asfar.jpeg', '#', '#', '#', 5
where not exists (select 1 from public.team_members where full_name = 'M. Asfar Aslam');

insert into public.team_members (full_name, role_title, photo_url, facebook_url, instagram_url, youtube_url, sort_order)
select 'M. Ahdan Fauzan', 'Report', 'assets/images/Tim/ahdan.jpeg', '#', '#', '#', 6
where not exists (select 1 from public.team_members where full_name = 'M. Ahdan Fauzan');

-- 9. Mitra Perusahaan (Brand Partners) (Idempotent via where not exists)
insert into public.brand_partners (name, logo_url, sort_order)
select 'Partner B1', 'assets/images/brands/b1.png', 1
where not exists (select 1 from public.brand_partners where name = 'Partner B1');

insert into public.brand_partners (name, logo_url, sort_order)
select 'Partner B2', 'assets/images/brands/b2.png', 2
where not exists (select 1 from public.brand_partners where name = 'Partner B2');

insert into public.brand_partners (name, logo_url, sort_order)
select 'Partner A2', 'assets/images/brands/a2.png', 3
where not exists (select 1 from public.brand_partners where name = 'Partner A2');

insert into public.brand_partners (name, logo_url, sort_order)
select 'Partner A3', 'assets/images/brands/a3.png', 4
where not exists (select 1 from public.brand_partners where name = 'Partner A3');

insert into public.brand_partners (name, logo_url, sort_order)
select 'Partner A4', 'assets/images/brands/a4.png', 5
where not exists (select 1 from public.brand_partners where name = 'Partner A4');

-- 10. Contoh Data Checkout Awal (orders + order_items)
insert into public.orders (
  order_code, customer_name, customer_phone, customer_email, order_type,
  shipping_method, shipping_address, payment_method, payment_status,
  subtotal_idr, shipping_fee_idr, total_idr, status, notes
) values (
  'ORD-24101', 'Rina Sulastri', '+62 812-3401-8890', 'rina.sulastri@example.com',
  'Pembelian Katalog', 'Ambil di Toko', null, 'Bayar di Toko', 'paid',
  300000, 0, 300000, 'completed', 'Bungkus kotak beludru merah'
) on conflict (order_code) do update
set status = excluded.status,
    payment_status = excluded.payment_status,
    updated_at = now();

insert into public.order_items (
  order_id, product_id, item_name, weight_grams, karat, material, image_url, quantity, unit_price_idr
)
select
  o.id, p.id, p.name, p.weight_grams, p.karat, p.material, p.image_url, 1, p.price_idr
from public.orders o
join public.products p on p.sku = 'MK-CN-001'
where o.order_code = 'ORD-24101'
  and not exists (select 1 from public.order_items oi where oi.order_id = o.id);

-- ============================================================================
-- Selesai! Schema Supabase Toko Emas Mekar siap digunakan 100%.
-- ============================================================================
