export const SCHEME_KINDS = ['classic', 'alt1', 'alt2', 'creative'] as const;
export type SchemeKind = (typeof SCHEME_KINDS)[number];

export interface PaintingScheme {
  id: string;
  userId: string;
  userMiniatureId: string;
  miniatureName: string;
  kind: SchemeKind;
  name: string;
  description: string | null;
  style: string | null;
  difficulty: string | null;
  summary: string | null;
  recipeId: string | null;
  previewPath: string | null;
  createdAt: string;
  updatedAt: string;
}

export interface RecipeStepPaint {
  id: string;
  paintId: string | null;
  label: string;
  hex: string | null;
  parts: number | null;
  role: string | null;
}

export interface RecipeStep {
  id: string;
  zoneId: string;
  name: string;
  technique: string | null;
  dilution: string | null;
  layerCount: number | null;
  instructions: string | null;
  targetAreas: string | null;
  approxColor: string | null;
  sortOrder: number;
  done: boolean;
  paints: RecipeStepPaint[];
}

export interface RecipeZone {
  id: string;
  name: string;
  sortOrder: number;
  steps: RecipeStep[];
}

export type MiniPart = RecipeZone;
export type MiniPartLayer = RecipeStep;

export interface PaintingRecipe {
  id: string;
  userMiniatureId: string;
  schemeId: string | null;
  versionId: string;
  versionNumber: number;
  notes: string | null;
  zones: RecipeZone[];
}

export function isSchemeKind(value: string): value is SchemeKind {
  return (SCHEME_KINDS as readonly string[]).includes(value);
}

export function validateSchemeName(name: string): boolean {
  return name.trim().length > 0;
}

export function recipeProgress(recipe: PaintingRecipe): number {
  const steps = recipe.zones.flatMap((zone) => zone.steps);
  if (steps.length === 0) {
    return 0;
  }
  const done = steps.filter((step) => step.done).length;
  return Math.round((done / steps.length) * 100);
}

export interface MissingPaint {
  label: string;
  hex: string | null;
}

export function missingPaintEntries(
  recipe: PaintingRecipe,
  ownedPaintIds: Set<string>,
  ownedLabels: Set<string>,
): MissingPaint[] {
  const missing = new Map<string, MissingPaint>();
  for (const zone of recipe.zones) {
    for (const step of zone.steps) {
      for (const paint of step.paints) {
        if (paint.paintId && ownedPaintIds.has(paint.paintId)) {
          continue;
        }
        const label = paint.label.trim();
        const key = label.toLocaleLowerCase('es');
        if (!label || ownedLabels.has(key) || missing.has(key)) {
          continue;
        }
        missing.set(key, { label, hex: normalizePaintHex(paint.hex) });
      }
    }
  }
  return [...missing.values()].sort((left, right) => left.label.localeCompare(right.label, 'es'));
}

export function missingPaintLabels(
  recipe: PaintingRecipe,
  ownedPaintIds: Set<string>,
  ownedLabels: Set<string>,
): string[] {
  return missingPaintEntries(recipe, ownedPaintIds, ownedLabels).map((paint) => paint.label);
}

export function zonePaletteHexes(zone: RecipeZone, limit = 3): string[] {
  const hexes: string[] = [];
  for (const step of zone.steps) {
    const stepHex = normalizePaintHex(step.approxColor);
    if (stepHex && !hexes.includes(stepHex)) {
      hexes.push(stepHex);
    }
    for (const paint of step.paints) {
      const hex = normalizePaintHex(paint.hex);
      if (hex && !hexes.includes(hex)) {
        hexes.push(hex);
      }
    }
    if (hexes.length >= limit) {
      return hexes.slice(0, limit);
    }
  }
  return hexes.slice(0, limit);
}

export function isPaintHex(value: string): boolean {
  return /^#[0-9A-Fa-f]{6}$/.test(value.trim());
}

export function normalizePaintHex(value: string | null | undefined): string | null {
  const raw = value?.trim() ?? '';
  if (!raw) {
    return null;
  }
  const hex = raw.startsWith('#') ? raw : `#${raw}`;
  return isPaintHex(hex) ? hex : null;
}

function paintLabelKeys(label: string): string[] {
  const normalized = label.trim().toLocaleLowerCase('es');
  if (!normalized) {
    return [];
  }
  const keys = [normalized];
  const separator = normalized.lastIndexOf('·');
  if (separator >= 0) {
    const tail = normalized.slice(separator + 1).trim();
    if (tail) {
      keys.push(tail);
    }
  }
  return keys;
}

