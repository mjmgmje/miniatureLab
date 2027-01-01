# Performance rollout

The navigation change is a separate PR. This PR changes data loading, not routes.

## Deploy
1. Merge the PR and pull main.
2. Apply the Supabase migration to the linked project with `npx supabase db push`.
   The new security-invoker catalog view applies existing table RLS policies and is
   selectable only by authenticated users; the optional thumbnail column does not
   change original catalog images or the AI function.
3. Build and sync the native app as normal (`npm ci`, `npm run build`, `npx cap sync ios`).
4. Optional: use the same local `SUPABASE_URL` and `SUPABASE_SERVICE_ROLE_KEY` as the
   reference importer. Run `python3 scripts/backfill-catalog-thumbnails.py` for a dry run;
   run `python3 scripts/backfill-catalog-thumbnails.py --apply --limit 10` to validate a
   small batch, then `python3 scripts/backfill-catalog-thumbnails.py --apply` for the
   rest. Requires Pillow. Run again after new reference imports. This reads only
   already-imported images, writes 256px WebP copies to the same private bucket, and
   updates only the thumbnail metadata. It falls back to original images until
   backfilled and leaves resolution used by detail pages and AI unchanged.

## Cache behavior
- Personal collection, projects and paints: 5-minute TTL, local confirmed mutations
  update the list immediately without refreshing the catalog. In-flight stale reads
  cannot overwrite the confirmed local mutation.
- Taxonomy and paint catalog: 24-hour TTL, independent of the personal list.
- Explore/Add: 40 rows per server page, filtered and sorted before the range query.
  Search is debounced by 250ms. The catalog query includes both languages and taxonomy.
- Account-scoped, bounded in-memory and WebView localStorage metadata snapshots;
  account changes/logout clear them. Storage is not an encrypted offline database;
  it contains existing app metadata (including notes), not tokens or signed URLs.
  Private images use in-memory URL caches (25-minute reuse for 30-minute signatures).
- Existing authorization remains required. Cached metadata survives a normal app
  restart on the same authorized account, or temporary refresh/network failures
  while signed in. This is not a full offline login or offline image system.
- Image card loading uses lazy decoding; Collection requests visible images in batches.
  Explore requests only images from loaded catalog pages. Assets, signed URLs and
  overlapping list requests are deduplicated.

## Benchmark checklist
In development builds, DevTools console logs `[MiniatureLab] refresh` and
`[MiniatureLab] fetch` durations, without user IDs or search terms. Record cold and
warm Collection/Explore/Paints timings with network disabled cache in DevTools for
the cold run, then revisit the tabs with the same account. Verify requests don't
include all catalog miniatures from Collection; Explore range is 0–39 then 40–79.
Search typing should produce a single settled request. Verify status edits,
deletes, project memberships and paint edits appear immediately, old images
remain usable without backfill, and a logout clears metadata and signatures.
Actual iOS/Android latency requires connected device testing.
