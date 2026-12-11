-- =====================================================================
-- Versuance Learning Hub - database schema
-- Run this ONCE in Supabase: SQL Editor > New query > paste > Run.
-- Safe to re-run: it uses "if not exists" / "drop policy if exists".
-- =====================================================================

-- ---------------------------------------------------------------------
-- 1. Tables
-- ---------------------------------------------------------------------

-- Who is allowed to create an account (internal launch = invite only).
create table if not exists public.allowed_emails (
  email      text primary key check (email = lower(email)),
  role       text not null default 'learner' check (role in ('learner', 'admin')),
  created_at timestamptz not null default now()
);

-- One row per user, created automatically when they sign up (see trigger below).
create table if not exists public.profiles (
  id         uuid primary key references auth.users (id) on delete cascade,
  email      text not null,
  full_name  text,
  role       text not null default 'learner' check (role in ('learner', 'admin')),
  created_at timestamptz not null default now()
);

create table if not exists public.courses (
  id            uuid primary key default gen_random_uuid(),
  slug          text not null unique,
  title         text not null,
  subtitle      text not null default '',
  description   text not null default '',
  level         text not null default 'Beginner',
  duration_label text not null default '',
  emoji         text not null default '📘',
  accent        text not null default 'lavender' check (accent in ('lavender', 'mint', 'peach', 'sky', 'rose')),
  outcomes      text[] not null default '{}',          -- "What you will learn" bullets
  faqs          jsonb not null default '[]'::jsonb,    -- [{"q": "...", "a": "..."}]
  price_inr     integer not null default 0,            -- not used yet; ready for paid courses (DS-34)
  is_published  boolean not null default false,
  sort_order    integer not null default 0,
  created_at    timestamptz not null default now()
);

create table if not exists public.lessons (
  id                uuid primary key default gen_random_uuid(),
  course_id         uuid not null references public.courses (id) on delete cascade,
  position          integer not null,
  module_title      text not null default 'Lessons',
  title             text not null,
  summary           text not null default '',
  content_md        text not null default '',          -- the lesson notes, written in Markdown
  video_url         text,                              -- YouTube / Vimeo link (optional)
  estimated_minutes integer not null default 10,
  created_at        timestamptz not null default now(),
  updated_at        timestamptz not null default now(),
  unique (course_id, position)
);
create index if not exists lessons_course_idx on public.lessons (course_id);

create table if not exists public.quiz_questions (
  id            uuid primary key default gen_random_uuid(),
  lesson_id     uuid not null references public.lessons (id) on delete cascade,
  position      integer not null,
  question      text not null,
  options       jsonb not null,                        -- ["option A", "option B", ...]
  correct_index integer not null,                      -- 0 = first option
  explanation   text not null default '',
  unique (lesson_id, position)
);
create index if not exists quiz_lesson_idx on public.quiz_questions (lesson_id);

create table if not exists public.progress (
  user_id       uuid not null references auth.users (id) on delete cascade,
  lesson_id     uuid not null references public.lessons (id) on delete cascade,
  completed_at  timestamptz,
  quiz_score    integer,                               -- best score so far
  quiz_total    integer,
  quiz_attempts integer not null default 0,
  updated_at    timestamptz not null default now(),
  primary key (user_id, lesson_id)
);
create index if not exists progress_lesson_idx on public.progress (lesson_id);

-- Ready for paid courses (DS-34). Not used by the internal launch.
create table if not exists public.enrolments (
  user_id    uuid not null references auth.users (id) on delete cascade,
  course_id  uuid not null references public.courses (id) on delete cascade,
  status     text not null default 'active' check (status in ('active', 'pending', 'cancelled')),
  created_at timestamptz not null default now(),
  primary key (user_id, course_id)
);

-- How many tutor questions each person asked per day (for the daily limit).
create table if not exists public.tutor_usage (
  user_id        uuid not null references auth.users (id) on delete cascade,
  day            date not null,
  question_count integer not null default 0,
  primary key (user_id, day)
);

-- ---------------------------------------------------------------------
-- 2. Helper functions
-- ---------------------------------------------------------------------

