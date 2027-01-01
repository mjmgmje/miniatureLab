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

      <ActionEmpty
        v-if="paintsStore.paints.length === 0"
        :title="t('paints.emptyInventoryTitle')"
        :body="t('paints.emptyInventoryBody')"
        art="/paints-empty.png"
        primary-to="/tabs/paints/catalog"
        :primary-label="t('paints.exploreCatalog')"
        :primary-icon="layersOutline"
        secondary-to="/tabs/paints/new"
        :secondary-label="t('paints.addManually')"
        :secondary-icon="addOutline"
      />

      <EmptyState
        v-else-if="paintsStore.visiblePaints.length === 0"
        :show-chip="false"
        :title="t('paints.emptyFilteredTitle')"
        :body="t('paints.emptyFilteredBody')"
      />

      <StatusGroup
        v-for="group in groups"
        :key="group.status"
        :label="t(`paintStatus.${group.status}`)"
        :count="group.paints.length"
        :status="group.status"
        :collapsed="Boolean(collapsed[group.status])"
        @toggle="toggleGroup(group.status)"
      >
        <ItemCard
          v-for="paint in group.paints.slice(0, groupLimits[group.status] || 40)"
          :key="paint.id"
          :title="paintDisplayName(paint)"
          :subtitle="subtitleFor(paint)"
          :to="`/tabs/paints/${paint.id}`"
          :swatch="paintHex(paint) || 'var(--ml-search)'"
          trailing="chevron"
        />
        <LoadMore v-if="group.paints.length > (groupLimits[group.status] || 40)" :label="t('paints.showMore')" @click="groupLimits[group.status] = (groupLimits[group.status] || 40) + 40" />
      </StatusGroup>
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
      <FilterSelect
        :label="t('paints.status')"
        :model-value="paintsStore.filters.status"
        :options="statusFilterOptions"
        @update:model-value="onStatus"
      />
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
  onIonViewWillEnter,
  onIonViewWillLeave,
} from '@ionic/vue';
import {
  addOutline,
  brushOutline,
  colorPaletteOutline,
  layersOutline,
} from 'ionicons/icons';
import { computed, reactive, ref, watch } from 'vue';
import { useI18n } from 'vue-i18n';
import { useRouter } from 'vue-router';

import ActionEmpty from '@/components/ActionEmpty.vue';
import AppPage from '@/components/AppPage.vue';
import ChoiceSheet, { type ChoiceSheetOption } from '@/components/ChoiceSheet.vue';
import EmptyState from '@/components/EmptyState.vue';
import FilterSelect, { type FilterSelectOption } from '@/components/FilterSelect.vue';
import FilterSheetModal from '@/components/FilterSheetModal.vue';
import ItemCard from '@/components/ItemCard.vue';
import LoadFade from '@/components/LoadFade.vue';
import LoadingSkeleton from '@/components/LoadingSkeleton.vue';
import LoadMore from '@/components/LoadMore.vue';
import SearchFilterBar from '@/components/SearchFilterBar.vue';
import StatusGroup from '@/components/StatusGroup.vue';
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

const groupLimits = ref<Record<string, number>>({});
watch(() => JSON.stringify(paintsStore.filters), () => { groupLimits.value = {}; });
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

const statusFilterOptions = computed<FilterSelectOption[]>(() => [
  { value: 'all', label: t('common.all') },
  ...statuses.map((status) => ({ value: status, label: t(`paintStatus.${status}`) })),
]);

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

function onStatus(value: string): void {
  paintsStore.setFilters({ status: value === 'all' || !isPaintStatus(value) ? 'all' : value });
}

function resetFilters(): void {
  paintsStore.setFilters({ status: 'all' });
}
</script>
