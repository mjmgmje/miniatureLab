<template>
  <AppPage
    :title="pageTitle"
    show-back
    :back-href="backHref"
  >
    <EmptyState
      v-if="!collectionStore.configured"
      :title="t('explore.title')"
      :body="t('collection.supabaseMissing')"
    />
    <p v-else-if="loading" class="ml-note">{{ t('common.loading') }}</p>
    <EmptyState
      v-else-if="!entry"
      :show-chip="false"
      :title="t('explore.missing')"
      :body="t('explore.emptyBody')"
    />
    <template v-else>
      <img
        v-if="imageUrl"
        class="ml-detail-hero"
        :src="imageUrl"
        :alt="pageTitle"
      >
      <div v-else class="ml-detail-hero ml-detail-hero-empty">{{ t('item.noImage') }}</div>

      <section class="ml-surface ml-form ion-padding">
        <p class="ml-muted">{{ subtitle }}</p>
        <p v-if="ownedCount" class="ml-note">
          {{ ownedCount === 1 ? t('explore.inCollectionOne') : t('explore.inCollectionMany', { count: ownedCount }) }}
        </p>
      </section>
      <MiniatureSheetPanel :sheet="catalogSheet" />
      <section class="ml-surface ml-form ion-padding">
        <ion-select
          :label="t('item.project')"
          label-placement="stacked"
          :value="projectId"
          interface="popover"
          @ion-change="projectId = String($event.detail.value ?? '')"
        >
          <ion-select-option value="">{{ t('collection.noProject') }}</ion-select-option>
          <ion-select-option v-for="project in projectsStore.projects" :key="project.id" :value="project.id">
            {{ project.name }}
          </ion-select-option>
        </ion-select>
        <ion-button color="primary" :disabled="busy" @click="onAdd">
          {{ t('catalogAdd.add') }}
        </ion-button>
        <p v-if="message" class="ml-note">{{ message }}</p>
      </section>
    </template>
  </AppPage>
</template>

<script setup lang="ts">
import { IonButton, IonSelect, IonSelectOption, onIonViewWillEnter } from '@ionic/vue';
import { computed, ref } from 'vue';
import { useI18n } from 'vue-i18n';
import { useRoute, useRouter } from 'vue-router';

import AppPage from '@/components/AppPage.vue';
import EmptyState from '@/components/EmptyState.vue';
import MiniatureSheetPanel from '@/components/MiniatureSheetPanel.vue';
import { catalogDisplayName, catalogSubtitle } from '@/domain/catalog';
import type { CatalogSheet } from '@/domain/catalogSheet';
import { getCatalogMiniature, type CatalogMiniatureOption } from '@/services/catalogLookupService';
import { getCatalogSheet } from '@/services/catalogSheetService';
import { listCatalogAssets, resolveCatalogImageUrl } from '@/services/collectionService';
import { useAppStore } from '@/stores/app';
import { useCollectionStore } from '@/stores/collection';
import { useProjectsStore } from '@/stores/projects';

const { t } = useI18n();
const route = useRoute();
const router = useRouter();
const appStore = useAppStore();
const collectionStore = useCollectionStore();
const projectsStore = useProjectsStore();
const locale = computed(() => appStore.locale);

const loading = ref(true);
const busy = ref(false);
const entry = ref<CatalogMiniatureOption | null>(null);
const imageUrl = ref<string | null>(null);
const catalogSheet = ref<CatalogSheet | null>(null);
const projectId = ref('');
const message = ref<string | null>(null);

const pageTitle = computed(() =>
  entry.value ? catalogDisplayName(entry.value, locale.value) : t('explore.title'),
);
const subtitle = computed(() => (entry.value ? catalogSubtitle(entry.value, locale.value) : ''));
const ownedCount = computed(() =>
  entry.value
    ? collectionStore.items.filter((item) => item.catalogMiniatureId === entry.value?.id).length
    : 0,
);
const backHref = computed(() =>
  route.path.startsWith('/tabs/collection/catalog')
    ? '/tabs/collection/catalog'
    : '/tabs/explore',
);

onIonViewWillEnter(() => {
  void load();
});

async function load(): Promise<void> {
  loading.value = true;
  message.value = null;
  const id = String(route.params.id ?? '');
  try {
    await Promise.all([collectionStore.refresh(), projectsStore.refresh()]);
    entry.value = await getCatalogMiniature(id);
    imageUrl.value = collectionStore.catalogImageUrls[id] ?? null;
    catalogSheet.value = null;
    if (!entry.value) {
      return;
    }
    const assets = await listCatalogAssets(entry.value.id);
    if (!imageUrl.value) {
      imageUrl.value = await resolveCatalogImageUrl(assets);
    }
    catalogSheet.value = await getCatalogSheet(entry.value.id);
  } catch (error) {
    message.value = error instanceof Error ? error.message : t('collection.loadError');
  } finally {
    loading.value = false;
  }
}

async function onAdd(): Promise<void> {
  if (!entry.value) {
    return;
  }
  busy.value = true;
  message.value = null;
  try {
    const created = await collectionStore.addFromCatalog(
      entry.value,
      undefined,
      projectId.value || null,
    );
    await router.replace(`/tabs/collection/${created.id}`);
  } catch (error) {
    message.value = error instanceof Error ? error.message : t('collection.loadError');
  } finally {
    busy.value = false;
  }
}
</script>