create or replace function public.is_admin()
returns boolean
language sql
security definer
stable
set search_path = public
as $$
  select exists (select 1 from public.profiles where id = auth.uid() and role = 'admin');
$$;

-- Runs whenever someone signs up. Anyone can sign up and becomes a 'learner'.
-- If their email is on the allowed_emails list, they get the role listed there
-- (this is how admins are made). A profile is always created.
create or replace function public.handle_new_user()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
declare
  allowed_role text;
begin
  select role into allowed_role from public.allowed_emails where email = lower(new.email);
  allowed_role := coalesce(allowed_role, 'learner');

  insert into public.profiles (id, email, full_name, role)
  values (
    new.id,
    lower(new.email),
    coalesce(nullif(new.raw_user_meta_data ->> 'full_name', ''), split_part(new.email, '@', 1)),
    allowed_role
  );
  return new;
end;
$$;

drop trigger if exists on_auth_user_created on auth.users;
create trigger on_auth_user_created
  after insert on auth.users
  for each row execute function public.handle_new_user();

-- Tutor daily limit. Counted in Indian time so "a day" matches the team's day.
create or replace function public.consume_tutor_question(daily_limit integer)
returns jsonb
language plpgsql
security definer
set search_path = public
as $$
declare
  uid   uuid := auth.uid();
  today date := (now() at time zone 'Asia/Kolkata')::date;
  used  integer;
begin
  if uid is null then
    return jsonb_build_object('allowed', false, 'used', 0, 'remaining', 0);
  end if;

  insert into public.tutor_usage (user_id, day, question_count)
  values (uid, today, 0)
  on conflict (user_id, day) do nothing;

  update public.tutor_usage
     set question_count = question_count + 1
   where user_id = uid and day = today and question_count < daily_limit
  returning question_count into used;

  if used is null then
    select question_count into used from public.tutor_usage where user_id = uid and day = today;
    return jsonb_build_object('allowed', false, 'used', coalesce(used, daily_limit), 'remaining', 0);
  end if;

  return jsonb_build_object('allowed', true, 'used', used, 'remaining', daily_limit - used);
end;
$$;

-- Gives the question back if the AI service failed (so people are not charged for errors).
create or replace function public.refund_tutor_question()
returns void
language plpgsql
security definer
set search_path = public
as $$
begin
  update public.tutor_usage
     set question_count = greatest(question_count - 1, 0)
   where user_id = auth.uid() and day = (now() at time zone 'Asia/Kolkata')::date;
end;
$$;

create or replace function public.tutor_remaining(daily_limit integer)
returns integer
language plpgsql
security definer
set search_path = public
as $$
declare
  used integer;
begin
  select question_count into used
    from public.tutor_usage
   where user_id = auth.uid() and day = (now() at time zone 'Asia/Kolkata')::date;
  return greatest(daily_limit - coalesce(used, 0), 0);
end;
$$;

-- Only logged-in users may call these.
revoke all on function public.is_admin() from public, anon;
revoke all on function public.consume_tutor_question(integer) from public, anon;
revoke all on function public.refund_tutor_question() from public, anon;
revoke all on function public.tutor_remaining(integer) from public, anon;
grant execute on function public.is_admin() to authenticated;
grant execute on function public.consume_tutor_question(integer) to authenticated;
grant execute on function public.refund_tutor_question() to authenticated;
grant execute on function public.tutor_remaining(integer) to authenticated;

-- ---------------------------------------------------------------------
-- 3. Row-level security (who can see / change what)
--    Learners: read published courses, read+write ONLY their own progress.
--    Admins: everything.
-- ---------------------------------------------------------------------

alter table public.allowed_emails  enable row level security;
alter table public.profiles        enable row level security;
alter table public.courses         enable row level security;
alter table public.lessons         enable row level security;
alter table public.quiz_questions  enable row level security;
alter table public.progress        enable row level security;
alter table public.enrolments      enable row level security;
alter table public.tutor_usage     enable row level security;  -- no policies: only the functions above touch it

-- allowed_emails: admin only
drop policy if exists allowed_admin_all on public.allowed_emails;
create policy allowed_admin_all on public.allowed_emails
  for all to authenticated using (public.is_admin()) with check (public.is_admin());

