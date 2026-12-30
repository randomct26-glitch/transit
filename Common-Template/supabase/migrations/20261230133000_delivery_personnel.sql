create table if not exists public.delivery_personnel (
  id uuid primary key default gen_random_uuid(),
  user_id uuid references auth.users(id) on delete set null,
  name text not null,
  phone text not null,
  area text not null,
  postal_code text not null default '',
  latitude double precision,
  longitude double precision,
  active boolean not null default true,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create index if not exists delivery_personnel_area_idx
  on public.delivery_personnel (area);

create index if not exists delivery_personnel_postal_code_idx
  on public.delivery_personnel (postal_code);

create or replace function public.is_transitzone_admin()
returns boolean
language sql
security definer
set search_path = public
as $$
  select exists (
    select 1
    from public.profiles
    where id = auth.uid()
      and role = 'admin'
  );
$$;

alter table public.delivery_personnel enable row level security;

drop policy if exists "admins manage delivery personnel"
  on public.delivery_personnel;
create policy "admins manage delivery personnel"
  on public.delivery_personnel
  for all
  to authenticated
  using (public.is_transitzone_admin())
  with check (public.is_transitzone_admin());

drop policy if exists "delivery personnel read own record"
  on public.delivery_personnel;
create policy "delivery personnel read own record"
  on public.delivery_personnel
  for select
  to authenticated
  using (user_id = auth.uid());
