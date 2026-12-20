import { describe, expect, it } from 'vitest';

import { AUTHORIZED_EMAIL, NATIVE_AUTH_REDIRECT } from '@/config/authConstants';
import {
  isNativeAuthCallback,
  isPublicAuthPath,
  readAuthCallbackParams,
  resolveOAuthRedirect,
  webAuthCallbackUrl,
} from '@/config/authRedirect';
import { isAuthorizedEmail } from '@/services/authService';

describe('auth redirect', () => {
  it('usa el callback web y el deep link nativo', () => {
    expect(webAuthCallbackUrl('http://localhost:5173')).toBe(
      'http://localhost:5173/auth/callback',
    );
    expect(resolveOAuthRedirect({ isNative: false, origin: 'http://localhost:5173' })).toBe(
      'http://localhost:5173/auth/callback',
    );
    expect(resolveOAuthRedirect({ isNative: true, origin: 'http://localhost:5173' })).toBe(
      NATIVE_AUTH_REDIRECT,
    );
  });

  it('reconoce el callback nativo y lee el código PKCE', () => {
    expect(isNativeAuthCallback('app.miniaturelab.client://auth/callback?code=abc')).toBe(true);
    expect(isNativeAuthCallback('https://example.com/auth/callback?code=abc')).toBe(false);
    expect(readAuthCallbackParams('http://localhost:5173/auth/callback?code=pkce-code')).toEqual({
      code: 'pkce-code',
      error: null,
      errorDescription: null,
    });
  });

  it('deja públicas solo las rutas de acceso', () => {
    expect(isPublicAuthPath('/login')).toBe(true);
    expect(isPublicAuthPath('/auth/callback')).toBe(true);
    expect(isPublicAuthPath('/tabs/profile')).toBe(false);
  });
});

describe('allowlist de cliente', () => {
  it('solo reconoce el email autorizado, sin sustituir la comprobación de backend', () => {
    expect(AUTHORIZED_EMAIL).toBe('mbellidolama@gmail.com');
    expect(isAuthorizedEmail('MBellidoLama@gmail.com')).toBe(true);
    expect(isAuthorizedEmail('otra@example.com')).toBe(false);
  });
});
