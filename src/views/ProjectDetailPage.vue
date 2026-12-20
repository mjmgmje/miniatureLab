<template>
  <AppPage
    :title="project?.name || t('projects.title')"
    show-back
    back-href="/tabs/collection/projects"
    :back-text="t('common.backToProjects')"
  >
    <EmptyState
      v-if="!projectsStore.configured"
      :title="t('projects.title')"
      :body="t('projects.supabaseMissing')"
    />
    <p v-else-if="loading" class="ml-note">{{ t('common.loading') }}</p>
    <EmptyState
      v-else-if="!project"
      :show-chip="false"
      :title="t('projects.missing')"
      :body="t('projects.emptyBody')"
    />
    <template v-else>
      <img v-if="coverUrl" class="ml-cover" :src="coverUrl" :alt="project.name">
      <section class="ml-surface ml-form ion-padding">
        <p class="ml-note">
          {{ t('projects.progress') }}:
          {{ t('projects.progressValue', { value: progress }) }}
        </p>
        <div class="ml-progress">
          <span :style="{ width: `${progress}%` }" />
        </div>
        <p class="ml-muted">
          {{ t('projects.finishedCount', { finished: finished, total: members.length }) }}
        </p>
        <ion-input
          :label="t('projects.name')"
          label-placement="stacked"
          :value="name"
          @ion-input="name = String($event.detail.value ?? '')"
        />
        <ion-textarea
          :label="t('projects.description')"
          label-placement="stacked"
          :value="description"
          @ion-input="description = String($event.detail.value ?? '')"
        />
        <ion-select
          :label="t('projects.game')"
          label-placement="stacked"
          :value="gameId"
          interface="popover"
          @ion-change="onGame"
        >
          <ion-select-option value="">{{ t('common.none') }}</ion-select-option>
          <ion-select-option v-for="game in collectionStore.games" :key="game.id" :value="game.id">
            {{ locale === 'en' ? game.nameEn : game.nameEs }}
          </ion-select-option>
        </ion-select>
        <ion-select
          :label="t('projects.faction')"
          label-placement="stacked"
          :value="factionId"
          interface="popover"
          @ion-change="factionId = String($event.detail.value ?? '')"
        >
          <ion-select-option value="">{{ t('projects.noFaction') }}</ion-select-option>
          <ion-select-option v-for="faction in visibleFactions" :key="faction.id" :value="faction.id">
            {{ locale === 'en' ? faction.nameEn : (faction.nameEs || faction.nameEn) }}
          </ion-select-option>
        </ion-select>
        <label class="ml-file">
          <span>{{ t('projects.cover') }}</span>
          <input type="file" accept="image/jpeg,image/png,image/webp" @change="onCover">
        </label>
        <p v-if="message" class="ml-note">{{ message }}</p>
        <div class="ml-actions">
          <ion-button color="secondary" :disabled="busy" @click="onSave">
            {{ t('common.save') }}
          </ion-button>
          <ion-button color="danger" fill="outline" :disabled="busy" @click="confirmDelete = true">
            {{ t('common.delete') }}
          </ion-button>
        </div>
      </section>

      <section class="ml-stack">
        <h2 class="ml-section-title">{{ t('projects.miniatures') }}</h2>
        <EmptyState
          v-if="members.length === 0"
          :show-chip="false"
          :title="t('projects.noMiniatures')"
          :body="t('projects.noMiniaturesBody')"
        />
        <article
          v-for="item in members"
          :key="item.id"
          class="ml-surface ml-catalog-card"
        >
          <router-link class="ml-collection-card" :to="`/tabs/collection/${item.id}`">
            <img
              v-if="collectionStore.imageUrls[item.id]"
              class="ml-thumb"
              :src="collectionStore.imageUrls[item.id]"
              :alt="collectionDisplayName(item, locale)"
            >
            <div v-else class="ml-thumb ml-thumb-fallback">{{ t(`status.${item.status}`) }}</div>
            <div>
              <h2>{{ collectionDisplayName(item, locale) }}</h2>
              <p class="ml-muted">{{ t(`status.${item.status}`) }}</p>
            </div>
            <ion-icon class="ml-chevron" :icon="chevronForwardOutline" />
          </router-link>
          <button
            class="ml-text-button"
            type="button"
            :disabled="busy"
            @click="onRemove(item.id)"
          >
            {{ t('projects.removeMiniature') }}
          </button>
        </article>
      </section>

      <section class="ml-stack">
        <h2 class="ml-section-title">{{ t('projects.addMiniature') }}</h2>
        <div class="ml-search-row is-single">
          <label class="ml-search">
            <ion-icon :icon="searchOutline" aria-hidden="true" />
            <input
              :value="addQuery"
              type="search"
              :placeholder="t('collection.searchPlaceholder')"
              :aria-label="t('collection.searchPlaceholder')"
              @input="addQuery = ($event.target as HTMLInputElement).value"
            >
          </label>
        </div>
        <EmptyState
          v-if="availableMiniatures.length === 0"
          :show-chip="false"
          :title="t('projects.noneAvailable')"
          :body="t('projects.noneAvailableBody')"
        />
        <EmptyState
          v-else-if="visibleAvailable.length === 0"
          :show-chip="false"
          :title="t('collection.emptyFilteredTitle')"
          :body="t('collection.emptyFilteredBody')"
        />
        <article
          v-for="item in visibleAvailable"
          :key="`add-${item.id}`"
          class="ml-surface ml-catalog-card"
        >
          <router-link class="ml-collection-card" :to="`/tabs/collection/${item.id}`">
            <img
              v-if="collectionStore.imageUrls[item.id]"
              class="ml-thumb"
              :src="collectionStore.imageUrls[item.id]"
              :alt="collectionDisplayName(item, locale)"
            >
            <div v-else class="ml-thumb ml-thumb-fallback">{{ t(`status.${item.status}`) }}</div>
            <div>
              <h2>{{ collectionDisplayName(item, locale) }}</h2>
              <p class="ml-muted">
                {{ t(`status.${item.status}`) }}
                <span v-if="item.projectName"> · {{ item.projectName }}</span>
              </p>
            </div>
            <ion-icon class="ml-chevron" :icon="chevronForwardOutline" />
          </router-link>
          <ion-button
            color="primary"
            :disabled="busy"
            @click="onAdd(item.id)"
          >
            {{ t('projects.addToProject') }}
          </ion-button>
        </article>
      </section>
    </template>

    <ion-alert
      :is-open="confirmDelete"
      :header="t('common.delete')"
      :message="t('projects.deleteConfirm')"
      :buttons="deleteButtons"
      @did-dismiss="confirmDelete = false"
    />
  </AppPage>
