<template>
  <AppPage
    :title="t('paints.editTitle')"
    show-back
    back-href="/tabs/paints"
    :back-text="t('paints.backToPaints')"
  >
    <EmptyState
      v-if="!paintsStore.configured"
      :title="t('paints.title')"
      :body="t('paints.supabaseMissing')"
    />
    <LoadFade v-else :pending="loading && !paint">
      <template #pending>
        <LoadingSkeleton variant="paint" />
      </template>
    <EmptyState
      v-if="!paint"
      :show-chip="false"
      :title="t('paints.missing')"
      :body="t('paints.emptyInventoryBody')"
    />
    <section v-else class="ml-paint-edit">
      <div class="ml-surface ml-paint-identity">
        <span
          class="ml-paint-swatch ml-paint-swatch-lg"
          :style="{ background: hexValue || 'var(--ml-search)' }"
        />
        <div>
          <h2>{{ paintDisplayName(paint) }}</h2>
          <p v-if="identityMeta" class="ml-muted">{{ identityMeta }}</p>
          <span class="ml-chip">
            {{ paint.paintId ? t('paints.fromCatalog') : t('paints.manualBadge') }}
          </span>
        </div>
      </div>

      <template v-if="!paint.paintId">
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
      </template>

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

      <p v-if="message" class="ml-note">{{ message }}</p>

      <button
        class="ml-paint-save"
        type="button"
        :disabled="busy"
        @click="onSave"
      >
        {{ t('paints.saveChanges') }}
      </button>
      <button
        class="ml-paint-delete"
        type="button"
        :disabled="busy"
        @click="confirmDelete = true"
      >
        <ion-icon :icon="trashOutline" aria-hidden="true" />
        {{ t('paints.deletePaint') }}
      </button>
    </section>
    </LoadFade>

    <ion-action-sheet
      :is-open="statusOpen"
      :header="t('paints.status')"
      :buttons="statusButtons"
      @did-dismiss="statusOpen = false"
    />
    <ion-alert
      :is-open="confirmDelete"
      :header="t('paints.deletePaint')"
      :message="t('paints.deleteConfirm')"
      :buttons="deleteButtons"
      @did-dismiss="confirmDelete = false"
    />
  </AppPage>
</template>

<script setup lang="ts">
import {
  IonActionSheet,
  IonAlert,
  IonIcon,
  onIonViewWillEnter,
} from '@ionic/vue';
import { chevronDownOutline, trashOutline } from 'ionicons/icons';
import { computed, ref } from 'vue';
import { useI18n } from 'vue-i18n';
import { useRoute, useRouter } from 'vue-router';

import AppPage from '@/components/AppPage.vue';
import EmptyState from '@/components/EmptyState.vue';
import LoadFade from '@/components/LoadFade.vue';
import LoadingSkeleton from '@/components/LoadingSkeleton.vue';
import {
  PAINT_STATUSES,
  paintBrandLabel,
  paintDisplayName,
  paintHex,
  paintReferenceLabel,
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
const statusOpen = ref(false);

const hexValue = computed(() => (paint.value ? paintHex({ ...paint.value, manualHex: hex.value || paint.value.manualHex }) : null));
const identityMeta = computed(() => {
  if (!paint.value) {
    return '';
  }
  if (paint.value.paintId) {
    return [paintBrandLabel(paint.value), paint.value.catalogRange, paintReferenceLabel(paint.value)]
      .filter(Boolean)
      .join(' · ');
  }
  return paintBrandLabel(paint.value);
});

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
  const id = String(route.params.id ?? '');
  if (paint.value?.id !== id) {
    loading.value = true;
    paint.value = null;
  }
  message.value = null;
  try {
    paint.value = await paintsStore.loadPaint(id);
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
