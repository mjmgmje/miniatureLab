<template>
  <BottomSheet
    kind="name"
    :open="open"
    :title="title"
    @close="$emit('close')"
  >
    <label class="ml-name-sheet-field">
      <span>{{ label }}</span>
      <input
        ref="inputEl"
        :value="modelValue"
        type="text"
        :placeholder="placeholder"
        :disabled="busy"
        @input="onInput"
        @keydown.enter.prevent="$emit('confirm')"
      >
    </label>

    <div v-if="suggestions.length" class="ml-name-sheet-suggestions">
      <p>{{ t('scheme.suggestions') }}</p>
      <div class="ml-name-sheet-chips">
        <button
          v-for="suggestion in suggestions"
          :key="suggestion"
          class="ml-name-sheet-chip"
          type="button"
          :disabled="busy"
          @click="$emit('update:modelValue', suggestion)"
        >
          {{ suggestion }}
        </button>
      </div>
    </div>

    <p v-if="error" class="ml-note">{{ error }}</p>

    <button
      class="ml-btn-primary"
      type="button"
      :disabled="busy"
      @click="$emit('confirm')"
    >
      {{ confirmLabel }}
    </button>
  </BottomSheet>
</template>

<script setup lang="ts">
import { nextTick, ref, watch } from 'vue';
import { useI18n } from 'vue-i18n';

import BottomSheet from '@/components/BottomSheet.vue';

const props = withDefaults(defineProps<{
  open: boolean;
  title: string;
  label: string;
  placeholder?: string;
  confirmLabel: string;
  modelValue: string;
  suggestions?: string[];
  busy?: boolean;
  error?: string | null;
}>(), {
  placeholder: '',
  suggestions: () => [],
  busy: false,
  error: null,
});

const emit = defineEmits<{
  close: [];
  confirm: [];
  'update:modelValue': [value: string];
}>();

const { t } = useI18n();
const inputEl = ref<HTMLInputElement | null>(null);

watch(
  () => props.open,
  async (open) => {
    if (!open) {
      return;
    }
    await nextTick();
    inputEl.value?.focus();
  },
);

function onInput(event: Event): void {
  emit('update:modelValue', (event.target as HTMLInputElement).value);
}
</script>
