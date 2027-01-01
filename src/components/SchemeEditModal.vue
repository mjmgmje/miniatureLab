<template>
  <AppModal
    modal-class="ml-scheme-edit-modal"
    :open="open"
    :title="title || t('item.editScheme')"
    @close="$emit('close')"
  >
    <template #start>
      <ion-buttons slot="start">
        <ion-button :aria-label="t('common.back')" @click="$emit('close')">
          <ion-icon slot="icon-only" :icon="arrowBackOutline" />
        </ion-button>
      </ion-buttons>
    </template>
    <template #end>
      <ion-buttons slot="end">
        <ion-icon class="ml-scheme-editor-brush" :icon="brushOutline" aria-hidden="true" />
      </ion-buttons>
    </template>
      <div class="ml-scheme-editor">
        <section class="ml-surface ml-scheme-name-card">
          <label class="ml-scheme-name-label">
            <ion-icon :icon="colorPaletteOutline" aria-hidden="true" />
            <span>{{ t('scheme.schemeName') }}</span>
          </label>
          <input
            class="ml-scheme-name-input"
            type="text"
            :value="schemeName"
            @input="$emit('update:schemeName', ($event.target as HTMLInputElement).value)"
          >
        </section>

        <section class="ml-scheme-description">
          <button
            class="ml-scheme-description-toggle"
            type="button"
            :aria-expanded="descriptionOpen"
            @click="descriptionOpen = !descriptionOpen"
          >
            <ion-icon :icon="documentTextOutline" aria-hidden="true" />
            <span>{{ schemeSummary.trim() ? t('scheme.description') : t('scheme.addDescription') }}</span>
            <ion-icon :icon="descriptionOpen ? chevronUpOutline : chevronDownOutline" />
          </button>
          <textarea
            v-if="descriptionOpen"
            class="ml-scheme-description-input"
            rows="3"
            :value="schemeSummary"
            @input="$emit('update:schemeSummary', ($event.target as HTMLTextAreaElement).value)"
          />
        </section>

        <div class="ml-scheme-zones-head">
          <h3 class="ml-scheme-section-title">{{ t('item.paintZones') }}</h3>
          <span class="ml-muted">{{ zoneCountLabel }}</span>
        </div>

        <section
          v-for="part in recipe?.zones ?? []"
          :key="part.id"
          class="ml-surface ml-zone-card"
        >
          <div class="ml-zone-toggle-row">
            <button
              class="ml-zone-toggle"
              type="button"
              :aria-expanded="openParts[part.id] === true"
              @click="togglePart(part.id)"
            >
              <span class="ml-zone-copy">
                <strong>{{ part.name }}</strong>
                <span>{{ t('item.layers', { count: part.steps.length }) }}</span>
              </span>
            </button>
            <button
              class="ml-more-button"
              type="button"
              :aria-label="t('item.more')"
              :disabled="busy"
              @click="openZoneMenu(part.id)"
            >
              <ion-icon :icon="ellipsisVerticalOutline" />
            </button>
            <button
              class="ml-zone-chevron"
              type="button"
              :aria-expanded="openParts[part.id] === true"
              @click="togglePart(part.id)"
            >
              <ion-icon :icon="openParts[part.id] === true ? chevronUpOutline : chevronDownOutline" />
            </button>
          </div>

          <div v-if="openParts[part.id] === true" class="ml-zone-body">
            <article
              v-for="(layer, index) in part.steps"
              :key="layer.id"
              class="ml-edit-layer"
              draggable="true"
              @dragstart="onDragStart('step', layer.id)"
              @dragover.prevent
              @drop="onDropStep(part.id, layer.id)"
            >
              <div class="ml-edit-layer-head">
                <ion-icon class="ml-drag-handle" :icon="reorderThreeOutline" />
                <span class="ml-step-index">{{ index + 1 }}</span>
                <strong>{{ layer.name }}</strong>
                <button
                  class="ml-more-button"
                  type="button"
                  :aria-label="t('item.more')"
                  :disabled="busy"
                  @click="openLayerMenu(layer.id)"
                >
                  <ion-icon :icon="ellipsisVerticalOutline" />
                </button>
              </div>

              <div
                v-for="paint in layer.paints"
                :key="paint.id"
                class="ml-edit-paint"
              >
                <span
                  class="ml-step-swatch"
                  :class="{ 'is-unknown': !paint.hex }"
                  :style="swatchStyle(paint.hex)"
                />
                <div class="ml-edit-paint-copy">
                  <span class="ml-edit-paint-name">{{ paint.label }}</span>
                  <label v-if="layer.paints.length > 1" class="ml-parts-field">
                    <span class="ml-muted">{{ t('scheme.parts') }}</span>
                    <input
                      class="ml-parts-input"
                      type="number"
                      min="1"
                      :value="paint.parts ?? 1"
                      :disabled="busy"
                      @change="onPartsChange(paint.id, $event)"
                    >
                  </label>
                </div>
                <button
                  class="ml-more-button"
                  type="button"
                  :aria-label="t('common.delete')"
                  :disabled="busy"
                  @click="$emit('deletePaint', paint.id)"
                >
                  <ion-icon :icon="closeOutline" />
                </button>
              </div>

              <SchemePaintPicker
                v-if="addingPaintLayerId === layer.id"
                :query="paintQuery"
                :choices="paintChoices"
                :loading="paintSearchLoading"
                :error="paintSearchError"
                :busy="busy"
                @update:query="paintQuery = $event"
                @choose="emitChosenPaint(layer, $event)"
              />

              <button
                class="ml-inline-action"
                type="button"
                :disabled="busy"
                @click="toggleAddPaint(layer.id)"
              >
                + {{ t('scheme.addPaintShort') }}
              </button>
            </article>

            <button
              class="ml-inline-action"
              type="button"
              :disabled="busy"
              @click="openLayerSheet(part.id)"
            >
              + {{ t('scheme.addStep') }}
            </button>
          </div>
        </section>

        <button
          class="ml-add-outline"
          type="button"
          :disabled="busy"
          @click="openZoneSheet"
        >
          + {{ t('scheme.addZoneShort') }}
        </button>

        <p v-if="message && !nameSheetOpen" class="ml-note">{{ message }}</p>
      </div>
    <template #footer>
    <ion-footer>
      <div class="ml-scheme-editor-footer">
        <button class="ml-btn-primary" type="button" :disabled="busy" @click="$emit('saveScheme')">
          {{ t('scheme.saveScheme') }}
        </button>
      </div>
    </ion-footer>
    </template>

    <template #overlay>
    <div
      v-if="editorMenuOpen"
      class="ml-scheme-menu-backdrop"
      @click="closeEditorMenu"
    >
      <div
        class="ml-scheme-menu"
        role="menu"
        :aria-label="editorMenuTitle"
        @click.stop
      >
        <p class="ml-scheme-menu-title">{{ editorMenuTitle }}</p>
        <button
          class="ml-scheme-menu-item"
          type="button"
          role="menuitem"
          @click="onMenuRename"
        >
          <ion-icon :icon="createOutline" />
          <span>{{ t('scheme.rename') }}</span>
        </button>
        <button
          class="ml-scheme-menu-item"
          type="button"
          role="menuitem"
          :disabled="!canMoveUp"
          @click="onMenuMove(-1)"
        >
          <ion-icon :icon="arrowUpOutline" />
          <span>{{ t('scheme.moveUp') }}</span>
        </button>
        <button
          class="ml-scheme-menu-item"
          type="button"
          role="menuitem"
          :disabled="!canMoveDown"
          @click="onMenuMove(1)"
        >
          <ion-icon :icon="arrowDownOutline" />
          <span>{{ t('scheme.moveDown') }}</span>
        </button>
        <button
          class="ml-scheme-menu-item is-danger"
          type="button"
          role="menuitem"
          @click="onMenuDelete"
        >
          <ion-icon :icon="trashOutline" />
          <span>{{ t('common.delete') }}</span>
        </button>
        <button
          class="ml-scheme-menu-cancel"
          type="button"
          @click="closeEditorMenu"
        >
          {{ t('common.cancel') }}
        </button>
      </div>
    </div>

    <NameSheet
      :open="nameSheetOpen"
      :title="nameSheetTitle"
      :label="nameSheetLabel"
      :placeholder="nameSheetPlaceholder"
      :confirm-label="nameSheetConfirm"
      :model-value="nameSheetValue"
      :suggestions="nameSheetSuggestions"
      :busy="busy"
      :error="nameSheetOpen ? message : null"
      @close="closeNameSheet"
      @confirm="confirmNameSheet"
      @update:model-value="nameSheetValue = $event"
    />

    <ion-alert
      :is-open="confirmDeleteOpen"
      :header="t('common.delete')"
      :message="confirmDeleteMessage"
      :buttons="confirmDeleteButtons"
      @did-dismiss="confirmDeleteOpen = false"
    />
    </template>
  </AppModal>
