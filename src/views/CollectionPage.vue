<template>
  <AppPage
    :title="t('collection.title')"
    :subtitle="countLabel"
  >
    <template #actions>
      <button
        class="ml-icon-button"
        type="button"
        :aria-label="t('collection.add')"
        @click="addOpen = true"
      >
        <ion-icon :icon="addOutline" />
      </button>
    </template>

    <SearchFilterBar
      :model-value="collectionStore.filters.query"
      :placeholder="t('collection.searchPlaceholder')"
      :filter-label="t('collection.filters')"
      :filters-active="filtersActive"
      @update:model-value="onSearch"
      @open-filters="filtersOpen = true"
    />

    <EmptyState
      v-if="!collectionStore.configured"
      :title="t('collection.emptyTitle')"
      :body="t('collection.supabaseMissing')"
    >
      <router-link class="ml-btn-primary" to="/tabs/collection/projects">
        {{ t('collection.openProjects') }}
      </router-link>
    </EmptyState>

    <template v-else>
      <p v-if="collectionStore.errorMessage" class="ml-note">{{ collectionStore.errorMessage }}</p>

      <LoadFade :pending="showSkeleton">
        <template #pending>
          <LoadingSkeleton variant="list" />
        </template>

      <ActionEmpty
        v-if="collectionStore.items.length === 0"
        :title="t('collection.emptyTitle')"
        :body="t('collection.emptyBody')"
        primary-to="/tabs/collection/catalog"
        :primary-label="t('collection.exploreCatalog')"
        :primary-icon="layersOutline"
        secondary-to="/tabs/collection/custom/new"
        :secondary-label="t('collection.addCustomShort')"
        :secondary-icon="addOutline"
      />

      <EmptyState
        v-else-if="collectionStore.visibleItems.length === 0"
        :show-chip="false"
        :title="t('collection.emptyFilteredTitle')"
        :body="t('collection.emptyFilteredBody')"
      />

      <StatusGroup
        v-for="group in groups"
        :key="group.status"
        :label="t(`statusGroup.${group.status}`)"
        :count="group.items.length"
        :status="group.status"
        :collapsed="Boolean(collapsed[group.status])"
        @toggle="toggleGroup(group.status)"
      >
        <ItemCard
          v-for="item in group.items.slice(0, groupLimits[group.status] || 40)"
          :key="item.id"
          :title="displayName(item)"
          :subtitle="subtitleFor(item)"
          :to="`/tabs/collection/${item.id}`"
          :image-src="collectionStore.imageUrls[item.id]"
          @visible="collectionStore.requestImage(item)"
          :fallback="t(`status.${item.status}`)"
          trailing="chevron"
        />
        <LoadMore v-if="group.items.length > (groupLimits[group.status] || 40)" :label="t('paints.showMore')" @click="groupLimits[group.status] = (groupLimits[group.status] || 40) + 40" />
      </StatusGroup>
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
        :label="t('collection.status')"
        :model-value="collectionStore.filters.status"
        :options="statusFilterOptions"
        @update:model-value="onStatus"
      />
      <FilterSelect
        :label="t('collection.game')"
        :model-value="collectionStore.filters.game"
        :options="gameFilterOptions"
        @update:model-value="onGame"
      />
      <FilterSelect
        :label="t('collection.faction')"
        :model-value="collectionStore.filters.faction"
        :options="factionFilterOptions"
        @update:model-value="onFaction"
      />
      <FilterSelect
        :label="t('collection.project')"
        :model-value="collectionStore.filters.project"
        :options="projectFilterOptions"
        @update:model-value="onProject"
      />
      <FilterSelect
        :label="t('collection.sort')"
        :model-value="collectionStore.sort"
        :options="sortFilterOptions"
        @update:model-value="onSort"
      />
    </FilterSheetModal>

    <ChoiceSheet
      :open="addOpen"
      :title="t('collection.addTitle')"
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
  albumsOutline,
  brushOutline,
  layersOutline,
  searchOutline,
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
  COLLECTION_STATUSES,
  DEFAULT_COLLECTION_FILTERS,
  collectionDisplayName,
  collectionFactionLabel,
  collectionGameLabel,
  groupCollectionByStatus,
  hasActiveCollectionFilters,
  isCollectionSort,
  isCollectionStatus,
  type CollectionItem,
  type CollectionStatus,
} from '@/domain/collection';
import { useAppStore } from '@/stores/app';
import { useCollectionStore } from '@/stores/collection';
import { useProjectsStore } from '@/stores/projects';

