import { optionalText } from '@/domain/customMiniature';
import {
  isSchemeKind,
  type PaintingRecipe,
  type PaintingScheme,
  type RecipeStep,
  type RecipeStepPaint,
  type RecipeZone,
  type SchemeKind,
} from '@/domain/lab';
import { requireClient, requireUserId } from '@/services/requireClient';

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
}

interface RecipeRow {
  id: string;
  user_miniature_id: string;
  scheme_id: string | null;
  current_version_id: string | null;
}

interface VersionRow {
  id: string;
  version_number: number;
  notes: string | null;
}

interface ZoneRow {
  id: string;
  name: string;
  sort_order: number;
}

interface StepRow {
  id: string;
  recipe_zone_id: string;
  name: string;
  technique: string | null;
  dilution: string | null;
  layer_count: number | null;
  instructions: string | null;
  target_areas: string | null;
  approx_color: string | null;
  sort_order: number;
}

interface StepPaintRow {
  id: string;
  recipe_step_id: string;
  paint_id: string | null;
  manual_paint_label: string | null;
  parts: number | null;
  role: string | null;
  paints: { name: string; hex_approx: string | null } | { name: string; hex_approx: string | null }[] | null;
}

interface ProgressRow {
  recipe_step_id: string;
  is_done: boolean;
}

