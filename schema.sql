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

-- Add a trusted auth.users trigger to create student_profiles from validated signup metadata.
-- Do not use client-supplied metadata to grant elevated privileges.
