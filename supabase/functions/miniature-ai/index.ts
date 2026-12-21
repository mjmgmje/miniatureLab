import { createClient, type SupabaseClient } from 'https://esm.sh/@supabase/supabase-js@2.120.1';

const corsHeaders = {
  'Access-Control-Allow-Origin': '*',
  'Access-Control-Allow-Headers': 'authorization, x-client-info, apikey, content-type',
};

type AiAction = 'generate' | 'edit' | 'consult' | 'select';

interface GeneratedPaint {
  label: string;
  parts: number | null;
  hex?: string | null;
}

interface GeneratedLayer {
  name: string;
  paints: GeneratedPaint[];
}

interface GeneratedPart {
  name: string;
  layers: GeneratedLayer[];
}

interface GeneratedScheme {
  name: string;
  summary: string | null;
  style: string | null;
  difficulty: string | null;
  parts: GeneratedPart[];
}

const GENERATED_SCHEME_KINDS = ['classic', 'alt1', 'alt2'] as const;
type GeneratedSchemeKind = (typeof GENERATED_SCHEME_KINDS)[number];

interface GeneratedSchemeOption extends GeneratedScheme {
  kind: GeneratedSchemeKind;
  previewUrl?: string | null;
  previewPath?: string | null;
}

interface InventoryPaint {
  paintId: string | null;
  label: string;
  brand: string;
  hex: string | null;
}

function json(body: unknown, status = 200): Response {
  return new Response(JSON.stringify(body), {
    status,
    headers: { ...corsHeaders, 'Content-Type': 'application/json' },
  });
}

function asText(value: unknown): string {
  return typeof value === 'string' ? value.trim() : '';
}

function asOptionalText(value: unknown): string | null {
  const text = asText(value);
  return text || null;
}

function asPositiveNumber(value: unknown): number | null {
  const numeric = typeof value === 'string' && value.trim() ? Number(value) : value;
  if (typeof numeric !== 'number' || !Number.isFinite(numeric) || numeric <= 0) {
    return null;
  }
  return numeric;
}

function asList(value: unknown): unknown[] | null {
  return Array.isArray(value) ? value : null;
}

function parsePaints(value: unknown, layerName: string): GeneratedPaint[] {
  const paints = (asList(value) ?? []).flatMap((paintValue) => {
    if (!paintValue || typeof paintValue !== 'object') {
      return [];
    }
    const paint = paintValue as Record<string, unknown>;
    const label = asText(paint.label);
    if (!label) {
      return [];
    }
    return [{
      label,
      parts: asPositiveNumber(paint.parts),
    }];
  });
  if (paints.length === 0) {
    throw new Error(`La capa ${layerName} necesita una pintura o una mezcla.`);
  }
  return paints;
}

function parseGeneratedScheme(value: unknown): GeneratedScheme {
  if (!value || typeof value !== 'object') {
    throw new Error('La IA no devolvió un esquema válido.');
  }
  const raw = value as Record<string, unknown>;
  const name = asText(raw.name);
  if (!name) {
    throw new Error('La IA no devolvió un nombre de esquema.');
  }
  const partValues = asList(raw.parts) ?? asList(raw.zones);
  if (!partValues || partValues.length === 0) {
    throw new Error('La IA no devolvió MiniParts de pintura.');
  }

  const parts = partValues.map((partValue, partIndex) => {
    if (!partValue || typeof partValue !== 'object') {
      throw new Error('La IA devolvió una MiniPart inválida.');
    }
    const part = partValue as Record<string, unknown>;
    const partName = asText(part.name) || `MiniPart ${partIndex + 1}`;
    const layerValues = asList(part.layers) ?? asList(part.steps);
    if (!layerValues || layerValues.length === 0) {
      throw new Error(`La MiniPart ${partName} no tiene capas.`);
    }
    const layers = layerValues.map((layerValue, layerIndex) => {
      if (!layerValue || typeof layerValue !== 'object') {
        throw new Error('La IA devolvió una capa inválida.');
      }
      const layer = layerValue as Record<string, unknown>;
      const layerName = asText(layer.name) || `Capa ${layerIndex + 1}`;
      return {
        name: layerName,
        paints: parsePaints(layer.paints, layerName),
      };
    });
    return { name: partName, layers };
  });

  return {
    name,
    summary: asOptionalText(raw.summary),
    style: asOptionalText(raw.style),
    difficulty: asOptionalText(raw.difficulty),
    parts,
  };
}

function isGeneratedSchemeKind(value: string): value is GeneratedSchemeKind {
  return (GENERATED_SCHEME_KINDS as readonly string[]).includes(value);
}

