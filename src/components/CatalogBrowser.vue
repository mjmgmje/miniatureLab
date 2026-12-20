<template>
  <EmptyState
    v-if="!collectionStore.configured"
    :title="t('collection.catalogEmptyTitle')"
    :body="t('collection.supabaseMissing')"
  />
  <template v-else>
    <div class="ml-search-row">
      <label class="ml-search">
        <ion-icon :icon="searchOutline" aria-hidden="true" />
        <input v-model="query" type="search" :placeholder="t('collection.searchPlaceholder')"
          :aria-label="t('collection.searchPlaceholder')">
      </label>
    </div>
    <ion-select v-model="faction" :label="t('collection.faction')" interface="popover">
      <ion-select-option value="all">{{ t('common.all') }}</ion-select-option>
      <ion-select-option v-for="entry in availableFactions" :key="entry.id" :value="entry.id">
        {{ locale === 'en' ? entry.nameEn : (entry.nameEs || entry.nameEn) }}
      </ion-select-option>
    </ion-select>
    <LoadingSkeleton
      v-if="collectionStore.catalogLoading && collectionStore.catalog.length === 0"
      variant="list"
    />
    <p v-if="collectionStore.catalogError" class="ml-note" role="alert">{{ collectionStore.catalogError }}</p>
    <EmptyState
      v-if="!collectionStore.catalogLoading && !collectionStore.catalogError && !filtered.length"
      :show-chip="false"
      :title="collectionStore.catalog.length ? t('collection.emptyFilteredTitle') : t('collection.catalogEmptyTitle')"
      :body="collectionStore.catalog.length ? t('collection.emptyFilteredBody') : t('collection.catalogEmptyBody')"
    >
      <ion-button color="secondary" router-link="/tabs/collection/custom/new">
        {{ t('collection.addCustom') }}
      </ion-button>
    </EmptyState>
    <article v-for="entry in filtered.slice(0, limit)" :key="entry.id" class="ml-surface catalog-row">
      <div>
        <h2>{{ locale === 'en' ? entry.nameEn : (entry.nameEs || entry.nameEn) }}</h2>
        <p class="ml-muted">{{ locale === 'en' ? entry.factionNameEn : (entry.factionNameEs || entry.factionNameEn) }}</p>
      </div>
      <ion-button color="secondary" size="small" :disabled="busyId !== null" @click="onAdd(entry)">
        {{ t('catalogAdd.add') }}
      </ion-button>
    </article>
    <ion-button v-if="filtered.length > limit" fill="outline" @click="limit += 40">
      {{ t('explore.loadMore') }}
    </ion-button>
    <p v-if="errorMessage" class="ml-note" role="alert">{{ errorMessage }}</p>
  </template>
</template>

<script setup lang="ts">
import { IonButton, IonIcon, IonSelect, IonSelectOption } from '@ionic/vue';
import { searchOutline } from 'ionicons/icons';
import { computed, ref, watch } from 'vue';
import { useI18n } from 'vue-i18n';
import { useRouter } from 'vue-router';
import EmptyState from '@/components/EmptyState.vue';
import LoadingSkeleton from '@/components/LoadingSkeleton.vue';
import type { CatalogMiniatureOption } from '@/services/catalogLookupService';
import { useAppStore } from '@/stores/app';
import { useCollectionStore } from '@/stores/collection';

const { t } = useI18n();
const router = useRouter();
const collectionStore = useCollectionStore();
const appStore = useAppStore();
const locale = computed(() => appStore.locale);
const query = ref('');
const faction = ref('all');
const limit = ref(40);
const busyId = ref<string | null>(null);
const errorMessage = ref<string | null>(null);
const availableFactions = computed(() => {
  const ids = new Set(collectionStore.catalog.map(entry => entry.factionId));
  return collectionStore.factions.filter(entry => ids.has(entry.id));
});
const normalize = (value: string) => value.normalize('NFD').replace(/[\u0300-\u036f]/g, '').toLowerCase();
const filtered = computed(() => {
  const needle = normalize(query.value.trim());
  return collectionStore.catalog.filter(entry =>
    (faction.value === 'all' || entry.factionId === faction.value)
    && (!needle || normalize([entry.nameEn, entry.nameEs].filter(Boolean).join(' ')).includes(needle)),
  );
});
watch([query, faction], () => { limit.value = 40; });
async function onAdd(entry: CatalogMiniatureOption): Promise<void> {
  if (busyId.value) return;
  busyId.value = entry.id;
  errorMessage.value = null;
  try {
    const created = await collectionStore.addFromCatalog(entry);
    await router.push(`/tabs/collection/${created.id}`);
  } catch (error) {
    errorMessage.value = error instanceof Error ? error.message : t('collection.loadError');
  } finally {
    busyId.value = null;
  }
}
</script>

<style scoped>
.catalog-row {
  display: flex;
  align-items: center;
  justify-content: space-between;
  gap: 12px;
  padding: 12px 16px;
}
.catalog-row h2 { font-size: 1rem; margin: 0 0 4px; }
.catalog-row p { margin: 0; }
.catalog-row ion-button { flex-shrink: 0; }
</style>
