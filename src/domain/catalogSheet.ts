export const CATALOG_SHEET_PROFILE_KEYS = ['move', 'save', 'control', 'health'] as const;
export const CATALOG_SHEET_EXTRA_KEYS = ['unitSize', 'ward'] as const;

export interface CatalogSheetStats {
  move: string | null;
  save: string | null;
  control: string | null;
  health: string | null;
  ward: string | null;
  unitSize: string | null;
  cost: string | null;
}

export interface CatalogSheet {
  catalogMiniatureId: string;
  nameEn: string;
  nameEs: string | null;
  kind: string | null;
  notes: string | null;
  role: string | null;
  sourceName: string | null;
  sourceSlug: string | null;
  stats: CatalogSheetStats;
  sheetUrl: string | null;
  rulesheetUrl: string | null;
  rulesheetIsImage: boolean;
}

const EMPTY_STATS: CatalogSheetStats = {
  move: null,
  save: null,
  control: null,
  health: null,
  ward: null,
  unitSize: null,
  cost: null,
};

function textOrNull(value: unknown): string | null {
  if (typeof value === 'number' && Number.isFinite(value)) {
    return String(value);
  }
  if (typeof value !== 'string') {
    return null;
  }
  const trimmed = value.trim();
  return trimmed ? trimmed : null;
}

function readStat(stats: Record<string, unknown>, keys: string[]): string | null {
  for (const key of keys) {
    const value = textOrNull(stats[key]);
    if (value) {
      return value;
    }
  }
  return null;
}

export function parseCatalogSheetStats(value: unknown): CatalogSheetStats {
  if (!value || typeof value !== 'object' || Array.isArray(value)) {
    return { ...EMPTY_STATS };
  }

  const stats = value as Record<string, unknown>;
  return {
    move: readStat(stats, ['Move', 'move']),
    save: readStat(stats, ['Save', 'save']),
    control: readStat(stats, ['Control', 'control']),
    health: readStat(stats, ['Health', 'health']),
    ward: readStat(stats, ['Ward', 'ward']),
    unitSize: readStat(stats, ['UnitSize', 'unitSize', 'unit_size']),
    cost: readStat(stats, ['Cost', 'cost']),
  };
}

export function parseCatalogSheetMetadata(value: unknown): {
  role: string | null;
  stats: CatalogSheetStats;
} {
  if (!value || typeof value !== 'object' || Array.isArray(value)) {
    return { role: null, stats: { ...EMPTY_STATS } };
  }

  const metadata = value as Record<string, unknown>;
  return {
    role: textOrNull(metadata.role),
    stats: parseCatalogSheetStats(metadata.stats),
  };
}

export function hasCatalogSheetStats(stats: CatalogSheetStats): boolean {
  return Object.values(stats).some((value) => Boolean(value));
}

export function catalogSheetPointsLabel(cost: string | null): string | null {
  if (!cost) {
    return null;
  }
  return /pts|points|puntos/i.test(cost) ? cost : `${cost} pts`;
}

export function catalogSheetHasProfile(sheet: CatalogSheet | null): boolean {
  if (!sheet) {
    return false;
  }
  return Boolean(sheet.role || sheet.notes || hasCatalogSheetStats(sheet.stats));
}
