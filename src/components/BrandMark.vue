<template>
  <div class="ml-brand">
    <img
      class="ml-brand-mark"
      src="/brush.png"
      alt=""
      width="28"
      height="28"
    >
    <span>{{ label || t('app.name') }}</span>
  </div>
</template>

<script setup lang="ts">
import { useI18n } from 'vue-i18n';

defineProps<{
  label?: string;
}>();

const { t } = useI18n();
</script>
