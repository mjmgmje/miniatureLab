import { optionalText } from '@/domain/customMiniature';
import type { ProjectRecord } from '@/domain/project';
import { requireClient, requireUserId } from '@/services/requireClient';
import { createPrivateSignedUrl, uploadPrivateFile } from '@/services/storageService';
import { throwIfError } from '@/services/supabaseError';
import { firstRelation } from '@/services/supabaseRelations';

interface NestedGame {
  name_es: string;
  name_en: string;
}

interface NestedFaction {
  name_es: string | null;
  name_en: string;
}

interface NestedPhoto {
  id: string;
  storage_path: string;
}

interface ProjectRow {
  id: string;
  user_id: string;
  name: string;
  description: string | null;
  cover_photo_id: string | null;
  game_id: string | null;
  faction_id: string | null;
  created_at: string;
  updated_at: string;
  games: NestedGame | NestedGame[] | null;
  factions: NestedFaction | NestedFaction[] | null;
  miniature_photos: NestedPhoto | NestedPhoto[] | null;
}

const PROJECT_SELECT = `
  id, user_id, name, description, cover_photo_id, game_id, faction_id, created_at, updated_at,
  games ( name_es, name_en ),
  factions ( name_es, name_en ),
  miniature_photos!projects_cover_photo_fk ( id, storage_path )
`;

function mapRow(row: ProjectRow): ProjectRecord {
  const game = firstRelation(row.games);
  const faction = firstRelation(row.factions);
  const cover = firstRelation(row.miniature_photos);
  return {
    id: row.id,
    userId: row.user_id,
    name: row.name,
    description: row.description,
    coverPhotoId: row.cover_photo_id,
    coverStoragePath: cover?.storage_path ?? null,
    gameId: row.game_id,
    factionId: row.faction_id,
    gameNameEs: game?.name_es ?? null,
    gameNameEn: game?.name_en ?? null,
    factionNameEs: faction?.name_es ?? null,
    factionNameEn: faction?.name_en ?? null,
    createdAt: row.created_at,
    updatedAt: row.updated_at,
  };
}

export async function listProjects(): Promise<ProjectRecord[]> {
  const supabase = requireClient();
  const rows: ProjectRow[] = [];
  const pageSize = 500;
  for (let offset = 0; ; offset += pageSize) {
    const { data, error } = await supabase
      .from('projects')
      .select(PROJECT_SELECT)
      .order('updated_at', { ascending: false })
      .order('id')
      .range(offset, offset + pageSize - 1);
    throwIfError(error);
    const page = (data ?? []) as ProjectRow[];
    rows.push(...page);
    if (page.length < pageSize) break;
  }
  return rows.map(mapRow);
}

export async function getProject(id: string): Promise<ProjectRecord | null> {
  const supabase = requireClient();
  const { data, error } = await supabase
    .from('projects')
    .select(PROJECT_SELECT)
    .eq('id', id)
    .maybeSingle();

  throwIfError(error);

  return data ? mapRow(data as ProjectRow) : null;
}

export async function createProject(input: {
  name: string;
  description: string;
  gameId: string | null;
  factionId: string | null;
}): Promise<ProjectRecord> {
  const supabase = requireClient();
  const userId = await requireUserId();
  const { data, error } = await supabase
    .from('projects')
    .insert({
      user_id: userId,
      name: input.name.trim(),
      description: optionalText(input.description),
      game_id: input.gameId,
      faction_id: input.factionId,
    })
    .select(PROJECT_SELECT)
    .single();

  if (error || !data) {
    throw new Error(error?.message ?? 'No se pudo crear el proyecto.');
  }

  return mapRow(data as ProjectRow);
}

export async function updateProject(
  id: string,
  patch: {
    name?: string;
    description?: string | null;
    gameId?: string | null;
    factionId?: string | null;
    coverPhotoId?: string | null;
  },
): Promise<ProjectRecord> {
  const supabase = requireClient();
  const payload: Record<string, string | null> = {};
  if (patch.name !== undefined) {
    payload.name = patch.name.trim();
  }
  if (patch.description !== undefined) {
    payload.description = optionalText(patch.description);
  }
  if (patch.gameId !== undefined) {
    payload.game_id = patch.gameId;
  }
  if (patch.factionId !== undefined) {
    payload.faction_id = patch.factionId;
  }
  if (patch.coverPhotoId !== undefined) {
    payload.cover_photo_id = patch.coverPhotoId;
  }

  const { data, error } = await supabase
    .from('projects')
    .update(payload)
    .eq('id', id)
    .select(PROJECT_SELECT)
    .single();

  if (error || !data) {
    throw new Error(error?.message ?? 'No se pudo actualizar el proyecto.');
  }

  return mapRow(data as ProjectRow);
}

export async function deleteProject(id: string): Promise<void> {
  const supabase = requireClient();
  const { error } = await supabase.from('projects').delete().eq('id', id);
  throwIfError(error);
}

export async function setProjectCover(projectId: string, file: File): Promise<ProjectRecord> {
  const supabase = requireClient();
  const userId = await requireUserId();
  const photoId = crypto.randomUUID();
  const storagePath = await uploadPrivateFile(`projects/${projectId}/${photoId}.jpg`, file);

  const { data: photo, error: photoError } = await supabase
    .from('miniature_photos')
    .insert({
      id: photoId,
      user_id: userId,
      user_miniature_id: null,
      project_id: projectId,
      storage_path: storagePath,
      taken_at: new Date().toISOString(),
    })
    .select('id')
    .single();

  if (photoError || !photo) {
    throw new Error(photoError?.message ?? 'No se pudo guardar la portada.');
  }

  return updateProject(projectId, { coverPhotoId: (photo as { id: string }).id });
}

export async function resolveProjectCoverUrl(project: ProjectRecord): Promise<string | null> {
  if (!project.coverStoragePath) {
    return null;
  }
  return createPrivateSignedUrl(project.coverStoragePath);
}

export async function assignMiniatureToProject(
  miniatureId: string,
  projectId: string | null,
): Promise<void> {
  const supabase = requireClient();
  const { error } = await supabase
    .from('user_miniatures')
    .update({ project_id: projectId })
    .eq('id', miniatureId);

  throwIfError(error);
}
