-- KPI Thi dua Dong Van: shared report storage
-- Run once in Supabase Dashboard > SQL Editor > New query.
create table if not exists public.kpi_reports (
  id uuid primary key default gen_random_uuid(),
  report_date date not null default current_date,
  report_name text not null default 'Bao cao KPI',
  report_data jsonb not null,
  created_by uuid not null default auth.uid() references auth.users(id),
  created_at timestamptz not null default now()
);
create index if not exists kpi_reports_report_date_idx
  on public.kpi_reports (report_date desc, created_at desc);
alter table public.kpi_reports enable row level security;
drop policy if exists "Authenticated users can read KPI reports" on public.kpi_reports;
create policy "Authenticated users can read KPI reports"
  on public.kpi_reports for select to authenticated using (true);
drop policy if exists "Authenticated users can add KPI reports" on public.kpi_reports;
create policy "Authenticated users can add KPI reports"
  on public.kpi_reports for insert to authenticated
  with check (auth.uid() = created_by);
drop policy if exists "Authenticated users can update KPI reports" on public.kpi_reports;
drop policy if exists "Authenticated users can delete KPI reports" on public.kpi_reports;
grant select, insert on public.kpi_reports to authenticated;
do $$
begin
  if not exists (
    select 1 from pg_publication_tables
    where pubname = 'supabase_realtime'
      and schemaname = 'public'
      and tablename = 'kpi_reports'
  ) then
    alter publication supabase_realtime add table public.kpi_reports;
  end if;
end $$;
