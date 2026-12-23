-- Reuse the private reference bucket; keep existing Miniset assets.
insert into public.catalog_sources (slug, name, kind, homepage_url)
values ('warhammer-aos', 'Warhammer.com (AoS reference photos)', 'provider', 'https://www.warhammer.com')
on conflict (slug) do nothing;

alter table public.catalog_assets
  add column if not exists source_page_url text,
  add column if not exists source_image_url text,
  add column if not exists rights_note text;

create or replace function public.add_warhammer_reference(
  p_miniature uuid, p_storage_path text, p_page_url text,
  p_image_url text, p_rights_note text
) returns boolean language plpgsql security invoker set search_path = ''
as $$
declare source_uuid uuid;
begin
  if p_storage_path is null or p_storage_path !~ '^warhammer/[a-z0-9-]+[.]webp$'
    or p_page_url is null or p_page_url !~ '^https://www[.]warhammer[.]com/en-GB/shop/[A-Za-z0-9:-]+$'
    or p_image_url is null or p_image_url !~ '^https://www[.]warhammer[.]com/app/resources/catalog/product/920x950/[0-9]{11}_[A-Za-z0-9_.-]+[.](jpg|jpeg|png|webp)$'
    or p_storage_path <> 'warhammer/' || replace(lower(split_part(p_page_url, '/', 6)), ':', '-') || '.webp'
    or p_rights_note is null or length(trim(p_rights_note)) < 3
  then raise exception 'Invalid reference metadata'; end if;
  perform pg_catalog.pg_advisory_xact_lock(pg_catalog.hashtextextended(p_miniature::text, 0));
  if not exists (
    select 1 from public.catalog_miniatures m join public.catalog_sources s on s.id=m.source_id
    where m.id=p_miniature and m.status='active' and s.slug='wahapedia-aos4'
  ) then raise exception 'Not an active Wahapedia miniature'; end if;
  if exists (select 1 from public.catalog_assets
    where catalog_miniature_id=p_miniature and kind='reference_image' and is_available)
  then return false; end if;
  if not exists (select 1 from storage.objects where bucket_id='catalog-reference' and name=p_storage_path)
  then raise exception 'Reference image missing in storage'; end if;
  select id into strict source_uuid from public.catalog_sources where slug='warhammer-aos';
  insert into public.catalog_assets
    (catalog_miniature_id, kind, storage_path, source_id, source_page_url, source_image_url, rights_note)
  values (p_miniature, 'reference_image', p_storage_path, source_uuid, p_page_url, p_image_url, p_rights_note);
  return true;
end;
$$;
revoke all on function public.add_warhammer_reference(uuid,text,text,text,text) from public, anon, authenticated;
grant execute on function public.add_warhammer_reference(uuid,text,text,text,text) to service_role;
