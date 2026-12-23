<template>
  <AppModal
    :open="open"
    :title="t('item.consultAi')"
    :close-label="t('common.close')"
    @close="$emit('close')"
  >
    <div class="ml-filter-sheet">
      <article v-for="entry in messages" :key="entry.id" class="ml-surface ion-padding">
        <p class="ml-muted">{{ entry.role === 'user' ? t('item.aiYou') : t('item.aiAssistant') }}</p>
        <p class="ml-note">{{ entry.content }}</p>
      </article>
      <FormField
        :label="t('item.aiPrompt')"
        :model-value="prompt"
        multiline
        @update:model-value="$emit('update:prompt', $event)"
      />
      <button class="ml-btn-primary" type="button" :disabled="busy" @click="$emit('submit')">
        {{ t('item.consultAi') }}
      </button>
      <p v-if="message" class="ml-note">{{ message }}</p>
    </div>
  </AppModal>
</template>

<script setup lang="ts">
import { useI18n } from 'vue-i18n';

import AppModal from '@/components/AppModal.vue';
import FormField from '@/components/FormField.vue';
import type { AiMessage } from '@/services/aiService';

defineProps<{
  open: boolean;
  busy: boolean;
  prompt: string;
  message: string | null;
  messages: AiMessage[];
}>();

defineEmits<{
  close: [];
  submit: [];
  'update:prompt': [value: string];
}>();

const { t } = useI18n();
</script>
