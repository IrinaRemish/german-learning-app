-- Profiles for "Пять глаголов в день".
-- Run once in Supabase: SQL Editor -> New query -> paste -> Run.
-- One e-mail = one auth user (Supabase Auth guarantees it) = one profile (primary key).

create table if not exists public.profiles (
  id          uuid primary key references auth.users (id) on delete cascade,
  email       text not null unique,
  name        text not null check (char_length(name) between 2 and 40),
  nick        text not null check (nick ~ '^[A-Za-z0-9_.]{3,20}$'),
  birth       date not null check (birth between date '1900-01-01' and current_date),
  avatar      smallint not null check (avatar between 0 and 24),
  since       date not null default current_date,
  invites     integer not null default 0 check (invites >= 0),
  progress    jsonb not null default '{}'::jsonb,
  created_at  timestamptz not null default now(),
  updated_at  timestamptz not null default now()
);

-- Nicknames are unique regardless of letter case.
create unique index if not exists profiles_nick_lower on public.profiles (lower(nick));

-- The start date, e-mail and creation time cannot be changed from the app.
create or replace function public.profiles_guard() returns trigger
language plpgsql security definer set search_path = public as $$
begin
  if tg_op = 'INSERT' then
    new.since := current_date;
    new.created_at := now();
    new.email := (select email from auth.users where id = new.id);
  else
    new.since := old.since;
    new.created_at := old.created_at;
    new.email := old.email;
  end if;
  new.updated_at := now();
  return new;
end $$;

drop trigger if exists profiles_guard on public.profiles;
create trigger profiles_guard before insert or update on public.profiles
for each row execute function public.profiles_guard();

-- Each person can read and change only their own profile.
alter table public.profiles enable row level security;

drop policy if exists "own profile: read" on public.profiles;
create policy "own profile: read" on public.profiles
  for select using (auth.uid() = id);

drop policy if exists "own profile: create" on public.profiles;
create policy "own profile: create" on public.profiles
  for insert with check (auth.uid() = id);

drop policy if exists "own profile: update" on public.profiles;
create policy "own profile: update" on public.profiles
  for update using (auth.uid() = id) with check (auth.uid() = id);

-- Signed-in users may work with the table (rows are still limited by the policies above).
-- New Supabase projects do not grant this by default. Anonymous visitors get no access.
grant usage on schema public to authenticated;
grant select, insert, update on public.profiles to authenticated;

-- Leaderboard: scores the app keeps up to date, and a function that shows every registered
-- person's name, nickname, avatar and scores (never e-mail, birth date or progress details).
alter table public.profiles add column if not exists known  integer not null default 0;
alter table public.profiles add column if not exists week   integer not null default 0;
alter table public.profiles add column if not exists streak integer not null default 0;

create or replace function public.leaderboard()
returns table (id uuid, name text, nick text, avatar smallint, known integer, week integer, streak integer, since date)
language sql stable security definer set search_path = public as $$
  select id, name, nick, avatar, known, week, streak, since
  from public.profiles
  order by week desc, known desc
  limit 200
$$;

revoke all on function public.leaderboard() from public, anon;
grant execute on function public.leaderboard() to authenticated;
