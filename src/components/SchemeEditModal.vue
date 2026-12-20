<template>
  <ion-modal class="ml-scheme-edit-modal" :is-open="open" @did-dismiss="$emit('close')">
    <ion-header>
      <ion-toolbar>
        <ion-buttons slot="start">
          <ion-button :aria-label="t('common.close')" @click="$emit('close')">
            <ion-icon slot="icon-only" :icon="closeOutline" />
          </ion-button>
        </ion-buttons>
        <ion-title>{{ title || t('item.editScheme') }}</ion-title>
      </ion-toolbar>
    </ion-header>
    <ion-content>
      <div class="ml-scheme-editor">
        <label class="ml-scheme-editor-label">{{ t('lab.schemeName') }}</label>
        <ion-input
          class="ml-scheme-editor-input"
          :value="schemeName"
          @ion-input="$emit('update:schemeName', String($event.detail.value ?? ''))"
        />
        <label class="ml-scheme-editor-label">{{ t('lab.description') }}</label>
        <ion-textarea
          class="ml-scheme-editor-input"
          :auto-grow="true"
          :value="schemeSummary"
          @ion-input="$emit('update:schemeSummary', String($event.detail.value ?? ''))"
        />

        <h3 class="ml-scheme-section-title">{{ t('item.paintZones') }}</h3>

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
              <span class="ml-zone-swatches">
                <span
                  v-for="hex in zonePaletteHexes(part)"
                  :key="`${part.id}-${hex}`"
                  class="ml-zone-swatch"
                  :style="swatchStyle(hex)"
                />
              </span>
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
                    <span class="ml-muted">{{ t('lab.parts') }}</span>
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

              <div v-if="addingPaintLayerId === layer.id" class="ml-paint-picker">
                <label class="ml-search">
                  <ion-icon :icon="searchOutline" aria-hidden="true" />
                  <input
                    v-model="paintQuery"
                    type="search"
                    :placeholder="t('paints.searchPlaceholder')"
                    :aria-label="t('paints.searchPlaceholder')"
                  >
                </label>
                <p v-if="paintQuery.trim() && paintChoices.length === 0" class="ml-note">
                  {{ t('lab.paintNoResults') }}
                </p>
                <div v-else-if="paintChoices.length" class="ml-paint-picker-list">
                  <button
                    v-for="choice in paintChoices"
                    :key="choice.key"
                    class="ml-paint-picker-option"
                    type="button"
                    :disabled="busy"
                    @click="emitChosenPaint(layer, choice)"
                  >
                    <span
                      class="ml-step-swatch"
                      :class="{ 'is-unknown': !choice.hex }"
                      :style="swatchStyle(choice.hex)"
                    />
                    <span class="ml-paint-picker-copy">
                      <strong>{{ choice.label }}</strong>
                      <span v-if="choice.detail">{{ choice.detail }}</span>
                    </span>
                  </button>
                </div>
              </div>

              <button
                class="ml-inline-action"
                type="button"
                :disabled="busy"
                @click="toggleAddPaint(layer.id)"
              >
                + {{ t('lab.addPaintShort') }}
              </button>
            </article>

            <div v-if="addingLayerZoneId === part.id" class="ml-inline-add">
              <ion-input
                :label="t('lab.stepName')"
                label-placement="stacked"
                :value="layerName"
                @ion-input="layerName = String($event.detail.value ?? '')"
              />
              <button class="ml-btn-secondary" type="button" :disabled="busy" @click="emitAddLayer(part.id)">
                {{ t('lab.addStep') }}
              </button>
            </div>
            <button
              class="ml-inline-action"
              type="button"
              :disabled="busy"
              @click="toggleAddLayer(part.id)"
            >
              + {{ t('lab.addStep') }}
            </button>
          </div>
        </section>

        <div v-if="addingZone" class="ml-inline-add">
          <ion-input
            :label="t('lab.zoneName')"
            label-placement="stacked"
            :value="zoneName"
            @ion-input="$emit('update:zoneName', String($event.detail.value ?? ''))"
          />
          <button class="ml-btn-secondary" type="button" :disabled="busy" @click="emitAddZone">
            {{ t('lab.addZoneShort') }}
          </button>
        </div>
        <button
          v-else
          class="ml-add-dashed"
          type="button"
          :disabled="busy"
          @click="addingZone = true"
        >
          + {{ t('lab.addZoneShort') }}
        </button>

        <p v-if="message" class="ml-note">{{ message }}</p>
      </div>
    </ion-content>
    <ion-footer>
      <div class="ml-scheme-editor-footer">
        <button class="ml-btn-secondary" type="button" :disabled="busy" @click="$emit('close')">
          {{ t('common.cancel') }}
        </button>
        <button class="ml-btn-primary" type="button" :disabled="busy" @click="$emit('saveScheme')">
          {{ t('lab.saveChanges') }}
        </button>
      </div>
    </ion-footer>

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
          <span>{{ t('lab.rename') }}</span>
        </button>
        <button
          class="ml-scheme-menu-item"
          type="button"
          role="menuitem"
          :disabled="!canMoveUp"
          @click="onMenuMove(-1)"
        >
          <ion-icon :icon="arrowUpOutline" />
          <span>{{ t('lab.moveUp') }}</span>
        </button>
        <button
          class="ml-scheme-menu-item"
          type="button"
          role="menuitem"
          :disabled="!canMoveDown"
          @click="onMenuMove(1)"
        >
          <ion-icon :icon="arrowDownOutline" />
          <span>{{ t('lab.moveDown') }}</span>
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
    <ion-alert
      :is-open="renameOpen"
      :header="t('lab.rename')"
      :inputs="renameInputs"
      :buttons="renameButtons"
      @did-dismiss="renameOpen = false"
    />
    <ion-alert
      :is-open="confirmDeleteOpen"
      :header="t('common.delete')"
      :message="confirmDeleteMessage"
      :buttons="confirmDeleteButtons"
      @did-dismiss="confirmDeleteOpen = false"
    />
  </ion-modal>
