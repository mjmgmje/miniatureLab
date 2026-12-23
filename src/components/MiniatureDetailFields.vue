<template>
  <section class="ml-paint-edit">
    <FormField :label="t('item.name')" :model-value="name" readonly />
    <PickerField
      :label="t('collection.status')"
      :value="t(`status.${status}`)"
      :status="status"
      @open="$emit('openStatus')"
    />
    <PickerField
      :label="t('item.project')"
      :value="projectName"
      @open="$emit('openProject')"
    />
    <FormField
      :label="t('item.notes')"
      :model-value="notes"
      :placeholder="t('item.notesPlaceholder')"
      multiline
      @update:model-value="$emit('update:notes', $event)"
    />
    <p v-if="message" class="ml-note">{{ message }}</p>
  </section>
</template>

<script setup lang="ts">
import { useI18n } from 'vue-i18n';

import FormField from '@/components/FormField.vue';
import PickerField from '@/components/PickerField.vue';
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
  'update:notes': [value: string];
}>();

const { t } = useI18n();
</script>
