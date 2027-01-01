<template>
  <AppPage
    :title="t('profile.paintBrands')"
    show-back
    back-href="/tabs/profile"
  >
    <EmptyState
      v-if="!paintsStore.configured"
      :title="t('profile.paintBrands')"
      :body="t('paints.supabaseMissing')"
    />
    <template v-else>
      <p v-if="paintsStore.facetsError || paintsStore.errorMessage" class="ml-note">{{ paintsStore.facetsError || paintsStore.errorMessage }}</p>
      <LoadFade :pending="showSkeleton">
        <template #pending>
          <LoadingSkeleton variant="list" :count="3" />
        </template>
      <EmptyState
        v-if="brands.length === 0"
        :show-chip="false"
        :title="t('profile.paintBrandsEmpty')"
        :body="t('paints.emptyBody')"
      />
      <button
        v-for="brand in brands"
        :key="brand.name"
        class="ml-surface ml-settings-row is-plain"
        type="button"
        @click="openBrand(brand.name)"
      >
        <span>{{ brand.name }}</span>
        <span class="ml-settings-value">{{ brand.count }}</span>
        <ion-icon :icon="chevronForwardOutline" />
      </button>
      </LoadFade>
    </template>
  </AppPage>
</template>

<script setup lang="ts">
import { IonIcon, onIonViewWillEnter } from '@ionic/vue';
import { chevronForwardOutline } from 'ionicons/icons';
import { computed } from 'vue';
import { useI18n } from 'vue-i18n';
import { useRouter } from 'vue-router';

import AppPage from '@/components/AppPage.vue';
import EmptyState from '@/components/EmptyState.vue';
import LoadFade from '@/components/LoadFade.vue';
import LoadingSkeleton from '@/components/LoadingSkeleton.vue';
import { usePaintsStore } from '@/stores/paints';

const { t } = useI18n();
const router = useRouter();
const paintsStore = usePaintsStore();

const brands = computed(() => {
  const counts = new Map<string, number>();
  for (const row of paintsStore.facets) counts.set(row.brandName, (counts.get(row.brandName) ?? 0) + row.count);
  return [...counts].map(([name, count]) => ({ name, count }));
});
const showSkeleton = computed(() => paintsStore.facetsLoading && paintsStore.facets.length === 0);
onIonViewWillEnter(() => { void paintsStore.refreshFacets(); });

function openBrand(brand: string): void {
  paintsStore.setCatalogFilters({ brand, range: 'all', query: '' });
  void router.push('/tabs/paints/catalog');
}
</script>
