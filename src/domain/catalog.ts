import type { CatalogMiniatureOption } from '@/services/catalogLookupService';

export interface CatalogMiniatureFilters {
  query: string;
  game: string | 'all';
  faction: string | 'all';
}

export const DEFAULT_CATALOG_MINIATURE_FILTERS: CatalogMiniatureFilters = {
  query: '',
  game: 'all',
  faction: 'all',
};

export function catalogDisplayName(
  entry: Pick<CatalogMiniatureOption, 'nameEn' | 'nameEs'>,
  locale: 'es' | 'en' = 'es',
): string {
  if (locale === 'es') {
    return entry.nameEs?.trim() || entry.nameEn.trim();
  }
  return entry.nameEn.trim() || entry.nameEs?.trim() || '';
}

export function catalogGameLabel(
  entry: Pick<CatalogMiniatureOption, 'gameNameEs' | 'gameNameEn'>,
  locale: 'es' | 'en' = 'es',
): string {
  if (locale === 'es') {
    return entry.gameNameEs?.trim() || entry.gameNameEn?.trim() || '';
  }
  return entry.gameNameEn?.trim() || entry.gameNameEs?.trim() || '';
}

export function catalogFactionLabel(
  entry: Pick<CatalogMiniatureOption, 'factionNameEs' | 'factionNameEn'>,
  locale: 'es' | 'en' = 'es',
): string {
  if (locale === 'es') {
    return entry.factionNameEs?.trim() || entry.factionNameEn?.trim() || '';
  }
  return entry.factionNameEn?.trim() || entry.factionNameEs?.trim() || '';
}

export function catalogSubtitle(
  entry: CatalogMiniatureOption,
  locale: 'es' | 'en' = 'es',
): string {
  return catalogFactionLabel(entry, locale) || catalogGameLabel(entry, locale);
}

export function hasActiveCatalogFilters(filters: CatalogMiniatureFilters): boolean {
  return filters.game !== 'all' || filters.faction !== 'all';
}

export function filterCatalogMiniatures(
  entries: CatalogMiniatureOption[],
  filters: CatalogMiniatureFilters,
  locale: 'es' | 'en' = 'es',
): CatalogMiniatureOption[] {
  const query = filters.query.trim().toLocaleLowerCase(locale);
  return entries.filter((entry) => {
    if (filters.game !== 'all' && entry.gameId !== filters.game) {
      return false;
    }
    if (filters.faction !== 'all' && entry.factionId !== filters.faction) {
      return false;
    }
    if (!query) {
      return true;
    }
    const haystack = [
      catalogDisplayName(entry, locale),
      entry.nameEn,
      entry.nameEs ?? '',
      catalogGameLabel(entry, locale),
      catalogFactionLabel(entry, locale),
    ]
      .join(' ')
      .toLocaleLowerCase(locale);
    return haystack.includes(query);
  });
}
