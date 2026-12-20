export interface PublicEnv {
  supabaseUrl: string;
  supabasePublishableKey: string;
}

export function readPublicEnv(
  env: ImportMetaEnv = import.meta.env,
): PublicEnv {
  return {
    supabaseUrl: env.VITE_SUPABASE_URL?.trim() ?? '',
    supabasePublishableKey: env.VITE_SUPABASE_PUBLISHABLE_KEY?.trim() ?? '',
  };
}

export function isSupabaseConfigured(env: PublicEnv = readPublicEnv()): boolean {
  return env.supabaseUrl.length > 0 && env.supabasePublishableKey.length > 0;
}
