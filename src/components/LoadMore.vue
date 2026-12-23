<template>
  <button class="ml-load-more" type="button" :disabled="disabled" @click="$emit('click')">
    {{ label }}
  </button>
</template>

<script setup lang="ts">
withDefaults(
  defineProps<{
    label: string;
    disabled?: boolean;
  }>(),
  {
    disabled: false,
  },
);

defineEmits<{
  click: [];
}>();
</script>
