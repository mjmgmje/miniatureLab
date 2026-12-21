# Miniset — enriquecimiento privado de referencias AoS
Opcional y separado de Wahapedia. Las rutas públicas de facción muestran 20 productos por página, incluyendo título completo, código y URL de foto. No se usa /search/ ni se eluden bloqueos. Se consulta robots.txt, se respeta el mayor intervalo indicado (mínimo 10 s) y se detiene ante errores. Una ficha de juego puede apuntar a varios kits; nunca se elige arbitrariamente uno. El índice local contiene referencias, no fotografías.

## Primera noche
Una vez fusionada esta PR y aplicadas las migraciones, ejecuta desde la raíz del repositorio en tu Mac (zsh):
```sh
export SUPABASE_URL="https://TU_PROJECT_REF.supabase.co"
read -rs 'SUPABASE_SERVICE_ROLE_KEY?Service role key (solo terminal privada): '
export SUPABASE_SERVICE_ROLE_KEY
caffeinate -i python3 scripts/import-miniset.py
```
La clave service role es del proyecto Supabase (API Keys > legacy service_role); no es la publishable key. No la guardes en el repositorio ni en Ionic. El script carga catálogo activo y facciones desde la BD y pagina únicamente categorías. No escribe imágenes ni modifica BD en este paso. Los ficheros locales `.miniset-import/checkpoint.json` y `report.json` están ignorados por Git. Si se detiene, ejecutar el mismo comando reanuda. No cerrar tapa ni apagar Mac. `--max-pages 2 --faction "Gloomspite Gitz"` permite una prueba corta (usa otro `--state-dir` si quieres aislarla). `--refresh` vuelve a recorrer las facciones seleccionadas para encontrar nuevas referencias. Si Miniset restringe el acceso o la extracción, no continuar sin su permiso.

## Importar imágenes después de revisar
No se presupone que una imagen pública pueda descargarse o almacenarse. Comprueba condiciones de Miniset, permiso/derechos de las fotografías y uso privado antes de aprobar cada referencia. Si dispones de autorización, prepara un JSON local (p. ej. `.miniset-import/approved.json`) con los UUID y códigos exactos de las candidatas del informe:
```json
{"UUID_REAL_DE_CATALOGO":"gw-CODIGO_REAL"}
```
Los estados exact, ambiguous, review y missing indican calidad del *nombre*, no verificación visual o licencia. No aprobar variantes sin revisarlas. Para importar las aprobadas:
```sh
python3 -m venv .miniset-import/venv
.miniset-import/venv/bin/pip install Pillow
caffeinate -i .miniset-import/venv/bin/python scripts/import-miniset.py \
  --apply-approved .miniset-import/approved.json \
  --rights-note "Referencia real del permiso o base de reutilización verificada"
unset SUPABASE_SERVICE_ROLE_KEY
```
La fase 2 comprime a WebP de hasta 768px, reutiliza el objeto por código de kit y asocia imágenes en `catalog_assets`, con URL de origen y nota de derechos. No sobrescribe fotos de usuario ni referencias existentes. Bucket `catalog-reference` privado y legible solo por usuarios autorizados; no es el bucket de fotos personales `user-private`. Las listas de colección y páginas de detalle resuelven enlaces firmados, no llaman a Miniset. No publicar los archivos ni el índice en Git. Comprueba el espacio de Storage y mantén la app de acceso personal. No se programa un cron sin validar permisos y funcionamiento de la primera carga.

Si dispones de autorización que cubra todas las imágenes de las facciones seleccionadas y aceptas importar las coincidencias exactas de nombre sin revisión visual individual, puedes dejar ambas fases ejecutándose en una sola sesión:
```sh
caffeinate -i .miniset-import/venv/bin/python scripts/import-miniset.py \
  --apply-exact --rights-note "Referencia real del permiso que cubre todas las imágenes"
```
No usar un texto genérico como sustituto del permiso. Esta variante requiere que termine el índice completo de las facciones seleccionadas, no importa coincidencias ambiguas y al reejecutarse omite referencias ya guardadas.

## Mejorar coincidencias sin repetir el rastreo

Tras actualizar el script, calcula un informe a partir del checkpoint existente:

```sh
python3 scripts/import-miniset.py --report-only
```

Nunca se consulta Miniset en este modo. Las coincidencias exactas y ambiguas mantienen
su criterio anterior. El estado `review` incorpora además variantes de singular/plural,
prefijos de facción, anotaciones de cantidad o edición, palabras unidas/separadas,
orden de palabras, nombres parcialmente compartidos y pequeñas diferencias ortográficas.
Se limita a la misma facción y muestra hasta cinco productos distintos, ordenados por
`match_score` (heurístico, no probabilidad) y con `match_reason` explicativo. Todas
estas variantes siguen requiriendo aprobación manual: `--apply-exact` no las importa.
No reutilizar el informe como prueba de identidad visual o derechos de uso.