</template>

<script setup lang="ts">
import {
  IonAlert,
  IonButtons,
  IonContent,
  IonFooter,
  IonHeader,
  IonIcon,
  IonInput,
  IonModal,
  IonTextarea,
  IonTitle,
  IonToolbar,
} from '@ionic/vue';
import {
  arrowDownOutline,
  arrowUpOutline,
  chevronDownOutline,
  chevronUpOutline,
  closeOutline,
  createOutline,
  ellipsisVerticalOutline,
  reorderThreeOutline,
  searchOutline,
  trashOutline,
} from 'ionicons/icons';
import { computed, reactive, ref, watch } from 'vue';
import { useI18n } from 'vue-i18n';

import { zonePaletteHexes, type PaintingRecipe, type RecipeStep } from '@/domain/lab';
import {
  filterCatalogPaints,
  isPaintHex,
  paintBrandLabel,
  paintDisplayName,
  paintHex,
  paintReferenceLabel,
  type CatalogPaint,
  type UserPaint,
} from '@/domain/paint';

interface PaintChoice {
  key: string;
  paintId: string | null;
  label: string;
  detail: string;
  hex: string | null;
}

const props = defineProps<{
  open: boolean;
  busy: boolean;
  title?: string;
  schemeName: string;
  schemeSummary: string;
  zoneName: string;
  recipe: PaintingRecipe | null;
  paints: UserPaint[];
  catalog: CatalogPaint[];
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
}>();

const { t } = useI18n();
const openParts = reactive<Record<string, boolean>>({});
const addingZone = ref(false);
const addingLayerZoneId = ref('');
const addingPaintLayerId = ref('');
const layerName = ref('');
const paintQuery = ref('');
const editorMenuKind = ref<'zone' | 'step' | ''>('');
const activeZoneId = ref('');
const activeLayerId = ref('');
const renameOpen = ref(false);
const renameKind = ref<'zone' | 'step'>('zone');
const renameValue = ref('');
const confirmDeleteOpen = ref(false);
const deleteKind = ref<'zone' | 'step'>('zone');
const dragKind = ref<'zone' | 'step' | ''>('');
const dragId = ref('');

watch(
  () => props.open,
  (open) => {
    if (!open) {
      addingZone.value = false;
      addingLayerZoneId.value = '';
      addingPaintLayerId.value = '';
      paintQuery.value = '';
      closeEditorMenu();
    }
  },
);

watch(
  () => props.recipe?.zones.map((zone) => zone.id).join(',') ?? '',
  () => {
    const zones = props.recipe?.zones ?? [];
    const onlyZone = zones[0];
    if (zones.length === 1 && onlyZone) {
      openParts[onlyZone.id] = true;
    }
  },
);

const editorMenuOpen = computed(() => editorMenuKind.value !== '');

