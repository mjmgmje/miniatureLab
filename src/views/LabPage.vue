<template>
  <AppPage :title="t('lab.title')" :subtitle="countLabel">
    <template #actions>
      <router-link
        v-if="labStore.configured"
        class="ml-icon-button"
        to="/tabs/lab/new"
        :aria-label="t('lab.create')"
      >
        <ion-icon :icon="addOutline" />
      </router-link>
    </template>

    <div class="ml-search-row is-single">
      <label class="ml-search">
        <ion-icon :icon="searchOutline" aria-hidden="true" />
        <input
          :value="labStore.query"
          type="search"
          :placeholder="t('lab.searchPlaceholder')"
          :aria-label="t('lab.searchPlaceholder')"
          @input="onSearch"
        >
      </label>
    </div>

    <EmptyState
      v-if="!labStore.configured"
      :title="t('lab.emptyTitle')"
      :body="t('lab.supabaseMissing')"
    />
    <template v-else>
      <p class="ml-note">{{ t('lab.manualOnly') }}</p>
      <p v-if="labStore.loading" class="ml-note">{{ t('common.loading') }}</p>
      <p v-if="labStore.errorMessage" class="ml-note">{{ labStore.errorMessage }}</p>
      <EmptyState
        v-if="!labStore.loading && labStore.schemes.length === 0"
        :show-chip="false"
        :title="t('lab.emptySchemesTitle')"
        :body="t('lab.emptySchemesBody')"
      >
        <ion-button color="primary" router-link="/tabs/lab/new">
          {{ t('lab.create') }}
        </ion-button>
      </EmptyState>
      <EmptyState
        v-else-if="!labStore.loading && labStore.visibleSchemes.length === 0"
        :show-chip="false"
        :title="t('lab.emptyFilteredTitle')"
        :body="t('lab.emptyFilteredBody')"
      />
      <router-link
        v-for="scheme in labStore.visibleSchemes"
        :key="scheme.id"
        class="ml-surface ml-collection-card"
        :to="`/tabs/lab/${scheme.id}`"
      >
        <span class="ml-paint-swatch" />
        <div>
          <h2>{{ scheme.name }}</h2>
          <p class="ml-muted">
            {{ scheme.miniatureName }} · {{ t(`schemeKind.${scheme.kind}`) }}
          </p>
        </div>
        <ion-icon class="ml-chevron" :icon="chevronForwardOutline" />
      </router-link>
    </template>
  </AppPage>
</template>

<script setup lang="ts">
import { IonButton, IonIcon, onIonViewWillEnter } from '@ionic/vue';
import { addOutline, chevronForwardOutline, searchOutline } from 'ionicons/icons';
import { computed } from 'vue';
import { useI18n } from 'vue-i18n';

import AppPage from '@/components/AppPage.vue';
import EmptyState from '@/components/EmptyState.vue';
import { useLabStore } from '@/stores/lab';

const { t } = useI18n();
const labStore = useLabStore();
const countLabel = computed(() => {
  const count = labStore.schemes.length;
  return count === 1 ? t('lab.countOne') : t('lab.countMany', { count });
});

onIonViewWillEnter(() => {
  void labStore.refresh();
});

function onSearch(event: Event): void {
  labStore.query = (event.target as HTMLInputElement).value;
}
</script>
