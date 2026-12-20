export interface GeneratedPaint {
  label: string;
  parts: number | null;
  hex?: string | null;
}

export interface GeneratedLayer {
  name: string;
  paints: GeneratedPaint[];
}

export interface GeneratedPart {
  name: string;
  layers: GeneratedLayer[];
}

export interface GeneratedScheme {
  name: string;
  summary: string | null;
  style: string | null;
  difficulty: string | null;
  parts: GeneratedPart[];
}

export const GENERATED_SCHEME_KINDS = ['classic', 'alt1', 'alt2'] as const;
export type GeneratedSchemeKind = (typeof GENERATED_SCHEME_KINDS)[number];

export interface GeneratedSchemeOption extends GeneratedScheme {
  kind: GeneratedSchemeKind;
  previewUrl?: string | null;
  previewPath?: string | null;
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
    return [
      {
        label,
        parts: asPositiveNumber(paint.parts),
        hex: asOptionalText(paint.hex),
      },
    ];
  });
  if (paints.length === 0) {
    throw new Error(`La capa ${layerName} necesita una pintura o una mezcla.`);
  }
  return paints;
}

export function parseGeneratedScheme(value: unknown): GeneratedScheme {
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

export function parseGeneratedSchemeOptions(value: unknown): GeneratedSchemeOption[] {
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
      previewUrl: asOptionalText(option.previewUrl),
      previewPath: asOptionalText(option.previewPath),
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
