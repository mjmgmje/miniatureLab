<template>
  <div class="ml-paint-field">
    <span>{{ label }}</span>
    <button
      class="ml-paint-status-field"
      type="button"
      @click="$emit('open')"
    >
      <span
        v-if="status"
        class="ml-status-dot"
        :data-status="status"
      />
      <span class="ml-picker-value">{{ value }}</span>
      <ion-icon :icon="chevronDownOutline" aria-hidden="true" />
    </button>
  </div>
</template>

<script setup lang="ts">
import { IonIcon } from '@ionic/vue';
import { chevronDownOutline } from 'ionicons/icons';

defineProps<{
  label: string;
  value: string;
  status?: string;
}>();

defineEmits<{
  open: [];
}>();
</script>