function parseGeneratedSchemeOptions(value: unknown): GeneratedSchemeOption[] {
  if (!value || typeof value !== 'object') {
    throw new Error('La IA no devolvió opciones de esquema.');
  }
  const raw = value as Record<string, unknown>;
  const optionValues = asList(raw.options);
  if (!optionValues || optionValues.length < GENERATED_SCHEME_KINDS.length) {
    throw new Error('La IA no devolvió el esquema clásico y las 2 alternativas.');
  }

  const byKind = new Map<GeneratedSchemeKind, GeneratedSchemeOption>();
  optionValues.forEach((optionValue, index) => {
    if (!optionValue || typeof optionValue !== 'object') {
      throw new Error('La IA devolvió una opción de esquema inválida.');
    }
    const option = optionValue as Record<string, unknown>;
    const kindValue = asText(option.kind) || GENERATED_SCHEME_KINDS[index] || '';
    if (!isGeneratedSchemeKind(kindValue)) {
      throw new Error('La IA devolvió un tipo de esquema no válido.');
    }
    if (byKind.has(kindValue)) {
      throw new Error('La IA repitió una opción de esquema.');
    }
    byKind.set(kindValue, {
      kind: kindValue,
      ...parseGeneratedScheme(option),
    });
  });

  return GENERATED_SCHEME_KINDS.map((kind) => {
    const option = byKind.get(kind);
    if (!option) {
      throw new Error('La IA no devolvió el esquema clásico y las 2 alternativas.');
    }
    return option;
  });
}

function firstRelation<T>(value: T | T[] | null | undefined): T | null {
  if (!value) {
    return null;
  }
  return Array.isArray(value) ? (value[0] ?? null) : value;
}

function normalize(value: string): string {
  return value.trim().toLocaleLowerCase('es');
}

async function loadInventory(client: SupabaseClient): Promise<InventoryPaint[]> {
  const { data, error } = await client
    .from('user_paints')
    .select('paint_id, manual_brand, manual_name, manual_hex, paints ( name, hex_approx, paint_brands ( name ) )');
  if (error) {
    throw new Error(error.message);
  }
  return (data ?? []).map((row) => {
    const catalog = firstRelation(row.paints as { name: string; hex_approx: string | null; paint_brands: { name: string } | { name: string }[] | null } | null);
    const brand = firstRelation(catalog?.paint_brands);
    return {
      paintId: row.paint_id,
      label: asText(row.manual_name) || asText(catalog?.name),
      brand: asText(row.manual_brand) || asText(brand?.name),
      hex: asText(row.manual_hex) || asText(catalog?.hex_approx) || null,
    };
  }).filter((paint) => paint.label);
}

async function loadCatalogPaints(client: SupabaseClient): Promise<InventoryPaint[]> {
  const paints: InventoryPaint[] = [];
  const pageSize = 1000;
  for (let from = 0; ; from += pageSize) {
    const { data, error } = await client
      .from('paints')
      .select('id, name, hex_approx, paint_brands ( name )')
      .order('name', { ascending: true })
      .range(from, from + pageSize - 1);
    if (error) {
      throw new Error(error.message);
    }
    const page = data ?? [];
    for (const row of page) {
      const brand = firstRelation(row.paint_brands as { name: string } | { name: string }[] | null);
      const label = asText(row.name);
      if (!label) {
        continue;
      }
      paints.push({
        paintId: row.id,
        label,
        brand: asText(brand?.name),
        hex: asText(row.hex_approx) || null,
      });
    }
    if (page.length < pageSize) {
      break;
    }
  }
  return paints;
}

function paintListText(paints: InventoryPaint[]): string {
  return paints
    .map((paint) => `- ${paint.brand ? `${paint.brand} · ` : ''}${paint.label}`)
    .join('\n');
}

function paintLookupNames(label: string): string[] {
  const names = [label.trim()];
  const separator = label.lastIndexOf('·');
  if (separator >= 0) {
    const tail = label.slice(separator + 1).trim();
    if (tail) {
      names.push(tail);
    }
  }
  return [...new Set(names.filter(Boolean))];
}

async function matchCatalogPaint(
  client: SupabaseClient,
  label: string,
  inventory: InventoryPaint[] = [],
): Promise<{ id: string; name: string; hex: string | null } | null> {
  for (const name of paintLookupNames(label)) {
    const owned = inventory.find((paint) =>
      paint.paintId && paintLookupNames(paint.label).some((entry) => normalize(entry) === normalize(name)),
    );
    if (owned?.paintId) {
      return { id: owned.paintId, name: owned.label, hex: owned.hex };
    }
    const { data, error } = await client
      .from('paints')
      .select('id, name, hex_approx')
      .ilike('name', name);
    if (error) {
      throw new Error(error.message);
    }
    const match = (data ?? []).find((row) => asText(row.hex_approx)) ?? data?.[0];
    if (match) {
      return { id: match.id, name: match.name, hex: match.hex_approx };
    }
  }
  return null;
}

