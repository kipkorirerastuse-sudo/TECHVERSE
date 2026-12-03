-- Run in Supabase SQL Editor after creating the project.
create extension if not exists pgcrypto;

create table if not exists public.admin_users (
  user_id uuid primary key references auth.users(id) on delete cascade,
  created_at timestamptz not null default now()
);
create or replace function public.is_techverse_admin()
returns boolean language sql stable security definer set search_path = public
as $$ select exists(select 1 from public.admin_users where user_id = auth.uid()); $$;
revoke all on function public.is_techverse_admin() from public;
grant execute on function public.is_techverse_admin() to authenticated;

create table if not exists public.reviews (
  id uuid primary key default gen_random_uuid(), name text not null check(length(name) between 1 and 45),
  rating int not null check(rating between 1 and 5), text text not null check(length(text) between 1 and 400),
  approved boolean not null default false, created_at timestamptz not null default now()
);
create table if not exists public.subscribers (
  id uuid primary key default gen_random_uuid(), email text not null unique,
  created_at timestamptz not null default now()
);
create table if not exists public.news (
  id uuid primary key default gen_random_uuid(), title text not null, category text not null,
  summary text not null, url text not null, created_at timestamptz not null default now()
);
create table if not exists public.analytics (
  id uuid primary key default gen_random_uuid(), path text not null,
  referrer text, created_at timestamptz not null default now()
);

alter table public.admin_users enable row level security;
alter table public.reviews enable row level security;
alter table public.subscribers enable row level security;
alter table public.news enable row level security;
alter table public.analytics enable row level security;

create policy "admins manage admin roster" on public.admin_users for all to authenticated using (public.is_techverse_admin()) with check (public.is_techverse_admin());
create policy "public submit reviews" on public.reviews for insert to anon, authenticated with check (approved = false);
create policy "public read approved reviews" on public.reviews for select to anon, authenticated using (approved = true or public.is_techverse_admin());
create policy "admins manage reviews" on public.reviews for all to authenticated using (public.is_techverse_admin()) with check (public.is_techverse_admin());
create policy "public subscribe" on public.subscribers for insert to anon, authenticated with check (length(email) <= 254);
create policy "admins read subscribers" on public.subscribers for select to authenticated using (public.is_techverse_admin());
create policy "admins delete subscribers" on public.subscribers for delete to authenticated using (public.is_techverse_admin());
create policy "public read news" on public.news for select to anon, authenticated using (true);
create policy "admins publish news" on public.news for insert to authenticated with check (public.is_techverse_admin());
create policy "admins edit news" on public.news for update to authenticated using (public.is_techverse_admin()) with check (public.is_techverse_admin());
create policy "admins delete news" on public.news for delete to authenticated using (public.is_techverse_admin());
create policy "public record page visits" on public.analytics for insert to anon, authenticated with check (length(path) <= 500 and (referrer is null or length(referrer) <= 1000));
create policy "admins view analytics" on public.analytics for select to authenticated using (public.is_techverse_admin());

grant usage on schema public to anon, authenticated;
grant select, insert, update, delete on public.reviews to anon, authenticated;
grant select, insert, update, delete on public.news to anon, authenticated;
grant select, insert, delete on public.subscribers to anon, authenticated;
grant select, insert on public.analytics to anon, authenticated;
grant select, insert, delete on public.admin_users to authenticated;

-- After creating the owner account in Authentication > Users, add its UUID:
-- insert into public.admin_users(user_id) values ('PASTE_AUTH_USER_UUID_HERE');
