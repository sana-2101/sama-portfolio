-- Portfolio database setup (run once in Supabase SQL Editor)
create extension if not exists pgcrypto;

create table if not exists public.admin_users (
  user_id uuid primary key references auth.users(id) on delete cascade
);

create table if not exists public.portfolio_items (
  id uuid primary key default gen_random_uuid(),
  section text not null check (section in ('projects','experience','education','courses')),
  title text not null,
  description text default '',
  meta text default '',
  link_url text,
  image_url text,
  published boolean not null default true,
  sort_order integer not null default 0,
  created_at timestamptz not null default now()
);

alter table public.admin_users enable row level security;
alter table public.portfolio_items enable row level security;

create or replace function public.is_portfolio_admin()
returns boolean language sql stable security definer
set search_path = public
as $$
  select exists (select 1 from public.admin_users where user_id = auth.uid());
$$;

drop policy if exists "Admins can read admin list" on public.admin_users;
create policy "Admins can read admin list" on public.admin_users
for select to authenticated using (user_id = auth.uid());

drop policy if exists "Public can read published portfolio items" on public.portfolio_items;
create policy "Public can read published portfolio items" on public.portfolio_items
for select to anon, authenticated using (published = true or public.is_portfolio_admin());

drop policy if exists "Admins can insert portfolio items" on public.portfolio_items;
create policy "Admins can insert portfolio items" on public.portfolio_items
for insert to authenticated with check (public.is_portfolio_admin());

drop policy if exists "Admins can update portfolio items" on public.portfolio_items;
create policy "Admins can update portfolio items" on public.portfolio_items
for update to authenticated using (public.is_portfolio_admin()) with check (public.is_portfolio_admin());

drop policy if exists "Admins can delete portfolio items" on public.portfolio_items;
create policy "Admins can delete portfolio items" on public.portfolio_items
for delete to authenticated using (public.is_portfolio_admin());

insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values ('portfolio-images','portfolio-images',true,5242880,array['image/jpeg','image/png','image/webp','image/gif'])
on conflict (id) do nothing;

drop policy if exists "Public can view portfolio images" on storage.objects;
create policy "Public can view portfolio images" on storage.objects
for select to anon, authenticated using (bucket_id = 'portfolio-images');

drop policy if exists "Admins can upload portfolio images" on storage.objects;
create policy "Admins can upload portfolio images" on storage.objects
for insert to authenticated with check (bucket_id = 'portfolio-images' and public.is_portfolio_admin());

drop policy if exists "Admins can update portfolio images" on storage.objects;
create policy "Admins can update portfolio images" on storage.objects
for update to authenticated using (bucket_id = 'portfolio-images' and public.is_portfolio_admin())
with check (bucket_id = 'portfolio-images' and public.is_portfolio_admin());

drop policy if exists "Admins can delete portfolio images" on storage.objects;
create policy "Admins can delete portfolio images" on storage.objects
for delete to authenticated using (bucket_id = 'portfolio-images' and public.is_portfolio_admin());

-- After creating the admin user in Supabase Authentication, add that user's UUID:
-- insert into public.admin_users (user_id) values ('YOUR-AUTH-USER-UUID');
