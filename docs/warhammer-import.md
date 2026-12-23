# Warhammer.com — AoS reference importer

Replaces Miniset as an optional image source. Wahapedia remains the catalogue
and rules provider. Uses the same normalized name matcher, manual review,
private storage bucket and existing reference detection. No existing images
are removed or overwritten; the new Storage prefix and source are separate.

## First: name audit (Gloomspite Gitz)

From the repository root, with the same local `SUPABASE_URL` and
`SUPABASE_SERVICE_ROLE_KEY` environment variables as the Miniset script:

```sh
python3 -m venv .warhammer-import/venv
.warhammer-import/venv/bin/pip install playwright Pillow
.warhammer-import/venv/bin/python -m playwright install chromium
.warhammer-import/venv/bin/python scripts/import-warhammer.py --faction "Gloomspite Gitz" --delay 20
```

This does not modify Supabase or download reference images for storage. It
prints the real names extracted from the product heading and link, cross-checks
them against the image alt text, then writes `.warhammer-import/products.json`
and `report.json`. Compare with [the first live name audit](warhammer-gloomspite-audit.md).
Existing references appear as `existing` with no candidates; a faction with
no missing references is not crawled. The browser does load the normal store
page assets as part of rendering its listings.

The store requires JavaScript. The importer selects the visible grand alliance,
faction and Miniature Kit filters (does not select Hide Out of Stock), verifies
the category and loads Show More until all items are present. It stops if
required filters, card names, image URLs, totals or pagination cannot be
verified. Unsupported/retired factions are not substituted by unrelated ones.
The kit SKU may be shared across alternate builds; storage uses the product
page slug instead. The importer only accesses publicly available catalogue
pages; it does not use login, private APIs or defeat restrictions. Robots.txt
is checked; delay is between browsing actions, not each asset in the browser.
The importer stops on observed 401/403/429 or access challenges, and persists
the cooldown on 429. Do not retry until permitted.

`checkpoint.json` records complete factions; the same command resumes from
the last completed faction. An interrupted faction is loaded again; existing
images are still skipped. `--refresh` refreshes the selected factions only;
`--report-only` recalculates without contacting Warhammer.com.

## Apply approved references

Apply the new migration using the existing Supabase migration flow
(`npx supabase db push` in the linked project); the first dry run does not
require it. Verify the rights/permission to store the specific images first.
Public availability alone is not permission. All write modes require a
documented `--rights-note`.

```sh
.warhammer-import/venv/bin/python scripts/import-warhammer.py --faction "Gloomspite Gitz" \
  --report-only --apply-exact --rights-note "Actual verified permission reference"
```

Only unique exact matches from completed factions are auto-selected. For the
rest, review actual images and choose manually:

```sh
.warhammer-import/venv/bin/python scripts/import-warhammer.py --faction "Gloomspite Gitz" \
  --apply-review --rights-note "Actual verified permission reference"
```

For ambiguous matches, use `--apply-approved path/to/approvals.json` with the
catalogue UUID mapped to one candidate product ID from the report. The RPC
checks that the row is still missing an available reference before associating
an image. Private storage reuses the already configured catalog-reference
bucket; the source URL and rights note are recorded in catalog_assets.

To index the remaining supported factions, omit `--faction`. To index and
apply exact matches as each faction completes, combine `--apply-exact` with
the rights note (without `--report-only`).

Use a separate state directory for offline tests with `--catalog-json` and
`--products-json`; offline captures can be partial and cannot be auto-applied.
Keep state files and service role credentials private.
