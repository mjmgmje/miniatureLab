# Fase 6 — laboratorio: esquemas y recetas

Esta fase usa el login, RLS y las tablas de laboratorio de la fase 2. No simula Supabase. Los esquemas y las recetas se escriben a mano. OpenAI no entra en esta fase.

## 1. Comprobar el esquema

Si ya aplicaste las migraciones de las fases 2, 4 y 5, no hace falta una migración nueva. Las tablas `painting_schemes`, `painting_recipes`, `recipe_versions`, `recipe_zones`, `recipe_steps`, `recipe_step_paints` y `user_step_progress` ya existen.

Si aún no aplicaste las fases anteriores, ejecuta primero, en este orden:

- `supabase/migrations/20261220170000_phase2_schema.sql`
- `supabase/migrations/20261220170100_phase2_rls_auth_storage.sql`
- `supabase/migrations/20261220180000_phase4_collection.sql`
- `supabase/migrations/20261220190000_phase5_paints.sql`
- `supabase/migrations/20261220200000_phase5_paint_catalog.sql`
- `supabase/seed/paint-catalog.sql`

## 2. Qué hace el Laboratorio

- Lista privada de esquemas, con búsqueda por nombre, miniatura, estilo o dificultad.
- Alta de un esquema ligado a una miniatura de tu colección.
- Tipos: clásico, alternativa 1, alternativa 2 y creativo.
- Receta manual con MiniParts, capas y pintura o mezcla con proporciones.
- Las pinturas pueden salir del inventario o escribirse a mano.
- Progreso por pasos y aviso de pinturas que no tienes.
- No hay generación automática de esquemas, paletas ni recetas.

## 3. Qué no configurar ahora

- No pegues claves en el chat.
- No scrapees Wahapedia, BSData, warhammer.com, acrylicosvallejo.com ni thearmypainter.com.
- OpenAI sigue fuera de esta fase.
