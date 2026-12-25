-- NOUS1 Multi Publisher v1
-- Jalankan SEKALI setelah supabase-setup.sql.
-- Kredensial mitra hanya dapat dibaca oleh Edge Function dengan service-role key.
create table if not exists public.publisher_partners (
  id uuid primary key default gen_random_uuid(),
  name text not null,
  site_url text not null,
  cms text not null default 'wordpress',
  wp_username text not null,
  wp_app_password text not null,
  active boolean not null default true,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);
alter table public.publisher_partners enable row level security;
revoke all on public.publisher_partners from public, anon, authenticated;\ngrant all on public.publisher_partners to service_role;
-- Tidak ada policy untuk browser: seluruh akses melalui Edge Function.

create table if not exists public.publisher_deliveries (
  id uuid primary key default gen_random_uuid(),
  article_id text not null references public.news(id) on delete cascade,
  partner_id uuid not null references public.publisher_partners(id) on delete cascade,
  external_post_id text,
  external_url text,
  status text not null default 'pending' check (status in ('pending','success','failed')),
  message text not null default '',
  updated_at timestamptz not null default now(),
  created_at timestamptz not null default now(),
  unique(article_id, partner_id)
);
alter table public.publisher_deliveries enable row level security;
revoke all on public.publisher_deliveries from public, anon, authenticated;\ngrant all on public.publisher_deliveries to service_role;
