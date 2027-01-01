import { watch } from 'vue';

import type { CatalogMiniatureFilters } from '@/domain/catalog';
import type { CatalogFactionRef, CatalogGameRef } from '@/domain/collection';
import { cacheScope, cacheGeneration, CATALOG_TTL } from '@/services/dataCache';
import { requireClient } from '@/services/requireClient';
import { signPaths, PRIVATE_BUCKET } from '@/services/storageService';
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

interface ImageRow {
  id: string;
  catalog_miniature_id: string;
  storage_path: string | null;
  external_url: string | null;
  thumbnail_path: string | null;
}

const assetCache = new Map<string, { rows: ImageRow[]; at: number }>();
const assetPending = new Map<string, Promise<ImageRow[]>>();
watch(cacheScope, () => { assetCache.clear(); assetPending.clear(); }, { flush: 'sync' });

async function fetchImageRows(ids: string[]): Promise<ImageRow[]> {
  const supabase = requireClient();
  const rows: ImageRow[] = [];
  for (let from = 0; ; from += 500) {
    const { data, error } = await supabase.from('catalog_assets')
      .select('id, catalog_miniature_id, storage_path, external_url, thumbnail_path')
      .in('catalog_miniature_id', ids)
      .eq('kind', 'reference_image').eq('is_available', true)
      .order('id').range(from, from + 499);
    throwIfError(error);
    const page = (data ?? []) as ImageRow[];
    rows.push(...page);
    if (page.length < 500) break;
  }
  return rows;
}

export async function listCatalogImageUrls(ids: string[]): Promise<Record<string, string>> {
  if (!ids.length) return {};
  const epoch = cacheGeneration();
  const missing: string[] = [];
  const tasks: Promise<ImageRow[]>[] = [];
  for (const id of new Set(ids)) {
    const cached = assetCache.get(id);
    const pending = assetPending.get(id);
    if (cached && Date.now() - cached.at < (cached.rows.length ? CATALOG_TTL : 60_000)) tasks.push(Promise.resolve(cached.rows));
    else if (pending) tasks.push(pending);
    else missing.push(id);
  }
  for (let offset = 0; offset < missing.length; offset += 40) {
    const batch = missing.slice(offset, offset + 40);
    const request = fetchImageRows(batch);
    for (const id of batch) {
      const task = request.then((rows) => {
        const matches = rows.filter((row) => row.catalog_miniature_id === id);
        if (epoch === cacheGeneration()) {
          assetCache.set(id, { rows: matches, at: Date.now() });
          if (assetCache.size > 2000) assetCache.delete(assetCache.keys().next().value!);
        }
        return matches;
      }).finally(() => { if (assetPending.get(id) === task) assetPending.delete(id); });
      assetPending.set(id, task);
      tasks.push(task);
    }
  }
  const rows = (await Promise.all(tasks)).flat();
  if (epoch !== cacheGeneration()) return {};
  const isReference = (path: string) => path.startsWith('miniset/') || path.startsWith('warhammer/');
  const thumbnails = rows.flatMap((row) => row.thumbnail_path ? [row.thumbnail_path] : []);
  const thumbUrls = await signPaths('catalog-reference', thumbnails);
  const fallbackPaths = rows.flatMap((row) => row.storage_path && !(row.thumbnail_path && thumbUrls[row.thumbnail_path]) ? [row.storage_path] : []);
  const [reference, privateUrls] = await Promise.all([
    signPaths('catalog-reference', fallbackPaths.filter(isReference)),
    signPaths(PRIVATE_BUCKET, fallbackPaths.filter((path) => !isReference(path))),
  ]);
  const urls: Record<string, string> = {};
  for (const row of rows) {
    if (urls[row.catalog_miniature_id]) continue;
    const url = (row.thumbnail_path && thumbUrls[row.thumbnail_path]) || (row.storage_path
      ? (isReference(row.storage_path) ? reference : privateUrls)[row.storage_path]
      : null) || row.external_url?.trim();
    if (url) urls[row.catalog_miniature_id] = url;
  }
  return epoch === cacheGeneration() ? urls : {};
}

export const CATALOG_PAGE_SIZE = 40;
export interface CatalogPage { entries: CatalogMiniatureOption[]; total: number }

export async function listCatalogPage(filters: CatalogMiniatureFilters, offset: number): Promise<CatalogPage> {
  const supabase = requireClient();
  let query = supabase.from('catalog_browse')
    .select('id, name_en, name_es, game_id, faction_id, game_name_en, game_name_es, faction_name_en, faction_name_es', { count: 'exact' });
  if (filters.game !== 'all') query = query.eq('game_id', filters.game);
  if (filters.faction !== 'all') query = query.eq('faction_id', filters.faction);
  const search = filters.query.trim();
  if (search) query = query.ilike('search_text', '%' + search.replace(/[\\%_]/g, '\\$&') + '%');
  const { data, error, count } = await query.order('name_en').order('id').range(offset, offset + CATALOG_PAGE_SIZE - 1);
  throwIfError(error);
  type Row = Omit<CatalogRow, 'games' | 'factions'> & {
    game_name_en: string | null; game_name_es: string | null;
    faction_name_en: string | null; faction_name_es: string | null;
  };
  return {
    entries: ((data ?? []) as Row[]).map((row) => ({
      id: row.id, nameEn: row.name_en, nameEs: row.name_es, gameId: row.game_id, factionId: row.faction_id,
      gameNameEn: row.game_name_en, gameNameEs: row.game_name_es,
      factionNameEn: row.faction_name_en, factionNameEs: row.faction_name_es,
    })),
    total: count ?? 0,
  };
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

