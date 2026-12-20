import { describe, expect, it } from 'vitest';

import { googleAccountName, profileDisplayName, profileInitials } from '@/domain/profileDisplay';

describe('perfil visible', () => {
  it('usa el nombre visible, luego el de Google y luego el email', () => {
    expect(profileDisplayName({ displayName: 'Manuel', googleName: 'Otro', email: 'a@b.c' })).toBe('Manuel');
    expect(profileDisplayName({ displayName: '', googleName: 'Manuel Bellido', email: 'a@b.c' })).toBe(
      'Manuel Bellido',
    );
    expect(profileDisplayName({ email: 'manuel@example.com' })).toBe('manuel');
  });

  it('calcula iniciales sin inventar un nombre', () => {
    expect(profileInitials('Manuel Bellido')).toBe('MB');
    expect(profileInitials('Manuel')).toBe('MA');
    expect(profileInitials('')).toBe('');
    expect(googleAccountName({ full_name: 'Manuel Bellido' })).toBe('Manuel Bellido');
  });
});
