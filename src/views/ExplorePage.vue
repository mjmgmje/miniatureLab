<template>
  <AppPage :title="t('explore.title')" :subtitle="countLabel">
    <CatalogBrowse mode="explore" />
  </AppPage>
</template>

<script setup lang="ts">
import { onIonViewWillEnter } from '@ionic/vue';
import { computed } from 'vue';
import { useI18n } from 'vue-i18n';

import AppPage from '@/components/AppPage.vue';
import CatalogBrowse from '@/components/CatalogBrowse.vue';
import { useCollectionStore } from '@/stores/collection';

const { t } = useI18n();
const collectionStore = useCollectionStore();
const countLabel = computed(() => {
  const count = collectionStore.catalog.length;
  if (count === 0) {
    return '';
  }
  return count === 1 ? t('collection.countOne') : t('collection.countMany', { count });
});

onIonViewWillEnter(() => {
  void collectionStore.refresh();
  void collectionStore.refreshCatalog();
});
</script>
