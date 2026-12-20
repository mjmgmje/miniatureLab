# Fase 4 — colección, miniaturas personalizadas y proyectos

Esta fase usa el esquema y el login de la fase 2. No simula Supabase. No importa Wahapedia, BSData, warhammer.com ni miniaturas de catálogo.

## 1. Aplicar la migración nueva

Si ya aplicaste las migraciones de la fase 2:

1. Abre `https://supabase.com/dashboard/project/<PROJECT_REF>/sql/new`.
2. Pega y ejecuta `supabase/migrations/20261220180000_phase4_collection.sql`.
3. Comprueba en **Table Editor** que `user_miniatures` tiene `custom_scheme`.
4. En **Storage**, el bucket `user-private` debe seguir siendo privado. Ahora admite JPEG, PNG, WebP y PDF.

Si aún no aplicaste la fase 2, ejecuta primero, en este orden:

- `supabase/migrations/20261220170000_phase2_schema.sql`
- `supabase/migrations/20261220170100_phase2_rls_auth_storage.sql`
- `supabase/migrations/20261220180000_phase4_collection.sql`

## 2. Qué hace la colección

- Instancias con nombre, estado, notas, fechas y proyecto.
- Estados: pendiente de montar, montada, imprimada, en proceso de pintura, terminada.
- Filtros por estado, juego, facción y proyecto. Orden por nombre, alta y última modificación.
- Miniatura personalizada: nombre, imagen propia, juego o categoría, descripción opcional, esquema manual y ficha opcional. Es privada y no usa IA.
- Proyectos con nombre, descripción, portada, juego, facción, miniaturas y progreso calculado. Se abren desde Colección.
- Las fotos se comprimen en el cliente y se suben al bucket privado `user-private` si existe.

## 3. Catálogo vacío

El catálogo sincronizado sigue bloqueado. Explorar no muestra miniaturas inventadas. En Colección puedes añadir miniaturas personalizadas. «Añadir desde el catálogo» muestra un estado vacío honesto mientras `catalog_miniatures` no tenga filas reales.

## 4. Qué no configurar ahora

- No pegues claves en el chat.
- No importes Wahapedia, BSData ni warhammer.com.
- OpenAI sigue fuera de esta fase.
