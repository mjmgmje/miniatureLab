<template>
  <AppPage :title="t('projects.title')" show-back>
    <EmptyState :title="t('projects.emptyTitle')" :body="t('projects.emptyBody')" />
  </AppPage>
</template>

<script setup lang="ts">
import { useI18n } from 'vue-i18n';

import AppPage from '@/components/AppPage.vue';
import EmptyState from '@/components/EmptyState.vue';

const { t } = useI18n();
</script>