</template>

<script setup lang="ts">
import {
  IonAlert,
  IonButton,
  IonButtons,
  IonFooter,
  IonIcon,
} from '@ionic/vue';
import {
  arrowBackOutline,
  arrowDownOutline,
  arrowUpOutline,
  brushOutline,
  chevronDownOutline,
  chevronUpOutline,
  closeOutline,
  colorPaletteOutline,
  createOutline,
  documentTextOutline,
  ellipsisVerticalOutline,
  reorderThreeOutline,
  trashOutline,
} from 'ionicons/icons';
import { computed, reactive, ref, watch } from 'vue';
import { useI18n } from 'vue-i18n';

import AppModal from '@/components/AppModal.vue';
import NameSheet from '@/components/NameSheet.vue';
import SchemePaintPicker from '@/components/SchemePaintPicker.vue';
import { buildPaintChoices, type PaintChoice } from '@/domain/paintChoices';
import type { PaintingRecipe, RecipeStep } from '@/domain/scheme';
import type { CatalogPaint, UserPaint } from '@/domain/paint';
import { cacheScope, CATALOG_TTL, fetchCached } from '@/services/dataCache';
import { listPaintPage } from '@/services/paintService';

type NameSheetKind = 'zone' | 'step' | 'rename-zone' | 'rename-step' | '';