</template>

<script setup lang="ts">
import {
  IonAlert,
  IonButton,
  IonIcon,
  IonInput,
  IonSelect,
  IonSelectOption,
  IonTextarea,
  onIonViewWillEnter,
} from '@ionic/vue';
import { chevronForwardOutline, searchOutline } from 'ionicons/icons';
import { computed, ref } from 'vue';
import { useI18n } from 'vue-i18n';
import { useRoute, useRouter } from 'vue-router';

import AppPage from '@/components/AppPage.vue';
import EmptyState from '@/components/EmptyState.vue';
import {
  collectionDisplayName,
  finishedCount,
  projectProgress,
} from '@/domain/collection';
import type { ProjectRecord } from '@/domain/project';
import { resolveProjectCoverUrl } from '@/services/projectService';
import { useAppStore } from '@/stores/app';
import { useCollectionStore } from '@/stores/collection';
import { useProjectsStore } from '@/stores/projects';

const { t } = useI18n();
const route = useRoute();
const router = useRouter();
const appStore = useAppStore();
const collectionStore = useCollectionStore();
const projectsStore = useProjectsStore();
const locale = computed(() => appStore.locale);

const loading = ref(true);
const busy = ref(false);
const project = ref<ProjectRecord | null>(null);
const coverUrl = ref<string | null>(null);
const name = ref('');
const description = ref('');
const gameId = ref('');
const factionId = ref('');
const addQuery = ref('');
const message = ref<string | null>(null);
const confirmDelete = ref(false);

