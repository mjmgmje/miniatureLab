import { describe, expect, it } from 'vitest';

import {
  filterCatalogPaints,
  filterUserPaints,
  groupUserPaintsByStatus,
  paintDisplayName,
  validateManualPaint,
  type CatalogPaint,
  type UserPaint,
} from '@/domain/paint';

function paint(partial: Partial<UserPaint> & Pick<UserPaint, 'id'>): UserPaint {
  return {
    userId: 'user',
    paintId: null,
    manualBrand: 'Marca propia',
    manualName: 'Verde de prueba',
    manualReference: null,
    manualHex: '#3A6B4A',
    status: 'available',
    notes: null,
    createdAt: '2026-12-01T10:00:00.000Z',
    updatedAt: '2026-12-02T10:00:00.000Z',
    catalogName: null,
    catalogReference: null,
    catalogType: null,
    catalogHex: null,
    catalogBrand: null,
    catalogRange: null,
    ...partial,
  };
}

describe('pinturas', () => {
  const paints = [
    paint({ id: 'a', manualName: 'Zeta', status: 'wishlist' }),
    paint({ id: 'b', manualName: 'Alfa', manualBrand: 'Taller', status: 'available' }),
    paint({
      id: 'c',
      paintId: 'cat-1',
      manualName: null,
      catalogName: 'Color de catálogo',
      catalogBrand: 'Marca real',
      status: 'empty',
    }),
  ];

  it('exige nombre y un color hexadecimal válido', () => {
    expect(validateManualPaint({ name: '', hex: '' }).errors).toContain('name');
    expect(validateManualPaint({ name: 'Base', hex: 'verde' }).errors).toContain('hex');
    expect(validateManualPaint({ name: 'Base', hex: '#3A6B4A' }).ok).toBe(true);
  });

  it('filtra por estado y busca por nombre, marca o referencia', () => {
    expect(filterUserPaints(paints, { status: 'available', query: '' }).map((entry) => entry.id)).toEqual(['b']);
    expect(filterUserPaints(paints, { status: 'all', query: 'taller' }).map((entry) => entry.id)).toEqual(['b']);
    expect(filterUserPaints(paints, { status: 'all', query: 'catálogo' }).map((entry) => paintDisplayName(entry))).toEqual([
      'Color de catálogo',
    ]);
  });

  it('agrupa el inventario por estado', () => {
    expect(groupUserPaintsByStatus(paints).map((group) => group.status)).toEqual([
      'available',
      'empty',
      'wishlist',
    ]);
  });

  it('filtra el catálogo por marca, gama y búsqueda', () => {
    const catalog: CatalogPaint[] = [
      {
        id: '1',
        name: 'Pintura de prueba A',
        reference: 'REF-A',
        paintType: 'acrylic',
        hexApprox: '#F2F2F2',
        brandName: 'Marca A',
        rangeName: 'Gama A',
      },
      {
        id: '2',
        name: 'Pintura de prueba B',
        reference: 'REF-B',
        paintType: 'acrylic',
        hexApprox: '#8B1E1E',
        brandName: 'Marca B',
        rangeName: 'Gama B',
      },
    ];

    expect(
      filterCatalogPaints(catalog, { query: 'REF-A', brand: 'all', range: 'all' }).map((entry) => entry.id),
    ).toEqual(['1']);
    expect(
      filterCatalogPaints(catalog, { query: '', brand: 'Marca B', range: 'all' }).map((entry) => entry.id),
    ).toEqual(['2']);
  });
});
