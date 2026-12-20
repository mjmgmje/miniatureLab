# Wahapedia — importador Age of Sigmar 4

La fuente publica un [export CSV](https://wahapedia.ru/aos4/the-rules/data-export/). El 20/12/2026 se descargaron correctamente los CSV reales: 28 facciones y 2075 registros de warscroll, 336 virtuales. Son fichas de unidades, no un inventario de 2075 figuras físicas diferentes. Algunas unidades tienen variantes, facciones o regimientos repetidos. IDs estables dentro de esta edición; no agrupar por nombre.

## Qué hace

- Comprueba Last_update.csv (GMT+3), omite fuentes sin cambios, descarga Factions.csv y Warscrolls.csv (UTF-8, delimitador |) y verifica que la versión no haya cambiado durante el proceso.
- Persiste nombres EN, facciones, roles, flag virtual, referencias, perfiles numéricos disponibles y URL exacta de ficha. Conserva IDs y marca registros retirados sin borrarlos. No sobrescribe colecciones ni fotos privadas.
- El export revisado NO tiene campos de foto ni imagen de ficha, ni nombres traducidos al español. Las fichas de muestra son HTML; sus iconos no son fotografías de miniaturas. Abrir la ficha original en navegador (p. ej. Capacitor Browser); no sacar capturas masivas ni inventar enlaces, traducciones o fotografías. Para fotos/fichas en imagen usar archivos propios o autorizados en el almacenamiento privado de la app. No asumir permiso de terceros para copiar sus recursos.
- Tabla de staging aislada: wahapedia_aos_catalog. Cursor debe integrarla con el esquema local de la aplicación antes de publicarla. En Explorar listar active=true e is_virtual=false; mostrar opciones para regimientos, variantes y otros tipos si se desea. Permitir que varias fichas se referencien desde una miniatura; no eliminar la colección cuando se retire una ficha.

## Instalación

1. Revisa la migración `supabase/migrations/20261220150000_wahapedia_catalog.sql`. Si ya existe un esquema de catálogo en tu rama, acuerda con Cursor la integración y evita duplicarlo. Aplica la migración en el proyecto correcto por CLI o SQL Editor.
2. Genera un valor secreto aleatorio (p. ej. `openssl rand -hex 32`) y guárdalo de forma segura.
3. En Supabase Dashboard > Edge Functions > Secrets, crea `WAHAPEDIA_SYNC_SECRET` con ese valor. Las credenciales de servicio las proporciona el entorno de la plataforma, nunca Ionic.
4. Vincula el CLI al proyecto si aún no está vinculado y despliega:
   ```sh
   supabase login
   supabase link --project-ref TU_PROJECT_REF
   supabase functions deploy wahapedia-sync --no-verify-jwt
   ```
   La opción deshabilita la comprobación JWT del gateway para permitir llamadas del cron; **la función exige su propio secreto**. No la despliegues si falta este control.
5. Prueba POST a `https://TU_PROJECT_REF.supabase.co/functions/v1/wahapedia-sync` incluyendo el encabezado `x-catalog-sync-secret` con el secreto anterior desde una terminal privada, nunca desde Ionic.
   ```sh
   read -rs 'WAHAPEDIA_SYNC_SECRET?Secreto del sincronizador: '
   curl --fail-with-body -X POST 'https://TU_PROJECT_REF.supabase.co/functions/v1/wahapedia-sync' \
     -H "x-catalog-sync-secret: $WAHAPEDIA_SYNC_SECRET"
   unset WAHAPEDIA_SYNC_SECRET
   ```
   Ejemplo para zsh de macOS. Una segunda ejecución sin cambios debe retornar status unchanged.
6. Comprueba en SQL Editor:
   ```sql
   select count(*) as active_records, count(*) filter (where not is_virtual) as non_virtual
   from public.wahapedia_aos_catalog where active;
   select * from public.wahapedia_aos_sync_state;
   ```

## Actualización automática diaria

Habilita las extensiones pg_cron, pg_net y Vault en Supabase. Guarda en Vault dos secretos: wahapedia_sync_url (URL completa del endpoint) y wahapedia_sync_secret (mismo secreto que en Edge Functions). No introduzcas valores secretos en Git ni en el SQL de programación. Luego ejecuta:

```sql
select cron.schedule('wahapedia-aos-daily', '0 4 * * *', $job$
  select net.http_post(
    url := (select decrypted_secret from vault.decrypted_secrets where name='wahapedia_sync_url'),
    headers := jsonb_build_object(
      'content-type', 'application/json',
      'x-catalog-sync-secret', (select decrypted_secret from vault.decrypted_secrets where name='wahapedia_sync_secret')
    ),
    body := '{}'::jsonb,
    timeout_milliseconds := 60000
  );
$job$);
```

04:00 UTC diariamente; el Free plan puede pausarse y la sincronización no se ejecutará mientras esté pausado. Comprueba Logs de Edge Functions y Cron, y que last_synced_at cambia cuando hay nueva versión. El cron es servidor-servidor: no exponer su secreto al cliente. La tabla solo permite lectura a usuarios autenticados; si MiniatureLab tiene una allowlist de usuarios, ajusta la política de lectura a la misma.

## Integración Ionic

Usando el cliente Supabase autenticado, consulta `wahapedia_aos_catalog` con filtros active=true, is_virtual=false, faction_external_id y búsqueda ilike por name_en. Pagina con range y orden estable por name_en, external_id. Mostrar warscroll_url como enlace y fuente. Las fotos y fichas aportadas por el usuario deben quedar en sus tablas y buckets privados. Los títulos EN no deben presentarse como traducciones oficiales. Si necesitas un catálogo general, usa un adaptador o mapeo por external_id y no copies datos manualmente.

## Tests

`node --test scripts/tests/wahapedia.node.mjs`

Casos: parsing, IDs, flags, campos nulos, dominios, fechas, consistencia de versiones, errores y actualización sin cambios. Probado además con los CSV reales; no se incluyen en el repositorio. La migración y el despliegue necesitan validación en Supabase antes de considerarse operativos.
