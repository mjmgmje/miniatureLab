import { optionalText } from '@/domain/customMiniature';
import {
  isSchemeKind,
  type PaintingRecipe,
  type PaintingScheme,
  type RecipeStep,
  type RecipeStepPaint,
  type RecipeZone,
  type SchemeKind,
} from '@/domain/scheme';
import { requireClient, requireUserId } from '@/services/requireClient';
import { throwIfError } from '@/services/supabaseError';
import { firstRelation } from '@/services/supabaseRelations';

interface NestedMiniature {
  custom_name: string | null;
  snapshot_name: string | null;
}

interface SchemeRow {
  id: string;
  user_id: string;
  user_miniature_id: string;
  kind: string;
  name: string;
  description: string | null;
  style: string | null;
  difficulty: string | null;
  summary: string | null;
  preview_path: string | null;
  created_at: string;
  updated_at: string;
  user_miniatures: NestedMiniature | NestedMiniature[] | null;
  painting_recipes: { id: string }[] | null;
}

interface StepPaintRow {
  id: string;
  paint_id: string | null;
  manual_paint_label: string | null;
  parts: number | null;
  role: string | null;
  paints: { name: string; hex_approx: string | null } | { name: string; hex_approx: string | null }[] | null;
}
interface StepRow {
  id: string;
  name: string;
  technique: string | null;
  dilution: string | null;
  layer_count: number | null;
  instructions: string | null;
  target_areas: string | null;
  approx_color: string | null;
  sort_order: number;
  recipe_step_paints: StepPaintRow[];
  user_step_progress: { recipe_version_id: string; is_done: boolean }[];
}
interface ZoneRow {
  id: string;
  name: string;
  sort_order: number;
  recipe_steps: StepRow[];
}
interface VersionRow {
  id: string;
  version_number: number;
  notes: string | null;
  recipe_zones: ZoneRow[];
}
interface RecipeRow {
  id: string;
  user_miniature_id: string;
  scheme_id: string | null;
  current_version_id: string | null;
  current_version: VersionRow | VersionRow[] | null;
}

function miniatureName(row: SchemeRow): string {
  const miniature = firstRelation(row.user_miniatures);
  return miniature?.custom_name?.trim() || miniature?.snapshot_name?.trim() || '';
}

function mapScheme(row: SchemeRow, recipeId: string | null): PaintingScheme {
  return {
    id: row.id,
    userId: row.user_id,
    userMiniatureId: row.user_miniature_id,
    miniatureName: miniatureName(row),
    kind: isSchemeKind(row.kind) ? row.kind : 'creative',
    name: row.name,
    description: row.description,
    style: row.style,
    difficulty: row.difficulty,
    summary: row.summary,
    recipeId,
    previewPath: row.preview_path,
    createdAt: row.created_at,
    updatedAt: row.updated_at,
  };
}

const SCHEME_SELECT = `
  id, user_id, user_miniature_id, kind, name, description, style, difficulty, summary,
  preview_path, created_at, updated_at,
  user_miniatures ( custom_name, snapshot_name ),
  painting_recipes!painting_recipes_scheme_id_fkey ( id )
`;

export async function listSchemes(): Promise<PaintingScheme[]> {
  const supabase = requireClient();
  const { data, error } = await supabase
    .from('painting_schemes')
    .select(SCHEME_SELECT)
    .order('updated_at', { ascending: false });
  throwIfError(error);
  const rows = (data ?? []) as SchemeRow[];
  return rows.map((row) => mapScheme(row, firstRelation(row.painting_recipes)?.id ?? null));
}

export async function listSchemesForMiniature(userMiniatureId: string): Promise<PaintingScheme[]> {
  const supabase = requireClient();
  const { data, error } = await supabase
    .from('painting_schemes')
    .select(SCHEME_SELECT)
    .eq('user_miniature_id', userMiniatureId)
    .order('updated_at', { ascending: false });
  throwIfError(error);
  const rows = (data ?? []) as SchemeRow[];
  return rows.map((row) => mapScheme(row, firstRelation(row.painting_recipes)?.id ?? null));
}

export async function getScheme(id: string): Promise<PaintingScheme | null> {
  const supabase = requireClient();
  const { data, error } = await supabase
    .from('painting_schemes')
    .select(SCHEME_SELECT)
    .eq('id', id)
    .maybeSingle();
  throwIfError(error);
  if (!data) {
    return null;
  }
  const row = data as SchemeRow;
  return mapScheme(row, firstRelation(row.painting_recipes)?.id ?? null);
}

