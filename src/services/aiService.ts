import { FunctionsHttpError } from '@supabase/supabase-js';

import type { GeneratedSchemeOption } from '@/domain/aiScheme';
import { requireClient } from '@/services/requireClient';

export class AiUnavailableError extends Error {
  constructor(message = 'La IA no está configurada en el servidor. No se simulan esquemas ni respuestas.') {
    super(message);
    this.name = 'AiUnavailableError';
  }
}

export interface AiMessage {
  id: string;
  role: 'user' | 'assistant' | 'system';
  content: string;
  createdAt: string;
}

export interface AiResult {
  schemeId?: string;
  recipeId?: string;
  reply?: string;
  options?: GeneratedSchemeOption[];
}

function messageFromPayload(value: unknown): string | null {
  if (!value || typeof value !== 'object') {
    return null;
  }
  if ('error' in value && typeof value.error === 'string' && value.error.trim()) {
    return value.error.trim();
  }
  if ('message' in value && typeof value.message === 'string' && value.message.trim()) {
    return value.message.trim();
  }
  return null;
}

export async function readAiInvokeError(
  error: unknown,
  data: unknown,
  response?: Response,
): Promise<string> {
  const fromData = messageFromPayload(data);
  if (fromData) {
    return fromData;
  }

  const context = error instanceof FunctionsHttpError
    ? error.context
    : response;
  if (context instanceof Response) {
    try {
      const payload = await context.clone().json();
      const fromBody = messageFromPayload(payload);
      if (fromBody) {
        return fromBody;
      }
    } catch {
      try {
        const text = (await context.clone().text()).trim();
        if (text) {
          return text;
        }
      } catch {
        // Keep the fallback below.
      }
    }
  }

  if (error instanceof Error && error.message && error.message !== 'Edge Function returned a non-2xx status code') {
    return error.message;
  }
  return 'La IA no está configurada en el servidor. No se simulan esquemas ni respuestas.';
}

export async function requestMiniatureAi(input: {
  miniatureId: string;
  action: 'generate' | 'edit' | 'consult' | 'select';
  prompt: string;
  schemeId?: string | null;
  scheme?: GeneratedSchemeOption;
}): Promise<AiResult> {
  const supabase = requireClient();
  const { data, error, response } = await supabase.functions.invoke('miniature-ai', {
    body: {
      miniatureId: input.miniatureId,
      action: input.action,
      prompt: input.prompt,
      schemeId: input.schemeId ?? null,
      scheme: input.scheme ?? null,
    },
  });
  if (error || (data && typeof data === 'object' && 'error' in data)) {
    throw new AiUnavailableError(await readAiInvokeError(error, data, response));
  }
  return (data ?? {}) as AiResult;
}

export async function listAiMessages(miniatureId: string): Promise<AiMessage[]> {
  const supabase = requireClient();
  const { data: conversation, error } = await supabase
    .from('ai_conversations')
    .select('id')
    .eq('user_miniature_id', miniatureId)
    .maybeSingle();
  if (error) {
    throw new Error(error.message);
  }
  if (!conversation) {
    return [];
  }
  const { data, error: messageError } = await supabase
    .from('ai_messages')
    .select('id, role, content, created_at')
    .eq('conversation_id', conversation.id)
    .order('created_at', { ascending: true });
  if (messageError) {
    throw new Error(messageError.message);
  }
  return ((data ?? []) as {
    id: string;
    role: string;
    content: string;
    created_at: string;
  }[])
    .filter((row) => row.role === 'user' || row.role === 'assistant' || row.role === 'system')
    .map((row) => ({
      id: row.id,
      role: row.role as AiMessage['role'],
      content: row.content,
      createdAt: row.created_at,
    }));
}
