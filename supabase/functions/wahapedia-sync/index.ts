/* global Deno */
import { fetchSnapshot } from './catalog.mjs';

const reply = (body: unknown, status = 200) =>
  new Response(JSON.stringify(body), { status, headers: { 'content-type': 'application/json' } });

async function equalSecret(a: string, b: string) {
  const digest = async (s: string) => new Uint8Array(await crypto.subtle.digest('SHA-256', new TextEncoder().encode(s)));
  const [x,y] = await Promise.all([digest(a), digest(b)]);
  let diff = 0;
  for (let i=0; i<x.length; i++) diff |= x[i] ^ y[i];
  return diff === 0;
}
Deno.serve(async (req: Request) => {
  if (req.method !== 'POST') return reply({ error: 'method_not_allowed' }, 405);
  const secret = Deno.env.get('WAHAPEDIA_SYNC_SECRET');
  const url = Deno.env.get('SUPABASE_URL');
  const key = Deno.env.get('SUPABASE_SERVICE_ROLE_KEY');
  if (!secret || secret.length < 32 || !url || !key) return reply({ error:'configuration_missing' }, 503);
  const received = req.headers.get('x-catalog-sync-secret') || '';
  if (received.length > 512 || !(await equalSecret(received, secret))) return reply({ error:'unauthorized' }, 401);
  const headers = { apikey:key, Authorization:'Bearer ' + key, 'content-type':'application/json' };
  try {
    const current = await fetch(url + '/rest/v1/wahapedia_aos_sync_state?select=source_updated_at&singleton=eq.true', { headers, signal: AbortSignal.timeout(15000) });
    if (!current.ok) throw new Error('state HTTP ' + current.status);
    const state = await current.json();
    const snapshot = await fetchSnapshot(state[0]?.source_updated_at);
    if (snapshot.unchanged) return reply({ status:'unchanged', sourceUpdatedAt:snapshot.sourceUpdatedAt });
    const applied = await fetch(url + '/rest/v1/rpc/apply_wahapedia_aos_snapshot', {
      method:'POST', headers, signal:AbortSignal.timeout(30000),
      body:JSON.stringify({p_source_updated_at:snapshot.sourceUpdatedAt,p_rows:snapshot.rows})
    });
    if (!applied.ok) throw new Error('snapshot RPC HTTP ' + applied.status);
    return reply({ ...await applied.json(), sourceUpdatedAt:snapshot.sourceUpdatedAt });
  } catch (e) {
    // eslint-disable-next-line no-console
    console.error('Wahapedia sync failed:', e instanceof Error ? e.message : 'unknown error');
    return reply({ error:'sync_failed' }, 502);
  }
});
