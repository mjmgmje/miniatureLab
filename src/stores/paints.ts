import { defineStore } from 'pinia';
import { computed, ref } from 'vue';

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
import {
  addCatalogPaint,
  createManualPaint,
  deleteUserPaint,
  getUserPaint,
  listCatalogPaints,
  listUserPaints,
  updateUserPaint,
} from '@/services/paintService';

export const usePaintsStore = defineStore('paints', () => {
  const configured = computed(() => isSupabaseConfigured());
  const loading = ref(false);
  const errorMessage = ref<string | null>(null);
  const paints = ref<UserPaint[]>([]);
  const catalog = ref<CatalogPaint[]>([]);
  const filters = ref<PaintFilters>({ ...DEFAULT_PAINT_FILTERS });
  const catalogFilters = ref<CatalogPaintFilters>({ ...DEFAULT_CATALOG_PAINT_FILTERS });

  const visiblePaints = computed(() =>
    sortUserPaints(filterUserPaints(paints.value, filters.value)),
  );

  function setError(error: unknown): void {
    errorMessage.value = error instanceof Error ? error.message : 'No se pudo cargar el inventario de pinturas.';
  }

  async function refresh(): Promise<void> {
    errorMessage.value = null;
    if (!configured.value) {
      paints.value = [];
      catalog.value = [];
      return;
    }

    loading.value = true;
    try {
      const [nextPaints, nextCatalog] = await Promise.all([
        listUserPaints(),
        listCatalogPaints(),
      ]);
      paints.value = nextPaints;
      catalog.value = nextCatalog;
    } catch (error) {
      setError(error);
    } finally {
      loading.value = false;
    }
  }

  async function refreshInventory(): Promise<void> {
    errorMessage.value = null;
    if (!configured.value) {
      paints.value = [];
      return;
    }
    try {
      paints.value = await listUserPaints();
    } catch (error) {
      setError(error);
    }
  }

  async function loadPaint(id: string): Promise<UserPaint | null> {
    return getUserPaint(id);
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
    await refresh();
    return created;
  }

  async function addFromCatalog(paintId: string): Promise<UserPaint> {
    const created = await addCatalogPaint(paintId);
    const index = paints.value.findIndex((paint) => paint.id === created.id);
    if (index >= 0) {
      paints.value.splice(index, 1, created);
    } else {
      paints.value = [...paints.value, created];
    }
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
    await refresh();
    return updated;
  }

  async function removePaint(id: string): Promise<void> {
    await deleteUserPaint(id);
    await refresh();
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
    catalog,
    filters,
    catalogFilters,
    visiblePaints,
    refresh,
    refreshInventory,
    loadPaint,
    addManual,
    addFromCatalog,
    savePaint,
    removePaint,
    setFilters,
    setCatalogFilters,
  };
});