const members = computed(() =>
  project.value ? projectsStore.miniaturesFor(project.value.id) : [],
);
const progress = computed(() => projectProgress(members.value));
const finished = computed(() => finishedCount(members.value));
const availableMiniatures = computed(() =>
  projectsStore.collection.filter((item) => item.projectId !== project.value?.id),
);
const visibleAvailable = computed(() => {
  const query = addQuery.value.trim().toLocaleLowerCase(locale.value);
  if (!query) {
    return availableMiniatures.value;
  }
  return availableMiniatures.value.filter((item) =>
    collectionDisplayName(item, locale.value).toLocaleLowerCase(locale.value).includes(query),
  );
});
const visibleFactions = computed(() =>
  collectionStore.factions.filter((faction) => !gameId.value || faction.gameId === gameId.value),
);

const deleteButtons = computed(() => [
  { text: t('common.cancel'), role: 'cancel' },
  {
    text: t('common.delete'),
    role: 'destructive',
    handler: () => {
      void onDelete();
    },
  },
]);

onIonViewWillEnter(() => {
  void load();
});

async function load(): Promise<void> {
  loading.value = true;
  const id = String(route.params.id ?? '');
  try {
    await Promise.all([projectsStore.refresh(), collectionStore.refresh()]);
    project.value = await projectsStore.loadProject(id);
    if (!project.value) {
      return;
    }
    name.value = project.value.name;
    description.value = project.value.description ?? '';
    gameId.value = project.value.gameId ?? '';
    factionId.value = project.value.factionId ?? '';
    coverUrl.value = await resolveProjectCoverUrl(project.value);
  } catch (error) {
    message.value = error instanceof Error ? error.message : t('projects.missing');
  } finally {
    loading.value = false;
  }
}

function onGame(event: CustomEvent<{ value?: string }>): void {
  gameId.value = String(event.detail.value ?? '');
  factionId.value = '';
}

async function onSave(): Promise<void> {
  if (!project.value) {
    return;
  }
  busy.value = true;
  try {
    project.value = await projectsStore.saveProject(project.value.id, {
      name: name.value,
      description: description.value,
      gameId: gameId.value || null,
      factionId: factionId.value || null,
    });
    message.value = t('projects.saved');
  } catch (error) {
    message.value = error instanceof Error ? error.message : t('projects.missing');
  } finally {
    busy.value = false;
  }
}

async function onCover(event: Event): Promise<void> {
  const input = event.target as HTMLInputElement;
  const file = input.files?.[0];
  if (!file || !project.value) {
    return;
  }
  busy.value = true;
  try {
    await projectsStore.uploadCover(project.value.id, file);
    project.value = await projectsStore.loadProject(project.value.id);
    coverUrl.value = project.value ? await resolveProjectCoverUrl(project.value) : null;
  } catch (error) {
    message.value = error instanceof Error ? error.message : t('projects.missing');
  } finally {
    busy.value = false;
    input.value = '';
  }
}

async function onAdd(miniatureId: string): Promise<void> {
  if (!project.value) {
    return;
  }
  busy.value = true;
  try {
    await projectsStore.setMembership(miniatureId, project.value.id);
    await collectionStore.refresh();
  } catch (error) {
    message.value = error instanceof Error ? error.message : t('projects.missing');
  } finally {
    busy.value = false;
  }
}

async function onRemove(miniatureId: string): Promise<void> {
  busy.value = true;
  try {
    await projectsStore.setMembership(miniatureId, null);
    await collectionStore.refresh();
  } catch (error) {
    message.value = error instanceof Error ? error.message : t('projects.missing');
  } finally {
    busy.value = false;
  }
}

async function onDelete(): Promise<void> {
  if (!project.value) {
    return;
  }
  await projectsStore.removeProject(project.value.id);
  await router.replace('/tabs/collection/projects');
}
</script>
