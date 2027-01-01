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

      <p v-if="paintsStore.catalogError || paintsStore.errorMessage" class="ml-note">{{ paintsStore.catalogError || paintsStore.errorMessage }}</p>

      <LoadFade :pending="showSkeleton">
        <template #pending>
          <LoadingSkeleton variant="paints" />
        </template>

      <EmptyState
        v-if="paintsStore.catalog.length === 0"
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
        v-else-if="visibleCatalog.length === 0"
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
          v-if="hasMore"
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
import { computed, ref } from 'vue';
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
import { usePagedList } from '@/composables/usePagedList';
import {
  catalogBrandNames,
  catalogRangeNames,
  filterCatalogPaints,
  isPaintHex,
  type CatalogPaint,
} from '@/domain/paint';
import { usePaintsStore } from '@/stores/paints';

const { t } = useI18n();
const paintsStore = usePaintsStore();
const busyId = ref<string | null>(null);
const errorMessage = ref<string | null>(null);
const filtersOpen = ref(false);

const brands = computed(() => catalogBrandNames(paintsStore.catalog));
const ranges = computed(() =>
  catalogRangeNames(paintsStore.catalog, paintsStore.catalogFilters.brand),
);
const brandFilterOptions = computed<FilterSelectOption[]>(() => [
  { value: 'all', label: t('common.all') },
  ...brands.value.map((brand) => ({ value: brand, label: brand })),
]);
const rangeFilterOptions = computed<FilterSelectOption[]>(() => [
  { value: 'all', label: t('common.all') },
  ...ranges.value.map((range) => ({ value: range, label: range })),
]);
const visibleCatalog = computed(() =>
  filterCatalogPaints(paintsStore.catalog, paintsStore.catalogFilters),
);
const catalogFilterKey = computed(() => [
  paintsStore.catalogFilters.query,
  paintsStore.catalogFilters.brand,
  paintsStore.catalogFilters.range,
]);
const { shown: shownCatalog, hasMore, showMore } = usePagedList(visibleCatalog, catalogFilterKey);
const needsCatalogFilter = computed(
  () =>
    paintsStore.catalog.length > 0
    && !paintsStore.catalogFilters.query.trim()
    && paintsStore.catalogFilters.brand === 'all',
);
const catalogFiltersActive = computed(
  () =>
    paintsStore.catalogFilters.brand !== 'all' || paintsStore.catalogFilters.range !== 'all',
);
const ownedPaintIds = computed(
  () => new Set(paintsStore.paints.map((paint) => paint.paintId).filter(Boolean)),
);
const showSkeleton = computed(
  () => paintsStore.catalogLoading && paintsStore.catalog.length === 0,
);
const countLabel = computed(() => {
  if (showSkeleton.value) {
    return '';
  }
  const count = paintsStore.catalog.length;
  return count === 1 ? t('paints.countOne') : t('paints.countMany', { count });
});

onIonViewWillEnter(() => {
  void paintsStore.refreshCatalog();
  void paintsStore.refresh();
});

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