const { t } = useI18n();
const router = useRouter();
const appStore = useAppStore();
const collectionStore = useCollectionStore();
const projectsStore = useProjectsStore();
const statuses = COLLECTION_STATUSES;
const locale = computed(() => appStore.locale);
const filtersOpen = ref(false);
const addOpen = ref(false);
const collapsed = reactive<Partial<Record<CollectionStatus, boolean>>>({});

const groupLimits = ref<Record<string, number>>({});
watch(() => JSON.stringify(collectionStore.filters), () => { groupLimits.value = {}; });
const groups = computed(() => groupCollectionByStatus(collectionStore.visibleItems));
const showSkeleton = computed(
  () => collectionStore.loading && collectionStore.items.length === 0,
);
const filtersActive = computed(() => hasActiveCollectionFilters(collectionStore.filters));
const countLabel = computed(() => {
  if (showSkeleton.value) {
    return '';
  }
  const count = collectionStore.items.length;
  return count === 1
    ? t('collection.countOne')
    : t('collection.countMany', { count });
});

const statusFilterOptions = computed<FilterSelectOption[]>(() => [
  { value: 'all', label: t('common.all') },
  ...statuses.map((status) => ({ value: status, label: t(`status.${status}`) })),
]);
const gameFilterOptions = computed<FilterSelectOption[]>(() => [
  { value: 'all', label: t('common.all') },
  ...collectionStore.games.map((game) => ({
    value: game.id,
    label: locale.value === 'en' ? game.nameEn : game.nameEs,
  })),
]);
const factionFilterOptions = computed<FilterSelectOption[]>(() => [
  { value: 'all', label: t('common.all') },
  ...collectionStore.factions.map((faction) => ({
    value: faction.id,
    label: locale.value === 'en' ? faction.nameEn : (faction.nameEs || faction.nameEn),
  })),
]);
const projectFilterOptions = computed<FilterSelectOption[]>(() => [
  { value: 'all', label: t('common.all') },
  { value: 'none', label: t('collection.noProject') },
  ...projectsStore.projects.map((project) => ({ value: project.id, label: project.name })),
]);
const sortFilterOptions = computed<FilterSelectOption[]>(() => [
  { value: 'name', label: t('collection.sortName') },
  { value: 'created_at', label: t('collection.sortCreated') },
  { value: 'updated_at', label: t('collection.sortUpdated') },
]);

const addOptions = computed<ChoiceSheetOption[]>(() => [
  {
    id: 'catalog',
    title: t('collection.fromCatalog'),
    description: t('collection.fromCatalogHint'),
    icon: searchOutline,
    tone: 'teal',
  },
  {
    id: 'custom',
    title: t('collection.customTitle'),
    description: t('collection.customHint'),
    icon: brushOutline,
    tone: 'purple',
  },
  {
    id: 'projects',
    title: t('collection.openProjects'),
    description: t('collection.projectsHint'),
    icon: albumsOutline,
    tone: 'sand',
  },
]);

function onAddSelect(id: string): void {
  addOpen.value = false;
  if (id === 'catalog') {
    void router.push('/tabs/collection/catalog');
    return;
  }
  if (id === 'custom') {
    void router.push('/tabs/collection/custom/new');
    return;
  }
  if (id === 'projects') {
    void router.push('/tabs/collection/projects');
  }
}

onIonViewWillEnter(() => {
  void collectionStore.refresh();
  void projectsStore.refreshProjects();
});

onIonViewWillLeave(() => {
  addOpen.value = false;
});

function displayName(item: CollectionItem): string {
  return collectionDisplayName(item, locale.value);
}

function subtitleFor(item: CollectionItem): string {
  return collectionFactionLabel(item, locale.value)
    || collectionGameLabel(item, locale.value)
    || item.projectName
    || t(`status.${item.status}`);
}

function toggleGroup(status: CollectionStatus): void {
  collapsed[status] = !collapsed[status];
}

function onSearch(value: string): void {
  collectionStore.setFilters({ query: value });
}

function onStatus(value: string): void {
  collectionStore.setFilters({ status: value === 'all' || !isCollectionStatus(value) ? 'all' : value });
}

function onGame(value: string): void {
  collectionStore.setFilters({ game: value || 'all' });
}

function onFaction(value: string): void {
  collectionStore.setFilters({ faction: value || 'all' });
}

function onProject(value: string): void {
  collectionStore.setFilters({ project: value || 'all' });
}

function onSort(value: string): void {
  if (isCollectionSort(value)) {
    collectionStore.setSort(value);
  }
}

function resetFilters(): void {
  collectionStore.setFilters({ ...DEFAULT_COLLECTION_FILTERS, query: collectionStore.filters.query });
}
</script>
