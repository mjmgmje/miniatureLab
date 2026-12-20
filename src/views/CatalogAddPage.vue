<template>
  <AppPage :title="t('catalogAdd.title')" show-back>
    <EmptyState
      v-if="!collectionStore.configured"
      :title="t('catalogAdd.title')"
      :body="t('collection.supabaseMissing')"
    />
    <template v-else>
      <p v-if="collectionStore.loading" class="ml-note">{{ t('common.loading') }}</p>
      <EmptyState
        v-if="!collectionStore.loading && collectionStore.catalog.length === 0"
        :title="t('collection.catalogEmptyTitle')"
        :body="t('collection.catalogEmptyBody')"
      >
        <ion-button color="secondary" router-link="/tabs/collection/custom/new">
          {{ t('collection.addCustom') }}
        </ion-button>
      </EmptyState>
      <article
        v-for="entry in collectionStore.catalog"
        :key="entry.id"
        class="ml-surface ml-empty"
      >
        <h2>{{ locale === 'en' ? entry.nameEn : (entry.nameEs || entry.nameEn) }}</h2>
        <p class="ml-muted">
          {{ locale === 'en' ? (entry.gameNameEn || '') : (entry.gameNameEs || entry.gameNameEn || '') }}
          <span v-if="entry.factionNameEn">
            · {{ locale === 'en' ? entry.factionNameEn : (entry.factionNameEs || entry.factionNameEn) }}
          </span>
        </p>
        <ion-button color="secondary" :disabled="busyId === entry.id" @click="onAdd(entry)">
          {{ t('catalogAdd.add') }}
        </ion-button>
      </article>
      <p v-if="errorMessage" class="ml-note">{{ errorMessage }}</p>
    </template>
  </AppPage>
</template>

<script setup lang="ts">
import { IonButton, onIonViewWillEnter } from '@ionic/vue';
import { computed, ref } from 'vue';
import { useI18n } from 'vue-i18n';
import { useRouter } from 'vue-router';

import AppPage from '@/components/AppPage.vue';
import EmptyState from '@/components/EmptyState.vue';
import type { CatalogMiniatureOption } from '@/services/catalogLookupService';
import { useAppStore } from '@/stores/app';
import { useCollectionStore } from '@/stores/collection';

const { t } = useI18n();
const router = useRouter();
const appStore = useAppStore();
const collectionStore = useCollectionStore();
const locale = computed(() => appStore.locale);
const busyId = ref<string | null>(null);
const errorMessage = ref<string | null>(null);

onIonViewWillEnter(() => {
  void collectionStore.refresh();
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
