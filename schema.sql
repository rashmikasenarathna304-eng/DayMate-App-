-- Starter profile table for student accounts.
-- education_type describes the student's study context; it is not a permission role.
create table public.student_profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  display_name text not null default '',
  education_type text not null
    check (education_type in ('university', 'school', 'daham_pasala')),
  institution_name text,
  preferred_language text not null default 'si'
    check (preferred_language in ('si', 'en')),
  created_at timestamptz not null default now()
);

alter table public.student_profiles enable row level security;

create policy "Students can view their own profile"
on public.student_profiles for select
using (auth.uid() = id);

create policy "Students can update their own profile"
on public.student_profiles for update
using (auth.uid() = id)
with check (auth.uid() = id);

-- Automatically create a student profile after signup.
create or replace function public.handle_new_student_profile()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_education_type text;
begin
  v_education_type := new.raw_user_meta_data ->> 'education_type';

  if v_education_type is null or
     v_education_type not in ('university', 'school', 'daham_pasala') then
    raise exception 'Invalid student education type';
  end if;

  insert into public.student_profiles (
    id,
    display_name,
    education_type,
    institution_name,
    preferred_language
  )
  values (
    new.id,
    coalesce(new.raw_user_meta_data ->> 'display_name', ''),
    v_education_type,
    nullif(new.raw_user_meta_data ->> 'institution_name', ''),
    case
      when new.raw_user_meta_data ->> 'preferred_language' in ('si', 'en')
      then new.raw_user_meta_data ->> 'preferred_language'
      else 'si'
    end
  );

  return new;
end;
$$;

create trigger on_auth_user_created_student_profile
after insert on auth.users
for each row
execute function public.handle_new_student_profile();

-- Add a trusted auth.users trigger to create student_profiles from validated signup metadata.
-- Do not use client-supplied metadata to grant elevated privileges.
