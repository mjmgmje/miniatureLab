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
    <article
      v-for="entry in shownCatalog"
      :key="entry.id"
      class="ml-surface ml-catalog-card"
      :class="{ 'is-compact': mode === 'add' }"
    >
      <router-link class="ml-collection-card" :to="detailPath(entry.id)">
        <img
          v-if="collectionStore.catalogImageUrls[entry.id]"
          class="ml-thumb"
          :src="collectionStore.catalogImageUrls[entry.id]"
          :alt="displayName(entry)"
        >
        <div v-else class="ml-thumb ml-thumb-fallback">{{ t('collection.catalogBadge') }}</div>
        <div>
          <h2>{{ displayName(entry) }}</h2>
          <p class="ml-muted">{{ subtitleFor(entry) }}</p>
        </div>
        <ion-icon v-if="mode !== 'add'" class="ml-chevron" :icon="chevronForwardOutline" />
      </router-link>
      <button
        v-if="mode === 'add'"
        class="ml-catalog-add"
        type="button"
        :disabled="busyId === entry.id"
        :aria-label="t('catalogAdd.add')"
        @click="$emit('add', entry)"
      >
        <ion-icon :icon="addOutline" aria-hidden="true" />
      </button>
    </article>
    </div>

    <button
      v-if="hasMore"
      class="ml-load-more"
      type="button"
      @click="showMore"
    >
      {{ t('explore.loadMore') }}
    </button>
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
    <ion-select
      :label="t('collection.game')"
      label-placement="stacked"
      :value="game"
      interface="popover"
      @ion-change="onGame"
    >
      <ion-select-option value="all">{{ t('common.all') }}</ion-select-option>
      <ion-select-option v-for="entry in collectionStore.games" :key="entry.id" :value="entry.id">
        {{ locale === 'en' ? entry.nameEn : entry.nameEs }}
      </ion-select-option>
    </ion-select>
    <ion-select
      :label="t('collection.faction')"
      label-placement="stacked"
      :value="faction"
      interface="popover"
      @ion-change="onFaction"
    >
      <ion-select-option value="all">{{ t('common.all') }}</ion-select-option>
      <ion-select-option
        v-for="entry in visibleFactions"
        :key="entry.id"
        :value="entry.id"
      >
        {{ locale === 'en' ? entry.nameEn : (entry.nameEs || entry.nameEn) }}
      </ion-select-option>
    </ion-select>
  </FilterSheetModal>
</template>

<script setup lang="ts">
import {
  IonIcon,
  IonSelect,
  IonSelectOption,
} from '@ionic/vue';
import { addOutline, chevronForwardOutline } from 'ionicons/icons';
import { computed, ref } from 'vue';
import { useI18n } from 'vue-i18n';

import EmptyState from '@/components/EmptyState.vue';
import FilterSheetModal from '@/components/FilterSheetModal.vue';
import LoadFade from '@/components/LoadFade.vue';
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

function onGame(event: CustomEvent<{ value?: string }>): void {
  game.value = event.detail.value || 'all';
  faction.value = 'all';
}

function onFaction(event: CustomEvent<{ value?: string }>): void {
  faction.value = event.detail.value || 'all';
}

function resetFilters(): void {
  game.value = 'all';
  faction.value = 'all';
}
</script>
