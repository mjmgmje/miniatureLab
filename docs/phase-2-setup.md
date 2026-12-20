# Fase 2 — aplicar Supabase, allowlist y Google OAuth

Este entorno de implementación no tiene `VITE_SUPABASE_URL` ni `VITE_SUPABASE_PUBLISHABLE_KEY`. No se ha conectado al proyecto remoto, no se han aplicado migraciones y no se ha iniciado sesión. El código no simula Auth ni Supabase.

No pegues claves en el chat. Guárdalas solo en tu `.env` local o en los paneles de Supabase y Google.

## 1. Variables públicas del frontend

1. Abre `https://supabase.com/dashboard`.
2. Entra en tu proyecto de MiniatureLab.
3. Ve a **Project Settings → API**. También puede aparecer como **Project Settings → API Keys**.
4. Copia **Project URL**.
5. Copia la clave **publishable** (`sb_publishable_...`). Si tu proyecto aún muestra la clave **anon** `public`, esa es la equivalente pública. No copies `service_role` ni ninguna clave secreta.
6. En la raíz del repositorio, copia `.env.example` a `.env`.
7. Guarda:
   - `VITE_SUPABASE_URL` = Project URL
   - `VITE_SUPABASE_PUBLISHABLE_KEY` = clave publishable o anon public
8. `.env` no se sube a Git.

Comprobación: `npm run dev` y abre Perfil. Si las variables están bien, verás el botón de Google. Si faltan, verás que Supabase no está configurado.

## 2. Aplicar migraciones

1. Abre `https://supabase.com/dashboard/project/_/sql/new` y elige tu proyecto. La URL real incluye el id del proyecto: `https://supabase.com/dashboard/project/<PROJECT_REF>/sql/new`.
2. Pega y ejecuta, en este orden:
   - `supabase/migrations/20261220170000_phase2_schema.sql`
   - `supabase/migrations/20261220170100_phase2_rls_auth_storage.sql`
3. En **Table Editor**, comprueba que existen `games`, `allowed_users`, `profiles` y el resto de tablas del modelo.
4. En `allowed_users` debe haber una sola fila activa: `mbellidolama@gmail.com`.
5. En `games` debe estar Age of Sigmar activo. No debe haber miniaturas ni pinturas precargadas.
6. En **Storage**, el bucket `user-private` debe existir y no ser público.

Si el SQL Editor rechaza el trigger sobre `auth.users`, no lo omitas: sin ese trigger un tercero podría crear usuario. Vuelve a ejecutar el segundo archivo completo.

## 3. Hook de alta (recomendado, además del trigger)

El trigger ya bloquea emails no autorizados. El hook oficial lo refuerza antes de crear el usuario.

1. Abre `https://supabase.com/dashboard/project/<PROJECT_REF>/auth/hooks`.
2. En **Before User Created**, elige **Postgres**.
3. Schema: `public`.
4. Function: `hook_restrict_signup_by_allowlist`.
5. Guarda y deja el hook activado.

Comprobación: un alta con otro email de Google debe fallar. El email autorizado debe poder crear perfil.

## 4. URLs de redirección de Supabase

1. Abre `https://supabase.com/dashboard/project/<PROJECT_REF>/auth/url-configuration`.
2. Site URL de desarrollo: el origen real de Vite, por ejemplo `http://localhost:5174` si el 5173 está ocupado.
3. En **Redirect URLs** añade exactamente el callback de ese origen:
   - `http://localhost:5173/auth/callback`
   - `http://localhost:5174/auth/callback`
   - `app.miniaturelab.client://auth/callback`
4. Guarda.

## 5. Google y Supabase Auth

Si Google ya está creado, solo verifica estos valores. No hace falta crear otro cliente.

1. Google Cloud: `https://console.cloud.google.com/apis/credentials`
2. El cliente OAuth de tipo **Web** debe tener como redirect URI:
   - `https://<PROJECT_REF>.supabase.co/auth/v1/callback`
3. Supabase: `https://supabase.com/dashboard/project/<PROJECT_REF>/auth/providers`
4. Provider **Google** activado, con el Client ID y el Client Secret de ese cliente web.
5. El Client Secret se queda en Supabase. No va al frontend ni a Git.

Comprobación: en el navegador, **Continuar con Google** debe abrir Google, volver a `/auth/callback` y dejar la sesión en Explorar. Recargar la página debe conservar la sesión. **Cerrar sesión** debe volver a `/login`.

## 6. Deep link nativo, cuando existan los proyectos Capacitor

Los proyectos `ios/` y `android/` aún no están generados. Cuando los crees:

1. iOS: en `Info.plist`, URL scheme `app.miniaturelab.client`.
2. Android: intent-filter `VIEW` con scheme `app.miniaturelab.client` y host `auth`.
3. El login nativo usa `@capacitor/browser` (Safari View Controller / Custom Tabs). No uses una WebView embebida.

## 7. Qué no configurar ahora

- OpenAI: fase posterior. No pongas `OPENAI_API_KEY` en el frontend.
- Wahapedia, BSData u otros catálogos: no se importan.
