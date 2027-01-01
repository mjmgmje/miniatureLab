<template>
  <AppPage
    :title="t('paints.catalogTitle')"
    :subtitle="countLabel"
    show-back
    back-href="/tabs/paints"
    :back-text="t('paints.backToPaints')"
  >
    <EmptyState
      v-if="!paintsStore.configured"
      :title="t('paints.catalogTitle')"
      :body="t('paints.supabaseMissing')"
    />
    <template v-else>
      <p class="ml-note">{{ t('paints.catalogSource') }}</p>
      <SearchFilterBar
        :model-value="paintsStore.catalogFilters.query"
        :placeholder="t('paints.searchPlaceholder')"
        :filter-label="t('paints.filters')"
        :filters-active="catalogFiltersActive"
        @update:model-value="onSearch"
        @open-filters="filtersOpen = true"
      />

      <p v-if="paintsStore.facetsError || paintsStore.errorMessage" class="ml-note">{{ paintsStore.facetsError || paintsStore.errorMessage }}</p>

      <LoadFade :pending="showSkeleton">
        <template #pending>
          <LoadingSkeleton variant="paints" />
        </template>

      <EmptyState
        v-if="!paintsStore.facetsLoading && paintsStore.facets.length === 0 && !paintsStore.facetsError && needsCatalogFilter"
        :title="t('paints.emptyTitle')"
        :body="t('paints.emptyBody')"
      >
        <router-link class="ml-btn-primary" to="/tabs/paints/new">
          {{ t('paints.addManual') }}
        </router-link>
      </EmptyState>

      <EmptyState
        v-else-if="needsCatalogFilter"
        :show-chip="false"
        :title="t('paints.catalogBrowseTitle')"
        :body="t('paints.catalogBrowseBody')"
      />

      <EmptyState
        v-else-if="shownCatalog.length === 0 && !pageLoading && !errorMessage"
        :show-chip="false"
        :title="t('paints.emptyFilteredTitle')"
        :body="t('paints.catalogEmptyFilteredBody')"
      />

      <template v-else-if="!needsCatalogFilter">
        <ItemCard
          v-for="entry in shownCatalog"
          :key="entry.id"
          :title="entry.name"
          :subtitle="catalogSubtitle(entry)"
          :swatch="catalogHex(entry) || 'var(--ml-search)'"
          :owned-label="ownedPaintIds.has(entry.id) ? t('paints.inInventory') : ''"
          :trailing="ownedPaintIds.has(entry.id) ? 'owned' : 'add'"
          :action-label="ownedPaintIds.has(entry.id) ? t('paints.inInventory') : t('paints.addFromCatalog')"
          :action-disabled="busyId === entry.id"
          size="dense"
          @action="onAdd(entry.id)"
        />

        <LoadMore
          v-if="hasMore && !pageLoading"
          :label="t('paints.showMore')"
          @click="showMore"
        />
      </template>
      </LoadFade>
      <p v-if="errorMessage" class="ml-note">{{ errorMessage }}</p>
    </template>

    <FilterSheetModal
      :open="filtersOpen"
      :title="t('paints.filters')"
      :close-label="t('common.close')"
      :clear-label="t('paints.clearFilters')"
      @close="filtersOpen = false"
      @clear="resetCatalogFilters"
    >
      <FilterSelect
        :label="t('paints.brand')"
        :model-value="paintsStore.catalogFilters.brand"
        :options="brandFilterOptions"
        @update:model-value="onBrand"
      />
      <FilterSelect
        :label="t('paints.range')"
        :model-value="paintsStore.catalogFilters.range"
        :options="rangeFilterOptions"
        @update:model-value="onRange"
      />
    </FilterSheetModal>
  </AppPage>
</template>

<script setup lang="ts">
import { onIonViewWillEnter } from '@ionic/vue';
import { computed, ref, watch, onUnmounted } from 'vue';
import { useI18n } from 'vue-i18n';

import AppPage from '@/components/AppPage.vue';
import EmptyState from '@/components/EmptyState.vue';
import FilterSelect, { type FilterSelectOption } from '@/components/FilterSelect.vue';
import FilterSheetModal from '@/components/FilterSheetModal.vue';
import ItemCard from '@/components/ItemCard.vue';
import LoadFade from '@/components/LoadFade.vue';
import LoadMore from '@/components/LoadMore.vue';
import LoadingSkeleton from '@/components/LoadingSkeleton.vue';
import SearchFilterBar from '@/components/SearchFilterBar.vue';
import { cacheScope, CATALOG_TTL, fetchCached, readSnapshot } from '@/services/dataCache';
import { listPaintPage, type PaintPage } from '@/services/paintService';
import {
  isPaintHex,
  type CatalogPaint,
} from '@/domain/paint';
import { usePaintsStore } from '@/stores/paints';

const { t } = useI18n();
const paintsStore = usePaintsStore();
const busyId = ref<string | null>(null);
const errorMessage = ref<string | null>(null);
const filtersOpen = ref(false);

