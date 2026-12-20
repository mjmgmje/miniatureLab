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

      <section class="ml-surface ml-form ion-padding">
        <h2>{{ t('projects.miniatures') }}</h2>
        <p v-if="members.length === 0" class="ml-note">{{ t('projects.noMiniatures') }}</p>
        <article v-for="item in members" :key="item.id" class="ml-stack">
          <router-link :to="`/tabs/collection/${item.id}`">
            {{ collectionDisplayName(item, locale) }} · {{ t(`status.${item.status}`) }}
          </router-link>
          <ion-button fill="outline" size="small" @click="onRemove(item.id)">
            {{ t('projects.removeMiniature') }}
          </ion-button>
        </article>
        <ion-select
          :label="t('projects.addMiniature')"
          label-placement="stacked"
          :value="selectedMiniature"
          interface="popover"
          @ion-change="selectedMiniature = String($event.detail.value ?? '')"
        >
          <ion-select-option value="">{{ t('common.none') }}</ion-select-option>
          <ion-select-option
            v-for="item in availableMiniatures"
            :key="item.id"
            :value="item.id"
          >
            {{ collectionDisplayName(item, locale) }}
          </ion-select-option>
        </ion-select>
        <ion-button
          fill="outline"
          :disabled="!selectedMiniature || busy"
          @click="onAdd"
        >
          {{ t('projects.addMiniature') }}
        </ion-button>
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
  IonInput,
  IonSelect,
  IonSelectOption,
  IonTextarea,
  onIonViewWillEnter,
} from '@ionic/vue';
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
const selectedMiniature = ref('');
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

async function onAdd(): Promise<void> {
  if (!project.value || !selectedMiniature.value) {
    return;
  }
  busy.value = true;
  try {
    await projectsStore.setMembership(selectedMiniature.value, project.value.id);
    selectedMiniature.value = '';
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
