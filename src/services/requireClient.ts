import type { SupabaseClient } from '@supabase/supabase-js';

import { getSupabaseClient } from '@/services/supabaseClient';

export class DataConfigurationError extends Error {
  constructor() {
    super('Supabase no está configurado en este entorno.');
    this.name = 'DataConfigurationError';
  }
}

export class DataAuthError extends Error {
  constructor() {
    super('Hace falta una sesión autorizada.');
    this.name = 'DataAuthError';
  }
}

export function requireClient(): SupabaseClient {
  const supabase = getSupabaseClient();
  if (!supabase) {
    throw new DataConfigurationError();
  }
  return supabase;
}

export async function requireUserId(): Promise<string> {
  const supabase = requireClient();
  const { data, error } = await supabase.auth.getUser();
  if (error || !data.user) {
    throw new DataAuthError();
  }
  return data.user.id;
}
