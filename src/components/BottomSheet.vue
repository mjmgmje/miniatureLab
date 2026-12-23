<template>
  <Teleport to="body">
    <div
      v-if="open"
      class="ml-bottom-sheet-backdrop"
      :class="`is-${kind}`"
      @click="$emit('close')"
    >
      <div
        class="ml-bottom-sheet"
        :class="`is-${kind}`"
        role="dialog"
        aria-modal="true"
        :aria-label="title"
        :style="sheetStyle"
        @click.stop
        @pointerdown="onPointerDown"
      >
        <div class="ml-bottom-sheet-handle" aria-hidden="true" />
        <div class="ml-bottom-sheet-head">
          <h2>{{ title }}</h2>
          <button
            class="ml-bottom-sheet-close"
            type="button"
            :aria-label="t('common.close')"
            @click="onCloseClick"
          >
            <ion-icon :icon="closeOutline" />
          </button>
        </div>
        <slot :ignore-click="ignoreClick" />
      </div>
    </div>
  </Teleport>
</template>

<script setup lang="ts">
import { IonIcon } from '@ionic/vue';
import { closeOutline } from 'ionicons/icons';
import { computed, onBeforeUnmount, ref, watch } from 'vue';
import { useI18n } from 'vue-i18n';
import { useRoute } from 'vue-router';

export type BottomSheetKind = 'choice' | 'name';

const props = withDefaults(
  defineProps<{
    open: boolean;
    title: string;
    kind?: BottomSheetKind;
    draggable?: boolean;
  }>(),
  {
    kind: 'name',
    draggable: false,
  },
);

const emit = defineEmits<{
  close: [];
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
  stopDragListeners();
});

function onKeydown(event: KeyboardEvent): void {
  if (event.key === 'Escape' && props.open) {
    emit('close');
  }
}

function onPointerDown(event: PointerEvent): void {
  if (!props.draggable || event.button !== 0) {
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
  stopDragListeners();
  if (delta > 72 || (delta > 28 && elapsed < 280)) {
    emit('close');
  }
}

function stopDragListeners(): void {
  window.removeEventListener('pointermove', onPointerMove);
  window.removeEventListener('pointerup', onPointerUp);
  window.removeEventListener('pointercancel', onPointerUp);
}

function ignoreClick(): boolean {
  if (!suppressClick.value) {
    return false;
  }
  suppressClick.value = false;
  return true;
}

function onCloseClick(): void {
  if (ignoreClick()) {
    return;
  }
  emit('close');
}
</script>
