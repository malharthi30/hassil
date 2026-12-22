-- حصّل RCM: إعداد Supabase لفريق بصلاحيات (الصقه كاملًا في SQL Editor واضغط Run)
-- ⚠️ غيّر البريد في آخر سطر إلى بريدك أنت قبل التشغيل (يصير المسؤول الأساسي)

-- 1) قائمة المستخدمين المسموح لهم وصلاحياتهم
create table if not exists public.team_members (
  email    text primary key,
  role     text not null default 'editor' check (role in ('admin','editor','viewer')),
  added_at timestamptz not null default now()
);

create or replace function public.my_role() returns text
language sql stable security definer set search_path = public as $$
  select role from public.team_members where email = lower(auth.jwt() ->> 'email')
$$;
create or replace function public.is_member()  returns boolean language sql stable as $$ select public.my_role() is not null $$;
create or replace function public.can_write()  returns boolean language sql stable as $$ select public.my_role() in ('admin','editor') $$;
create or replace function public.is_admin()   returns boolean language sql stable as $$ select public.my_role() = 'admin' $$;

alter table public.team_members enable row level security;
drop policy if exists "members read"   on public.team_members;
drop policy if exists "admins manage"  on public.team_members;
create policy "members read"  on public.team_members for select to authenticated using (public.is_member());
create policy "admins manage" on public.team_members for all    to authenticated using (public.is_admin()) with check (public.is_admin() and email = lower(email));

-- 2) بيانات النظام المشتركة للفريق
create table if not exists public.team_records (
  ws         text not null,
  coll       text not null,
  id         text not null,
  data       jsonb not null,
  updated_at timestamptz not null default now(),
  updated_by uuid default auth.uid(),
  primary key (ws, coll, id)
);
alter table public.team_records enable row level security;
drop policy if exists "team read"   on public.team_records;
drop policy if exists "team write"  on public.team_records;
drop policy if exists "team update" on public.team_records;
drop policy if exists "team delete" on public.team_records;
create policy "team read"   on public.team_records for select to authenticated using (public.is_member());
create policy "team write"  on public.team_records for insert to authenticated with check (public.can_write());
create policy "team update" on public.team_records for update to authenticated using (public.can_write()) with check (public.can_write());
create policy "team delete" on public.team_records for delete to authenticated using (public.can_write());

-- تفعيل التحديث اللحظي بين الأجهزة
do $$ begin alter publication supabase_realtime add table public.team_records; exception when duplicate_object then null; end $$;

-- 3) حاوية خاصة للمرفقات (العقود والإيصالات والنسخ الاحتياطية)
insert into storage.buckets (id, name, public, file_size_limit)
values ('hassil', 'hassil', false, 52428800)
on conflict (id) do nothing;
drop policy if exists "hassil team read"   on storage.objects;
drop policy if exists "hassil team insert" on storage.objects;
drop policy if exists "hassil team delete" on storage.objects;
create policy "hassil team read"   on storage.objects for select to authenticated using (bucket_id = 'hassil' and public.is_member());
create policy "hassil team insert" on storage.objects for insert to authenticated with check (bucket_id = 'hassil' and public.can_write());
create policy "hassil team delete" on storage.objects for delete to authenticated using (bucket_id = 'hassil' and public.can_write());

-- 4) المسؤول الأساسي: ضع بريدك هنا (بحروف صغيرة)
insert into public.team_members (email, role) values (lower('ضع_بريدك_هنا@example.com'), 'admin')
on conflict (email) do update set role = 'admin';
alter table public.team_members drop constraint if exists team_members_role_check;
alter table public.team_members add constraint team_members_role_check check (role in ('admin','editor','contracts','viewer'));
create or replace function public.can_write_coll(c text) returns boolean language sql stable as $$ select public.my_role() in ('admin','editor') or (public.my_role() = 'contracts' and c in ('contracts','installments','audit','notifications','attachments')) $$;
drop policy if exists "team write" on public.team_records;
drop policy if exists "team update" on public.team_records;
drop policy if exists "team delete" on public.team_records;
create policy "team write" on public.team_records for insert to authenticated with check (public.can_write_coll(coll));
create policy "team update" on public.team_records for update to authenticated using (public.can_write_coll(coll)) with check (public.can_write_coll(coll));
create policy "team delete" on public.team_records for delete to authenticated using (public.can_write_coll(coll));
drop policy if exists "hassil team insert" on storage.objects;
create policy "hassil team insert" on storage.objects for insert to authenticated with check (bucket_id = 'hassil' and public.my_role() in ('admin','editor','contracts'));
