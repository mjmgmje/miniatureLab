import { defineStore } from 'pinia';
import { computed, ref, watch } from 'vue';

import { useCachedResource } from '@/composables/useCachedResource';
import { isSupabaseConfigured } from '@/config/publicEnv';
import {
  DEFAULT_COLLECTION_FILTERS,
  filterCollection,
  sortCollection,
} from '@/domain/collection';
import type { CatalogFactionRef, CatalogGameRef,
  CollectionFilters,
  CollectionItem,
  CollectionSort,
  CollectionStatus } from '@/domain/collection';
import {
  listCatalogImageUrls,
  listFactions,
  listGames,
  type CatalogMiniatureOption,
} from '@/services/catalogLookupService';
import {
  addCatalogMiniature,
  createCustomMiniature,
  deleteCollectionItem,
  getCollectionItem,
  listCollection,
  updateCollectionItem,
} from '@/services/collectionService';
import { cacheScope, fetchCached, readSnapshot, replaceSnapshot, cacheGeneration, CATALOG_TTL, USER_TTL } from '@/services/dataCache';
import { PRIVATE_BUCKET, signPaths } from '@/services/storageService';
import { useAppStore } from '@/stores/app';

export const useCollectionStore = defineStore('collection', () => {
  const configured = computed(() => isSupabaseConfigured());
  const resource = useCachedResource('collection', () => [] as CollectionItem[], USER_TTL, listCollection);
  const gameResource = useCachedResource('games', () => [] as CatalogGameRef[], CATALOG_TTL, listGames);
  const factionResource = useCachedResource('factions', () => [] as CatalogFactionRef[], CATALOG_TTL, listFactions);
  const { data: items, loading, error: errorMessage } = resource;
  const games = gameResource.data;
  const factions = factionResource.data;
  const filters = ref<CollectionFilters>({ ...DEFAULT_COLLECTION_FILTERS });
  const sort = ref<CollectionSort>('updated_at');
  const imageUrls = ref<Record<string, string>>({});

  const visibleItems = computed(() => {
    const locale = useAppStore().locale;
    return sortCollection(
      filterCollection(items.value, filters.value, games.value, locale),
      sort.value,
      locale,
    );
  });

  const imageQueue = new Map<string, CollectionItem>();
  const imageTimes = new Map<string, number>();
  let imageTimer: ReturnType<typeof setTimeout> | null = null;
  watch(cacheScope, () => {
    imageUrls.value = {};
    imageQueue.clear();
    imageTimes.clear();
    if (imageTimer) clearTimeout(imageTimer);
    imageTimer = null;
  }, { flush: 'sync' });

  async function refreshLookups(): Promise<void> {
    await Promise.all([gameResource.refresh(), factionResource.refresh()]);
  }
  async function refreshItems(): Promise<void> {
    await resource.refresh();
  }
  async function refresh(): Promise<void> {
    await Promise.all([refreshItems(), refreshLookups()]);
  }

  // Batches visible cards rather than resolving the entire collection every time.
  function requestImage(item: CollectionItem): void {
    if (!cacheScope.value || Date.now() - (imageTimes.get(item.id) ?? 0) < 5 * 60_000) return;
    imageQueue.set(item.id, item);
    if (!imageTimer) imageTimer = setTimeout(() => { void flushImages(); }, 30);
  }
  async function flushImages(): Promise<void> {
    imageTimer = null;
    const epoch = cacheGeneration();
    const owner = cacheScope.value;
    const batch = [...imageQueue.values()];
    imageQueue.clear();
    if (!owner || !batch.length) return;
    batch.forEach((item) => imageTimes.set(item.id, Date.now()));
    try {
      const custom = await signPaths(PRIVATE_BUCKET, batch.flatMap((item) => item.customImagePath ? [item.customImagePath] : []));
      const catalog = await listCatalogImageUrls(batch.flatMap((item) =>
        item.catalogMiniatureId && !(item.customImagePath && custom[item.customImagePath]) ? [item.catalogMiniatureId] : []));
      if (epoch !== cacheGeneration()) return;
      const urls = { ...imageUrls.value };
      for (const item of batch) {
        const url = (item.customImagePath && custom[item.customImagePath]) || (item.catalogMiniatureId && catalog[item.catalogMiniatureId]);
        if (url) urls[item.id] = url;
        else { delete urls[item.id]; imageTimes.delete(item.id); }
      }
      imageUrls.value = urls;
    } catch { if (epoch === cacheGeneration()) batch.forEach((item) => imageTimes.delete(item.id)); }
  }

  function peekItem(id: string): CollectionItem | null {
    const list = items.value.find((row) => row.id === id);
    const snapshot = readSnapshot<CollectionItem | null>('collection-detail:' + id);
    const detail = snapshot?.value;
    if (snapshot && detail === null && Date.now() - snapshot.at < USER_TTL) return null;
    if (detail && (!list || detail.updatedAt > list.updatedAt)) return detail;
    return list ?? null;
  }

  async function loadItem(id: string): Promise<CollectionItem | null> {
    const cached = peekItem(id);
    if (cached && resource.fresh() && items.value.some((row) => row.id === id)) return cached;
    try { return await fetchCached('collection-detail:' + id, USER_TTL, () => getCollectionItem(id)); }
    catch (error) { if (cached && cacheScope.value === cached.userId) return cached; throw error; }
  }

  function upsert(item: CollectionItem): void {
    if (item.userId !== cacheScope.value) return;
    replaceSnapshot('collection-detail:' + item.id, item);
    const previous = items.value.find((row) => row.id === item.id);
    if (previous?.customImagePath !== item.customImagePath) {
      imageTimes.delete(item.id);
      const urls = { ...imageUrls.value };
      delete urls[item.id];
      imageUrls.value = urls;
      requestImage(item);
    }
    resource.update((rows) => [item, ...rows.filter((row) => row.id !== item.id)]);
  }

  function updateProjectReferences(id: string, name: string | null): void {
    resource.update((rows) => rows.map((row) => row.projectId === id
      ? { ...row, projectId: name === null ? null : id, projectName: name } : row));
  }

  async function addFromCatalog(
    option: CatalogMiniatureOption,
    customName?: string,
    projectId?: string | null,
  ): Promise<CollectionItem> {
    const created = await addCatalogMiniature({
      catalogMiniatureId: option.id,
      snapshotName: option.nameEs?.trim() || option.nameEn,
      snapshotFaction: option.factionNameEs?.trim() || option.factionNameEn,
      customName,
      projectId,
    });
    upsert(created);
    return created;
  }

  async function addCustom(input: {
    name: string;
    gameOrCategory: string;
    description: string;
    scheme: string;
    image: File;
    rulesheet: File | null;
  }): Promise<CollectionItem> {
    const created = await createCustomMiniature(input);
    upsert(created);
    return created;
  }

  async function saveItem(
    id: string,
    patch: {
      customName?: string | null;
      status?: CollectionStatus;
      notes?: string | null;
      startedOn?: string | null;
      finishedOn?: string | null;
      projectId?: string | null;
      customDescription?: string | null;
      customScheme?: string | null;
      customGameLabel?: string | null;
    },
  ): Promise<CollectionItem> {
    const updated = await updateCollectionItem(id, patch);
    upsert(updated);
    return updated;
  }

  async function removeItem(id: string): Promise<void> {
    const owner = cacheScope.value;
    await deleteCollectionItem(id);
    if (owner === cacheScope.value) {
      replaceSnapshot('collection-detail:' + id, null);
      resource.update((rows) => rows.filter((row) => row.id !== id));
    }
  }

  function setFilters(next: Partial<CollectionFilters>): void {
    filters.value = { ...filters.value, ...next };
  }

  function setSort(next: CollectionSort): void {
    sort.value = next;
  }

  return {
    configured,
    loading,
    errorMessage,
    items,
    games,
    factions,
    refreshLookups,
    refreshItems,
    requestImage,
    updateProjectReferences,
    filters,
    sort,
    hasItems: resource.initialized,
    imageUrls,
    visibleItems,
    refresh,
    loadItem,
    peekItem,
    addFromCatalog,
    addCustom,
    saveItem,
    removeItem,
    setFilters,
    setSort,
  };
});
