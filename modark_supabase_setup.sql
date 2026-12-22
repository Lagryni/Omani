-- MODARK STORE: شغّل هذا الملف في Supabase SQL Editor
create table if not exists public.products (
  id uuid primary key default gen_random_uuid(),
  name text not null,
  category text not null check (category in ('men','women','kids','acc')),
  price numeric(10,2) not null default 0,
  old_price numeric(10,2),
  sizes text[] not null default '{}',
  description text not null default '',
  image_url text,
  available boolean not null default true,
  featured boolean not null default false,
  created_at timestamptz not null default now()
);

alter table public.products enable row level security;

-- يمكن للزوار قراءة المنتجات المعروضة فقط
drop policy if exists "Public can read available products" on public.products;
create policy "Public can read available products"
on public.products for select
to anon, authenticated
using (available = true);

drop policy if exists "Admin can read all products" on public.products;
create policy "Admin can read all products"
on public.products for select
to authenticated
using (auth.uid() = 'REPLACE-WITH-ADMIN-USER-UUID'::uuid);

-- الإدارة المسجلة فقط يمكنها الإضافة والتعديل والحذف.
-- أنشئ مستخدم الإدارة من Authentication > Users في لوحة Supabase.
drop policy if exists "Authenticated admins can insert products" on public.products;
create policy "Authenticated admins can insert products"
on public.products for insert
to authenticated
with check (auth.uid() = 'REPLACE-WITH-ADMIN-USER-UUID'::uuid);

drop policy if exists "Authenticated admins can update products" on public.products;
create policy "Authenticated admins can update products"
on public.products for update
to authenticated
using (auth.uid() = 'REPLACE-WITH-ADMIN-USER-UUID'::uuid)
with check (auth.uid() = 'REPLACE-WITH-ADMIN-USER-UUID'::uuid);

drop policy if exists "Authenticated admins can delete products" on public.products;
create policy "Authenticated admins can delete products"
on public.products for delete
to authenticated
using (auth.uid() = 'REPLACE-WITH-ADMIN-USER-UUID'::uuid);

-- مخزن الصور: أنشئ bucket عام باسم product-images من Storage
-- سياسات الكتابة للصور للمستخدمين المسجلين.
insert into storage.buckets (id, name, public)
values ('product-images', 'product-images', true)
on conflict (id) do update set public = true;

drop policy if exists "Authenticated users upload product images" on storage.objects;
create policy "Authenticated users upload product images"
on storage.objects for insert
to authenticated
with check (bucket_id = 'product-images' and auth.uid() = 'REPLACE-WITH-ADMIN-USER-UUID'::uuid);

drop policy if exists "Authenticated users update product images" on storage.objects;
create policy "Authenticated users update product images"
on storage.objects for update
to authenticated
using (bucket_id = 'product-images' and auth.uid() = 'REPLACE-WITH-ADMIN-USER-UUID'::uuid)
with check (bucket_id = 'product-images' and auth.uid() = 'REPLACE-WITH-ADMIN-USER-UUID'::uuid);

drop policy if exists "Authenticated users delete product images" on storage.objects;
create policy "Authenticated users delete product images"
on storage.objects for delete
to authenticated
using (bucket_id = 'product-images' and auth.uid() = 'REPLACE-WITH-ADMIN-USER-UUID'::uuid);

drop policy if exists "Public can view product images" on storage.objects;
create policy "Public can view product images"
on storage.objects for select
to anon, authenticated
using (bucket_id = 'product-images');

-- مهم جداً: قبل تشغيل SQL، استبدل كل ظهور لـ REPLACE-WITH-ADMIN-USER-UUID بمعرّف UUID الخاص بحساب الإدارة من Authentication > Users. لا تشغّل السياسات مع النص الافتراضي.
