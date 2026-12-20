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
    <form v-else class="ml-paint-edit" @submit.prevent="onSubmit">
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
      <p v-if="formError" class="ml-note">{{ formError }}</p>
      <button class="ml-btn-primary" type="submit" :disabled="busy">
        {{ t('common.save') }}
      </button>
    </form>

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
import { IonActionSheet, IonIcon, onIonViewWillEnter } from '@ionic/vue';
import { chevronDownOutline } from 'ionicons/icons';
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
const gameOpen = ref(false);
const factionOpen = ref(false);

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
      gameId.value = '';
      factionId.value = '';
    },
  },
  ...collectionStore.games.map((game) => ({
    text: locale.value === 'en' ? game.nameEn : game.nameEs,
    handler: () => {
      gameId.value = game.id;
      factionId.value = '';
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

onIonViewWillEnter(() => {
  void collectionStore.refresh();
});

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
