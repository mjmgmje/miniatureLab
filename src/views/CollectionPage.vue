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

      <section
        v-if="collectionStore.items.length === 0"
        class="ml-collection-empty"
      >
        <h2>{{ t('collection.emptyTitle') }}</h2>
        <p>{{ t('collection.emptyBody') }}</p>
        <router-link class="ml-collection-empty-primary" to="/tabs/collection/catalog">
          <ion-icon :icon="layersOutline" aria-hidden="true" />
          {{ t('collection.exploreCatalog') }}
        </router-link>
        <router-link class="ml-collection-empty-secondary" to="/tabs/collection/custom/new">
          <ion-icon :icon="addOutline" aria-hidden="true" />
          {{ t('collection.addCustomShort') }}
        </router-link>
      </section>

      <EmptyState
        v-else-if="collectionStore.visibleItems.length === 0"
        :show-chip="false"
        :title="t('collection.emptyFilteredTitle')"
        :body="t('collection.emptyFilteredBody')"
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
            {{ t(`statusGroup.${group.status}`) }} ({{ group.items.length }})
          </span>
          <ion-icon :icon="collapsed[group.status] ? chevronDownOutline : chevronUpOutline" />
        </button>

        <router-link
          v-for="item in collapsed[group.status] ? [] : group.items"
          :key="item.id"
          class="ml-surface ml-collection-card"
          :to="`/tabs/collection/${item.id}`"
        >
          <img
            v-if="collectionStore.imageUrls[item.id]"
            class="ml-thumb"
            :src="collectionStore.imageUrls[item.id]"
            :alt="displayName(item)"
          >
          <div v-else class="ml-thumb ml-thumb-fallback">{{ t(`status.${item.status}`) }}</div>
          <div>
            <h2>{{ displayName(item) }}</h2>
            <p class="ml-muted">{{ subtitleFor(item) }}</p>
          </div>
          <ion-icon class="ml-chevron" :icon="chevronForwardOutline" />
        </router-link>
      </section>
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
        :label="t('collection.status')"
        label-placement="stacked"
        :value="collectionStore.filters.status"
        interface="popover"
        @ion-change="onStatus"
      >
        <ion-select-option value="all">{{ t('common.all') }}</ion-select-option>
        <ion-select-option v-for="status in statuses" :key="status" :value="status">
          {{ t(`status.${status}`) }}
        </ion-select-option>
      </ion-select>
      <ion-select
        :label="t('collection.game')"
        label-placement="stacked"
        :value="collectionStore.filters.game"
        interface="popover"
        @ion-change="onGame"
      >
        <ion-select-option value="all">{{ t('common.all') }}</ion-select-option>
        <ion-select-option v-for="game in collectionStore.games" :key="game.id" :value="game.id">
          {{ locale === 'en' ? game.nameEn : game.nameEs }}
        </ion-select-option>
      </ion-select>
      <ion-select
        :label="t('collection.faction')"
        label-placement="stacked"
        :value="collectionStore.filters.faction"
        interface="popover"
        @ion-change="onFaction"
      >
        <ion-select-option value="all">{{ t('common.all') }}</ion-select-option>
        <ion-select-option v-for="faction in collectionStore.factions" :key="faction.id" :value="faction.id">
          {{ locale === 'en' ? faction.nameEn : (faction.nameEs || faction.nameEn) }}
        </ion-select-option>
      </ion-select>
      <ion-select
        :label="t('collection.project')"
        label-placement="stacked"
        :value="collectionStore.filters.project"
        interface="popover"
        @ion-change="onProject"
      >
        <ion-select-option value="all">{{ t('common.all') }}</ion-select-option>
        <ion-select-option value="none">{{ t('collection.noProject') }}</ion-select-option>
        <ion-select-option v-for="project in projectsStore.projects" :key="project.id" :value="project.id">
          {{ project.name }}
        </ion-select-option>
      </ion-select>
      <ion-select
        :label="t('collection.sort')"
        label-placement="stacked"
        :value="collectionStore.sort"
        interface="popover"
        @ion-change="onSort"
      >
        <ion-select-option value="name">{{ t('collection.sortName') }}</ion-select-option>
        <ion-select-option value="created_at">{{ t('collection.sortCreated') }}</ion-select-option>
        <ion-select-option value="updated_at">{{ t('collection.sortUpdated') }}</ion-select-option>
      </ion-select>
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
  IonSelect,
  IonSelectOption,
  onIonViewWillEnter,
  onIonViewWillLeave,
} from '@ionic/vue';
import {
  addOutline,
  albumsOutline,
  brushOutline,
  chevronDownOutline,
  chevronForwardOutline,
  chevronUpOutline,
  layersOutline,
  searchOutline,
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
  void projectsStore.refresh();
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

function onStatus(event: CustomEvent<{ value?: string }>): void {
  const value = event.detail.value ?? 'all';
  collectionStore.setFilters({ status: value === 'all' || !isCollectionStatus(value) ? 'all' : value });
}

function onGame(event: CustomEvent<{ value?: string }>): void {
  collectionStore.setFilters({ game: event.detail.value || 'all' });
}

function onFaction(event: CustomEvent<{ value?: string }>): void {
  collectionStore.setFilters({ faction: event.detail.value || 'all' });
}

function onProject(event: CustomEvent<{ value?: string }>): void {
  const value = event.detail.value || 'all';
  collectionStore.setFilters({
    project: value === 'all' || value === 'none' ? value : value,
  });
}

function onSort(event: CustomEvent<{ value?: string }>): void {
  const value = event.detail.value ?? 'updated_at';
  if (isCollectionSort(value)) {
    collectionStore.setSort(value);
  }
}

function resetFilters(): void {
  collectionStore.setFilters({ ...DEFAULT_COLLECTION_FILTERS, query: collectionStore.filters.query });
}
</script>
