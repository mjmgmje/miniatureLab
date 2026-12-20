import { describe, expect, it } from 'vitest';

import { DEFAULT_LOCALE, i18n, SUPPORTED_LOCALES } from '@/i18n';
import en from '@/i18n/locales/en';
import es from '@/i18n/locales/es';

function collectKeys(value: unknown, prefix = ''): string[] {
  if (typeof value !== 'object' || value === null) {
    return prefix ? [prefix] : [];
  }

  return Object.entries(value).flatMap(([key, nested]) => {
    const nextPrefix = prefix ? `${prefix}.${key}` : key;
    return collectKeys(nested, nextPrefix);
  });
}

describe('i18n', () => {
  it('usa español por defecto', () => {
    expect(DEFAULT_LOCALE).toBe('es');
    expect(i18n.global.locale.value).toBe('es');
    expect(SUPPORTED_LOCALES).toEqual(['es', 'en']);
  });

  it('tiene las mismas claves en español e inglés', () => {
    expect(collectKeys(en).sort()).toEqual(collectKeys(es).sort());
  });

  it('traduce las pestañas en español', () => {
    expect(i18n.global.t('tabs.explore')).toBe('Explorar');
    expect(i18n.global.t('tabs.collection')).toBe('Colección');
    expect(i18n.global.t('tabs.paints')).toBe('Pinturas');
    expect(i18n.global.t('tabs.profile')).toBe('Perfil');
    expect(i18n.global.t('item.tab.scheme')).toBe('Esquema');
  });
});
