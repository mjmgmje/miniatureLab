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
import { ref } from 'vue';
import { useI18n } from 'vue-i18n';
import { useRouter } from 'vue-router';

import AppPage from '@/components/AppPage.vue';
import EmptyState from '@/components/EmptyState.vue';
import { useProjectTaxonomy } from '@/composables/useProjectTaxonomy';
import { validateProjectName } from '@/domain/project';
import { useCollectionStore } from '@/stores/collection';
import { useProjectsStore } from '@/stores/projects';

const { t } = useI18n();
const router = useRouter();
const collectionStore = useCollectionStore();
const projectsStore = useProjectsStore();

const name = ref('');
const description = ref('');
const gameId = ref('');
const factionId = ref('');
const formError = ref<string | null>(null);
const busy = ref(false);
const {
  gameOpen,
  factionOpen,
  selectedGameName,
  selectedFactionName,
  gameButtons,
  factionButtons,
} = useProjectTaxonomy(gameId, factionId);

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
