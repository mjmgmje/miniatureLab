export const APP_THEMES = ['grafito', 'piedra'] as const;
export type AppTheme = (typeof APP_THEMES)[number];

export const DEFAULT_THEME: AppTheme = 'grafito';
export const THEME_STORAGE_KEY = 'ml-theme';

export function isAppTheme(value: string): value is AppTheme {
  return (APP_THEMES as readonly string[]).includes(value);
}

export function readStoredTheme(
  storage: Pick<Storage, 'getItem'> | null = typeof localStorage === 'undefined' ? null : localStorage,
): AppTheme {
  const stored = storage?.getItem(THEME_STORAGE_KEY) ?? '';
  return isAppTheme(stored) ? stored : DEFAULT_THEME;
}

export function persistTheme(
  theme: AppTheme,
  storage: Pick<Storage, 'setItem'> | null = typeof localStorage === 'undefined' ? null : localStorage,
): void {
  storage?.setItem(THEME_STORAGE_KEY, theme);
}

export function applyTheme(theme: AppTheme, root: HTMLElement = document.documentElement): void {
  root.dataset.theme = theme;
  root.classList.toggle('ion-palette-dark', theme === 'grafito');
  root.style.colorScheme = theme === 'grafito' ? 'dark' : 'light';
}
