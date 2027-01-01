import { computed, ref, watch, type ComputedRef, type Ref } from 'vue';
import { useI18n } from 'vue-i18n';
import type { RouteLocationNormalizedLoaded, Router } from 'vue-router';

import { parseGeneratedSchemeOptions, type GeneratedSchemeOption } from '@/domain/aiScheme';
import type { CollectionItem } from '@/domain/collection';
import { paintDisplayName } from '@/domain/paint';
import {
  applyResolvedPaintColors,
  missingPaintEntries,
  sortSchemesForChoice,
  validateSchemeName,
  type MissingPaint,
  type PaintColorSource,
  type PaintingRecipe,
  type PaintingScheme,
} from '@/domain/scheme';
import { AiUnavailableError, listAiMessages, requestMiniatureAi, type AiMessage } from '@/services/aiService';
import { createPrivateSignedUrl } from '@/services/storageService';
import { usePaintsStore } from '@/stores/paints';
import { useSchemeStore } from '@/stores/scheme';

interface SchemeActionButton {
  text: string;
  role?: string;
  handler?: () => void;
}

interface MiniatureSchemesApi {
  schemes: Ref<PaintingScheme[]>;
  activeScheme: ComputedRef<PaintingScheme | null>;
  recipe: Ref<PaintingRecipe | null>;
  schemePreviewUrl: Ref<string | null>;
  schemesLoading: Ref<boolean>;
  recipeLoading: Ref<boolean>;
  resetSchemes: () => void;
  schemeEditOpen: Ref<boolean>;
  schemeEditTitle: Ref<string>;
  schemeName: Ref<string>;
  schemeSummary: Ref<string>;
  zoneName: Ref<string>;
  confirmDeleteScheme: Ref<boolean>;
  schemeMoreOpen: Ref<boolean>;
  schemeMoreButtons: ComputedRef<SchemeActionButton[]>;
  deleteSchemeButtons: ComputedRef<SchemeActionButton[]>;
  choiceOpen: Ref<boolean>;
  choiceLoading: Ref<boolean>;
  choiceError: Ref<string | null>;
  choiceOptions: Ref<GeneratedSchemeOption[]>;
  consultOpen: Ref<boolean>;
  aiPrompt: Ref<string>;
  aiMessage: Ref<string | null>;
  aiMessages: Ref<AiMessage[]>;
  missing: ComputedRef<MissingPaint[]>;
  loadSchemes: (miniatureId: string) => Promise<void>;
  applySchemeDeepLink: () => Promise<void>;
  onCreateScheme: () => Promise<void>;
  onSelectScheme: (id: string) => Promise<void>;
  onSaveScheme: () => Promise<void>;
  onAddZone: () => Promise<void>;
  onAddStep: (zoneId: string, name: string) => Promise<void>;
  onAddPaint: (
    stepId: string,
    paint: { paintId: string | null; label: string },
    parts: number | null,
  ) => Promise<void>;
  onRenameZone: (zoneId: string, name: string) => Promise<void>;
  onDeleteZone: (zoneId: string) => Promise<void>;
  onReorderZones: (ids: string[]) => Promise<void>;
  onRenameStep: (stepId: string, name: string) => Promise<void>;
  onDeleteStep: (stepId: string) => Promise<void>;
  onReorderSteps: (zoneId: string, ids: string[]) => Promise<void>;
  onUpdatePaintParts: (paintId: string, parts: number | null) => Promise<void>;
  onDeletePaint: (paintId: string) => Promise<void>;
  closeChoice: () => void;
  onGenerate: () => Promise<void>;
  onSelectGenerated: (option: GeneratedSchemeOption) => Promise<void>;
  openConsult: () => Promise<void>;
  onConsult: () => Promise<void>;
  onDeleteScheme: () => Promise<void>;
  clearMessage: () => void;
}

/**
 * Scheme CRUD, recipe edits, and AI generate/select/consult for one collection miniature.
 * `legacyScheme` is the old free-text `custom_scheme` field, shown only when the scheme has no summary.
 */