const props = defineProps<{
  open: boolean;
  busy: boolean;
  title?: string;
  schemeName: string;
  schemeSummary: string;
  zoneName: string;
  recipe: PaintingRecipe | null;
  paints: UserPaint[];
  message: string | null;
}>();

const emit = defineEmits<{
  close: [];
  saveScheme: [];
  addZone: [];
  addStep: [zoneId: string, name: string];
  addPaint: [stepId: string, paint: { paintId: string | null; label: string }, parts: number | null];
  renameZone: [zoneId: string, name: string];
  deleteZone: [zoneId: string];
  reorderZones: [ids: string[]];
  renameStep: [stepId: string, name: string];
  deleteStep: [stepId: string];
  reorderSteps: [zoneId: string, ids: string[]];
  updatePaintParts: [paintId: string, parts: number | null];
  deletePaint: [paintId: string];
  'update:schemeName': [value: string];
  'update:schemeSummary': [value: string];
  'update:zoneName': [value: string];
  clearMessage: [];
}>();

const { t } = useI18n();
const openParts = reactive<Record<string, boolean>>({});
const descriptionOpen = ref(false);
const addingPaintLayerId = ref('');
const paintQuery = ref('');
const paintResults = ref<CatalogPaint[]>([]);
const paintSearchLoading = ref(false);
const paintSearchError = ref<string | null>(null);
watch([paintQuery, addingPaintLayerId, () => props.open, cacheScope], ([query, layerId, open, scope], _, onCleanup) => {
  paintResults.value = [];
  paintSearchError.value = null;
  paintSearchLoading.value = Boolean(query.trim() && layerId && open && scope);
  if (!paintSearchLoading.value) return;
  let active = true;
  const input = { query: query.trim(), brand: 'all', range: 'all' };
  const timer = setTimeout(async () => {
    try {
      const page = await fetchCached('paint-page:' + JSON.stringify(input) + ':0', CATALOG_TTL, () => listPaintPage(input, 0));
      if (active) paintResults.value = page.entries;
    } catch (error) {
      if (active) paintSearchError.value = String(error instanceof Error ? error.message : error);
    } finally { if (active) paintSearchLoading.value = false; }
  }, 250);
  onCleanup(() => { active = false; clearTimeout(timer); });
});
const editorMenuKind = ref<'zone' | 'step' | ''>('');
const activeZoneId = ref('');
const activeLayerId = ref('');
const confirmDeleteOpen = ref(false);
const deleteKind = ref<'zone' | 'step'>('zone');
const dragKind = ref<'zone' | 'step' | ''>('');
const dragId = ref('');
const nameSheetKind = ref<NameSheetKind>('');
const nameSheetValue = ref('');
const pendingLayerZoneId = ref('');
const pendingLayerCount = ref(0);
const pendingRenameName = ref('');

