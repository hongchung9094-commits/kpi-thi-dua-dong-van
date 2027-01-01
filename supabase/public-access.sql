-- Enable shared KPI reports without requiring website login.
-- Run this once in Supabase SQL Editor.
alter table public.kpi_reports
  alter column created_by drop not null;

drop policy if exists "Public can read KPI reports" on public.kpi_reports;
create policy "Public can read KPI reports"
  on public.kpi_reports
  for select
  to anon, authenticated
  using (true);

drop policy if exists "Public can add KPI reports" on public.kpi_reports;
create policy "Public can add KPI reports"
  on public.kpi_reports
  for insert
  to anon, authenticated
  with check (true);

grant select, insert on public.kpi_reports to anon, authenticated;

-- Keep realtime updates available to public website visitors.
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