export async function createScheme(input: {
  userMiniatureId: string;
  kind: SchemeKind;
  name: string;
  description: string;
  style: string;
  difficulty: string;
}): Promise<PaintingScheme> {
  const supabase = requireClient();
  const userId = await requireUserId();
  const { data, error } = await supabase
    .from('painting_schemes')
    .insert({
      user_id: userId,
      user_miniature_id: input.userMiniatureId,
      kind: input.kind,
      name: input.name.trim(),
      description: optionalText(input.description),
      style: optionalText(input.style),
      difficulty: optionalText(input.difficulty),
    })
    .select(SCHEME_SELECT)
    .single();
  if (error || !data) {
    throw new Error(error?.message ?? 'No se pudo guardar el esquema.');
  }
  return mapScheme(data as SchemeRow, null);
}

export async function updateScheme(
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
  const supabase = requireClient();
  const payload: Record<string, string | null> = {};
  if (patch.name !== undefined) {
    payload.name = patch.name.trim();
  }
  if (patch.description !== undefined) {
    payload.description = optionalText(patch.description);
  }
  if (patch.style !== undefined) {
    payload.style = optionalText(patch.style);
  }
  if (patch.difficulty !== undefined) {
    payload.difficulty = optionalText(patch.difficulty);
  }
  if (patch.summary !== undefined) {
    payload.summary = optionalText(patch.summary);
  }
  if (patch.kind !== undefined) {
    payload.kind = patch.kind;
  }
  const { data, error } = await supabase
    .from('painting_schemes')
    .update(payload)
    .eq('id', id)
    .select(SCHEME_SELECT)
    .single();
  if (error || !data) {
    throw new Error(error?.message ?? 'No se pudo actualizar el esquema.');
  }
  const row = data as SchemeRow;
  return mapScheme(row, firstRelation(row.painting_recipes)?.id ?? null);
}

export async function deleteScheme(id: string): Promise<void> {
  const supabase = requireClient();
  const { data: scheme } = await supabase
    .from('painting_schemes')
    .select('preview_path')
    .eq('id', id)
    .maybeSingle();
  const { error: recipeError } = await supabase.from('painting_recipes').delete().eq('scheme_id', id);
  throwIfError(recipeError);
  const { error } = await supabase.from('painting_schemes').delete().eq('id', id);
  throwIfError(error);
  if (scheme?.preview_path) {
    await supabase.storage.from('user-private').remove([scheme.preview_path]);
  }
}

export async function createRecipeForScheme(scheme: PaintingScheme): Promise<string> {
  if (scheme.recipeId) {
    return scheme.recipeId;
  }
  const supabase = requireClient();
  const userId = await requireUserId();
  const { data: recipe, error } = await supabase
    .from('painting_recipes')
    .insert({
      user_id: userId,
      user_miniature_id: scheme.userMiniatureId,
      scheme_id: scheme.id,
    })
    .select('id')
    .single();
  if (error || !recipe) {
    throw new Error(error?.message ?? 'No se pudo crear la receta.');
  }

  const { data: version, error: versionError } = await supabase
    .from('recipe_versions')
    .insert({
      recipe_id: recipe.id,
      user_id: userId,
      version_number: 1,
    })
    .select('id')
    .single();
  if (versionError || !version) {
    throw new Error(versionError?.message ?? 'No se pudo crear la versión de la receta.');
  }

  const { error: updateError } = await supabase
    .from('painting_recipes')
    .update({ current_version_id: version.id })
    .eq('id', recipe.id);
  throwIfError(updateError);
  return recipe.id;
}

/** Fetch the current version and its nested relations in a single RLS-protected read. */
export async function getRecipe(id: string): Promise<PaintingRecipe | null> {
  const { data, error } = await requireClient().from('painting_recipes')
    .select(`
      id, user_miniature_id, scheme_id, current_version_id,
      current_version:recipe_versions!painting_recipes_current_version_fk (
        id, version_number, notes,
        recipe_zones (
          id, name, sort_order,
          recipe_steps (
            id, name, technique, dilution, layer_count, instructions, target_areas, approx_color, sort_order,
            recipe_step_paints ( id, paint_id, manual_paint_label, parts, role, paints ( name, hex_approx ) ),
            user_step_progress ( recipe_version_id, is_done )
          )
        )
      )
    `)
    .eq('id', id).maybeSingle();
  throwIfError(error);
  if (!data) return null;
  const recipe = data as unknown as RecipeRow;
  const version = firstRelation(recipe.current_version);
  if (!version || version.id !== recipe.current_version_id) return null;
  const ordered = <T extends { sort_order: number; id: string }>(rows: T[]) =>
    [...rows].sort((a, b) => a.sort_order - b.sort_order || a.id.localeCompare(b.id));
  const zones: RecipeZone[] = ordered(version.recipe_zones ?? []).map((zone) => ({
    id: zone.id, name: zone.name, sortOrder: zone.sort_order,
    steps: ordered(zone.recipe_steps ?? []).map((step): RecipeStep => ({
      id: step.id, zoneId: zone.id, name: step.name, technique: step.technique,
      dilution: step.dilution, layerCount: step.layer_count, instructions: step.instructions,
      targetAreas: step.target_areas, approxColor: step.approx_color, sortOrder: step.sort_order,
      done: (step.user_step_progress ?? []).some((progress) =>
        progress.recipe_version_id === version.id && progress.is_done),
      paints: (step.recipe_step_paints ?? []).map((paint): RecipeStepPaint => {
        const catalog = firstRelation(paint.paints);
        return { id: paint.id, paintId: paint.paint_id, label: paint.manual_paint_label?.trim() || catalog?.name || '',
          hex: catalog?.hex_approx ?? null, parts: paint.parts, role: paint.role };
      }),
    })),
  }));
  return {
    id: recipe.id, userMiniatureId: recipe.user_miniature_id, schemeId: recipe.scheme_id,
    versionId: version.id, versionNumber: version.version_number, notes: version.notes, zones,
  };
}

