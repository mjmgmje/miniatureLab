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
    <p v-else-if="loading" class="ml-note">{{ t('common.loading') }}</p>
    <EmptyState
      v-else-if="!item"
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

      <section v-else-if="tab === 'miniature'" class="ml-surface ml-form ion-padding">
        <ion-input
          :label="t('item.name')"
          label-placement="stacked"
          :value="pageTitle"
          readonly
        />
        <ion-select
          :label="t('collection.status')"
          label-placement="stacked"
          :value="status"
          interface="popover"
          @ion-change="onStatus"
        >
          <ion-select-option v-for="entry in statuses" :key="entry" :value="entry">
            {{ t(`status.${entry}`) }}
          </ion-select-option>
        </ion-select>
        <ion-select
          :label="t('item.project')"
          label-placement="stacked"
          :value="projectId"
          interface="popover"
          @ion-change="onProject"
        >
          <ion-select-option value="">{{ t('collection.noProject') }}</ion-select-option>
          <ion-select-option v-for="project in projectsStore.projects" :key="project.id" :value="project.id">
            {{ project.name }}
          </ion-select-option>
        </ion-select>
        <ion-textarea
          :label="t('item.notes')"
          label-placement="stacked"
          :value="notes"
          @ion-input="onNotes"
        />
        <p v-if="message" class="ml-note">{{ message }}</p>
      </section>

      <p v-if="message && tab !== 'miniature'" class="ml-note">{{ message }}</p>

      <section v-if="tab === 'sheet'" class="ml-stack">
        <EmptyState
          v-if="!rulesheetUrl && !sheetLink"
          :show-chip="false"
          :title="t('item.noRulesheetTitle')"
          :body="t('item.noRulesheet')"
        />
        <template v-else>
          <div v-if="sheetLink" class="ml-sheet-head">
            <h2>{{ t('item.sheetSource') }}</h2>
            <a class="ml-text-button" :href="sheetLink" target="_blank" rel="noreferrer">
              {{ t('item.openOriginal') }}
            </a>
          </div>
          <img
            v-if="rulesheetUrl && rulesheetIsImage"
            class="ml-detail-hero"
            :src="rulesheetUrl"
            :alt="t('item.rulesheet')"
          >
          <a
            v-else-if="rulesheetUrl"
            class="ml-surface ml-form ion-padding"
            :href="rulesheetUrl"
            target="_blank"
            rel="noreferrer"
          >
            {{ t('item.openRulesheet') }}
          </a>
        </template>
      </section>
    </template>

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
      @add-manual-paint="onAddManualPaint"
      @update:scheme-name="schemeName = $event"
      @update:scheme-summary="schemeSummary = $event"
      @update:zone-name="zoneName = $event"
    />

    <ion-modal :is-open="consultOpen" @did-dismiss="consultOpen = false">
      <ion-header>
        <ion-toolbar>
          <ion-title>{{ t('item.consultAi') }}</ion-title>
          <ion-buttons slot="end">
            <ion-button @click="consultOpen = false">{{ t('common.close') }}</ion-button>
          </ion-buttons>
        </ion-toolbar>
      </ion-header>
      <ion-content>
        <div class="ml-filter-sheet">
          <article v-for="entry in aiMessages" :key="entry.id" class="ml-surface ion-padding">
            <p class="ml-muted">{{ entry.role === 'user' ? t('item.aiYou') : t('item.aiAssistant') }}</p>
            <p class="ml-note">{{ entry.content }}</p>
          </article>
          <ion-textarea
            :label="t('item.aiPrompt')"
            label-placement="stacked"
            :value="aiPrompt"
            @ion-input="aiPrompt = String($event.detail.value ?? '')"
          />
          <ion-button color="primary" :disabled="busy" @click="onConsult">
            {{ t('item.consultAi') }}
          </ion-button>
          <p v-if="aiMessage" class="ml-note">{{ aiMessage }}</p>
        </div>
      </ion-content>
    </ion-modal>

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
  IonButton,
  IonButtons,
  IonContent,
  IonHeader,
  IonIcon,
  IonInput,
  IonModal,
  IonSelect,
  IonSelectOption,
  IonTextarea,
  IonTitle,
  IonToolbar,
  onIonViewWillEnter,
  onIonViewWillLeave,
} from '@ionic/vue';
import { ellipsisVerticalOutline } from 'ionicons/icons';
import { computed, ref } from 'vue';
import { useI18n } from 'vue-i18n';
import { useRoute, useRouter } from 'vue-router';

