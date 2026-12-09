-- 건강 수첩 기록: 사용자별로 월(YYYY-MM) 문서와 profile 문서를 JSON으로 저장
-- (수파베이스 프로젝트에 이미 적용됨. 새 프로젝트를 만들 때 SQL Editor에서 실행하세요.)
create table public.health_docs (
  user_id uuid not null default auth.uid() references auth.users (id) on delete cascade,
  doc_key text not null check (doc_key = 'profile' or doc_key ~ '^\d{4}-\d{2}$'),
  data jsonb not null default '{}'::jsonb,
  updated_at timestamptz not null default now(),
  primary key (user_id, doc_key)
);

comment on table public.health_docs is '나의 건강 수첩: 사용자별 월 기록(YYYY-MM)과 프로필 문서';

alter table public.health_docs enable row level security;

create policy "본인 기록 조회" on public.health_docs
  for select to authenticated using ((select auth.uid()) = user_id);
create policy "본인 기록 추가" on public.health_docs
  for insert to authenticated with check ((select auth.uid()) = user_id);
create policy "본인 기록 수정" on public.health_docs
  for update to authenticated using ((select auth.uid()) = user_id) with check ((select auth.uid()) = user_id);
create policy "본인 기록 삭제" on public.health_docs
  for delete to authenticated using ((select auth.uid()) = user_id);

create or replace function public.health_docs_touch() returns trigger
language plpgsql set search_path = '' as $$
begin
  new.updated_at := now();
  return new;
end $$;

create trigger health_docs_touch before update on public.health_docs
  for each row execute function public.health_docs_touch();

revoke all on public.health_docs from anon;
grant select, insert, update, delete on public.health_docs to authenticated;
