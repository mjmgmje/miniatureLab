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
      <div class="ml-search-row">
        <label class="ml-search">
          <ion-icon :icon="searchOutline" aria-hidden="true" />
          <input
            :value="paintsStore.catalogFilters.query"
            type="search"
            :placeholder="t('paints.searchPlaceholder')"
            :aria-label="t('paints.searchPlaceholder')"
            @input="onSearch"
          >
        </label>
        <button
          class="ml-filter-button"
          :class="{ 'is-active': catalogFiltersActive }"
          type="button"
          :aria-label="t('paints.filters')"
          @click="filtersOpen = true"
        >
          <ion-icon :icon="funnelOutline" />
        </button>
      </div>

      <p v-if="paintsStore.errorMessage" class="ml-note">{{ paintsStore.errorMessage }}</p>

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
        <article
          v-for="entry in shownCatalog"
          :key="entry.id"
          class="ml-surface ml-catalog-paint"
          :class="{ 'is-owned': ownedPaintIds.has(entry.id) }"
        >
          <span
            class="ml-paint-swatch"
            :style="{ background: catalogHex(entry) || 'var(--ml-search)' }"
          />
          <div class="ml-catalog-paint-copy">
            <h2>{{ entry.name }}</h2>
            <p class="ml-muted">
              {{ entry.brandName }}
              <span v-if="entry.rangeName"> · {{ entry.rangeName }}</span>
              <span v-if="entry.reference"> · {{ entry.reference }}</span>
            </p>
            <span v-if="ownedPaintIds.has(entry.id)" class="ml-owned-chip">
              <ion-icon :icon="checkmarkOutline" aria-hidden="true" />
              {{ t('paints.inInventory') }}
            </span>
          </div>
          <span
            v-if="ownedPaintIds.has(entry.id)"
            class="ml-catalog-owned"
            :aria-label="t('paints.inInventory')"
          >
            <ion-icon :icon="checkmarkOutline" aria-hidden="true" />
          </span>
          <button
            v-else
            class="ml-catalog-add"
            type="button"
            :disabled="busyId === entry.id"
            :aria-label="t('paints.addFromCatalog')"
            @click="onAdd(entry.id)"
          >
            <ion-icon :icon="addOutline" aria-hidden="true" />
          </button>
        </article>

        <button
          v-if="shownCatalog.length < visibleCatalog.length"
          class="ml-load-more"
          type="button"
          @click="shownCount += PAGE_SIZE"
        >
          {{ t('paints.showMore') }}
        </button>
      </template>
      </LoadFade>
      <p v-if="errorMessage" class="ml-note">{{ errorMessage }}</p>
    </template>

    <ion-modal :is-open="filtersOpen" @did-dismiss="filtersOpen = false">
      <ion-header>
        <ion-toolbar>
          <ion-title>{{ t('paints.filters') }}</ion-title>
          <ion-buttons slot="end">
            <button class="ml-modal-close" type="button" @click="filtersOpen = false">
              {{ t('common.close') }}
            </button>
          </ion-buttons>
        </ion-toolbar>
      </ion-header>
      <ion-content>
        <div class="ml-filter-sheet">
          <ion-select
            :label="t('paints.brand')"
            label-placement="stacked"
            :value="paintsStore.catalogFilters.brand"
            interface="popover"
            @ion-change="onBrand"
          >
            <ion-select-option value="all">{{ t('common.all') }}</ion-select-option>
            <ion-select-option v-for="brand in brands" :key="brand" :value="brand">
              {{ brand }}
            </ion-select-option>
          </ion-select>
          <ion-select
            :label="t('paints.range')"
            label-placement="stacked"
            :value="paintsStore.catalogFilters.range"
            interface="popover"
            @ion-change="onRange"
          >
            <ion-select-option value="all">{{ t('common.all') }}</ion-select-option>
            <ion-select-option v-for="range in ranges" :key="range" :value="range">
              {{ range }}
            </ion-select-option>
          </ion-select>
          <button class="ml-btn-secondary" type="button" @click="resetCatalogFilters">
            {{ t('paints.clearFilters') }}
          </button>
        </div>
      </ion-content>
    </ion-modal>
  </AppPage>
</template>

<script setup lang="ts">
import {
  IonButtons,
  IonContent,
  IonHeader,
  IonIcon,
  IonModal,
  IonSelect,
  IonSelectOption,
  IonTitle,
  IonToolbar,
  onIonViewWillEnter,
} from '@ionic/vue';
import { addOutline, checkmarkOutline, funnelOutline, searchOutline } from 'ionicons/icons';
import { computed, ref, watch } from 'vue';
import { useI18n } from 'vue-i18n';

import AppPage from '@/components/AppPage.vue';
import EmptyState from '@/components/EmptyState.vue';
import LoadFade from '@/components/LoadFade.vue';
import LoadingSkeleton from '@/components/LoadingSkeleton.vue';
import {
  catalogBrandNames,
  catalogRangeNames,
  filterCatalogPaints,
  isPaintHex,
  type CatalogPaint,
} from '@/domain/paint';
import { usePaintsStore } from '@/stores/paints';

const PAGE_SIZE = 40;

const { t } = useI18n();
const paintsStore = usePaintsStore();
const busyId = ref<string | null>(null);
const errorMessage = ref<string | null>(null);
const filtersOpen = ref(false);
const shownCount = ref(PAGE_SIZE);

const brands = computed(() => catalogBrandNames(paintsStore.catalog));
const ranges = computed(() =>
  catalogRangeNames(paintsStore.catalog, paintsStore.catalogFilters.brand),
);
const visibleCatalog = computed(() =>
  filterCatalogPaints(paintsStore.catalog, paintsStore.catalogFilters),
);
const shownCatalog = computed(() => visibleCatalog.value.slice(0, shownCount.value));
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
  () => paintsStore.loading && paintsStore.catalog.length === 0,
);
const countLabel = computed(() => {
  if (showSkeleton.value) {
    return '';
  }
  const count = paintsStore.catalog.length;
  return count === 1 ? t('paints.countOne') : t('paints.countMany', { count });
});

watch(
  () => [
    paintsStore.catalogFilters.query,
    paintsStore.catalogFilters.brand,
    paintsStore.catalogFilters.range,
  ],
  () => {
    shownCount.value = PAGE_SIZE;
  },
);

onIonViewWillEnter(() => {
  void paintsStore.refresh();
});

function catalogHex(entry: CatalogPaint): string | null {
  const hex = entry.hexApprox?.trim() ?? '';
  return isPaintHex(hex) ? hex : null;
}

function onSearch(event: Event): void {
  paintsStore.setCatalogFilters({ query: (event.target as HTMLInputElement).value });
}

function onBrand(event: CustomEvent<{ value?: string }>): void {
  paintsStore.setCatalogFilters({
    brand: event.detail.value || 'all',
    range: 'all',
  });
}

function onRange(event: CustomEvent<{ value?: string }>): void {
  paintsStore.setCatalogFilters({ range: event.detail.value || 'all' });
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
