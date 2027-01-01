<template>
  <AppPage :title="pageTitle" show-back>
    <template v-if="item" #actions>
      <button
        class="ml-more-button"
        type="button"
        :aria-label="t('item.more')"
        @click="moreOpen = true"
      >
        <ion-icon :icon="ellipsisVerticalOutline" />
      </button>
    </template>
    <EmptyState
      v-if="!collectionStore.configured"
      :title="t('item.title')"
      :body="t('collection.supabaseMissing')"
    />
    <LoadFade v-else :pending="loading && !item">
      <template #pending>
        <LoadingSkeleton variant="detail" />
      </template>
    <EmptyState
      v-if="!item"
      :show-chip="false"
      :title="t('item.missing')"
      :body="t('collection.emptyBody')"
    />
    <template v-else>
      <DetailHero
        :src="imageUrl"
        :alt="pageTitle"
        :empty-label="imageLoading ? t('common.loading') : t('item.noImage')"
      />

      <div class="ml-segment" role="tablist">
        <button
          v-for="entry in tabs"
          :key="entry"
          type="button"
          role="tab"
          :aria-selected="tab === entry"
          :class="{ 'is-active': tab === entry }"
          @click="tab = entry"
        >
          {{ t(`item.tab.${entry}`) }}
        </button>
      </div>

      <MiniatureSchemePanel
        v-if="tab === 'scheme'"
        :schemes="schemes"
        :scheme="activeScheme"
        :preview-url="schemePreviewUrl"
        :recipe="recipe"
        :missing="missing"
        :legacy-scheme="scheme"
        :busy="busy || loading || recipeLoading"
        :schemes-loading="schemesLoading"
        :recipe-loading="recipeLoading"
        :error="schemeError"
        @create="onCreateScheme"
        @generate="onGenerate"
        @select="onSelectScheme"
        @more="schemeMoreOpen = true"
        @consult="openConsult"
      />

      <MiniatureDetailFields
        v-else-if="tab === 'miniature'"
        :name="pageTitle"
        :status="status"
        :project-name="selectedProjectName"
        :notes="notes"
        :message="message"
        @open-status="statusOpen = true"
        @open-project="projectOpen = true"
        @update:notes="onNotesChange"
      />

      <p v-if="message && tab !== 'miniature'" class="ml-note">{{ message }}</p>

      <MiniatureSheetPanel
        v-if="tab === 'sheet'"
        :sheet="catalogSheet"
        :custom-rulesheet-url="rulesheetUrl"
        :custom-rulesheet-is-image="rulesheetIsImage"
        :pending="sheetLoading"
        :error="sheetError"
      />
    </template>
    </LoadFade>

    <SchemeChoiceModal
      v-if="choiceMounted"
      :open="choiceOpen"
      :loading="choiceLoading"
      :busy="busy"
      :error="choiceError"
      :image-url="imageUrl"
      :options="choiceOptions"
      :color-sources="colorSources"
      @close="closeChoice"
      @select="onSelectGenerated"
    />

    <SchemeEditModal
      v-if="editMounted"
      :open="schemeEditOpen"
      :busy="busy"
      :title="schemeEditTitle"
      :scheme-name="schemeName"
      :scheme-summary="schemeSummary"
      :zone-name="zoneName"
      :recipe="recipe"
      :paints="paintsStore.paints"
      :message="message"
      @close="schemeEditOpen = false"
      @save-scheme="onSaveScheme"
      @add-zone="onAddZone"
      @add-step="onAddStep"
      @add-paint="onAddPaint"
      @rename-zone="onRenameZone"
      @delete-zone="onDeleteZone"
      @reorder-zones="onReorderZones"
      @rename-step="onRenameStep"
      @delete-step="onDeleteStep"
      @reorder-steps="onReorderSteps"
      @update-paint-parts="onUpdatePaintParts"
      @delete-paint="onDeletePaint"
      @update:scheme-name="schemeName = $event"
      @update:scheme-summary="schemeSummary = $event"
      @update:zone-name="zoneName = $event"
      @clear-message="clearMessage"
    />

    <AiConsultModal
      v-if="consultMounted"
      :open="consultOpen"
      :busy="busy"
      :prompt="aiPrompt"
      :message="aiMessage"
      :messages="aiMessages"
      @close="consultOpen = false"
      @submit="onConsult"
      @update:prompt="aiPrompt = $event"
    />

    <ion-action-sheet
      :is-open="statusOpen"
      :header="t('collection.status')"
      :buttons="statusButtons"
      @did-dismiss="statusOpen = false"
    />
    <ion-action-sheet
      :is-open="projectOpen"
      :header="t('item.project')"
      :buttons="projectButtons"
      @did-dismiss="projectOpen = false"
    />

    <ion-action-sheet
      :is-open="moreOpen"
      :header="pageTitle"
      :buttons="moreButtons"
      @did-dismiss="moreOpen = false"
    />

    <ion-action-sheet
      :is-open="schemeMoreOpen"
      :header="activeScheme?.name || t('item.tab.scheme')"
      :buttons="schemeMoreButtons"
      @did-dismiss="schemeMoreOpen = false"
    />

    <ion-alert
      :is-open="confirmDelete"
      :header="t('common.delete')"
      :message="t('item.deleteConfirm')"
      :buttons="deleteButtons"
      @did-dismiss="confirmDelete = false"
    />

    <ion-alert
      :is-open="confirmDeleteScheme"
      :header="t('common.delete')"
      :message="t('scheme.deleteConfirm')"
      :buttons="deleteSchemeButtons"
      @did-dismiss="confirmDeleteScheme = false"
    />
  </AppPage>
