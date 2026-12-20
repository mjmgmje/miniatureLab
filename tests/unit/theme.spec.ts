import { describe, expect, it } from 'vitest';

import {
  DEFAULT_THEME,
  applyTheme,
  isAppTheme,
  persistTheme,
  readStoredTheme,
} from '@/domain/theme';

describe('tema', () => {
  it('acepta grafito y piedra clara', () => {
    expect(DEFAULT_THEME).toBe('grafito');
    expect(isAppTheme('grafito')).toBe(true);
    expect(isAppTheme('piedra')).toBe(true);
    expect(isAppTheme('dark')).toBe(false);
  });

  it('persiste y aplica el tema en el documento', () => {
    const memory = new Map<string, string>();
    const storage = {
      getItem: (key: string) => memory.get(key) ?? null,
      setItem: (key: string, value: string) => {
        memory.set(key, value);
      },
    };

    persistTheme('piedra', storage);
    expect(readStoredTheme(storage)).toBe('piedra');

    applyTheme('piedra');
    expect(document.documentElement.dataset.theme).toBe('piedra');
    expect(document.documentElement.classList.contains('ion-palette-dark')).toBe(false);

    applyTheme('grafito');
    expect(document.documentElement.dataset.theme).toBe('grafito');
    expect(document.documentElement.classList.contains('ion-palette-dark')).toBe(true);
  });
});
