# Miniset — enriquecimiento privado de referencias AoS
Opcional y separado de Wahapedia. Las rutas públicas de facción muestran productos por página, con título visible, código y URL de foto. No se usa /search/ ni se eluden bloqueos. Se consulta robots.txt, se espera al menos 10 s completos desde el final de una petición hasta iniciar la siguiente, o más si robots.txt lo indica, y se detiene ante restricciones. Una ficha de juego puede apuntar a varios kits; nunca se elige arbitrariamente uno. El índice local contiene referencias, no fotografías.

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
No usar un texto genérico como sustituto del permiso. Esta variante importa cada facción en cuanto termine su índice (incluidas las subcategorías asociadas), antes de continuar con las demás. Reutiliza las facciones completas de un checkpoint anterior antes de solicitar más páginas. No importa coincidencias ambiguas ni selecciona una imagen automáticamente de una facción incompleta, porque podrían aparecer otros kits del mismo nombre. Al reejecutarse omite referencias ya guardadas. Si se detiene por un 403, no se pierden las imágenes ya asociadas; no se debe insistir en la petición bloqueada.

### Recuperar imágenes del índice parcial

Para una prueba pequeña, revisa las candidatas de `report.json` y crea `approved.json` como se indica arriba. Ejecuta `--apply-approved`: no vuelve a rastrear las facciones ni exige completar el índice. Si tienes los archivos de imagen autorizados localmente, puedes importarlos sin ninguna petición a Miniset:

```sh
python3 scripts/import-miniset.py --apply-approved .miniset-import/approved.json \
  --image-dir .miniset-import/images \
  --rights-note "Referencia real del permiso de reutilización"
```

Nombra cada fotografía con el ID de producto indicado en el archivo aprobado (por ejemplo `gw-123.jpg`); se permite un único JPG, JPEG, PNG o WebP por ID. Verifica que corresponde al producto aprobado. El script comprueba la imagen, la convierte a WebP y la sube por el mismo flujo de Storage y RPC.

Los resultados por imagen de la ejecución actual se escriben de forma atómica en `.miniset-import/image-results.json`: `saved` (asociada en Supabase), `existing` (ya tenía referencia), `missing` (no se encontró) y `error` (fallo). Un 404/410 de una imagen se registra y permite continuar; un rechazo de acceso (403/429), HTML inesperado o error de Storage detiene la ejecución. Los resultados parciales quedan disponibles y los fallos producen código de salida distinto de cero. El informe de coincidencias se actualiza tras cada página y al detenerse. `--report-only --apply-exact` aplica únicamente las facciones ya completas, sin rastrear más listados (sí podrá solicitar sus imágenes).

## Mejorar coincidencias sin repetir el rastreo

Tras actualizar el script, calcula un informe a partir del checkpoint existente:

```sh
python3 scripts/import-miniset.py --report-only
```

Nunca se consulta Miniset en este modo. Se consulta Supabase para excluir
miniaturas con una referencia disponible: aparecen como `existing` y sin
candidatos (ni en revisión ni en coincidencias exactas). El informe final
también cuenta las imágenes añadidas durante la ejecución.

### Reparar títulos del índice antiguo

El atributo `title` del enlace de fotografía puede contener etiquetas como
`[type=mini_finished]`, no el nombre del producto. El extractor usa ahora
el texto del enlace del producto y descarta títulos incompletos salvo que
una descripción completa coherente permita recuperarlos. Las entradas antiguas
con etiquetas de fotografía no se consideran candidatas.

Si tienes una página de listado de Miniset guardada como HTML:

```sh
python3 scripts/import-miniset.py --repair-html "/ruta/pagina.html"
```

Puedes repetir `--repair-html` para varias páginas. Corrige por código de producto
los nombres ya indexados de la facción indicada en la URL canónica del HTML,
sin descargar imágenes, contactar Miniset ni modificar las páginas visitadas
o pendientes. Para las demás entradas antiguas, usa otras páginas guardadas o
`--refresh --faction "Gloomspite Gitz"` cuando esté permitido volver a rastrear
la fuente. No se eliminan las imágenes ya asociadas en Supabase.

 Las coincidencias exactas y ambiguas mantienen
su criterio anterior. El estado `review` incorpora además variantes de singular/plural,
prefijos de facción, anotaciones de cantidad o edición, palabras unidas/separadas,
orden de palabras, nombres parcialmente compartidos y pequeñas diferencias ortográficas.
Se limita a la misma facción y muestra hasta cinco productos distintos, ordenados por
`match_score` (heurístico, no probabilidad) y con `match_reason` explicativo. Todas
estas variantes siguen requiriendo aprobación manual: `--apply-exact` no las importa.
No reutilizar el informe como prueba de identidad visual o derechos de uso.

## Intervalos, errores SSL y límites de acceso

El intervalo mínimo por defecto es de 10 segundos **después de terminar** cada
petición a Miniset, incluyendo robots.txt, listados y fotografías; se respeta
también el mayor crawl-delay/request-rate indicado en robots.txt. El rastreo y
la descarga comparten el mismo cliente. Si la fuente permite la automatización,
puedes subir el intervalo, por ejemplo con `--delay 30`; no se admite menos de 10.

Ante un EOF SSL, timeout o desconexión temporal, se reintenta como máximo dos
veces (esperas de 30 y 60 segundos); no se desactiva la verificación SSL ni se
reintentan errores de certificado o HTTP 403. Los errores muestran la URL y
el servicio que ha fallado. Las escrituras de Supabase no se reintentan
automáticamente; la reanudación consulta las referencias existentes.

Un HTTP 429 detiene el proceso inmediatamente y guarda `miniset-cooldown.json`
en el directorio de estado: respeta Retry-After (segundos o fecha HTTP), o
bloquea nuevas peticiones durante al menos 12 horas si no viene indicado.
Reiniciar el script no elimina la pausa. No borres ese fichero ni cambies el
directorio de estado para evitar el límite; reanuda únicamente cuando la
fuente permita ese acceso. Los informes offline y las imágenes locales
autorizadas siguen estando disponibles sin contactar Miniset.

Los nombres breves de personajes o unidades (mínimo cuatro caracteres) también
pueden coincidir como palabra completa dentro de un título de producto más
largo, por ejemplo `Mollog` frente a `Gloomspite Gitz: Mollog's Mob`. Se excluyen
términos genéricos aislados y se mantiene el filtro de facción. Estas sugerencias
son `review` (motivo `contained_name`), nunca aprobación automática: una fotografía
de un conjunto puede no representar exactamente la miniatura individual.

### Revisar e importar coincidencias dudosas de forma interactiva

```sh
caffeinate -i .miniset-import/venv312/bin/python scripts/import-miniset.py \
  --apply-review --delay 20 --rights-note "Referencia real del permiso de reutilización"
```

No rastrea listados nuevos. Muestra las miniaturas en `review` que aún no
tienen imagen y sus candidatos con nombre, código y URL de página e imagen.
Escribe el número de la imagen comprobada para aprobarla (no hay selección
por defecto), Enter o `s` para saltarla y `q` para salir. La elección se guarda
en `.miniset-import/review-approved.json` antes de intentar descargar e importar
la imagen. Al reanudar, valida las aprobaciones anteriores; las imágenes ya
guardadas se omiten. Las no seleccionadas siguen en revisión. El límite de
peticiones y las restricciones del servidor siguen aplicándose; si existen
archivos autorizados locales, `--image-dir` evita peticiones a Miniset.
Puedes limitar la lista a una facción con `--faction`.
