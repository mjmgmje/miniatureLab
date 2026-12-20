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

      <section v-else-if="tab === 'miniature'" class="ml-paint-edit">
        <label class="ml-paint-field">
          <span>{{ t('item.name') }}</span>
          <input :value="pageTitle" type="text" readonly>
        </label>
        <div class="ml-paint-field">
          <span>{{ t('collection.status') }}</span>
          <button class="ml-paint-status-field" type="button" @click="statusOpen = true">
            <span class="ml-status-dot" :data-status="status" />
            <span>{{ t(`status.${status}`) }}</span>
            <ion-icon :icon="chevronDownOutline" aria-hidden="true" />
          </button>
        </div>
        <div class="ml-paint-field">
          <span>{{ t('item.project') }}</span>
          <button class="ml-paint-status-field" type="button" @click="projectOpen = true">
            <span>{{ selectedProjectName }}</span>
            <ion-icon :icon="chevronDownOutline" aria-hidden="true" />
          </button>
        </div>
        <label class="ml-paint-field">
          <span>{{ t('item.notes') }}</span>
          <textarea
            :value="notes"
            rows="4"
            :placeholder="t('item.notesPlaceholder')"
            @input="onNotesInput"
          />
        </label>
        <p v-if="message" class="ml-note">{{ message }}</p>
      </section>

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
    />

    <ion-modal :is-open="consultOpen" @did-dismiss="consultOpen = false">
      <ion-header>
        <ion-toolbar>
          <ion-title>{{ t('item.consultAi') }}</ion-title>
          <ion-buttons slot="end">
            <button class="ml-modal-close" type="button" @click="consultOpen = false">
              {{ t('common.close') }}
            </button>
          </ion-buttons>
        </ion-toolbar>
      </ion-header>
      <ion-content>
        <div class="ml-filter-sheet">
          <article v-for="entry in aiMessages" :key="entry.id" class="ml-surface ion-padding">
            <p class="ml-muted">{{ entry.role === 'user' ? t('item.aiYou') : t('item.aiAssistant') }}</p>
            <p class="ml-note">{{ entry.content }}</p>
          </article>
          <label class="ml-paint-field">
            <span>{{ t('item.aiPrompt') }}</span>
            <textarea v-model="aiPrompt" rows="4" />
          </label>
          <button class="ml-btn-primary" type="button" :disabled="busy" @click="onConsult">
            {{ t('item.consultAi') }}
          </button>
          <p v-if="aiMessage" class="ml-note">{{ aiMessage }}</p>
        </div>
      </ion-content>
    </ion-modal>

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
      :message="t('lab.deleteConfirm')"
      :buttons="deleteSchemeButtons"
      @did-dismiss="confirmDeleteScheme = false"
    />
  </AppPage>
</template>

<script setup lang="ts">
import {
  IonActionSheet,
  IonAlert,
  IonButtons,
  IonContent,
  IonHeader,
  IonIcon,
  IonModal,
  IonTitle,
  IonToolbar,
  onIonViewWillEnter,
  onIonViewWillLeave,
} from '@ionic/vue';
import { chevronDownOutline, ellipsisVerticalOutline } from 'ionicons/icons';
import { computed, ref } from 'vue';
import { useI18n } from 'vue-i18n';
import { useRoute, useRouter } from 'vue-router';

