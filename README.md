# MiniatureLab

Aplicación móvil personal para gestionar colecciones de miniaturas y acompañar el proceso de pintura.

Esta rama contiene la **fase 1**: inicialización de Ionic + Vue 3, diseño visual, navegación y estados vacíos honestos.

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

## Scripts

- `npm run dev` — desarrollo en navegador
- `npm run build` — comprobación de tipos y compilación
- `npm run lint` — ESLint
- `npm run typecheck` — TypeScript estricto
- `npm test` — Vitest

## Configuración

Copia `.env.example` a `.env` cuando exista el proyecto de Supabase. Las únicas variables públicas del frontend son:

- `VITE_SUPABASE_URL`
- `VITE_SUPABASE_PUBLISHABLE_KEY`

No hay claves privadas en este repositorio. Supabase, Google OAuth y OpenAI **no** están configurados en esta fase. La aplicación no simula esos servicios.

## Icono

El icono entregado se usa sin rediseño:

- `resources/icon.jpg`: archivo original, 1024×1024, recurso de Capacitor.
- `resources/icon.png`: el mismo archivo en PNG, para `@capacitor/assets`.
- `public/icon.jpg`: icono de la interfaz.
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

No se ha importado Wahapedia, BSData, warhammer.com ni catálogos de pinturas. No hay datos inventados de miniaturas ni de pinturas.
