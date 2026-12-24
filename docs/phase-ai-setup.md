# Generación de esquemas con IA

La clave de OpenAI vive solo en el servidor. No la pongas en `.env` del frontend ni la pegues en el chat.

## 1. Desplegar la función

En el proyecto de Supabase:

```bash
npx supabase login
npx supabase functions deploy miniature-ai --project-ref <PROJECT_REF>
npx supabase secrets set OPENAI_API_KEY=<TU_CLAVE> --project-ref <PROJECT_REF>
```

Opcional:

```bash
npx supabase secrets set OPENAI_MODEL=gpt-6-luna --project-ref <PROJECT_REF>
```

Si ya existe `OPENAI_TEXT_MODEL`, la función lo usa cuando no hay `OPENAI_MODEL`. Si no hay ninguno de los dos, usa `gpt-6-luna`.

`SUPABASE_URL`, `SUPABASE_ANON_KEY` y `SUPABASE_SERVICE_ROLE_KEY` las inyecta Supabase en la función. No las copies al frontend.

## 2. Qué hace

- **Generar con IA** abre un modal. Mientras la IA trabaja se ve la foto de la miniatura y el mensaje Generando esquemas. Después puedes deslizar o usar las flechas entre el clásico y 2 alternativas. Si hay foto propia o de catálogo (Miniset o Warhammer), esa foto se lee de su bucket y se envía tanto al modelo de texto como al endpoint de edición de imágenes, para conservar la misma figura. Si existe una referencia pero no se puede leer, la generación devuelve un error en lugar de crear una figura diferente sin foto. Solo las miniaturas que no tienen referencia usan generación de imagen desde texto. Solo se guarda el esquema que pulses en Seleccionar.
- El esquema va de la miniatura a MiniParts de texto libre (`piel`, `garrote-cuero`, `general`). Cada MiniPart tiene las capas que decide la IA. Cada capa lleva una pintura o una mezcla con proporciones.
- Lo general, como imprimación o barniz, es otra MiniPart.
- En la ficha cada pintura muestra su color al lado del nombre, usando el hex real del inventario o del catálogo. Si el mismo nombre existe en varias gamas, se usa el hex del inventario o un hex real de ese nombre. Si no hay hex, no se inventa.
- **Editar con IA** pide un cambio y guarda una versión nueva de la receta.
- **Consultar a la IA** guarda la conversación de esa miniatura.
- Si la función o la clave no están configuradas, la app no simula esquemas ni respuestas.
- La IA debe usar nombres exactos del inventario o del catálogo. Así cada pintura puede mostrar su hex real. No se inventan nombres descriptivos, referencias ni hex.
- El esquema clásico puede usar el catálogo para ser fiel a la miniatura. Las alternativas priorizan las pinturas que el usuario ya tiene y solo salen al catálogo si el inventario no cubre esa capa.

## 3. Qué no hacer

- No pongas `OPENAI_API_KEY` en `VITE_` ni en el código del cliente.
- No pegues la clave en el chat.
