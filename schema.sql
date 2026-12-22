-- Tabel dan aturan akses buat halaman huddle.
-- Cuma akun tim yang bisa baca dan nulis. Isi datanya nggak disimpan di repo ini.
create table public.members (
  name text primary key check (char_length(name) between 1 and 40),
  pos int not null default 0
);
create table public.items (
  id text primary key check (char_length(id) between 1 and 40),
  sec text not null check (sec in ('recheck','decide','task')),
  pos int not null default 0,
  title text not null check (char_length(title) between 1 and 200),
  hint text not null default '' check (char_length(hint) <= 500),
  info text not null default '' check (char_length(info) <= 1000),
  first boolean not null default false,
  status text not null check (status in ('cek','belum','beres','putus','todo','jalan','selesai')),
  pic text not null default '' check (char_length(pic) <= 40),
  due text not null default '' check (due = '' or due ~ '^\d{4}-\d{2}-\d{2}$'),
  result text not null default '' check (char_length(result) <= 500),
  from_id text not null default '' check (char_length(from_id) <= 40)
);
create table public.notes (
  id text primary key check (char_length(id) between 1 and 40),
  item text not null check (char_length(item) between 1 and 40),
  by text not null check (char_length(by) between 1 and 40),
  text text not null check (char_length(text) between 1 and 2000),
  at bigint not null
);

alter table public.members enable row level security;
alter table public.items enable row level security;
alter table public.notes enable row level security;

revoke all on public.members, public.items, public.notes from anon, authenticated;
grant select on public.members to authenticated;
grant select, insert, update, delete on public.items, public.notes to authenticated;

create policy "tim baca member" on public.members for select to authenticated
  using ((select auth.jwt() ->> 'email') = 'tim@angkasa.invalid');
create policy "tim kelola item" on public.items for all to authenticated
  using ((select auth.jwt() ->> 'email') = 'tim@angkasa.invalid')
  with check ((select auth.jwt() ->> 'email') = 'tim@angkasa.invalid');
create policy "tim kelola note" on public.notes for all to authenticated
  using ((select auth.jwt() ->> 'email') = 'tim@angkasa.invalid')
  with check ((select auth.jwt() ->> 'email') = 'tim@angkasa.invalid');

alter publication supabase_realtime add table public.items, public.notes;
