-- Read-only view respects the existing authenticated catalog RLS policies.
create or replace view public.catalog_browse
with (security_invoker = true) as
select m.id, m.name_en, m.name_es, m.game_id, m.faction_id,
       g.name_en as game_name_en, g.name_es as game_name_es,
       f.name_en as faction_name_en, f.name_es as faction_name_es,
       concat_ws(' ', m.name_en, m.name_es, g.name_en, g.name_es, f.name_en, f.name_es) as search_text
from public.catalog_miniatures m
join public.games g on g.id = m.game_id
left join public.factions f on f.id = m.faction_id
where m.status = 'active';

revoke all on public.catalog_browse from public, anon;
grant select on public.catalog_browse to authenticated;

create index if not exists catalog_active_name_id_idx
  on public.catalog_miniatures (name_en, id) where status = 'active';
create index if not exists catalog_active_game_name_id_idx
  on public.catalog_miniatures (game_id, name_en, id) where status = 'active';
create index if not exists catalog_active_faction_name_id_idx
  on public.catalog_miniatures (faction_id, name_en, id) where status = 'active';

-- Optional smaller list images, in the same private reference bucket.
-- Existing original paths and AI consumers remain unchanged.
alter table public.catalog_assets add column if not exists thumbnail_path text;
