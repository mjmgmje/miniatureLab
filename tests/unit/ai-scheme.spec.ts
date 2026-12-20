import { describe, expect, it } from 'vitest';

import { parseGeneratedScheme, parseGeneratedSchemeOptions } from '@/domain/aiScheme';

describe('esquema generado', () => {
  it('acepta MiniParts, capas y mezclas con proporción', () => {
    const scheme = parseGeneratedScheme({
      name: 'Piel verdosa',
      summary: 'Base, sombra y luz',
      style: 'sucio',
      difficulty: 'media',
      parts: [
        {
          name: 'piel',
          layers: [
            {
              name: 'base',
              paints: [
                { label: 'Verde oliva', parts: 2 },
                { label: 'Marrón cuero', parts: 1 },
              ],
            },
          ],
        },
        {
          name: 'general',
          layers: [
            {
              name: 'imprimación',
              paints: [{ label: 'Negro', parts: 1 }],
            },
          ],
        },
      ],
    });
    expect(scheme.name).toBe('Piel verdosa');
    expect(scheme.parts[0]?.layers[0]?.paints).toEqual([
      { label: 'Verde oliva', parts: 2, hex: null },
      { label: 'Marrón cuero', parts: 1, hex: null },
    ]);
    expect(scheme.parts[1]?.name).toBe('general');
  });

  it('acepta zonas y pasos antiguos si traen pinturas', () => {
    const scheme = parseGeneratedScheme({
      name: 'Armadura',
      zones: [
        {
          name: 'garrote-cuero',
          steps: [
            {
              name: 'sombra',
              paints: [{ label: 'Marrón', parts: '1' }],
            },
          ],
        },
      ],
    });
    expect(scheme.parts[0]?.name).toBe('garrote-cuero');
    expect(scheme.parts[0]?.layers[0]?.paints[0]?.parts).toBe(1);
  });

  it('rechaza una respuesta sin MiniParts', () => {
    expect(() => parseGeneratedScheme({ name: 'Vacío', parts: [] })).toThrow(
      'La IA no devolvió MiniParts de pintura.',
    );
  });

  it('rechaza una capa sin pintura ni mezcla', () => {
    expect(() =>
      parseGeneratedScheme({
        name: 'Sin pintura',
        parts: [{ name: 'piel', layers: [{ name: 'base', paints: [] }] }],
      }),
    ).toThrow('La capa base necesita una pintura o una mezcla.');
  });

  it('acepta el clásico y las 2 alternativas', () => {
    const options = parseGeneratedSchemeOptions({
      options: [
        {
          kind: 'classic',
          name: 'Clásico',
          parts: [{ name: 'piel', layers: [{ name: 'base', paints: [{ label: 'Verde oliva', parts: 1 }] }] }],
        },
        {
          kind: 'alt1',
          name: 'Alternativa 1',
          parts: [{ name: 'piel', layers: [{ name: 'base', paints: [{ label: 'Marrón cuero', parts: 1 }] }] }],
        },
        {
          kind: 'alt2',
          name: 'Alternativa 2',
          parts: [{ name: 'piel', layers: [{ name: 'base', paints: [{ label: 'Gris', parts: 1 }] }] }],
        },
      ],
    });
    expect(options.map((entry) => entry.kind)).toEqual(['classic', 'alt1', 'alt2']);
    expect(options[0]?.name).toBe('Clásico');
  });

  it('rechaza una generación sin las 3 opciones', () => {
    expect(() => parseGeneratedSchemeOptions({ options: [] })).toThrow(
      'La IA no devolvió el esquema clásico y las 2 alternativas.',
    );
  });
});
