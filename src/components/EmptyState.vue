<template>
  <section class="ml-surface ml-empty" role="status">
    <span v-if="showChip" class="ml-chip">{{ chipLabel || t('common.notConfigured') }}</span>
    <h2>{{ title }}</h2>
    <p class="ml-muted">{{ body }}</p>
    <slot />
  </section>
</template>

<script setup lang="ts">
import { useI18n } from 'vue-i18n';

withDefaults(
  defineProps<{
    title: string;
    body: string;
    showChip?: boolean;
    chipLabel?: string;
  }>(),
  {
    showChip: true,
    chipLabel: '',
  },
);

const { t } = useI18n();
</script>
