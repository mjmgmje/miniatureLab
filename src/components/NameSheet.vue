<template>
  <Teleport to="body">
    <div
      v-if="open"
      class="ml-name-sheet-backdrop"
      @click="$emit('close')"
    >
      <div
        class="ml-name-sheet"
        role="dialog"
        aria-modal="true"
        :aria-label="title"
        @click.stop
      >
        <div class="ml-name-sheet-handle" aria-hidden="true" />
        <div class="ml-name-sheet-head">
          <h2>{{ title }}</h2>
          <button
            class="ml-name-sheet-close"
            type="button"
            :aria-label="t('common.close')"
            @click="$emit('close')"
          >
            <ion-icon :icon="closeOutline" />
          </button>
        </div>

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
      </div>
    </div>
  </Teleport>
</template>

<script setup lang="ts">
import { IonIcon } from '@ionic/vue';
import { closeOutline } from 'ionicons/icons';
import { nextTick, onBeforeUnmount, ref, watch } from 'vue';
import { useI18n } from 'vue-i18n';
import { useRoute } from 'vue-router';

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
const route = useRoute();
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

function onKeydown(event: KeyboardEvent): void {
  if (event.key === 'Escape' && props.open) {
    emit('close');
  }
}

watch(
  () => props.open,
  (open) => {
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
});
</script>