</template>

<script setup lang="ts">
import {
  IonActionSheet,
  IonAlert,
  IonIcon,
  onIonViewWillEnter,
  onIonViewWillLeave,
} from '@ionic/vue';
import { ellipsisVerticalOutline } from 'ionicons/icons';
import { computed, ref, watch, defineAsyncComponent } from 'vue';
import { useI18n } from 'vue-i18n';
import { useRoute, useRouter } from 'vue-router';

const AiConsultModal = defineAsyncComponent(() => import('@/components/AiConsultModal.vue'));
import AppPage from '@/components/AppPage.vue';
import DetailHero from '@/components/DetailHero.vue';
import EmptyState from '@/components/EmptyState.vue';
import LoadFade from '@/components/LoadFade.vue';
import LoadingSkeleton from '@/components/LoadingSkeleton.vue';
import MiniatureDetailFields from '@/components/MiniatureDetailFields.vue';
import MiniatureSchemePanel from '@/components/MiniatureSchemePanel.vue';
import MiniatureSheetPanel from '@/components/MiniatureSheetPanel.vue';
const SchemeChoiceModal = defineAsyncComponent(() => import('@/components/SchemeChoiceModal.vue'));
const SchemeEditModal = defineAsyncComponent(() => import('@/components/SchemeEditModal.vue'));
import { useMiniatureSchemes } from '@/composables/useMiniatureSchemes';
import {
  COLLECTION_STATUSES,
  collectionDisplayName,
  type CollectionItem,
  type CollectionStatus,
} from '@/domain/collection';
import { isImagePath, isPdfPath } from '@/domain/mediaPaths';
import type { PaintColorSource } from '@/domain/scheme';
import type { CatalogSheet } from '@/domain/catalogSheet';
import { paintDisplayName, paintHex } from '@/domain/paint';
import { cachedCatalogAssets, peekCatalogImage, preloadImage } from '@/services/catalogEntities';
import { getCatalogSheet } from '@/services/catalogSheetService';
import {
  resolveCatalogImageUrl,
} from '@/services/collectionService';
import { createPrivateSignedUrl } from '@/services/storageService';
import { useAppStore } from '@/stores/app';
import { useCollectionStore } from '@/stores/collection';
import { usePaintsStore } from '@/stores/paints';
import { useProjectsStore } from '@/stores/projects';

const { t } = useI18n();
const route = useRoute();
const router = useRouter();
const appStore = useAppStore();
const collectionStore = useCollectionStore();
const projectsStore = useProjectsStore();
const paintsStore = usePaintsStore();
const statuses = COLLECTION_STATUSES;
const tabs = ['scheme', 'miniature', 'sheet'] as const;
type DetailTab = (typeof tabs)[number];

const loading = ref(true);
const busy = ref(false);
const item = ref<CollectionItem | null>(null);
const imageUrl = ref<string | null>(null);
const rulesheetUrl = ref<string | null>(null);
const rulesheetPath = ref('');
const sheetLoading = ref(false);
const sheetError = ref<string | null>(null);
const schemeError = ref<string | null>(null);
const imageLoading = ref(false);
let epoch = 0;
let sheetEpoch = -1;
let schemeEpoch = -1;
let editRevision = 0;
const catalogSheet = ref<CatalogSheet | null>(null);
const status = ref<CollectionStatus>('unassembled');
const notes = ref('');
const projectId = ref('');
const scheme = ref('');
const message = ref<string | null>(null);
const confirmDelete = ref(false);
const moreOpen = ref(false);
const statusOpen = ref(false);
const projectOpen = ref(false);
let notesTimer: ReturnType<typeof setTimeout> | null = null;
const tab = ref<DetailTab>('scheme');

