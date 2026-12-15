-- 老年医学オンライン問題集：全体の正答率の集計用
-- Supabase の SQL Editor に貼り付けて1回実行します。
-- 保存するのは「問題ID・選んだ選択肢・日時」だけで、個人を特定する情報は持ちません。

create table if not exists public.responses (
  id          bigint generated always as identity primary key,
  question_id text        not null check (question_id ~ '^[A-Z]{2,4}-[0-9]{2,3}$'),
  choice      smallint    not null check (choice between 0 and 4),
  created_at  timestamptz not null default now()
);
create index if not exists responses_question_idx on public.responses (question_id);

-- 外部（サイト）からは「追加」だけを許可し、個々の行の読み出し・変更・削除は許可しない
alter table public.responses enable row level security;
revoke all on public.responses from anon, authenticated;
grant insert on public.responses to anon;
drop policy if exists "anon insert only" on public.responses;
create policy "anon insert only" on public.responses for insert to anon with check (true);

-- 集計結果（選択肢ごとの件数）だけを返す関数
create or replace function public.question_stats(qid text)
returns table (choice smallint, n bigint)
language sql stable security definer set search_path = ''
as $$
  select r.choice, count(*) from public.responses r
  where r.question_id = qid group by r.choice order by r.choice
$$;
revoke all on function public.question_stats(text) from public;
grant execute on function public.question_stats(text) to anon;