import AppPage from '@/components/AppPage.vue';
import EmptyState from '@/components/EmptyState.vue';
import MiniatureSchemePanel from '@/components/MiniatureSchemePanel.vue';
import SchemeChoiceModal from '@/components/SchemeChoiceModal.vue';
import SchemeEditModal from '@/components/SchemeEditModal.vue';
import {
  COLLECTION_STATUSES,
  collectionDisplayName,
  isCollectionStatus,
  type CollectionItem,
  type CollectionStatus,
} from '@/domain/collection';
import {
  applyResolvedPaintColors,
  isImagePath,
  isPdfPath,
  missingPaintLabels,
  sortSchemesForChoice,
  validateSchemeName,
  type PaintColorSource,
  type PaintingRecipe,
  type PaintingScheme,
} from '@/domain/lab';
import { parseGeneratedSchemeOptions, type GeneratedSchemeOption } from '@/domain/aiScheme';
import { paintDisplayName, paintHex } from '@/domain/paint';
import { AiUnavailableError, listAiMessages, requestMiniatureAi, type AiMessage } from '@/services/aiService';
import {
  listCatalogAssets,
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
const status = ref<CollectionStatus>('unassembled');
const notes = ref('');
const projectId = ref('');
const scheme = ref('');
const message = ref<string | null>(null);
const confirmDelete = ref(false);
const confirmDeleteScheme = ref(false);
const moreOpen = ref(false);
const schemeMoreOpen = ref(false);
let notesTimer: ReturnType<typeof setTimeout> | null = null;
const tab = ref<DetailTab>('scheme');
const schemes = ref<PaintingScheme[]>([]);
const activeSchemeId = ref('');
const recipe = ref<PaintingRecipe | null>(null);
const schemePreviewUrl = ref<string | null>(null);
const schemeEditOpen = ref(false);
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
const sheetLink = computed(
  () => catalogAssets.value.find((asset) => asset.kind === 'external_link' && asset.externalUrl)?.externalUrl
    ?? null,
);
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
  return missingPaintLabels(recipe.value, ownedIds, ownedLabels);
});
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
      openSchemeEdit();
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
  loading.value = true;
  message.value = null;
  const id = String(route.params.id ?? '');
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
    if (!imageUrl.value) {
      const reference = catalogAssets.value.find((asset) => asset.kind === 'reference_image');
      imageUrl.value = reference?.externalUrl ?? null;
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

function onStatus(event: CustomEvent<{ value?: string }>): void {
  const value = event.detail.value ?? '';
  if (isCollectionStatus(value)) {
    status.value = value;
    void saveNow();
  }
}

function onProject(event: CustomEvent<{ value?: string }>): void {
  projectId.value = String(event.detail.value ?? '');
  void saveNow();
}

function onNotes(event: CustomEvent<{ value?: string | null }>): void {
  notes.value = String(event.detail.value ?? '');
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
    openSchemeEdit();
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

function openSchemeEdit(): void {
  schemeName.value = activeScheme.value?.name ?? '';
  schemeSummary.value = activeScheme.value?.summary ?? '';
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

async function onAddPaint(stepId: string, userPaintId: string, parts: number | null): Promise<void> {
  const paint = paintsStore.paints.find((entry) => entry.id === userPaintId);
  if (!paint) {
    return;
  }
  busy.value = true;
  try {
    await labStore.addPaint(stepId, {
      paintId: paint.paintId,
      label: paintDisplayName(paint),
      parts,
    });
    await loadActiveRecipe();
  } catch (error) {
    message.value = error instanceof Error ? error.message : t('lab.loadError');
  } finally {
    busy.value = false;
  }
}

async function onAddManualPaint(stepId: string, label: string, parts: number | null): Promise<void> {
  if (!label.trim()) {
    message.value = t('lab.paintRequired');
    return;
  }
  busy.value = true;
  try {
    await labStore.addPaint(stepId, { paintId: null, label, parts });
    await loadActiveRecipe();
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
