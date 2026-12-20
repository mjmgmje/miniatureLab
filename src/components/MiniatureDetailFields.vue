<template>
  <section class="ml-paint-edit">
    <label class="ml-paint-field">
      <span>{{ t('item.name') }}</span>
      <input :value="name" type="text" readonly>
    </label>
    <div class="ml-paint-field">
      <span>{{ t('collection.status') }}</span>
      <button class="ml-paint-status-field" type="button" @click="$emit('openStatus')">
        <span class="ml-status-dot" :data-status="status" />
        <span>{{ t(`status.${status}`) }}</span>
        <ion-icon :icon="chevronDownOutline" aria-hidden="true" />
      </button>
    </div>
    <div class="ml-paint-field">
      <span>{{ t('item.project') }}</span>
      <button class="ml-paint-status-field" type="button" @click="$emit('openProject')">
        <span>{{ projectName }}</span>
        <ion-icon :icon="chevronDownOutline" aria-hidden="true" />
      </button>
    </div>
    <label class="ml-paint-field">
      <span>{{ t('item.notes') }}</span>
      <textarea
        :value="notes"
        rows="4"
        :placeholder="t('item.notesPlaceholder')"
        @input="$emit('notesInput', $event)"
      />
    </label>
    <p v-if="message" class="ml-note">{{ message }}</p>
  </section>
</template>

<script setup lang="ts">
import { IonIcon } from '@ionic/vue';
import { chevronDownOutline } from 'ionicons/icons';
import { useI18n } from 'vue-i18n';

import type { CollectionStatus } from '@/domain/collection';

defineProps<{
  name: string;
  status: CollectionStatus;
  projectName: string;
  notes: string;
  message: string | null;
}>();

defineEmits<{
  openStatus: [];
  openProject: [];
  notesInput: [event: Event];
}>();

const { t } = useI18n();
</script>
