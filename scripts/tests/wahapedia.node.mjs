import { test } from 'node:test';
import assert from 'node:assert/strict';
import { parsePipe, sourceTime, normalizeCatalog, fetchSnapshot } from '../../supabase/functions/wahapedia-sync/catalog.mjs';

const factions = 'id|name|link|\nF|Test faction|https://wahapedia.ru/aos4/factions/test|\n';
const wars = 'id|name|faction_id|source_id|virtual|link|role|Move|\n001|Test unit|F||false|https://wahapedia.ru/aos4/factions/test/Test-unit|Infantry|5|\n002|Test unit|F|S|true|https://wahapedia.ru/aos4/factions/test/Test-unit|Other||\n';
const timestamp = t => 'last_update|\n2026-12-20 ' + t + '|\n';

test('pipe CSV handles BOM, quotes, delimiters, newlines and trailing separator', () => {
  assert.deepEqual(parsePipe('\ufeffid|name|\r\n001|"one|two\n""quoted"""|\r\n'), [{id:'001',name:'one|two\n"quoted"'}]);
});
test('preserves string IDs, source variants, nullable references and virtual flag', () => {
  const rows = normalizeCatalog(factions,wars);
  assert.equal(rows.length,2);
  assert.equal(rows[0].external_id,'001');
  assert.equal(rows[0].source_external_id,null);
  assert.equal(rows[1].is_virtual,true);
  assert.equal(rows[0].stats.Move,'5');
});
test('rejects duplicate IDs, unknown factions and external domains', () => {
  assert.throws(() => normalizeCatalog(factions,wars.replace('002|','001|')), /Duplicate/);
  assert.throws(() => normalizeCatalog(factions,wars.replace('|F||','|X||')), /Unknown faction/);
  assert.throws(() => normalizeCatalog(factions,wars.replace('wahapedia.ru','example.org')), /Unexpected source/);
});
test('converts source GMT+3 timestamp accurately', () => {
  assert.equal(sourceTime(timestamp('12:00:00')),'2026-12-20T09:00:00.000Z');
});
test('does not fetch data if source has not changed', async () => {
  let calls = 0;
  const snapshot = await fetchSnapshot('2026-12-20T09:00:00Z',async () => { calls++; return new Response(timestamp('12:00:00')); });
  assert.equal(snapshot.unchanged,true);
  assert.equal(calls,1);
});
test('fetches complete snapshot and refuses inconsistent upstream version', async () => {
  let times = 0;
  const fetcher = async url => new Response(url.endsWith('Factions.csv') ? factions : url.endsWith('Warscrolls.csv') ? wars : timestamp(++times === 1 ? '12:00:00' : '12:00:01'));
  await assert.rejects(() => fetchSnapshot(null,fetcher),/changed during download/);
  const stable = await fetchSnapshot(null,async url => new Response(url.endsWith('Factions.csv') ? factions : url.endsWith('Warscrolls.csv') ? wars : timestamp('12:00:00')));
  assert.equal(stable.rows.length,2);
});
test('aborts on upstream HTTP errors', async () => {
  await assert.rejects(() => fetchSnapshot(null,async () => new Response('',{status:503})),/HTTP 503/);
});
