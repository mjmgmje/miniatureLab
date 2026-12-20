# Fase 6 — esquemas y recetas de pintura

Esta fase usa el login, RLS y las tablas de esquemas de la fase 2. No simula Supabase. Los esquemas se pueden crear a mano o generar con IA desde el servidor.

## 1. Comprobar el esquema

Si ya aplicaste las migraciones de las fases 2, 4 y 5, no hace falta una migración nueva. Las tablas `painting_schemes`, `painting_recipes`, `recipe_versions`, `recipe_zones`, `recipe_steps`, `recipe_step_paints` y `user_step_progress` ya existen.

Si aún no aplicaste las fases anteriores, ejecuta primero, en este orden:

- `supabase/migrations/20261220170000_phase2_schema.sql`
- `supabase/migrations/20261220170100_phase2_rls_auth_storage.sql`
- `supabase/migrations/20261220180000_phase4_collection.sql`
- `supabase/migrations/20261220190000_phase5_paints.sql`
- `supabase/migrations/20261220200000_phase5_paint_catalog.sql`
- `supabase/seed/paint-catalog.sql`

## 2. Qué hace el esquema en la ficha

- Cada miniatura de la colección puede tener uno o varios esquemas.
- Tipos: clásico, alternativa 1, alternativa 2 y creativo.
- Receta con zonas, capas y pintura o mezcla con proporciones.
- Las pinturas salen del inventario o del catálogo; no se inventan nombres ni colores.
- Aviso de pinturas que no tienes.
- La generación con IA vive en `docs/phase-ai-setup.md`. Si la IA no está configurada, no se simulan esquemas.

## 3. Qué no configurar ahora

- No pegues claves en el chat.
- No scrapees Wahapedia, BSData, warhammer.com, acrylicosvallejo.com ni thearmypainter.com.
