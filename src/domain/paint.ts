export const PAINT_STATUSES = ['available', 'empty', 'wishlist'] as const;
export type PaintStatus = (typeof PAINT_STATUSES)[number];

export const PAINT_GROUP_ORDER: PaintStatus[] = ['available', 'empty', 'wishlist'];

export interface CatalogPaint {
  id: string;
  name: string;
  reference: string | null;
  paintType: string | null;
  hexApprox: string | null;
  brandName: string;
  rangeName: string | null;
}

export interface UserPaint {
  id: string;
  userId: string;
  paintId: string | null;
  manualBrand: string | null;
  manualName: string | null;
  manualReference: string | null;
  manualHex: string | null;
  status: PaintStatus;
  notes: string | null;
  createdAt: string;
  updatedAt: string;
  catalogName: string | null;
  catalogReference: string | null;
  catalogType: string | null;
  catalogHex: string | null;
  catalogBrand: string | null;
  catalogRange: string | null;
}

export interface PaintFilters {
  status: PaintStatus | 'all';
  query: string;
}

export const DEFAULT_PAINT_FILTERS: PaintFilters = {
  status: 'all',
  query: '',
};

export function isPaintStatus(value: string): value is PaintStatus {
  return (PAINT_STATUSES as readonly string[]).includes(value);
}

export function isPaintHex(value: string): boolean {
  return /^#[0-9A-Fa-f]{6}$/.test(value.trim());
}

export function paintDisplayName(paint: UserPaint): string {
  return paint.manualName?.trim() || paint.catalogName?.trim() || '';
}

export function paintBrandLabel(paint: UserPaint): string {
  return paint.manualBrand?.trim() || paint.catalogBrand?.trim() || '';
}

export function paintReferenceLabel(paint: UserPaint): string {
  return paint.manualReference?.trim() || paint.catalogReference?.trim() || '';
}

export function paintHex(paint: UserPaint): string | null {
  const manual = paint.manualHex?.trim() ?? '';
  if (isPaintHex(manual)) {
    return manual;
  }
  const catalog = paint.catalogHex?.trim() ?? '';
  return isPaintHex(catalog) ? catalog : null;
}

export function validateManualPaint(input: { name: string; hex: string }): {
  ok: boolean;
  errors: ('name' | 'hex')[];
} {
  const errors: ('name' | 'hex')[] = [];
  if (!input.name.trim()) {
    errors.push('name');
  }
  if (input.hex.trim() && !isPaintHex(input.hex)) {
    errors.push('hex');
  }
  return { ok: errors.length === 0, errors };
}

export function filterUserPaints(paints: UserPaint[], filters: PaintFilters): UserPaint[] {
  const query = filters.query.trim().toLocaleLowerCase('es');
  return paints.filter((paint) => {
    if (filters.status !== 'all' && paint.status !== filters.status) {
      return false;
    }
    if (!query) {
      return true;
    }
    const haystack = [
      paintDisplayName(paint),
      paintBrandLabel(paint),
      paintReferenceLabel(paint),
    ]
      .join(' ')
      .toLocaleLowerCase('es');
    return haystack.includes(query);
  });
}

export function sortUserPaints(paints: UserPaint[]): UserPaint[] {
  return [...paints].sort((left, right) =>
    paintDisplayName(left).localeCompare(paintDisplayName(right), 'es', { sensitivity: 'base' }),
  );
}

export function groupUserPaintsByStatus(
  paints: UserPaint[],
): { status: PaintStatus; paints: UserPaint[] }[] {
  return PAINT_GROUP_ORDER
    .map((status) => ({
      status,
      paints: paints.filter((paint) => paint.status === status),
    }))
    .filter((group) => group.paints.length > 0);
}

export function hasActivePaintFilters(filters: PaintFilters): boolean {
  return filters.status !== 'all';
}

export interface CatalogPaintFilters {
  query: string;
  brand: string;
  range: string;
}

export const DEFAULT_CATALOG_PAINT_FILTERS: CatalogPaintFilters = {
  query: '',
  brand: 'all',
  range: 'all',
};

export function catalogBrandNames(paints: CatalogPaint[]): string[] {
  return [...new Set(paints.map((paint) => paint.brandName).filter(Boolean))].sort((left, right) =>
    left.localeCompare(right, 'es', { sensitivity: 'base' }),
  );
}

export function catalogRangeNames(paints: CatalogPaint[], brand: string): string[] {
  return [
    ...new Set(
      paints
        .filter((paint) => brand === 'all' || paint.brandName === brand)
        .map((paint) => paint.rangeName)
        .filter((range): range is string => Boolean(range)),
    ),
  ].sort((left, right) => left.localeCompare(right, 'es', { sensitivity: 'base' }));
}

export function filterCatalogPaints(
  paints: CatalogPaint[],
  filters: CatalogPaintFilters,
): CatalogPaint[] {
  const query = filters.query.trim().toLocaleLowerCase('es');
  return paints.filter((paint) => {
    if (filters.brand !== 'all' && paint.brandName !== filters.brand) {
      return false;
    }
    if (filters.range !== 'all' && paint.rangeName !== filters.range) {
      return false;
    }
    if (!query) {
      return true;
    }
    const haystack = [paint.name, paint.brandName, paint.rangeName ?? '', paint.reference ?? '']
      .join(' ')
      .toLocaleLowerCase('es');
    return haystack.includes(query);
  });
}
