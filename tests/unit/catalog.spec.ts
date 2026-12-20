import { describe, expect, it } from 'vitest';

import {
  catalogDisplayName,
  filterCatalogMiniatures,
} from '@/domain/catalog';
import type { CatalogMiniatureOption } from '@/services/catalogLookupService';

function entry(partial: Partial<CatalogMiniatureOption> & Pick<CatalogMiniatureOption, 'id' | 'nameEn'>): CatalogMiniatureOption {
  return {
    nameEs: null,
    gameId: 'game-1',
    factionId: 'faction-1',
    gameNameEs: 'Age of Sigmar',
    gameNameEn: 'Age of Sigmar',
    factionNameEs: null,
    factionNameEn: 'Stormcast Eternals',
    ...partial,
  };
}

describe('catálogo de miniaturas', () => {
  it('muestra el nombre real según el idioma', () => {
    expect(catalogDisplayName(entry({ id: '1', nameEn: 'Liberators', nameEs: 'Liberadores' }), 'es')).toBe(
      'Liberadores',
    );
    expect(catalogDisplayName(entry({ id: '1', nameEn: 'Liberators' }), 'es')).toBe('Liberators');
  });

  it('filtra por búsqueda, juego y facción sin inventar filas', () => {
    const rows = [
      entry({ id: '1', nameEn: 'Liberators' }),
      entry({
        id: '2',
        nameEn: 'Ardboyz',
        factionId: 'faction-2',
        factionNameEn: 'Ironjawz',
      }),
    ];

    expect(filterCatalogMiniatures(rows, { query: 'liber', game: 'all', faction: 'all' })).toHaveLength(1);
    expect(filterCatalogMiniatures(rows, { query: '', game: 'all', faction: 'faction-2' })[0]?.id).toBe('2');
    expect(filterCatalogMiniatures(rows, { query: 'nada', game: 'all', faction: 'all' })).toEqual([]);
  });
});
