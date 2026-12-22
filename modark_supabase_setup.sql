-- MODARK STORE: shared public store settings
-- Run this once in Supabase SQL Editor for the existing project.

create table if not exists public.store_settings (
  id integer primary key default 1 check (id = 1),
  store_name text not null default 'MODARK STORE',
  whatsapp text not null default '212710562554',
  delivery_inside numeric not null default 20,
  delivery_outside numeric not null default 35,
  currency text not null default 'MAD',
  updated_at timestamptz not null default now()
);

insert into public.store_settings (id, store_name, whatsapp, delivery_inside, delivery_outside, currency)
values (1, 'MODARK STORE', '212710562554', 20, 35, 'MAD')
on conflict (id) do nothing;

alter table public.store_settings enable row level security;

grant select on public.store_settings to anon, authenticated;
grant insert, update on public.store_settings to authenticated;

drop policy if exists "Public can read store settings" on public.store_settings;
create policy "Public can read store settings"
on public.store_settings for select
to anon, authenticated
using (true);

-- Only the store owner account shown in the admin sign-in is allowed to change settings.
drop policy if exists "Store owner can insert settings" on public.store_settings;
create policy "Store owner can insert settings"
on public.store_settings for insert
to authenticated
with check ((auth.jwt() ->> 'email') = 'mohmed.lagryni@gmail.com');

drop policy if exists "Store owner can update settings" on public.store_settings;
create policy "Store owner can update settings"
on public.store_settings for update
to authenticated
using ((auth.jwt() ->> 'email') = 'mohmed.lagryni@gmail.com')
with check ((auth.jwt() ->> 'email') = 'mohmed.lagryni@gmail.com');
