import {
  isCollectionStatus,
  type CollectionItem,
  type CollectionStatus,
} from '@/domain/collection';
import { optionalText } from '@/domain/customMiniature';
import { requireClient, requireUserId } from '@/services/requireClient';
import { createCatalogSignedUrl, createPrivateSignedUrl, uploadPrivateFile } from '@/services/storageService';

interface NestedGame {
  name_es: string;
  name_en: string;
}

interface NestedFaction {
  name_es: string | null;
  name_en: string;
}

interface NestedCatalog {
  id: string;
  name_en: string;
  name_es: string | null;
  game_id: string;
  faction_id: string | null;
  games: NestedGame | NestedGame[] | null;
  factions: NestedFaction | NestedFaction[] | null;
}

interface NestedProject {
  id: string;
  name: string;
}

interface UserMiniatureRow {
  id: string;
  user_id: string;
  catalog_miniature_id: string | null;
  variant_id: string | null;
  custom_name: string | null;
  custom_game_label: string | null;
  custom_description: string | null;
  custom_image_path: string | null;
  custom_rulesheet_path: string | null;
  custom_scheme: string | null;
  snapshot_name: string | null;
  snapshot_faction: string | null;
  project_id: string | null;
  status: string;
  started_on: string | null;
  finished_on: string | null;
  notes: string | null;
  created_at: string;
  updated_at: string;
  catalog_miniatures: NestedCatalog | NestedCatalog[] | null;
  projects: NestedProject | NestedProject[] | null;
}

export interface CollectionPhoto {
  id: string;
  storagePath: string;
  signedUrl: string | null;
  takenAt: string | null;
}

const COLLECTION_SELECT = `
  id, user_id, catalog_miniature_id, variant_id, custom_name, custom_game_label,
  custom_description, custom_image_path, custom_rulesheet_path, custom_scheme,
  snapshot_name, snapshot_faction, project_id, status, started_on, finished_on,
  notes, created_at, updated_at,
  catalog_miniatures (
    id, name_en, name_es, game_id, faction_id,
    games ( name_es, name_en ),
    factions ( name_es, name_en )
  ),
  projects ( id, name )
`;

function firstRelation<T>(value: T | T[] | null | undefined): T | null {
  if (!value) {
    return null;
  }
  return Array.isArray(value) ? (value[0] ?? null) : value;
}

function mapRow(row: UserMiniatureRow): CollectionItem {
  const catalog = firstRelation(row.catalog_miniatures);
  const game = firstRelation(catalog?.games);
  const faction = firstRelation(catalog?.factions);
  const project = firstRelation(row.projects);
  const status: CollectionStatus = isCollectionStatus(row.status) ? row.status : 'unassembled';

  return {
    id: row.id,
    userId: row.user_id,
    catalogMiniatureId: row.catalog_miniature_id,
    variantId: row.variant_id,
    customName: row.custom_name,
    customGameLabel: row.custom_game_label,
    customDescription: row.custom_description,
    customImagePath: row.custom_image_path,
    customRulesheetPath: row.custom_rulesheet_path,
    customScheme: row.custom_scheme,
    snapshotName: row.snapshot_name,
    snapshotFaction: row.snapshot_faction,
    projectId: row.project_id,
    projectName: project?.name ?? null,
    status,
    startedOn: row.started_on,
    finishedOn: row.finished_on,
    notes: row.notes,
    createdAt: row.created_at,
    updatedAt: row.updated_at,
    catalogNameEn: catalog?.name_en ?? null,
    catalogNameEs: catalog?.name_es ?? null,
    catalogGameId: catalog?.game_id ?? null,
    catalogFactionId: catalog?.faction_id ?? null,
    catalogGameNameEs: game?.name_es ?? null,
    catalogGameNameEn: game?.name_en ?? null,
    catalogFactionNameEs: faction?.name_es ?? null,
    catalogFactionNameEn: faction?.name_en ?? null,
  };
}

export async function listCollection(): Promise<CollectionItem[]> {
  const supabase = requireClient();
  const { data, error } = await supabase
    .from('user_miniatures')
    .select(COLLECTION_SELECT)
    .order('updated_at', { ascending: false });

  if (error) {
    throw new Error(error.message);
  }

  return ((data ?? []) as UserMiniatureRow[]).map(mapRow);
}