function resolveImageModel(): string {
  return Deno.env.get('OPENAI_IMAGE_MODEL') || 'gpt-image-2.6-flare';
}

function schemePreviewPrompt(
  miniatureName: string,
  option: GeneratedSchemeOption,
  hasPhoto: boolean,
): string {
  const parts = option.parts.map((part) => {
    const layers = part.layers.map((layer) => {
      const paints = layer.paints.map((paint) => {
        const mix = paint.parts != null ? `${paint.parts} ` : '';
        return paint.hex ? `${mix}${paint.label} (${paint.hex})` : `${mix}${paint.label}`;
      }).join(', ');
      return `${layer.name}: ${paints}`;
    }).join('; ');
    return `${part.name}: ${layers}`;
  }).join('. ');
  return [
    hasPhoto
      ? `Edita la foto adjunta de ${miniatureName}. Esa foto es la miniatura real.`
      : `Pinta una miniatura de ${miniatureName} siguiendo este esquema.`,
    hasPhoto
      ? 'Conserva exactamente la misma escultura, pose, armas, peana, encuadre y fondo. Cambia solo los colores de la pintura. No dibujes otra figura.'
      : 'Muestra la figura ya pintada, sin texto y sin cambiar el modelo.',
    parts,
  ].join(' ');
}

async function generateSchemePreview(input: {
  apiKey: string;
  image: string | null;
  prompt: string;
}): Promise<Uint8Array> {
  const endpoint = input.image
    ? 'https://api.openai.com/v1/images/edits'
    : 'https://api.openai.com/v1/images/generations';
  const response = await fetch(endpoint, {
    method: 'POST',
    headers: {
      Authorization: `Bearer ${input.apiKey}`,
      'Content-Type': 'application/json',
    },
    body: JSON.stringify({
      model: resolveImageModel(),
      prompt: input.prompt,
      size: '1024x1024',
      ...(input.image ? { images: [{ image_url: input.image }] } : {}),
    }),
  });
  const payload = await response.json() as {
    error?: { message?: string };
    data?: Array<{ b64_json?: string }>;
  };
  if (!response.ok) {
    throw new Error(payload.error?.message || 'OpenAI no pudo generar la imagen del esquema.');
  }
  const encoded = payload.data?.[0]?.b64_json?.trim() ?? '';
  if (!encoded) {
    throw new Error('OpenAI devolvió una imagen vacía.');
  }
  const binary = atob(encoded);
  const bytes = new Uint8Array(binary.length);
  for (let index = 0; index < binary.length; index += 1) {
    bytes[index] = binary.charCodeAt(index);
  }
  return bytes;
}

async function storeSchemePreview(
  client: SupabaseClient,
  userId: string,
  miniatureId: string,
  kind: GeneratedSchemeKind,
  bytes: Uint8Array,
): Promise<{ previewPath: string; previewUrl: string | null }> {
  const previewPath = `${userId}/scheme-previews/${miniatureId}/${kind}-${crypto.randomUUID()}.png`;
  const { error } = await client.storage.from('user-private').upload(previewPath, bytes, {
    contentType: 'image/png',
    upsert: true,
  });
  if (error) {
    throw new Error(error.message);
  }
  const { data } = await client.storage.from('user-private').createSignedUrl(previewPath, 60 * 30);
  return { previewPath, previewUrl: data?.signedUrl ?? null };
}

async function enrichSchemeOption(
  client: SupabaseClient,
  option: GeneratedSchemeOption,
  inventory: InventoryPaint[],
): Promise<GeneratedSchemeOption> {
  const parts: GeneratedPart[] = [];
  for (const part of option.parts) {
    const layers: GeneratedLayer[] = [];
    for (const layer of part.layers) {
      const paints: GeneratedPaint[] = [];
      for (const paint of layer.paints) {
        const owned = inventory.find((entry) =>
          paintLookupNames(paint.label).some((name) => normalize(entry.label) === normalize(name)),
        );
        const catalog = owned?.hex
          ? { hex: owned.hex }
          : await matchCatalogPaint(client, paint.label, inventory);
        paints.push({
          ...paint,
          hex: owned?.hex || catalog?.hex || null,
        });
      }
      layers.push({ ...layer, paints });
    }
    parts.push({ ...part, layers });
  }
  return { ...option, parts };
}