const pageTitle = computed(() =>
  item.value ? collectionDisplayName(item.value, appStore.locale) : t('item.title'),
);
const rulesheetIsImage = computed(() => isImagePath(rulesheetPath.value) && !isPdfPath(rulesheetPath.value));
const colorSources = computed<PaintColorSource[]>(() => [
  ...paintsStore.paints.map((paint) => ({
    paintId: paint.paintId,
    label: paintDisplayName(paint),
    brand: paint.catalogBrand || paint.manualBrand,
    hex: paintHex(paint),
  })),
]);
const selectedProjectName = computed(() =>
  projectsStore.projects.find((project) => project.id === projectId.value)?.name
    || t('collection.noProject'),
);
const statusButtons = computed(() => [
  ...statuses.map((entry) => ({
    text: t(`status.${entry}`),
    handler: () => {
      status.value = entry;
      void saveNow();
    },
  })),
  { text: t('common.cancel'), role: 'cancel' as const },
]);
const projectButtons = computed(() => [
  {
    text: t('collection.noProject'),
    handler: () => {
      projectId.value = '';
      void saveNow();
    },
  },
  ...projectsStore.projects.map((project) => ({
    text: project.name,
    handler: () => {
      projectId.value = project.id;
      void saveNow();
    },
  })),
  { text: t('common.cancel'), role: 'cancel' as const },
]);
const moreButtons = computed(() => [
  {
    text: t('common.delete'),
    role: 'destructive' as const,
    handler: () => {
      confirmDelete.value = true;
    },
  },
  {
    text: t('common.cancel'),
    role: 'cancel' as const,
  },
]);
const deleteButtons = computed(() => [
  { text: t('common.cancel'), role: 'cancel' },
  {
    text: t('common.delete'),
    role: 'destructive',
    handler: () => {
      void onDelete();
    },
  },
]);

const {
  schemes,
  activeScheme,
  recipe,
  schemePreviewUrl,
  schemeEditOpen,
  schemeEditTitle,
  schemeName,
  schemeSummary,
  zoneName,
  confirmDeleteScheme,
  schemeMoreOpen,
  schemeMoreButtons,
  deleteSchemeButtons,
  choiceOpen,
  choiceLoading,
  choiceError,
  choiceOptions,
  consultOpen,
  aiPrompt,
  aiMessage,
  aiMessages,
  missing,
  loadSchemes,
  resetSchemes,
  schemesLoading,
  recipeLoading,
  applySchemeDeepLink,
  onCreateScheme,
  onSelectScheme,
  onSaveScheme,
  onAddZone,
  onAddStep,
  onAddPaint,
  onRenameZone,
  onDeleteZone,
  onReorderZones,
  onRenameStep,
  onDeleteStep,
  onReorderSteps,
  onUpdatePaintParts,
  onDeletePaint,
  closeChoice,
  onGenerate,
  onSelectGenerated,
  openConsult,
  onConsult,
  clearMessage,
} = useMiniatureSchemes({
  item,
  pageTitle,
  colorSources,
  message,
  busy,
  tab,
  route,
  router,
});

const choiceMounted = ref(false);
const editMounted = ref(false);
const consultMounted = ref(false);
watch(choiceOpen, (open) => { if (open) choiceMounted.value = true; });
watch(schemeEditOpen, (open) => { if (open) editMounted.value = true; });
watch(consultOpen, (open) => { if (open) consultMounted.value = true; });

onIonViewWillEnter(() => {
  void load();
});

onIonViewWillLeave(() => {
  void flushSave();
});

function applyItem(current: CollectionItem): void {
  item.value = current;
  status.value = current.status;
  notes.value = current.notes ?? '';
  projectId.value = current.projectId ?? '';
  scheme.value = current.customScheme ?? '';
  rulesheetPath.value = current.customRulesheetPath ?? '';
  loading.value = false;
}

function valid(id: string, version: number): boolean {
  return epoch === version && String(route.params.id ?? '') === id && item.value?.id === id;
}

