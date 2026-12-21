-- NOUS1 Publisher — Supabase database and media storage
-- Run once in Supabase Dashboard > SQL Editor.
-- After creating the administrator in Authentication > Users, copy that user's UUID
-- and run: insert into public.admin_users (user_id) values ('UUID-DARI-SUPABASE');
-- Never put a Supabase secret/service-role key in browser code.

create extension if not exists pgcrypto;

create table if not exists public.admin_users (
  user_id uuid primary key references auth.users(id) on delete cascade,
  created_at timestamptz not null default now()
);

-- SECURITY DEFINER avoids recursive RLS checks when other policies check admin membership.
create or replace function public.is_nous1_admin()
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select exists (
    select 1 from public.admin_users
    where user_id = (select auth.uid())
  );
$$;

revoke all on function public.is_nous1_admin() from public;
grant execute on function public.is_nous1_admin() to authenticated;

alter table public.admin_users enable row level security;
grant select on public.admin_users to authenticated;
drop policy if exists "Admins can read admin list" on public.admin_users;
drop policy if exists "Users can read own admin membership" on public.admin_users;
create policy "Users can read own admin membership"
on public.admin_users for select to authenticated
using (user_id = (select auth.uid()));

create table if not exists public.news (
  id text primary key,
  title text not null,
  category text,
  region text,
  author text,
  editor text,
  tags text,
  body text,
  status text not null default 'Draft'
    check (status in ('Draft','Menunggu verifikasi','Terbit','Arsip')),
  image_url text,
  supporting_images text[] not null default '{}',
  created_at timestamptz not null default now(),
  published_at timestamptz
);

create table if not exists public.media_profile (
  id integer primary key default 1 check (id = 1),
  about text not null default '',
  pedoman text not null default '',
  address text not null default '',
  email text not null default '',
  phone text not null default '',
  updated_at timestamptz not null default now()
);

create table if not exists public.editorial_team (
  id text primary key,
  name text not null,
  position text not null default '',
  visible text not null default 'Tampilkan'
    check (visible in ('Tampilkan','Sembunyikan')),
  display_order integer not null default 0,
  updated_at timestamptz not null default now()
);

alter table public.news enable row level security;
alter table public.media_profile enable row level security;
alter table public.editorial_team enable row level security;

grant select on public.news, public.media_profile, public.editorial_team to anon, authenticated;
grant insert, update, delete on public.news, public.media_profile, public.editorial_team to authenticated;

drop policy if exists "Public can read published news" on public.news;
create policy "Public can read published news"
on public.news for select to anon, authenticated
using (status = 'Terbit');

drop policy if exists "Signed-in editors manage news" on public.news;
drop policy if exists "Only listed admins manage news" on public.news;
create policy "Only listed admins manage news"
on public.news for all to authenticated
using ((select public.is_nous1_admin()))
with check ((select public.is_nous1_admin()));

drop policy if exists "Public can read media profile" on public.media_profile;
create policy "Public can read media profile"
on public.media_profile for select to anon, authenticated
using (true);

drop policy if exists "Only admins manage media profile" on public.media_profile;
create policy "Only admins manage media profile"
on public.media_profile for all to authenticated
using ((select public.is_nous1_admin()))
with check ((select public.is_nous1_admin()));

drop policy if exists "Public can read editorial team" on public.editorial_team;
create policy "Public can read editorial team"
on public.editorial_team for select to anon, authenticated
using (true);

drop policy if exists "Only admins manage editorial team" on public.editorial_team;
create policy "Only admins manage editorial team"
on public.editorial_team for all to authenticated
using ((select public.is_nous1_admin()))
with check ((select public.is_nous1_admin()));

insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values ('news-media', 'news-media', true, 8388608,
        array['image/jpeg','image/png','image/webp'])
on conflict (id) do update
set public = true,
    file_size_limit = 8388608,
    allowed_mime_types = array['image/jpeg','image/png','image/webp'];

drop policy if exists "Public can view news media" on storage.objects;
create policy "Public can view news media"
on storage.objects for select to anon, authenticated
using (bucket_id = 'news-media');

drop policy if exists "Signed-in editors upload news media" on storage.objects;
drop policy if exists "Only admins upload news media" on storage.objects;
create policy "Only admins upload news media"
on storage.objects for insert to authenticated
with check (
  bucket_id = 'news-media'
  and (select public.is_nous1_admin())
);

drop policy if exists "Signed-in editors update news media" on storage.objects;
drop policy if exists "Only admins update news media" on storage.objects;
create policy "Only admins update news media"
on storage.objects for update to authenticated
using (bucket_id = 'news-media' and (select public.is_nous1_admin()))
with check (bucket_id = 'news-media' and (select public.is_nous1_admin()));

drop policy if exists "Signed-in editors delete news media" on storage.objects;
drop policy if exists "Only admins delete news media" on storage.objects;
create policy "Only admins delete news media"
on storage.objects for delete to authenticated
using (bucket_id = 'news-media' and (select public.is_nous1_admin()));
