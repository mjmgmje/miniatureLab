<template>
  <AppPage
    :title="t('paints.title')"
    :subtitle="countLabel"
  >
    <template #actions>
      <button
        class="ml-icon-button"
        type="button"
        :aria-label="t('paints.add')"
        @click="addOpen = true"
      >
        <ion-icon :icon="addOutline" />
      </button>
    </template>

    <SearchFilterBar
      :model-value="paintsStore.filters.query"
      :placeholder="t('paints.searchPlaceholder')"
      :filter-label="t('paints.filters')"
      :filters-active="filtersActive"
      @update:model-value="onSearch"
      @open-filters="filtersOpen = true"
    />

    <EmptyState
      v-if="!paintsStore.configured"
      :title="t('paints.emptyInventoryTitle')"
      :body="t('paints.supabaseMissing')"
    />

    <template v-else>
      <p v-if="paintsStore.errorMessage" class="ml-note">{{ paintsStore.errorMessage }}</p>

      <LoadFade :pending="showSkeleton">
        <template #pending>
          <LoadingSkeleton variant="list" />
        </template>

      <section
        v-if="paintsStore.paints.length === 0"
        class="ml-paints-empty"
      >
        <img
          class="ml-paints-empty-art"
          src="/paints-empty.png"
          alt=""
        >
        <h2>{{ t('paints.emptyInventoryTitle') }}</h2>
        <p>{{ t('paints.emptyInventoryBody') }}</p>
        <router-link class="ml-paints-empty-primary" to="/tabs/paints/catalog">
          <ion-icon :icon="layersOutline" aria-hidden="true" />
          {{ t('paints.exploreCatalog') }}
        </router-link>
        <router-link class="ml-paints-empty-secondary" to="/tabs/paints/new">
          <ion-icon :icon="addOutline" aria-hidden="true" />
          {{ t('paints.addManually') }}
        </router-link>
      </section>

      <EmptyState
        v-else-if="paintsStore.visiblePaints.length === 0"
        :show-chip="false"
        :title="t('paints.emptyFilteredTitle')"
        :body="t('paints.emptyFilteredBody')"
      />

      <section
        v-for="group in groups"
        :key="group.status"
        class="ml-group"
      >
        <button
          class="ml-group-toggle"
          type="button"
          :aria-expanded="!collapsed[group.status]"
          @click="toggleGroup(group.status)"
        >
          <span class="ml-group-label">
            <span class="ml-status-dot" :data-status="group.status" />
            {{ t(`paintStatus.${group.status}`) }} ({{ group.paints.length }})
          </span>
          <ion-icon :icon="collapsed[group.status] ? chevronDownOutline : chevronUpOutline" />
        </button>

        <router-link
          v-for="paint in collapsed[group.status] ? [] : group.paints"
          :key="paint.id"
          class="ml-surface ml-collection-card"
          :to="`/tabs/paints/${paint.id}`"
        >
          <span
            class="ml-paint-swatch"
            :style="{ background: paintHex(paint) || 'var(--ml-search)' }"
          />
          <div>
            <h2>{{ paintDisplayName(paint) }}</h2>
            <p class="ml-muted">{{ subtitleFor(paint) }}</p>
          </div>
          <ion-icon class="ml-chevron" :icon="chevronForwardOutline" />
        </router-link>
      </section>
      </LoadFade>
    </template>

    <FilterSheetModal
      :open="filtersOpen"
      :title="t('paints.filters')"
      :close-label="t('common.close')"
      :clear-label="t('paints.clearFilters')"
      @close="filtersOpen = false"
      @clear="resetFilters"
    >
      <ion-select
        :label="t('paints.status')"
        label-placement="stacked"
        :value="paintsStore.filters.status"
        interface="popover"
        @ion-change="onStatus"
      >
        <ion-select-option value="all">{{ t('common.all') }}</ion-select-option>
        <ion-select-option v-for="status in statuses" :key="status" :value="status">
          {{ t(`paintStatus.${status}`) }}
        </ion-select-option>
      </ion-select>
    </FilterSheetModal>

    <ChoiceSheet
      :open="addOpen"
      :title="t('paints.addTitle')"
      :options="addOptions"
      @close="addOpen = false"
      @select="onAddSelect"
    />
  </AppPage>
