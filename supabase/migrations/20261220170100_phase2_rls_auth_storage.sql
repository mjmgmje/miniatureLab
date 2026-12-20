-- MiniatureLab fase 2: allowlist de backend, RLS y Storage privado.

create or replace function public.is_authorized()
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select exists (
    select 1
    from public.allowed_users as allowed
    where allowed.is_active = true
      and (
        allowed.auth_user_id = (select auth.uid())
        or allowed.email = lower(coalesce((select auth.jwt() ->> 'email'), ''))
      )
  );
$$;

create or replace function public.owns_user_miniature(miniature_id uuid)
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select exists (
    select 1
    from public.user_miniatures as miniature
    where miniature.id = miniature_id
      and miniature.user_id = (select auth.uid())
  );
$$;

create or replace function public.hook_restrict_signup_by_allowlist(event jsonb)
returns jsonb
language plpgsql
stable
security definer
set search_path = ''
as $$
declare
  signup_email text;
begin
  signup_email := lower(coalesce(event -> 'user' ->> 'email', ''));

  if exists (
    select 1
    from public.allowed_users as allowed
    where allowed.is_active = true
      and allowed.email = signup_email
  ) then
    return '{}'::jsonb;
  end if;

  return jsonb_build_object(
    'error',
    jsonb_build_object(
      'http_code', 403,
      'message', 'Esta cuenta no está autorizada en MiniatureLab.'
    )
  );
end;
$$;

create or replace function public.enforce_allowlist_before_signup()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  if not exists (
    select 1
    from public.allowed_users as allowed
    where allowed.is_active = true
      and allowed.email = lower(coalesce(new.email, ''))
  ) then
    raise exception 'Esta cuenta no está autorizada en MiniatureLab.'
      using errcode = '42501';
  end if;

  return new;
end;
$$;

create or replace function public.handle_authorized_user()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  update public.allowed_users
  set auth_user_id = new.id
  where email = lower(coalesce(new.email, ''))
    and is_active = true;

  insert into public.profiles (id, display_name, locale)
  values (
    new.id,
    nullif(trim(coalesce(new.raw_user_meta_data ->> 'full_name', '')), ''),
    'es'
  )
  on conflict (id) do nothing;

  return new;
end;
$$;

create or replace function public.ensure_own_profile()
returns public.profiles
language plpgsql
security definer
set search_path = ''
as $$
declare
  current_id uuid := (select auth.uid());
  current_email text := lower(coalesce((select auth.jwt() ->> 'email'), ''));
  profile public.profiles;
begin
  if current_id is null or not public.is_authorized() then
    raise exception 'No autorizado' using errcode = '42501';
  end if;

  update public.allowed_users
  set auth_user_id = current_id
  where email = current_email
    and is_active = true
    and (auth_user_id is null or auth_user_id = current_id);

  insert into public.profiles (id, locale)
  values (current_id, 'es')
  on conflict (id) do nothing;

  select * into profile
  from public.profiles
  where id = current_id;

  return profile;
end;
$$;

create or replace function public.delete_own_account()
returns void
language plpgsql
security definer
set search_path = ''
as $$
declare
  current_id uuid := (select auth.uid());
begin
  if current_id is null or not public.is_authorized() then
    raise exception 'No autorizado' using errcode = '42501';
  end if;

  delete from storage.objects
  where bucket_id = 'user-private'
    and (storage.foldername(name))[1] = current_id::text;

  update public.allowed_users
  set auth_user_id = null
  where auth_user_id = current_id;

  delete from auth.users
  where id = current_id;
end;
$$;

drop trigger if exists miniaturelab_enforce_allowlist on auth.users;
create trigger miniaturelab_enforce_allowlist
  before insert on auth.users
  for each row
  execute procedure public.enforce_allowlist_before_signup();

drop trigger if exists miniaturelab_handle_authorized_user on auth.users;
create trigger miniaturelab_handle_authorized_user
  after insert on auth.users
  for each row
  execute procedure public.handle_authorized_user();

-- Privilegios ---------------------------------------------------------------

revoke all on function public.is_authorized() from public;
revoke all on function public.owns_user_miniature(uuid) from public;
revoke all on function public.ensure_own_profile() from public;
revoke all on function public.delete_own_account() from public;
revoke all on function public.hook_restrict_signup_by_allowlist(jsonb) from public;
revoke all on function public.enforce_allowlist_before_signup() from public;
revoke all on function public.handle_authorized_user() from public;

