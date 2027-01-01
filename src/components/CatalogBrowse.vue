<template>
  <EmptyState
    v-if="!collectionStore.configured"
    :title="t('explore.title')"
    :body="t('collection.supabaseMissing')"
  />
  <template v-else>
    <SearchFilterBar
      :model-value="query"
      :placeholder="t('explore.searchPlaceholder')"
      :filter-label="t('collection.filters')"
      :filters-active="filtersActive"
      @update:model-value="query = $event"
      @open-filters="filtersOpen = true"
    />

    <p v-if="catalogError" class="ml-note">{{ catalogError }}</p>
    <p v-else-if="collectionStore.errorMessage" class="ml-note">{{ collectionStore.errorMessage }}</p>

    <LoadFade :pending="showSkeleton">
      <template #pending>
        <LoadingSkeleton variant="catalog" />
      </template>

    <EmptyState
      v-if="entries.length === 0 && !query.trim() && !filtersActive"
      :show-chip="false"
      :title="t('explore.emptyTitle')"
      :body="t('explore.emptyBody')"
    />

    <EmptyState
      v-else-if="entries.length === 0"
      :show-chip="false"
      :title="t('explore.emptyFilteredTitle')"
      :body="t('explore.emptyFilteredBody')"
    />

    <div v-if="shownCatalog.length" class="ml-catalog-list">
    <ItemCard
      v-for="entry in shownCatalog"
      :key="entry.id"
      :title="displayName(entry)"
      :subtitle="subtitleFor(entry)"
      :to="detailPath(entry.id)"
      :image-src="imageUrls[entry.id]"
      @visible="prefetchNext(entry.id)"
      :fallback="t('collection.catalogBadge')"
      :trailing="mode === 'add' ? 'add' : 'chevron'"
      :action-label="t('catalogAdd.add')"
      :action-disabled="busyId === entry.id"
      @action="$emit('add', entry)"
    />
    </div>

    <LoadMore
      v-if="hasMore"
      :label="t('explore.loadMore')"
      :disabled="loading"
      @click="showMore"
    />
    </LoadFade>
  </template>

  <FilterSheetModal
    :open="filtersOpen"
    :title="t('collection.filters')"
    :close-label="t('common.close')"
    :clear-label="t('collection.clearFilters')"
    @close="filtersOpen = false"
    @clear="resetFilters"
  >
    <FilterSelect
      :label="t('collection.game')"
      :model-value="game"
      :options="gameFilterOptions"
      @update:model-value="onGame"
    />
    <FilterSelect
      :label="t('collection.faction')"
      :model-value="faction"
      :options="factionFilterOptions"
      @update:model-value="onFaction"
    />
  </FilterSheetModal>
</template>

<script setup lang="ts">
import { computed, onMounted, onUnmounted, ref, watch } from 'vue';
import { useI18n } from 'vue-i18n';

import EmptyState from '@/components/EmptyState.vue';
import FilterSelect, { type FilterSelectOption } from '@/components/FilterSelect.vue';
import FilterSheetModal from '@/components/FilterSheetModal.vue';
import ItemCard from '@/components/ItemCard.vue';
import LoadFade from '@/components/LoadFade.vue';
import LoadMore from '@/components/LoadMore.vue';
import LoadingSkeleton from '@/components/LoadingSkeleton.vue';
import SearchFilterBar from '@/components/SearchFilterBar.vue';
import {
  catalogDisplayName,
  catalogSubtitle,
  DEFAULT_CATALOG_MINIATURE_FILTERS,
  hasActiveCatalogFilters,
} from '@/domain/catalog';
import { listCatalogPage, listCatalogImageUrls, type CatalogPage, type CatalogMiniatureOption } from '@/services/catalogLookupService';
import { rememberCatalogEntries, rememberCatalogImages } from '@/services/catalogEntities';
import { cacheScope, CATALOG_TTL, fetchCached, readSnapshot } from '@/services/dataCache';
import { useAppStore } from '@/stores/app';
import { useCollectionStore } from '@/stores/collection';

const props = withDefaults(
  defineProps<{
    mode?: 'explore' | 'add';
    busyId?: string | null;
  }>(),
  {
    mode: 'explore',
    busyId: null,
  },
);

const emit = defineEmits<{
  add: [entry: CatalogMiniatureOption];
  count: [total: number];
}>();

const { t } = useI18n();
const appStore = useAppStore();
const collectionStore = useCollectionStore();
const locale = computed(() => appStore.locale);
const query = ref(DEFAULT_CATALOG_MINIATURE_FILTERS.query);
const game = ref(DEFAULT_CATALOG_MINIATURE_FILTERS.game);
const faction = ref(DEFAULT_CATALOG_MINIATURE_FILTERS.faction);
const filtersOpen = ref(false);

