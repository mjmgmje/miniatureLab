#!/usr/bin/env node

import { mkdirSync, writeFileSync } from 'node:fs';
import path from 'node:path';
import { fileURLToPath } from 'node:url';

const SOURCE = 'paintcommons';
const REPO = 'paintcommons/catalog';
const BRANCH = 'main';
const BRAND_DIRS = ['vallejo', 'citadel', 'the-army-painter'];
const HEX = /^#[0-9A-Fa-f]{6}$/;

const root = path.resolve(path.dirname(fileURLToPath(import.meta.url)), '..');
const outFile = path.join(root, 'supabase/seed/paint-catalog.sql');

function sqlString(value) {
  if (value == null || value === '') {
    return 'null';
  }
  return `'${String(value).replaceAll("'", "''")}'`;
}

function slugify(value) {
  return String(value)
    .normalize('NFKD')
    .replace(/[\u0300-\u036f]/g, '')
    .toLowerCase()
    .replace(/[^a-z0-9]+/g, '-')
    .replace(/^-+|-+$/g, '')
    .slice(0, 80);
}

async function fetchJson(url) {
  const response = await fetch(url, {
    headers: { Accept: 'application/json', 'User-Agent': 'miniaturelab-paint-sync' },
  });
  if (!response.ok) {
    throw new Error(`No se pudo leer ${url}: ${response.status}`);
  }
  return response.json();
}

async function listRangeFiles(brandDir) {
  const listing = await fetchJson(
    `https://api.github.com/repos/${REPO}/contents/paints/${brandDir}?ref=${BRANCH}`,
  );
  return listing
    .filter((entry) => entry.type === 'file' && entry.name.endsWith('.json'))
    .map((entry) => entry.download_url);
}

function normalizePaint(raw, brandDir) {
  const name = String(raw.name ?? '').trim();
  const brand = String(raw.brand ?? '').trim();
  const range = raw.range == null ? '' : String(raw.range).trim();
  const externalId = String(raw.id ?? '').trim();
  if (!name || !brand || !externalId) {
    return null;
  }

  const hex = raw.colour?.hex ? String(raw.colour.hex).trim() : '';
  return {
    brandDir,
    brand,
    brandSlug: slugify(brand),
    range: range || null,
    rangeSlug: range ? slugify(range) : null,
    name,
    reference: raw.code == null || String(raw.code).trim() === '' ? null : String(raw.code).trim(),
    paintType: raw.type ? String(raw.type).trim() : null,
    hex: HEX.test(hex) ? hex.toUpperCase() : null,
    status: raw.status === 'discontinued' ? 'discontinued' : 'current',
    colourSource: raw.colour?.source ? String(raw.colour.source) : null,
    externalId,
  };
}

