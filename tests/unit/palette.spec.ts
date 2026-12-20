import { readFileSync } from 'node:fs';
import path from 'node:path';
import { describe, expect, it } from 'vitest';

describe('palette', () => {
  it('mantiene la cabecera morada y los fondos de grafito y piedra clara', () => {
    const css = readFileSync(path.resolve(import.meta.dirname, '../../src/theme/variables.css'), 'utf8');
    expect(css).toContain('#362434');
    expect(css).toContain('#1a191e');
    expect(css).toContain('#f4efe9');
    expect(css).toContain('#8d6aa4');
    expect(css).toContain("data-theme='grafito'");
    expect(css).toContain("data-theme='piedra'");
    expect(css).toContain(':root.md');
    expect(css).toContain(':root.ios');
  });
});