grant execute on function public.is_authorized() to authenticated, anon;
grant execute on function public.owns_user_miniature(uuid) to authenticated;
grant execute on function public.ensure_own_profile() to authenticated;
grant execute on function public.delete_own_account() to authenticated;
grant execute on function public.hook_restrict_signup_by_allowlist(jsonb) to supabase_auth_admin;

revoke execute on function public.hook_restrict_signup_by_allowlist(jsonb)
  from authenticated, anon, public;

-- RLS -----------------------------------------------------------------------

alter table public.games enable row level security;
alter table public.factions enable row level security;
alter table public.catalog_sources enable row level security;
alter table public.catalog_miniatures enable row level security;
alter table public.catalog_external_ids enable row level security;
alter table public.miniature_variants enable row level security;
alter table public.catalog_assets enable row level security;
alter table public.catalog_sync_runs enable row level security;
alter table public.allowed_users enable row level security;
alter table public.profiles enable row level security;
alter table public.projects enable row level security;
alter table public.user_miniatures enable row level security;
alter table public.paint_brands enable row level security;
alter table public.paint_ranges enable row level security;
alter table public.paints enable row level security;
alter table public.user_paints enable row level security;
alter table public.painting_schemes enable row level security;
alter table public.painting_recipes enable row level security;
alter table public.recipe_versions enable row level security;
alter table public.recipe_zones enable row level security;
alter table public.recipe_steps enable row level security;
alter table public.recipe_step_paints enable row level security;
alter table public.user_step_progress enable row level security;
alter table public.miniature_photos enable row level security;
alter table public.ai_conversations enable row level security;
alter table public.ai_messages enable row level security;
alter table public.ai_usage enable row level security;

revoke all on table public.allowed_users from anon, authenticated;
revoke all on table public.catalog_sync_runs from anon, authenticated;

grant select on table
  public.games,
  public.factions,
  public.catalog_sources,
  public.catalog_miniatures,
  public.catalog_external_ids,
  public.miniature_variants,
  public.catalog_assets,
  public.paint_brands,
  public.paint_ranges,
  public.paints
to authenticated;

grant select, insert, update, delete on table
  public.profiles,
  public.projects,
  public.user_miniatures,
  public.user_paints,
  public.painting_schemes,
  public.painting_recipes,
  public.recipe_versions,
  public.recipe_zones,
  public.recipe_steps,
  public.recipe_step_paints,
  public.user_step_progress,
  public.miniature_photos,
  public.ai_conversations,
  public.ai_messages
to authenticated;

grant select on table public.ai_usage to authenticated;

create policy games_read_authorized
  on public.games for select to authenticated
  using (public.is_authorized());

create policy factions_read_authorized
  on public.factions for select to authenticated
  using (public.is_authorized());

create policy catalog_sources_read_authorized
  on public.catalog_sources for select to authenticated
  using (public.is_authorized());

create policy catalog_miniatures_read_authorized
  on public.catalog_miniatures for select to authenticated
  using (public.is_authorized());

create policy catalog_external_ids_read_authorized
  on public.catalog_external_ids for select to authenticated
  using (public.is_authorized());

create policy miniature_variants_read_authorized
  on public.miniature_variants for select to authenticated
  using (public.is_authorized());

create policy catalog_assets_read_authorized
  on public.catalog_assets for select to authenticated
  using (public.is_authorized());

create policy paint_brands_read_authorized
  on public.paint_brands for select to authenticated
  using (public.is_authorized());

create policy paint_ranges_read_authorized
  on public.paint_ranges for select to authenticated
  using (public.is_authorized());

create policy paints_read_authorized
  on public.paints for select to authenticated
  using (public.is_authorized());

create policy profiles_select_own
  on public.profiles for select to authenticated
  using (id = (select auth.uid()) and public.is_authorized());

create policy profiles_update_own
  on public.profiles for update to authenticated
  using (id = (select auth.uid()) and public.is_authorized())
  with check (id = (select auth.uid()) and public.is_authorized());

create policy projects_own
  on public.projects for all to authenticated
  using (user_id = (select auth.uid()) and public.is_authorized())
  with check (user_id = (select auth.uid()) and public.is_authorized());