-- profiles: see your own, admins see everyone, admins can change roles/names
drop policy if exists profiles_select on public.profiles;
create policy profiles_select on public.profiles
  for select to authenticated using (id = auth.uid() or public.is_admin());
drop policy if exists profiles_admin_update on public.profiles;
create policy profiles_admin_update on public.profiles
  for update to authenticated using (public.is_admin()) with check (public.is_admin());

-- courses
drop policy if exists courses_select on public.courses;
create policy courses_select on public.courses
  for select to authenticated using (is_published or public.is_admin());
drop policy if exists courses_admin_write on public.courses;
create policy courses_admin_write on public.courses
  for all to authenticated using (public.is_admin()) with check (public.is_admin());

-- lessons
drop policy if exists lessons_select on public.lessons;
create policy lessons_select on public.lessons
  for select to authenticated using (
    public.is_admin()
    or exists (select 1 from public.courses c where c.id = lessons.course_id and c.is_published)
  );
drop policy if exists lessons_admin_write on public.lessons;
create policy lessons_admin_write on public.lessons
  for all to authenticated using (public.is_admin()) with check (public.is_admin());

-- quiz questions
drop policy if exists quiz_select on public.quiz_questions;
create policy quiz_select on public.quiz_questions
  for select to authenticated using (
    public.is_admin()
    or exists (
      select 1 from public.lessons l
      join public.courses c on c.id = l.course_id
      where l.id = quiz_questions.lesson_id and c.is_published
    )
  );
drop policy if exists quiz_admin_write on public.quiz_questions;
create policy quiz_admin_write on public.quiz_questions
  for all to authenticated using (public.is_admin()) with check (public.is_admin());

-- progress: each person reads/writes only their own rows; admins can read everyone's
drop policy if exists progress_select on public.progress;
create policy progress_select on public.progress
  for select to authenticated using (user_id = auth.uid() or public.is_admin());
drop policy if exists progress_insert on public.progress;
create policy progress_insert on public.progress
  for insert to authenticated with check (user_id = auth.uid());
drop policy if exists progress_update on public.progress;
create policy progress_update on public.progress
  for update to authenticated using (user_id = auth.uid()) with check (user_id = auth.uid());
drop policy if exists progress_delete on public.progress;
create policy progress_delete on public.progress
  for delete to authenticated using (user_id = auth.uid());

-- enrolments (unused for now)
drop policy if exists enrol_select on public.enrolments;
create policy enrol_select on public.enrolments
  for select to authenticated using (user_id = auth.uid() or public.is_admin());
drop policy if exists enrol_admin_write on public.enrolments;
create policy enrol_admin_write on public.enrolments
  for all to authenticated using (public.is_admin()) with check (public.is_admin());

-- ---------------------------------------------------------------------
-- 4. Seed helper (used by the course seed files)
-- ---------------------------------------------------------------------
create or replace function public.seed_q(
  p_course  text,
  p_lesson  integer,
  p_pos     integer,
  p_q       text,
  p_opts    jsonb,
  p_correct integer,
  p_exp     text
) returns void
language sql
as $$
  insert into public.quiz_questions (lesson_id, position, question, options, correct_index, explanation)
  select l.id, p_pos, p_q, p_opts, p_correct, p_exp
    from public.lessons l
    join public.courses c on c.id = l.course_id
   where c.slug = p_course and l.position = p_lesson
  on conflict (lesson_id, position) do nothing;
$$;

-- ---------------------------------------------------------------------
-- 5. YOUR TEAM - edit the emails below, then run just this part.
--    The first person must be an admin (Snehith). Emails must be lowercase.
--    Anyone not on this list cannot create an account.
-- ---------------------------------------------------------------------
-- insert into public.allowed_emails (email, role) values
--   ('snehith@versuance.com',    'admin'),
--   ('neha@versuance.com',       'learner'),
--   ('rajeshwari@versuance.com', 'learner'),
--   ('rachna@versuance.com',     'learner')
-- on conflict (email) do update set role = excluded.role;
