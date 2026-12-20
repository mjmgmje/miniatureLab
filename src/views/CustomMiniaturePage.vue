<template>
  <AppPage :title="t('custom.title')" show-back title-placement="brand">
    <EmptyState
      v-if="!collectionStore.configured"
      :title="t('custom.title')"
      :body="t('collection.supabaseMissing')"
    />

    <form v-else class="ml-custom-form" @submit.prevent="onSubmit('save')">
      <label class="ml-custom-photo">
        <input
          class="ml-visually-hidden"
          type="file"
          accept="image/jpeg,image/png,image/webp"
          @change="onImage"
        >
        <img
          v-if="imagePreview"
          class="ml-custom-photo-preview"
          :src="imagePreview"
          :alt="t('custom.addPhoto')"
        >
        <template v-else>
          <ion-icon :icon="cameraOutline" />
          <strong>{{ t('custom.addPhoto') }}</strong>
          <span>{{ t('custom.photoHint') }}</span>
        </template>
      </label>

      <label class="ml-custom-field">
        <span>{{ t('custom.name') }}</span>
        <input
          v-model="name"
          type="text"
          :placeholder="t('custom.namePlaceholder')"
        >
      </label>

      <label class="ml-custom-field">
        <span>{{ t('custom.game') }}</span>
        <input
          v-model="gameOrCategory"
          type="text"
          :placeholder="t('custom.gamePlaceholder')"
        >
      </label>

      <label class="ml-custom-field">
        <span>{{ t('custom.descriptionOptional') }}</span>
        <textarea
          v-model="description"
          rows="3"
          :placeholder="t('custom.descriptionPlaceholder')"
        />
      </label>

      <section class="ml-custom-scheme">
        <h2>{{ t('custom.scheme') }}</h2>
        <div class="ml-custom-scheme-actions">
          <button
            class="ml-scheme-cta-primary"
            type="button"
            :disabled="busy"
            @click="onSubmit('ai')"
          >
            <ion-icon :icon="sparklesOutline" />
            {{ t('item.generateAi') }}
          </button>
          <button
            class="ml-scheme-cta-secondary"
            type="button"
            :disabled="busy"
            @click="onSubmit('manual')"
          >
            <ion-icon :icon="addOutline" />
            {{ t('custom.createScheme') }}
          </button>
        </div>
      </section>

      <label class="ml-custom-rulesheet">
        <input
          class="ml-visually-hidden"
          type="file"
          accept="image/jpeg,image/png,image/webp,application/pdf"
          @change="onRulesheet"
        >
        <ion-icon class="ml-custom-rulesheet-icon" :icon="documentTextOutline" />
        <span class="ml-custom-rulesheet-copy">
          <strong>{{ t('custom.rulesheet') }}</strong>
          <span>{{ rulesheet?.name || t('custom.rulesheetHint') }}</span>
        </span>
        <span class="ml-custom-rulesheet-add">
          <ion-icon :icon="addOutline" />
        </span>
      </label>

      <p v-if="formError" class="ml-note">{{ formError }}</p>

      <button class="ml-custom-save" type="submit" :disabled="busy">
        <ion-icon :icon="checkmarkOutline" />
        {{ t('custom.save') }}
      </button>
    </form>
  </AppPage>
</template>

<script setup lang="ts">
import { IonIcon } from '@ionic/vue';
import {
  addOutline,
  cameraOutline,
  checkmarkOutline,
  documentTextOutline,
  sparklesOutline,
} from 'ionicons/icons';
import { onBeforeUnmount, ref } from 'vue';
import { useI18n } from 'vue-i18n';
import { useRouter } from 'vue-router';

import AppPage from '@/components/AppPage.vue';
import EmptyState from '@/components/EmptyState.vue';
import { validateCustomMiniature } from '@/domain/customMiniature';
import { useCollectionStore } from '@/stores/collection';

type CustomSaveAction = 'save' | 'manual' | 'ai';

const { t } = useI18n();
const router = useRouter();
const collectionStore = useCollectionStore();

const name = ref('');
const gameOrCategory = ref('');
const description = ref('');
const image = ref<File | null>(null);
const imagePreview = ref('');
const rulesheet = ref<File | null>(null);
const formError = ref<string | null>(null);
const busy = ref(false);

function onImage(event: Event): void {
  const input = event.target as HTMLInputElement;
  image.value = input.files?.[0] ?? null;
  if (imagePreview.value) {
    URL.revokeObjectURL(imagePreview.value);
  }
  imagePreview.value = image.value ? URL.createObjectURL(image.value) : '';
}

function onRulesheet(event: Event): void {
  const input = event.target as HTMLInputElement;
  rulesheet.value = input.files?.[0] ?? null;
}

async function onSubmit(action: CustomSaveAction): Promise<void> {
  formError.value = null;
  const validation = validateCustomMiniature({
    name: name.value,
    gameOrCategory: gameOrCategory.value,
    description: description.value,
    scheme: '',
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
      scheme: '',
      image: image.value,
      rulesheet: rulesheet.value,
    });
    const query = action === 'ai'
      ? '?generateScheme=1'
      : action === 'manual'
        ? '?createScheme=1'
        : '';
    await router.replace(`/tabs/collection/${created.id}${query}`);
  } catch (error) {
    formError.value = error instanceof Error ? error.message : t('collection.loadError');
  } finally {
    busy.value = false;
  }
}

onBeforeUnmount(() => {
  if (imagePreview.value) {
    URL.revokeObjectURL(imagePreview.value);
  }
});
</script>
