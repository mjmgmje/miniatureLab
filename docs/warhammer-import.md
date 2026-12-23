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

## Diagnóstico HTTP 405 y auditoría de una página guardada

Si el catálogo devuelve un HTTP 405, no se interpreta como una lista vacía.
La salida muestra ahora el código HTTP, URL final, cabeceras de diagnóstico
y el texto visible del error, cuando está disponible. Para observar
una navegación de diagnóstico se puede añadir `--headed`, que abre
Chromium en pantalla; no cambia el agente de usuario, ni elimina restricciones
ni reintenta automáticamente respuestas de denegación.

Si el sitio permite guardar y analizar el listado visible, abre el catálogo
manualmente, selecciona Grand Alliance Destruction > Gloomspite Gitz y
Miniature Kit, pulsa Show More hasta ver Showing 38 of 38 (o el total actual),
y guarda usando Chrome > Guardar página como > HTML únicamente. No hace falta
guardar las imágenes. El HTML debe conservar los enlaces originales.

```sh
python3 scripts/import-warhammer.py --faction "Gloomspite Gitz" \
  --listing-html "$HOME/Downloads/gloomspite.html" --show-names
```

El lector usa solo HTML local, no ejecuta scripts ni contacta con Warhammer.
Verifica la facción, el filtro Miniature Kit, el contador completo y los
títulos/URLs de cada tarjeta. Consulta Supabase únicamente para leer catálogo
y referencias existentes. Es una auditoría, no una descarga ni escritura.
No se debe utilizar para eludir restricciones expresas del sitio; si la página
guardada no contiene las tarjetas o transforma enlaces de origen, se detendrá.

## Importación completa por facción con navegador visible

Chromium se abre visible por defecto (el parámetro `--headed` sigue admitido).
No es necesario repetir Gloomspite si su categoría ya consta como completa en
el checkpoint. Tras comprobar el permiso de reutilización de las imágenes y
aplicar la migración del proveedor si aún no está aplicada:

```sh
caffeinate -i python3 scripts/import-warhammer.py --apply-exact --delay 20 \
  --rights-note "Referencia real del permiso de reutilización verificado"
```

Antes de rastrear, aplica coincidencias exactas pendientes de facciones ya
indexadas; después de cada nueva facción completa, guarda el índice e importa
sus coincidencias exactas antes de continuar con la siguiente. Las miniaturas
con referencias disponibles se excluyen incluso si proceden de Miniset, y las
facciones sin referencias pendientes no se consultan. Se registra cada
resultado conforme se guarda. Sin `--apply-exact` sigue siendo un modo de
auditoría sin escritura. Las coincidencias dudosas y las facciones no mapeadas
se conservan para revisión. Si aparece una restricción de acceso, se detiene.
