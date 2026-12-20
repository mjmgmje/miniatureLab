<template>
  <AppPage
    :title="t('lab.create')"
    show-back
    back-href="/tabs/lab"
    :back-text="t('lab.backToLab')"
  >
    <EmptyState
      v-if="!labStore.configured"
      :title="t('lab.create')"
      :body="t('lab.supabaseMissing')"
    />
    <EmptyState
      v-else-if="!collectionStore.loading && collectionStore.items.length === 0"
      :show-chip="false"
      :title="t('lab.needMiniatureTitle')"
      :body="t('lab.needMiniatureBody')"
    >
      <ion-button color="primary" router-link="/tabs/collection">
        {{ t('tabs.collection') }}
      </ion-button>
    </EmptyState>
    <form v-else class="ml-surface ml-form ion-padding" @submit.prevent="onSubmit">
      <p class="ml-note">{{ t('lab.manualOnly') }}</p>
      <ion-select
        :label="t('lab.miniature')"
        label-placement="stacked"
        :value="miniatureId"
        interface="popover"
        @ion-change="miniatureId = String($event.detail.value ?? '')"
      >
        <ion-select-option v-for="item in collectionStore.items" :key="item.id" :value="item.id">
          {{ collectionDisplayName(item, locale) }}
        </ion-select-option>
      </ion-select>
      <ion-input
        :label="t('lab.name')"
        label-placement="stacked"
        :value="name"
        @ion-input="name = String($event.detail.value ?? '')"
      />
      <ion-select
        :label="t('lab.kind')"
        label-placement="stacked"
        :value="kind"
        interface="popover"
        @ion-change="onKind"
      >
        <ion-select-option v-for="entry in kinds" :key="entry" :value="entry">
          {{ t(`schemeKind.${entry}`) }}
        </ion-select-option>
      </ion-select>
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
      <p v-if="formError" class="ml-note">{{ formError }}</p>
      <ion-button type="submit" color="primary" :disabled="busy">
        {{ t('lab.saveScheme') }}
      </ion-button>
    </form>
  </AppPage>
</template>

<script setup lang="ts">
import { IonButton, IonInput, IonSelect, IonSelectOption, IonTextarea, onIonViewWillEnter } from '@ionic/vue';
import { computed, ref } from 'vue';
import { useI18n } from 'vue-i18n';
import { useRoute, useRouter } from 'vue-router';

import AppPage from '@/components/AppPage.vue';
import EmptyState from '@/components/EmptyState.vue';
import { collectionDisplayName } from '@/domain/collection';
import { SCHEME_KINDS, isSchemeKind, validateSchemeName, type SchemeKind } from '@/domain/lab';
import { useAppStore } from '@/stores/app';
import { useCollectionStore } from '@/stores/collection';
import { useLabStore } from '@/stores/lab';

const { t } = useI18n();
const route = useRoute();
const router = useRouter();
const appStore = useAppStore();
const labStore = useLabStore();
const collectionStore = useCollectionStore();
const kinds = SCHEME_KINDS;
const locale = computed(() => appStore.locale);

const miniatureId = ref('');
const name = ref('');
const kind = ref<SchemeKind>('classic');
const style = ref('');
const difficulty = ref('');
const description = ref('');
const formError = ref<string | null>(null);
const busy = ref(false);

onIonViewWillEnter(() => {
  void loadCollection();
});

async function loadCollection(): Promise<void> {
  await collectionStore.refresh();
  const requested = String(route.query.miniature ?? '');
  if (requested && collectionStore.items.some((item) => item.id === requested)) {
    miniatureId.value = requested;
  }
}

function onKind(event: CustomEvent<{ value?: string }>): void {
  const value = event.detail.value ?? '';
  if (isSchemeKind(value)) {
    kind.value = value;
  }
}

async function onSubmit(): Promise<void> {
  formError.value = null;
  if (!miniatureId.value) {
    formError.value = t('lab.miniatureRequired');
    return;
  }
  if (!validateSchemeName(name.value)) {
    formError.value = t('lab.nameRequired');
    return;
  }
  busy.value = true;
  try {
    const created = await labStore.addScheme({
      userMiniatureId: miniatureId.value,
      kind: kind.value,
      name: name.value,
      description: description.value,
      style: style.value,
      difficulty: difficulty.value,
    });
    await router.replace(`/tabs/lab/${created.id}`);
  } catch (error) {
    formError.value = error instanceof Error ? error.message : t('lab.loadError');
  } finally {
    busy.value = false;
  }
}
</script>
