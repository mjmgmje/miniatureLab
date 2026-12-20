<template>
  <AppPage :title="pageTitle" show-back>
    <EmptyState
      v-if="!collectionStore.configured"
      :title="t('item.title')"
      :body="t('collection.supabaseMissing')"
    />
    <p v-else-if="loading" class="ml-note">{{ t('common.loading') }}</p>
    <EmptyState
      v-else-if="!item"
      :show-chip="false"
      :title="t('item.missing')"
      :body="t('collection.emptyBody')"
    />
    <template v-else>
      <img v-if="imageUrl" class="ml-cover" :src="imageUrl" :alt="pageTitle">
      <section class="ml-surface ml-form ion-padding">
        <p class="ml-note">
          {{ item.catalogMiniatureId ? t('collection.catalogBadge') : t('collection.customBadge') }}
        </p>
        <p v-if="!item.catalogMiniatureId" class="ml-note">{{ t('custom.noAi') }}</p>
        <ion-input
          :label="t('item.name')"
          label-placement="stacked"
          :value="name"
          @ion-input="name = String($event.detail.value ?? '')"
        />
        <ion-select
          :label="t('collection.status')"
          label-placement="stacked"
          :value="status"
          interface="popover"
          @ion-change="onStatus"
        >
          <ion-select-option v-for="entry in statuses" :key="entry" :value="entry">
            {{ t(`status.${entry}`) }}
          </ion-select-option>
        </ion-select>
        <ion-select
          :label="t('item.project')"
          label-placement="stacked"
          :value="projectId"
          interface="popover"
          @ion-change="projectId = String($event.detail.value ?? '')"
        >
          <ion-select-option value="">{{ t('collection.noProject') }}</ion-select-option>
          <ion-select-option v-for="project in projectsStore.projects" :key="project.id" :value="project.id">
            {{ project.name }}
          </ion-select-option>
        </ion-select>
        <ion-input
          type="date"
          :label="t('item.startedOn')"
          label-placement="stacked"
          :value="startedOn"
          @ion-input="startedOn = String($event.detail.value ?? '')"
        />
        <ion-input
          type="date"
          :label="t('item.finishedOn')"
          label-placement="stacked"
          :value="finishedOn"
          @ion-input="finishedOn = String($event.detail.value ?? '')"
        />
        <ion-textarea
          :label="t('item.notes')"
          label-placement="stacked"
          :value="notes"
          @ion-input="notes = String($event.detail.value ?? '')"
        />
        <template v-if="!item.catalogMiniatureId">
          <ion-input
            :label="t('custom.game')"
            label-placement="stacked"
            :value="gameLabel"
            @ion-input="gameLabel = String($event.detail.value ?? '')"
          />
          <ion-textarea
            :label="t('item.description')"
            label-placement="stacked"
            :value="description"
            @ion-input="description = String($event.detail.value ?? '')"
          />
          <ion-textarea
            :label="t('item.scheme')"
            label-placement="stacked"
            :value="scheme"
            @ion-input="scheme = String($event.detail.value ?? '')"
          />
          <p v-if="rulesheetUrl">
            <a :href="rulesheetUrl" target="_blank" rel="noreferrer">{{ t('item.rulesheet') }}</a>
          </p>
          <p v-else class="ml-note">{{ t('item.noRulesheet') }}</p>
        </template>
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
        <h2>{{ t('item.photos') }}</h2>
        <label class="ml-file">
          <span>{{ t('item.addPhoto') }}</span>
          <input type="file" accept="image/jpeg,image/png,image/webp" @change="onPhoto">
        </label>
        <div class="ml-photo-grid">
          <img
            v-for="photo in photos"
            :key="photo.id"
            :src="photo.signedUrl || ''"
            :alt="t('item.photos')"
          >
        </div>
      </section>
    </template>

    <ion-alert
      :is-open="confirmDelete"
      :header="t('common.delete')"
      :message="t('item.deleteConfirm')"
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
  COLLECTION_STATUSES,
  collectionDisplayName,
  isCollectionStatus,
  type CollectionItem,
  type CollectionStatus,
} from '@/domain/collection';
import { createPrivateSignedUrl } from '@/services/storageService';
import type { CollectionPhoto } from '@/services/collectionService';
import { useAppStore } from '@/stores/app';
import { useCollectionStore } from '@/stores/collection';
import { useProjectsStore } from '@/stores/projects';

