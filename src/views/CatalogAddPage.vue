<template>
  <AppPage :title="t('catalogAdd.title')" show-back>
    <CatalogBrowser />
  </AppPage>
</template>

<script setup lang="ts">
import { onIonViewWillEnter } from '@ionic/vue';
import { useI18n } from 'vue-i18n';
import AppPage from '@/components/AppPage.vue';
import CatalogBrowser from '@/components/CatalogBrowser.vue';
import { useCollectionStore } from '@/stores/collection';

const { t } = useI18n();
const collectionStore = useCollectionStore();
onIonViewWillEnter(() => { void collectionStore.refreshCatalog(); });
</script>
