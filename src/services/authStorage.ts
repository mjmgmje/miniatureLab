import { Capacitor } from '@capacitor/core';
import { Preferences } from '@capacitor/preferences';

export interface AuthStorage {
  getItem: (key: string) => Promise<string | null> | string | null;
  setItem: (key: string, value: string) => Promise<void> | void;
  removeItem: (key: string) => Promise<void> | void;
}

const memoryStore = new Map<string, string>();

export const memoryAuthStorage: AuthStorage = {
  getItem(key) {
    return memoryStore.get(key) ?? null;
  },
  setItem(key, value) {
    memoryStore.set(key, value);
  },
  removeItem(key) {
    memoryStore.delete(key);
  },
};

export const preferencesAuthStorage: AuthStorage = {
  async getItem(key) {
    const { value } = await Preferences.get({ key });
    return value;
  },
  async setItem(key, value) {
    await Preferences.set({ key, value });
  },
  async removeItem(key) {
    await Preferences.remove({ key });
  },
};

export function resolveAuthStorage(
  isNative = Capacitor.isNativePlatform(),
): AuthStorage {
  if (isNative) {
    return preferencesAuthStorage;
  }

  if (typeof globalThis.localStorage !== 'undefined') {
    return globalThis.localStorage;
  }

  return memoryAuthStorage;
}
