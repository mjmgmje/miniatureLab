const BASE = 'https://wahapedia.ru/aos4/';
export const SOURCE = 'wahapedia:aos4';

// Wahapedia's UTF-8 export uses | delimiters and trailing empty columns.
export function parsePipe(text) {
  const rows = []; let row = [], field = '', quoted = false;
  text = text.replace(/^\uFEFF/, '');
  const finish = () => { row.push(field); field = ''; };
  const emit = () => { finish(); if (row.some(Boolean)) rows.push(row); row = []; };
  for (let i = 0; i < text.length; i++) {
    const c = text[i];
    if (quoted) {
      if (c === '"' && text[i + 1] === '"') { field += '"'; i++; }
      else if (c === '"') quoted = false;
      else field += c;
    } else if (c === '"' && field === '') quoted = true;
    else if (c === '|') finish();
    else if (c === '\r' || c === '\n') { if (c === '\r' && text[i + 1] === '\n') i++; emit(); }
    else field += c;
  }
  if (quoted) throw new Error('Unclosed quoted CSV field');
  if (field || row.length) emit();
  if (!rows.length) throw new Error('Empty CSV');
  const headers = rows.shift();
  if (headers.at(-1) === '') headers.pop();
  if (!headers.length || headers.some(x => !x) || new Set(headers).size !== headers.length)
    throw new Error('Invalid CSV headers');
  return rows.map((r, i) => {
    if (r.length === headers.length + 1 && r.at(-1) === '') r.pop();
    if (r.length !== headers.length) throw new Error('CSV column count mismatch at row ' + (i + 2));
    return Object.fromEntries(headers.map((h, j) => [h, r[j]]));
  });
}
function required(row, fields) {
  for (const k of fields) if (!(k in row) || !String(row[k]).trim()) throw new Error('Missing required field: ' + k);
}
export function sourceTime(text) {
  const r = parsePipe(text);
  if (r.length !== 1) throw new Error('Unexpected Last_update.csv');
  const s = r[0].last_update;
  if (!/^\d{4}-\d{2}-\d{2} \d{2}:\d{2}:\d{2}$/.test(s ?? '')) throw new Error('Invalid source timestamp');
  return new Date(s.replace(' ', 'T') + '+03:00').toISOString();
}
function sourceLink(value) {
  const u = new URL(value);
  if (!['wahapedia.ru', 'www.wahapedia.ru'].includes(u.hostname) ||
      !['http:', 'https:'].includes(u.protocol) || u.username || u.password || u.port ||
      !u.pathname.startsWith('/aos4/factions/')) throw new Error('Unexpected source URL');
  u.protocol = 'https:';
  return u.href;
}
export function normalizeCatalog(factionsCsv, warscrollsCsv) {
  const factions = new Map(), ids = new Set();
  for (const f of parsePipe(factionsCsv)) {
    required(f, ['id', 'name', 'link']);
    if (factions.has(f.id)) throw new Error('Duplicate faction ID');
    factions.set(f.id, { name: f.name, url: sourceLink(f.link) });
  }
  const rows = parsePipe(warscrollsCsv).map(w => {
    required(w, ['id', 'name', 'faction_id', 'virtual', 'link']);
    if (ids.has(w.id)) throw new Error('Duplicate warscroll ID: ' + w.id);
    ids.add(w.id);
    const f = factions.get(w.faction_id);
    if (!f) throw new Error('Unknown faction ID: ' + w.faction_id);
    if (!['true','false'].includes(w.virtual)) throw new Error('Invalid virtual flag');
    return {
      external_id: w.id, name_en: w.name, faction_external_id: w.faction_id,
      faction_name: f.name, faction_url: f.url, source_external_id: w.source_id || null,
      role: w.role || null, is_virtual: w.virtual === 'true',
      warscroll_url: sourceLink(w.link), stats: Object.fromEntries(
        ['Move','Save','Control','Health','Ward','UnitSize','Cost'].map(k => [k, w[k] || null])
      ),
    };
  });
  if (!rows.length || !factions.size) throw new Error('Empty snapshot');
  return rows;
}
async function download(name, fetcher) {
  const res = await fetcher(BASE + name, { signal: AbortSignal.timeout(20000), redirect: 'error' });
  if (!res.ok) throw new Error(name + ' HTTP ' + res.status);
  const buffer = await res.arrayBuffer();
  if (buffer.byteLength > 12_000_000) throw new Error(name + ' exceeds size limit');
  return new TextDecoder('utf-8', { fatal: true }).decode(buffer);
}
export async function fetchSnapshot(previous, fetcher = fetch) {
  const before = sourceTime(await download('Last_update.csv', fetcher));
  if (previous && Date.parse(previous) >= Date.parse(before)) return { unchanged: true, sourceUpdatedAt: before };
  const [factions, warscrolls] = await Promise.all(['Factions.csv','Warscrolls.csv'].map(n => download(n, fetcher)));
  const after = sourceTime(await download('Last_update.csv', fetcher));
  if (before !== after) throw new Error('Source changed during download; retry later');
  return { unchanged: false, sourceUpdatedAt: before, rows: normalizeCatalog(factions, warscrolls) };
}
