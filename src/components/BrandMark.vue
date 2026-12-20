<template>
  <div class="ml-brand">
    <img class="ml-brand-mark" src="/icon.jpg" :alt="t('app.name')" width="32" height="32" />
    <span>{{ t('app.name') }}</span>
  </div>
</template>

<script setup lang="ts">
import { useI18n } from 'vue-i18n';

const { t } = useI18n();
</script>
