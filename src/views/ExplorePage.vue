<template>
  <AppPage :title="t('explore.title')" :subtitle="countLabel">
    <CatalogBrowse ref="browse" @count="count = $event" mode="explore" />
  </AppPage>
</template>

<script setup lang="ts">
import { onIonViewWillEnter } from '@ionic/vue';
import { computed, ref } from 'vue';
import { useI18n } from 'vue-i18n';

import AppPage from '@/components/AppPage.vue';
import CatalogBrowse from '@/components/CatalogBrowse.vue';

const { t } = useI18n();
const browse = ref<InstanceType<typeof CatalogBrowse> | null>(null);
const count = ref(0);
const countLabel = computed(() => {
  const total = count.value;
  if (total === 0) {
    return '';
  }
  return total === 1 ? t('collection.countOne') : t('collection.countMany', { count: total });
});

onIonViewWillEnter(() => {
  browse.value?.refresh();
});
</script>
