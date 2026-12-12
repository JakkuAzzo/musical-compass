begin;
create table public.compass_members (user_id uuid primary key references auth.users(id) on delete cascade);
alter table public.compass_members enable row level security;
revoke all on public.compass_members from public, anon, authenticated;
grant select on public.compass_members to authenticated;
create policy member_self on public.compass_members for select to authenticated using (user_id = (select auth.uid()));
create table public.compass_entries (
 id text primary key check (char_length(id) between 1 and 200),
 owner_id uuid not null default auth.uid() references auth.users(id),
 kind text not null check (kind in ('Song','Genre')),
 name text not null check (char_length(trim(name)) between 1 and 100),
 artist text not null default '' check (char_length(artist)<=100),
 notes text not null default '' check (char_length(notes)<=10000),
 x integer not null check (x between -5 and 5),
 y integer not null check (y between -5 and 5),
 z integer not null check (z between -5 and 5),
 illustrative boolean not null default false,
 version integer not null default 1 check (version>0),
 created_at timestamptz not null default now()
);
alter table public.compass_entries enable row level security;
revoke all on public.compass_entries from public, anon, authenticated;
grant select on public.compass_entries to authenticated;
grant insert (id,kind,name,artist,notes,x,y,z,illustrative) on public.compass_entries to authenticated;
grant update (kind,name,artist,notes,x,y,z,illustrative,version) on public.compass_entries to authenticated;
grant delete on public.compass_entries to authenticated;
create policy member_read on public.compass_entries for select to authenticated using (exists (select 1 from public.compass_members where user_id=(select auth.uid())));
create policy member_insert on public.compass_entries for insert to authenticated with check (owner_id=(select auth.uid()) and exists (select 1 from public.compass_members where user_id=(select auth.uid())));
create policy owner_update on public.compass_entries for update to authenticated using (owner_id=(select auth.uid()) and exists (select 1 from public.compass_members where user_id=(select auth.uid()))) with check (owner_id=(select auth.uid()) and exists (select 1 from public.compass_members where user_id=(select auth.uid())));
create policy owner_delete on public.compass_entries for delete to authenticated using (owner_id=(select auth.uid()) and exists (select 1 from public.compass_members where user_id=(select auth.uid())));
create function public.compass_increment_version() returns trigger language plpgsql set search_path = '' as $$ begin new.version := old.version + 1; return new; end; $$;
create trigger compass_version before update on public.compass_entries for each row execute function public.compass_increment_version();
commit;