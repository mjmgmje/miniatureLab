import { Capacitor } from '@capacitor/core';
import { createClient, type SupabaseClient } from '@supabase/supabase-js';

import { isSupabaseConfigured, readPublicEnv } from '@/config/publicEnv';
import { resolveAuthStorage } from '@/services/authStorage';

let client: SupabaseClient | null = null;

export function getSupabaseClient(): SupabaseClient | null {
  if (!isSupabaseConfigured()) {
    return null;
  }

  if (client) {
    return client;
  }

  const env = readPublicEnv();
  const isNative = Capacitor.isNativePlatform();

  client = createClient(env.supabaseUrl, env.supabasePublishableKey, {
    auth: {
      flowType: 'pkce',
      persistSession: true,
      autoRefreshToken: true,
      detectSessionInUrl: !isNative,
      storage: resolveAuthStorage(isNative),
    },
  });

  return client;
}

export function resetSupabaseClientForTests(): void {
  client = null;
}
