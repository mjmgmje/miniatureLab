<template>
  <AppPage :title="t('custom.title')" show-back>
    <EmptyState
      v-if="!collectionStore.configured"
      :title="t('custom.title')"
      :body="t('collection.supabaseMissing')"
    />

    <form v-else class="ml-surface ml-form ion-padding" @submit.prevent="onSubmit">
      <p class="ml-note">{{ t('custom.intro') }}</p>
      <p class="ml-note">{{ t('custom.noAi') }}</p>
      <ion-input
        :label="t('custom.name')"
        label-placement="stacked"
        :value="name"
        @ion-input="name = String($event.detail.value ?? '')"
      />
      <label class="ml-file">
        <span>{{ t('custom.image') }}</span>
        <input type="file" accept="image/jpeg,image/png,image/webp" @change="onImage">
      </label>
      <ion-input
        :label="t('custom.game')"
        label-placement="stacked"
        :value="gameOrCategory"
        @ion-input="gameOrCategory = String($event.detail.value ?? '')"
      />
      <ion-textarea
        :label="t('custom.description')"
        label-placement="stacked"
        :value="description"
        @ion-input="description = String($event.detail.value ?? '')"
      />
      <ion-textarea
        :label="t('custom.scheme')"
        label-placement="stacked"
        :value="scheme"
        @ion-input="scheme = String($event.detail.value ?? '')"
      />
      <label class="ml-file">
        <span>{{ t('custom.rulesheet') }} ({{ t('common.optional') }})</span>
        <input type="file" accept="image/jpeg,image/png,image/webp,application/pdf" @change="onRulesheet">
      </label>
      <p v-if="formError" class="ml-note">{{ formError }}</p>
      <ion-button type="submit" color="secondary" :disabled="busy">
        {{ t('custom.save') }}
      </ion-button>
    </form>
  </AppPage>
</template>

<script setup lang="ts">
import { IonButton, IonInput, IonTextarea } from '@ionic/vue';
import { ref } from 'vue';
import { useI18n } from 'vue-i18n';
import { useRouter } from 'vue-router';

import AppPage from '@/components/AppPage.vue';
import EmptyState from '@/components/EmptyState.vue';
import { validateCustomMiniature } from '@/domain/customMiniature';
import { useCollectionStore } from '@/stores/collection';

const { t } = useI18n();
const router = useRouter();
const collectionStore = useCollectionStore();

const name = ref('');
const gameOrCategory = ref('');
const description = ref('');
const scheme = ref('');
const image = ref<File | null>(null);
const rulesheet = ref<File | null>(null);
const formError = ref<string | null>(null);
const busy = ref(false);

function onImage(event: Event): void {
  const input = event.target as HTMLInputElement;
  image.value = input.files?.[0] ?? null;
}

function onRulesheet(event: Event): void {
  const input = event.target as HTMLInputElement;
  rulesheet.value = input.files?.[0] ?? null;
}

async function onSubmit(): Promise<void> {
  formError.value = null;
  const validation = validateCustomMiniature({
    name: name.value,
    gameOrCategory: gameOrCategory.value,
    description: description.value,
    scheme: scheme.value,
    hasImage: image.value !== null,
  });

  if (!validation.ok) {
    if (validation.errors.includes('name')) {
      formError.value = t('custom.nameRequired');
    } else if (validation.errors.includes('gameOrCategory')) {
      formError.value = t('custom.gameRequired');
    } else {
      formError.value = t('custom.imageRequired');
    }
    return;
  }

  if (!image.value) {
    formError.value = t('custom.imageRequired');
    return;
  }

  busy.value = true;
  try {
    const created = await collectionStore.addCustom({
      name: name.value,
      gameOrCategory: gameOrCategory.value,
      description: description.value,
      scheme: scheme.value,
      image: image.value,
      rulesheet: rulesheet.value,
    });
    await router.replace(`/tabs/collection/${created.id}`);
  } catch (error) {
    formError.value = error instanceof Error ? error.message : t('collection.loadError');
  } finally {
    busy.value = false;
  }
}
</script>
