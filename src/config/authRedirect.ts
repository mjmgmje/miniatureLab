import {
  LOGIN_PATH,
  NATIVE_AUTH_REDIRECT,
  POST_AUTH_PATH,
  WEB_AUTH_CALLBACK_PATH,
} from '@/config/authConstants';

export function webAuthCallbackUrl(origin: string): string {
  return `${origin.replace(/\/$/, '')}${WEB_AUTH_CALLBACK_PATH}`;
}

export function resolveOAuthRedirect(options: {
  isNative: boolean;
  origin: string;
}): string {
  if (options.isNative) {
    return NATIVE_AUTH_REDIRECT;
  }

  return webAuthCallbackUrl(options.origin);
}

export function isNativeAuthCallback(url: string): boolean {
  try {
    const parsed = new URL(url);
    return (
      parsed.protocol === 'app.miniaturelab.client:' &&
      parsed.hostname === 'auth' &&
      parsed.pathname === '/callback'
    );
  } catch {
    return url.startsWith(NATIVE_AUTH_REDIRECT);
  }
}

export function readAuthCallbackParams(url: string): {
  code: string | null;
  error: string | null;
  errorDescription: string | null;
} {
  const parsed = new URL(url);
  const hashParams = new URLSearchParams(parsed.hash.replace(/^#/, ''));

  return {
    code: parsed.searchParams.get('code') ?? hashParams.get('code'),
    error: parsed.searchParams.get('error') ?? hashParams.get('error'),
    errorDescription:
      parsed.searchParams.get('error_description') ?? hashParams.get('error_description'),
  };
}

export function isPublicAuthPath(path: string): boolean {
  return path === LOGIN_PATH || path === WEB_AUTH_CALLBACK_PATH;
}

export function shouldExchangeAuthCode(options: {
  code: string | null;
  hasSession: boolean;
}): boolean {
  return Boolean(options.code) && !options.hasSession;
}

export function resolvePostAuthPath(isAuthenticated: boolean): string {
  return isAuthenticated ? POST_AUTH_PATH : LOGIN_PATH;
}
