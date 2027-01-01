-- Keep catalog access governed by existing authenticated RLS policies.
create or replace view public.paint_catalog_browse with (security_invoker = true) as
select p.id, p.name, p.reference, p.paint_type, p.hex_approx,
       b.name as brand_name, r.name as range_name,
       concat_ws(' ', p.name, b.name, r.name, p.reference) as search_text
from public.paints p
join public.paint_brands b on b.id = p.brand_id
left join public.paint_ranges r on r.id = p.range_id;

create or replace view public.paint_catalog_facets with (security_invoker = true) as
select brand_name, range_name, count(*)::integer as paint_count
from public.paint_catalog_browse
group by brand_name, range_name;

revoke all on public.paint_catalog_browse, public.paint_catalog_facets from public, anon;
grant select on public.paint_catalog_browse, public.paint_catalog_facets to authenticated;

create index if not exists paints_browse_name_idx on public.paints (name, id);
create index if not exists paints_browse_brand_idx on public.paints (brand_id, name, id);
create index if not exists paints_browse_range_idx on public.paints (range_id, name, id);
create index if not exists painting_recipes_scheme_idx on public.painting_recipes (scheme_id);
create index if not exists recipe_step_paints_step_idx on public.recipe_step_paints (recipe_step_id);
