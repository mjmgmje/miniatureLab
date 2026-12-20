import { defineStore } from 'pinia';
import { computed, ref } from 'vue';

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
  listCatalogMiniatures,
  listFactions,
  listGames,
  type CatalogMiniatureOption,
} from '@/services/catalogLookupService';
import {
  addCatalogMiniature,
  addMiniaturePhoto,
  createCustomMiniature,
  deleteCollectionItem,
  getCollectionItem,
  listCollection,
  listMiniaturePhotos,
  resolveItemImageUrl,
  updateCollectionItem,
  type CollectionPhoto,
} from '@/services/collectionService';
import { useAppStore } from '@/stores/app';

export const useCollectionStore = defineStore('collection', () => {
  const configured = computed(() => isSupabaseConfigured());
  const loading = ref(false);
  const errorMessage = ref<string | null>(null);
  const items = ref<CollectionItem[]>([]);
  const games = ref<CatalogGameRef[]>([]);
  const factions = ref<CatalogFactionRef[]>([]);
  const catalog = ref<CatalogMiniatureOption[]>([]);
  const catalogImageUrls = ref<Record<string, string>>({});
  const catalogLoading = ref(false);
  const catalogError = ref<string | null>(null);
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

  function setError(error: unknown): void {
    errorMessage.value = error instanceof Error ? error.message : 'No se pudo cargar la colección.';
  }

  async function refreshLookups(): Promise<void> {
    if (!configured.value) {
      games.value = [];
      factions.value = [];
      catalog.value = [];
      catalogImageUrls.value = {};
      return;
    }

    const [nextGames, nextFactions, nextCatalog, nextCatalogImages] = await Promise.all([
      listGames(),
      listFactions(),
      listCatalogMiniatures(),
      listCatalogImageUrls(),
    ]);
    games.value = nextGames;
    factions.value = nextFactions;
    catalog.value = nextCatalog;
    catalogImageUrls.value = nextCatalogImages;
  }

  async function refreshCatalog(): Promise<void> {
    if (!configured.value || catalogLoading.value) {
      return;
    }
    catalogLoading.value = true;
    catalogError.value = null;
    try {
      await refreshLookups();
    } catch (error) {
      catalogError.value = error instanceof Error ? error.message : 'No se pudo cargar el catálogo.';
    } finally {
      catalogLoading.value = false;
    }
  }

  async function refresh(): Promise<void> {
    errorMessage.value = null;
    if (!configured.value) {
      items.value = [];
      return;
    }

    loading.value = true;
    try {
      items.value = await listCollection();
      await refreshLookups();
      const urls: Record<string, string> = {};
      await Promise.all(
        items.value.map(async (item) => {
          const url = await resolveItemImageUrl(item);
          if (url) {
            urls[item.id] = url;
          }
        }),
      );
      imageUrls.value = urls;
    } catch (error) {
      setError(error);
    } finally {
      loading.value = false;
    }
  }

  async function loadItem(id: string): Promise<CollectionItem | null> {
    return getCollectionItem(id);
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
    await refresh();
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
    await refresh();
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
    await refresh();
    return updated;
  }

  async function removeItem(id: string): Promise<void> {
    await deleteCollectionItem(id);
    await refresh();
  }

  async function photosFor(id: string): Promise<CollectionPhoto[]> {
    return listMiniaturePhotos(id);
  }

  async function addPhoto(id: string, file: File): Promise<void> {
    await addMiniaturePhoto(id, file);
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
    catalog,
    catalogImageUrls,
    catalogLoading,
    catalogError,
    refreshCatalog,
    filters,
    sort,
    imageUrls,
    visibleItems,
    refresh,
    loadItem,
    addFromCatalog,
    addCustom,
    saveItem,
    removeItem,
    photosFor,
    addPhoto,
    setFilters,
    setSort,
  };
});