</template>

<script setup lang="ts">
import {
  IonIcon,
  IonSelect,
  IonSelectOption,
  onIonViewWillEnter,
  onIonViewWillLeave,
} from '@ionic/vue';
import {
  addOutline,
  brushOutline,
  chevronDownOutline,
  chevronForwardOutline,
  chevronUpOutline,
  colorPaletteOutline,
  layersOutline,
} from 'ionicons/icons';
import { computed, reactive, ref } from 'vue';
import { useI18n } from 'vue-i18n';
import { useRouter } from 'vue-router';

import AppPage from '@/components/AppPage.vue';
import ChoiceSheet, { type ChoiceSheetOption } from '@/components/ChoiceSheet.vue';
import EmptyState from '@/components/EmptyState.vue';
import FilterSheetModal from '@/components/FilterSheetModal.vue';
import LoadFade from '@/components/LoadFade.vue';
import LoadingSkeleton from '@/components/LoadingSkeleton.vue';
import SearchFilterBar from '@/components/SearchFilterBar.vue';
import {
  PAINT_STATUSES,
  groupUserPaintsByStatus,
  hasActivePaintFilters,
  isPaintStatus,
  paintBrandLabel,
  paintDisplayName,
  paintHex,
  paintReferenceLabel,
  type PaintStatus,
  type UserPaint,
} from '@/domain/paint';
import { usePaintsStore } from '@/stores/paints';

const { t } = useI18n();
const router = useRouter();
const paintsStore = usePaintsStore();
const statuses = PAINT_STATUSES;
const filtersOpen = ref(false);
const addOpen = ref(false);
const collapsed = reactive<Partial<Record<PaintStatus, boolean>>>({});

const groups = computed(() => groupUserPaintsByStatus(paintsStore.visiblePaints));
const showSkeleton = computed(
  () => paintsStore.loading && paintsStore.paints.length === 0,
);
const filtersActive = computed(() => hasActivePaintFilters(paintsStore.filters));
const countLabel = computed(() => {
  if (showSkeleton.value) {
    return '';
  }
  const count = paintsStore.paints.length;
  return count === 1 ? t('paints.countOne') : t('paints.countMany', { count });
});

const addOptions = computed<ChoiceSheetOption[]>(() => [
  {
    id: 'catalog',
    title: t('paints.catalogChoice'),
    description: t('paints.catalogChoiceHint'),
    icon: colorPaletteOutline,
    tone: 'teal',
  },
  {
    id: 'manual',
    title: t('paints.createManually'),
    description: t('paints.createManuallyHint'),
    icon: brushOutline,
    tone: 'purple',
  },
]);

function onAddSelect(id: string): void {
  addOpen.value = false;
  if (id === 'catalog') {
    void router.push('/tabs/paints/catalog');
    return;
  }
  if (id === 'manual') {
    void router.push('/tabs/paints/new');
  }
}

onIonViewWillEnter(() => {
  void paintsStore.refresh();
});

onIonViewWillLeave(() => {
  addOpen.value = false;
});

function subtitleFor(paint: UserPaint): string {
  return [paintBrandLabel(paint), paintReferenceLabel(paint)].filter(Boolean).join(' · ')
    || t(`paintStatus.${paint.status}`);
}

function toggleGroup(status: PaintStatus): void {
  collapsed[status] = !collapsed[status];
}

function onSearch(value: string): void {
  paintsStore.setFilters({ query: value });
}

function onStatus(event: CustomEvent<{ value?: string }>): void {
  const value = event.detail.value ?? 'all';
  paintsStore.setFilters({ status: value === 'all' || !isPaintStatus(value) ? 'all' : value });
}

function resetFilters(): void {
  paintsStore.setFilters({ status: 'all' });
}
</script>
