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
    <LoadFade v-else :pending="loading && !project">
      <template #pending>
        <LoadingSkeleton variant="form" />
      </template>
    <EmptyState
      v-if="!project"
      :show-chip="false"
      :title="t('projects.missing')"
      :body="t('projects.emptyBody')"
    />
    <template v-else>
      <section class="ml-surface ml-project-progress">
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
      </section>
      <section class="ml-paint-edit">
        <label class="ml-project-cover">
          <input
            class="ml-visually-hidden"
            type="file"
            accept="image/jpeg,image/png,image/webp"
            @change="onCover"
          >
          <img v-if="coverUrl" :src="coverUrl" :alt="project.name">
          <template v-else>
            <ion-icon :icon="imageOutline" aria-hidden="true" />
            <strong>{{ t('projects.cover') }}</strong>
            <span class="ml-muted">{{ t('projects.coverHint') }}</span>
          </template>
        </label>
        <label class="ml-paint-field">
          <span>{{ t('projects.name') }}</span>
          <input v-model="name" type="text">
        </label>
        <label class="ml-paint-field">
          <span>{{ t('projects.description') }}</span>
          <textarea v-model="description" rows="4" />
        </label>
        <div class="ml-paint-field">
          <span>{{ t('projects.game') }}</span>
          <button class="ml-paint-status-field" type="button" @click="gameOpen = true">
            <span>{{ selectedGameName }}</span>
            <ion-icon :icon="chevronDownOutline" aria-hidden="true" />
          </button>
        </div>
        <div class="ml-paint-field">
          <span>{{ t('projects.faction') }}</span>
          <button class="ml-paint-status-field" type="button" @click="factionOpen = true">
            <span>{{ selectedFactionName }}</span>
            <ion-icon :icon="chevronDownOutline" aria-hidden="true" />
          </button>
        </div>
        <p v-if="message" class="ml-note">{{ message }}</p>
        <button class="ml-btn-primary" type="button" :disabled="busy" @click="onSave">
          {{ t('paints.saveChanges') }}
        </button>
        <button class="ml-btn-danger" type="button" :disabled="busy" @click="confirmDelete = true">
          <ion-icon :icon="trashOutline" aria-hidden="true" />
          {{ t('projects.deleteProject') }}
        </button>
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
          class="ml-surface ml-catalog-card is-compact"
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
          </router-link>
          <button
            class="ml-catalog-add"
            type="button"
            :disabled="busy"
            :aria-label="t('projects.removeMiniature')"
            @click="onRemove(item.id)"
          >
            <ion-icon :icon="removeOutline" aria-hidden="true" />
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
          class="ml-surface ml-catalog-card is-compact"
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
          </router-link>
          <button
            class="ml-catalog-add"
            type="button"
            :disabled="busy"
            :aria-label="t('projects.addToProject')"
            @click="onAdd(item.id)"
          >
            <ion-icon :icon="addOutline" aria-hidden="true" />
          </button>
        </article>
      </section>
    </template>
    </LoadFade>

    <ion-alert
      :is-open="confirmDelete"
      :header="t('common.delete')"
      :message="t('projects.deleteConfirm')"
      :buttons="deleteButtons"
      @did-dismiss="confirmDelete = false"
    />
    <ion-action-sheet
      :is-open="gameOpen"
      :header="t('projects.game')"
      :buttons="gameButtons"
      @did-dismiss="gameOpen = false"
    />
    <ion-action-sheet
      :is-open="factionOpen"
      :header="t('projects.faction')"
      :buttons="factionButtons"
      @did-dismiss="factionOpen = false"
    />
  </AppPage>
</template>

<script setup lang="ts">
import {
  IonActionSheet,
  IonAlert,
  IonIcon,
  onIonViewWillEnter,
} from '@ionic/vue';
import {
  addOutline,
  chevronDownOutline,
  imageOutline,
  removeOutline,
  searchOutline,
  trashOutline,
} from 'ionicons/icons';
import { computed, ref } from 'vue';
import { useI18n } from 'vue-i18n';
import { useRoute, useRouter } from 'vue-router';

import AppPage from '@/components/AppPage.vue';
import EmptyState from '@/components/EmptyState.vue';
import LoadFade from '@/components/LoadFade.vue';
import LoadingSkeleton from '@/components/LoadingSkeleton.vue';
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
const gameOpen = ref(false);
const factionOpen = ref(false);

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
const selectedGameName = computed(() => {
  const game = collectionStore.games.find((entry) => entry.id === gameId.value);
  if (!game) {
    return t('common.none');
  }
  return locale.value === 'en' ? game.nameEn : game.nameEs;
});
const selectedFactionName = computed(() => {
  const faction = visibleFactions.value.find((entry) => entry.id === factionId.value);
  if (!faction) {
    return t('projects.noFaction');
  }
  return locale.value === 'en' ? faction.nameEn : (faction.nameEs || faction.nameEn);
});
const gameButtons = computed(() => [
  {
    text: t('common.none'),
    handler: () => {
      onGame('');
    },
  },
  ...collectionStore.games.map((game) => ({
    text: locale.value === 'en' ? game.nameEn : game.nameEs,
    handler: () => {
      onGame(game.id);
    },
  })),
  { text: t('common.cancel'), role: 'cancel' as const },
]);
const factionButtons = computed(() => [
  {
    text: t('projects.noFaction'),
    handler: () => {
      factionId.value = '';
    },
  },
  ...visibleFactions.value.map((faction) => ({
    text: locale.value === 'en' ? faction.nameEn : (faction.nameEs || faction.nameEn),
    handler: () => {
      factionId.value = faction.id;
    },
  })),
  { text: t('common.cancel'), role: 'cancel' as const },
]);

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
  const id = String(route.params.id ?? '');
  if (project.value?.id !== id) {
    loading.value = true;
    project.value = null;
  }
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

function onGame(value: string): void {
  gameId.value = value;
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