function buildSql(paints) {
  const brands = new Map();
  const ranges = new Map();
  for (const paint of paints) {
    brands.set(paint.brandSlug, paint.brand);
    if (paint.range && paint.rangeSlug) {
      ranges.set(`${paint.brandSlug}::${paint.rangeSlug}`, paint);
    }
  }

  const lines = [
    '-- Catálogo real de pinturas importado desde Paint Commons (CC0 1.0).',
    '-- Fuente: https://github.com/paintcommons/catalog',
    '-- Los colores son aproximados y salen de cartas o muestras publicadas.',
    '-- No inventa nombres, referencias ni hex.',
    '-- Vuelve a generar este archivo con: npm run sync:paints',
    '',
    'insert into public.catalog_sources (slug, name, kind, homepage_url)',
    "values ('paintcommons', 'Paint Commons', 'provider', 'https://github.com/paintcommons/catalog')",
    'on conflict (slug) do update',
    'set name = excluded.name,',
    '    homepage_url = excluded.homepage_url,',
    '    last_success_at = now();',
    '',
  ];

  for (const [slug, name] of [...brands.entries()].sort(([left], [right]) => left.localeCompare(right))) {
    lines.push(
      'insert into public.paint_brands (slug, name)',
      `values (${sqlString(slug)}, ${sqlString(name)})`,
      'on conflict (slug) do update set name = excluded.name;',
      '',
    );
  }

  for (const paint of [...ranges.values()].sort((left, right) =>
    `${left.brandSlug}:${left.rangeSlug}`.localeCompare(`${right.brandSlug}:${right.rangeSlug}`),
  )) {
    lines.push(
      'insert into public.paint_ranges (brand_id, slug, name)',
      'select id, ' + `${sqlString(paint.rangeSlug)}, ${sqlString(paint.range)}`,
      'from public.paint_brands',
      `where slug = ${sqlString(paint.brandSlug)}`,
      'on conflict (brand_id, slug) do update set name = excluded.name;',
      '',
    );
  }

  const batchSize = 80;
  for (let index = 0; index < paints.length; index += batchSize) {
    const batch = paints.slice(index, index + batchSize);
    lines.push(
      'insert into public.paints (',
      '  brand_id, range_id, name, reference, paint_type, hex_approx,',
      '  source_note, is_manual, source_slug, external_id',
      ')',
      'select',
      '  b.id,',
      '  r.id,',
      '  v.name,',
      '  v.reference,',
      '  v.paint_type,',
      '  v.hex_approx,',
      '  v.source_note,',
      '  false,',
      `  ${sqlString(SOURCE)},`,
      '  v.external_id',
      'from (',
      '  values',
    );
    batch.forEach((paint, batchIndex) => {
      const sourceNote = ['Paint Commons', paint.status, paint.colourSource]
        .filter(Boolean)
        .join(' · ');
      const comma = batchIndex === batch.length - 1 ? '' : ',';
      lines.push(
        `    (${sqlString(paint.brandSlug)}, ${sqlString(paint.rangeSlug)}, ${sqlString(paint.name)}, ${sqlString(paint.reference)}, ${sqlString(paint.paintType)}, ${sqlString(paint.hex)}, ${sqlString(sourceNote)}, ${sqlString(paint.externalId)})${comma}`,
      );
    });
    lines.push(
      ') as v(brand_slug, range_slug, name, reference, paint_type, hex_approx, source_note, external_id)',
      'join public.paint_brands b on b.slug = v.brand_slug',
      'left join public.paint_ranges r on r.brand_id = b.id and r.slug = v.range_slug',
      'on conflict (source_slug, external_id) do update set',
      '  brand_id = excluded.brand_id,',
      '  range_id = excluded.range_id,',
      '  name = excluded.name,',
      '  reference = excluded.reference,',
      '  paint_type = excluded.paint_type,',
      '  hex_approx = excluded.hex_approx,',
      '  source_note = excluded.source_note,',
      '  is_manual = false;',
      '',
    );
  }

  lines.push(
    `select ${paints.length} as imported_paints;`,
    '',
  );
  return lines.join('\n');
}

async function main() {
  const paints = [];
  const seen = new Set();

  for (const brandDir of BRAND_DIRS) {
    const files = await listRangeFiles(brandDir);
    for (const fileUrl of files) {
      const rows = await fetchJson(fileUrl);
      if (!Array.isArray(rows)) {
        throw new Error(`${fileUrl} no es una lista de pinturas.`);
      }
      for (const row of rows) {
        const paint = normalizePaint(row, brandDir);
        if (!paint || seen.has(paint.externalId)) {
          continue;
        }
        seen.add(paint.externalId);
        paints.push(paint);
      }
    }
  }

  paints.sort((left, right) =>
    `${left.brand} ${left.range ?? ''} ${left.name}`.localeCompare(
      `${right.brand} ${right.range ?? ''} ${right.name}`,
      'es',
    ),
  );

  if (paints.length === 0) {
    throw new Error('La fuente no devolvió pinturas.');
  }

  mkdirSync(path.dirname(outFile), { recursive: true });
  writeFileSync(outFile, buildSql(paints));
  const brands = [...new Set(paints.map((paint) => paint.brand))];
  console.log(`Importadas ${paints.length} pinturas de ${brands.join(', ')}.`);
  console.log(`SQL escrito en ${path.relative(root, outFile)}`);
}

await main();
