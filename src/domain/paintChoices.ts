import {
  filterCatalogPaints,
  isPaintHex,
  paintBrandLabel,
  paintDisplayName,
  paintHex,
  paintReferenceLabel,
  type CatalogPaint,
  type UserPaint,
} from '@/domain/paint';
import type { RecipeStep } from '@/domain/scheme';

export interface PaintChoice {
  key: string;
  paintId: string | null;
  label: string;
  detail: string;
  hex: string | null;
}

const SEARCH_LIMIT = 30;

/**
 * Builds the paint picker list for a recipe layer.
 * Empty query shows inventory only. A search looks in the catalog first, then in
 * manual inventory paints that have no catalog id. Already used paints are skipped.
 */
export function buildPaintChoices(input: {
  layer: RecipeStep | null;
  paints: UserPaint[];
  catalog: CatalogPaint[];
  query: string;
}): PaintChoice[] {
  const layer = input.layer;
  if (!layer) {
    return [];
  }

  const usedIds = new Set(layer.paints.map((paint) => paint.paintId).filter((id): id is string => Boolean(id)));
  const usedLabels = new Set(layer.paints.map((paint) => paint.label.trim().toLocaleLowerCase('es')));
  const query = input.query.trim();
  const choices: PaintChoice[] = [];
  const seen = new Set<string>();

  function pushChoice(choice: PaintChoice): void {
    const labelKey = choice.label.trim().toLocaleLowerCase('es');
    if (!choice.label.trim() || usedLabels.has(labelKey)) {
      return;
    }
    if (choice.paintId && usedIds.has(choice.paintId)) {
      return;
    }
    const seenKey = choice.paintId ?? `label:${labelKey}`;
    if (seen.has(seenKey)) {
      return;
    }
    seen.add(seenKey);
    choices.push(choice);
  }

  if (!query) {
    for (const paint of input.paints) {
      pushChoice({
        key: `inventory-${paint.id}`,
        paintId: paint.paintId,
        label: paintDisplayName(paint),
        detail: paintChoiceDetail(paintBrandLabel(paint), paint.catalogRange, paintReferenceLabel(paint)),
        hex: paintHex(paint),
      });
    }
    return choices;
  }

  for (const paint of filterCatalogPaints(input.catalog, { query, brand: 'all', range: 'all' })) {
    pushChoice({
      key: `catalog-${paint.id}`,
      paintId: paint.id,
      label: paint.name,
      detail: paintChoiceDetail(paint.brandName, paint.rangeName, paint.reference),
      hex: catalogHex(paint),
    });
    if (choices.length >= SEARCH_LIMIT) {
      return choices;
    }
  }

  for (const paint of input.paints) {
    if (paint.paintId) {
      continue;
    }
    const haystack = [paintDisplayName(paint), paintBrandLabel(paint)].join(' ').toLocaleLowerCase('es');
    if (!haystack.includes(query.toLocaleLowerCase('es'))) {
      continue;
    }
    pushChoice({
      key: `inventory-${paint.id}`,
      paintId: null,
      label: paintDisplayName(paint),
      detail: paintChoiceDetail(paintBrandLabel(paint), paint.catalogRange, paintReferenceLabel(paint)),
      hex: paintHex(paint),
    });
  }

  return choices;
}

function catalogHex(paint: CatalogPaint): string | null {
  const hex = paint.hexApprox?.trim() ?? '';
  return isPaintHex(hex) ? hex : null;
}

function paintChoiceDetail(brand: string, range: string | null, reference: string | null): string {
  return [brand, range, reference].map((part) => part?.trim() ?? '').filter(Boolean).join(' · ');
}
