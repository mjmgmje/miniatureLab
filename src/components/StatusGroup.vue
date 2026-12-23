<template>
  <section class="ml-group">
    <button
      class="ml-group-toggle"
      type="button"
      :aria-expanded="!collapsed"
      @click="$emit('toggle')"
    >
      <span class="ml-group-label">
        <span class="ml-status-dot" :data-status="status" />
        {{ label }} ({{ count }})
      </span>
      <ion-icon :icon="collapsed ? chevronDownOutline : chevronUpOutline" />
    </button>
    <slot v-if="!collapsed" />
  </section>
</template>

<script setup lang="ts">
import { IonIcon } from '@ionic/vue';
import { chevronDownOutline, chevronUpOutline } from 'ionicons/icons';

defineProps<{
  label: string;
  count: number;
  status: string;
  collapsed: boolean;
}>();

defineEmits<{
  toggle: [];
}>();
</script>
