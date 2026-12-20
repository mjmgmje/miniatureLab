import { existsSync, readFileSync } from 'node:fs';
import path from 'node:path';
import { describe, expect, it } from 'vitest';

const root = path.resolve(import.meta.dirname, '../..');

describe('icono', () => {
  it('usa el icono entregado en el acceso y el pincel en la cabecera', () => {
    expect(existsSync(path.join(root, 'resources/icon.jpg'))).toBe(true);
    expect(existsSync(path.join(root, 'resources/brush.png'))).toBe(true);
    expect(existsSync(path.join(root, 'public/icon.jpg'))).toBe(true);
    expect(existsSync(path.join(root, 'public/brush.png'))).toBe(true);
    expect(existsSync(path.join(root, 'public/favicon.png'))).toBe(true);
    expect(existsSync(path.join(root, 'public/favicon-temporary.svg'))).toBe(false);
    expect(existsSync(path.join(root, 'src/components/TemporaryBrandMark.vue'))).toBe(false);

    const index = readFileSync(path.join(root, 'index.html'), 'utf8');
    expect(index).toContain('href="/favicon.png"');
    expect(index).not.toContain('favicon-temporary');

    const brand = readFileSync(path.join(root, 'src/components/BrandMark.vue'), 'utf8');
    expect(brand).toContain('ml-brand-mark');
    expect(brand).toContain('src="/brush.png"');
    expect(brand).not.toContain('src="/icon.jpg"');
    expect(brand).not.toContain('<svg');
    expect(brand).not.toContain('>ML<');

    const appPage = readFileSync(path.join(root, 'src/components/AppPage.vue'), 'utf8');
    expect(appPage).toContain('BrandMark');

    const login = readFileSync(path.join(root, 'src/views/LoginPage.vue'), 'utf8');
    expect(login).toContain('BrandMark');
  });
});
