<template>
  <img
    v-if="src"
    :class="imageClass"
    :src="src"
    :alt="alt"
    decoding="async"
    fetchpriority="high"
  >
  <div
    v-else-if="emptyLabel"
    :class="[imageClass, 'ml-detail-hero-empty']"
  >
    {{ emptyLabel }}
  </div>
</template>

<script setup lang="ts">
import { computed } from 'vue';

export type DetailHeroVariant = 'default' | 'choice';

const props = withDefaults(
  defineProps<{
    src?: string | null;
    alt?: string;
    emptyLabel?: string;
    variant?: DetailHeroVariant;
  }>(),
  {
    src: null,
    alt: '',
    emptyLabel: '',
    variant: 'default',
  },
);

const imageClass = computed(() => (
  props.variant === 'choice' ? 'ml-choice-loading-image' : 'ml-detail-hero'
));
</script>
