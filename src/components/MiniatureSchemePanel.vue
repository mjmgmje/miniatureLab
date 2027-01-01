<template>
  <section class="ml-stack">
    <p v-if="error" class="ml-note">{{ error }}</p>
    <p v-if="schemesLoading && !scheme" class="ml-note">{{ t('common.loading') }}</p>
    <EmptyState
      v-else-if="!scheme && !error"
      :show-chip="false"
      :title="t('item.schemeEmptyTitle')"
      :body="t('item.schemeEmptyBody')"
    >
      <div class="ml-scheme-empty-actions">
        <button
          class="ml-scheme-cta-primary"
          type="button"
          :disabled="busy"
          @click="$emit('generate')"
        >
          <ion-icon :icon="sparklesOutline" />
          {{ t('item.generateAi') }}
        </button>
        <button
          class="ml-scheme-cta-secondary"
          type="button"
          :disabled="busy"
          @click="$emit('create')"
        >
          <ion-icon :icon="addOutline" />
          {{ t('scheme.create') }}
        </button>
      </div>
    </EmptyState>

    <template v-else-if="scheme">
      <div v-if="schemes.length > 1" class="ml-stack">
        <div class="ml-scheme-kinds">
          <button
            v-for="entry in schemes"
            :key="entry.id"
            class="ml-chip-button"
            :class="{ 'is-active': entry.id === scheme.id }"
            type="button"
            @click="$emit('select', entry.id)"
          >
            {{ t(`schemeKind.${entry.kind}`) }}
          </button>
        </div>
      </div>

      <img
        v-if="previewUrl"
        class="ml-scheme-preview"
        :src="previewUrl"
        :alt="scheme.name"
      >

      <div class="ml-scheme-head">
        <div>
          <h2>{{ scheme.name }}</h2>
          <div v-if="palette.length" class="ml-palette">
            <span
              v-for="hex in palette"
              :key="hex"
              class="ml-palette-swatch"
              :style="swatchStyle(hex)"
            />
          </div>
        </div>
        <div class="ml-scheme-actions">
          <button
            class="ml-more-button"
            type="button"
            :aria-label="t('item.more')"
            :disabled="busy"
            @click="$emit('more')"
          >
            <ion-icon :icon="ellipsisVerticalOutline" />
          </button>
        </div>
      </div>

      <section v-if="descriptionText" class="ml-surface ml-scheme-fold">
        <button
          class="ml-scheme-fold-toggle"
          type="button"
          :aria-expanded="descriptionOpen"
          @click="descriptionOpen = !descriptionOpen"
        >
          <span>{{ descriptionOpen ? t('item.hideDescription') : t('item.viewDescription') }}</span>
          <ion-icon :icon="descriptionOpen ? chevronUpOutline : chevronDownOutline" />
        </button>
        <p v-if="descriptionOpen" class="ml-scheme-fold-body">{{ descriptionText }}</p>
      </section>

      <section v-if="missing.length" class="ml-pending-banner">
        <button
          class="ml-pending-toggle"
          type="button"
          :aria-expanded="missingOpen"
          @click="missingOpen = !missingOpen"
        >
          <span class="ml-pending-icon">
            <ion-icon :icon="waterOutline" />
          </span>
          <span class="ml-pending-copy">
            <strong>{{ pendingLabel }}</strong>
            <span>{{ t('item.checkList') }}</span>
          </span>
          <ion-icon :icon="missingOpen ? chevronDownOutline : chevronForwardOutline" />
        </button>
        <ul v-if="missingOpen" class="ml-pending-list">
          <li v-for="paint in missing" :key="paint.label" class="ml-paint-line">
            <span
              class="ml-step-swatch"
              :class="{ 'is-unknown': !paint.hex }"
              :style="swatchStyle(paint.hex)"
            />
            <span>{{ paint.label }}</span>
          </li>
        </ul>
      </section>

      <p v-if="recipeLoading" class="ml-note">{{ t('common.loading') }}</p>
      <h3 v-if="!recipeLoading" class="ml-scheme-section-title">{{ t('item.paintZones') }}</h3>

      <section
        v-for="part in recipe?.zones ?? []"
        :key="part.id"
        class="ml-surface ml-zone-card"
      >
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
          <ion-icon :icon="openParts[part.id] === true ? chevronUpOutline : chevronForwardOutline" />
        </button>
        <div v-if="openParts[part.id] === true" class="ml-zone-body">
          <p v-if="part.steps.length === 0" class="ml-note">{{ t('scheme.emptySteps') }}</p>
          <article v-for="(layer, index) in part.steps" :key="layer.id" class="ml-step-card">
            <span class="ml-step-index">{{ index + 1 }}</span>
            <div>
              <strong>{{ layer.name }}</strong>
              <p v-if="layer.paints.length === 0" class="ml-muted">{{ t('scheme.noPaint') }}</p>
              <div
                v-for="paint in layer.paints"
                :key="paint.id"
                class="ml-paint-line"
              >
                <span
                  class="ml-step-swatch"
                  :class="{ 'is-unknown': !paint.hex }"
                  :style="swatchStyle(paint.hex)"
                  :title="paint.hex || t('item.unknownColor')"
                />
                <span>{{ paintLine(paint, layer.paints.length) }}</span>
              </div>
            </div>
          </article>
        </div>
      </section>

      <p v-if="recipe && recipe.zones.length === 0" class="ml-note">{{ t('scheme.emptyZones') }}</p>

      <div class="ml-scheme-cta">
        <button class="ml-scheme-cta-primary" type="button" @click="$emit('consult')">
          <ion-icon :icon="sparklesOutline" />
          {{ t('item.consultAiShort') }}
        </button>
        <button
          class="ml-scheme-cta-secondary"
          type="button"
          :disabled="busy"
          @click="$emit('generate')"
        >
          <ion-icon :icon="colorPaletteOutline" />
          {{ t('item.changeScheme') }}
        </button>
      </div>
    </template>
  </section>
