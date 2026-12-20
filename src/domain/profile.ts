export interface UserProfile {
  id: string;
  displayName: string | null;
  locale: 'es' | 'en';
}

export function mapProfileRow(row: {
  id: string;
  display_name: string | null;
  locale: string;
}): UserProfile {
  return {
    id: row.id,
    displayName: row.display_name,
    locale: row.locale === 'en' ? 'en' : 'es',
  };
}
