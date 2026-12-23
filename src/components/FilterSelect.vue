<template>
  <ion-select
    :label="label"
    label-placement="stacked"
    :value="modelValue"
    interface="popover"
    @ion-change="onChange"
  >
    <ion-select-option
      v-for="option in options"
      :key="option.value"
      :value="option.value"
    >
      {{ option.label }}
    </ion-select-option>
  </ion-select>
</template>

<script setup lang="ts">
import { IonSelect, IonSelectOption } from '@ionic/vue';

export interface FilterSelectOption {
  value: string;
  label: string;
}

defineProps<{
  label: string;
  modelValue: string;
  options: FilterSelectOption[];
}>();

const emit = defineEmits<{
  'update:modelValue': [value: string];
}>();

function onChange(event: CustomEvent<{ value?: string }>): void {
  emit('update:modelValue', event.detail.value ?? '');
}
</script>
