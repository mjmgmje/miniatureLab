-- MiniatureLab fase 4: colección, miniaturas personalizadas y proyectos.
-- No importa Wahapedia, BSData, warhammer.com ni catálogos de pinturas.
-- No siembra miniaturas de catálogo.

alter table public.user_miniatures
  add column if not exists custom_scheme text;

alter table public.miniature_photos
  alter column user_miniature_id drop not null;

alter table public.miniature_photos
  add column if not exists project_id uuid references public.projects (id) on delete cascade;

alter table public.miniature_photos
  drop constraint if exists miniature_photos_target;

alter table public.miniature_photos
  add constraint miniature_photos_target check (
    user_miniature_id is not null or project_id is not null
  );

create index if not exists miniature_photos_project_idx
  on public.miniature_photos (user_id, project_id);

create or replace function public.owns_project(project_id uuid)
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select exists (
    select 1
    from public.projects as project
    where project.id = project_id
      and project.user_id = (select auth.uid())
  );
$$;

revoke all on function public.owns_project(uuid) from public;
grant execute on function public.owns_project(uuid) to authenticated;

drop policy if exists miniature_photos_own on public.miniature_photos;

create policy miniature_photos_own
  on public.miniature_photos for all to authenticated
  using (user_id = (select auth.uid()) and public.is_authorized())
  with check (
    user_id = (select auth.uid())
    and public.is_authorized()
    and (
      (user_miniature_id is not null and public.owns_user_miniature(user_miniature_id))
      or (project_id is not null and public.owns_project(project_id))
    )
  );

-- Las fichas personalizadas pueden ser imagen o PDF aportado por el usuario.
update storage.buckets
set allowed_mime_types = array[
  'image/jpeg',
  'image/png',
  'image/webp',
  'application/pdf'
]
where id = 'user-private';
