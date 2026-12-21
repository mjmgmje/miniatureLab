<template>
  <Teleport to="body">
    <div
      v-if="open"
      class="ml-choice-sheet-backdrop"
      @click="$emit('close')"
    >
      <div
        class="ml-choice-sheet"
        role="dialog"
        aria-modal="true"
        :aria-label="title"
        :style="sheetStyle"
        @click.stop
        @pointerdown="onPointerDown"
        @pointermove="onPointerMove"
        @pointerup="onPointerUp"
        @pointercancel="onPointerUp"
      >
        <div class="ml-choice-sheet-handle" aria-hidden="true" />
        <div class="ml-choice-sheet-head">
          <h2>{{ title }}</h2>
          <button
            class="ml-choice-sheet-close"
            type="button"
            :aria-label="t('common.close')"
            @click="onCloseClick"
          >
            <ion-icon :icon="closeOutline" />
          </button>
        </div>

        <button
          v-for="option in options"
          :key="option.id"
          class="ml-choice-sheet-option"
          type="button"
          @click="onSelect(option.id)"
        >
          <span class="ml-choice-sheet-icon" :data-tone="option.tone">
            <ion-icon :icon="option.icon" aria-hidden="true" />
          </span>
          <span class="ml-choice-sheet-copy">
            <strong>{{ option.title }}</strong>
            <span>{{ option.description }}</span>
          </span>
          <ion-icon class="ml-choice-sheet-chevron" :icon="chevronForwardOutline" aria-hidden="true" />
        </button>
      </div>
    </div>
  </Teleport>
</template>

<script setup lang="ts">
import { IonIcon } from '@ionic/vue';
import { chevronForwardOutline, closeOutline } from 'ionicons/icons';
import { computed, onBeforeUnmount, ref, watch } from 'vue';
import { useI18n } from 'vue-i18n';
import { useRoute } from 'vue-router';

export type ChoiceSheetTone = 'teal' | 'purple' | 'sand';

export interface ChoiceSheetOption {
  id: string;
  title: string;
  description: string;
  icon: string;
  tone: ChoiceSheetTone;
}

const props = defineProps<{
  open: boolean;
  title: string;
  options: ChoiceSheetOption[];
}>();

const emit = defineEmits<{
  close: [];
  select: [id: string];
}>();

const { t } = useI18n();
const route = useRoute();
const dragY = ref(0);
const dragging = ref(false);
const suppressClick = ref(false);
let startY = 0;
let startedAt = 0;

const sheetStyle = computed(() => ({
  transform: dragY.value > 0 ? `translateY(${dragY.value}px)` : undefined,
  transition: dragging.value ? 'none' : 'transform 0.18s ease',
}));

watch(
  () => props.open,
  (open) => {
    dragY.value = 0;
    dragging.value = false;
    suppressClick.value = false;
    if (open) {
      window.addEventListener('keydown', onKeydown);
      return;
    }
    window.removeEventListener('keydown', onKeydown);
  },
);

watch(
  () => route.fullPath,
  () => {
    if (props.open) {
      emit('close');
    }
  },
);

onBeforeUnmount(() => {
  window.removeEventListener('keydown', onKeydown);
  window.removeEventListener('pointermove', onPointerMove);
  window.removeEventListener('pointerup', onPointerUp);
  window.removeEventListener('pointercancel', onPointerUp);
});

function onKeydown(event: KeyboardEvent): void {
  if (event.key === 'Escape' && props.open) {
    emit('close');
  }
}

function onPointerDown(event: PointerEvent): void {
  if (event.button !== 0) {
    return;
  }
  dragging.value = true;
  suppressClick.value = false;
  startY = event.clientY;
  startedAt = Date.now();
  window.addEventListener('pointermove', onPointerMove);
  window.addEventListener('pointerup', onPointerUp);
  window.addEventListener('pointercancel', onPointerUp);
}

function onPointerMove(event: PointerEvent): void {
  if (!dragging.value) {
    return;
  }
  dragY.value = Math.max(0, event.clientY - startY);
  if (dragY.value > 8) {
    suppressClick.value = true;
  }
}

function onPointerUp(): void {
  if (!dragging.value) {
    return;
  }
  const delta = dragY.value;
  const elapsed = Date.now() - startedAt;
  dragging.value = false;
  dragY.value = 0;
  window.removeEventListener('pointermove', onPointerMove);
  window.removeEventListener('pointerup', onPointerUp);
  window.removeEventListener('pointercancel', onPointerUp);
  if (delta > 72 || (delta > 28 && elapsed < 280)) {
    emit('close');
  }
}

function onSelect(id: string): void {
  if (suppressClick.value) {
    suppressClick.value = false;
    return;
  }
  emit('select', id);
}

function onCloseClick(): void {
  if (suppressClick.value) {
    suppressClick.value = false;
    return;
  }
  emit('close');
}
</script>
