<template>
  <AppPage
    :title="t('paints.title')"
    :subtitle="countLabel"
  >
    <template #actions>
      <button
        class="ml-icon-button"
        type="button"
        :aria-label="t('paints.add')"
        @click="addOpen = true"
      >
        <ion-icon :icon="addOutline" />
      </button>
    </template>

    <div class="ml-search-row">
      <label class="ml-search">
        <ion-icon :icon="searchOutline" aria-hidden="true" />
        <input
          :value="paintsStore.filters.query"
          type="search"
          :placeholder="t('paints.searchPlaceholder')"
          :aria-label="t('paints.searchPlaceholder')"
          @input="onSearch"
        >
      </label>
      <button
        class="ml-filter-button"
        :class="{ 'is-active': filtersActive }"
        type="button"
        :aria-label="t('paints.filters')"
        @click="filtersOpen = true"
      >
        <ion-icon :icon="funnelOutline" />
      </button>
    </div>

    <EmptyState
      v-if="!paintsStore.configured"
      :title="t('paints.emptyInventoryTitle')"
      :body="t('paints.supabaseMissing')"
    />

    <template v-else>
      <p v-if="paintsStore.errorMessage" class="ml-note">{{ paintsStore.errorMessage }}</p>

      <LoadFade :pending="showSkeleton">
        <template #pending>
          <LoadingSkeleton variant="list" />
        </template>

      <section
        v-if="paintsStore.paints.length === 0"
        class="ml-paints-empty"
      >
        <img
          class="ml-paints-empty-art"
          src="/paints-empty.png"
          alt=""
        >
        <h2>{{ t('paints.emptyInventoryTitle') }}</h2>
        <p>{{ t('paints.emptyInventoryBody') }}</p>
        <router-link class="ml-paints-empty-primary" to="/tabs/paints/catalog">
          <ion-icon :icon="layersOutline" aria-hidden="true" />
          {{ t('paints.exploreCatalog') }}
        </router-link>
        <router-link class="ml-paints-empty-secondary" to="/tabs/paints/new">
          <ion-icon :icon="addOutline" aria-hidden="true" />
          {{ t('paints.addManually') }}
        </router-link>
      </section>

      <EmptyState
        v-else-if="paintsStore.visiblePaints.length === 0"
        :show-chip="false"
        :title="t('paints.emptyFilteredTitle')"
        :body="t('paints.emptyFilteredBody')"
      />

      <section
        v-for="group in groups"
        :key="group.status"
        class="ml-group"
      >
        <button
          class="ml-group-toggle"
          type="button"
          :aria-expanded="!collapsed[group.status]"
          @click="toggleGroup(group.status)"
        >
          <span class="ml-group-label">
            <span class="ml-status-dot" :data-status="group.status" />
            {{ t(`paintStatus.${group.status}`) }} ({{ group.paints.length }})
          </span>
          <ion-icon :icon="collapsed[group.status] ? chevronDownOutline : chevronUpOutline" />
        </button>

        <router-link
          v-for="paint in collapsed[group.status] ? [] : group.paints"
          :key="paint.id"
          class="ml-surface ml-collection-card"
          :to="`/tabs/paints/${paint.id}`"
        >
          <span
            class="ml-paint-swatch"
            :style="{ background: paintHex(paint) || 'var(--ml-search)' }"
          />
          <div>
            <h2>{{ paintDisplayName(paint) }}</h2>
            <p class="ml-muted">{{ subtitleFor(paint) }}</p>
          </div>
          <ion-icon class="ml-chevron" :icon="chevronForwardOutline" />
        </router-link>
      </section>
      </LoadFade>
    </template>

    <ion-modal :is-open="filtersOpen" @did-dismiss="filtersOpen = false">
      <ion-header>
        <ion-toolbar>
          <ion-title>{{ t('paints.filters') }}</ion-title>
          <ion-buttons slot="end">
            <button class="ml-modal-close" type="button" @click="filtersOpen = false">
              {{ t('common.close') }}
            </button>
          </ion-buttons>
        </ion-toolbar>
      </ion-header>
      <ion-content>
        <div class="ml-filter-sheet">
          <ion-select
            :label="t('paints.status')"
            label-placement="stacked"
            :value="paintsStore.filters.status"
            interface="popover"
            @ion-change="onStatus"
          >
            <ion-select-option value="all">{{ t('common.all') }}</ion-select-option>
            <ion-select-option v-for="status in statuses" :key="status" :value="status">
              {{ t(`paintStatus.${status}`) }}
            </ion-select-option>
          </ion-select>
          <button class="ml-btn-secondary" type="button" @click="resetFilters">
            {{ t('paints.clearFilters') }}
          </button>
        </div>
      </ion-content>
    </ion-modal>

    <ion-action-sheet
      :is-open="addOpen"
      :header="t('paints.add')"
      :buttons="addButtons"
      @did-dismiss="addOpen = false"
    />
  </AppPage>