const editorMenuTitle = computed(() => {
  if (editorMenuKind.value === 'zone') {
    return props.recipe?.zones.find((zone) => zone.id === activeZoneId.value)?.name ?? t('item.paintZones');
  }
  return props.recipe?.zones.flatMap((zone) => zone.steps).find((step) => step.id === activeLayerId.value)?.name
    ?? t('lab.addStep');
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

const paintChoices = computed(() => {
  const layer = addingPaintLayer.value;
  if (!layer) {
    return [];
  }
  const usedIds = new Set(layer.paints.map((paint) => paint.paintId).filter((id): id is string => Boolean(id)));
  const usedLabels = new Set(layer.paints.map((paint) => paint.label.trim().toLocaleLowerCase('es')));
  const query = paintQuery.value.trim();
  const choices: PaintChoice[] = [];
  const seen = new Set<string>();

  function pushChoice(choice: PaintChoice): void {
    const labelKey = choice.label.trim().toLocaleLowerCase('es');
    if (!choice.label.trim() || usedLabels.has(labelKey)) {
      return;
    }
    if (choice.paintId && usedIds.has(choice.paintId)) {
      return;
    }
    const seenKey = choice.paintId ?? `label:${labelKey}`;
    if (seen.has(seenKey)) {
      return;
    }
    seen.add(seenKey);
    choices.push(choice);
  }

  if (!query) {
    for (const paint of props.paints) {
      pushChoice({
        key: `inventory-${paint.id}`,
        paintId: paint.paintId,
        label: paintDisplayName(paint),
        detail: paintChoiceDetail(paintBrandLabel(paint), paint.catalogRange, paintReferenceLabel(paint)),
        hex: paintHex(paint),
      });
    }
    return choices;
  }

  for (const paint of filterCatalogPaints(props.catalog, { query, brand: 'all', range: 'all' })) {
      pushChoice({
        key: `catalog-${paint.id}`,
        paintId: paint.id,
        label: paint.name,
        detail: paintChoiceDetail(paint.brandName, paint.rangeName, paint.reference),
        hex: catalogHex(paint),
      });
    if (choices.length >= 30) {
      return choices;
    }
  }

  for (const paint of props.paints) {
    if (paint.paintId) {
      continue;
    }
    const haystack = [paintDisplayName(paint), paintBrandLabel(paint)].join(' ').toLocaleLowerCase('es');
    if (!haystack.includes(query.toLocaleLowerCase('es'))) {
      continue;
    }
    pushChoice({
      key: `inventory-${paint.id}`,
      paintId: null,
      label: paintDisplayName(paint),
      detail: paintChoiceDetail(paintBrandLabel(paint), paint.catalogRange, paintReferenceLabel(paint)),
      hex: paintHex(paint),
    });
  }

  return choices;
});

const renameInputs = computed(() => [
  {
    name: 'name',
    type: 'text' as const,
    value: renameValue.value,
  },
]);

const renameButtons = computed(() => [
  { text: t('common.cancel'), role: 'cancel' },
  {
    text: t('common.save'),
    handler: (value: { name?: string }) => {
      const name = String(value.name ?? '').trim();
      if (!name) {
        return false;
      }
      if (renameKind.value === 'zone') {
        emit('renameZone', activeZoneId.value, name);
      } else {
        emit('renameStep', activeLayerId.value, name);
      }
      return true;
    },
  },
]);

const confirmDeleteMessage = computed(() =>
  deleteKind.value === 'zone' ? t('lab.deleteZoneConfirm') : t('lab.deleteStepConfirm'),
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

function catalogHex(paint: CatalogPaint): string | null {
  const hex = paint.hexApprox?.trim() ?? '';
  return isPaintHex(hex) ? hex : null;
}

function paintChoiceDetail(brand: string, range: string | null, reference: string | null): string {
  return [brand, range, reference].map((part) => part?.trim() ?? '').filter(Boolean).join(' · ');
}

function parseParts(raw: string): number | null {
  const value = Number(raw.trim());
  return Number.isFinite(value) && value > 0 ? value : 1;
}

function emitAddZone(): void {
  emit('addZone');
  addingZone.value = false;
}

function toggleAddLayer(zoneId: string): void {
  addingLayerZoneId.value = addingLayerZoneId.value === zoneId ? '' : zoneId;
  layerName.value = '';
}

function emitAddLayer(zoneId: string): void {
  emit('addStep', zoneId, layerName.value);
  layerName.value = '';
  addingLayerZoneId.value = '';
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
  renameKind.value = kind;
  if (kind === 'zone') {
    renameValue.value = props.recipe?.zones.find((zone) => zone.id === activeZoneId.value)?.name ?? '';
  } else {
    const layer = props.recipe?.zones.flatMap((zone) => zone.steps).find((step) => step.id === activeLayerId.value);
    renameValue.value = layer?.name ?? '';
  }
  renameOpen.value = true;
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
