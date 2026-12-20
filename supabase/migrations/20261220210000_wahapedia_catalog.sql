-- Wahapedia AoS4 integrates into the Phase 2 catalog; no parallel catalog tables.
alter table public.catalog_external_ids
  add column if not exists source_metadata jsonb not null default '{}'::jsonb;

insert into public.catalog_sources (slug, name, kind, homepage_url)
values ('wahapedia-aos4', 'Wahapedia (AoS 4)', 'provider', 'https://wahapedia.ru/aos4/the-rules/data-export/')
on conflict (slug) do nothing;

create or replace function public.apply_wahapedia_aos_snapshot(p_source_updated_at timestamptz, p_rows jsonb)
returns jsonb language plpgsql security invoker set search_path = '' as $$
declare
  v_source uuid;
  v_game uuid;
  v_faction uuid;
  v_miniature uuid;
  v_checksum text;
  v_new_checksum text;
  v_count integer;
  v_existing integer;
  v_inserted integer := 0;
  v_updated integer := 0;
  v_retired integer := 0;
  v_run uuid;
  r record;
begin
  perform pg_catalog.pg_advisory_xact_lock(682014201);
  select id, last_checksum into strict v_source, v_checksum
    from public.catalog_sources where slug = 'wahapedia-aos4';
  select id into strict v_game from public.games where slug = 'age-of-sigmar';
  if p_source_updated_at is null then raise exception 'Missing source timestamp'; end if;
  v_new_checksum := to_char(p_source_updated_at at time zone 'UTC', 'YYYY-MM-DD"T"HH24:MI:SS"Z"');
  if v_checksum is not null and v_checksum::timestamptz >= p_source_updated_at then
    insert into public.catalog_sync_runs(source_id, finished_at, status, checksum_before, checksum_after)
      values (v_source, now(), 'skipped', v_checksum, v_checksum);
    return jsonb_build_object('status', 'unchanged');
  end if;
  if p_rows is null or jsonb_typeof(p_rows) <> 'array' then raise exception 'Invalid snapshot'; end if;
  select count(*) into v_count from jsonb_to_recordset(p_rows) as t(is_virtual boolean) where not t.is_virtual;
  select count(*) into v_existing from public.catalog_miniatures
    where source_id = v_source and game_id = v_game and status = 'active';
  if v_count < 1 or (v_existing > 0 and v_count < v_existing * 0.5) then
    raise exception 'Empty or unexpectedly small snapshot: %', v_count;
  end if;
  insert into public.catalog_sync_runs(source_id, status, checksum_before, checksum_after)
    values (v_source, 'running', v_checksum, v_new_checksum) returning id into v_run;

  for r in select * from jsonb_to_recordset(p_rows) as t(
    external_id text, name_en text, faction_external_id text, faction_name text, faction_url text,
    source_external_id text, role text, is_virtual boolean, warscroll_url text, stats jsonb
  ) where not t.is_virtual
  loop
    -- Stable slugs scoped by upstream faction ID, not translated names.
    insert into public.factions(game_id, slug, name_en)
      values(v_game, 'wahapedia-' || lower(r.faction_external_id), r.faction_name)
      on conflict (game_id, slug) do update set name_en = excluded.name_en
      returning id into v_faction;
    select catalog_miniature_id into v_miniature
      from public.catalog_external_ids where source_id = v_source and external_id = r.external_id;
    if v_miniature is null then
      insert into public.catalog_miniatures(game_id, faction_id, source_id, name_en, kind, status, last_synced_at)
        values(v_game, v_faction, v_source, r.name_en,
          case when r.role = 'Regiment of Renown' then 'other' else 'unit' end,
          'active', now())
        returning id into v_miniature;
      insert into public.catalog_external_ids(catalog_miniature_id, source_id, external_id)
        values(v_miniature, v_source, r.external_id);
      v_inserted := v_inserted + 1;
    else
      -- Do not overwrite another provider's catalog record or local translations.
      update public.catalog_miniatures set name_en = r.name_en, faction_id = v_faction,
        kind = case when r.role = 'Regiment of Renown' then 'other' else 'unit' end,
        status = 'active', last_synced_at = now()
        where id = v_miniature and source_id = v_source and game_id = v_game;
      v_updated := v_updated + 1;
    end if;
    update public.catalog_external_ids set source_metadata = jsonb_build_object(
      'role', r.role, 'source_external_id', r.source_external_id,
      'stats', coalesce(r.stats, '{}'::jsonb), 'source_updated_at', v_new_checksum
    ) where source_id = v_source and external_id = r.external_id;

    update public.catalog_assets set external_url = r.warscroll_url, is_available = true
      where catalog_miniature_id = v_miniature and source_id = v_source
        and variant_id is null and kind = 'external_link' and locale = 'en';
    if not found then
      insert into public.catalog_assets(catalog_miniature_id, kind, locale, external_url, source_id)
        values(v_miniature, 'external_link', 'en', r.warscroll_url, v_source);
    end if;
  end loop;

  -- Never delete a catalog UUID referenced by collections or painting recipes.
  update public.catalog_miniatures m set status = 'retired', last_synced_at = now()
    where m.source_id = v_source and m.game_id = v_game and m.status = 'active'
      and exists (select 1 from public.catalog_external_ids e where e.source_id = v_source
        and e.catalog_miniature_id = m.id and not exists (
          select 1 from jsonb_to_recordset(p_rows) as t(external_id text, is_virtual boolean)
            where t.external_id = e.external_id and not t.is_virtual
        ));
  get diagnostics v_retired = row_count;
  update public.catalog_sources set last_checksum = v_new_checksum, last_success_at = now()
    where id = v_source;
  update public.games set rules_edition = '4' where id = v_game and rules_edition is null;
  update public.catalog_sync_runs set status = 'succeeded', finished_at = now(),
    inserted = v_inserted, updated = v_updated, retired = v_retired where id = v_run;
  return jsonb_build_object('status','synced','records',v_count,'inserted',v_inserted,'updated',v_updated,'retired',v_retired);
end;
$$;
revoke all on function public.apply_wahapedia_aos_snapshot(timestamptz,jsonb) from public, anon, authenticated;
grant execute on function public.apply_wahapedia_aos_snapshot(timestamptz,jsonb) to service_role;
grant select, insert, update on public.games, public.factions, public.catalog_sources, public.catalog_miniatures,
  public.catalog_external_ids, public.catalog_assets, public.catalog_sync_runs to service_role;
