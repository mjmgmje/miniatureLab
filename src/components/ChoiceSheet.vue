<template>
  <BottomSheet
    kind="choice"
    draggable
    :open="open"
    :title="title"
    @close="$emit('close')"
  >
    <template #default="{ ignoreClick }">
      <button
        v-for="option in options"
        :key="option.id"
        class="ml-choice-sheet-option"
        type="button"
        @click="onSelect(option.id, ignoreClick)"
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
    </template>
  </BottomSheet>
</template>

<script setup lang="ts">
import { IonIcon } from '@ionic/vue';
import { chevronForwardOutline } from 'ionicons/icons';

import BottomSheet from '@/components/BottomSheet.vue';

export type ChoiceSheetTone = 'teal' | 'purple' | 'sand';

export interface ChoiceSheetOption {
  id: string;
  title: string;
  description: string;
  icon: string;
  tone: ChoiceSheetTone;
}

defineProps<{
  open: boolean;
  title: string;
  options: ChoiceSheetOption[];
}>();

const emit = defineEmits<{
  close: [];
  select: [id: string];
}>();

function onSelect(id: string, ignoreClick: () => boolean): void {
  if (ignoreClick()) {
    return;
  }
  emit('select', id);
}
</script>
