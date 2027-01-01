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
      <p v-if="!projectsStore.hasCollection" class="ml-note">{{ t('common.loading') }}</p>
      <section v-else class="ml-surface ml-project-progress">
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
        <FormField v-model="name" :label="t('projects.name')" />
        <FormField v-model="description" :label="t('projects.description')" multiline />
        <PickerField
          :label="t('projects.game')"
          :value="selectedGameName"
          @open="gameOpen = true"
        />
        <PickerField
          :label="t('projects.faction')"
          :value="selectedFactionName"
          @open="factionOpen = true"
        />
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
          v-if="projectsStore.hasCollection && members.length === 0"
          :show-chip="false"
          :title="t('projects.noMiniatures')"
          :body="t('projects.noMiniaturesBody')"
        />
        <ItemCard
          v-for="item in members"
          :key="item.id"
          :title="collectionDisplayName(item, locale)"
          :subtitle="t(`status.${item.status}`)"
          :to="`/tabs/collection/${item.id}`"
          :image-src="collectionStore.imageUrls[item.id]"
          @visible="collectionStore.requestImage(item)"
          :fallback="t(`status.${item.status}`)"
          trailing="remove"
          :action-label="t('projects.removeMiniature')"
          :action-disabled="busy"
          @action="onRemove(item.id)"
        />
      </section>

      <section class="ml-stack">
        <h2 class="ml-section-title">{{ t('projects.addMiniature') }}</h2>
        <SearchFilterBar
          :model-value="addQuery"
          :placeholder="t('collection.searchPlaceholder')"
          :show-filter="false"
          @update:model-value="addQuery = $event"
        />
        <EmptyState
          v-if="projectsStore.hasCollection && availableMiniatures.length === 0"
          :show-chip="false"
          :title="t('projects.noneAvailable')"
          :body="t('projects.noneAvailableBody')"
        />
        <EmptyState
          v-else-if="projectsStore.hasCollection && visibleAvailable.length === 0"
          :show-chip="false"
          :title="t('collection.emptyFilteredTitle')"
          :body="t('collection.emptyFilteredBody')"
        />
        <ItemCard
          v-for="item in visibleAvailable"
          :key="`add-${item.id}`"
          :title="collectionDisplayName(item, locale)"
          :subtitle="availableSubtitle(item)"
          :to="`/tabs/collection/${item.id}`"
          :image-src="collectionStore.imageUrls[item.id]"
          @visible="collectionStore.requestImage(item)"
          :fallback="t(`status.${item.status}`)"
          trailing="add"
          :action-label="t('projects.addToProject')"
          :action-disabled="busy"
          @action="onAdd(item.id)"
        />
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
  imageOutline,
  trashOutline,
} from 'ionicons/icons';
import { computed, ref } from 'vue';
import { useI18n } from 'vue-i18n';
import { useRoute, useRouter } from 'vue-router';

import AppPage from '@/components/AppPage.vue';
import EmptyState from '@/components/EmptyState.vue';
import FormField from '@/components/FormField.vue';
import ItemCard from '@/components/ItemCard.vue';
import LoadFade from '@/components/LoadFade.vue';
import LoadingSkeleton from '@/components/LoadingSkeleton.vue';
import PickerField from '@/components/PickerField.vue';
import SearchFilterBar from '@/components/SearchFilterBar.vue';
import { useProjectTaxonomy } from '@/composables/useProjectTaxonomy';
import {
  collectionDisplayName,
  finishedCount,
  projectProgress,
} from '@/domain/collection';
import type { CollectionItem } from '@/domain/collection';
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
const {
  gameOpen,
  factionOpen,
  selectedGameName,
  selectedFactionName,
  gameButtons,
  factionButtons,
} = useProjectTaxonomy(gameId, factionId);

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
function availableSubtitle(item: CollectionItem): string {
  const status = t(`status.${item.status}`);
  return item.projectName ? `${status} · ${item.projectName}` : status;
}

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

function applyProject(row: ProjectRecord): void {
  project.value = row;
  name.value = row.name;
  description.value = row.description ?? '';
  gameId.value = row.gameId ?? '';
  factionId.value = row.factionId ?? '';
  loading.value = false;
}
let loadEpoch = 0;
const formSnapshot = () => JSON.stringify([name.value, description.value, gameId.value, factionId.value]);
async function load(): Promise<void> {
  const id = String(route.params.id ?? '');
  const version = ++loadEpoch;
  const alive = () => version === loadEpoch && String(route.params.id ?? '') === id;
  if (project.value?.id !== id) { project.value = null; coverUrl.value = null; }
  const cached = projectsStore.peekProject(id);
  if (cached) applyProject(cached);
  coverUrl.value ||= projectsStore.coverUrls[id] ?? null;
  loading.value = !project.value;
  const initial = formSnapshot();
  const previous = project.value;
  void collectionStore.refresh();
  try {
    const row = await projectsStore.loadProject(id);
    if (!alive()) return;
    if (!row) { project.value = null; return; }
    if (!busy.value && previous === project.value && initial === formSnapshot()) applyProject(row);
    void resolveProjectCoverUrl(row).then((url) => { if (alive() && !busy.value) coverUrl.value = url; }).catch(() => undefined);
  } catch (error) {
    if (alive()) message.value = error instanceof Error ? error.message : t('projects.missing');
  } finally { if (alive()) loading.value = false; }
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
