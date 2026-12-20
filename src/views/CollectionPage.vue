<template>
  <AppPage :title="t('collection.title')">
    <EmptyState
      v-if="!collectionStore.configured"
      :title="t('collection.emptyTitle')"
      :body="t('collection.supabaseMissing')"
    >
      <ion-button router-link="/tabs/collection/projects" color="secondary">
        {{ t('collection.openProjects') }}
      </ion-button>
    </EmptyState>

    <template v-else>
      <div class="ml-actions">
        <ion-button color="secondary" router-link="/tabs/collection/custom/new">
          {{ t('collection.addCustom') }}
        </ion-button>
        <ion-button fill="outline" router-link="/tabs/collection/catalog">
          {{ t('collection.addFromCatalog') }}
        </ion-button>
        <ion-button fill="outline" router-link="/tabs/collection/projects">
          {{ t('collection.openProjects') }}
        </ion-button>
      </div>

      <section class="ml-surface ml-toolbar ion-padding">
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
      </section>

      <p v-if="collectionStore.loading" class="ml-note">{{ t('common.loading') }}</p>
      <p v-if="collectionStore.errorMessage" class="ml-note">{{ collectionStore.errorMessage }}</p>

      <EmptyState
        v-if="!collectionStore.loading && collectionStore.items.length === 0"
        :show-chip="false"
        :title="t('collection.emptyTitle')"
        :body="t('collection.emptyBody')"
      >
        <ion-button color="secondary" router-link="/tabs/collection/custom/new">
          {{ t('collection.addCustom') }}
        </ion-button>
      </EmptyState>

      <EmptyState
        v-else-if="!collectionStore.loading && collectionStore.visibleItems.length === 0"
        :show-chip="false"
        :title="t('collection.emptyFilteredTitle')"
        :body="t('collection.emptyFilteredBody')"
      />

      <router-link
        v-for="item in collectionStore.visibleItems"
        :key="item.id"
        class="ml-surface ml-card"
        :to="`/tabs/collection/${item.id}`"
      >
        <img
          v-if="collectionStore.imageUrls[item.id]"
          class="ml-thumb"
          :src="collectionStore.imageUrls[item.id]"
          :alt="displayName(item)"
        >
        <div v-else class="ml-thumb ml-thumb-fallback">{{ t(`status.${item.status}`) }}</div>
        <div class="ml-card-body">
          <h2>{{ displayName(item) }}</h2>
          <p class="ml-muted">{{ t(`status.${item.status}`) }}</p>
          <p class="ml-note">
            {{ gameLabel(item) }}
            <span v-if="factionLabel(item)"> · {{ factionLabel(item) }}</span>
            <span v-if="item.projectName"> · {{ item.projectName }}</span>
          </p>
          <span class="ml-chip">
            {{ item.catalogMiniatureId ? t('collection.catalogBadge') : t('collection.customBadge') }}
          </span>
        </div>
      </router-link>
    </template>
  </AppPage>
</template>

<script setup lang="ts">
import { IonButton, IonSelect, IonSelectOption, onIonViewWillEnter } from '@ionic/vue';
import { computed } from 'vue';
import { useI18n } from 'vue-i18n';

import AppPage from '@/components/AppPage.vue';
import EmptyState from '@/components/EmptyState.vue';
import {
  COLLECTION_STATUSES,
  collectionDisplayName,
  collectionFactionLabel,
  collectionGameLabel,
  isCollectionSort,
  isCollectionStatus,
  type CollectionItem,
} from '@/domain/collection';
import { useAppStore } from '@/stores/app';
import { useCollectionStore } from '@/stores/collection';
import { useProjectsStore } from '@/stores/projects';

const { t } = useI18n();
const appStore = useAppStore();
const collectionStore = useCollectionStore();
const projectsStore = useProjectsStore();
const statuses = COLLECTION_STATUSES;
const locale = computed(() => appStore.locale);

onIonViewWillEnter(() => {
  void collectionStore.refresh();
  void projectsStore.refresh();
});

function displayName(item: CollectionItem): string {
  return collectionDisplayName(item, locale.value);
}

function gameLabel(item: CollectionItem): string {
  return collectionGameLabel(item, locale.value);
}

function factionLabel(item: CollectionItem): string {
  return collectionFactionLabel(item, locale.value);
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
</script>
