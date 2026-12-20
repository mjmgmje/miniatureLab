<template>
  <AppPage
    :title="t('projects.create')"
    show-back
    back-href="/tabs/collection/projects"
    :back-text="t('common.backToProjects')"
  >
    <EmptyState
      v-if="!projectsStore.configured"
      :title="t('projects.create')"
      :body="t('projects.supabaseMissing')"
    />
    <form v-else class="ml-surface ml-form ion-padding" @submit.prevent="onSubmit">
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
        <ion-select-option
          v-for="faction in visibleFactions"
          :key="faction.id"
          :value="faction.id"
        >
          {{ locale === 'en' ? faction.nameEn : (faction.nameEs || faction.nameEn) }}
        </ion-select-option>
      </ion-select>
      <p v-if="formError" class="ml-note">{{ formError }}</p>
      <ion-button type="submit" color="secondary" :disabled="busy">
        {{ t('common.save') }}
      </ion-button>
    </form>
  </AppPage>
</template>

<script setup lang="ts">
import {
  IonButton,
  IonInput,
  IonSelect,
  IonSelectOption,
  IonTextarea,
  onIonViewWillEnter,
} from '@ionic/vue';
import { computed, ref } from 'vue';
import { useI18n } from 'vue-i18n';
import { useRouter } from 'vue-router';

import AppPage from '@/components/AppPage.vue';
import EmptyState from '@/components/EmptyState.vue';
import { validateProjectName } from '@/domain/project';
import { useAppStore } from '@/stores/app';
import { useCollectionStore } from '@/stores/collection';
import { useProjectsStore } from '@/stores/projects';

const { t } = useI18n();
const router = useRouter();
const appStore = useAppStore();
const collectionStore = useCollectionStore();
const projectsStore = useProjectsStore();
const locale = computed(() => appStore.locale);

const name = ref('');
const description = ref('');
const gameId = ref('');
const factionId = ref('');
const formError = ref<string | null>(null);
const busy = ref(false);

const visibleFactions = computed(() =>
  collectionStore.factions.filter((faction) => !gameId.value || faction.gameId === gameId.value),
);

onIonViewWillEnter(() => {
  void collectionStore.refresh();
});

function onGame(event: CustomEvent<{ value?: string }>): void {
  gameId.value = String(event.detail.value ?? '');
  factionId.value = '';
}

async function onSubmit(): Promise<void> {
  formError.value = null;
  if (!validateProjectName(name.value)) {
    formError.value = t('projects.nameRequired');
    return;
  }

  busy.value = true;
  try {
    const created = await projectsStore.addProject({
      name: name.value,
      description: description.value,
      gameId: gameId.value || null,
      factionId: factionId.value || null,
    });
    await router.replace(`/tabs/collection/projects/${created.id}`);
  } catch (error) {
    formError.value = error instanceof Error ? error.message : t('projects.missing');
  } finally {
    busy.value = false;
  }
}
</script>