const { t } = useI18n();
const route = useRoute();
const router = useRouter();
const appStore = useAppStore();
const collectionStore = useCollectionStore();
const projectsStore = useProjectsStore();
const statuses = COLLECTION_STATUSES;

const loading = ref(true);
const busy = ref(false);
const item = ref<CollectionItem | null>(null);
const photos = ref<CollectionPhoto[]>([]);
const imageUrl = ref<string | null>(null);
const rulesheetUrl = ref<string | null>(null);
const name = ref('');
const status = ref<CollectionStatus>('unassembled');
const notes = ref('');
const startedOn = ref('');
const finishedOn = ref('');
const projectId = ref('');
const gameLabel = ref('');
const description = ref('');
const scheme = ref('');
const message = ref<string | null>(null);
const confirmDelete = ref(false);

const pageTitle = computed(() =>
  item.value ? collectionDisplayName(item.value, appStore.locale) : t('item.title'),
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
  message.value = null;
  const id = String(route.params.id ?? '');
  try {
    await projectsStore.refresh();
    item.value = await collectionStore.loadItem(id);
    if (!item.value) {
      return;
    }
    name.value = collectionDisplayName(item.value, appStore.locale);
    status.value = item.value.status;
    notes.value = item.value.notes ?? '';
    startedOn.value = item.value.startedOn ?? '';
    finishedOn.value = item.value.finishedOn ?? '';
    projectId.value = item.value.projectId ?? '';
    gameLabel.value = item.value.customGameLabel ?? '';
    description.value = item.value.customDescription ?? '';
    scheme.value = item.value.customScheme ?? '';
    imageUrl.value = item.value.customImagePath
      ? await createPrivateSignedUrl(item.value.customImagePath)
      : null;
    rulesheetUrl.value = item.value.customRulesheetPath
      ? await createPrivateSignedUrl(item.value.customRulesheetPath)
      : null;
    photos.value = await collectionStore.photosFor(id);
  } catch (error) {
    message.value = error instanceof Error ? error.message : t('collection.loadError');
  } finally {
    loading.value = false;
  }
}

function onStatus(event: CustomEvent<{ value?: string }>): void {
  const value = event.detail.value ?? '';
  if (isCollectionStatus(value)) {
    status.value = value;
  }
}

async function onSave(): Promise<void> {
  if (!item.value) {
    return;
  }
  busy.value = true;
  message.value = null;
  try {
    item.value = await collectionStore.saveItem(item.value.id, {
      customName: name.value,
      status: status.value,
      notes: notes.value,
      startedOn: startedOn.value || null,
      finishedOn: finishedOn.value || null,
      projectId: projectId.value || null,
      customDescription: item.value.catalogMiniatureId ? undefined : description.value,
      customScheme: item.value.catalogMiniatureId ? undefined : scheme.value,
      customGameLabel: item.value.catalogMiniatureId ? undefined : gameLabel.value,
    });
    message.value = t('item.saved');
  } catch (error) {
    message.value = error instanceof Error ? error.message : t('collection.loadError');
  } finally {
    busy.value = false;
  }
}

async function onPhoto(event: Event): Promise<void> {
  const input = event.target as HTMLInputElement;
  const file = input.files?.[0];
  if (!file || !item.value) {
    return;
  }
  busy.value = true;
  try {
    await collectionStore.addPhoto(item.value.id, file);
    photos.value = await collectionStore.photosFor(item.value.id);
  } catch (error) {
    message.value = error instanceof Error ? error.message : t('collection.loadError');
  } finally {
    busy.value = false;
    input.value = '';
  }
}

async function onDelete(): Promise<void> {
  if (!item.value) {
    return;
  }
  await collectionStore.removeItem(item.value.id);
  await router.replace('/tabs/collection');
}
</script>