function imageMime(path: string): string {
  const name = path.toLowerCase();
  if (name.endsWith('.png')) {
    return 'image/png';
  }
  if (name.endsWith('.webp')) {
    return 'image/webp';
  }
  return 'image/jpeg';
}

function bytesToDataUrl(bytes: Uint8Array, path: string): string {
  let binary = '';
  const chunkSize = 0x8000;
  for (let offset = 0; offset < bytes.length; offset += chunkSize) {
    binary += String.fromCharCode(...bytes.subarray(offset, offset + chunkSize));
  }
  return `data:${imageMime(path)};base64,${btoa(binary)}`;
}

async function downloadImageDataUrl(
  client: SupabaseClient,
  bucket: 'user-private' | 'catalog-reference',
  path: string | null,
): Promise<string | null> {
  if (!path) {
    return null;
  }
  const { data, error } = await client.storage.from(bucket).download(path);
  if (error || !data) {
    return null;
  }
  return bytesToDataUrl(new Uint8Array(await data.arrayBuffer()), path);
}

function isRemoteImageUrl(value: string): boolean {
  return /^https:\/\/.+\.(png|jpe?g|webp)(\?.*)?$/i.test(value);
}

/**
 * The preview edit needs the same photo the user sees.
 * A custom upload wins; otherwise the catalog reference image is used.
 */
async function loadMiniatureImage(
  client: SupabaseClient,
  miniature: { custom_image_path: string | null; catalog_miniature_id: string | null },
): Promise<string | null> {
  const custom = await downloadImageDataUrl(client, 'user-private', miniature.custom_image_path);
  if (custom) {
    return custom;
  }
  if (!miniature.catalog_miniature_id) {
    return null;
  }
  const { data, error } = await client
    .from('catalog_assets')
    .select('storage_path, external_url')
    .eq('catalog_miniature_id', miniature.catalog_miniature_id)
    .eq('kind', 'reference_image')
    .eq('is_available', true);
  if (error) {
    throw new Error(error.message);
  }
  for (const asset of data ?? []) {
    const path = asText(asset.storage_path);
    const stored = path.startsWith('miniset/')
      ? await downloadImageDataUrl(client, 'catalog-reference', path)
      : await downloadImageDataUrl(client, 'user-private', path);
    if (stored) {
      return stored;
    }
    const external = asText(asset.external_url);
    if (isRemoteImageUrl(external)) {
      return external;
    }
  }
  return null;
}

function resolveModel(): string {
  return Deno.env.get('OPENAI_MODEL')
    || Deno.env.get('OPENAI_TEXT_MODEL')
    || 'gpt-6-luna';
}

