-- NOUS1 Publisher: pengaturan situs dan manajemen iklan
-- Jalankan SEKALI di Supabase > SQL Editor setelah setup utama selesai.
alter table public.media_profile add column if not exists logo_url text not null default '';
alter table public.media_profile add column if not exists site_name text not null default 'NOUS1';
alter table public.media_profile add column if not exists tagline text not null default 'BERPIKIR TAJAM, MENGUNGKAP KEBENARAN.';
alter table public.media_profile add column if not exists primary_color text not null default '#101d2d';
alter table public.media_profile add column if not exists accent_color text not null default '#d6a94f';
alter table public.media_profile add column if not exists footer_text text not null default '';
alter table public.media_profile add column if not exists updated_at timestamptz not null default now();

create table if not exists public.ads (
  id text primary key,
  title text not null,
  position text not null check (position in ('Beranda atas','Beranda tengah','Sidebar','Dalam artikel','Bawah artikel','Footer')),
  image_url text not null,
  target_url text not null,
  alt_text text not null default '',
  is_active boolean not null default true,
  starts_at timestamptz,
  ends_at timestamptz,
  display_order integer not null default 0,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);
alter table public.ads enable row level security;
grant select on public.ads to anon, authenticated;
grant insert, update, delete on public.ads to authenticated;
drop policy if exists "Public can read active ads" on public.ads;
create policy "Public can read active ads" on public.ads
for select to anon, authenticated
using (
  is_active = true
  and (starts_at is null or starts_at <= now())
  and (ends_at is null or ends_at >= now())
);
drop policy if exists "Only admins manage ads" on public.ads;
create policy "Only admins manage ads" on public.ads
for all to authenticated
using ((select public.is_nous1_admin()))
with check ((select public.is_nous1_admin()));