const nameSheetOpen = computed(() => nameSheetKind.value !== '');

const zoneCountLabel = computed(() => {
  const count = props.recipe?.zones.length ?? 0;
  return count === 1 ? t('scheme.zoneCountOne') : t('scheme.zoneCount', { count });
});

const zoneSuggestions = computed(() => [
  t('scheme.zoneSuggestionHorns'),
  t('scheme.zoneSuggestionWeapons'),
  t('scheme.zoneSuggestionBase'),
  t('scheme.zoneSuggestionHair'),
]);

const stepSuggestions = computed(() => [
  t('scheme.stepSuggestionBase'),
  t('scheme.stepSuggestionShade'),
  t('scheme.stepSuggestionLight'),
  t('scheme.stepSuggestionWash'),
]);

const nameSheetTitle = computed(() => {
  if (nameSheetKind.value === 'zone') {
    return t('scheme.newZone');
  }
  if (nameSheetKind.value === 'step') {
    return t('scheme.newStep');
  }
  if (nameSheetKind.value === 'rename-zone') {
    return t('scheme.renameZone');
  }
  return t('scheme.renameStep');
});

const nameSheetLabel = computed(() =>
  nameSheetKind.value === 'step' || nameSheetKind.value === 'rename-step'
    ? t('scheme.stepName')
    : t('scheme.zoneName'),
);

const nameSheetPlaceholder = computed(() =>
  nameSheetKind.value === 'step' || nameSheetKind.value === 'rename-step'
    ? t('scheme.stepPlaceholder')
    : t('scheme.zonePlaceholder'),
);

const nameSheetConfirm = computed(() => {
  if (nameSheetKind.value === 'zone') {
    return t('scheme.createZone');
  }
  if (nameSheetKind.value === 'step') {
    return t('scheme.createStep');
  }
  return t('common.save');
});

const nameSheetSuggestions = computed(() => {
  if (nameSheetKind.value === 'zone') {
    return zoneSuggestions.value;
  }
  if (nameSheetKind.value === 'step') {
    return stepSuggestions.value;
  }
  return [];
});

watch(
  () => props.open,
  (open) => {
    if (!open) {
      addingPaintLayerId.value = '';
      paintQuery.value = '';
      descriptionOpen.value = false;
      closeEditorMenu();
      closeNameSheet();
      return;
    }
    descriptionOpen.value = Boolean(props.schemeSummary.trim());
    const firstZone = props.recipe?.zones[0];
    if (firstZone) {
      openParts[firstZone.id] = true;
    }
  },
);

watch(
  () => props.recipe?.zones.map((zone) => zone.id).join(',') ?? '',
  () => {
    const zones = props.recipe?.zones ?? [];
    const firstZone = zones[0];
    if (props.open && firstZone && openParts[firstZone.id] !== false) {
      openParts[firstZone.id] = true;
    }
  },
);

watch(
  () => props.zoneName,
  (value) => {
    if (nameSheetKind.value === 'zone' && !value && nameSheetValue.value) {
      closeNameSheet();
    }
  },
);

watch(
  () => props.recipe,
  (recipe) => {
    if (nameSheetKind.value === 'step') {
      const zone = recipe?.zones.find((entry) => entry.id === pendingLayerZoneId.value);
      if (zone && zone.steps.length > pendingLayerCount.value) {
        closeNameSheet();
      }
      return;
    }
    if (nameSheetKind.value === 'rename-zone') {
      const zone = recipe?.zones.find((entry) => entry.id === activeZoneId.value);
      if (zone && zone.name === pendingRenameName.value) {
        closeNameSheet();
      }
      return;
    }
    if (nameSheetKind.value === 'rename-step') {
      const layer = recipe?.zones.flatMap((zone) => zone.steps).find((step) => step.id === activeLayerId.value);
      if (layer && layer.name === pendingRenameName.value) {
        closeNameSheet();
      }
    }
  },
);

const editorMenuOpen = computed(() => editorMenuKind.value !== '');