const brands = computed(() => [...new Set(paintsStore.facets.map((row) => row.brandName))]);
const ranges = computed(() => [...new Set(paintsStore.facets
  .filter((row) => paintsStore.catalogFilters.brand === 'all' || row.brandName === paintsStore.catalogFilters.brand)
  .flatMap((row) => row.rangeName ? [row.rangeName] : []))].sort());
const brandFilterOptions = computed<FilterSelectOption[]>(() => [
  { value: 'all', label: t('common.all') },
  ...brands.value.map((brand) => ({ value: brand, label: brand })),
]);
const rangeFilterOptions = computed<FilterSelectOption[]>(() => [
  { value: 'all', label: t('common.all') },
  ...ranges.value.map((range) => ({ value: range, label: range })),
]);
const shownCatalog = ref<CatalogPaint[]>([]);
const hasMore = ref(false);
const pageLoading = ref(false);
const needsCatalogFilter = computed(() => !paintsStore.catalogFilters.query.trim()
  && paintsStore.catalogFilters.brand === 'all' && paintsStore.catalogFilters.range === 'all');
const catalogFiltersActive = computed(() => paintsStore.catalogFilters.brand !== 'all' || paintsStore.catalogFilters.range !== 'all');
const ownedPaintIds = computed(() => new Set(paintsStore.paints.map((paint) => paint.paintId).filter(Boolean)));
const showSkeleton = computed(() => pageLoading.value && !shownCatalog.value.length && !needsCatalogFilter.value);
const countLabel = computed(() => {
  if (paintsStore.catalogFilters.query.trim() || paintsStore.facetsLoading) return '';
  const count = paintsStore.facets.filter((row) =>
    (paintsStore.catalogFilters.brand === 'all' || row.brandName === paintsStore.catalogFilters.brand)
    && (paintsStore.catalogFilters.range === 'all' || row.rangeName === paintsStore.catalogFilters.range))
    .reduce((sum, row) => sum + row.count, 0);
  return count === 1 ? t('paints.countOne') : t('paints.countMany', { count });
});
let epoch = 0;
let timer: ReturnType<typeof setTimeout> | undefined;
const filters = () => ({ ...paintsStore.catalogFilters, query: paintsStore.catalogFilters.query.trim() });
async function loadPage(offset: number): Promise<void> {
  if (!cacheScope.value || needsCatalogFilter.value) return;
  const version = epoch;
  const input = filters();
  const key = 'paint-page:' + JSON.stringify(input) + ':' + offset;
  pageLoading.value = true;
  errorMessage.value = null;
  const apply = (page: PaintPage) => {
    shownCatalog.value = [...shownCatalog.value.slice(0, offset), ...page.entries];
    hasMore.value = page.hasMore;
  };
  try {
    const saved = readSnapshot<PaintPage>(key);
    if (saved) apply(saved.value);
    const page = await fetchCached(key, CATALOG_TTL, () => listPaintPage(input, offset));
    if (version === epoch) apply(page);
  } catch (error) {
    if (version === epoch) errorMessage.value = String(error instanceof Error ? error.message : error);
  } finally { if (version === epoch) pageLoading.value = false; }
}
function reset(): void {
  epoch++;
  if (timer) clearTimeout(timer);
  shownCatalog.value = [];
  hasMore.value = false;
  errorMessage.value = null;
  pageLoading.value = !needsCatalogFilter.value && Boolean(cacheScope.value);
  if (pageLoading.value) timer = setTimeout(() => void loadPage(0), 250);
}
watch(() => JSON.stringify(filters()), reset);
watch(cacheScope, reset, { flush: 'sync' });
onUnmounted(() => { epoch++; if (timer) clearTimeout(timer); });
onIonViewWillEnter(() => {
  void paintsStore.refreshFacets();
  void paintsStore.refresh();
  if (!shownCatalog.value.length && !pageLoading.value) void loadPage(0);
});
function showMore(): void {
  if (!pageLoading.value && hasMore.value) void loadPage(shownCatalog.value.length);
}

function catalogHex(entry: CatalogPaint): string | null {
  const hex = entry.hexApprox?.trim() ?? '';
  return isPaintHex(hex) ? hex : null;
}

function catalogSubtitle(entry: CatalogPaint): string {
  return [entry.brandName, entry.rangeName, entry.reference].filter(Boolean).join(' · ');
}

function onSearch(value: string): void {
  paintsStore.setCatalogFilters({ query: value });
}

function onBrand(value: string): void {
  paintsStore.setCatalogFilters({
    brand: value || 'all',
    range: 'all',
  });
}

function onRange(value: string): void {
  paintsStore.setCatalogFilters({ range: value || 'all' });
}

function resetCatalogFilters(): void {
  paintsStore.setCatalogFilters({ brand: 'all', range: 'all' });
}

async function onAdd(paintId: string): Promise<void> {
  busyId.value = paintId;
  errorMessage.value = null;
  try {
    await paintsStore.addFromCatalog(paintId);
  } catch (error) {
    errorMessage.value = error instanceof Error ? error.message : t('paints.loadError');
  } finally {
    busyId.value = null;
  }
}
</script>
