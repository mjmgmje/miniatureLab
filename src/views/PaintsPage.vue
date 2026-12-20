<template>
  <AppPage :title="t('paints.title')">
    <EmptyState :title="t('paints.emptyTitle')" :body="t('paints.emptyBody')" />
  </AppPage>
</template>

<script setup lang="ts">
import { useI18n } from 'vue-i18n';

import AppPage from '@/components/AppPage.vue';
import EmptyState from '@/components/EmptyState.vue';

const { t } = useI18n();
</script>
