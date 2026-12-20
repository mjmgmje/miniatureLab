<template>
  <AppPage :title="t('collection.title')">
    <EmptyState :title="t('collection.emptyTitle')" :body="t('collection.emptyBody')">
      <ion-button router-link="/tabs/collection/projects" color="secondary">
        {{ t('collection.openProjects') }}
      </ion-button>
    </EmptyState>
  </AppPage>
</template>

<script setup lang="ts">
import { IonButton } from '@ionic/vue';
import { useI18n } from 'vue-i18n';

import AppPage from '@/components/AppPage.vue';
import EmptyState from '@/components/EmptyState.vue';

const { t } = useI18n();
</script>
