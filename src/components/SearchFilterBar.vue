<template>
  <div class="ml-search-row">
    <label class="ml-search">
      <ion-icon :icon="searchOutline" aria-hidden="true" />
      <input
        :value="modelValue"
        type="search"
        :placeholder="placeholder"
        :aria-label="placeholder"
        @input="onInput"
      >
    </label>
    <button
      v-if="showFilter"
      class="ml-filter-button"
      :class="{ 'is-active': filtersActive }"
      type="button"
      :aria-label="filterLabel"
      @click="$emit('openFilters')"
    >
      <ion-icon :icon="funnelOutline" />
    </button>
  </div>
</template>

<script setup lang="ts">
import { IonIcon } from '@ionic/vue';
import { funnelOutline, searchOutline } from 'ionicons/icons';

withDefaults(
  defineProps<{
    modelValue: string;
    placeholder: string;
    filterLabel?: string;
    filtersActive?: boolean;
    showFilter?: boolean;
  }>(),
  {
    filterLabel: '',
    filtersActive: false,
    showFilter: true,
  },
);

const emit = defineEmits<{
  'update:modelValue': [value: string];
  openFilters: [];
}>();

function onInput(event: Event): void {
  emit('update:modelValue', (event.target as HTMLInputElement).value);
}
</script>
