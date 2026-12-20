<template>
  <ion-modal :is-open="open" @did-dismiss="$emit('close')">
    <ion-header>
      <ion-toolbar>
        <ion-title>{{ t('item.editScheme') }}</ion-title>
        <ion-buttons slot="end">
          <ion-button @click="$emit('close')">{{ t('common.close') }}</ion-button>
        </ion-buttons>
      </ion-toolbar>
    </ion-header>
    <ion-content>
      <div class="ml-filter-sheet">
        <section class="ml-surface ml-form ion-padding">
          <ion-input
            :label="t('lab.name')"
            label-placement="stacked"
            :value="schemeName"
            @ion-input="$emit('update:schemeName', String($event.detail.value ?? ''))"
          />
          <ion-textarea
            :label="t('lab.description')"
            label-placement="stacked"
            :auto-grow="true"
            :value="schemeSummary"
            @ion-input="$emit('update:schemeSummary', String($event.detail.value ?? ''))"
          />
          <ion-button color="primary" :disabled="busy" @click="$emit('saveScheme')">
            {{ t('common.save') }}
          </ion-button>
        </section>

        <section v-if="recipe" class="ml-surface ml-form ion-padding">
          <ion-input
            :label="t('lab.zoneName')"
            label-placement="stacked"
            :value="zoneName"
            @ion-input="$emit('update:zoneName', String($event.detail.value ?? ''))"
          />
          <ion-button fill="outline" :disabled="busy" @click="$emit('addZone')">
            {{ t('lab.addZone') }}
          </ion-button>
          <div v-for="part in recipe.zones" :key="`edit-${part.id}`" class="ml-stack">
            <ion-input
              :label="`${t('lab.stepName')} · ${part.name}`"
              label-placement="stacked"
              :value="layerNames[part.id] || ''"
              @ion-input="layerNames[part.id] = String($event.detail.value ?? '')"
            />
            <ion-button fill="outline" :disabled="busy" @click="emitAddLayer(part.id)">
              {{ t('lab.addStep') }}
            </ion-button>
            <div v-for="layer in part.steps" :key="`paint-${layer.id}`" class="ml-stack">
              <div class="ml-stack">
                <p class="ml-muted">{{ layer.name }}</p>
                <div
                  v-for="paint in layer.paints"
                  :key="`edit-paint-${paint.id}`"
                  class="ml-paint-line"
                >
                  <span
                    class="ml-step-swatch"
                    :class="{ 'is-unknown': !paint.hex }"
                    :style="swatchStyle(paint.hex)"
                  />
                  <span>{{ paintLine(paint, layer.paints.length) }}</span>
                </div>
                <p v-if="layer.paints.length === 0" class="ml-muted">{{ t('lab.noPaint') }}</p>
              </div>
              <ion-select
                v-if="paints.length"
                :label="`${t('lab.addPaint')} · ${layer.name}`"
                label-placement="stacked"
                interface="popover"
                @ion-change="emitInventoryPaint(layer.id, String($event.detail.value ?? ''))"
              >
                <ion-select-option v-for="paint in paints" :key="paint.id" :value="paint.id">
                  {{ paintDisplayName(paint) }}
                </ion-select-option>
              </ion-select>
              <ion-input
                :label="`${t('lab.manualPaint')} · ${layer.name}`"
                label-placement="stacked"
                :value="manualPaints[layer.id] || ''"
                @ion-input="manualPaints[layer.id] = String($event.detail.value ?? '')"
              />
              <ion-input
                :label="t('lab.parts')"
                label-placement="stacked"
                type="number"
                :value="paintParts[layer.id] || ''"
                @ion-input="paintParts[layer.id] = String($event.detail.value ?? '')"
              />
              <ion-button fill="outline" :disabled="busy" @click="emitManualPaint(layer.id)">
                {{ t('lab.addManualPaint') }}
              </ion-button>
            </div>
          </div>
        </section>

        <p v-if="message" class="ml-note">{{ message }}</p>
      </div>
    </ion-content>
  </ion-modal>
</template>

<script setup lang="ts">
import {
  IonButton,
  IonButtons,
  IonContent,
  IonHeader,
  IonInput,
  IonModal,
  IonSelect,
  IonSelectOption,
  IonTextarea,
  IonTitle,
  IonToolbar,
} from '@ionic/vue';
import { reactive } from 'vue';
import { useI18n } from 'vue-i18n';

import type { PaintingRecipe, RecipeStepPaint } from '@/domain/lab';
import { paintDisplayName, type UserPaint } from '@/domain/paint';

defineProps<{
  open: boolean;
  busy: boolean;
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
  addPaint: [stepId: string, userPaintId: string, parts: number | null];
  addManualPaint: [stepId: string, label: string, parts: number | null];
  'update:schemeName': [value: string];
  'update:schemeSummary': [value: string];
  'update:zoneName': [value: string];
}>();

const { t } = useI18n();
const layerNames = reactive<Record<string, string>>({});
const manualPaints = reactive<Record<string, string>>({});
const paintParts = reactive<Record<string, string>>({});

function swatchStyle(hex: string | null): Record<string, string> {
  return hex ? { background: hex } : {};
}

function paintLine(paint: RecipeStepPaint, count: number): string {
  const label = paint.label.trim();
  if (count > 1 && paint.parts != null) {
    return `${paint.parts} ${label}`;
  }
  return label;
}

function parseParts(layerId: string): number | null {
  const raw = paintParts[layerId]?.trim() ?? '';
  if (!raw) {
    return null;
  }
  const value = Number(raw);
  return Number.isFinite(value) && value > 0 ? value : null;
}

function emitAddLayer(partId: string): void {
  emit('addStep', partId, layerNames[partId] ?? '');
  layerNames[partId] = '';
}

function emitInventoryPaint(layerId: string, userPaintId: string): void {
  emit('addPaint', layerId, userPaintId, parseParts(layerId));
  paintParts[layerId] = '';
}

function emitManualPaint(layerId: string): void {
  emit('addManualPaint', layerId, manualPaints[layerId] ?? '', parseParts(layerId));
  manualPaints[layerId] = '';
  paintParts[layerId] = '';
}
</script>
