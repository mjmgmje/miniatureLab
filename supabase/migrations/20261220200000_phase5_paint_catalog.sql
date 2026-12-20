-- MiniatureLab: identificadores estables para el catálogo sincronizado de pinturas.
-- El contenido real se carga después con supabase/seed/paint-catalog.sql.

alter table public.paints
  add column if not exists source_slug text;

alter table public.paints
  add column if not exists external_id text;

create unique index if not exists paints_source_external_uidx
  on public.paints (source_slug, external_id);

create unique index if not exists user_paints_user_catalog_uidx
  on public.user_paints (user_id, paint_id)
  where paint_id is not null;
