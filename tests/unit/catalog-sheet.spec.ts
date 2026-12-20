import { describe, expect, it } from 'vitest';

import {
  catalogSheetHasProfile,
  catalogSheetPointsLabel,
  hasCatalogSheetStats,
  parseCatalogSheetMetadata,
} from '@/domain/catalogSheet';

describe('ficha de catálogo', () => {
  it('lee solo los stats presentes en los metadatos', () => {
    const parsed = parseCatalogSheetMetadata({
      role: 'Hero',
      stats: {
        Move: '6"',
        Save: '4+',
        Control: '2',
        Health: '10',
        Ward: '5+',
        UnitSize: '1',
        Cost: '180',
      },
    });

    expect(parsed.role).toBe('Hero');
    expect(parsed.stats).toEqual({
      move: '6"',
      save: '4+',
      control: '2',
      health: '10',
      ward: '5+',
      unitSize: '1',
      cost: '180',
    });
    expect(hasCatalogSheetStats(parsed.stats)).toBe(true);
    expect(catalogSheetPointsLabel(parsed.stats.cost)).toBe('180 pts');
  });

  it('no inventa valores cuando faltan stats', () => {
    const parsed = parseCatalogSheetMetadata({
      role: '  ',
      stats: { Move: '', Save: null, Cost: '150 pts' },
    });

    expect(parsed.role).toBeNull();
    expect(parsed.stats.move).toBeNull();
    expect(parsed.stats.save).toBeNull();
    expect(parsed.stats.health).toBeNull();
    expect(catalogSheetPointsLabel(parsed.stats.cost)).toBe('150 pts');
    expect(
      catalogSheetHasProfile({
        catalogMiniatureId: '1',
        nameEn: 'Unit',
        nameEs: null,
        kind: 'unit',
        notes: null,
        role: parsed.role,
        sourceName: null,
        sourceSlug: null,
        stats: parsed.stats,
        sheetUrl: null,
        rulesheetUrl: null,
        rulesheetIsImage: false,
      }),
    ).toBe(true);
  });
});
