<template>
  <AppPage :title="t('lab.title')">
    <EmptyState :title="t('lab.emptyTitle')" :body="t('lab.emptyBody')" />
  </AppPage>
</template>

<script setup lang="ts">
import { useI18n } from 'vue-i18n';

import AppPage from '@/components/AppPage.vue';
import EmptyState from '@/components/EmptyState.vue';

const { t } = useI18n();
</script>
