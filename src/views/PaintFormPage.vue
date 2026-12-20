<template>
  <AppPage
    :title="t('paints.addManual')"
    show-back
    back-href="/tabs/paints"
    :back-text="t('paints.backToPaints')"
  >
    <EmptyState
      v-if="!paintsStore.configured"
      :title="t('paints.addManual')"
      :body="t('paints.supabaseMissing')"
    />
    <form v-else class="ml-surface ml-form ion-padding" @submit.prevent="onSubmit">
      <p class="ml-note">{{ t('paints.manualIntro') }}</p>
      <ion-input
        :label="t('paints.name')"
        label-placement="stacked"
        :value="name"
        @ion-input="name = String($event.detail.value ?? '')"
      />
      <ion-input
        :label="t('paints.brand')"
        label-placement="stacked"
        :value="brand"
        @ion-input="brand = String($event.detail.value ?? '')"
      />
      <ion-input
        :label="t('paints.reference')"
        label-placement="stacked"
        :value="reference"
        @ion-input="reference = String($event.detail.value ?? '')"
      />
      <ion-input
        :label="t('paints.hex')"
        label-placement="stacked"
        :value="hex"
        placeholder="#RRGGBB"
        @ion-input="hex = String($event.detail.value ?? '')"
      />
      <ion-select
        :label="t('paints.status')"
        label-placement="stacked"
        :value="status"
        interface="popover"
        @ion-change="onStatus"
      >
        <ion-select-option v-for="entry in statuses" :key="entry" :value="entry">
          {{ t(`paintStatus.${entry}`) }}
        </ion-select-option>
      </ion-select>
      <ion-textarea
        :label="t('paints.notes')"
        label-placement="stacked"
        :value="notes"
        @ion-input="notes = String($event.detail.value ?? '')"
      />
      <p v-if="formError" class="ml-note">{{ formError }}</p>
      <ion-button type="submit" color="primary" :disabled="busy">
        {{ t('paints.save') }}
      </ion-button>
    </form>
  </AppPage>
</template>

<script setup lang="ts">
import { IonButton, IonInput, IonSelect, IonSelectOption, IonTextarea } from '@ionic/vue';
import { ref } from 'vue';
import { useI18n } from 'vue-i18n';
import { useRouter } from 'vue-router';

import AppPage from '@/components/AppPage.vue';
import EmptyState from '@/components/EmptyState.vue';
import { PAINT_STATUSES, isPaintStatus, validateManualPaint, type PaintStatus } from '@/domain/paint';
import { usePaintsStore } from '@/stores/paints';

const { t } = useI18n();
const router = useRouter();
const paintsStore = usePaintsStore();
const statuses = PAINT_STATUSES;

const name = ref('');
const brand = ref('');
const reference = ref('');
const hex = ref('');
const status = ref<PaintStatus>('available');
const notes = ref('');
const formError = ref<string | null>(null);
const busy = ref(false);

function onStatus(event: CustomEvent<{ value?: string }>): void {
  const value = event.detail.value ?? '';
  if (isPaintStatus(value)) {
    status.value = value;
  }
}

async function onSubmit(): Promise<void> {
  formError.value = null;
  const validation = validateManualPaint({ name: name.value, hex: hex.value });
  if (!validation.ok) {
    formError.value = validation.errors.includes('name')
      ? t('paints.nameRequired')
      : t('paints.hexInvalid');
    return;
  }

  busy.value = true;
  try {
    const created = await paintsStore.addManual({
      name: name.value,
      brand: brand.value,
      reference: reference.value,
      hex: hex.value,
      status: status.value,
      notes: notes.value,
    });
    await router.replace(`/tabs/paints/${created.id}`);
  } catch (error) {
    formError.value = error instanceof Error ? error.message : t('paints.loadError');
  } finally {
    busy.value = false;
  }
}
</script>