const filtersActive = computed(() =>
  hasActiveCatalogFilters({ query: query.value, game: game.value, faction: faction.value }),
);
const visibleFactions = computed(() =>
  collectionStore.factions.filter((entry) => game.value === 'all' || entry.gameId === game.value),
);
const gameFilterOptions = computed<FilterSelectOption[]>(() => [
  { value: 'all', label: t('common.all') },
  ...collectionStore.games.map((entry) => ({
    value: entry.id,
    label: locale.value === 'en' ? entry.nameEn : entry.nameEs,
  })),
]);
const factionFilterOptions = computed<FilterSelectOption[]>(() => [
  { value: 'all', label: t('common.all') },
  ...visibleFactions.value.map((entry) => ({
    value: entry.id,
    label: locale.value === 'en' ? entry.nameEn : (entry.nameEs || entry.nameEn),
  })),
]);
const entries = ref<CatalogMiniatureOption[]>([]);
const imageUrls = ref<Record<string, string>>({});
const total = ref(0);
const loading = ref(false);
const catalogError = ref<string | null>(null);
const shownCatalog = computed(() => entries.value);
const hasMore = computed(() => entries.value.length < total.value);
const showSkeleton = computed(() => loading.value && !entries.value.length);
const ownedCounts = computed(() => {
  const counts = new Map<string, number>();
  for (const item of collectionStore.items) {
    if (item.catalogMiniatureId) counts.set(item.catalogMiniatureId, (counts.get(item.catalogMiniatureId) ?? 0) + 1);
  }
  return counts;
});
let generation = 0;
let timer: ReturnType<typeof setTimeout> | null = null;
let currentKey = '';
let imagesAt = 0;

const filters = () => ({ query: query.value.trim(), game: game.value, faction: faction.value });
const pageKey = (offset: number) => 'miniatures:' + JSON.stringify(filters()) + ':' + offset;

function applyPage(page: CatalogPage, offset: number, at = Date.now()): void {
  rememberCatalogEntries(page.entries, at);
  entries.value = offset ? [...entries.value.slice(0, offset), ...page.entries] : page.entries;
  total.value = page.total;
  emit('count', page.total);
}

async function loadImages(ids: string[], epoch: number): Promise<void> {
  try {
    const urls = await listCatalogImageUrls(ids);
    if (generation === epoch) { rememberCatalogImages(urls); imageUrls.value = { ...imageUrls.value, ...urls }; }
  } catch { /* Missing images must not block browsing. */ }
}

async function loadPage(offset: number): Promise<void> {
  if (!cacheScope.value) return;
  const epoch = generation;
  const key = pageKey(offset);
  const input = filters();
  loading.value = true;
  catalogError.value = null;
  try {
    const saved = readSnapshot<CatalogPage>(key);
    if (saved) {
      applyPage(saved.value, offset, saved.at);
      void loadImages(saved.value.entries.map((entry) => entry.id), epoch);
    }
    const page = await fetchCached(key, CATALOG_TTL, () => listCatalogPage(input, offset));
    if (generation !== epoch) return;
    applyPage(page, offset, readSnapshot<CatalogPage>(key)?.at);
    if (!saved || saved.value !== page) void loadImages(page.entries.map((entry) => entry.id), epoch);
    imagesAt = Date.now();
  } catch (error) {
    if (generation === epoch) catalogError.value = error instanceof Error ? error.message : String(error);
  } finally {
    if (generation === epoch) loading.value = false;
  }
}

function refresh(): void {
  if (!collectionStore.configured || !cacheScope.value) return;
  void collectionStore.refreshItems();
  void collectionStore.refreshLookups();
  const key = pageKey(0);
  if (currentKey === key && entries.value.length && !catalogError.value) {
    const saved = readSnapshot<CatalogPage>(key);
    if (saved && Date.now() - saved.at < CATALOG_TTL) {
      if (Date.now() - imagesAt >= 5 * 60_000) {
        imageUrls.value = {};
        void loadImages(entries.value.map((entry) => entry.id), generation);
        imagesAt = Date.now();
      }
      return;
    }
  }
  if (currentKey === key && loading.value) return;
  generation++;
  currentKey = key;
  imageUrls.value = {};
  void loadPage(0);
}
function prefetchNext(id: string): void {
  if (loading.value || !hasMore.value || entries.value.at(-1)?.id !== id) return;
  const offset = entries.value.length;
  const input = filters();
  void fetchCached(pageKey(offset), CATALOG_TTL, () => listCatalogPage(input, offset)).catch(() => undefined);
}
function showMore(): void {
  if (!loading.value && hasMore.value) void loadPage(entries.value.length);
}
watch([query, game, faction], () => {
  generation++;
  entries.value = [];
  imageUrls.value = {};
  total.value = 0;
  emit('count', 0);
  loading.value = true;
  currentKey = '';
  if (timer) clearTimeout(timer);
  timer = setTimeout(() => { loading.value = false; refresh(); }, 250);
});
watch(cacheScope, () => {
  generation++;
  if (timer) clearTimeout(timer);
  entries.value = [];
  imageUrls.value = {};
  total.value = 0;
  currentKey = '';
  loading.value = false;
  catalogError.value = null;
  emit('count', 0);
  refresh();
}, { flush: 'sync' });
onMounted(refresh);
onUnmounted(() => { generation++; if (timer) clearTimeout(timer); });
defineExpose({ refresh });

function displayName(entry: CatalogMiniatureOption): string {
  return catalogDisplayName(entry, locale.value);
}

function subtitleFor(entry: CatalogMiniatureOption): string {
  const owned = ownedCounts.value.get(entry.id) ?? 0;
  const subtitle = catalogSubtitle(entry, locale.value);
  if (owned === 0) {
    return subtitle;
  }
  const ownedLabel = owned === 1 ? t('explore.inCollectionOne') : t('explore.inCollectionMany', { count: owned });
  return subtitle ? `${subtitle} · ${ownedLabel}` : ownedLabel;
}

function detailPath(id: string): string {
  return props.mode === 'add' ? `/tabs/collection/catalog/${id}` : `/tabs/explore/${id}`;
}

function onGame(value: string): void {
  game.value = value || 'all';
  faction.value = 'all';
}

function onFaction(value: string): void {
  faction.value = value || 'all';
}

function resetFilters(): void {
  game.value = 'all';
  faction.value = 'all';
}
</script>
