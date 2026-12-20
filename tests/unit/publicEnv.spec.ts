import { describe, expect, it } from 'vitest';

import { isSupabaseConfigured, readPublicEnv } from '@/config/publicEnv';

describe('publicEnv', () => {
  it('lee solo las variables públicas del frontend', () => {
    const env = readPublicEnv({
      BASE_URL: '/',
      MODE: 'test',
      DEV: true,
      PROD: false,
      SSR: false,
      VITE_SUPABASE_URL: ' https://example.supabase.co ',
      VITE_SUPABASE_PUBLISHABLE_KEY: ' publishable ',
    });

    expect(env).toEqual({
      supabaseUrl: 'https://example.supabase.co',
      supabasePublishableKey: 'publishable',
    });
    expect(isSupabaseConfigured(env)).toBe(true);
  });

  it('no da por configurado Supabase si faltan valores', () => {
    const env = readPublicEnv({
      BASE_URL: '/',
      MODE: 'test',
      DEV: true,
      PROD: false,
      SSR: false,
    });

    expect(isSupabaseConfigured(env)).toBe(false);
  });
});