export async function addRecipeZone(versionId: string, name: string, sortOrder: number): Promise<void> {
  const supabase = requireClient();
  const userId = await requireUserId();
  const { error } = await supabase.from('recipe_zones').insert({
    recipe_version_id: versionId,
    user_id: userId,
    name: name.trim(),
    sort_order: sortOrder,
  });
  throwIfError(error);
}

export async function addRecipeStep(
  zoneId: string,
  input: {
    name: string;
    technique?: string;
    instructions?: string;
    sortOrder: number;
  },
): Promise<void> {
  const supabase = requireClient();
  const userId = await requireUserId();
  const { error } = await supabase.from('recipe_steps').insert({
    recipe_zone_id: zoneId,
    user_id: userId,
    name: input.name.trim(),
    technique: optionalText(input.technique ?? ''),
    instructions: optionalText(input.instructions ?? ''),
    sort_order: input.sortOrder,
  });
  throwIfError(error);
}

export async function addStepPaint(
  stepId: string,
  input: { paintId: string | null; label: string; parts?: number | null },
): Promise<void> {
  const supabase = requireClient();
  const userId = await requireUserId();
  const parts = input.parts != null && input.parts > 0 ? input.parts : null;
  const { error } = await supabase.from('recipe_step_paints').insert({
    recipe_step_id: stepId,
    user_id: userId,
    paint_id: input.paintId,
    manual_paint_label: input.paintId ? null : optionalText(input.label),
    parts,
  });
  throwIfError(error);
}

export async function updateRecipeZone(id: string, name: string): Promise<void> {
  const supabase = requireClient();
  const { error } = await supabase
    .from('recipe_zones')
    .update({ name: name.trim() })
    .eq('id', id);
  throwIfError(error);
}

export async function deleteRecipeZone(id: string): Promise<void> {
  const supabase = requireClient();
  const { error } = await supabase.from('recipe_zones').delete().eq('id', id);
  throwIfError(error);
}

export async function updateRecipeZoneOrder(id: string, sortOrder: number): Promise<void> {
  const supabase = requireClient();
  const { error } = await supabase
    .from('recipe_zones')
    .update({ sort_order: sortOrder })
    .eq('id', id);
  throwIfError(error);
}

export async function updateRecipeStep(id: string, name: string): Promise<void> {
  const supabase = requireClient();
  const { error } = await supabase
    .from('recipe_steps')
    .update({ name: name.trim() })
    .eq('id', id);
  throwIfError(error);
}

export async function deleteRecipeStep(id: string): Promise<void> {
  const supabase = requireClient();
  const { error } = await supabase.from('recipe_steps').delete().eq('id', id);
  throwIfError(error);
}

export async function updateRecipeStepOrder(id: string, sortOrder: number): Promise<void> {
  const supabase = requireClient();
  const { error } = await supabase
    .from('recipe_steps')
    .update({ sort_order: sortOrder })
    .eq('id', id);
  throwIfError(error);
}

export async function updateStepPaintParts(id: string, parts: number | null): Promise<void> {
  const supabase = requireClient();
  const nextParts = parts != null && parts > 0 ? parts : null;
  const { error } = await supabase
    .from('recipe_step_paints')
    .update({ parts: nextParts })
    .eq('id', id);
  throwIfError(error);
}

export async function deleteStepPaint(id: string): Promise<void> {
  const supabase = requireClient();
  const { error } = await supabase.from('recipe_step_paints').delete().eq('id', id);
  throwIfError(error);
}
