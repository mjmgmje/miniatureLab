import { defineStore } from 'pinia';
import { computed, ref } from 'vue';

import { useCachedResource } from '@/composables/useCachedResource';
import { isSupabaseConfigured } from '@/config/publicEnv';
import {
  DEFAULT_CATALOG_PAINT_FILTERS,
  DEFAULT_PAINT_FILTERS,
  filterUserPaints,
  sortUserPaints,
  type CatalogPaint,
  type CatalogPaintFilters,
  type PaintFilters,
  type PaintStatus,
  type UserPaint,
} from '@/domain/paint';
import { cacheScope, fetchCached, readSnapshot, replaceSnapshot, CATALOG_TTL, USER_TTL } from '@/services/dataCache';
import {
  addCatalogPaint,
  createManualPaint,
  deleteUserPaint,
  getUserPaint,
  listCatalogPaints,
  listPaintFacets,
  type PaintFacet,
  listUserPaints,
  updateUserPaint,
} from '@/services/paintService';

export const usePaintsStore = defineStore('paints', () => {
  const configured = computed(() => isSupabaseConfigured());
  const resource = useCachedResource('paints', () => [] as UserPaint[], USER_TTL, listUserPaints);
  const facetsResource = useCachedResource('paint-facets', () => [] as PaintFacet[], CATALOG_TTL, listPaintFacets);
  const catalogResource = useCachedResource('paint-catalog', () => [] as CatalogPaint[], CATALOG_TTL, listCatalogPaints);
  const { data: paints, loading, error: errorMessage } = resource;
  const { data: catalog, loading: catalogLoading, error: catalogError } = catalogResource;
  const filters = ref<PaintFilters>({ ...DEFAULT_PAINT_FILTERS });
  const catalogFilters = ref<CatalogPaintFilters>({ ...DEFAULT_CATALOG_PAINT_FILTERS });

  const visiblePaints = computed(() =>
    sortUserPaints(filterUserPaints(paints.value, filters.value)),
  );

  const refresh = () => resource.refresh();
  const refreshCatalog = () => catalogResource.refresh();
  function peekPaint(id: string): UserPaint | null {
    const list = paints.value.find((row) => row.id === id);
    const snapshot = readSnapshot<UserPaint | null>('paint-detail:' + id);
    const detail = snapshot?.value;
    if (snapshot && detail === null && Date.now() - snapshot.at < USER_TTL) return null;
    if (detail && (!list || detail.updatedAt > list.updatedAt)) return detail;
    return list ?? null;
  }

  async function loadPaint(id: string): Promise<UserPaint | null> {
    const cached = peekPaint(id);
    if (cached && resource.fresh() && paints.value.some((row) => row.id === id)) return cached;
    try { return await fetchCached('paint-detail:' + id, USER_TTL, () => getUserPaint(id)); }
    catch (error) { if (cached && cacheScope.value === cached.userId) return cached; throw error; }
  }
  function upsert(paint: UserPaint): void {
    if (paint.userId !== cacheScope.value) return;
    replaceSnapshot('paint-detail:' + paint.id, paint);
    resource.update((rows) => [paint, ...rows.filter((row) => row.id !== paint.id)]);
  }

  async function addManual(input: {
    name: string;
    brand: string;
    reference: string;
    hex: string;
    status: PaintStatus;
    notes: string;
  }): Promise<UserPaint> {
    const created = await createManualPaint(input);
    upsert(created);
    return created;
  }

  async function addFromCatalog(paintId: string): Promise<UserPaint> {
    const created = await addCatalogPaint(paintId);
    upsert(created);
    return created;
  }

  async function savePaint(
    id: string,
    patch: {
      manualName?: string | null;
      manualBrand?: string | null;
      manualReference?: string | null;
      manualHex?: string | null;
      status?: PaintStatus;
      notes?: string | null;
    },
  ): Promise<UserPaint> {
    const updated = await updateUserPaint(id, patch);
    upsert(updated);
    return updated;
  }

  async function removePaint(id: string): Promise<void> {
    const owner = cacheScope.value;
    await deleteUserPaint(id);
    if (owner === cacheScope.value) {
      replaceSnapshot('paint-detail:' + id, null);
      resource.update((rows) => rows.filter((row) => row.id !== id));
    }
  }

  function setFilters(next: Partial<PaintFilters>): void {
    filters.value = { ...filters.value, ...next };
  }

  function setCatalogFilters(next: Partial<CatalogPaintFilters>): void {
    catalogFilters.value = { ...catalogFilters.value, ...next };
  }

  return {
    configured,
    loading,
    errorMessage,
    paints,
    hasInventory: resource.initialized,
    catalog,
    catalogLoading,
    facets: facetsResource.data,
    facetsLoading: facetsResource.loading,
    facetsError: facetsResource.error,
    refreshFacets: facetsResource.refresh,
    catalogError,
    refreshCatalog,
    filters,
    catalogFilters,
    visiblePaints,
    refresh,
    loadPaint,
    peekPaint,
    addManual,
    addFromCatalog,
    savePaint,
    removePaint,
    setFilters,
    setCatalogFilters,
  };
});