function parseModelJson(content: string): unknown {
  const trimmed = content.trim()
    .replace(/^```json\s*/i, '')
    .replace(/^```\s*/, '')
    .replace(/\s*```$/, '');
  return JSON.parse(trimmed);
}

async function callOpenAi(input: {
  apiKey: string;
  model: string;
  messages: Array<Record<string, unknown>>;
  json: boolean;
}): Promise<{ content: string; inputTokens: number; outputTokens: number }> {
  const response = await fetch('https://api.openai.com/v1/chat/completions', {
    method: 'POST',
    headers: {
      Authorization: `Bearer ${input.apiKey}`,
      'Content-Type': 'application/json',
    },
    body: JSON.stringify({
      model: input.model,
      reasoning_effort: 'none',
      response_format: input.json ? { type: 'json_object' } : undefined,
      messages: input.messages,
    }),
  });
  const payload = await response.json() as {
    error?: { message?: string };
    choices?: Array<{ message?: { content?: string } }>;
    usage?: { prompt_tokens?: number; completion_tokens?: number };
  };
  if (!response.ok) {
    throw new Error(payload.error?.message || 'OpenAI no pudo completar la petición.');
  }
  const content = payload.choices?.[0]?.message?.content?.trim() ?? '';
  if (!content) {
    throw new Error('OpenAI devolvió una respuesta vacía.');
  }
  return {
    content,
    inputTokens: payload.usage?.prompt_tokens ?? 0,
    outputTokens: payload.usage?.completion_tokens ?? 0,
  };
}

async function recordUsage(
  admin: SupabaseClient,
  userId: string,
  functionName: string,
  inputTokens: number,
  outputTokens: number,
): Promise<void> {
  await admin.from('ai_usage').insert({
    user_id: userId,
    function_name: functionName,
    input_tokens: inputTokens,
    output_tokens: outputTokens,
  });
}

async function nextSchemeKind(
  client: SupabaseClient,
  miniatureId: string,
): Promise<'classic' | 'alt1' | 'alt2' | 'creative'> {
  const { data, error } = await client
    .from('painting_schemes')
    .select('kind')
    .eq('user_miniature_id', miniatureId);
  if (error) {
    throw new Error(error.message);
  }
  const used = new Set((data ?? []).map((row) => row.kind));
  for (const kind of ['classic', 'alt1', 'alt2', 'creative'] as const) {
    if (!used.has(kind)) {
      return kind;
    }
  }
  return 'creative';
}

async function writeScheme(
  client: SupabaseClient,
  userId: string,
  miniatureId: string,
  generated: GeneratedScheme,
  inventory: InventoryPaint[],
  existingSchemeId: string | null,
  kind?: GeneratedSchemeKind,
  previewPath?: string | null,
): Promise<{ schemeId: string; recipeId: string }> {
  let schemeId = existingSchemeId;
  if (!schemeId) {
    const { data, error } = await client
      .from('painting_schemes')
      .insert({
        user_id: userId,
        user_miniature_id: miniatureId,
        kind: kind ?? await nextSchemeKind(client, miniatureId),
        name: generated.name,
        summary: generated.summary,
        style: generated.style,
        difficulty: generated.difficulty,
        preview_path: previewPath ?? null,
      })
      .select('id')
      .single();
    if (error || !data) {
      throw new Error(error?.message ?? 'No se pudo guardar el esquema.');
    }
    schemeId = data.id;
  } else {
    const { error } = await client
      .from('painting_schemes')
      .update({
        name: generated.name,
        summary: generated.summary,
        style: generated.style,
        difficulty: generated.difficulty,
        preview_path: previewPath ?? null,
      })
      .eq('id', schemeId);
    if (error) {
      throw new Error(error.message);
    }
  }

  const { data: existingRecipe } = await client
    .from('painting_recipes')
    .select('id, current_version_id')
    .eq('scheme_id', schemeId)
    .maybeSingle();

  let recipeId = existingRecipe?.id ?? null;
  if (!recipeId) {
    const { data, error } = await client
      .from('painting_recipes')
      .insert({
        user_id: userId,
        user_miniature_id: miniatureId,
        scheme_id: schemeId,
      })
      .select('id')
      .single();
    if (error || !data) {
      throw new Error(error?.message ?? 'No se pudo crear la receta.');
    }
    recipeId = data.id;
  }

  const { data: versions, error: versionListError } = await client
    .from('recipe_versions')
    .select('version_number')
    .eq('recipe_id', recipeId)
    .order('version_number', { ascending: false })
    .limit(1);
  if (versionListError) {
    throw new Error(versionListError.message);
  }
  const nextVersion = (versions?.[0]?.version_number ?? 0) + 1;
  const { data: version, error: versionError } = await client
    .from('recipe_versions')
    .insert({
      recipe_id: recipeId,
      user_id: userId,
      version_number: nextVersion,
      notes: generated.summary,
    })
    .select('id')
    .single();
  if (versionError || !version) {
    throw new Error(versionError?.message ?? 'No se pudo crear la versión de la receta.');
  }

  for (const [partIndex, part] of generated.parts.entries()) {
    const { data: zoneRow, error: zoneError } = await client
      .from('recipe_zones')
      .insert({
        recipe_version_id: version.id,
        user_id: userId,
        name: part.name,
        sort_order: partIndex,
      })
      .select('id')
      .single();
    if (zoneError || !zoneRow) {
      throw new Error(zoneError?.message ?? 'No se pudo guardar una MiniPart.');
    }
    for (const [layerIndex, layer] of part.layers.entries()) {
      const { data: stepRow, error: stepError } = await client
        .from('recipe_steps')
        .insert({
          recipe_zone_id: zoneRow.id,
          user_id: userId,
          name: layer.name,
          sort_order: layerIndex,
        })
        .select('id')
        .single();
      if (stepError || !stepRow) {
        throw new Error(stepError?.message ?? 'No se pudo guardar una capa.');
      }
      for (const paint of layer.paints) {
        const owned = inventory.find((entry) =>
          paintLookupNames(paint.label).some((name) => normalize(entry.label) === normalize(name)),
        );
        const catalog = owned?.paintId
          ? { id: owned.paintId, name: owned.label, hex: owned.hex }
          : await matchCatalogPaint(client, paint.label, inventory);
        const { error: paintError } = await client.from('recipe_step_paints').insert({
          recipe_step_id: stepRow.id,
          user_id: userId,
          paint_id: catalog?.id ?? null,
          manual_paint_label: catalog?.id ? null : paint.label,
          parts: paint.parts,
        });
        if (paintError) {
          throw new Error(paintError.message);
        }
      }
    }
  }

  const { error: currentError } = await client
    .from('painting_recipes')
    .update({ current_version_id: version.id })
    .eq('id', recipeId);
  if (currentError) {
    throw new Error(currentError.message);
  }

  return { schemeId: schemeId!, recipeId };
}

async function ensureConversation(
  client: SupabaseClient,
  userId: string,
  miniatureId: string,
): Promise<string> {
  const { data: existing, error } = await client
    .from('ai_conversations')
    .select('id')
    .eq('user_miniature_id', miniatureId)
    .maybeSingle();
  if (error) {
    throw new Error(error.message);
  }
  if (existing) {
    return existing.id;
  }
  const { data, error: insertError } = await client
    .from('ai_conversations')
    .insert({ user_id: userId, user_miniature_id: miniatureId })
    .select('id')
    .single();
  if (insertError || !data) {
    throw new Error(insertError?.message ?? 'No se pudo abrir la conversación.');
  }
  return data.id;
}

Deno.serve(async (req) => {
  if (req.method === 'OPTIONS') {
    return new Response('ok', { headers: corsHeaders });
  }

  try {
    const apiKey = Deno.env.get('OPENAI_API_KEY') ?? '';
    const supabaseUrl = Deno.env.get('SUPABASE_URL') ?? '';
    const anonKey = Deno.env.get('SUPABASE_ANON_KEY') ?? '';
    const serviceKey = Deno.env.get('SUPABASE_SERVICE_ROLE_KEY') ?? '';
    if (!apiKey || !supabaseUrl || !anonKey) {
      return json({ error: 'La IA no está configurada en el servidor. No se simulan esquemas ni respuestas.' }, 503);
    }

    const authHeader = req.headers.get('Authorization') ?? '';
    const userClient = createClient(supabaseUrl, anonKey, {
      global: { headers: { Authorization: authHeader } },
    });
    const { data: userData, error: userError } = await userClient.auth.getUser();
    if (userError || !userData.user) {
      return json({ error: 'Hace falta una sesión autorizada.' }, 401);
    }

    const body = await req.json() as {
      miniatureId?: string;
      action?: AiAction;
      prompt?: string;
      schemeId?: string;
      scheme?: unknown;
    };
    const miniatureId = asText(body.miniatureId);
    const action = body.action;
    const prompt = asText(body.prompt);
    if (
      !miniatureId
      || (action !== 'generate' && action !== 'edit' && action !== 'consult' && action !== 'select')
    ) {
      return json({ error: 'La petición de IA no es válida.' }, 400);
    }

    const { data: miniature, error: miniatureError } = await userClient
      .from('user_miniatures')
      .select('id, catalog_miniature_id, custom_name, snapshot_name, custom_description, custom_scheme, custom_image_path, notes')
      .eq('id', miniatureId)
      .maybeSingle();
    if (miniatureError) {
      throw new Error(miniatureError.message);
    }
    if (!miniature) {
      return json({ error: 'Esta miniatura no está en tu colección.' }, 404);
    }

    const inventory = await loadInventory(userClient);
    const catalog = action === 'select' ? [] : await loadCatalogPaints(userClient);
    if (action === 'select') {
      const selected = parseGeneratedScheme(body.scheme);
      const kindValue = body.scheme && typeof body.scheme === 'object'
        ? asText((body.scheme as Record<string, unknown>).kind)
        : '';
      const kind = kindValue === 'classic' || kindValue === 'alt1' || kindValue === 'alt2'
        ? kindValue
        : 'classic';
      const previewPath = body.scheme && typeof body.scheme === 'object'
        ? asText((body.scheme as Record<string, unknown>).previewPath)
        : '';
      const ownedPreview = previewPath.startsWith(`${userData.user.id}/`) ? previewPath : null;
      const saved = await writeScheme(
        userClient,
        userData.user.id,
        miniatureId,
        selected,
        inventory,
        null,
        kind,
        ownedPreview,
      );
      return json(saved);
    }
    const image = await loadMiniatureImage(userClient, miniature);
    const miniatureName = asText(miniature.custom_name) || asText(miniature.snapshot_name) || 'Miniatura';
    const inventoryText = inventory.length
      ? paintListText(inventory)
      : 'El inventario está vacío.';
    const catalogText = catalog.length
      ? paintListText(catalog)
      : 'El catálogo de pinturas no está disponible.';
    const model = resolveModel();
    const admin = serviceKey ? createClient(supabaseUrl, serviceKey) : null;

    if (action === 'consult') {
      if (!prompt) {
        return json({ error: 'Escribe una consulta.' }, 400);
      }
      const conversationId = await ensureConversation(userClient, userData.user.id, miniatureId);
      const { data: history, error: historyError } = await userClient
        .from('ai_messages')
        .select('role, content')
        .eq('conversation_id', conversationId)
        .order('created_at', { ascending: true });
      if (historyError) {
        throw new Error(historyError.message);
      }
      const { error: userMessageError } = await userClient.from('ai_messages').insert({
        conversation_id: conversationId,
        user_id: userData.user.id,
        role: 'user',
        content: prompt,
      });
      if (userMessageError) {
        throw new Error(userMessageError.message);
      }

      const messages: Array<Record<string, unknown>> = [
        {
          role: 'system',
          content:
            'Eres el asistente de pintura de MiniatureLab. Responde en español, con consejos concretos sobre MiniParts, capas y pinturas o mezclas. Usa solo nombres exactos del inventario o del catálogo. No inventes nombres, referencias ni colores hex. Si no conoces una pintura, dilo.',
        },
        {
          role: 'user',
          content: [
            `Miniatura: ${miniatureName}`,
            miniature.custom_description ? `Descripción: ${miniature.custom_description}` : '',
            miniature.custom_scheme ? `Notas de esquema: ${miniature.custom_scheme}` : '',
            `Inventario:\n${inventoryText}`,
            `Catálogo:\n${catalogText}`,
          ].filter(Boolean).join('\n'),
        },
        ...(history ?? []).map((entry) => ({ role: entry.role, content: entry.content })),
        {
          role: 'user',
          content: image
            ? [
                { type: 'text', text: prompt },
                { type: 'image_url', image_url: { url: image } },
              ]
            : prompt,
        },
      ];
      const completion = await callOpenAi({ apiKey, model, messages, json: false });
      const { error: assistantError } = await userClient.from('ai_messages').insert({
        conversation_id: conversationId,
        user_id: userData.user.id,
        role: 'assistant',
        content: completion.content,
      });
      if (assistantError) {
        throw new Error(assistantError.message);
      }
      if (admin) {
        await recordUsage(admin, userData.user.id, 'consult', completion.inputTokens, completion.outputTokens);
      }
      return json({ reply: completion.content });
    }

    if (action === 'edit' && !prompt) {
      return json({ error: 'Explica cómo quieres cambiar el esquema.' }, 400);
    }

    let currentScheme: GeneratedScheme | null = null;
    let existingSchemeId = asText(body.schemeId) || null;
    if (action === 'edit') {
      if (!existingSchemeId) {
        return json({ error: 'No hay un esquema que editar.' }, 400);
      }
      const { data: scheme, error: schemeError } = await userClient
        .from('painting_schemes')
        .select('id, name, summary, style, difficulty')
        .eq('id', existingSchemeId)
        .maybeSingle();
      if (schemeError) {
        throw new Error(schemeError.message);
      }
      if (!scheme) {
        return json({ error: 'Este esquema no existe.' }, 404);
      }
      const { data: recipe } = await userClient
        .from('painting_recipes')
        .select('current_version_id')
        .eq('scheme_id', scheme.id)
        .maybeSingle();
      const parts: GeneratedPart[] = [];
      if (recipe?.current_version_id) {
        const { data: zoneRows } = await userClient
          .from('recipe_zones')
          .select('id, name')
          .eq('recipe_version_id', recipe.current_version_id)
          .order('sort_order', { ascending: true });
        for (const zone of zoneRows ?? []) {
          const { data: stepRows } = await userClient
            .from('recipe_steps')
            .select('id, name')
            .eq('recipe_zone_id', zone.id)
            .order('sort_order', { ascending: true });
          const layers: GeneratedLayer[] = [];
          for (const step of stepRows ?? []) {
            const { data: paintRows } = await userClient
              .from('recipe_step_paints')
              .select('manual_paint_label, parts, paints ( name )')
              .eq('recipe_step_id', step.id);
            layers.push({
              name: step.name,
              paints: (paintRows ?? []).map((paint) => ({
                label: asText(paint.manual_paint_label) || asText(firstRelation(paint.paints as { name: string } | { name: string }[] | null)?.name),
                parts: typeof paint.parts === 'number' ? paint.parts : asPositiveNumber(paint.parts),
              })),
            });
          }
          parts.push({ name: zone.name, layers });
        }
      }
      currentScheme = {
        name: scheme.name,
        summary: scheme.summary,
        style: scheme.style,
        difficulty: scheme.difficulty,
        parts,
      };
    } else {
      existingSchemeId = null;
    }

    const userContent: Array<Record<string, unknown>> = [
      {
        type: 'text',
        text: [
          action === 'edit'
            ? `Edita el esquema de pintura de ${miniatureName}.`
            : `Genera 3 opciones de esquema de pintura para ${miniatureName}: classic, alt1 y alt2.`,
          prompt ? `Indicaciones: ${prompt}` : '',
          miniature.custom_description ? `Descripción: ${miniature.custom_description}` : '',
          miniature.custom_scheme ? `Notas previas: ${miniature.custom_scheme}` : '',
          currentScheme ? `Esquema actual: ${JSON.stringify(currentScheme)}` : '',
          `Pinturas del inventario, el usuario ya las tiene:\n${inventoryText}`,
          `Pinturas del catálogo, usa el nombre exacto:\n${catalogText}`,
          action === 'edit'
            ? 'Devuelve solo JSON con name, summary, style, difficulty y parts[]. Cada MiniPart tiene name libre y layers[]. Tú decides las capas de cada MiniPart. Cada capa tiene name libre y paints[]. Cada pintura tiene label y parts. parts es la proporción de la mezcla; usa 1 o null si la capa lleva una sola pintura. Prioriza las pinturas del inventario y usa el catálogo solo si el inventario no cubre esa capa.'
            : 'Devuelve solo JSON con options[]. options tiene exactamente 3 esquemas: kind classic, kind alt1 y kind alt2. classic interpreta la miniatura de la forma más fiel o tradicional según la foto y puede usar el catálogo. alt1 y alt2 son alternativas distintas entre sí y distintas del clásico. alt1 y alt2 priorizan las pinturas del inventario: usa un nombre exacto del inventario siempre que cubra esa capa, y el catálogo solo si el inventario no tiene una pintura que sirva. Cada opción tiene name, summary, style, difficulty y parts[]. Cada MiniPart tiene name libre y layers[]. Tú decides las capas de cada MiniPart. Cada capa tiene name libre y paints[]. Cada pintura tiene label y parts. parts es la proporción de la mezcla; usa 1 o null si la capa lleva una sola pintura.',
          'Los nombres de MiniPart son texto libre, por ejemplo piel, garrote-cuero o general. Si hay imprimación, lavado global, barniz u otro trabajo que no es de una pieza, ponlo en una MiniPart llamada general.',
          'Usa solo nombres exactos del inventario o del catálogo. No inventes nombres descriptivos como Marrón rojizo o Verde oliva apagado. No inventes referencias ni colores hex.',
        ].filter(Boolean).join('\n'),
      },
    ];
    if (image) {
      userContent.push({ type: 'image_url', image_url: { url: image } });
    }

    const completion = await callOpenAi({
      apiKey,
      model,
      json: true,
      messages: [
        {
          role: 'system',
          content: action === 'edit'
            ? 'Eres un pintor de miniaturas. Devuelve únicamente un objeto JSON válido: miniatura, MiniParts, capas, y en cada capa una pintura o una mezcla con proporciones.'
            : 'Eres un pintor de miniaturas. Devuelve únicamente un objeto JSON válido con 3 opciones: classic, alt1 y alt2. Cada opción tiene MiniParts, capas, y en cada capa una pintura o una mezcla con proporciones.',
        },
        { role: 'user', content: userContent },
      ],
    });
    if (action === 'generate') {
      const parsed = parseGeneratedSchemeOptions(parseModelJson(completion.content));
      const options: GeneratedSchemeOption[] = [];
      for (const option of parsed) {
        options.push(await enrichSchemeOption(userClient, option, inventory));
      }
      await Promise.all(options.map(async (option, index) => {
        try {
          const bytes = await generateSchemePreview({
            apiKey,
            image,
            prompt: schemePreviewPrompt(miniatureName, option, Boolean(image)),
          });
          const stored = await storeSchemePreview(
            userClient,
            userData.user.id,
            miniatureId,
            option.kind,
            bytes,
          );
          options[index] = { ...option, ...stored };
        } catch (previewError) {
          console.error(previewError);
        }
      }));
      if (admin) {
        await recordUsage(admin, userData.user.id, action, completion.inputTokens, completion.outputTokens);
      }
      return json({ options });
    }
    const generated = parseGeneratedScheme(parseModelJson(completion.content));
    const saved = await writeScheme(
      userClient,
      userData.user.id,
      miniatureId,
      generated,
      inventory,
      existingSchemeId,
    );
    if (admin) {
      await recordUsage(admin, userData.user.id, action, completion.inputTokens, completion.outputTokens);
    }
    return json(saved);
  } catch (error) {
    console.error(error);
    const message = error instanceof Error ? error.message : 'No se pudo completar la petición de IA.';
    return json({ error: message }, 500);
  }
});
