-- Multi-school demo: schema + Row Level Security
-- Every table carries (or links to) a school_id, and RLS decides what each user can see.

-- 1. Schools: each school is one tenant
create table schools (
  id uuid primary key default gen_random_uuid(),
  name text not null,
  created_at timestamptz not null default now()
);

-- 2. Memberships: which login belongs to which school, and as what role
create table memberships (
  user_id uuid not null references auth.users(id) on delete cascade,
  school_id uuid not null references schools(id) on delete cascade,
  role text not null check (role in ('admin', 'teacher', 'parent')),
  primary key (user_id, school_id)
);

-- 3. Pupils: every pupil belongs to exactly one school
create table pupils (
  id uuid primary key default gen_random_uuid(),
  school_id uuid not null references schools(id) on delete cascade,
  full_name text not null,
  class_name text not null,
  created_at timestamptz not null default now()
);

-- Indexes: RLS checks these columns on every query
create index on pupils (school_id);
create index on memberships (user_id);

-- Row Level Security: on for every table (deny by default)
alter table schools enable row level security;
alter table memberships enable row level security;
alter table pupils enable row level security;

-- A user can see the schools they belong to
create policy "members see their schools" on schools
  for select to authenticated
  using (id in (select school_id from memberships where user_id = (select auth.uid())));

-- A user can see their own membership rows (the other policies look these up)
create policy "users see own memberships" on memberships
  for select to authenticated
  using (user_id = (select auth.uid()));

-- Any member of a school can read that school's pupils
create policy "members read pupils" on pupils
  for select to authenticated
  using (school_id in (select school_id from memberships where user_id = (select auth.uid())));

-- Only admins of that school can add, change or remove pupils
create policy "admins add pupils" on pupils
  for insert to authenticated
  with check (school_id in (select school_id from memberships
                            where user_id = (select auth.uid()) and role = 'admin'));

create policy "admins edit pupils" on pupils
  for update to authenticated
  using (school_id in (select school_id from memberships
                       where user_id = (select auth.uid()) and role = 'admin'))
  with check (school_id in (select school_id from memberships
                            where user_id = (select auth.uid()) and role = 'admin'));

create policy "admins delete pupils" on pupils
  for delete to authenticated
  using (school_id in (select school_id from memberships
                       where user_id = (select auth.uid()) and role = 'admin'));
