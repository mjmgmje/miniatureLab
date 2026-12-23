<template>
  <AppModal
    :open="open"
    :title="title"
    :close-label="closeLabel"
    @close="$emit('close')"
  >
    <div class="ml-filter-sheet">
      <slot />
      <button class="ml-btn-secondary" type="button" @click="$emit('clear')">
        {{ clearLabel }}
      </button>
    </div>
  </AppModal>
</template>

<script setup lang="ts">
import AppModal from '@/components/AppModal.vue';

defineProps<{
  open: boolean;
  title: string;
  closeLabel: string;
  clearLabel: string;
}>();

defineEmits<{
  close: [];
  clear: [];
}>();
</script>