function firstRelation<T>(value: T | T[] | null | undefined): T | null {
  if (!value) {
    return null;
  }
  return Array.isArray(value) ? (value[0] ?? null) : value;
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
  user_miniatures ( custom_name, snapshot_name )
`;

async function recipeIdsByScheme(): Promise<Map<string, string>> {
  const supabase = requireClient();
  const { data, error } = await supabase
    .from('painting_recipes')
    .select('id, scheme_id')
    .not('scheme_id', 'is', null);
  if (error) {
    throw new Error(error.message);
  }
  const map = new Map<string, string>();
  for (const row of data ?? []) {
    if (row.scheme_id) {
      map.set(row.scheme_id, row.id);
    }
  }
  return map;
}

export async function listSchemes(): Promise<PaintingScheme[]> {
  const supabase = requireClient();
  const [{ data, error }, recipes] = await Promise.all([
    supabase.from('painting_schemes').select(SCHEME_SELECT).order('updated_at', { ascending: false }),
    recipeIdsByScheme(),
  ]);
  if (error) {
    throw new Error(error.message);
  }
  return ((data ?? []) as SchemeRow[]).map((row) => mapScheme(row, recipes.get(row.id) ?? null));
}

export async function listSchemesForMiniature(userMiniatureId: string): Promise<PaintingScheme[]> {
  const supabase = requireClient();
  const [{ data, error }, recipes] = await Promise.all([
    supabase
      .from('painting_schemes')
      .select(SCHEME_SELECT)
      .eq('user_miniature_id', userMiniatureId)
      .order('updated_at', { ascending: false }),
    recipeIdsByScheme(),
  ]);
  if (error) {
    throw new Error(error.message);
  }
  return ((data ?? []) as SchemeRow[]).map((row) => mapScheme(row, recipes.get(row.id) ?? null));
}

export async function getScheme(id: string): Promise<PaintingScheme | null> {
  const supabase = requireClient();
  const { data, error } = await supabase
    .from('painting_schemes')
    .select(SCHEME_SELECT)
    .eq('id', id)
    .maybeSingle();
  if (error) {
    throw new Error(error.message);
  }
  if (!data) {
    return null;
  }
  const recipes = await recipeIdsByScheme();
  return mapScheme(data as SchemeRow, recipes.get(id) ?? null);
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
  const recipes = await recipeIdsByScheme();
  return mapScheme(data as SchemeRow, recipes.get(id) ?? null);
}

export async function deleteScheme(id: string): Promise<void> {
  const supabase = requireClient();
  const { data: scheme } = await supabase
    .from('painting_schemes')
    .select('preview_path')
    .eq('id', id)
    .maybeSingle();
  const { error: recipeError } = await supabase.from('painting_recipes').delete().eq('scheme_id', id);
  if (recipeError) {
    throw new Error(recipeError.message);
  }
  const { error } = await supabase.from('painting_schemes').delete().eq('id', id);
  if (error) {
    throw new Error(error.message);
  }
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
  if (updateError) {
    throw new Error(updateError.message);
  }
  return recipe.id;
}

export async function getRecipe(id: string): Promise<PaintingRecipe | null> {
  const supabase = requireClient();
  const { data, error } = await supabase
    .from('painting_recipes')
    .select('id, user_miniature_id, scheme_id, current_version_id')
    .eq('id', id)
    .maybeSingle();
  if (error) {
    throw new Error(error.message);
  }
  if (!data) {
    return null;
  }
  const recipe = data as RecipeRow;
  if (!recipe.current_version_id) {
    return null;
  }

  const { data: version, error: versionError } = await supabase
    .from('recipe_versions')
    .select('id, version_number, notes')
    .eq('id', recipe.current_version_id)
    .maybeSingle();
  if (versionError) {
    throw new Error(versionError.message);
  }
  if (!version) {
    return null;
  }

  const { data: zones, error: zoneError } = await supabase
    .from('recipe_zones')
    .select('id, name, sort_order')
    .eq('recipe_version_id', recipe.current_version_id)
    .order('sort_order', { ascending: true });
  if (zoneError) {
    throw new Error(zoneError.message);
  }

  const zoneRows = (zones ?? []) as ZoneRow[];
  const zoneIds = zoneRows.map((zone) => zone.id);
  let steps: StepRow[] = [];
  if (zoneIds.length > 0) {
    const { data: stepRows, error: stepError } = await supabase
      .from('recipe_steps')
      .select(
        'id, recipe_zone_id, name, technique, dilution, layer_count, instructions, target_areas, approx_color, sort_order',
      )
      .in('recipe_zone_id', zoneIds)
      .order('sort_order', { ascending: true });
    if (stepError) {
      throw new Error(stepError.message);
    }
    steps = (stepRows ?? []) as StepRow[];
  }

  const stepIds = steps.map((step) => step.id);
  let paints: StepPaintRow[] = [];
  let progress: ProgressRow[] = [];
  if (stepIds.length > 0) {
    const [{ data: paintRows, error: paintError }, { data: progressRows, error: progressError }] =
      await Promise.all([
        supabase
          .from('recipe_step_paints')
          .select('id, recipe_step_id, paint_id, manual_paint_label, parts, role, paints ( name, hex_approx )')
          .in('recipe_step_id', stepIds),
        supabase
          .from('user_step_progress')
          .select('recipe_step_id, is_done')
          .eq('recipe_version_id', recipe.current_version_id)
          .in('recipe_step_id', stepIds),
      ]);
    if (paintError) {
      throw new Error(paintError.message);
    }
    if (progressError) {
      throw new Error(progressError.message);
    }
    paints = (paintRows ?? []) as StepPaintRow[];
    progress = (progressRows ?? []) as ProgressRow[];
  }

  const done = new Set(progress.filter((row) => row.is_done).map((row) => row.recipe_step_id));
  const paintsByStep = new Map<string, RecipeStepPaint[]>();
  for (const row of paints) {
    const catalog = firstRelation(row.paints);
    const entry: RecipeStepPaint = {
      id: row.id,
      paintId: row.paint_id,
      label: row.manual_paint_label?.trim() || catalog?.name || '',
      hex: catalog?.hex_approx ?? null,
      parts: row.parts,
      role: row.role,
    };
    const list = paintsByStep.get(row.recipe_step_id) ?? [];
    list.push(entry);
    paintsByStep.set(row.recipe_step_id, list);
  }

  const mappedZones: RecipeZone[] = zoneRows.map((zone) => ({
    id: zone.id,
    name: zone.name,
    sortOrder: zone.sort_order,
    steps: steps
      .filter((step) => step.recipe_zone_id === zone.id)
      .map(
        (step): RecipeStep => ({
          id: step.id,
          zoneId: step.recipe_zone_id,
          name: step.name,
          technique: step.technique,
          dilution: step.dilution,
          layerCount: step.layer_count,
          instructions: step.instructions,
          targetAreas: step.target_areas,
          approxColor: step.approx_color,
          sortOrder: step.sort_order,
          done: done.has(step.id),
          paints: paintsByStep.get(step.id) ?? [],
        }),
      ),
  }));

  const versionRow = version as VersionRow;
  return {
    id: recipe.id,
    userMiniatureId: recipe.user_miniature_id,
    schemeId: recipe.scheme_id,
    versionId: versionRow.id,
    versionNumber: versionRow.version_number,
    notes: versionRow.notes,
    zones: mappedZones,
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
  if (error) {
    throw new Error(error.message);
  }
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
  if (error) {
    throw new Error(error.message);
  }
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
  if (error) {
    throw new Error(error.message);
  }
}

export async function updateRecipeZone(id: string, name: string): Promise<void> {
  const supabase = requireClient();
  const { error } = await supabase
    .from('recipe_zones')
    .update({ name: name.trim() })
    .eq('id', id);
  if (error) {
    throw new Error(error.message);
  }
}

export async function deleteRecipeZone(id: string): Promise<void> {
  const supabase = requireClient();
  const { error } = await supabase.from('recipe_zones').delete().eq('id', id);
  if (error) {
    throw new Error(error.message);
  }
}

export async function updateRecipeZoneOrder(id: string, sortOrder: number): Promise<void> {
  const supabase = requireClient();
  const { error } = await supabase
    .from('recipe_zones')
    .update({ sort_order: sortOrder })
    .eq('id', id);
  if (error) {
    throw new Error(error.message);
  }
}

export async function updateRecipeStep(id: string, name: string): Promise<void> {
  const supabase = requireClient();
  const { error } = await supabase
    .from('recipe_steps')
    .update({ name: name.trim() })
    .eq('id', id);
  if (error) {
    throw new Error(error.message);
  }
}

export async function deleteRecipeStep(id: string): Promise<void> {
  const supabase = requireClient();
  const { error } = await supabase.from('recipe_steps').delete().eq('id', id);
  if (error) {
    throw new Error(error.message);
  }
}

export async function updateRecipeStepOrder(id: string, sortOrder: number): Promise<void> {
  const supabase = requireClient();
  const { error } = await supabase
    .from('recipe_steps')
    .update({ sort_order: sortOrder })
    .eq('id', id);
  if (error) {
    throw new Error(error.message);
  }
}

export async function updateStepPaintParts(id: string, parts: number | null): Promise<void> {
  const supabase = requireClient();
  const nextParts = parts != null && parts > 0 ? parts : null;
  const { error } = await supabase
    .from('recipe_step_paints')
    .update({ parts: nextParts })
    .eq('id', id);
  if (error) {
    throw new Error(error.message);
  }
}

export async function deleteStepPaint(id: string): Promise<void> {
  const supabase = requireClient();
  const { error } = await supabase.from('recipe_step_paints').delete().eq('id', id);
  if (error) {
    throw new Error(error.message);
  }
}

export async function setStepDone(
  versionId: string,
  stepId: string,
  done: boolean,
): Promise<void> {
  const supabase = requireClient();
  const userId = await requireUserId();
  const { error } = await supabase.from('user_step_progress').upsert(
    {
      user_id: userId,
      recipe_step_id: stepId,
      recipe_version_id: versionId,
      is_done: done,
    },
    { onConflict: 'user_id,recipe_step_id,recipe_version_id' },
  );
  if (error) {
    throw new Error(error.message);
  }
}
