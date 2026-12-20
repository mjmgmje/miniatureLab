import { defineStore } from 'pinia';
import { computed, ref } from 'vue';

import { isSupabaseConfigured } from '@/config/publicEnv';
import { filterSchemes, type PaintingRecipe, type PaintingScheme, type SchemeKind } from '@/domain/lab';
import {
  addRecipeStep,
  addRecipeZone,
  addStepPaint,
  createRecipeForScheme,
  createScheme,
  deleteRecipeStep,
  deleteRecipeZone,
  deleteScheme,
  deleteStepPaint,
  getRecipe,
  getScheme,
  listSchemes,
  listSchemesForMiniature,
  setStepDone,
  updateRecipeStep,
  updateRecipeStepOrder,
  updateRecipeZone,
  updateRecipeZoneOrder,
  updateScheme,
  updateStepPaintParts,
} from '@/services/labService';

export const useLabStore = defineStore('lab', () => {
  const configured = computed(() => isSupabaseConfigured());
  const loading = ref(false);
  const errorMessage = ref<string | null>(null);
  const schemes = ref<PaintingScheme[]>([]);
  const query = ref('');

  const visibleSchemes = computed(() => filterSchemes(schemes.value, query.value));

  function setError(error: unknown): void {
    errorMessage.value = error instanceof Error ? error.message : 'No se pudo cargar el laboratorio.';
  }

  async function refresh(): Promise<void> {
    errorMessage.value = null;
    if (!configured.value) {
      schemes.value = [];
      return;
    }
    loading.value = true;
    try {
      schemes.value = await listSchemes();
    } catch (error) {
      setError(error);
    } finally {
      loading.value = false;
    }
  }

  async function loadScheme(id: string): Promise<PaintingScheme | null> {
    return getScheme(id);
  }

  async function schemesFor(userMiniatureId: string): Promise<PaintingScheme[]> {
    return listSchemesForMiniature(userMiniatureId);
  }

  async function loadRecipe(id: string): Promise<PaintingRecipe | null> {
    return getRecipe(id);
  }

  async function addScheme(input: {
    userMiniatureId: string;
    kind: SchemeKind;
    name: string;
    description: string;
    style: string;
    difficulty: string;
  }): Promise<PaintingScheme> {
    const created = await createScheme(input);
    await refresh();
    return created;
  }

  async function saveScheme(
    id: string,
    patch: {
      name?: string;
      description?: string | null;
      style?: string | null;
      difficulty?: string | null;
      summary?: string | null;
      kind?: SchemeKind;
    },
  ): Promise<PaintingScheme> {
    const updated = await updateScheme(id, patch);
    await refresh();
    return updated;
  }

  async function removeScheme(id: string): Promise<void> {
    await deleteScheme(id);
    await refresh();
  }

  async function ensureRecipe(scheme: PaintingScheme): Promise<string> {
    const recipeId = await createRecipeForScheme(scheme);
    await refresh();
    return recipeId;
  }

  async function addZone(versionId: string, name: string, sortOrder: number): Promise<void> {
    await addRecipeZone(versionId, name, sortOrder);
  }

  async function addStep(
    zoneId: string,
    input: { name: string; technique?: string; instructions?: string; sortOrder: number },
  ): Promise<void> {
    await addRecipeStep(zoneId, input);
  }

  async function addPaint(
    stepId: string,
    input: { paintId: string | null; label: string; parts?: number | null },
  ): Promise<void> {
    await addStepPaint(stepId, input);
  }

  async function toggleStep(versionId: string, stepId: string, done: boolean): Promise<void> {
    await setStepDone(versionId, stepId, done);
  }

  async function renameZone(id: string, name: string): Promise<void> {
    await updateRecipeZone(id, name);
  }

  async function removeZone(id: string): Promise<void> {
    await deleteRecipeZone(id);
  }

  async function reorderZones(ids: string[]): Promise<void> {
    await Promise.all(ids.map((id, index) => updateRecipeZoneOrder(id, index)));
  }

  async function renameStep(id: string, name: string): Promise<void> {
    await updateRecipeStep(id, name);
  }

  async function removeStep(id: string): Promise<void> {
    await deleteRecipeStep(id);
  }

  async function reorderSteps(ids: string[]): Promise<void> {
    await Promise.all(ids.map((id, index) => updateRecipeStepOrder(id, index)));
  }

  async function savePaintParts(id: string, parts: number | null): Promise<void> {
    await updateStepPaintParts(id, parts);
  }

  async function removePaint(id: string): Promise<void> {
    await deleteStepPaint(id);
  }

  return {
    configured,
    loading,
    errorMessage,
    schemes,
    query,
    visibleSchemes,
    refresh,
    loadScheme,
    schemesFor,
    loadRecipe,
    addScheme,
    saveScheme,
    removeScheme,
    ensureRecipe,
    addZone,
    addStep,
    addPaint,
    toggleStep,
    renameZone,
    removeZone,
    reorderZones,
    renameStep,
    removeStep,
    reorderSteps,
    savePaintParts,
    removePaint,
  };
});
