create table if not exists public.delivery_routes (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  title text not null default 'Today''s route',
  status text not null default 'planned',
  planned_distance_km double precision,
  planned_duration_minutes integer,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists public.delivery_stops (
  id uuid primary key default gen_random_uuid(),
  route_id uuid not null references public.delivery_routes(id) on delete cascade,
  name text not null,
  address text not null,
  latitude double precision,
  longitude double precision,
  position integer not null,
  status text not null default 'pending',
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create index if not exists delivery_stops_route_id_idx
  on public.delivery_stops(route_id);

alter table public.delivery_routes enable row level security;
alter table public.delivery_stops enable row level security;

drop policy if exists "users manage own routes"
  on public.delivery_routes;
create policy "users manage own routes"
  for all
  to authenticated
  using (user_id = auth.uid())
  with check (user_id = auth.uid());

drop policy if exists "users manage stops in own routes"
  on public.delivery_stops;
create policy "users manage stops in own routes"
  for all
  to authenticated
  using (
    exists (
      select 1
      from public.delivery_routes route
      where route.id = delivery_stops.route_id
        and route.user_id = auth.uid()
    )
  )
  with check (
    exists (
      select 1
      from public.delivery_routes route
      where route.id = delivery_stops.route_id
        and route.user_id = auth.uid()
    )
  );