export async function getCollectionItem(id: string): Promise<CollectionItem | null> {
  const supabase = requireClient();
  const { data, error } = await supabase
    .from('user_miniatures')
    .select(COLLECTION_SELECT)
    .eq('id', id)
    .maybeSingle();

  if (error) {
    throw new Error(error.message);
  }

  return data ? mapRow(data as UserMiniatureRow) : null;
}

export async function addCatalogMiniature(input: {
  catalogMiniatureId: string;
  snapshotName: string;
  snapshotFaction: string | null;
  customName?: string;
  projectId?: string | null;
}): Promise<CollectionItem> {
  const supabase = requireClient();
  const userId = await requireUserId();
  const { data, error } = await supabase
    .from('user_miniatures')
    .insert({
      user_id: userId,
      catalog_miniature_id: input.catalogMiniatureId,
      custom_name: optionalText(input.customName),
      snapshot_name: input.snapshotName,
      snapshot_faction: optionalText(input.snapshotFaction),
      project_id: input.projectId ?? null,
      status: 'unassembled',
    })
    .select(COLLECTION_SELECT)
    .single();

  if (error || !data) {
    throw new Error(error?.message ?? 'No se pudo añadir la miniatura.');
  }

  return mapRow(data as UserMiniatureRow);
}

export async function createCustomMiniature(input: {
  name: string;
  gameOrCategory: string;
  description: string;
  scheme: string;
  image: File;
  rulesheet: File | null;
}): Promise<CollectionItem> {
  const supabase = requireClient();
  const userId = await requireUserId();
  const { data, error } = await supabase
    .from('user_miniatures')
    .insert({
      user_id: userId,
      catalog_miniature_id: null,
      custom_name: input.name.trim(),
      custom_game_label: input.gameOrCategory.trim(),
      custom_description: optionalText(input.description),
      custom_scheme: optionalText(input.scheme),
      snapshot_name: input.name.trim(),
      status: 'unassembled',
    })
    .select(COLLECTION_SELECT)
    .single();

  if (error || !data) {
    throw new Error(error?.message ?? 'No se pudo crear la miniatura personalizada.');
  }

  const created = mapRow(data as UserMiniatureRow);
  const imagePath = await uploadPrivateFile(
    `custom/${created.id}/image.jpg`,
    input.image,
  );

  let rulesheetPath: string | null = null;
  if (input.rulesheet) {
    const extension = input.rulesheet.type === 'application/pdf' ? 'pdf' : 'jpg';
    rulesheetPath = await uploadPrivateFile(
      `custom/${created.id}/rulesheet.${extension}`,
      input.rulesheet,
    );
  }

  const { data: updated, error: updateError } = await supabase
    .from('user_miniatures')
    .update({
      custom_image_path: imagePath,
      custom_rulesheet_path: rulesheetPath,
    })
    .eq('id', created.id)
    .select(COLLECTION_SELECT)
    .single();

  if (updateError || !updated) {
    throw new Error(updateError?.message ?? 'No se pudieron guardar las imágenes.');
  }

  return mapRow(updated as UserMiniatureRow);
}

export async function updateCollectionItem(
  id: string,
  patch: {
    customName?: string | null;
    status?: CollectionStatus;
    notes?: string | null;
    startedOn?: string | null;
    finishedOn?: string | null;
    projectId?: string | null;
    customDescription?: string | null;
    customScheme?: string | null;
    customGameLabel?: string | null;
  },
): Promise<CollectionItem> {
  const supabase = requireClient();
  const payload: Record<string, string | null> = {};

  if (patch.customName !== undefined) {
    payload.custom_name = optionalText(patch.customName);
  }
  if (patch.status !== undefined) {
    payload.status = patch.status;
  }
  if (patch.notes !== undefined) {
    payload.notes = optionalText(patch.notes);
  }
  if (patch.startedOn !== undefined) {
    payload.started_on = patch.startedOn;
  }
  if (patch.finishedOn !== undefined) {
    payload.finished_on = patch.finishedOn;
  }
  if (patch.projectId !== undefined) {
    payload.project_id = patch.projectId;
  }
  if (patch.customDescription !== undefined) {
    payload.custom_description = optionalText(patch.customDescription);
  }
  if (patch.customScheme !== undefined) {
    payload.custom_scheme = optionalText(patch.customScheme);
  }
  if (patch.customGameLabel !== undefined) {
    payload.custom_game_label = optionalText(patch.customGameLabel);
  }

  const { data, error } = await supabase
    .from('user_miniatures')
    .update(payload)
    .eq('id', id)
    .select(COLLECTION_SELECT)
    .single();

  if (error || !data) {
    throw new Error(error?.message ?? 'No se pudo actualizar la miniatura.');
  }

  return mapRow(data as UserMiniatureRow);
}