export interface PaintColorSource {
  id?: string;
  paintId?: string | null;
  label?: string;
  name?: string;
  brand?: string | null;
  hex?: string | null;
  hexApprox?: string | null;
  catalogHex?: string | null;
  manualHex?: string | null;
}

function sourceHex(source: PaintColorSource): string | null {
  return (
    normalizePaintHex(source.hex)
    ?? normalizePaintHex(source.manualHex)
    ?? normalizePaintHex(source.catalogHex)
    ?? normalizePaintHex(source.hexApprox)
  );
}

function sourceLabel(source: PaintColorSource): string {
  const name = source.label?.trim() || source.name?.trim() || '';
  const brand = source.brand?.trim() ?? '';
  return brand && name ? `${brand} · ${name}` : name;
}

function sourceName(source: PaintColorSource): string {
  return source.label?.trim() || source.name?.trim() || '';
}

export function resolvePaintHex(
  paint: { paintId: string | null; label: string; hex: string | null },
  sources: PaintColorSource[],
): string | null {
  const current = normalizePaintHex(paint.hex);
  if (current) {
    return current;
  }
  if (paint.paintId) {
    const byId = sources.find((source) => (source.paintId ?? source.id) === paint.paintId);
    const hex = byId ? sourceHex(byId) : null;
    if (hex) {
      return hex;
    }
  }
  const keys = new Set(paintLabelKeys(paint.label));
  if (keys.size === 0) {
    return null;
  }
  const matches = sources.filter((source) => {
    const labels = [...paintLabelKeys(sourceLabel(source)), ...paintLabelKeys(sourceName(source))];
    return labels.some((key) => keys.has(key));
  });
  const inventoryHex = matches
    .filter((source) => Boolean(source.paintId) || Boolean(source.label))
    .map((source) => sourceHex(source))
    .find((hex): hex is string => Boolean(hex));
  if (inventoryHex) {
    return inventoryHex;
  }
  return matches.map((source) => sourceHex(source)).find((hex): hex is string => Boolean(hex)) ?? null;
}

export function applyResolvedPaintColors(
  recipe: PaintingRecipe,
  sources: PaintColorSource[],
): PaintingRecipe {
  return {
    ...recipe,
    zones: recipe.zones.map((zone) => ({
      ...zone,
      steps: zone.steps.map((step) => ({
        ...step,
        approxColor: normalizePaintHex(step.approxColor),
        paints: step.paints.map((paint) => ({
          ...paint,
          hex: resolvePaintHex(paint, sources),
        })),
      })),
    })),
  };
}

export function sortSchemesForChoice(schemes: PaintingScheme[]): PaintingScheme[] {
  const order: Record<SchemeKind, number> = {
    classic: 0,
    alt1: 1,
    alt2: 2,
    creative: 3,
  };
  return [...schemes].sort((left, right) => {
    const kindDelta = order[left.kind] - order[right.kind];
    if (kindDelta !== 0) {
      return kindDelta;
    }
    return right.updatedAt.localeCompare(left.updatedAt);
  });
}

export function recipePaletteHexes(recipe: PaintingRecipe): string[] {
  const hexes: string[] = [];
  for (const zone of recipe.zones) {
    for (const step of zone.steps) {
      const stepHex = normalizePaintHex(step.approxColor);
      if (stepHex && !hexes.includes(stepHex)) {
        hexes.push(stepHex);
      }
      for (const paint of step.paints) {
        const hex = normalizePaintHex(paint.hex);
        if (hex && !hexes.includes(hex)) {
          hexes.push(hex);
        }
      }
    }
  }
  return hexes;
}

export function formatPaintMix(paints: RecipeStepPaint[]): string {
  const named = paints.filter((paint) => paint.label.trim());
  if (named.length <= 1) {
    return named[0]?.label.trim() ?? '';
  }
  return named
    .map((paint) => {
      const label = paint.label.trim();
      return paint.parts != null ? `${paint.parts} ${label}` : label;
    })
    .join(' · ');
}

export function isPdfPath(path: string): boolean {
  return path.trim().toLocaleLowerCase('es').endsWith('.pdf');
}

export function isImagePath(path: string): boolean {
  return /\.(jpe?g|png|webp|gif)$/i.test(path.trim());
}

export function filterSchemes(schemes: PaintingScheme[], query: string): PaintingScheme[] {
  const needle = query.trim().toLocaleLowerCase('es');
  if (!needle) {
    return schemes;
  }
  return schemes.filter((scheme) =>
    [scheme.name, scheme.miniatureName, scheme.style ?? '', scheme.difficulty ?? '']
      .join(' ')
      .toLocaleLowerCase('es')
      .includes(needle),
  );
}
