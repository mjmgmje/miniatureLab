<template>
  <EmptyState
    v-if="!collectionStore.configured"
    :title="t('explore.title')"
    :body="t('collection.supabaseMissing')"
  />
  <template v-else>
    <SearchFilterBar
      :model-value="query"
      :placeholder="t('explore.searchPlaceholder')"
      :filter-label="t('collection.filters')"
      :filters-active="filtersActive"
      @update:model-value="query = $event"
      @open-filters="filtersOpen = true"
    />

    <p v-if="collectionStore.catalogError" class="ml-note">{{ collectionStore.catalogError }}</p>
    <p v-else-if="collectionStore.errorMessage" class="ml-note">{{ collectionStore.errorMessage }}</p>

    <LoadFade :pending="showSkeleton">
      <template #pending>
        <LoadingSkeleton variant="catalog" />
      </template>

    <EmptyState
      v-if="collectionStore.catalog.length === 0"
      :show-chip="false"
      :title="t('explore.emptyTitle')"
      :body="t('explore.emptyBody')"
    />

    <EmptyState
      v-else-if="visibleCatalog.length === 0"
      :show-chip="false"
      :title="t('explore.emptyFilteredTitle')"
      :body="t('explore.emptyFilteredBody')"
    />

    <div v-if="shownCatalog.length" class="ml-catalog-list">
    <ItemCard
      v-for="entry in shownCatalog"
      :key="entry.id"
      :title="displayName(entry)"
      :subtitle="subtitleFor(entry)"
      :to="detailPath(entry.id)"
      :image-src="collectionStore.catalogImageUrls[entry.id]"
      :fallback="t('collection.catalogBadge')"
      :trailing="mode === 'add' ? 'add' : 'chevron'"
      :action-label="t('catalogAdd.add')"
      :action-disabled="busyId === entry.id"
      @action="$emit('add', entry)"
    />
    </div>

    <LoadMore
      v-if="hasMore"
      :label="t('explore.loadMore')"
      @click="showMore"
    />
    </LoadFade>
  </template>

  <FilterSheetModal
    :open="filtersOpen"
    :title="t('collection.filters')"
    :close-label="t('common.close')"
    :clear-label="t('collection.clearFilters')"
    @close="filtersOpen = false"
    @clear="resetFilters"
  >
    <FilterSelect
      :label="t('collection.game')"
      :model-value="game"
      :options="gameFilterOptions"
      @update:model-value="onGame"
    />
    <FilterSelect
      :label="t('collection.faction')"
      :model-value="faction"
      :options="factionFilterOptions"
      @update:model-value="onFaction"
    />
  </FilterSheetModal>
</template>

<script setup lang="ts">
import { computed, ref } from 'vue';
import { useI18n } from 'vue-i18n';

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
  catalogDisplayName,
  catalogSubtitle,
  DEFAULT_CATALOG_MINIATURE_FILTERS,
  filterCatalogMiniatures,
  hasActiveCatalogFilters,
} from '@/domain/catalog';
import type { CatalogMiniatureOption } from '@/services/catalogLookupService';
import { useAppStore } from '@/stores/app';
import { useCollectionStore } from '@/stores/collection';

const props = withDefaults(
  defineProps<{
    mode?: 'explore' | 'add';
    busyId?: string | null;
  }>(),
  {
    mode: 'explore',
    busyId: null,
  },
);

defineEmits<{
  add: [entry: CatalogMiniatureOption];
}>();

const { t } = useI18n();
const appStore = useAppStore();
const collectionStore = useCollectionStore();
const locale = computed(() => appStore.locale);
const query = ref(DEFAULT_CATALOG_MINIATURE_FILTERS.query);
const game = ref(DEFAULT_CATALOG_MINIATURE_FILTERS.game);
const faction = ref(DEFAULT_CATALOG_MINIATURE_FILTERS.faction);
const filtersOpen = ref(false);

const filtersActive = computed(() =>
  hasActiveCatalogFilters({ query: query.value, game: game.value, faction: faction.value }),
);
const visibleFactions = computed(() =>
  collectionStore.factions.filter((entry) => game.value === 'all' || entry.gameId === game.value),
);
const gameFilterOptions = computed<FilterSelectOption[]>(() => [
  { value: 'all', label: t('common.all') },
  ...collectionStore.games.map((entry) => ({
    value: entry.id,
    label: locale.value === 'en' ? entry.nameEn : entry.nameEs,
  })),
]);
const factionFilterOptions = computed<FilterSelectOption[]>(() => [
  { value: 'all', label: t('common.all') },
  ...visibleFactions.value.map((entry) => ({
    value: entry.id,
    label: locale.value === 'en' ? entry.nameEn : (entry.nameEs || entry.nameEn),
  })),
]);
const visibleCatalog = computed(() =>
  filterCatalogMiniatures(
    collectionStore.catalog,
    { query: query.value, game: game.value, faction: faction.value },
    locale.value,
  ),
);
const catalogFilterKey = computed(() => [query.value, game.value, faction.value]);
const { shown: shownCatalog, hasMore, showMore } = usePagedList(visibleCatalog, catalogFilterKey);
const showSkeleton = computed(
  () =>
    (collectionStore.catalogLoading || collectionStore.loading)
    && collectionStore.catalog.length === 0,
);

function displayName(entry: CatalogMiniatureOption): string {
  return catalogDisplayName(entry, locale.value);
}

function subtitleFor(entry: CatalogMiniatureOption): string {
  const owned = collectionStore.items.filter((item) => item.catalogMiniatureId === entry.id).length;
  const subtitle = catalogSubtitle(entry, locale.value);
  if (owned === 0) {
    return subtitle;
  }
  const ownedLabel = owned === 1 ? t('explore.inCollectionOne') : t('explore.inCollectionMany', { count: owned });
  return subtitle ? `${subtitle} · ${ownedLabel}` : ownedLabel;
}

function detailPath(id: string): string {
  return props.mode === 'add' ? `/tabs/collection/catalog/${id}` : `/tabs/explore/${id}`;
}

function onGame(value: string): void {
  game.value = value || 'all';
  faction.value = 'all';
}

function onFaction(value: string): void {
  faction.value = value || 'all';
}

function resetFilters(): void {
  game.value = 'all';
  faction.value = 'all';
}
</script>