export async function deleteCollectionItem(id: string): Promise<void> {
  const supabase = requireClient();
  const { error } = await supabase.from('user_miniatures').delete().eq('id', id);
  if (error) {
    throw new Error(error.message);
  }
}

export async function listMiniaturePhotos(miniatureId: string): Promise<CollectionPhoto[]> {
  const supabase = requireClient();
  const { data, error } = await supabase
    .from('miniature_photos')
    .select('id, storage_path, taken_at')
    .eq('user_miniature_id', miniatureId)
    .order('created_at', { ascending: false });

  if (error) {
    throw new Error(error.message);
  }

  const rows = (data ?? []) as { id: string; storage_path: string; taken_at: string | null }[];
  return Promise.all(
    rows.map(async (row) => ({
      id: row.id,
      storagePath: row.storage_path,
      signedUrl: await createPrivateSignedUrl(row.storage_path),
      takenAt: row.taken_at,
    })),
  );
}

export async function addMiniaturePhoto(miniatureId: string, file: File): Promise<CollectionPhoto> {
  const supabase = requireClient();
  const userId = await requireUserId();
  const photoId = crypto.randomUUID();
  const storagePath = await uploadPrivateFile(
    `miniatures/${miniatureId}/${photoId}.jpg`,
    file,
  );

  const { data, error } = await supabase
    .from('miniature_photos')
    .insert({
      id: photoId,
      user_id: userId,
      user_miniature_id: miniatureId,
      storage_path: storagePath,
      taken_at: new Date().toISOString(),
    })
    .select('id, storage_path, taken_at')
    .single();

  if (error || !data) {
    throw new Error(error?.message ?? 'No se pudo guardar la foto.');
  }

  const row = data as { id: string; storage_path: string; taken_at: string | null };
  return {
    id: row.id,
    storagePath: row.storage_path,
    signedUrl: await createPrivateSignedUrl(row.storage_path),
    takenAt: row.taken_at,
  };
}

export async function resolveItemImageUrl(item: CollectionItem): Promise<string | null> {
  if (item.customImagePath) {
    const custom = await createPrivateSignedUrl(item.customImagePath);
    if (custom) {
      return custom;
    }
  }
  if (!item.catalogMiniatureId) {
    return null;
  }
  return resolveCatalogImageUrl(await listCatalogAssets(item.catalogMiniatureId));
}

export interface CatalogAsset {
  id: string;
  kind: 'reference_image' | 'rulesheet' | 'external_link';
  storagePath: string | null;
  externalUrl: string | null;
}

export async function listCatalogAssets(catalogMiniatureId: string): Promise<CatalogAsset[]> {
  const supabase = requireClient();
  const { data, error } = await supabase
    .from('catalog_assets')
    .select('id, kind, storage_path, external_url')
    .eq('catalog_miniature_id', catalogMiniatureId)
    .eq('is_available', true);
  if (error) {
    throw new Error(error.message);
  }
  return ((data ?? []) as {
    id: string;
    kind: string;
    storage_path: string | null;
    external_url: string | null;
  }[])
    .filter(
      (row): row is {
        id: string;
        kind: CatalogAsset['kind'];
        storage_path: string | null;
        external_url: string | null;
      } => row.kind === 'reference_image' || row.kind === 'rulesheet' || row.kind === 'external_link',
    )
    .map((row) => ({
      id: row.id,
      kind: row.kind,
      storagePath: row.storage_path,
      externalUrl: row.external_url,
    }));
}

export async function resolveCatalogImageUrl(assets: CatalogAsset[]): Promise<string | null> {
  const references = assets.filter((asset) => asset.kind === 'reference_image');
  for (const asset of references) {
    if (asset.storagePath?.startsWith('miniset/')) {
      const signed = await createCatalogSignedUrl(asset.storagePath);
      if (signed) {
        return signed;
      }
    } else if (asset.storagePath) {
      const signed = await createPrivateSignedUrl(asset.storagePath);
      if (signed) {
        return signed;
      }
    }
    if (asset.externalUrl?.trim()) {
      return asset.externalUrl;
    }
  }
  return null;
}
