import { defineStore } from 'pinia';
import { computed } from 'vue';

import { isSupabaseConfigured } from '@/config/publicEnv';
import type { PaintingRecipe, PaintingScheme, SchemeKind } from '@/domain/scheme';
import { fetchCached, invalidateSnapshot, readSnapshot, USER_TTL } from '@/services/dataCache';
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
  listSchemesForMiniature,
  updateRecipeStep,
  updateRecipeStepOrder,
  updateRecipeZone,
  updateRecipeZoneOrder,
  updateScheme,
  updateStepPaintParts,
} from '@/services/schemeService';

export const useSchemeStore = defineStore('scheme', () => {
  const configured = computed(() => isSupabaseConfigured());

  function peekSchemes(userMiniatureId: string): PaintingScheme[] | null {
    return readSnapshot<PaintingScheme[]>('schemes:' + userMiniatureId)?.value ?? null;
  }
  async function schemesFor(userMiniatureId: string, force = false): Promise<PaintingScheme[]> {
    const key = 'schemes:' + userMiniatureId;
    if (force) invalidateSnapshot(key);
    return fetchCached(key, USER_TTL, () => listSchemesForMiniature(userMiniatureId));
  }

  function peekRecipe(id: string): PaintingRecipe | null {
    return readSnapshot<PaintingRecipe | null>('recipe:' + id)?.value ?? null;
  }
  async function loadRecipe(id: string, force = false): Promise<PaintingRecipe | null> {
    const key = 'recipe:' + id;
    if (force) invalidateSnapshot(key);
    return fetchCached(key, USER_TTL, () => getRecipe(id));
  }

  async function addScheme(input: {
    userMiniatureId: string;
    kind: SchemeKind;
    name: string;
    description: string;
    style: string;
    difficulty: string;
  }): Promise<PaintingScheme> {
    return createScheme(input);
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
    invalidateSnapshot('schemes:' + updated.userMiniatureId);
    return updated;
  }

  async function removeScheme(id: string): Promise<void> {
    await deleteScheme(id);
  }

  async function ensureRecipe(scheme: PaintingScheme): Promise<string> {
    return createRecipeForScheme(scheme);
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
    schemesFor,
    peekSchemes,
    peekRecipe,
    loadRecipe,
    addScheme,
    saveScheme,
    removeScheme,
    ensureRecipe,
    addZone,
    addStep,
    addPaint,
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