create policy user_miniatures_own
  on public.user_miniatures for all to authenticated
  using (user_id = (select auth.uid()) and public.is_authorized())
  with check (user_id = (select auth.uid()) and public.is_authorized());

create policy user_paints_own
  on public.user_paints for all to authenticated
  using (user_id = (select auth.uid()) and public.is_authorized())
  with check (user_id = (select auth.uid()) and public.is_authorized());

create policy painting_schemes_own
  on public.painting_schemes for all to authenticated
  using (user_id = (select auth.uid()) and public.is_authorized())
  with check (
    user_id = (select auth.uid())
    and public.is_authorized()
    and public.owns_user_miniature(user_miniature_id)
  );

create policy painting_recipes_own
  on public.painting_recipes for all to authenticated
  using (user_id = (select auth.uid()) and public.is_authorized())
  with check (
    user_id = (select auth.uid())
    and public.is_authorized()
    and public.owns_user_miniature(user_miniature_id)
  );

create policy recipe_versions_own
  on public.recipe_versions for all to authenticated
  using (user_id = (select auth.uid()) and public.is_authorized())
  with check (user_id = (select auth.uid()) and public.is_authorized());

create policy recipe_zones_own
  on public.recipe_zones for all to authenticated
  using (user_id = (select auth.uid()) and public.is_authorized())
  with check (user_id = (select auth.uid()) and public.is_authorized());

create policy recipe_steps_own
  on public.recipe_steps for all to authenticated
  using (user_id = (select auth.uid()) and public.is_authorized())
  with check (user_id = (select auth.uid()) and public.is_authorized());

create policy recipe_step_paints_own
  on public.recipe_step_paints for all to authenticated
  using (user_id = (select auth.uid()) and public.is_authorized())
  with check (user_id = (select auth.uid()) and public.is_authorized());

create policy user_step_progress_own
  on public.user_step_progress for all to authenticated
  using (user_id = (select auth.uid()) and public.is_authorized())
  with check (user_id = (select auth.uid()) and public.is_authorized());

create policy miniature_photos_own
  on public.miniature_photos for all to authenticated
  using (user_id = (select auth.uid()) and public.is_authorized())
  with check (
    user_id = (select auth.uid())
    and public.is_authorized()
    and public.owns_user_miniature(user_miniature_id)
  );

create policy ai_conversations_own
  on public.ai_conversations for all to authenticated
  using (user_id = (select auth.uid()) and public.is_authorized())
  with check (
    user_id = (select auth.uid())
    and public.is_authorized()
    and public.owns_user_miniature(user_miniature_id)
  );

create policy ai_messages_own
  on public.ai_messages for all to authenticated
  using (user_id = (select auth.uid()) and public.is_authorized())
  with check (user_id = (select auth.uid()) and public.is_authorized());

create policy ai_usage_select_own
  on public.ai_usage for select to authenticated
  using (user_id = (select auth.uid()) and public.is_authorized());

-- Storage privado. El primer segmento de la ruta es el user id. -------------

insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values (
  'user-private',
  'user-private',
  false,
  5242880,
  array['image/jpeg', 'image/png', 'image/webp']
)
on conflict (id) do update
set
  public = false,
  file_size_limit = excluded.file_size_limit,
  allowed_mime_types = excluded.allowed_mime_types;

create policy user_private_select_own
  on storage.objects for select to authenticated
  using (
    bucket_id = 'user-private'
    and public.is_authorized()
    and (storage.foldername(name))[1] = (select auth.uid())::text
  );

create policy user_private_insert_own
  on storage.objects for insert to authenticated
  with check (
    bucket_id = 'user-private'
    and public.is_authorized()
    and (storage.foldername(name))[1] = (select auth.uid())::text
  );

create policy user_private_update_own
  on storage.objects for update to authenticated
  using (
    bucket_id = 'user-private'
    and public.is_authorized()
    and (storage.foldername(name))[1] = (select auth.uid())::text
  )
  with check (
    bucket_id = 'user-private'
    and public.is_authorized()
    and (storage.foldername(name))[1] = (select auth.uid())::text
  );

create policy user_private_delete_own
  on storage.objects for delete to authenticated
  using (
    bucket_id = 'user-private'
    and public.is_authorized()
    and (storage.foldername(name))[1] = (select auth.uid())::text
  );
