<template>
  <AppPage
    :title="t('catalogAdd.title')"
    :subtitle="countLabel"
    show-back
    back-href="/tabs/collection"
  >
    <CatalogBrowse ref="browse" @count="count = $event" mode="add" :busy-id="busyId" @add="onAdd" />
    <p v-if="errorMessage" class="ml-note">{{ errorMessage }}</p>
  </AppPage>
</template>

<script setup lang="ts">
import { onIonViewWillEnter } from '@ionic/vue';
import { computed, ref } from 'vue';
import { useI18n } from 'vue-i18n';
import { useRouter } from 'vue-router';

import AppPage from '@/components/AppPage.vue';
import CatalogBrowse from '@/components/CatalogBrowse.vue';
import type { CatalogMiniatureOption } from '@/services/catalogLookupService';
import { useCollectionStore } from '@/stores/collection';

const { t } = useI18n();
const router = useRouter();
const collectionStore = useCollectionStore();
const busyId = ref<string | null>(null);
const errorMessage = ref<string | null>(null);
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

async function onAdd(entry: CatalogMiniatureOption): Promise<void> {
  busyId.value = entry.id;
  errorMessage.value = null;
  try {
    const created = await collectionStore.addFromCatalog(entry);
    await router.replace(`/tabs/collection/${created.id}`);
  } catch (error) {
    errorMessage.value = error instanceof Error ? error.message : t('collection.loadError');
  } finally {
    busyId.value = null;
  }
}
</script>