</template>

<script setup lang="ts">
import {
  IonActionSheet,
  IonButtons,
  IonContent,
  IonHeader,
  IonIcon,
  IonModal,
  IonSelect,
  IonSelectOption,
  IonTitle,
  IonToolbar,
  onIonViewWillEnter,
} from '@ionic/vue';
import {
  addOutline,
  chevronDownOutline,
  chevronForwardOutline,
  chevronUpOutline,
  funnelOutline,
  layersOutline,
  searchOutline,
} from 'ionicons/icons';
import { computed, reactive, ref } from 'vue';
import { useI18n } from 'vue-i18n';
import { useRouter } from 'vue-router';

import AppPage from '@/components/AppPage.vue';
import EmptyState from '@/components/EmptyState.vue';
import LoadFade from '@/components/LoadFade.vue';
import LoadingSkeleton from '@/components/LoadingSkeleton.vue';
import {
  PAINT_STATUSES,
  groupUserPaintsByStatus,
  hasActivePaintFilters,
  isPaintStatus,
  paintBrandLabel,
  paintDisplayName,
  paintHex,
  paintReferenceLabel,
  type PaintStatus,
  type UserPaint,
} from '@/domain/paint';
import { usePaintsStore } from '@/stores/paints';

const { t } = useI18n();
const router = useRouter();
const paintsStore = usePaintsStore();
const statuses = PAINT_STATUSES;
const filtersOpen = ref(false);
const addOpen = ref(false);
const collapsed = reactive<Partial<Record<PaintStatus, boolean>>>({});

const groups = computed(() => groupUserPaintsByStatus(paintsStore.visiblePaints));
const showSkeleton = computed(
  () => paintsStore.loading && paintsStore.paints.length === 0,
);
const filtersActive = computed(() => hasActivePaintFilters(paintsStore.filters));
const countLabel = computed(() => {
  if (showSkeleton.value) {
    return '';
  }
  const count = paintsStore.paints.length;
  return count === 1 ? t('paints.countOne') : t('paints.countMany', { count });
});

const addButtons = computed(() => [
  {
    text: t('paints.addManual'),
    handler: () => {
      void router.push('/tabs/paints/new');
    },
  },
  {
    text: t('paints.addFromCatalog'),
    handler: () => {
      void router.push('/tabs/paints/catalog');
    },
  },
  {
    text: t('common.cancel'),
    role: 'cancel' as const,
  },
]);

onIonViewWillEnter(() => {
  void paintsStore.refresh();
});

function subtitleFor(paint: UserPaint): string {
  return [paintBrandLabel(paint), paintReferenceLabel(paint)].filter(Boolean).join(' · ')
    || t(`paintStatus.${paint.status}`);
}

function toggleGroup(status: PaintStatus): void {
  collapsed[status] = !collapsed[status];
}

function onSearch(event: Event): void {
  paintsStore.setFilters({ query: (event.target as HTMLInputElement).value });
}

function onStatus(event: CustomEvent<{ value?: string }>): void {
  const value = event.detail.value ?? 'all';
  paintsStore.setFilters({ status: value === 'all' || !isPaintStatus(value) ? 'all' : value });
}

function resetFilters(): void {
  paintsStore.setFilters({ status: 'all' });
}
</script>
