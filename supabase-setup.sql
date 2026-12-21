-- NOUS1 Publisher: database and media storage setup
-- Run this entire script in Supabase Dashboard > SQL Editor.
-- IMPORTANT: Disable public sign-ups in Authentication settings and create admin users manually.

create extension if not exists pgcrypto;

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

alter table public.news enable row level security;

grant select on public.news to anon, authenticated;
grant insert, update, delete on public.news to authenticated;

drop policy if exists "Public can read published news" on public.news;
create policy "Public can read published news"
on public.news for select
to anon, authenticated
using (status = 'Terbit');

drop policy if exists "Signed-in editors manage news" on public.news;
create policy "Signed-in editors manage news"
on public.news for all
to authenticated
using (true)
with check (true);

insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values ('news-media', 'news-media', true, 8388608, array['image/jpeg','image/png','image/webp'])
on conflict (id) do update set public = true, file_size_limit = 8388608,
  allowed_mime_types = array['image/jpeg','image/png','image/webp'];

drop policy if exists "Public can view news media" on storage.objects;
create policy "Public can view news media"
on storage.objects for select
to anon, authenticated
using (bucket_id = 'news-media');

drop policy if exists "Signed-in editors upload news media" on storage.objects;
create policy "Signed-in editors upload news media"
on storage.objects for insert
to authenticated
with check (bucket_id = 'news-media');

drop policy if exists "Signed-in editors update news media" on storage.objects;
create policy "Signed-in editors update news media"
on storage.objects for update
to authenticated
using (bucket_id = 'news-media')
with check (bucket_id = 'news-media');

drop policy if exists "Signed-in editors delete news media" on storage.objects;
create policy "Signed-in editors delete news media"
on storage.objects for delete
to authenticated
using (bucket_id = 'news-media');
