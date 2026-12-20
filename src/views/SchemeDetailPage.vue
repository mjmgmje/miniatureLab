<template>
  <AppPage
    :title="pageTitle"
    show-back
    back-href="/tabs/collection"
    :back-text="t('common.backToCollection')"
  >
    <EmptyState
      v-if="!labStore.configured"
      :title="t('lab.title')"
      :body="t('lab.supabaseMissing')"
    />
    <p v-else-if="loading" class="ml-note">{{ t('common.loading') }}</p>
    <EmptyState
      v-else-if="!scheme"
      :show-chip="false"
      :title="t('lab.missing')"
      :body="t('lab.emptySchemesBody')"
    />
    <section v-else class="ml-surface ml-form ion-padding">
      <p class="ml-note">{{ scheme.miniatureName }} · {{ t(`schemeKind.${scheme.kind}`) }}</p>
      <ion-input
        :label="t('lab.name')"
        label-placement="stacked"
        :value="name"
        @ion-input="name = String($event.detail.value ?? '')"
      />
      <ion-input
        :label="t('lab.style')"
        label-placement="stacked"
        :value="style"
        @ion-input="style = String($event.detail.value ?? '')"
      />
      <ion-input
        :label="t('lab.difficulty')"
        label-placement="stacked"
        :value="difficulty"
        @ion-input="difficulty = String($event.detail.value ?? '')"
      />
      <ion-textarea
        :label="t('lab.description')"
        label-placement="stacked"
        :value="description"
        @ion-input="description = String($event.detail.value ?? '')"
      />
      <ion-textarea
        :label="t('lab.summary')"
        label-placement="stacked"
        :value="summary"
        @ion-input="summary = String($event.detail.value ?? '')"
      />
      <p v-if="message" class="ml-note">{{ message }}</p>
      <div class="ml-actions">
        <ion-button color="primary" :disabled="busy" @click="onSave">
          {{ t('common.save') }}
        </ion-button>
        <ion-button color="primary" fill="outline" :disabled="busy" @click="onOpenRecipe">
          {{ scheme.recipeId ? t('lab.openRecipe') : t('lab.createRecipe') }}
        </ion-button>
        <ion-button color="danger" fill="outline" :disabled="busy" @click="confirmDelete = true">
          {{ t('common.delete') }}
        </ion-button>
      </div>
    </section>

    <ion-alert
      :is-open="confirmDelete"
      :header="t('common.delete')"
      :message="t('lab.deleteConfirm')"
      :buttons="deleteButtons"
      @did-dismiss="confirmDelete = false"
    />
  </AppPage>
</template>

<script setup lang="ts">
import { IonAlert, IonButton, IonInput, IonTextarea, onIonViewWillEnter } from '@ionic/vue';
import { computed, ref } from 'vue';
import { useI18n } from 'vue-i18n';
import { useRoute, useRouter } from 'vue-router';

import AppPage from '@/components/AppPage.vue';
import EmptyState from '@/components/EmptyState.vue';
import { validateSchemeName, type PaintingScheme } from '@/domain/lab';
import { useLabStore } from '@/stores/lab';

const { t } = useI18n();
const route = useRoute();
const router = useRouter();
const labStore = useLabStore();

const loading = ref(true);
const busy = ref(false);
const scheme = ref<PaintingScheme | null>(null);
const name = ref('');
const style = ref('');
const difficulty = ref('');
const description = ref('');
const summary = ref('');
const message = ref<string | null>(null);
const confirmDelete = ref(false);
const pageTitle = computed(() => scheme.value?.name || t('lab.title'));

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
  try {
    scheme.value = await labStore.loadScheme(String(route.params.id ?? ''));
    if (!scheme.value) {
      return;
    }
    name.value = scheme.value.name;
    style.value = scheme.value.style ?? '';
    difficulty.value = scheme.value.difficulty ?? '';
    description.value = scheme.value.description ?? '';
    summary.value = scheme.value.summary ?? '';
  } catch (error) {
    message.value = error instanceof Error ? error.message : t('lab.loadError');
  } finally {
    loading.value = false;
  }
}

async function onSave(): Promise<void> {
  if (!scheme.value) {
    return;
  }
  if (!validateSchemeName(name.value)) {
    message.value = t('lab.nameRequired');
    return;
  }
  busy.value = true;
  try {
    scheme.value = await labStore.saveScheme(scheme.value.id, {
      name: name.value,
      style: style.value,
      difficulty: difficulty.value,
      description: description.value,
      summary: summary.value,
    });
    message.value = t('lab.saved');
  } catch (error) {
    message.value = error instanceof Error ? error.message : t('lab.loadError');
  } finally {
    busy.value = false;
  }
}

async function onOpenRecipe(): Promise<void> {
  if (!scheme.value) {
    return;
  }
  busy.value = true;
  try {
    const recipeId = await labStore.ensureRecipe(scheme.value);
    await router.push(`/tabs/lab/recipes/${recipeId}`);
  } catch (error) {
    message.value = error instanceof Error ? error.message : t('lab.loadError');
  } finally {
    busy.value = false;
  }
}

async function onDelete(): Promise<void> {
  if (!scheme.value) {
    return;
  }
  await labStore.removeScheme(scheme.value.id);
  await router.replace(
    scheme.value.userMiniatureId
      ? `/tabs/collection/${scheme.value.userMiniatureId}`
      : '/tabs/collection',
  );
}
</script>