const editorMenuTitle = computed(() => {
  if (editorMenuKind.value === 'zone') {
    return props.recipe?.zones.find((zone) => zone.id === activeZoneId.value)?.name ?? t('item.paintZones');
  }
  return props.recipe?.zones.flatMap((zone) => zone.steps).find((step) => step.id === activeLayerId.value)?.name
    ?? t('scheme.addStep');
});

const activeMenuIndex = computed(() => {
  if (editorMenuKind.value === 'zone') {
    return props.recipe?.zones.findIndex((zone) => zone.id === activeZoneId.value) ?? -1;
  }
  const zone = props.recipe?.zones.find((entry) => entry.steps.some((step) => step.id === activeLayerId.value));
  return zone?.steps.findIndex((step) => step.id === activeLayerId.value) ?? -1;
});

const activeMenuCount = computed(() => {
  if (editorMenuKind.value === 'zone') {
    return props.recipe?.zones.length ?? 0;
  }
  const zone = props.recipe?.zones.find((entry) => entry.steps.some((step) => step.id === activeLayerId.value));
  return zone?.steps.length ?? 0;
});

const canMoveUp = computed(() => activeMenuIndex.value > 0);
const canMoveDown = computed(() => activeMenuIndex.value >= 0 && activeMenuIndex.value < activeMenuCount.value - 1);

const addingPaintLayer = computed(() =>
  props.recipe?.zones.flatMap((zone) => zone.steps).find((step) => step.id === addingPaintLayerId.value) ?? null,
);

const paintChoices = computed(() =>
  buildPaintChoices({
    layer: addingPaintLayer.value,
    paints: props.paints,
    catalog: paintResults.value,
    query: paintQuery.value,
  }),
);

const confirmDeleteMessage = computed(() =>
  deleteKind.value === 'zone' ? t('scheme.deleteZoneConfirm') : t('scheme.deleteStepConfirm'),
);

const confirmDeleteButtons = computed(() => [
  { text: t('common.cancel'), role: 'cancel' },
  {
    text: t('common.delete'),
    role: 'destructive',
    handler: () => {
      if (deleteKind.value === 'zone') {
        emit('deleteZone', activeZoneId.value);
      } else {
        emit('deleteStep', activeLayerId.value);
      }
    },
  },
]);

function togglePart(partId: string): void {
  openParts[partId] = openParts[partId] !== true;
}

function swatchStyle(hex: string | null): Record<string, string> {
  return hex ? { background: hex } : {};
}

function parseParts(raw: string): number | null {
  const value = Number(raw.trim());
  return Number.isFinite(value) && value > 0 ? value : 1;
}

function openZoneSheet(): void {
  emit('clearMessage');
  nameSheetKind.value = 'zone';
  nameSheetValue.value = '';
  emit('update:zoneName', '');
}

function openLayerSheet(zoneId: string): void {
  emit('clearMessage');
  pendingLayerZoneId.value = zoneId;
  pendingLayerCount.value = props.recipe?.zones.find((zone) => zone.id === zoneId)?.steps.length ?? 0;
  nameSheetKind.value = 'step';
  nameSheetValue.value = '';
}

function closeNameSheet(): void {
  nameSheetKind.value = '';
  nameSheetValue.value = '';
  pendingLayerZoneId.value = '';
  pendingLayerCount.value = 0;
  pendingRenameName.value = '';
}

function confirmNameSheet(): void {
  const name = nameSheetValue.value.trim();
  if (nameSheetKind.value === 'zone') {
    emit('update:zoneName', name);
    emit('addZone');
    return;
  }
  if (nameSheetKind.value === 'step') {
    emit('addStep', pendingLayerZoneId.value, name);
    return;
  }
  if (!name) {
    return;
  }
  if (nameSheetKind.value === 'rename-zone') {
    const current = props.recipe?.zones.find((zone) => zone.id === activeZoneId.value)?.name;
    if (current === name) {
      closeNameSheet();
      return;
    }
    pendingRenameName.value = name;
    emit('renameZone', activeZoneId.value, name);
    return;
  }
  if (nameSheetKind.value === 'rename-step') {
    const current = props.recipe?.zones.flatMap((zone) => zone.steps).find((step) => step.id === activeLayerId.value)?.name;
    if (current === name) {
      closeNameSheet();
      return;
    }
    pendingRenameName.value = name;
    emit('renameStep', activeLayerId.value, name);
  }
}

