# Fase 5 — inventario y catálogo de pinturas

Esta fase usa el login, RLS y las tablas de pinturas de la fase 2. No simula Supabase. El catálogo real se carga desde Paint Commons, una fuente pública CC0 que recoge nombres, referencias y colores aproximados de Vallejo, Citadel y Army Painter.

## 1. Aplicar la migración nueva

Si ya aplicaste las migraciones de las fases 2, 4 y 5:

1. Abre `https://supabase.com/dashboard/project/<PROJECT_REF>/sql/new`.
2. Pega y ejecuta `supabase/migrations/20261220190000_phase5_paints.sql` si aún no lo hiciste.
3. Pega y ejecuta `supabase/migrations/20261220200000_phase5_paint_catalog.sql`.
4. Pega y ejecuta `supabase/seed/paint-catalog.sql`.
5. Comprueba en **Table Editor** que `paints` tiene filas de Vallejo, Citadel y The Army Painter.

Si aún no aplicaste las fases anteriores, ejecuta primero, en este orden:

- `supabase/migrations/20261220170000_phase2_schema.sql`
- `supabase/migrations/20261220170100_phase2_rls_auth_storage.sql`
- `supabase/migrations/20261220180000_phase4_collection.sql`
- `supabase/migrations/20261220190000_phase5_paints.sql`
- `supabase/migrations/20261220200000_phase5_paint_catalog.sql`
- `supabase/seed/paint-catalog.sql`

Para regenerar el catálogo desde la fuente:

```bash
npm run sync:paints
```

Eso vuelve a escribir `supabase/seed/paint-catalog.sql`. Después hay que ejecutarlo otra vez en el SQL Editor.

## 2. Qué hace Pinturas

- Inventario personal con nombre, marca, referencia, color aproximado, estado y notas.
- Estados: disponible, agotada y lista de deseos.
- Catálogo real de Vallejo, Citadel y Army Painter, con búsqueda por nombre o referencia y filtros de marca y gama.
- Alta manual privada para pinturas que no estén en el catálogo.
- Los colores son aproximados. Si la fuente no trae hex, la app no inventa uno.

## 3. Fuente y licencia

- Datos: [Paint Commons](https://github.com/paintcommons/catalog), CC0 1.0.
- Los nombres y códigos son los de cada fabricante.
- Algunos colores citan fuentes MIT de miniature-paints. Conserva esa atribución si redistribuyes el catálogo.
- MiniatureLab no está afiliado a Vallejo, Citadel, Games Workshop ni The Army Painter.

## 4. Qué no configurar ahora

- No pegues claves en el chat.
- No scrapees warhammer.com, acrylicosvallejo.com ni thearmypainter.com.
- OpenAI sigue fuera de esta fase.
