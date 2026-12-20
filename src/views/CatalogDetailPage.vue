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
    <LoadFade v-else :pending="loading && !entry">
      <template #pending>
        <LoadingSkeleton variant="detail" />
      </template>
    <EmptyState
      v-if="!entry"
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
      <section class="ml-paint-edit">
        <div class="ml-paint-field">
          <span>{{ t('item.project') }}</span>
          <button
            class="ml-paint-status-field"
            type="button"
            @click="projectOpen = true"
          >
            <span>{{ selectedProjectName }}</span>
            <ion-icon :icon="chevronDownOutline" aria-hidden="true" />
          </button>
        </div>
        <button class="ml-btn-primary" type="button" :disabled="busy" @click="onAdd">
          {{ t('catalogAdd.add') }}
        </button>
        <p v-if="message" class="ml-note">{{ message }}</p>
      </section>
    </template>
    </LoadFade>

    <ion-action-sheet
      :is-open="projectOpen"
      :header="t('item.project')"
      :buttons="projectButtons"
      @did-dismiss="projectOpen = false"
    />
  </AppPage>
</template>

<script setup lang="ts">
import { IonActionSheet, IonIcon, onIonViewWillEnter } from '@ionic/vue';
import { chevronDownOutline } from 'ionicons/icons';
import { computed, ref } from 'vue';
import { useI18n } from 'vue-i18n';
import { useRoute, useRouter } from 'vue-router';

import AppPage from '@/components/AppPage.vue';
import EmptyState from '@/components/EmptyState.vue';
import LoadFade from '@/components/LoadFade.vue';
import LoadingSkeleton from '@/components/LoadingSkeleton.vue';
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
const projectOpen = ref(false);
const message = ref<string | null>(null);
const selectedProjectName = computed(() =>
  projectsStore.projects.find((project) => project.id === projectId.value)?.name
    || t('collection.noProject'),
);
const projectButtons = computed(() => [
  {
    text: t('collection.noProject'),
    handler: () => {
      projectId.value = '';
    },
  },
  ...projectsStore.projects.map((project) => ({
    text: project.name,
    handler: () => {
      projectId.value = project.id;
    },
  })),
  {
    text: t('common.cancel'),
    role: 'cancel' as const,
  },
]);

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
  const id = String(route.params.id ?? '');
  if (entry.value?.id !== id) {
    loading.value = true;
    entry.value = null;
  }
  message.value = null;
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
