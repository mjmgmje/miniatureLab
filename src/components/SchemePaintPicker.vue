<template>
  <div class="ml-paint-picker">
    <label class="ml-search">
      <ion-icon :icon="searchOutline" aria-hidden="true" />
      <input
        :value="query"
        type="search"
        :placeholder="t('paints.searchPlaceholder')"
        :aria-label="t('paints.searchPlaceholder')"
        @input="onQuery"
      >
    </label>
    <p v-if="error" class="ml-note">{{ error }}</p>
    <p v-if="loading" class="ml-note">{{ t('common.loading') }}</p>
    <p v-if="query.trim() && choices.length === 0 && !loading && !error" class="ml-note">
      {{ t('scheme.paintNoResults') }}
    </p>
    <div v-else-if="choices.length" class="ml-paint-picker-list">
      <button
        v-for="choice in choices"
        :key="choice.key"
        class="ml-paint-picker-option"
        type="button"
        :disabled="busy"
        @click="$emit('choose', choice)"
      >
        <span
          class="ml-step-swatch"
          :class="{ 'is-unknown': !choice.hex }"
          :style="choice.hex ? { background: choice.hex } : {}"
        />
        <span class="ml-paint-picker-copy">
          <strong>{{ choice.label }}</strong>
          <span v-if="choice.detail">{{ choice.detail }}</span>
        </span>
      </button>
    </div>
  </div>
</template>

<script setup lang="ts">
import { IonIcon } from '@ionic/vue';
import { searchOutline } from 'ionicons/icons';
import { useI18n } from 'vue-i18n';

import type { PaintChoice } from '@/domain/paintChoices';

defineProps<{
  query: string;
  choices: PaintChoice[];
  busy: boolean;
  loading?: boolean;
  error?: string | null;
}>();

const emit = defineEmits<{
  'update:query': [value: string];
  choose: [choice: PaintChoice];
}>();

const { t } = useI18n();

function onQuery(event: Event): void {
  emit('update:query', (event.target as HTMLInputElement).value);
}
</script>
