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

    <div class="ml-search-row">
      <label class="ml-search">
        <ion-icon :icon="searchOutline" aria-hidden="true" />
        <input
          :value="collectionStore.filters.query"
          type="search"
          :placeholder="t('collection.searchPlaceholder')"
          :aria-label="t('collection.searchPlaceholder')"
          @input="onSearch"
        >
      </label>
      <button
        class="ml-filter-button"
        :class="{ 'is-active': filtersActive }"
        type="button"
        :aria-label="t('collection.filters')"
        @click="filtersOpen = true"
      >
        <ion-icon :icon="funnelOutline" />
      </button>
    </div>

    <EmptyState
      v-if="!collectionStore.configured"
      :title="t('collection.emptyTitle')"
      :body="t('collection.supabaseMissing')"
    >
      <ion-button router-link="/tabs/collection/projects" color="primary">
        {{ t('collection.openProjects') }}
      </ion-button>
    </EmptyState>

    <template v-else>
      <p v-if="collectionStore.loading" class="ml-note">{{ t('common.loading') }}</p>
      <p v-if="collectionStore.errorMessage" class="ml-note">{{ collectionStore.errorMessage }}</p>

      <EmptyState
        v-if="!collectionStore.loading && collectionStore.items.length === 0"
        :show-chip="false"
        :title="t('collection.emptyTitle')"
        :body="t('collection.emptyBody')"
      >
        <ion-button color="primary" router-link="/tabs/collection/catalog">
          {{ t('collection.addFromCatalog') }}
        </ion-button>
        <ion-button fill="outline" router-link="/tabs/collection/custom/new">
          {{ t('collection.addCustom') }}
        </ion-button>
      </EmptyState>

      <EmptyState
        v-else-if="!collectionStore.loading && collectionStore.visibleItems.length === 0"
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
    </template>

    <ion-modal :is-open="filtersOpen" @did-dismiss="filtersOpen = false">
      <ion-header>
        <ion-toolbar>
          <ion-title>{{ t('collection.filters') }}</ion-title>
          <ion-buttons slot="end">
            <ion-button @click="filtersOpen = false">{{ t('common.close') }}</ion-button>
          </ion-buttons>
        </ion-toolbar>
      </ion-header>
      <ion-content>
        <div class="ml-filter-sheet">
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
          <ion-button fill="outline" @click="resetFilters">
            {{ t('collection.clearFilters') }}
          </ion-button>
        </div>
      </ion-content>
    </ion-modal>

    <ion-action-sheet
      :is-open="addOpen"
      :header="t('collection.add')"
      :buttons="addButtons"
      @did-dismiss="addOpen = false"
    />
  </AppPage>
</template>

<script setup lang="ts">
import {
  IonActionSheet,
  IonButton,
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
import {
  addOutline,
  chevronDownOutline,
  chevronForwardOutline,
  chevronUpOutline,
  funnelOutline,
  searchOutline,
} from 'ionicons/icons';
import { computed, reactive, ref } from 'vue';
import { useI18n } from 'vue-i18n';
import { useRouter } from 'vue-router';

import AppPage from '@/components/AppPage.vue';
import EmptyState from '@/components/EmptyState.vue';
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
const filtersActive = computed(() => hasActiveCollectionFilters(collectionStore.filters));
const countLabel = computed(() => {
  const count = collectionStore.items.length;
  return count === 1
    ? t('collection.countOne')
    : t('collection.countMany', { count });
});

const addButtons = computed(() => [
  {
    text: t('collection.addCustom'),
    handler: () => {
      void router.push('/tabs/collection/custom/new');
    },
  },
  {
    text: t('collection.addFromCatalog'),
    handler: () => {
      void router.push('/tabs/collection/catalog');
    },
  },
  {
    text: t('collection.openProjects'),
    handler: () => {
      void router.push('/tabs/collection/projects');
    },
  },
  {
    text: t('common.cancel'),
    role: 'cancel' as const,
  },
]);

onIonViewWillEnter(() => {
  void collectionStore.refresh();
  void projectsStore.refresh();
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

function onSearch(event: Event): void {
  const value = (event.target as HTMLInputElement).value;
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
