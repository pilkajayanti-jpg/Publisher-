-- NOUS1 Publisher: penyesuaian viewer yang diaudit dan hanya oleh Admin Utama
alter table public.news
  add column if not exists view_adjustment bigint not null default 0;

create table if not exists public.article_view_audit (
  id bigint generated always as identity primary key,
  article_id text not null references public.news(id) on delete cascade,
  actor_id uuid not null,
  old_adjustment bigint not null,
  new_adjustment bigint not null,
  old_total bigint not null,
  new_total bigint not null,
  reason text not null check (char_length(trim(reason)) >= 10),
  created_at timestamptz not null default now()
);
alter table public.article_view_audit enable row level security;
revoke all on public.article_view_audit from anon, authenticated;
grant select on public.article_view_audit to authenticated;
drop policy if exists "Admins read viewer audit" on public.article_view_audit;
create policy "Admins read viewer audit" on public.article_view_audit
for select to authenticated using ((select public.is_nous1_admin()));

create or replace function public.set_article_view_adjustment(
  p_article_id text,
  p_new_adjustment bigint,
  p_reason text
) returns bigint
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_news public.news%rowtype;
  v_total bigint;
begin
  if auth.uid() is null or not public.is_nous1_admin() then
    raise exception 'Hanya Admin Utama yang boleh mengubah statistik viewer.';
  end if;
  if p_new_adjustment < 0 then
    raise exception 'Penyesuaian tidak boleh membuat angka viewer negatif.';
  end if;
  if p_reason is null or char_length(trim(p_reason)) < 10 then
    raise exception 'Alasan wajib diisi minimal 10 karakter.';
  end if;
  select * into v_news from public.news where id=p_article_id for update;
  if not found then raise exception 'Artikel tidak ditemukan.'; end if;
  v_total := coalesce(v_news.view_count,0)+p_new_adjustment;
  insert into public.article_view_audit(article_id,actor_id,old_adjustment,new_adjustment,old_total,new_total,reason)
  values(p_article_id,auth.uid(),coalesce(v_news.view_adjustment,0),p_new_adjustment,
    coalesce(v_news.view_count,0)+coalesce(v_news.view_adjustment,0),v_total,trim(p_reason));
  update public.news set view_adjustment=p_new_adjustment where id=p_article_id;
  return v_total;
end;
$$;
revoke all on function public.set_article_view_adjustment(text,bigint,text) from public;
grant execute on function public.set_article_view_adjustment(text,bigint,text) to authenticated;
