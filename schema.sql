create table if not exists public.aktivitas_sehat (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null default auth.uid() references auth.users(id) on delete cascade,
  nama_aktivitas text not null,
  durasi_menit integer not null check (durasi_menit > 0),
  catatan text,
  tanggal date not null default current_date,
  created_at timestamptz not null default now()
);

create index if not exists idx_aktivitas_sehat_user_id
  on public.aktivitas_sehat (user_id);

revoke all on table public.aktivitas_sehat from anon, authenticated;

grant select (id, user_id, nama_aktivitas, durasi_menit, catatan, tanggal, created_at),
      insert (nama_aktivitas, durasi_menit, catatan, tanggal),
      update (nama_aktivitas, durasi_menit, catatan, tanggal),
      delete
  on table public.aktivitas_sehat to authenticated;

alter table public.aktivitas_sehat enable row level security;

create policy "select_own_aktivitas"
  on public.aktivitas_sehat
  for select
  to authenticated
  using ((select auth.uid()) = user_id);

create policy "insert_own_aktivitas"
  on public.aktivitas_sehat
  for insert
  to authenticated
  with check ((select auth.uid()) = user_id);

create policy "update_own_aktivitas"
  on public.aktivitas_sehat
  for update
  to authenticated
  using ((select auth.uid()) = user_id)
  with check ((select auth.uid()) = user_id);

create policy "delete_own_aktivitas"
  on public.aktivitas_sehat
  for delete
  to authenticated
  using ((select auth.uid()) = user_id);