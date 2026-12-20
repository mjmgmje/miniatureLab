import { App } from '@capacitor/app';
import { Browser } from '@capacitor/browser';
import { Capacitor } from '@capacitor/core';
import type { Session, SupabaseClient } from '@supabase/supabase-js';

import { AUTHORIZED_EMAIL } from '@/config/authConstants';
import {
  isNativeAuthCallback,
  readAuthCallbackParams,
  resolveOAuthRedirect,
  shouldExchangeAuthCode,
} from '@/config/authRedirect';
import { mapProfileRow, type UserProfile } from '@/domain/profile';
import { getSupabaseClient } from '@/services/supabaseClient';

export class AuthConfigurationError extends Error {
  constructor() {
    super('Supabase no está configurado en este entorno.');
    this.name = 'AuthConfigurationError';
  }
}

export class AuthUnauthorizedError extends Error {
  constructor() {
    super('Esta cuenta no está autorizada en MiniatureLab.');
    this.name = 'AuthUnauthorizedError';
  }
}

function requireClient(): SupabaseClient {
  const supabase = getSupabaseClient();
  if (!supabase) {
    throw new AuthConfigurationError();
  }
  return supabase;
}

export function isAuthorizedEmail(email: string | null | undefined): boolean {
  return (email ?? '').trim().toLowerCase() === AUTHORIZED_EMAIL;
}

export async function getCurrentSession(): Promise<Session | null> {
  const supabase = getSupabaseClient();
  if (!supabase) {
    return null;
  }

  const { data, error } = await supabase.auth.getSession();
  if (error) {
    throw error;
  }
  return data.session;
}

export async function assertAuthorizedSession(session: Session | null): Promise<Session | null> {
  if (!session) {
    return null;
  }

  if (!isAuthorizedEmail(session.user.email)) {
    await signOut();
    throw new AuthUnauthorizedError();
  }

  const supabase = requireClient();
  const { data, error } = await supabase.rpc('is_authorized');
  if (error) {
    throw error;
  }
  if (data !== true) {
    await signOut();
    throw new AuthUnauthorizedError();
  }

  return session;
}

export async function signInWithGoogle(): Promise<void> {
  const supabase = requireClient();
  const isNative = Capacitor.isNativePlatform();
  const redirectTo = resolveOAuthRedirect({
    isNative,
    origin: window.location.origin,
  });

  const { data, error } = await supabase.auth.signInWithOAuth({
    provider: 'google',
    options: {
      redirectTo,
      skipBrowserRedirect: isNative,
      queryParams: {
        prompt: 'select_account',
      },
    },
  });

  if (error) {
    throw error;
  }

  if (isNative) {
    if (!data.url) {
      throw new Error('Supabase no devolvió la URL de Google.');
    }
    await Browser.open({ url: data.url });
  }
}

export async function completeOAuthCallback(url: string): Promise<Session | null> {
  const supabase = requireClient();
  const params = readAuthCallbackParams(url);

  if (params.error) {
    throw new Error(params.errorDescription || params.error);
  }

  const existing = await getCurrentSession();
  if (!shouldExchangeAuthCode({ code: params.code, hasSession: existing !== null })) {
    return assertAuthorizedSession(existing);
  }

  const { data, error } = await supabase.auth.exchangeCodeForSession(params.code as string);
  if (error) {
    const recovered = await getCurrentSession();
    if (recovered) {
      return assertAuthorizedSession(recovered);
    }
    throw error;
  }

  return assertAuthorizedSession(data.session);
}

export async function handleNativeAuthUrl(url: string): Promise<Session | null> {
  if (!isNativeAuthCallback(url)) {
    return null;
  }

  try {
    return await completeOAuthCallback(url);
  } finally {
    if (Capacitor.isNativePlatform()) {
      await Browser.close().catch(() => undefined);
    }
  }
}

export async function registerNativeAuthListener(
  onSession: (session: Session | null) => Promise<void> | void,
  onError: (error: unknown) => void,
): Promise<() => void> {
  if (!Capacitor.isNativePlatform() || !getSupabaseClient()) {
    return () => undefined;
  }

  const launch = await App.getLaunchUrl();
  if (launch?.url) {
    try {
      const session = await handleNativeAuthUrl(launch.url);
      if (session) {
        await onSession(session);
      }
    } catch (error) {
      onError(error);
    }
  }

  const handle = await App.addListener('appUrlOpen', ({ url }) => {
    void handleNativeAuthUrl(url)
      .then((session) => {
        if (session) {
          return onSession(session);
        }
        return undefined;
      })
      .catch(onError);
  });

  return () => {
    void handle.remove();
  };
}

export async function signOut(): Promise<void> {
  const supabase = getSupabaseClient();
  if (!supabase) {
    return;
  }

  const { error } = await supabase.auth.signOut();
  if (error) {
    throw error;
  }
}

export async function loadOwnProfile(): Promise<UserProfile> {
  const supabase = requireClient();
  const { data, error } = await supabase.rpc('ensure_own_profile');
  if (error) {
    throw error;
  }

  const row = Array.isArray(data) ? data[0] : data;
  if (!row || typeof row !== 'object' || !('id' in row)) {
    throw new Error('No se pudo leer el perfil.');
  }

  return mapProfileRow(
    row as { id: string; display_name: string | null; locale: string },
  );
}

export async function updateOwnProfile(input: {
  displayName: string;
  locale: 'es' | 'en';
}): Promise<UserProfile> {
  const supabase = requireClient();
  const session = await getCurrentSession();
  if (!session) {
    throw new Error('No hay sesión.');
  }

  const { data, error } = await supabase
    .from('profiles')
    .update({
      display_name: input.displayName.trim() || null,
      locale: input.locale,
    })
    .eq('id', session.user.id)
    .select('id, display_name, locale')
    .single();

  if (error) {
    throw error;
  }

  return mapProfileRow(data);
}

export async function deleteOwnAccount(): Promise<void> {
  const supabase = requireClient();
  const { error } = await supabase.rpc('delete_own_account');
  if (error) {
    throw error;
  }
  await signOut().catch(() => undefined);
}

export function subscribeToAuthChanges(
  onChange: (session: Session | null) => void,
): () => void {
  const supabase = getSupabaseClient();
  if (!supabase) {
    return () => undefined;
  }

  const { data } = supabase.auth.onAuthStateChange((_event, session) => {
    onChange(session);
  });

  return () => {
    data.subscription.unsubscribe();
  };
}
