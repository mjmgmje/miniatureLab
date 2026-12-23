# MiniatureLab

Aplicación móvil personal para gestionar colecciones de miniaturas y acompañar el proceso de pintura.

La app cubre colección, proyectos, inventario de pinturas, esquemas de pintura (manuales o generados con IA), login, RLS y Storage.

## Requisitos

- Node.js 22.12 o superior
- npm

Ionic 9 y Vue 3.5 son las versiones estables actuales. Capacitor 8 es la última línea compatible con Node 22; Capacitor 9 exige Node 24.

## Arranque

```bash
npm install
npm run dev
```

La interfaz está en español. El inglés está preparado en `src/i18n`.

Si faltan las variables públicas de Supabase, la aplicación no simula una sesión. Perfil indica que Supabase no está configurado.

## Scripts

- `npm run dev` — desarrollo en navegador
- `npm run build` — comprobación de tipos y compilación
- `npm run lint` — ESLint
- `npm run typecheck` — TypeScript estricto
- `npm test` — Vitest

## Configuración

Copia `.env.example` a `.env`. Las únicas variables públicas del frontend son:

- `VITE_SUPABASE_URL`
- `VITE_SUPABASE_PUBLISHABLE_KEY`

No hay claves privadas en este repositorio. La clave de OpenAI, si se usa, vive solo en el servidor.

Para aplicar el esquema, la allowlist, RLS, Storage y las URLs de Google, sigue `docs/phase-2-setup.md`. Para la colección y los proyectos, aplica también `docs/phase-4-setup.md`. Para el inventario de pinturas, aplica `docs/phase-5-setup.md`. Para los esquemas de pintura, sigue `docs/phase-6-setup.md`. Para generar esquemas con IA, sigue `docs/phase-ai-setup.md`. No pegues claves en el chat.

El único email autorizado es `mbellidolama@gmail.com`. La comprobación vive en Postgres: trigger de alta, hook `hook_restrict_signup_by_allowlist` y RLS.

El login de Google usa PKCE. En nativo abre el navegador del sistema con `@capacitor/browser` y vuelve por `app.miniaturelab.client://auth/callback`. No hay WebView embebida de autenticación.

## Icono

El icono entregado se usa sin rediseño:

- `resources/icon.jpg`: archivo original, 1024×1024, recurso de Capacitor.
- `resources/icon.png`: el mismo archivo en PNG, para `@capacitor/assets`.
- `public/icon.jpg`: icono de la pantalla de acceso. No aparece como barra fija en el resto de pantallas.
- `public/favicon.png`, `public/apple-touch-icon.png` y los tamaños del manifiesto: recortes del mismo archivo.

Cuando existan los proyectos nativos:

```bash
npx @capacitor/assets generate --iconBackgroundColor '#160B30' --iconBackgroundColorDark '#160B30' --pwa --ios --android
```

## Capacitor

Capacitor está configurado para iOS y Android. Los proyectos nativos se generan más adelante con:

```bash
npm run build
npx cap add ios
npx cap add android
```

## Fuera de esta fase

Explorar y Añadir desde el catálogo muestran las miniaturas reales de `catalog_miniatures`, con búsqueda, filtros y ficha. La app no inventa nombres ni imágenes. El catálogo de pinturas se carga desde Paint Commons (CC0) con Vallejo, Citadel y Army Painter; no hay nombres ni colores inventados. Los esquemas se pueden escribir a mano o generar con IA desde el servidor.

Para enriquecer las imágenes de referencia del catálogo desde Warhammer.com, consulta [Warhammer import](docs/warhammer-import.md).
