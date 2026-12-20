export const COLLECTION_STATUSES = [
  'unassembled',
  'assembled',
  'primed',
  'painting',
  'finished',
] as const;

export type CollectionStatus = (typeof COLLECTION_STATUSES)[number];

export const COLLECTION_SORTS = ['name', 'created_at', 'updated_at'] as const;
export type CollectionSort = (typeof COLLECTION_SORTS)[number];

export const STATUS_PROGRESS: Record<CollectionStatus, number> = {
  unassembled: 0,
  assembled: 0.25,
  primed: 0.5,
  painting: 0.75,
  finished: 1,
};

export interface CatalogGameRef {
  id: string;
  slug: string;
  nameEs: string;
  nameEn: string;
}

export interface CatalogFactionRef {
  id: string;
  gameId: string;
  nameEs: string | null;
  nameEn: string;
}

export interface CollectionItem {
  id: string;
  userId: string;
  catalogMiniatureId: string | null;
  variantId: string | null;
  customName: string | null;
  customGameLabel: string | null;
  customDescription: string | null;
  customImagePath: string | null;
  customRulesheetPath: string | null;
  customScheme: string | null;
  snapshotName: string | null;
  snapshotFaction: string | null;
  projectId: string | null;
  projectName: string | null;
  status: CollectionStatus;
  startedOn: string | null;
  finishedOn: string | null;
  notes: string | null;
  createdAt: string;
  updatedAt: string;
  catalogNameEn: string | null;
  catalogNameEs: string | null;
  catalogGameId: string | null;
  catalogFactionId: string | null;
  catalogGameNameEs: string | null;
  catalogGameNameEn: string | null;
  catalogFactionNameEs: string | null;
  catalogFactionNameEn: string | null;
}

export interface CollectionFilters {
  status: CollectionStatus | 'all';
  game: string | 'all';
  faction: string | 'all';
  project: string | 'all' | 'none';
  query: string;
}

export const DEFAULT_COLLECTION_FILTERS: CollectionFilters = {
  status: 'all',
  game: 'all',
  faction: 'all',
  project: 'all',
  query: '',
};

export const COLLECTION_GROUP_ORDER: CollectionStatus[] = [
  'painting',
  'primed',
  'assembled',
  'unassembled',
  'finished',
];

export function isCollectionStatus(value: string): value is CollectionStatus {
  return (COLLECTION_STATUSES as readonly string[]).includes(value);
}

export function isCollectionSort(value: string): value is CollectionSort {
  return (COLLECTION_SORTS as readonly string[]).includes(value);
}

export function isCustomMiniature(item: Pick<CollectionItem, 'catalogMiniatureId'>): boolean {
  return item.catalogMiniatureId === null;
}

export function collectionDisplayName(item: CollectionItem, locale: 'es' | 'en' = 'es'): string {
  const custom = item.customName?.trim();
  if (custom) {
    return custom;
  }

  const snapshot = item.snapshotName?.trim();
  if (snapshot) {
    return snapshot;
  }

  if (locale === 'es') {
    return item.catalogNameEs?.trim() || item.catalogNameEn?.trim() || '';
  }

  return item.catalogNameEn?.trim() || item.catalogNameEs?.trim() || '';
}

export function collectionGameLabel(item: CollectionItem, locale: 'es' | 'en' = 'es'): string {
  const custom = item.customGameLabel?.trim();
  if (custom) {
    return custom;
  }

  if (locale === 'es') {
    return item.catalogGameNameEs?.trim() || item.catalogGameNameEn?.trim() || '';
  }

  return item.catalogGameNameEn?.trim() || item.catalogGameNameEs?.trim() || '';
}

export function collectionFactionLabel(item: CollectionItem, locale: 'es' | 'en' = 'es'): string {
  const snapshot = item.snapshotFaction?.trim();
  if (snapshot) {
    return snapshot;
  }

  if (locale === 'es') {
    return item.catalogFactionNameEs?.trim() || item.catalogFactionNameEn?.trim() || '';
  }

  return item.catalogFactionNameEn?.trim() || item.catalogFactionNameEs?.trim() || '';
}

function matchesGame(
  item: CollectionItem,
  gameId: string,
  games: CatalogGameRef[],
): boolean {
  if (item.catalogGameId === gameId) {
    return true;
  }

  const label = item.customGameLabel?.trim().toLowerCase() ?? '';
  if (!label) {
    return false;
  }

  const game = games.find((entry) => entry.id === gameId);
  if (!game) {
    return label === gameId.toLowerCase();
  }

  return (
    label === game.slug.toLowerCase()
    || label === game.nameEs.toLowerCase()
    || label === game.nameEn.toLowerCase()
  );
}

export function filterCollection(
  items: CollectionItem[],
  filters: CollectionFilters,
  games: CatalogGameRef[] = [],
  locale: 'es' | 'en' = 'es',
): CollectionItem[] {
  const query = filters.query.trim().toLocaleLowerCase(locale);

  return items.filter((item) => {
    if (query && !collectionDisplayName(item, locale).toLocaleLowerCase(locale).includes(query)) {
      return false;
    }

    if (filters.status !== 'all' && item.status !== filters.status) {
      return false;
    }

    if (filters.game !== 'all' && !matchesGame(item, filters.game, games)) {
      return false;
    }

    if (filters.faction !== 'all') {
      const factionLabel = collectionFactionLabel(item);
      const factionMatches =
        item.catalogFactionId === filters.faction
        || factionLabel === filters.faction;
      if (!factionMatches) {
        return false;
      }
    }

    if (filters.project === 'none' && item.projectId !== null) {
      return false;
    }

    if (filters.project !== 'all' && filters.project !== 'none' && item.projectId !== filters.project) {
      return false;
    }

    return true;
  });
}

export function sortCollection(
  items: CollectionItem[],
  sort: CollectionSort,
  locale: 'es' | 'en' = 'es',
): CollectionItem[] {
  const copy = [...items];
  copy.sort((left, right) => {
    if (sort === 'name') {
      return collectionDisplayName(left, locale).localeCompare(
        collectionDisplayName(right, locale),
        locale,
        { sensitivity: 'base' },
      );
    }

    const leftValue = sort === 'created_at' ? left.createdAt : left.updatedAt;
    const rightValue = sort === 'created_at' ? right.createdAt : right.updatedAt;
    return rightValue.localeCompare(leftValue);
  });
  return copy;
}

export function groupCollectionByStatus(
  items: CollectionItem[],
): { status: CollectionStatus; items: CollectionItem[] }[] {
  return COLLECTION_GROUP_ORDER
    .map((status) => ({
      status,
      items: items.filter((item) => item.status === status),
    }))
    .filter((group) => group.items.length > 0);
}

export function hasActiveCollectionFilters(filters: CollectionFilters): boolean {
  return (
    filters.status !== 'all'
    || filters.game !== 'all'
    || filters.faction !== 'all'
    || filters.project !== 'all'
  );
}

export function projectProgress(items: Pick<CollectionItem, 'status'>[]): number {
  if (items.length === 0) {
    return 0;
  }

  const total = items.reduce((sum, item) => sum + STATUS_PROGRESS[item.status], 0);
  return Math.round((total / items.length) * 100);
}

export function finishedCount(items: Pick<CollectionItem, 'status'>[]): number {
  return items.filter((item) => item.status === 'finished').length;
}
