<template>
  <section class="ml-stack">
    <EmptyState
      v-if="!scheme"
      :show-chip="false"
      :title="t('item.schemeEmptyTitle')"
      :body="t('item.schemeEmptyBody')"
    >
      <ion-button color="primary" :disabled="busy" @click="$emit('create')">
        {{ t('lab.create') }}
      </ion-button>
      <ion-button fill="outline" :disabled="busy" @click="$emit('generate')">
        {{ t('item.generateAi') }}
      </ion-button>
    </EmptyState>

    <template v-else>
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

      <p v-if="scheme.summary" class="ml-note">{{ scheme.summary }}</p>
      <p v-if="legacyScheme" class="ml-note">{{ t('item.scheme') }}: {{ legacyScheme }}</p>
      <p v-if="missing.length" class="ml-note">
        {{ t('lab.missingPaints') }}: {{ missing.join(', ') }}
      </p>

      <section
        v-for="part in recipe?.zones ?? []"
        :key="part.id"
        class="ml-surface ml-accordion"
      >
        <button
          class="ml-accordion-toggle"
          type="button"
          :aria-expanded="openParts[part.id] !== false"
          @click="togglePart(part.id)"
        >
          <span>{{ part.name }}</span>
          <ion-icon :icon="openParts[part.id] === false ? chevronForwardOutline : chevronDownOutline" />
        </button>
        <div v-if="openParts[part.id] !== false" class="ml-accordion-body">
          <p v-if="part.steps.length === 0" class="ml-note">{{ t('lab.emptySteps') }}</p>
          <article v-for="(layer, index) in part.steps" :key="layer.id" class="ml-step-card">
            <span class="ml-step-index">{{ index + 1 }}</span>
            <div>
              <strong>{{ layer.name }}</strong>
              <p v-if="layer.paints.length === 0" class="ml-muted">{{ t('lab.noPaint') }}</p>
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

      <p v-if="recipe && recipe.zones.length === 0" class="ml-note">{{ t('lab.emptyZones') }}</p>

      <div class="ml-actions">
        <ion-button fill="outline" :disabled="busy" @click="$emit('generate')">
          {{ t('item.changeScheme') }}
        </ion-button>
        <button class="ml-ai-button" type="button" @click="$emit('consult')">
          {{ t('item.consultAi') }}
        </button>
      </div>
    </template>
  </section>
</template>

<script setup lang="ts">
import { IonButton, IonIcon } from '@ionic/vue';
import { chevronDownOutline, chevronForwardOutline, ellipsisVerticalOutline } from 'ionicons/icons';
import { computed, reactive } from 'vue';
import { useI18n } from 'vue-i18n';

import EmptyState from '@/components/EmptyState.vue';
import {
  recipePaletteHexes,
  type PaintingRecipe,
  type PaintingScheme,
  type RecipeStepPaint,
} from '@/domain/lab';

const props = defineProps<{
  schemes: PaintingScheme[];
  scheme: PaintingScheme | null;
  previewUrl: string | null;
  recipe: PaintingRecipe | null;
  missing: string[];
  legacyScheme: string;
  busy: boolean;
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

const palette = computed(() => (props.recipe ? recipePaletteHexes(props.recipe) : []));

function togglePart(partId: string): void {
  openParts[partId] = openParts[partId] === false;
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
