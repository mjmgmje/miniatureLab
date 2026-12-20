import type { CatalogFactionRef, CatalogGameRef } from '@/domain/collection';
import { requireClient } from '@/services/requireClient';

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

function firstRelation<T>(value: T | T[] | null | undefined): T | null {
  if (!value) {
    return null;
  }
  return Array.isArray(value) ? (value[0] ?? null) : value;
}

export async function listGames(): Promise<CatalogGameRef[]> {
  const supabase = requireClient();
  const { data, error } = await supabase
    .from('games')
    .select('id, slug, name_es, name_en')
    .order('name_es');

  if (error) {
    throw new Error(error.message);
  }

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

  if (error) {
    throw new Error(error.message);
  }

  return ((data ?? []) as FactionRow[]).map((row) => ({
    id: row.id,
    gameId: row.game_id,
    nameEs: row.name_es,
    nameEn: row.name_en,
  }));
}

export async function listCatalogMiniatures(): Promise<CatalogMiniatureOption[]> {
  const supabase = requireClient();
  const pageSize = 500;
  const rows: CatalogRow[] = [];
  for (let offset = 0; ; offset += pageSize) {
    const { data, error } = await supabase
      .from('catalog_miniatures')
      .select('id, name_en, name_es, game_id, faction_id, games ( name_es, name_en ), factions ( name_es, name_en )')
      .eq('status', 'active')
      .order('name_en')
      .order('id')
      .range(offset, offset + pageSize - 1);

    if (error) {
      throw new Error(error.message);
    }
    const page = (data ?? []) as CatalogRow[];
    rows.push(...page);
    if (page.length < pageSize) break;
  }

  return rows.map((row) => {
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
  });
}