</template>

<script setup lang="ts">
import { IonIcon } from '@ionic/vue';
import {
  addOutline,
  chevronDownOutline,
  chevronForwardOutline,
  chevronUpOutline,
  colorPaletteOutline,
  ellipsisVerticalOutline,
  sparklesOutline,
  waterOutline,
} from 'ionicons/icons';
import { computed, reactive, ref } from 'vue';
import { useI18n } from 'vue-i18n';

import EmptyState from '@/components/EmptyState.vue';
import {
  recipePaletteHexes,
  zonePaletteHexes,
  type MissingPaint,
  type PaintingRecipe,
  type PaintingScheme,
  type RecipeStepPaint,
} from '@/domain/scheme';

const props = defineProps<{
  schemes: PaintingScheme[];
  scheme: PaintingScheme | null;
  previewUrl: string | null;
  recipe: PaintingRecipe | null;
  missing: MissingPaint[];
  legacyScheme: string;
  busy: boolean;
  schemesLoading?: boolean;
  recipeLoading?: boolean;
  error?: string | null;
}>();

defineEmits<{
  create: [];
  generate: [];
  select: [id: string];
  more: [];
  consult: [];
}>();

const { t } = useI18n();
const openParts = reactive<Record<string, boolean>>({});
const descriptionOpen = ref(false);
const missingOpen = ref(false);

const palette = computed(() => (props.recipe ? recipePaletteHexes(props.recipe) : []));
const descriptionText = computed(() => {
  const summary = props.scheme?.summary?.trim() ?? '';
  if (summary) {
    return summary;
  }
  return props.legacyScheme.trim();
});
const pendingLabel = computed(() =>
  props.missing.length === 1
    ? t('item.pendingPaintOne')
    : t('item.pendingPaints', { count: props.missing.length }),
);

function togglePart(partId: string): void {
  openParts[partId] = openParts[partId] !== true;
}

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
</script>