export function useMiniatureSchemes(input: {
  item: Ref<CollectionItem | null>;
  pageTitle: ComputedRef<string>;
  colorSources: ComputedRef<PaintColorSource[]>;
  message: Ref<string | null>;
  busy: Ref<boolean>;
  tab: Ref<'scheme' | 'miniature' | 'sheet'>;
  route: RouteLocationNormalizedLoaded;
  router: Router;
}): MiniatureSchemesApi {
  const { t } = useI18n();
  const schemeStore = useSchemeStore();
  const paintsStore = usePaintsStore();

  const schemes = ref<PaintingScheme[]>([]);
  const activeSchemeId = ref('');
  const recipe = ref<PaintingRecipe | null>(null);
  const schemePreviewUrl = ref<string | null>(null);
  const schemesLoading = ref(false);
  const recipeLoading = ref(false);
  let schemeEpoch = 0;
  let recipeEpoch = 0;
  const schemeEditOpen = ref(false);
  const schemeEditTitle = ref('');
  const openedSchemeActionForId = ref('');
  const schemeName = ref('');
  const schemeSummary = ref('');
  const zoneName = ref('');
  const confirmDeleteScheme = ref(false);
  const schemeMoreOpen = ref(false);
  const choiceOpen = ref(false);
  const choiceLoading = ref(false);
  const choiceError = ref<string | null>(null);
  const choiceOptions = ref<GeneratedSchemeOption[]>([]);
  const consultOpen = ref(false);
  const aiPrompt = ref('');
  const aiMessage = ref<string | null>(null);
  const aiMessages = ref<AiMessage[]>([]);

  const activeScheme = computed(
    () => schemes.value.find((entry) => entry.id === activeSchemeId.value) ?? schemes.value[0] ?? null,
  );
  const missing = computed(() => {
    if (!recipe.value || !paintsStore.hasInventory) {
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

  function resetSchemes(): void {
    schemeEpoch++;
    recipeEpoch++;
    schemes.value = [];
    activeSchemeId.value = '';
    recipe.value = null;
    schemePreviewUrl.value = null;
    shownPreviewScheme = '';
    schemesLoading.value = false;
    recipeLoading.value = false;
  }

  async function loadSchemes(miniatureId: string): Promise<void> {
    const epoch = ++schemeEpoch;
    const valid = () => epoch === schemeEpoch && input.item.value?.id === miniatureId;
    const cached = schemeStore.peekSchemes(miniatureId);
    if (cached) {
      schemes.value = sortSchemesForChoice(cached);
      if (!schemes.value.some((entry) => entry.id === activeSchemeId.value)) activeSchemeId.value = schemes.value[0]?.id ?? '';
      if (activeScheme.value?.recipeId) {
        recipe.value = schemeStore.peekRecipe(activeScheme.value.recipeId);
        recipeLoading.value = !recipe.value;
      }
    }
    schemesLoading.value = !cached;
    try {
      const rows = await schemeStore.schemesFor(miniatureId);
      if (!valid()) return;
      schemes.value = sortSchemesForChoice(rows);
      if (!schemes.value.some((entry) => entry.id === activeSchemeId.value)) activeSchemeId.value = schemes.value[0]?.id ?? '';
      schemesLoading.value = false;
      await loadActiveRecipe();
    } finally { if (valid()) schemesLoading.value = false; }
  }

  async function loadActiveRecipe(force = false): Promise<void> {
    const current = activeScheme.value;
    const epoch = ++recipeEpoch;
    const valid = () => epoch === recipeEpoch && activeScheme.value?.id === current?.id;
    const cached = current?.recipeId ? schemeStore.peekRecipe(current.recipeId) : null;
    if (recipe.value?.id !== current?.recipeId) recipe.value = cached;
    if (current?.id !== shownPreviewScheme) schemePreviewUrl.value = null;
    schemeName.value = current?.name ?? '';
    schemeSummary.value = current?.summary ?? '';
    recipeLoading.value = Boolean(current?.recipeId && !recipe.value);
    const preview = current?.previewPath
      ? createPrivateSignedUrl(current.previewPath).then((url) => {
        if (valid()) { schemePreviewUrl.value = url; shownPreviewScheme = current.id; }
      }).catch(() => undefined)
      : Promise.resolve();
    try {
      const result = current?.recipeId ? await schemeStore.loadRecipe(current.recipeId, force) : null;
      if (valid()) { recipe.value = result; applyInventoryColors(); }
    } finally { if (valid()) recipeLoading.value = false; }
    void preview;
  }

  let shownPreviewScheme = '';
  watch(input.colorSources, applyInventoryColors);

  function applyInventoryColors(): void {
    if (!recipe.value) {
      return;
    }
    recipe.value = applyResolvedPaintColors(recipe.value, input.colorSources.value);
  }

  /**
   * Custom miniature create can deep-link with createScheme=1 or generateScheme=1.
   * The query is cleared immediately so a reload does not create or generate again.
   */
  async function applySchemeDeepLink(): Promise<void> {
    const current = input.item.value;
    if (!current || openedSchemeActionForId.value === current.id) {
      return;
    }
    const createScheme = String(input.route.query.createScheme ?? '') === '1';
    const generateScheme = String(input.route.query.generateScheme ?? '') === '1';
    if (!createScheme && !generateScheme) {
      return;
    }
    openedSchemeActionForId.value = current.id;
    await input.router.replace({ path: `/tabs/collection/${current.id}` });
    if (generateScheme) {
      await onGenerate();
    } else if (schemes.value.length === 0) {
      await onCreateScheme();
    } else {
      openSchemeEdit(t('scheme.create'));
    }
  }

  async function onCreateScheme(): Promise<void> {
    if (!input.item.value) {
      return;
    }
    input.busy.value = true;
    try {
      const created = await schemeStore.addScheme({
        userMiniatureId: input.item.value.id,
        kind: 'classic',
        name: input.pageTitle.value || t('item.tab.scheme'),
        description: '',
        style: '',
        difficulty: '',
      });
      await schemeStore.ensureRecipe(created);
      schemes.value = sortSchemesForChoice(await schemeStore.schemesFor(input.item.value.id, true));
      activeSchemeId.value = created.id;
      await loadActiveRecipe();
      openSchemeEdit(t('scheme.create'));
    } catch (error) {
      input.message.value = error instanceof Error ? error.message : t('scheme.loadError');
    } finally {
      input.busy.value = false;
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
    input.message.value = null;
    schemeEditOpen.value = true;
  }

  async function onSaveScheme(): Promise<void> {
    if (!activeScheme.value) {
      return;
    }
    if (!validateSchemeName(schemeName.value)) {
      input.message.value = t('scheme.nameRequired');
      return;
    }
    input.busy.value = true;
    try {
      const updated = await schemeStore.saveScheme(activeScheme.value.id, {
        name: schemeName.value,
        summary: schemeSummary.value,
      });
      schemes.value = schemes.value.map((entry) => (entry.id === updated.id ? updated : entry));
      schemeName.value = updated.name;
      schemeSummary.value = updated.summary ?? '';
      schemeEditOpen.value = false;
      input.message.value = t('scheme.saved');
    } catch (error) {
      input.message.value = error instanceof Error ? error.message : t('scheme.loadError');
    } finally {
      input.busy.value = false;
    }
  }

  async function runRecipeMutation(action: () => Promise<void>): Promise<void> {
    input.busy.value = true;
    try {
      await action();
      await loadActiveRecipe(true);
      input.message.value = null;
    } catch (error) {
      input.message.value = error instanceof Error ? error.message : t('scheme.loadError');
    } finally {
      input.busy.value = false;
    }
  }

  function clearMessage(): void {
    input.message.value = null;
  }

  async function onAddZone(): Promise<void> {
    if (!recipe.value || !zoneName.value.trim()) {
      input.message.value = t('scheme.zoneRequired');
      return;
    }
    await runRecipeMutation(async () => {
      await schemeStore.addZone(recipe.value!.versionId, zoneName.value, recipe.value!.zones.length);
      zoneName.value = '';
    });
  }

  async function onAddStep(zoneId: string, name: string): Promise<void> {
    if (!recipe.value || !name.trim()) {
      input.message.value = t('scheme.stepRequired');
      return;
    }
    const zone = recipe.value.zones.find((entry) => entry.id === zoneId);
    await runRecipeMutation(() =>
      schemeStore.addStep(zoneId, {
        name,
        sortOrder: zone?.steps.length ?? 0,
      }),
    );
  }

  /**
   * Adds a paint to a layer. When the layer becomes a mix, missing proportions default to 1
   * so every paint in the mix has a visible ratio.
   */
  async function onAddPaint(
    stepId: string,
    paint: { paintId: string | null; label: string },
    parts: number | null,
  ): Promise<void> {
    if (!paint.label.trim()) {
      input.message.value = t('scheme.paintRequired');
      return;
    }
    await runRecipeMutation(async () => {
      await schemeStore.addPaint(stepId, {
        paintId: paint.paintId,
        label: paint.label,
        parts,
      });
      await loadActiveRecipe(true);
      const step = recipe.value?.zones.flatMap((zone) => zone.steps).find((entry) => entry.id === stepId);
      if (step && step.paints.length > 1) {
        for (const entry of step.paints) {
          if (entry.parts == null) {
            await schemeStore.savePaintParts(entry.id, 1);
          }
        }
      }
    });
  }

  async function onRenameZone(zoneId: string, name: string): Promise<void> {
    if (!name.trim()) {
      input.message.value = t('scheme.zoneRequired');
      return;
    }
    await runRecipeMutation(() => schemeStore.renameZone(zoneId, name));
  }

  async function onDeleteZone(zoneId: string): Promise<void> {
    await runRecipeMutation(() => schemeStore.removeZone(zoneId));
  }

  async function onReorderZones(ids: string[]): Promise<void> {
    await runRecipeMutation(() => schemeStore.reorderZones(ids));
  }

  async function onRenameStep(stepId: string, name: string): Promise<void> {
    if (!name.trim()) {
      input.message.value = t('scheme.stepRequired');
      return;
    }
    await runRecipeMutation(() => schemeStore.renameStep(stepId, name));
  }

  async function onDeleteStep(stepId: string): Promise<void> {
    await runRecipeMutation(() => schemeStore.removeStep(stepId));
  }

  async function onReorderSteps(_zoneId: string, ids: string[]): Promise<void> {
    await runRecipeMutation(() => schemeStore.reorderSteps(ids));
  }

  async function onUpdatePaintParts(paintId: string, parts: number | null): Promise<void> {
    await runRecipeMutation(() => schemeStore.savePaintParts(paintId, parts));
  }

  async function onDeletePaint(paintId: string): Promise<void> {
    await runRecipeMutation(() => schemeStore.removePaint(paintId));
  }

  function closeChoice(): void {
    choiceOpen.value = false;
    choiceLoading.value = false;
    choiceError.value = null;
    choiceOptions.value = [];
  }

  async function onGenerate(): Promise<void> {
    if (!input.item.value) {
      return;
    }
    choiceOpen.value = true;
    choiceLoading.value = true;
    choiceError.value = null;
    choiceOptions.value = [];
    input.busy.value = true;
    input.message.value = null;
    try {
      const result = await requestMiniatureAi({
        miniatureId: input.item.value.id,
        action: 'generate',
        prompt: '',
      });
      if (!choiceOpen.value) {
        return;
      }
      choiceOptions.value = parseGeneratedSchemeOptions({ options: result.options ?? [] });
      input.tab.value = 'scheme';
    } catch (error) {
      if (choiceOpen.value) {
        choiceError.value = error instanceof Error ? error.message : t('item.aiUnavailable');
      }
    } finally {
      choiceLoading.value = false;
      input.busy.value = false;
    }
  }

  async function onSelectGenerated(option: GeneratedSchemeOption): Promise<void> {
    if (!input.item.value) {
      return;
    }
    input.busy.value = true;
    choiceError.value = null;
    try {
      const saved = await requestMiniatureAi({
        miniatureId: input.item.value.id,
        action: 'select',
        prompt: '',
        scheme: option,
      });
      schemes.value = sortSchemesForChoice(await schemeStore.schemesFor(input.item.value.id, true));
      activeSchemeId.value = saved.schemeId ?? schemes.value[0]?.id ?? '';
      await loadActiveRecipe();
      closeChoice();
      input.tab.value = 'scheme';
      input.message.value = t('item.generatedAi');
    } catch (error) {
      choiceError.value = error instanceof Error ? error.message : t('item.aiUnavailable');
    } finally {
      input.busy.value = false;
    }
  }

  async function openConsult(): Promise<void> {
    aiPrompt.value = '';
    aiMessage.value = null;
    consultOpen.value = true;
    if (!input.item.value) {
      return;
    }
    try {
      aiMessages.value = await listAiMessages(input.item.value.id);
    } catch (error) {
      aiMessage.value = error instanceof Error ? error.message : t('item.aiUnavailable');
    }
  }

  async function onConsult(): Promise<void> {
    if (!input.item.value) {
      return;
    }
    if (!aiPrompt.value.trim()) {
      aiMessage.value = t('item.aiPromptRequired');
      return;
    }
    input.busy.value = true;
    aiMessage.value = null;
    try {
      const result = await requestMiniatureAi({
        miniatureId: input.item.value.id,
        action: 'consult',
        prompt: aiPrompt.value,
        schemeId: activeScheme.value?.id ?? null,
      });
      aiPrompt.value = '';
      aiMessages.value = await listAiMessages(input.item.value.id);
      if (result.reply && aiMessages.value.length === 0) {
        aiMessage.value = result.reply;
      }
    } catch (error) {
      aiMessage.value = error instanceof AiUnavailableError
        ? error.message
        : t('item.aiUnavailable');
    } finally {
      input.busy.value = false;
    }
  }

  async function onDeleteScheme(): Promise<void> {
    if (!input.item.value || !activeScheme.value) {
      return;
    }
    input.busy.value = true;
    input.message.value = null;
    try {
      await schemeStore.removeScheme(activeScheme.value.id);
      schemes.value = sortSchemesForChoice(await schemeStore.schemesFor(input.item.value.id, true));
      activeSchemeId.value = schemes.value[0]?.id ?? '';
      schemeEditOpen.value = false;
      await loadActiveRecipe();
    } catch (error) {
      input.message.value = error instanceof Error ? error.message : t('scheme.loadError');
    } finally {
      input.busy.value = false;
    }
  }

  return {
    schemes,
    activeScheme,
    recipe,
    schemePreviewUrl,
    schemesLoading,
    recipeLoading,
    resetSchemes,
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
    onDeleteScheme,
    clearMessage,
  };
}
