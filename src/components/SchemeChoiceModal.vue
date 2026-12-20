<template>
  <ion-modal :is-open="open" @did-dismiss="$emit('close')">
    <ion-header>
      <ion-toolbar>
        <ion-title>{{ t('item.generateAi') }}</ion-title>
        <ion-buttons slot="end">
          <button class="ml-modal-close" type="button" @click="$emit('close')">
            {{ t('common.close') }}
          </button>
        </ion-buttons>
      </ion-toolbar>
    </ion-header>
    <ion-content>
      <div class="ml-choice-modal">
        <div v-if="loading" class="ml-choice-loading">
          <img
            v-if="imageUrl"
            class="ml-choice-loading-image"
            :src="imageUrl"
            :alt="t('item.generatingAi')"
          >
          <div v-else class="ml-choice-loading-image ml-detail-hero-empty">{{ t('item.noImage') }}</div>
          <ion-spinner name="crescent" />
          <p class="ml-note">{{ t('item.generatingAi') }}</p>
        </div>

        <p v-if="error" class="ml-note">{{ error }}</p>

        <template v-if="!loading && current">
          <div
            class="ml-choice-stage"
            @touchstart="onTouchStart"
            @touchend="onTouchEnd"
            @pointerdown="onPointerDown"
            @pointerup="onPointerUp"
          >
            <div class="ml-choice-track">
              <img
                v-if="current.previewUrl"
                class="ml-choice-preview"
                :src="current.previewUrl"
                :alt="current.name"
              >
              <p class="ml-muted">{{ t(`schemeKind.${current.kind}`) }}</p>
              <h2>{{ current.name }}</h2>
              <p v-if="current.summary" class="ml-note">{{ current.summary }}</p>
              <section
                v-for="part in current.parts"
                :key="part.name"
                class="ml-surface ion-padding"
              >
                <h3>{{ part.name }}</h3>
                <article v-for="(layer, layerIndex) in part.layers" :key="`${part.name}-${layer.name}`" class="ml-step-card">
                  <span class="ml-step-index">{{ layerIndex + 1 }}</span>
                  <div>
                    <strong>{{ layer.name }}</strong>
                    <div
                      v-for="paint in layer.paints"
                      :key="`${layer.name}-${paint.label}`"
                      class="ml-paint-line"
                    >
                      <span
                        class="ml-step-swatch"
                        :class="{ 'is-unknown': !paintColor(paint) }"
                        :style="paintColor(paint) ? { background: paintColor(paint) as string } : {}"
                      />
                      <span>{{ paint.parts != null && layer.paints.length > 1 ? `${paint.parts} ${paint.label}` : paint.label }}</span>
                    </div>
                  </div>
                </article>
              </section>
            </div>
          </div>

          <div class="ml-choice-dots" aria-hidden="true">
            <span
              v-for="(option, optionIndex) in options"
              :key="option.kind"
              class="ml-choice-dot"
              :class="{ 'is-active': optionIndex === index }"
            />
          </div>

          <button class="ml-btn-primary" type="button" :disabled="busy" @click="$emit('select', current)">
            {{ t('item.selectScheme') }}
          </button>
        </template>
      </div>
      <button
        v-if="!loading && current"
        slot="fixed"
        class="ml-choice-arrow is-left"
        type="button"
        :disabled="index === 0"
        :aria-label="t('item.previousScheme')"
        @click="go(-1)"
      >
        <ion-icon :icon="chevronBackOutline" />
      </button>
      <button
        v-if="!loading && current"
        slot="fixed"
        class="ml-choice-arrow is-right"
        type="button"
        :disabled="index === options.length - 1"
        :aria-label="t('item.nextScheme')"
        @click="go(1)"
      >
        <ion-icon :icon="chevronForwardOutline" />
      </button>
    </ion-content>
  </ion-modal>
</template>

<script setup lang="ts">
import {
  IonButtons,
  IonContent,
  IonHeader,
  IonIcon,
  IonModal,
  IonSpinner,
  IonTitle,
  IonToolbar,
} from '@ionic/vue';
import { chevronBackOutline, chevronForwardOutline } from 'ionicons/icons';
import { computed, ref, watch } from 'vue';
import { useI18n } from 'vue-i18n';

import type { GeneratedPaint, GeneratedSchemeOption } from '@/domain/aiScheme';
import { normalizePaintHex, resolvePaintHex, type PaintColorSource } from '@/domain/scheme';

const props = defineProps<{
  open: boolean;
  loading: boolean;
  busy: boolean;
  error: string | null;
  imageUrl: string | null;
  options: GeneratedSchemeOption[];
  colorSources: PaintColorSource[];
}>();

defineEmits<{
  close: [];
  select: [option: GeneratedSchemeOption];
}>();

const { t } = useI18n();
const index = ref(0);
const gestureStartX = ref<number | null>(null);

const current = computed(() => props.options[index.value] ?? null);

watch(
  () => props.options,
  () => {
    index.value = 0;
  },
);

function paintColor(paint: GeneratedPaint): string | null {
  return normalizePaintHex(paint.hex) ?? resolvePaintHex(
    { paintId: null, label: paint.label, hex: paint.hex ?? null },
    props.colorSources,
  );
}

function go(delta: number): void {
  const next = index.value + delta;
  if (next < 0 || next >= props.options.length) {
    return;
  }
  index.value = next;
}

function finishGesture(endX: number | undefined): void {
  const start = gestureStartX.value;
  gestureStartX.value = null;
  if (start == null || endX == null) {
    return;
  }
  const delta = endX - start;
  if (delta <= -40) {
    go(1);
  } else if (delta >= 40) {
    go(-1);
  }
}

function onTouchStart(event: TouchEvent): void {
  gestureStartX.value = event.changedTouches[0]?.clientX ?? null;
}

function onTouchEnd(event: TouchEvent): void {
  finishGesture(event.changedTouches[0]?.clientX);
}

function onPointerDown(event: PointerEvent): void {
  if (event.pointerType === 'touch') {
    return;
  }
  gestureStartX.value = event.clientX;
}

function onPointerUp(event: PointerEvent): void {
  if (event.pointerType === 'touch') {
    return;
  }
  finishGesture(event.clientX);
}
</script>
