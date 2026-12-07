create extension if not exists pgcrypto;
create table if not exists public.profiles(id uuid primary key references auth.users(id) on delete cascade,full_name text not null default '',role text not null default 'learner' check(role in ('learner','instructor','admin')),created_at timestamptz not null default now());
create table if not exists public.courses(id text primary key,title text not null,description text not null default '',published boolean not null default false,created_at timestamptz not null default now());
create table if not exists public.lessons(id text primary key,course_id text not null references public.courses(id) on delete cascade,title text not null,content jsonb not null default '[]'::jsonb,sort_order int not null default 0,published boolean not null default false);
create table if not exists public.enrollments(id uuid primary key default gen_random_uuid(),user_id uuid not null references auth.users(id) on delete cascade,course_id text not null references public.courses(id),enrolled_at timestamptz not null default now(),unique(user_id,course_id));
create table if not exists public.lesson_progress(id uuid primary key default gen_random_uuid(),user_id uuid not null references auth.users(id) on delete cascade,lesson_id text not null references public.lessons(id) on delete cascade,completed_at timestamptz,notes text not null default '',updated_at timestamptz not null default now(),unique(user_id,lesson_id));
create table if not exists public.assessment_attempts(id uuid primary key default gen_random_uuid(),user_id uuid not null references auth.users(id) on delete cascade,course_id text not null references public.courses(id),score int not null check(score between 0 and 100),answers jsonb not null default '{}'::jsonb,submitted_at timestamptz not null default now());
create table if not exists public.certificates(id uuid primary key default gen_random_uuid(),user_id uuid not null references auth.users(id) on delete cascade,course_id text not null references public.courses(id),certificate_code text not null unique,issued_at timestamptz not null default now(),revoked_at timestamptz);
alter table public.profiles enable row level security;alter table public.courses enable row level security;alter table public.lessons enable row level security;alter table public.enrollments enable row level security;alter table public.lesson_progress enable row level security;alter table public.assessment_attempts enable row level security;alter table public.certificates enable row level security;
create policy "read own profile" on public.profiles for select to authenticated using(id=auth.uid());
create policy "update own profile" on public.profiles for update to authenticated using(id=auth.uid()) with check(id=auth.uid());
create policy "published courses visible" on public.courses for select to anon,authenticated using(published=true);
create policy "published lessons visible" on public.lessons for select to anon,authenticated using(published=true);
create policy "own enrollments read" on public.enrollments for select to authenticated using(user_id=auth.uid());
create policy "self enrollment" on public.enrollments for insert to authenticated with check(user_id=auth.uid());
create policy "own lesson progress" on public.lesson_progress for all to authenticated using(user_id=auth.uid()) with check(user_id=auth.uid());
create policy "own assessment read" on public.assessment_attempts for select to authenticated using(user_id=auth.uid());
create policy "own assessment submit" on public.assessment_attempts for insert to authenticated with check(user_id=auth.uid());
create policy "public certificate lookup" on public.certificates for select to anon,authenticated using(revoked_at is null);
-- Certificate issuance and instructor/admin writes must run through trusted server-side functions.
-- Do not grant browser users direct write access to certificates, courses or lessons.
insert into public.courses(id,title,description,published) values('da-ba-foundations','Data & Business Analyst Foundations','Practical foundations for aspiring analysts.',true) on conflict(id) do nothing;
