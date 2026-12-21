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
      <img v-if="imageUrl" class="ml-detail-hero" :src="imageUrl" :alt="pageTitle">
      <div v-else class="ml-detail-hero ml-detail-hero-empty">{{ t('item.noImage') }}</div>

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
        :busy="busy"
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
        @notes-input="onNotesInput"
      />

      <p v-if="message && tab !== 'miniature'" class="ml-note">{{ message }}</p>

      <MiniatureSheetPanel
        v-if="tab === 'sheet'"
        :sheet="catalogSheet"
        :custom-rulesheet-url="rulesheetUrl"
        :custom-rulesheet-is-image="rulesheetIsImage"
      />
    </template>
    </LoadFade>

    <SchemeChoiceModal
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
      :open="schemeEditOpen"
      :busy="busy"
      :title="schemeEditTitle"
      :scheme-name="schemeName"
      :scheme-summary="schemeSummary"
      :zone-name="zoneName"
      :recipe="recipe"
      :paints="paintsStore.paints"
      :catalog="paintsStore.catalog"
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
import { computed, ref } from 'vue';
import { useI18n } from 'vue-i18n';
import { useRoute, useRouter } from 'vue-router';

import AiConsultModal from '@/components/AiConsultModal.vue';
import AppPage from '@/components/AppPage.vue';
import EmptyState from '@/components/EmptyState.vue';
import LoadFade from '@/components/LoadFade.vue';
import LoadingSkeleton from '@/components/LoadingSkeleton.vue';
import MiniatureDetailFields from '@/components/MiniatureDetailFields.vue';
import MiniatureSchemePanel from '@/components/MiniatureSchemePanel.vue';
import MiniatureSheetPanel from '@/components/MiniatureSheetPanel.vue';
import SchemeChoiceModal from '@/components/SchemeChoiceModal.vue';
import SchemeEditModal from '@/components/SchemeEditModal.vue';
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
import { getCatalogSheet } from '@/services/catalogSheetService';
import {
  listCatalogAssets,
  resolveCatalogImageUrl,
  type CatalogAsset,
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
const catalogAssets = ref<CatalogAsset[]>([]);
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
  ...paintsStore.catalog.map((paint) => ({
    id: paint.id,
    name: paint.name,
    brand: paint.brandName,
    hexApprox: paint.hexApprox,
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

onIonViewWillEnter(() => {
  void load();
});

onIonViewWillLeave(() => {
  void flushSave();
});

async function load(): Promise<void> {
  const id = String(route.params.id ?? '');
  if (item.value?.id !== id) {
    loading.value = true;
    item.value = null;
  }
  message.value = null;
  try {
    await Promise.all([projectsStore.refresh(), paintsStore.refresh()]);
    item.value = await collectionStore.loadItem(id);
    if (!item.value) {
      return;
    }
    status.value = item.value.status;
    notes.value = item.value.notes ?? '';
    projectId.value = item.value.projectId ?? '';
    scheme.value = item.value.customScheme ?? '';
    imageUrl.value = item.value.customImagePath
      ? await createPrivateSignedUrl(item.value.customImagePath)
      : null;
    rulesheetPath.value = item.value.customRulesheetPath ?? '';
    rulesheetUrl.value = item.value.customRulesheetPath
      ? await createPrivateSignedUrl(item.value.customRulesheetPath)
      : null;
    catalogAssets.value = item.value.catalogMiniatureId
      ? await listCatalogAssets(item.value.catalogMiniatureId)
      : [];
    catalogSheet.value = item.value.catalogMiniatureId
      ? await getCatalogSheet(item.value.catalogMiniatureId)
      : null;
    if (!imageUrl.value) {
      imageUrl.value = await resolveCatalogImageUrl(catalogAssets.value);
    }
    await loadSchemes(id);
  } catch (error) {
    message.value = error instanceof Error ? error.message : t('collection.loadError');
  } finally {
    loading.value = false;
  }

  await applySchemeDeepLink();
}

function onNotesInput(event: Event): void {
  notes.value = (event.target as HTMLTextAreaElement).value;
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
