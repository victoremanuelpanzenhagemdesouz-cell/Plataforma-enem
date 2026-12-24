-- Execute no SQL Editor do Supabase. O usuário é criado pelo Supabase Auth;
-- estas tabelas guardam somente os dados adicionais do estudante.
create extension if not exists pgcrypto;

create table if not exists public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  display_name text not null default '',
  daily_goal integer not null default 10 check (daily_goal between 1 and 100),
  theme text not null default 'light' check (theme in ('light','dark','auto')),
  recommendations boolean not null default true,
  tutorial_done boolean not null default false,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create or replace function public.create_profile_for_user()
returns trigger language plpgsql security definer set search_path = '' as $$
begin
  insert into public.profiles(id, display_name)
  values (new.id, coalesce(new.raw_user_meta_data->>'display_name',''))
  on conflict (id) do nothing;
  return new;
end;
$$;
drop trigger if exists on_auth_user_created_profile on auth.users;
create trigger on_auth_user_created_profile after insert on auth.users
for each row execute procedure public.create_profile_for_user();

create table if not exists public.questions (
  id uuid primary key default gen_random_uuid(),
  source text not null default 'INEP',
  source_id text,
  year smallint not null check (year between 1998 and 2100),
  application_day smallint check (application_day between 1 and 2),
  booklet_color text,
  area text not null,
  subject text,
  content text,
  competency text,
  skill text,
  statement text not null,
  options jsonb not null check (jsonb_typeof(options) = 'array'),
  correct_option smallint check (correct_option between 0 and 4),
  explanation text,
  assets jsonb not null default '[]'::jsonb,
  verified boolean not null default false,
  created_at timestamptz not null default now(),
  unique(source, source_id)
);
create index if not exists questions_filters_idx on public.questions(year, area, subject, content);

create table if not exists public.study_lists (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  title text not null default 'Minha lista',
  mode text not null default 'free' check (mode in ('free','recommended','mixed')),
  filters jsonb not null default '{}'::jsonb,
  correction_mode text not null default 'immediate' check (correction_mode in ('immediate','end')),
  created_at timestamptz not null default now()
);

create table if not exists public.study_sessions (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  list_id uuid references public.study_lists(id) on delete set null,
  kind text not null default 'practice' check (kind in ('practice','mock')),
  started_at timestamptz not null default now(),
  finished_at timestamptz,
  duration_seconds integer check (duration_seconds is null or duration_seconds >= 0)
);
create table if not exists public.attempts (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  question_id uuid references public.questions(id) on delete set null,
  session_id uuid references public.study_sessions(id) on delete set null,
  subject text,
  content text,
  selected_option smallint check (selected_option between 0 and 4),
  is_correct boolean not null,
  elapsed_seconds integer check (elapsed_seconds is null or elapsed_seconds >= 0),
  answered_at timestamptz not null default now()
);
create index if not exists attempts_user_date_idx on public.attempts(user_id, answered_at desc);

create table if not exists public.flashcards (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  subject text,
  content text,
  front text not null,
  back text not null,
  next_review_at timestamptz,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);
create table if not exists public.flashcard_reviews (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  flashcard_id uuid not null references public.flashcards(id) on delete cascade,
  rating text not null check (rating in ('easy','difficult','unlearned')),
  reviewed_at timestamptz not null default now()
);

create table if not exists public.user_difficulties (
  user_id uuid not null references auth.users(id) on delete cascade,
  subject text not null,
  content text not null,
  user_marked boolean not null default false,
  updated_at timestamptz not null default now(),
  primary key(user_id, subject, content)
);

alter table public.profiles enable row level security;
alter table public.questions enable row level security;
alter table public.study_lists enable row level security;
alter table public.study_sessions enable row level security;
alter table public.attempts enable row level security;
alter table public.flashcards enable row level security;
alter table public.flashcard_reviews enable row level security;
alter table public.user_difficulties enable row level security;

drop policy if exists "profile owner access" on public.profiles;
create policy "profile owner access" on public.profiles for all to authenticated
using ((select auth.uid()) = id) with check ((select auth.uid()) = id);
drop policy if exists "verified questions readable" on public.questions;
create policy "verified questions readable" on public.questions for select to authenticated using (verified);
drop policy if exists "study lists owner access" on public.study_lists;
create policy "study lists owner access" on public.study_lists for all to authenticated
using ((select auth.uid()) = user_id) with check ((select auth.uid()) = user_id);
drop policy if exists "sessions owner access" on public.study_sessions;
create policy "sessions owner access" on public.study_sessions for all to authenticated
using ((select auth.uid()) = user_id) with check ((select auth.uid()) = user_id);
drop policy if exists "attempts owner access" on public.attempts;
create policy "attempts owner access" on public.attempts for all to authenticated
using ((select auth.uid()) = user_id) with check ((select auth.uid()) = user_id);
drop policy if exists "flashcards owner access" on public.flashcards;
create policy "flashcards owner access" on public.flashcards for all to authenticated
using ((select auth.uid()) = user_id) with check ((select auth.uid()) = user_id);
drop policy if exists "reviews owner access" on public.flashcard_reviews;
create policy "reviews owner access" on public.flashcard_reviews for all to authenticated
using ((select auth.uid()) = user_id) with check ((select auth.uid()) = user_id);
drop policy if exists "difficulties owner access" on public.user_difficulties;
create policy "difficulties owner access" on public.user_difficulties for all to authenticated
using ((select auth.uid()) = user_id) with check ((select auth.uid()) = user_id);
