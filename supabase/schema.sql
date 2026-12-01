create table if not exists public.team_members (
  user_id uuid primary key references auth.users (id) on delete cascade,
  email text not null unique,
  created_at timestamptz not null default now()
);

alter table public.team_members enable row level security;
grant usage on schema public to authenticated;
revoke all on public.team_members from anon, authenticated;
grant select on public.team_members to authenticated;
drop policy if exists "Members can read own membership" on public.team_members;
create policy "Members can read own membership"
  on public.team_members for select
  to authenticated
  using (user_id = auth.uid());

create table if not exists public.planner_records (
  record_type text not null check (record_type in ('task', 'attendance', 'issue', 'kpi', 'equipment', 'event', 'game')),
  record_id text not null,
  data jsonb not null,
  updated_by uuid not null default auth.uid() references auth.users (id),
  updated_at timestamptz not null default now(),
  primary key (record_type, record_id)
);

alter table public.planner_records enable row level security;
revoke all on public.planner_records from anon;
grant select, insert, update, delete on public.planner_records to authenticated;
drop policy if exists "Team members can read planner records" on public.planner_records;
drop policy if exists "Team members can add planner records" on public.planner_records;
drop policy if exists "Team members can update planner records" on public.planner_records;
drop policy if exists "Team members can delete planner records" on public.planner_records;

create policy "Team members can read planner records"
  on public.planner_records for select
  to authenticated
  using (exists (
    select 1 from public.team_members
    where team_members.user_id = auth.uid()
  ));

create policy "Team members can add planner records"
  on public.planner_records for insert
  to authenticated
  with check (exists (
    select 1 from public.team_members
    where team_members.user_id = auth.uid()
  ) and updated_by = auth.uid());

create policy "Team members can update planner records"
  on public.planner_records for update
  to authenticated
  using (exists (
    select 1 from public.team_members
    where team_members.user_id = auth.uid()
  ))
  with check (exists (
    select 1 from public.team_members
    where team_members.user_id = auth.uid()
  ) and updated_by = auth.uid());

create policy "Team members can delete planner records"
  on public.planner_records for delete
  to authenticated
  using (exists (
    select 1 from public.team_members
    where team_members.user_id = auth.uid()
  ));

do $$
begin
  if not exists (
    select 1 from pg_publication_tables
    where pubname = 'supabase_realtime'
      and schemaname = 'public'
      and tablename = 'planner_records'
  ) then
    execute 'alter publication supabase_realtime add table public.planner_records';
  end if;
end
$$;