import AppPage from '@/components/AppPage.vue';
import EmptyState from '@/components/EmptyState.vue';
import LoadFade from '@/components/LoadFade.vue';
import LoadingSkeleton from '@/components/LoadingSkeleton.vue';
import MiniatureSchemePanel from '@/components/MiniatureSchemePanel.vue';
import MiniatureSheetPanel from '@/components/MiniatureSheetPanel.vue';
import SchemeChoiceModal from '@/components/SchemeChoiceModal.vue';
import SchemeEditModal from '@/components/SchemeEditModal.vue';
import {
  COLLECTION_STATUSES,
  collectionDisplayName,
  type CollectionItem,
  type CollectionStatus,
} from '@/domain/collection';
import {
  applyResolvedPaintColors,
  isImagePath,
  isPdfPath,
  missingPaintEntries,
  sortSchemesForChoice,
  validateSchemeName,
  type PaintColorSource,
  type PaintingRecipe,
  type PaintingScheme,
} from '@/domain/lab';
import { parseGeneratedSchemeOptions, type GeneratedSchemeOption } from '@/domain/aiScheme';
import type { CatalogSheet } from '@/domain/catalogSheet';
import { paintDisplayName, paintHex } from '@/domain/paint';
import { AiUnavailableError, listAiMessages, requestMiniatureAi, type AiMessage } from '@/services/aiService';
import { getCatalogSheet } from '@/services/catalogSheetService';
import {
  listCatalogAssets,
  resolveCatalogImageUrl,
  type CatalogAsset,
} from '@/services/collectionService';
import { createPrivateSignedUrl } from '@/services/storageService';
import { useAppStore } from '@/stores/app';
import { useCollectionStore } from '@/stores/collection';
import { useLabStore } from '@/stores/lab';
import { usePaintsStore } from '@/stores/paints';
import { useProjectsStore } from '@/stores/projects';

const { t } = useI18n();
const route = useRoute();
const router = useRouter();
const appStore = useAppStore();
const collectionStore = useCollectionStore();
const projectsStore = useProjectsStore();
const labStore = useLabStore();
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
const confirmDeleteScheme = ref(false);
const moreOpen = ref(false);
const schemeMoreOpen = ref(false);
const statusOpen = ref(false);
const projectOpen = ref(false);
let notesTimer: ReturnType<typeof setTimeout> | null = null;
const tab = ref<DetailTab>('scheme');
const schemes = ref<PaintingScheme[]>([]);
const activeSchemeId = ref('');
const recipe = ref<PaintingRecipe | null>(null);
const schemePreviewUrl = ref<string | null>(null);
const schemeEditOpen = ref(false);
const schemeEditTitle = ref('');
const openedSchemeActionForId = ref('');
const schemeName = ref('');
const schemeSummary = ref('');
const zoneName = ref('');
const choiceOpen = ref(false);
const choiceLoading = ref(false);
const choiceError = ref<string | null>(null);
const choiceOptions = ref<GeneratedSchemeOption[]>([]);
const consultOpen = ref(false);
const aiPrompt = ref('');
const aiMessage = ref<string | null>(null);
const aiMessages = ref<AiMessage[]>([]);

const pageTitle = computed(() =>
  item.value ? collectionDisplayName(item.value, appStore.locale) : t('item.title'),
);
const activeScheme = computed(
  () => schemes.value.find((entry) => entry.id === activeSchemeId.value) ?? schemes.value[0] ?? null,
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
const missing = computed(() => {
  if (!recipe.value) {
    return [];
  }
  const ownedIds = new Set(
    paintsStore.paints.map((paint) => paint.paintId).filter((id): id is string => Boolean(id)),
  );
  const ownedLabels = new Set(
    paintsStore.paints.map((paint) => paintDisplayName(paint).toLocaleLowerCase('es')),
  );
  return missingPaintEntries(recipe.value, ownedIds, ownedLabels);
});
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
const schemeMoreButtons = computed(() => [
  {
    text: t('item.edit'),
    handler: () => {
      openSchemeEdit(t('item.editScheme'));
    },
  },
  {
    text: t('common.delete'),
    role: 'destructive' as const,
    handler: () => {
      confirmDeleteScheme.value = true;
    },
  },
  {
    text: t('common.cancel'),
    role: 'cancel' as const,
  },
]);
const deleteSchemeButtons = computed(() => [
  { text: t('common.cancel'), role: 'cancel' },
  {
    text: t('common.delete'),
    role: 'destructive',
    handler: () => {
      void onDeleteScheme();
    },
  },
]);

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
    schemes.value = sortSchemesForChoice(await labStore.schemesFor(id));
    activeSchemeId.value = schemes.value[0]?.id ?? '';
    schemeName.value = schemes.value[0]?.name ?? '';
    schemeSummary.value = schemes.value[0]?.summary ?? '';
    await loadActiveRecipe();
  } catch (error) {
    message.value = error instanceof Error ? error.message : t('collection.loadError');
  } finally {
    loading.value = false;
  }

  if (item.value && openedSchemeActionForId.value !== item.value.id) {
    const createScheme = String(route.query.createScheme ?? '') === '1';
    const generateScheme = String(route.query.generateScheme ?? '') === '1';
    if (createScheme || generateScheme) {
      openedSchemeActionForId.value = item.value.id;
      await router.replace({ path: `/tabs/collection/${item.value.id}` });
      if (generateScheme) {
        await onGenerate();
      } else if (schemes.value.length === 0) {
        await onCreateScheme();
      } else {
        openSchemeEdit(t('lab.create'));
      }
    }
  }
}

