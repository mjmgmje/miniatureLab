<template>
  <ion-modal :is-open="open" @did-dismiss="$emit('close')">
    <ion-header>
      <ion-toolbar>
        <ion-title>{{ t('item.consultAi') }}</ion-title>
        <ion-buttons slot="end">
          <button class="ml-modal-close" type="button" @click="$emit('close')">
            {{ t('common.close') }}
          </button>
        </ion-buttons>
      </ion-toolbar>
    </ion-header>
    <ion-content>
      <div class="ml-filter-sheet">
        <article v-for="entry in messages" :key="entry.id" class="ml-surface ion-padding">
          <p class="ml-muted">{{ entry.role === 'user' ? t('item.aiYou') : t('item.aiAssistant') }}</p>
          <p class="ml-note">{{ entry.content }}</p>
        </article>
        <label class="ml-paint-field">
          <span>{{ t('item.aiPrompt') }}</span>
          <textarea :value="prompt" rows="4" @input="onPrompt" />
        </label>
        <button class="ml-btn-primary" type="button" :disabled="busy" @click="$emit('submit')">
          {{ t('item.consultAi') }}
        </button>
        <p v-if="message" class="ml-note">{{ message }}</p>
      </div>
    </ion-content>
  </ion-modal>
</template>

<script setup lang="ts">
import {
  IonButtons,
  IonContent,
  IonHeader,
  IonModal,
  IonTitle,
  IonToolbar,
} from '@ionic/vue';
import { useI18n } from 'vue-i18n';

import type { AiMessage } from '@/services/aiService';

defineProps<{
  open: boolean;
  busy: boolean;
  prompt: string;
  message: string | null;
  messages: AiMessage[];
}>();

const emit = defineEmits<{
  close: [];
  submit: [];
  'update:prompt': [value: string];
}>();

const { t } = useI18n();

function onPrompt(event: Event): void {
  emit('update:prompt', (event.target as HTMLTextAreaElement).value);
}
</script>
