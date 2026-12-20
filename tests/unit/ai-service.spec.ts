import { FunctionsHttpError } from '@supabase/supabase-js';
import { describe, expect, it } from 'vitest';

import { readAiInvokeError } from '@/services/aiService';

describe('errores de la función de IA', () => {
  it('lee el mensaje real del cuerpo cuando invoke solo dice non-2xx', async () => {
    const response = new Response(JSON.stringify({ error: 'OpenAI no pudo completar la petición.' }), {
      status: 500,
      headers: { 'Content-Type': 'application/json' },
    });
    const error = new FunctionsHttpError(response);
    await expect(readAiInvokeError(error, null, response)).resolves.toBe(
      'OpenAI no pudo completar la petición.',
    );
  });

  it('no muestra el mensaje genérico de supabase-js', async () => {
    const error = new Error('Edge Function returned a non-2xx status code');
    await expect(readAiInvokeError(error, null)).resolves.toBe(
      'La IA no está configurada en el servidor. No se simulan esquemas ni respuestas.',
    );
  });
});
