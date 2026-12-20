<template>
  <div
    class="ml-skeleton"
    :class="`is-${variant}`"
    role="status"
    aria-live="polite"
    :aria-label="t('common.loading')"
  >
    <template v-if="variant === 'detail'">
      <div class="ml-skeleton-bone ml-skeleton-hero" />
      <div class="ml-skeleton-bone ml-skeleton-segment" />
      <div class="ml-surface ml-skeleton-panel">
        <div class="ml-skeleton-bone ml-skeleton-line is-wide" />
        <div class="ml-skeleton-bone ml-skeleton-line" />
        <div class="ml-skeleton-bone ml-skeleton-line is-short" />
      </div>
    </template>

    <template v-else-if="variant === 'paint'">
      <div class="ml-surface ml-skeleton-identity">
        <div class="ml-skeleton-bone ml-skeleton-swatch" />
        <div class="ml-skeleton-copy">
          <div class="ml-skeleton-bone ml-skeleton-line is-wide" />
          <div class="ml-skeleton-bone ml-skeleton-line" />
          <div class="ml-skeleton-bone ml-skeleton-chip" />
        </div>
      </div>
      <div class="ml-skeleton-bone ml-skeleton-field" />
      <div class="ml-skeleton-bone ml-skeleton-notes" />
      <div class="ml-skeleton-bone ml-skeleton-save" />
    </template>

    <template v-else-if="variant === 'form'">
      <div class="ml-surface ml-skeleton-panel">
        <div class="ml-skeleton-bone ml-skeleton-line is-wide" />
        <div class="ml-skeleton-bone ml-skeleton-field" />
        <div class="ml-skeleton-bone ml-skeleton-field" />
        <div class="ml-skeleton-bone ml-skeleton-notes" />
      </div>
    </template>

    <template v-else>
      <div
        v-for="index in count"
        :key="index"
        class="ml-surface ml-skeleton-row"
        :class="{ 'is-compact': variant === 'paints' }"
      >
        <div class="ml-skeleton-bone ml-skeleton-thumb" />
        <div class="ml-skeleton-copy">
          <div class="ml-skeleton-bone ml-skeleton-line is-wide" />
          <div class="ml-skeleton-bone ml-skeleton-line" />
        </div>
        <div
          v-if="variant === 'paints'"
          class="ml-skeleton-bone ml-skeleton-action"
        />
      </div>
    </template>
  </div>
</template>

<script setup lang="ts">
import { useI18n } from 'vue-i18n';

withDefaults(
  defineProps<{
    variant?: 'list' | 'catalog' | 'paints' | 'detail' | 'paint' | 'form';
    count?: number;
  }>(),
  {
    variant: 'list',
    count: 5,
  },
);

const { t } = useI18n();
</script>
