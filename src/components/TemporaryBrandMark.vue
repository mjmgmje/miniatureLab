<template>
  <div class="ml-brand" :title="t('app.temporaryIcon')">
    <span class="ml-brand-mark" aria-hidden="true">ML</span>
    <span>{{ t('app.name') }}</span>
  </div>
</template>

<script setup lang="ts">
import { useI18n } from 'vue-i18n';

const { t } = useI18n();
</script>
