-- Open sign-up: anyone can create an account and becomes a 'learner'.
-- Emails listed in allowed_emails keep the role set there (e.g. admin).
-- Run this once in Supabase > SQL Editor. Safe to run again.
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
