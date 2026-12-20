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
    <form v-else class="ml-paint-edit" @submit.prevent="onSubmit">
      <p class="ml-note">{{ t('paints.manualIntro') }}</p>
      <label class="ml-paint-field">
        <span>{{ t('paints.name') }}</span>
        <input v-model="name" type="text">
      </label>
      <label class="ml-paint-field">
        <span>{{ t('paints.brand') }}</span>
        <input v-model="brand" type="text">
      </label>
      <label class="ml-paint-field">
        <span>{{ t('paints.reference') }}</span>
        <input v-model="reference" type="text">
      </label>
      <label class="ml-paint-field">
        <span>{{ t('paints.hex') }}</span>
        <input v-model="hex" type="text" placeholder="#RRGGBB">
      </label>
      <div class="ml-paint-field">
        <span>{{ t('paints.status') }}</span>
        <button
          class="ml-paint-status-field"
          type="button"
          @click="statusOpen = true"
        >
          <span class="ml-status-dot" :data-status="status" />
          <span>{{ t(`paintStatusLabel.${status}`) }}</span>
          <ion-icon :icon="chevronDownOutline" aria-hidden="true" />
        </button>
      </div>
      <label class="ml-paint-field">
        <span>{{ t('paints.notes') }}</span>
        <textarea
          v-model="notes"
          rows="4"
          :placeholder="t('paints.notesPlaceholder')"
        />
      </label>
      <p v-if="formError" class="ml-note">{{ formError }}</p>
      <button class="ml-paint-save" type="submit" :disabled="busy">
        {{ t('paints.save') }}
      </button>
    </form>

    <ion-action-sheet
      :is-open="statusOpen"
      :header="t('paints.status')"
      :buttons="statusButtons"
      @did-dismiss="statusOpen = false"
    />
  </AppPage>
</template>

<script setup lang="ts">
import { IonActionSheet, IonIcon } from '@ionic/vue';
import { chevronDownOutline } from 'ionicons/icons';
import { computed, ref } from 'vue';
import { useI18n } from 'vue-i18n';
import { useRouter } from 'vue-router';

import AppPage from '@/components/AppPage.vue';
import EmptyState from '@/components/EmptyState.vue';
import { PAINT_STATUSES, validateManualPaint, type PaintStatus } from '@/domain/paint';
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
const statusOpen = ref(false);

const statusButtons = computed(() => [
  ...statuses.map((entry) => ({
    text: t(`paintStatusLabel.${entry}`),
    handler: () => {
      status.value = entry;
    },
  })),
  {
    text: t('common.cancel'),
    role: 'cancel' as const,
  },
]);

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
