<template>
  <AppPage
    :title="pageTitle"
    show-back
    back-href="/tabs/paints"
    :back-text="t('paints.backToPaints')"
  >
    <EmptyState
      v-if="!paintsStore.configured"
      :title="t('paints.title')"
      :body="t('paints.supabaseMissing')"
    />
    <p v-else-if="loading" class="ml-note">{{ t('common.loading') }}</p>
    <EmptyState
      v-else-if="!paint"
      :show-chip="false"
      :title="t('paints.missing')"
      :body="t('paints.emptyInventoryBody')"
    />
    <section v-else class="ml-surface ml-form ion-padding">
      <div class="ml-paint-hero">
        <span
          class="ml-paint-swatch ml-paint-swatch-lg"
          :style="{ background: hexValue || 'var(--ml-search)' }"
        />
        <p class="ml-note">
          {{ paint.paintId ? t('paints.catalogBadge') : t('paints.manualBadge') }}
        </p>
      </div>
      <ion-input
        v-if="!paint.paintId"
        :label="t('paints.name')"
        label-placement="stacked"
        :value="name"
        @ion-input="name = String($event.detail.value ?? '')"
      />
      <p v-else class="ml-note">{{ paintDisplayName(paint) }}</p>
      <ion-input
        v-if="!paint.paintId"
        :label="t('paints.brand')"
        label-placement="stacked"
        :value="brand"
        @ion-input="brand = String($event.detail.value ?? '')"
      />
      <p v-else-if="paintBrandLabel(paint)" class="ml-muted">{{ paintBrandLabel(paint) }}</p>
      <ion-input
        v-if="!paint.paintId"
        :label="t('paints.reference')"
        label-placement="stacked"
        :value="reference"
        @ion-input="reference = String($event.detail.value ?? '')"
      />
      <ion-input
        v-if="!paint.paintId"
        :label="t('paints.hex')"
        label-placement="stacked"
        :value="hex"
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
      <p v-if="message" class="ml-note">{{ message }}</p>
      <div class="ml-actions">
        <ion-button color="primary" :disabled="busy" @click="onSave">
          {{ t('common.save') }}
        </ion-button>
        <ion-button color="danger" fill="outline" :disabled="busy" @click="confirmDelete = true">
          {{ t('common.delete') }}
        </ion-button>
      </div>
    </section>

    <ion-alert
      :is-open="confirmDelete"
      :header="t('common.delete')"
      :message="t('paints.deleteConfirm')"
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
  PAINT_STATUSES,
  isPaintStatus,
  paintBrandLabel,
  paintDisplayName,
  paintHex,
  validateManualPaint,
  type PaintStatus,
  type UserPaint,
} from '@/domain/paint';
import { usePaintsStore } from '@/stores/paints';

const { t } = useI18n();
const route = useRoute();
const router = useRouter();
const paintsStore = usePaintsStore();
const statuses = PAINT_STATUSES;

const loading = ref(true);
const busy = ref(false);
const paint = ref<UserPaint | null>(null);
const name = ref('');
const brand = ref('');
const reference = ref('');
const hex = ref('');
const status = ref<PaintStatus>('available');
const notes = ref('');
const message = ref<string | null>(null);
const confirmDelete = ref(false);

const pageTitle = computed(() => (paint.value ? paintDisplayName(paint.value) : t('paints.title')));
const hexValue = computed(() => (paint.value ? paintHex({ ...paint.value, manualHex: hex.value || paint.value.manualHex }) : null));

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
  try {
    paint.value = await paintsStore.loadPaint(String(route.params.id ?? ''));
    if (!paint.value) {
      return;
    }
    name.value = paint.value.manualName ?? paintDisplayName(paint.value);
    brand.value = paint.value.manualBrand ?? '';
    reference.value = paint.value.manualReference ?? '';
    hex.value = paint.value.manualHex ?? '';
    status.value = paint.value.status;
    notes.value = paint.value.notes ?? '';
  } catch (error) {
    message.value = error instanceof Error ? error.message : t('paints.loadError');
  } finally {
    loading.value = false;
  }
}

function onStatus(event: CustomEvent<{ value?: string }>): void {
  const value = event.detail.value ?? '';
  if (isPaintStatus(value)) {
    status.value = value;
  }
}

async function onSave(): Promise<void> {
  if (!paint.value) {
    return;
  }

  if (!paint.value.paintId) {
    const validation = validateManualPaint({ name: name.value, hex: hex.value });
    if (!validation.ok) {
      message.value = validation.errors.includes('name')
        ? t('paints.nameRequired')
        : t('paints.hexInvalid');
      return;
    }
  }

  busy.value = true;
  message.value = null;
  try {
    paint.value = await paintsStore.savePaint(paint.value.id, {
      manualName: paint.value.paintId ? undefined : name.value,
      manualBrand: paint.value.paintId ? undefined : brand.value,
      manualReference: paint.value.paintId ? undefined : reference.value,
      manualHex: paint.value.paintId ? undefined : hex.value,
      status: status.value,
      notes: notes.value,
    });
    message.value = t('paints.saved');
  } catch (error) {
    message.value = error instanceof Error ? error.message : t('paints.loadError');
  } finally {
    busy.value = false;
  }
}

async function onDelete(): Promise<void> {
  if (!paint.value) {
    return;
  }
  await paintsStore.removePaint(paint.value.id);
  await router.replace('/tabs/paints');
}
</script>
