-- Isolated staging catalog: no dependency on in-progress MiniatureLab schema.
create table if not exists public.wahapedia_aos_catalog (
  external_id text primary key,
  name_en text not null,
  faction_external_id text not null,
  faction_name text not null,
  faction_url text not null,
  source_external_id text,
  role text,
  is_virtual boolean not null,
  warscroll_url text not null,
  stats jsonb not null default '{}'::jsonb,
  active boolean not null default true,
  source_updated_at timestamptz not null,
  imported_at timestamptz not null default now()
);
create index if not exists wahapedia_catalog_faction_idx on public.wahapedia_aos_catalog (faction_external_id, active, is_virtual);
create index if not exists wahapedia_catalog_name_idx on public.wahapedia_aos_catalog (name_en);
create table if not exists public.wahapedia_aos_sync_state (
  singleton boolean primary key default true check (singleton),
  source_updated_at timestamptz not null,
  last_synced_at timestamptz not null
);
alter table public.wahapedia_aos_catalog enable row level security;
alter table public.wahapedia_aos_sync_state enable row level security;
revoke all on public.wahapedia_aos_catalog, public.wahapedia_aos_sync_state from anon, authenticated;
grant select on public.wahapedia_aos_catalog to authenticated;
grant select, insert, update, delete on public.wahapedia_aos_catalog, public.wahapedia_aos_sync_state to service_role;
create policy "Signed-in readers" on public.wahapedia_aos_catalog for select to authenticated using (true);

create or replace function public.apply_wahapedia_aos_snapshot(p_source_updated_at timestamptz, p_rows jsonb)
returns jsonb language plpgsql security invoker set search_path = '' as $$
declare
  previous timestamptz;
  existing_count integer;
  snapshot_count integer;
  retired_count integer;
begin
  perform pg_catalog.pg_advisory_xact_lock(682014201);
  select source_updated_at into previous from public.wahapedia_aos_sync_state where singleton;
  if p_source_updated_at is null then raise exception 'Missing source timestamp'; end if;
  if previous is not null and previous >= p_source_updated_at then
    return jsonb_build_object('status', 'unchanged');
  end if;
  if p_rows is null or jsonb_typeof(p_rows) <> 'array' then raise exception 'Invalid snapshot'; end if;
  snapshot_count := jsonb_array_length(p_rows);
  select count(*) into existing_count from public.wahapedia_aos_catalog where active;
  if snapshot_count < 1 or (existing_count > 0 and snapshot_count < existing_count * 0.5) then
    raise exception 'Empty or unexpectedly small snapshot: %', snapshot_count;
  end if;
  insert into public.wahapedia_aos_catalog (
    external_id, name_en, faction_external_id, faction_name, faction_url, source_external_id, role,
    is_virtual, warscroll_url, stats, active, source_updated_at, imported_at
  )
  select t.external_id, t.name_en, t.faction_external_id, t.faction_name, t.faction_url, t.source_external_id,
    t.role, t.is_virtual, t.warscroll_url, t.stats, true, p_source_updated_at, now()
  from jsonb_to_recordset(p_rows) as t(
    external_id text, name_en text, faction_external_id text, faction_name text, faction_url text,
    source_external_id text, role text, is_virtual boolean, warscroll_url text, stats jsonb
  )
  on conflict (external_id) do update set
    name_en=excluded.name_en, faction_external_id=excluded.faction_external_id,
    faction_name=excluded.faction_name, faction_url=excluded.faction_url, source_external_id=excluded.source_external_id,
    role=excluded.role, is_virtual=excluded.is_virtual, warscroll_url=excluded.warscroll_url,
    stats=excluded.stats, active=true, source_updated_at=excluded.source_updated_at, imported_at=now();
  update public.wahapedia_aos_catalog c set active=false, imported_at=now()
    where c.active and not exists (
      select 1 from jsonb_to_recordset(p_rows) as t(external_id text) where t.external_id=c.external_id
    );
  get diagnostics retired_count = row_count;
  insert into public.wahapedia_aos_sync_state(singleton, source_updated_at, last_synced_at)
    values (true, p_source_updated_at, now())
    on conflict (singleton) do update set source_updated_at=excluded.source_updated_at, last_synced_at=excluded.last_synced_at;
  return jsonb_build_object('status','synced','records',snapshot_count,'retired',retired_count);
end;
$$;
revoke all on function public.apply_wahapedia_aos_snapshot(timestamptz,jsonb) from public, anon, authenticated;
grant execute on function public.apply_wahapedia_aos_snapshot(timestamptz,jsonb) to service_role;
