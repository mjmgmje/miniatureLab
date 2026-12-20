export function profileDisplayName(input: {
  displayName?: string | null;
  googleName?: string | null;
  email?: string | null;
}): string {
  const displayName = input.displayName?.trim();
  if (displayName) {
    return displayName;
  }
  const googleName = input.googleName?.trim();
  if (googleName) {
    return googleName;
  }
  const email = input.email?.trim() ?? '';
  return email.split('@')[0] || '';
}

export function profileInitials(name: string): string {
  const parts = name
    .trim()
    .split(/\s+/)
    .filter(Boolean);
  if (parts.length === 0) {
    return '';
  }
  const first = parts[0] ?? '';
  if (parts.length === 1) {
    return first.slice(0, 2).toUpperCase();
  }
  const last = parts[parts.length - 1] ?? '';
  return `${first[0] ?? ''}${last[0] ?? ''}`.toUpperCase();
}

export function googleAccountName(metadata: Record<string, unknown> | undefined): string {
  const fullName = metadata?.full_name;
  const name = metadata?.name;
  if (typeof fullName === 'string' && fullName.trim()) {
    return fullName.trim();
  }
  if (typeof name === 'string' && name.trim()) {
    return name.trim();
  }
  return '';
}