function startSections(current: CollectionItem, version: number): void {
  const id = current.id;
  const alive = () => valid(id, version);
  if (tab.value === 'scheme' && schemeEpoch !== version) {
    schemeEpoch = version;
    schemeError.value = null;
    void paintsStore.refresh();
    void loadSchemes(id).then(() => { if (alive()) return applySchemeDeepLink(); })
      .catch((error) => { if (alive()) schemeError.value = String(error.message ?? error); });
  }
  if (tab.value === 'miniature') void projectsStore.refreshProjects();
  if (tab.value === 'sheet' && sheetEpoch !== version) {
    sheetEpoch = version;
    sheetLoading.value = true;
    sheetError.value = null;
    const assets = current.catalogMiniatureId ? cachedCatalogAssets(current.catalogMiniatureId) : Promise.resolve([]);
    void Promise.allSettled([
      current.customRulesheetPath ? createPrivateSignedUrl(current.customRulesheetPath).then((url) => { if (alive()) rulesheetUrl.value = url; }) : Promise.resolve(),
      current.catalogMiniatureId ? getCatalogSheet(current.catalogMiniatureId, assets, (sheet) => { if (alive()) catalogSheet.value = sheet; }).then((sheet) => { if (alive()) catalogSheet.value = sheet; }) : Promise.resolve(),
    ]).then((results) => {
      if (!alive()) return;
      sheetLoading.value = false;
      if (results.some((result) => result.status === 'rejected')) sheetError.value = t('collection.loadError');
    });
  }
}
watch(tab, () => { if (item.value && valid(item.value.id, epoch)) startSections(item.value, epoch); });

async function load(): Promise<void> {
  const id = String(route.params.id ?? '');
  const version = ++epoch;
  if (item.value?.id !== id) {
    item.value = null;
    imageUrl.value = null;
    rulesheetUrl.value = null;
    catalogSheet.value = null;
    resetSchemes();
  }
  message.value = null;
  const cached = collectionStore.peekItem(id);
  imageLoading.value = true;
  if (cached && (!item.value || (!busy.value && item.value.status === status.value && (item.value.notes ?? '') === notes.value && (item.value.projectId ?? '') === projectId.value))) applyItem(cached);
  loading.value = !item.value;
  imageUrl.value ||= collectionStore.imageUrls[id] || (cached?.catalogMiniatureId && peekCatalogImage(cached.catalogMiniatureId)) || null;
  const revision = editRevision;
  const originalItem = item.value;
  const clean = !originalItem || (originalItem.status === status.value && (originalItem.notes ?? '') === notes.value && (originalItem.projectId ?? '') === projectId.value);
  if (item.value) startSections(item.value, version);
  try {
    const nextItem = await collectionStore.loadItem(id);
    if (version !== epoch || String(route.params.id ?? '') !== id) return;
    if (!nextItem) { item.value = null; return; }
    if (editRevision === revision && clean && !busy.value) applyItem(nextItem);
    startSections(nextItem, version);
    imageLoading.value = true;
    const current = nextItem;
    void (async () => {
      try {
        const custom = current.customImagePath ? await createPrivateSignedUrl(current.customImagePath) : null;
        const url = custom || (current.catalogMiniatureId ? await resolveCatalogImageUrl(await cachedCatalogAssets(current.catalogMiniatureId)) : null);
        if (url && await preloadImage(url) && valid(id, version)) imageUrl.value = url;
      } catch { /* Keep the thumbnail if the full image fails. */ }
      finally { if (valid(id, version)) imageLoading.value = false; }
    })();
  } catch (error) {
    if (version === epoch) message.value = error instanceof Error ? error.message : t('collection.loadError');
  } finally {
    if (version === epoch) loading.value = false;
  }
}

function onNotesChange(value: string): void {
  editRevision++;
  notes.value = value;
  if (notesTimer) {
    clearTimeout(notesTimer);
  }
  notesTimer = setTimeout(() => {
    void saveNow();
  }, 400);
}

async function flushSave(): Promise<void> {
  if (notesTimer) {
    clearTimeout(notesTimer);
    notesTimer = null;
  }
  await saveNow();
}

/** Autosaves status, notes, and project when they differ from the loaded miniature. */
async function saveNow(): Promise<void> {
  if (!item.value || loading.value) {
    return;
  }
  const unchanged =
    item.value.status === status.value
    && (item.value.notes ?? '') === notes.value
    && (item.value.projectId ?? '') === projectId.value;
  if (unchanged) {
    return;
  }
  editRevision++;
  busy.value = true;
  message.value = null;
  try {
    item.value = await collectionStore.saveItem(item.value.id, {
      status: status.value,
      notes: notes.value,
      projectId: projectId.value || null,
    });
  } catch (error) {
    message.value = error instanceof Error ? error.message : t('collection.loadError');
  } finally {
    busy.value = false;
  }
}

async function onDelete(): Promise<void> {
  if (!item.value) {
    return;
  }
  await collectionStore.removeItem(item.value.id);
  await router.replace('/tabs/collection');
}
</script>
