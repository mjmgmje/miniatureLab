<template>
  <section class="ml-surface ml-empty" role="status">
    <span class="ml-chip">{{ t('common.notConfigured') }}</span>
    <h2>{{ title }}</h2>
    <p class="ml-muted">{{ body }}</p>
    <slot />
  </section>
</template>

<script setup lang="ts">
import { useI18n } from 'vue-i18n';

defineProps<{
  title: string;
  body: string;
}>();

const { t } = useI18n();
</script>
