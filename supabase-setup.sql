-- حصّل RCM: إعداد قاعدة البيانات في Supabase (الصقه كاملًا في SQL Editor واضغط Run)

-- 1) جدول السجلات: كل مستخدم يرى سجلاته فقط
create table if not exists public.records (
  user_id    uuid not null default auth.uid() references auth.users on delete cascade,
  ws         text not null,          -- real أو demo
  coll       text not null,          -- companies / contracts / installments / ...
  id         text not null,
  data       jsonb not null,
  updated_at timestamptz not null default now(),
  primary key (user_id, ws, coll, id)
);
alter table public.records enable row level security;
drop policy if exists "own records" on public.records;
create policy "own records" on public.records
  for all to authenticated
  using (auth.uid() = user_id)
  with check (auth.uid() = user_id);

-- 2) حاوية خاصة للمرفقات (العقود والإيصالات والنسخ الاحتياطية)
insert into storage.buckets (id, name, public, file_size_limit)
values ('hassil', 'hassil', false, 52428800)
on conflict (id) do nothing;

drop policy if exists "hassil read own"   on storage.objects;
drop policy if exists "hassil insert own" on storage.objects;
drop policy if exists "hassil delete own" on storage.objects;
create policy "hassil read own" on storage.objects for select to authenticated
  using (bucket_id = 'hassil' and (storage.foldername(name))[1] = auth.uid()::text);
create policy "hassil insert own" on storage.objects for insert to authenticated
  with check (bucket_id = 'hassil' and (storage.foldername(name))[1] = auth.uid()::text);
create policy "hassil delete own" on storage.objects for delete to authenticated
  using (bucket_id = 'hassil' and (storage.foldername(name))[1] = auth.uid()::text);
