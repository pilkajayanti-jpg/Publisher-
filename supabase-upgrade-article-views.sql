-- NOUS1 Publisher: penghitung kunjungan artikel yang aman
-- Jalankan SEKALI di Supabase SQL Editor setelah setup utama.
alter table public.news
  add column if not exists view_count bigint not null default 0,
  add column if not exists show_views boolean not null default true;

create index if not exists news_published_at_idx
  on public.news (published_at desc) where status = 'Terbit';

create or replace function public.increment_news_view(p_article_id text)
returns bigint
language plpgsql
security definer
set search_path = ''
as $$
declare new_count bigint;
begin
  update public.news
     set view_count = coalesce(view_count, 0) + 1
   where id = p_article_id
     and status = 'Terbit'
  returning view_count into new_count;

  return coalesce(new_count, 0);
end;
$$;

revoke all on function public.increment_news_view(text) from public;
grant execute on function public.increment_news_view(text) to anon, authenticated;
