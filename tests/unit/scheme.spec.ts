import { describe, expect, it } from 'vitest';

import {
  applyResolvedPaintColors,
  filterSchemes,
  formatPaintMix,
  missingPaintEntries,
  missingPaintLabels,
  recipePaletteHexes,
  zonePaletteHexes,
  recipeProgress,
  resolvePaintHex,
  sortSchemesForChoice,
  validateSchemeName,
  type PaintingRecipe,
  type PaintingScheme,
} from '@/domain/scheme';

function scheme(partial: Partial<PaintingScheme> & Pick<PaintingScheme, 'id'>): PaintingScheme {
  return {
    userId: 'user',
    userMiniatureId: 'mini',
    miniatureName: 'Héroe propio',
    kind: 'classic',
    name: 'Esquema de prueba',
    description: null,
    style: null,
    difficulty: null,
    summary: null,
    recipeId: null,
    previewPath: null,
    createdAt: '2026-12-01T10:00:00.000Z',
    updatedAt: '2026-12-02T10:00:00.000Z',
    ...partial,
  };
}

function recipe(partial: Partial<PaintingRecipe> = {}): PaintingRecipe {
  return {
    id: 'recipe',
    userMiniatureId: 'mini',
    schemeId: 'scheme',
    versionId: 'version',
    versionNumber: 1,
    notes: null,
    zones: [
      {
        id: 'zone',
        name: 'Armadura',
        sortOrder: 0,
        steps: [
          {
            id: 'step-a',
            zoneId: 'zone',
            name: 'Capa base',
            technique: null,
            dilution: null,
            layerCount: null,
            instructions: null,
            targetAreas: null,
            approxColor: null,
            sortOrder: 0,
            done: true,
            paints: [
              {
                id: 'paint-a',
                paintId: 'catalog-1',
                label: 'Pintura de inventario',
                hex: '#336699',
                parts: null,
                role: null,
              },
            ],
          },
          {
            id: 'step-b',
            zoneId: 'zone',
            name: 'Luces',
            technique: null,
            dilution: null,
            layerCount: null,
            instructions: null,
            targetAreas: null,
            approxColor: null,
            sortOrder: 1,
            done: false,
            paints: [
              {
                id: 'paint-b',
                paintId: null,
                label: 'Pintura manual',
                hex: null,
                parts: null,
                role: null,
              },
            ],
          },
        ],
      },
    ],
    ...partial,
  };
}

describe('esquemas de pintura', () => {
  it('exige un nombre de esquema', () => {
    expect(validateSchemeName('  ')).toBe(false);
    expect(validateSchemeName('Clásico')).toBe(true);
  });

  it('calcula el progreso de la receta', () => {
    expect(recipeProgress(recipe())).toBe(50);
    expect(recipeProgress(recipe({ zones: [] }))).toBe(0);
  });

  it('lista las pinturas que no están en el inventario', () => {
    expect(
      missingPaintLabels(recipe(), new Set(['catalog-1']), new Set(['pintura de inventario'])),
    ).toEqual(['Pintura manual']);
    expect(
      missingPaintLabels(
        recipe(),
        new Set(['catalog-1']),
        new Set(['pintura de inventario', 'pintura manual']),
      ),
    ).toEqual([]);
    expect(
      missingPaintEntries(recipe(), new Set(['catalog-1']), new Set(['pintura de inventario'])),
    ).toEqual([{ label: 'Pintura manual', hex: null }]);
  });

  it('toma hasta tres colores de una zona', () => {
    expect(zonePaletteHexes(recipe().zones[0]!)).toEqual(['#336699']);
  });

  it('reúne los colores reales de la receta y formatea las mezclas', () => {
    const current = recipe();
    expect(recipePaletteHexes(current)).toEqual(['#336699']);
    expect(formatPaintMix(current.zones[0]?.steps[0]?.paints ?? [])).toBe('Pintura de inventario');
    expect(
      formatPaintMix([
        {
          id: 'single',
          paintId: null,
          label: 'Negro',
          hex: null,
          parts: 1,
          role: null,
        },
      ]),
    ).toBe('Negro');
    expect(
      formatPaintMix([
        {
          id: 'mix-a',
          paintId: null,
          label: 'Verde oliva',
          hex: null,
          parts: 2,
          role: null,
        },
        {
          id: 'mix-b',
          paintId: null,
          label: 'Marrón cuero',
          hex: null,
          parts: 1,
          role: null,
        },
      ]),
    ).toBe('2 Verde oliva · 1 Marrón cuero');
  });

  it('filtra esquemas por nombre o miniatura', () => {
    const schemes = [
      scheme({ id: 'a', name: 'Capa azul', miniatureName: 'Capitán' }),
      scheme({ id: 'b', name: 'Óxido', miniatureName: 'Tanque', style: 'sucio' }),
    ];
    expect(filterSchemes(schemes, 'capitán').map((entry) => entry.id)).toEqual(['a']);
    expect(filterSchemes(schemes, 'sucio').map((entry) => entry.id)).toEqual(['b']);
  });

  it('resuelve el hex real del catálogo o del inventario sin inventarlo', () => {
    expect(
      resolvePaintHex(
        { paintId: null, label: 'Vallejo · Verde oliva', hex: null },
        [{ name: 'Verde oliva', hexApprox: '#3A6B4A' }],
      ),
    ).toBe('#3A6B4A');
    expect(
      resolvePaintHex(
        { paintId: null, label: 'Negro', hex: null },
        [
          { name: 'Negro', hexApprox: '#111111' },
          { name: 'Negro', hexApprox: '#222222' },
        ],
      ),
    ).toBe('#111111');
    expect(
      resolvePaintHex(
        { paintId: null, label: 'Caledor Sky', hex: null },
        [
          { paintId: 'owned-1', label: 'Caledor Sky', hex: '#13598D' },
          { name: 'Caledor Sky', hexApprox: '#366699' },
        ],
      ),
    ).toBe('#13598D');
    const colored = applyResolvedPaintColors(recipe(), [
      { paintId: 'catalog-1', hex: '#336699' },
      { name: 'Pintura manual', hexApprox: '#8B1E1E' },
    ]);
    expect(colored.zones[0]?.steps[1]?.paints[0]?.hex).toBe('#8B1E1E');
  });

  it('ordena el clásico y las alternativas para elegir', () => {
    expect(
      sortSchemesForChoice([
        scheme({ id: 'alt2', kind: 'alt2' }),
        scheme({ id: 'classic', kind: 'classic' }),
        scheme({ id: 'alt1', kind: 'alt1' }),
      ]).map((entry) => entry.id),
    ).toEqual(['classic', 'alt1', 'alt2']);
  });
});
