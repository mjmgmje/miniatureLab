import { createPinia, setActivePinia } from 'pinia';
import { afterEach, beforeEach, describe, expect, it, vi } from 'vitest';

import type { CollectionItem } from '@/domain/collection';
import { setCacheScope } from '@/services/dataCache';
import { useCollectionStore } from '@/stores/collection';
import { usePaintsStore } from '@/stores/paints';
import { useProjectsStore } from '@/stores/projects';

const mocks = vi.hoisted(() => ({
  collection: vi.fn(), games: vi.fn(), factions: vi.fn(), catalogImages: vi.fn(),
  updateItem: vi.fn(), projects: vi.fn(), signPaths: vi.fn(), paints: vi.fn(), paintCatalog: vi.fn(), facets: vi.fn(),
}));
vi.mock('@/services/catalogLookupService', () => ({
  listGames: mocks.games, listFactions: mocks.factions, listCatalogImageUrls: mocks.catalogImages,
}));
vi.mock('@/services/collectionService', () => ({
  listCollection: mocks.collection, updateCollectionItem: mocks.updateItem,
  addCatalogMiniature: vi.fn(), createCustomMiniature: vi.fn(), deleteCollectionItem: vi.fn(), getCollectionItem: vi.fn(),
}));
vi.mock('@/services/projectService', () => ({
  listProjects: mocks.projects, createProject: vi.fn(), deleteProject: vi.fn(), getProject: vi.fn(),
  setProjectCover: vi.fn(), updateProject: vi.fn(),
}));
vi.mock('@/services/paintService', () => ({
  listUserPaints: mocks.paints, listCatalogPaints: mocks.paintCatalog, listPaintFacets: mocks.facets, addCatalogPaint: vi.fn(),
  createManualPaint: vi.fn(), deleteUserPaint: vi.fn(), getUserPaint: vi.fn(), updateUserPaint: vi.fn(),
}));
vi.mock('@/services/storageService', () => ({ PRIVATE_BUCKET: 'user-private', signPaths: mocks.signPaths }));

describe('separated page data', () => {
  beforeEach(() => {
    localStorage.clear();
    setCacheScope('owner');
    setActivePinia(createPinia());
    vi.clearAllMocks();
    for (const mock of [mocks.collection, mocks.games, mocks.factions, mocks.projects, mocks.paints, mocks.paintCatalog, mocks.facets]) mock.mockResolvedValue([]);
    mocks.signPaths.mockResolvedValue({});
  });
  afterEach(() => setCacheScope(null));

  it('shares one collection query between the collection and projects pages and does not resolve catalog images', async () => {
    const collection = useCollectionStore();
    const projects = useProjectsStore();
    await Promise.all([collection.refresh(), projects.refresh()]);
    expect(mocks.collection).toHaveBeenCalledTimes(1);
    expect(mocks.games).toHaveBeenCalledTimes(1);
    expect(mocks.factions).toHaveBeenCalledTimes(1);
    expect(mocks.catalogImages).not.toHaveBeenCalled();
    await collection.refresh();
    expect(mocks.collection).toHaveBeenCalledTimes(1);
  });

  it('uses the confirmed collection mutation without a full refresh', async () => {
    const original = { id: 'm1', userId: 'owner', customImagePath: null, status: 'unassembled' } as CollectionItem;
    mocks.collection.mockResolvedValue([original]);
    mocks.updateItem.mockResolvedValue({ ...original, status: 'finished' });
    const collection = useCollectionStore();
    await collection.refreshItems();
    await collection.saveItem('m1', { status: 'finished' });
    expect(collection.items[0]?.status).toBe('finished');
    expect(mocks.collection).toHaveBeenCalledTimes(1);
  });

  it('loads the paint inventory independently of the catalog', async () => {
    const paints = usePaintsStore();
    await paints.refresh();
    expect(mocks.paints).toHaveBeenCalledTimes(1);
    expect(mocks.paintCatalog).not.toHaveBeenCalled();
    await paints.refreshFacets();
    expect(mocks.facets).toHaveBeenCalledTimes(1);
    expect(mocks.paintCatalog).not.toHaveBeenCalled();
  });
});
