import { describe, expect, it } from 'vitest';

import {
  collectionDisplayName,
  DEFAULT_COLLECTION_FILTERS,
  filterCollection,
  groupCollectionByStatus,
  isCustomMiniature,
  projectProgress,
  sortCollection,
  type CollectionFilters,
  type CollectionItem,
} from '@/domain/collection';
import { validateCustomMiniature } from '@/domain/customMiniature';
import { fitWithin } from '@/domain/imageCompression';
import { validateProjectName } from '@/domain/project';

function item(partial: Partial<CollectionItem> & Pick<CollectionItem, 'id'>): CollectionItem {
  return {
    userId: 'user',
    catalogMiniatureId: null,
    variantId: null,
    customName: 'Héroe propio',
    customGameLabel: 'Age of Sigmar',
    customDescription: null,
    customImagePath: null,
    customRulesheetPath: null,
    customScheme: 'Capa base azul',
    snapshotName: 'Héroe propio',
    snapshotFaction: null,
    projectId: null,
    projectName: null,
    status: 'unassembled',
    startedOn: null,
    finishedOn: null,
    notes: null,
    createdAt: '2026-12-01T10:00:00.000Z',
    updatedAt: '2026-12-02T10:00:00.000Z',
    catalogNameEn: null,
    catalogNameEs: null,
    catalogGameId: null,
    catalogFactionId: null,
    catalogGameNameEs: null,
    catalogGameNameEn: null,
    catalogFactionNameEs: null,
    catalogFactionNameEn: null,
    ...partial,
  };
}

describe('colección', () => {
  const games = [
    { id: 'game-aos', slug: 'age-of-sigmar', nameEs: 'Age of Sigmar', nameEn: 'Age of Sigmar' },
  ];

  const items = [
    item({
      id: 'a',
      customName: 'Zeta',
      status: 'finished',
      projectId: 'p1',
      createdAt: '2026-12-03T00:00:00.000Z',
      updatedAt: '2026-12-03T00:00:00.000Z',
    }),
    item({
      id: 'b',
      customName: 'Alfa',
      status: 'painting',
      customGameLabel: 'Warcry',
      createdAt: '2026-12-01T00:00:00.000Z',
      updatedAt: '2026-12-04T00:00:00.000Z',
    }),
    item({
      id: 'c',
      catalogMiniatureId: 'cat-1',
      customName: null,
      snapshotName: 'Unidad copiada',
      catalogGameId: 'game-aos',
      catalogFactionId: 'faction-1',
      catalogFactionNameEn: 'Stormhost',
      status: 'primed',
      createdAt: '2026-12-02T00:00:00.000Z',
      updatedAt: '2026-12-02T00:00:00.000Z',
    }),
  ];

  function filters(partial: Partial<CollectionFilters> = {}): CollectionFilters {
    return { ...DEFAULT_COLLECTION_FILTERS, ...partial };
  }

  it('filtra por estado, juego, facción, proyecto y nombre', () => {
    expect(filterCollection(items, filters({ status: 'finished' }), games)).toHaveLength(1);
    expect(filterCollection(items, filters({ game: 'game-aos' }), games).map((entry) => entry.id)).toEqual(['a', 'c']);
    expect(filterCollection(items, filters({ faction: 'faction-1' }), games).map((entry) => entry.id)).toEqual(['c']);
    expect(filterCollection(items, filters({ project: 'p1' }), games).map((entry) => entry.id)).toEqual(['a']);
    expect(filterCollection(items, filters({ project: 'none' }), games).map((entry) => entry.id)).toEqual(['b', 'c']);
    expect(filterCollection(items, filters({ query: 'alf' }), games).map((entry) => entry.id)).toEqual(['b']);
  });

  it('agrupa las miniaturas visibles por estado', () => {
    expect(groupCollectionByStatus(items).map((group) => group.status)).toEqual([
      'painting',
      'primed',
      'finished',
    ]);
  });

  it('ordena por nombre, alta y última modificación', () => {
    expect(sortCollection(items, 'name').map((entry) => collectionDisplayName(entry))).toEqual([
      'Alfa',
      'Unidad copiada',
      'Zeta',
    ]);
    expect(sortCollection(items, 'created_at').map((entry) => entry.id)).toEqual(['a', 'c', 'b']);
    expect(sortCollection(items, 'updated_at').map((entry) => entry.id)).toEqual(['b', 'a', 'c']);
  });

  it('calcula el progreso del proyecto a partir de los estados', () => {
    expect(projectProgress([])).toBe(0);
    expect(projectProgress([{ status: 'finished' }, { status: 'unassembled' }])).toBe(50);
    expect(projectProgress([{ status: 'painting' }])).toBe(75);
  });
});

describe('miniatura personalizada', () => {
  it('distingue una mini propia de una importada del catálogo', () => {
    expect(isCustomMiniature(item({ id: 'custom' }))).toBe(true);
    expect(isCustomMiniature(item({ id: 'imported', catalogMiniatureId: 'cat-1' }))).toBe(false);
  });

  it('exige nombre, juego o categoría e imagen', () => {
    expect(validateCustomMiniature({
      name: '',
      gameOrCategory: 'Otra',
      description: '',
      scheme: '',
      hasImage: true,
    }).errors).toContain('name');

    expect(validateCustomMiniature({
      name: 'Kitbash',
      gameOrCategory: '',
      description: '',
      scheme: 'Manual',
      hasImage: true,
    }).ok).toBe(false);

    expect(validateCustomMiniature({
      name: 'Kitbash',
      gameOrCategory: 'Categoría libre',
      description: 'Opcional',
      scheme: 'Esquema manual',
      hasImage: true,
    }).ok).toBe(true);
  });
});

describe('proyectos e imágenes', () => {
  it('exige nombre de proyecto y reduce el lado largo de la foto', () => {
    expect(validateProjectName('  ')).toBe(false);
    expect(validateProjectName('Banda')).toBe(true);
    expect(fitWithin(3200, 1600)).toEqual({ width: 1600, height: 800 });
    expect(fitWithin(800, 600)).toEqual({ width: 800, height: 600 });
  });
});
