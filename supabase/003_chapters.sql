-- Version 3: chapters per course + linking them to the exam planner.
-- Run once in Supabase: SQL Editor > New query > paste > Run.

create table if not exists chapters (
  id          uuid primary key default gen_random_uuid(),
  user_id     uuid not null default auth.uid() references auth.users on delete cascade,
  course      text not null,
  title       text not null,
  sort        int  not null default 0,
  stage       smallint not null default 0 check (stage between 0 and 3),  -- 0 not started, 1 summarized, 2 studied, 3 revised
  created_at  timestamptz not null default now()
);
create index if not exists chapters_course_idx on chapters (course, sort);

alter table chapters enable row level security;
drop policy if exists "own chapters" on chapters;
create policy "own chapters" on chapters for all to authenticated using (user_id = auth.uid()) with check (user_id = auth.uid());
grant select, insert, update, delete on chapters to authenticated;
grant all on chapters to service_role;

-- Study blocks can now point at chapters and say what you'll do with them (1 summarize, 2 study, 3 revise)
alter table study_plan add column if not exists chapter_ids uuid[] not null default '{}';
alter table study_plan add column if not exists stage smallint check (stage between 1 and 3);
