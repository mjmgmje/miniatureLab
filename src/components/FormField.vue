<template>
  <label class="ml-paint-field">
    <span>{{ label }}</span>
    <textarea
      v-if="multiline"
      :value="modelValue"
      :rows="rows"
      :placeholder="placeholder"
      :readonly="readonly"
      @input="onInput"
    />
    <input
      v-else
      :value="modelValue"
      type="text"
      :placeholder="placeholder"
      :readonly="readonly"
      @input="onInput"
    >
  </label>
</template>

<script setup lang="ts">
withDefaults(
  defineProps<{
    label: string;
    modelValue: string;
    multiline?: boolean;
    placeholder?: string;
    readonly?: boolean;
    rows?: number;
  }>(),
  {
    multiline: false,
    placeholder: '',
    readonly: false,
    rows: 4,
  },
);

const emit = defineEmits<{
  'update:modelValue': [value: string];
}>();

function onInput(event: Event): void {
  emit('update:modelValue', (event.target as HTMLInputElement | HTMLTextAreaElement).value);
}
</script>