function toggleAddPaint(layerId: string): void {
  addingPaintLayerId.value = addingPaintLayerId.value === layerId ? '' : layerId;
  paintQuery.value = '';
}

function emitChosenPaint(layer: RecipeStep, choice: PaintChoice): void {
  emit('addPaint', layer.id, { paintId: choice.paintId, label: choice.label }, layer.paints.length > 0 ? 1 : null);
  addingPaintLayerId.value = '';
  paintQuery.value = '';
}

function onPartsChange(paintId: string, event: Event): void {
  const input = event.target as HTMLInputElement;
  emit('updatePaintParts', paintId, parseParts(input.value));
}

function openZoneMenu(zoneId: string): void {
  activeZoneId.value = zoneId;
  editorMenuKind.value = 'zone';
}

function openLayerMenu(layerId: string): void {
  activeLayerId.value = layerId;
  editorMenuKind.value = 'step';
}

function closeEditorMenu(): void {
  editorMenuKind.value = '';
}

function onMenuRename(): void {
  const kind = editorMenuKind.value;
  closeEditorMenu();
  if (kind === 'zone' || kind === 'step') {
    startRename(kind);
  }
}

function onMenuDelete(): void {
  const kind = editorMenuKind.value;
  closeEditorMenu();
  if (kind === 'zone' || kind === 'step') {
    startDelete(kind);
  }
}

function onMenuMove(delta: number): void {
  if (editorMenuKind.value === 'zone') {
    moveZone(delta);
  } else if (editorMenuKind.value === 'step') {
    moveStep(delta);
  }
  closeEditorMenu();
}

function startRename(kind: 'zone' | 'step'): void {
  emit('clearMessage');
  if (kind === 'zone') {
    nameSheetValue.value = props.recipe?.zones.find((zone) => zone.id === activeZoneId.value)?.name ?? '';
    nameSheetKind.value = 'rename-zone';
    return;
  }
  const layer = props.recipe?.zones.flatMap((zone) => zone.steps).find((step) => step.id === activeLayerId.value);
  nameSheetValue.value = layer?.name ?? '';
  nameSheetKind.value = 'rename-step';
}

function startDelete(kind: 'zone' | 'step'): void {
  deleteKind.value = kind;
  confirmDeleteOpen.value = true;
}

function moveItem(ids: string[], id: string, delta: number): string[] | null {
  const index = ids.indexOf(id);
  const next = index + delta;
  if (index < 0 || next < 0 || next >= ids.length) {
    return null;
  }
  const copy = [...ids];
  const [removed] = copy.splice(index, 1);
  if (!removed) {
    return null;
  }
  copy.splice(next, 0, removed);
  return copy;
}

function moveZone(delta: number): void {
  const ids = props.recipe?.zones.map((zone) => zone.id) ?? [];
  const next = moveItem(ids, activeZoneId.value, delta);
  if (next) {
    emit('reorderZones', next);
  }
}

function moveStep(delta: number): void {
  const zone = props.recipe?.zones.find((entry) => entry.steps.some((step) => step.id === activeLayerId.value));
  if (!zone) {
    return;
  }
  const next = moveItem(zone.steps.map((step) => step.id), activeLayerId.value, delta);
  if (next) {
    emit('reorderSteps', zone.id, next);
  }
}

function onDragStart(kind: 'zone' | 'step', id: string): void {
  dragKind.value = kind;
  dragId.value = id;
}

function onDropStep(zoneId: string, targetId: string): void {
  if (dragKind.value !== 'step' || !dragId.value || dragId.value === targetId) {
    return;
  }
  const zone = props.recipe?.zones.find((entry) => entry.id === zoneId);
  if (!zone) {
    return;
  }
  const ids = zone.steps.map((step) => step.id);
  const from = ids.indexOf(dragId.value);
  const to = ids.indexOf(targetId);
  if (from < 0 || to < 0) {
    return;
  }
  const next = [...ids];
  const [removed] = next.splice(from, 1);
  if (!removed) {
    return;
  }
  next.splice(to, 0, removed);
  emit('reorderSteps', zoneId, next);
  dragKind.value = '';
  dragId.value = '';
}
</script>
