-- MiniatureLab fase 2: modelo revisado.
-- No importa Wahapedia, BSData ni catálogos de pinturas.
-- No siembra miniaturas, facciones ni pinturas.

create extension if not exists pgcrypto;
create extension if not exists pg_trgm;

create or replace function public.set_updated_at()
returns trigger
language plpgsql
set search_path = ''
as $$
begin
  new.updated_at = now();
  return new;
end;
$$;

-- Catálogo común ------------------------------------------------------------

create table public.games (
  id uuid primary key default gen_random_uuid(),
  slug text not null unique,
  name_es text not null,
  name_en text not null,
  is_active boolean not null default false,
  rules_edition text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table public.factions (
  id uuid primary key default gen_random_uuid(),
  game_id uuid not null references public.games (id) on delete restrict,
  slug text not null,
  name_es text,
  name_en text not null,
  is_active boolean not null default true,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  unique (game_id, slug)
);

create table public.catalog_sources (
  id uuid primary key default gen_random_uuid(),
  slug text not null unique,
  name text not null,
  kind text not null check (kind in ('manual', 'user_csv', 'provider')),
  homepage_url text,
  last_success_at timestamptz,
  last_checksum text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table public.catalog_miniatures (
  id uuid primary key default gen_random_uuid(),
  game_id uuid not null references public.games (id) on delete restrict,
  faction_id uuid references public.factions (id) on delete restrict,
  source_id uuid references public.catalog_sources (id) on delete restrict,
  name_en text not null,
  name_es text,
  aliases text[] not null default '{}',
  kind text not null check (kind in ('unit', 'model', 'other')),
  status text not null default 'active' check (status in ('active', 'retired')),
  last_synced_at timestamptz,
  notes text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table public.catalog_external_ids (
  catalog_miniature_id uuid not null references public.catalog_miniatures (id) on delete cascade,
  source_id uuid not null references public.catalog_sources (id) on delete restrict,
  external_id text not null,
  created_at timestamptz not null default now(),
  primary key (catalog_miniature_id, source_id),
  unique (source_id, external_id)
);

create table public.miniature_variants (
  id uuid primary key default gen_random_uuid(),
  catalog_miniature_id uuid not null references public.catalog_miniatures (id) on delete cascade,
  name_es text,
  name_en text not null,
  model_count integer check (model_count is null or model_count > 0),
  notes text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table public.catalog_assets (
  id uuid primary key default gen_random_uuid(),
  catalog_miniature_id uuid references public.catalog_miniatures (id) on delete cascade,
  variant_id uuid references public.miniature_variants (id) on delete cascade,
  kind text not null check (kind in ('reference_image', 'rulesheet', 'external_link')),
  locale text check (locale is null or locale in ('es', 'en')),
  storage_path text,
  external_url text,
  source_id uuid references public.catalog_sources (id) on delete restrict,
  is_available boolean not null default true,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  constraint catalog_assets_target check (
    catalog_miniature_id is not null or variant_id is not null
  ),
  constraint catalog_assets_location check (
    storage_path is not null or external_url is not null
  )
);

create table public.catalog_sync_runs (
  id uuid primary key default gen_random_uuid(),
  source_id uuid not null references public.catalog_sources (id) on delete restrict,
  started_at timestamptz not null default now(),
  finished_at timestamptz,
  status text not null check (status in ('running', 'succeeded', 'failed', 'skipped')),
  inserted integer not null default 0,
  updated integer not null default 0,
  retired integer not null default 0,
  error_message text,
  checksum_before text,
  checksum_after text,
  created_at timestamptz not null default now()
);

-- Autorización y perfil -----------------------------------------------------

create table public.allowed_users (
  id uuid primary key default gen_random_uuid(),
  email text not null,
  auth_user_id uuid unique references auth.users (id) on delete set null,
  is_active boolean not null default true,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  constraint allowed_users_email_normalized check (email = lower(email)),
  constraint allowed_users_email_unique unique (email)
);

create table public.profiles (
  id uuid primary key references auth.users (id) on delete cascade,
  display_name text,
  locale text not null default 'es' check (locale in ('es', 'en')),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

-- Datos privados ------------------------------------------------------------

create table public.projects (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references public.profiles (id) on delete cascade,
  name text not null,
  description text,
  cover_photo_id uuid,
  game_id uuid references public.games (id) on delete set null,
  faction_id uuid references public.factions (id) on delete set null,
  shared_recipe_id uuid,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table public.user_miniatures (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references public.profiles (id) on delete cascade,
  catalog_miniature_id uuid references public.catalog_miniatures (id) on delete set null,
  variant_id uuid references public.miniature_variants (id) on delete set null,
  custom_name text,
  custom_game_label text,
  custom_description text,
  custom_image_path text,
  custom_rulesheet_path text,
  snapshot_name text,
  snapshot_faction text,
  project_id uuid references public.projects (id) on delete set null,
  status text not null default 'unassembled'
    check (status in ('unassembled', 'assembled', 'primed', 'painting', 'finished')),
  selected_recipe_id uuid,
  started_on date,
  finished_on date,
  notes text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  constraint user_miniatures_identity check (
    catalog_miniature_id is not null
    or (custom_name is not null and length(trim(custom_name)) > 0)
  )
);

create table public.paint_brands (
  id uuid primary key default gen_random_uuid(),
  slug text not null unique,
  name text not null,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table public.paint_ranges (
  id uuid primary key default gen_random_uuid(),
  brand_id uuid not null references public.paint_brands (id) on delete restrict,
  slug text not null,
  name text not null,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  unique (brand_id, slug)
);

create table public.paints (
  id uuid primary key default gen_random_uuid(),
  brand_id uuid not null references public.paint_brands (id) on delete restrict,
  range_id uuid references public.paint_ranges (id) on delete restrict,
  name text not null,
  reference text,
  paint_type text,
  hex_approx text check (hex_approx is null or hex_approx ~ '^#[0-9A-Fa-f]{6}$'),
  source_note text,
  is_manual boolean not null default false,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table public.user_paints (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references public.profiles (id) on delete cascade,
  paint_id uuid references public.paints (id) on delete set null,
  manual_brand text,
  manual_name text,
  manual_reference text,
  status text not null default 'available'
    check (status in ('available', 'empty', 'wishlist')),
  notes text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  constraint user_paints_catalog_or_manual check (
    paint_id is not null
    or (manual_name is not null and length(trim(manual_name)) > 0)
  )
);

create table public.painting_schemes (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references public.profiles (id) on delete cascade,
  user_miniature_id uuid not null references public.user_miniatures (id) on delete cascade,
  kind text not null check (kind in ('classic', 'alt1', 'alt2', 'creative')),
  name text not null,
  description text,
  style text,
  difficulty text,
  palette_json jsonb not null default '[]'::jsonb,
  missing_paints_json jsonb not null default '[]'::jsonb,
  summary text,
  classic_is_interpretation boolean not null default false,
  preview_path text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table public.painting_recipes (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references public.profiles (id) on delete cascade,
  user_miniature_id uuid not null references public.user_miniatures (id) on delete cascade,
  scheme_id uuid references public.painting_schemes (id) on delete set null,
  current_version_id uuid,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table public.recipe_versions (
  id uuid primary key default gen_random_uuid(),
  recipe_id uuid not null references public.painting_recipes (id) on delete cascade,
  user_id uuid not null references public.profiles (id) on delete cascade,
  version_number integer not null check (version_number > 0),
  notes text,
  created_at timestamptz not null default now(),
  unique (recipe_id, version_number)
);

create table public.recipe_zones (
  id uuid primary key default gen_random_uuid(),
  recipe_version_id uuid not null references public.recipe_versions (id) on delete cascade,
  user_id uuid not null references public.profiles (id) on delete cascade,
  name text not null,
  sort_order integer not null default 0,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table public.recipe_steps (
  id uuid primary key default gen_random_uuid(),
  recipe_zone_id uuid not null references public.recipe_zones (id) on delete cascade,
  user_id uuid not null references public.profiles (id) on delete cascade,
  name text not null,
  technique text,
  sort_order integer not null default 0,
  dilution text,
  layer_count integer check (layer_count is null or layer_count > 0),
  instructions text,
  target_areas text,
  approx_color text check (approx_color is null or approx_color ~ '^#[0-9A-Fa-f]{6}$'),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table public.recipe_step_paints (
  id uuid primary key default gen_random_uuid(),
  recipe_step_id uuid not null references public.recipe_steps (id) on delete cascade,
  user_id uuid not null references public.profiles (id) on delete cascade,
  paint_id uuid references public.paints (id) on delete set null,
  manual_paint_label text,
  parts numeric(8, 3) check (parts is null or parts > 0),
  role text,
  created_at timestamptz not null default now(),
  constraint recipe_step_paints_identity check (
    paint_id is not null
    or (manual_paint_label is not null and length(trim(manual_paint_label)) > 0)
  )
);

create table public.user_step_progress (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references public.profiles (id) on delete cascade,
  recipe_step_id uuid not null references public.recipe_steps (id) on delete cascade,
  recipe_version_id uuid not null references public.recipe_versions (id) on delete cascade,
  is_done boolean not null default false,
  notes text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  unique (user_id, recipe_step_id, recipe_version_id)
);

create table public.miniature_photos (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references public.profiles (id) on delete cascade,
  user_miniature_id uuid not null references public.user_miniatures (id) on delete cascade,
  recipe_step_id uuid references public.recipe_steps (id) on delete set null,
  storage_path text not null,
  taken_at timestamptz,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table public.ai_conversations (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references public.profiles (id) on delete cascade,
  user_miniature_id uuid not null references public.user_miniatures (id) on delete cascade,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  unique (user_miniature_id)
);

create table public.ai_messages (
  id uuid primary key default gen_random_uuid(),
  conversation_id uuid not null references public.ai_conversations (id) on delete cascade,
  user_id uuid not null references public.profiles (id) on delete cascade,
  role text not null check (role in ('user', 'assistant', 'system')),
  content text not null,
  created_at timestamptz not null default now()
);

create table public.ai_usage (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references public.profiles (id) on delete cascade,
  function_name text not null,
  input_tokens integer not null default 0 check (input_tokens >= 0),
  output_tokens integer not null default 0 check (output_tokens >= 0),
  estimated_cost_usd numeric(12, 6),
  created_at timestamptz not null default now()
);

alter table public.projects
  add constraint projects_cover_photo_fk
  foreign key (cover_photo_id) references public.miniature_photos (id) on delete set null;

alter table public.projects
  add constraint projects_shared_recipe_fk
  foreign key (shared_recipe_id) references public.painting_recipes (id) on delete set null;

alter table public.user_miniatures
  add constraint user_miniatures_selected_recipe_fk
  foreign key (selected_recipe_id) references public.painting_recipes (id) on delete set null;

alter table public.painting_recipes
  add constraint painting_recipes_current_version_fk
  foreign key (current_version_id) references public.recipe_versions (id) on delete set null;

-- Índices -------------------------------------------------------------------

create index factions_game_id_idx on public.factions (game_id);
create index catalog_miniatures_search_idx
  on public.catalog_miniatures (game_id, faction_id, status);
create index catalog_miniatures_name_en_trgm_idx
  on public.catalog_miniatures using gin (name_en gin_trgm_ops);
create index catalog_miniatures_name_es_trgm_idx
  on public.catalog_miniatures using gin (name_es gin_trgm_ops);
create index catalog_miniatures_aliases_idx
  on public.catalog_miniatures using gin (aliases);
create index miniature_variants_catalog_idx
  on public.miniature_variants (catalog_miniature_id);
create index catalog_assets_miniature_idx
  on public.catalog_assets (catalog_miniature_id, kind, locale);
create index catalog_sync_runs_source_started_idx
  on public.catalog_sync_runs (source_id, started_at desc);
create index projects_user_id_idx on public.projects (user_id);
create index user_miniatures_collection_idx
  on public.user_miniatures (user_id, status, project_id, updated_at desc);
create index user_paints_inventory_idx
  on public.user_paints (user_id, status);
create index painting_schemes_miniature_idx
  on public.painting_schemes (user_miniature_id, kind);
create index painting_recipes_miniature_idx
  on public.painting_recipes (user_miniature_id);
create index recipe_versions_recipe_idx
  on public.recipe_versions (recipe_id, version_number desc);
create index recipe_zones_version_idx
  on public.recipe_zones (recipe_version_id, sort_order);
create index recipe_steps_zone_idx
  on public.recipe_steps (recipe_zone_id, sort_order);
create index user_step_progress_user_idx
  on public.user_step_progress (user_id, recipe_version_id);
create index miniature_photos_user_idx
  on public.miniature_photos (user_id, user_miniature_id);
create index ai_messages_conversation_idx
  on public.ai_messages (conversation_id, created_at);
create index ai_usage_user_created_idx
  on public.ai_usage (user_id, created_at desc);

-- updated_at ----------------------------------------------------------------

do $$
declare
  table_name text;
begin
  foreach table_name in array array[
    'games',
    'factions',
    'catalog_sources',
    'catalog_miniatures',
    'miniature_variants',
    'catalog_assets',
    'allowed_users',
    'profiles',
    'projects',
    'user_miniatures',
    'paint_brands',
    'paint_ranges',
    'paints',
    'user_paints',
    'painting_schemes',
    'painting_recipes',
    'recipe_zones',
    'recipe_steps',
    'user_step_progress',
    'miniature_photos',
    'ai_conversations'
  ]
  loop
    execute format(
      'create trigger %I before update on public.%I
       for each row execute procedure public.set_updated_at()',
      table_name || '_set_updated_at',
      table_name
    );
  end loop;
end;
$$;

-- Semilla mínima: juegos del brief y el único email autorizado.
-- Age of Sigmar queda activo; el resto, preparado e inactivo.
-- No se insertan facciones, miniaturas ni pinturas.

insert into public.games (slug, name_es, name_en, is_active, rules_edition)
values
  ('age-of-sigmar', 'Age of Sigmar', 'Age of Sigmar', true, null),
  ('warhammer-40000', 'Warhammer 40.000', 'Warhammer 40,000', false, null),
  ('warhammer-underworlds', 'Warhammer Underworlds', 'Warhammer Underworlds', false, null),
  ('kill-team', 'Kill Team', 'Kill Team', false, null),
  ('warcry', 'Warcry', 'Warcry', false, null),
  ('the-old-world', 'The Old World', 'The Old World', false, null);

insert into public.allowed_users (email, is_active)
values ('mbellidolama@gmail.com', true);
