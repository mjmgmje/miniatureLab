import type { CatalogFactionRef, CatalogGameRef } from '@/domain/collection';
import { resolveCatalogImageUrl } from '@/services/collectionService';
import { requireClient } from '@/services/requireClient';
import { throwIfError } from '@/services/supabaseError';
import { firstRelation } from '@/services/supabaseRelations';

export interface CatalogMiniatureOption {
  id: string;
  nameEn: string;
  nameEs: string | null;
  gameId: string;
  factionId: string | null;
  gameNameEs: string | null;
  gameNameEn: string | null;
  factionNameEs: string | null;
  factionNameEn: string | null;
}

interface GameRow {
  id: string;
  slug: string;
  name_es: string;
  name_en: string;
}

interface FactionRow {
  id: string;
  game_id: string;
  name_es: string | null;
  name_en: string;
}

interface CatalogRow {
  id: string;
  name_en: string;
  name_es: string | null;
  game_id: string;
  faction_id: string | null;
  games: { name_es: string; name_en: string } | { name_es: string; name_en: string }[] | null;
  factions: { name_es: string | null; name_en: string } | { name_es: string | null; name_en: string }[] | null;
}

export async function listGames(): Promise<CatalogGameRef[]> {
  const supabase = requireClient();
  const { data, error } = await supabase
    .from('games')
    .select('id, slug, name_es, name_en')
    .order('name_es');

  throwIfError(error);

  return ((data ?? []) as GameRow[]).map((row) => ({
    id: row.id,
    slug: row.slug,
    nameEs: row.name_es,
    nameEn: row.name_en,
  }));
}

export async function listFactions(): Promise<CatalogFactionRef[]> {
  const supabase = requireClient();
  const { data, error } = await supabase
    .from('factions')
    .select('id, game_id, name_es, name_en')
    .order('name_en');

  throwIfError(error);

  return ((data ?? []) as FactionRow[]).map((row) => ({
    id: row.id,
    gameId: row.game_id,
    nameEs: row.name_es,
    nameEn: row.name_en,
  }));
}

export async function listCatalogImageUrls(): Promise<Record<string, string>> {
  const supabase = requireClient();
  const { data, error } = await supabase
    .from('catalog_assets')
    .select('id, catalog_miniature_id, kind, storage_path, external_url')
    .eq('kind', 'reference_image')
    .eq('is_available', true);

  throwIfError(error);

  const grouped = new Map<string, {
    id: string;
    kind: 'reference_image';
    storagePath: string | null;
    externalUrl: string | null;
  }[]>();

  for (const row of (data ?? []) as {
    id: string;
    catalog_miniature_id: string | null;
    kind: string;
    storage_path: string | null;
    external_url: string | null;
  }[]) {
    if (!row.catalog_miniature_id) {
      continue;
    }
    const current = grouped.get(row.catalog_miniature_id) ?? [];
    current.push({
      id: row.id,
      kind: 'reference_image',
      storagePath: row.storage_path,
      externalUrl: row.external_url,
    });
    grouped.set(row.catalog_miniature_id, current);
  }

  const urls: Record<string, string> = {};
  await Promise.all(
    [...grouped.entries()].map(async ([miniatureId, assets]) => {
      const url = await resolveCatalogImageUrl(assets);
      if (url) {
        urls[miniatureId] = url;
      }
    }),
  );
  return urls;
}

const CATALOG_MINIATURE_SELECT =
  'id, name_en, name_es, game_id, faction_id, games ( name_es, name_en ), factions ( name_es, name_en )';

function mapCatalogRow(row: CatalogRow): CatalogMiniatureOption {
  const game = firstRelation(row.games);
  const faction = firstRelation(row.factions);
  return {
    id: row.id,
    nameEn: row.name_en,
    nameEs: row.name_es,
    gameId: row.game_id,
    factionId: row.faction_id,
    gameNameEs: game?.name_es ?? null,
    gameNameEn: game?.name_en ?? null,
    factionNameEs: faction?.name_es ?? null,
    factionNameEn: faction?.name_en ?? null,
  };
}

export async function getCatalogMiniature(id: string): Promise<CatalogMiniatureOption | null> {
  const supabase = requireClient();
  const { data, error } = await supabase
    .from('catalog_miniatures')
    .select(CATALOG_MINIATURE_SELECT)
    .eq('id', id)
    .eq('status', 'active')
    .maybeSingle();
  throwIfError(error);
  return data ? mapCatalogRow(data as CatalogRow) : null;
}

export async function listCatalogMiniatures(): Promise<CatalogMiniatureOption[]> {
  const supabase = requireClient();
  const pageSize = 500;
  const rows: CatalogRow[] = [];
  for (let offset = 0; ; offset += pageSize) {
    const { data, error } = await supabase
      .from('catalog_miniatures')
      .select(CATALOG_MINIATURE_SELECT)
      .eq('status', 'active')
      .order('name_en')
      .order('id')
      .range(offset, offset + pageSize - 1);

    throwIfError(error);
    const page = (data ?? []) as CatalogRow[];
    rows.push(...page);
    if (page.length < pageSize) break;
  }

  return rows.map(mapCatalogRow);
}

