import { readFileSync } from 'node:fs';
import path from 'node:path';
import { describe, expect, it } from 'vitest';

describe('palette', () => {
  it('usa los colores del brief', () => {
    const css = readFileSync(path.resolve(import.meta.dirname, '../../src/theme/variables.css'), 'utf8');
    expect(css).toContain('#160b30');
    expect(css).toContain('#29203d');
    expect(css).toContain('#8b5cf6');
    expect(css).toContain('#22d3ee');
    expect(css).toContain('#ec4899');
    expect(css).toContain('#f8f5ff');
    expect(css).toContain(':root.md');
    expect(css).toContain(':root.ios');
  });
});