async function loadActiveRecipe(): Promise<void> {
  const current = activeScheme.value;
  recipe.value = current?.recipeId ? await labStore.loadRecipe(current.recipeId) : null;
  schemeName.value = current?.name ?? '';
  schemeSummary.value = current?.summary ?? '';
  schemePreviewUrl.value = current?.previewPath
    ? await createPrivateSignedUrl(current.previewPath)
    : null;
  applyInventoryColors();
}

function applyInventoryColors(): void {
  if (!recipe.value) {
    return;
  }
  recipe.value = applyResolvedPaintColors(recipe.value, colorSources.value);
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

async function onCreateScheme(): Promise<void> {
  if (!item.value) {
    return;
  }
  busy.value = true;
  try {
    const created = await labStore.addScheme({
      userMiniatureId: item.value.id,
      kind: 'classic',
      name: pageTitle.value || t('item.tab.scheme'),
      description: '',
      style: '',
      difficulty: '',
    });
    await labStore.ensureRecipe(created);
    schemes.value = sortSchemesForChoice(await labStore.schemesFor(item.value.id));
    activeSchemeId.value = created.id;
    await loadActiveRecipe();
    openSchemeEdit(t('lab.create'));
  } catch (error) {
    message.value = error instanceof Error ? error.message : t('lab.loadError');
  } finally {
    busy.value = false;
  }
}

async function onSelectScheme(id: string): Promise<void> {
  activeSchemeId.value = id;
  await loadActiveRecipe();
}

function openSchemeEdit(title = t('item.editScheme')): void {
  schemeName.value = activeScheme.value?.name ?? '';
  schemeSummary.value = activeScheme.value?.summary ?? '';
  schemeEditTitle.value = title;
  message.value = null;
  schemeEditOpen.value = true;
}

async function onSaveScheme(): Promise<void> {
  if (!activeScheme.value) {
    return;
  }
  if (!validateSchemeName(schemeName.value)) {
    message.value = t('lab.nameRequired');
    return;
  }
  busy.value = true;
  try {
    const updated = await labStore.saveScheme(activeScheme.value.id, {
      name: schemeName.value,
      summary: schemeSummary.value,
    });
    schemes.value = schemes.value.map((entry) => (entry.id === updated.id ? updated : entry));
    schemeName.value = updated.name;
    schemeSummary.value = updated.summary ?? '';
    schemeEditOpen.value = false;
    message.value = t('lab.saved');
  } catch (error) {
    message.value = error instanceof Error ? error.message : t('lab.loadError');
  } finally {
    busy.value = false;
  }
}

async function onAddZone(): Promise<void> {
  if (!recipe.value || !zoneName.value.trim()) {
    message.value = t('lab.zoneRequired');
    return;
  }
  busy.value = true;
  try {
    await labStore.addZone(recipe.value.versionId, zoneName.value, recipe.value.zones.length);
    zoneName.value = '';
    await loadActiveRecipe();
  } catch (error) {
    message.value = error instanceof Error ? error.message : t('lab.loadError');
  } finally {
    busy.value = false;
  }
}

async function onAddStep(zoneId: string, name: string): Promise<void> {
  if (!recipe.value || !name.trim()) {
    message.value = t('lab.stepRequired');
    return;
  }
  const zone = recipe.value.zones.find((entry) => entry.id === zoneId);
  busy.value = true;
  try {
    await labStore.addStep(zoneId, {
      name,
      sortOrder: zone?.steps.length ?? 0,
    });
    await loadActiveRecipe();
  } catch (error) {
    message.value = error instanceof Error ? error.message : t('lab.loadError');
  } finally {
    busy.value = false;
  }
}

async function onAddPaint(
  stepId: string,
  paint: { paintId: string | null; label: string },
  parts: number | null,
): Promise<void> {
  if (!paint.label.trim()) {
    message.value = t('lab.paintRequired');
    return;
  }
  busy.value = true;
  try {
    await labStore.addPaint(stepId, {
      paintId: paint.paintId,
      label: paint.label,
      parts,
    });
    await loadActiveRecipe();
    const step = recipe.value?.zones.flatMap((zone) => zone.steps).find((entry) => entry.id === stepId);
    if (step && step.paints.length > 1) {
      for (const entry of step.paints) {
        if (entry.parts == null) {
          await labStore.savePaintParts(entry.id, 1);
        }
      }
      await loadActiveRecipe();
    }
  } catch (error) {
    message.value = error instanceof Error ? error.message : t('lab.loadError');
  } finally {
    busy.value = false;
  }
}

async function refreshRecipe(): Promise<void> {
  await loadActiveRecipe();
}

async function onRenameZone(zoneId: string, name: string): Promise<void> {
  if (!name.trim()) {
    message.value = t('lab.zoneRequired');
    return;
  }
  busy.value = true;
  try {
    await labStore.renameZone(zoneId, name);
    await refreshRecipe();
  } catch (error) {
    message.value = error instanceof Error ? error.message : t('lab.loadError');
  } finally {
    busy.value = false;
  }
}

async function onDeleteZone(zoneId: string): Promise<void> {
  busy.value = true;
  try {
    await labStore.removeZone(zoneId);
    await refreshRecipe();
  } catch (error) {
    message.value = error instanceof Error ? error.message : t('lab.loadError');
  } finally {
    busy.value = false;
  }
}

async function onReorderZones(ids: string[]): Promise<void> {
  busy.value = true;
  try {
    await labStore.reorderZones(ids);
    await refreshRecipe();
  } catch (error) {
    message.value = error instanceof Error ? error.message : t('lab.loadError');
  } finally {
    busy.value = false;
  }
}

async function onRenameStep(stepId: string, name: string): Promise<void> {
  if (!name.trim()) {
    message.value = t('lab.stepRequired');
    return;
  }
  busy.value = true;
  try {
    await labStore.renameStep(stepId, name);
    await refreshRecipe();
  } catch (error) {
    message.value = error instanceof Error ? error.message : t('lab.loadError');
  } finally {
    busy.value = false;
  }
}

async function onDeleteStep(stepId: string): Promise<void> {
  busy.value = true;
  try {
    await labStore.removeStep(stepId);
    await refreshRecipe();
  } catch (error) {
    message.value = error instanceof Error ? error.message : t('lab.loadError');
  } finally {
    busy.value = false;
  }
}

async function onReorderSteps(_zoneId: string, ids: string[]): Promise<void> {
  busy.value = true;
  try {
    await labStore.reorderSteps(ids);
    await refreshRecipe();
  } catch (error) {
    message.value = error instanceof Error ? error.message : t('lab.loadError');
  } finally {
    busy.value = false;
  }
}

async function onUpdatePaintParts(paintId: string, parts: number | null): Promise<void> {
  busy.value = true;
  try {
    await labStore.savePaintParts(paintId, parts);
    await refreshRecipe();
  } catch (error) {
    message.value = error instanceof Error ? error.message : t('lab.loadError');
  } finally {
    busy.value = false;
  }
}

async function onDeletePaint(paintId: string): Promise<void> {
  busy.value = true;
  try {
    await labStore.removePaint(paintId);
    await refreshRecipe();
  } catch (error) {
    message.value = error instanceof Error ? error.message : t('lab.loadError');
  } finally {
    busy.value = false;
  }
}

function closeChoice(): void {
  choiceOpen.value = false;
  choiceLoading.value = false;
  choiceError.value = null;
  choiceOptions.value = [];
}

async function onGenerate(): Promise<void> {
  if (!item.value) {
    return;
  }
  choiceOpen.value = true;
  choiceLoading.value = true;
  choiceError.value = null;
  choiceOptions.value = [];
  busy.value = true;
  message.value = null;
  try {
    const result = await requestMiniatureAi({
      miniatureId: item.value.id,
      action: 'generate',
      prompt: '',
    });
    if (!choiceOpen.value) {
      return;
    }
    choiceOptions.value = parseGeneratedSchemeOptions({ options: result.options ?? [] });
    tab.value = 'scheme';
  } catch (error) {
    if (choiceOpen.value) {
      choiceError.value = error instanceof Error ? error.message : t('item.aiUnavailable');
    }
  } finally {
    choiceLoading.value = false;
    busy.value = false;
  }
}

async function onSelectGenerated(option: GeneratedSchemeOption): Promise<void> {
  if (!item.value) {
    return;
  }
  busy.value = true;
  choiceError.value = null;
  try {
    const saved = await requestMiniatureAi({
      miniatureId: item.value.id,
      action: 'select',
      prompt: '',
      scheme: option,
    });
    schemes.value = sortSchemesForChoice(await labStore.schemesFor(item.value.id));
    activeSchemeId.value = saved.schemeId ?? schemes.value[0]?.id ?? '';
    await loadActiveRecipe();
    closeChoice();
    tab.value = 'scheme';
    message.value = t('item.generatedAi');
  } catch (error) {
    choiceError.value = error instanceof Error ? error.message : t('item.aiUnavailable');
  } finally {
    busy.value = false;
  }
}

async function openConsult(): Promise<void> {
  aiPrompt.value = '';
  aiMessage.value = null;
  consultOpen.value = true;
  if (!item.value) {
    return;
  }
  try {
    aiMessages.value = await listAiMessages(item.value.id);
  } catch (error) {
    aiMessage.value = error instanceof Error ? error.message : t('item.aiUnavailable');
  }
}

async function onConsult(): Promise<void> {
  if (!item.value) {
    return;
  }
  if (!aiPrompt.value.trim()) {
    aiMessage.value = t('item.aiPromptRequired');
    return;
  }
  busy.value = true;
  aiMessage.value = null;
  try {
    const result = await requestMiniatureAi({
      miniatureId: item.value.id,
      action: 'consult',
      prompt: aiPrompt.value,
      schemeId: activeScheme.value?.id ?? null,
    });
    aiPrompt.value = '';
    aiMessages.value = await listAiMessages(item.value.id);
    if (result.reply && aiMessages.value.length === 0) {
      aiMessage.value = result.reply;
    }
  } catch (error) {
    aiMessage.value = error instanceof AiUnavailableError
      ? error.message
      : t('item.aiUnavailable');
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

async function onDeleteScheme(): Promise<void> {
  if (!item.value || !activeScheme.value) {
    return;
  }
  busy.value = true;
  message.value = null;
  try {
    await labStore.removeScheme(activeScheme.value.id);
    schemes.value = sortSchemesForChoice(await labStore.schemesFor(item.value.id));
    activeSchemeId.value = schemes.value[0]?.id ?? '';
    schemeEditOpen.value = false;
    await loadActiveRecipe();
  } catch (error) {
    message.value = error instanceof Error ? error.message : t('lab.loadError');
  } finally {
    busy.value = false;
  }
}
</script>
