import { watch } from 'vue';

import { cacheScope, cacheGeneration } from '@/services/dataCache';
import { compressImageFile } from '@/services/imageCompression';
import { requireClient, requireUserId } from '@/services/requireClient';

export const PRIVATE_BUCKET = 'user-private';

export class StorageBucketError extends Error {
  constructor() {
    super(
      'El bucket privado user-private no está disponible. Aplica las migraciones de Supabase; no se simula el almacenamiento.',
    );
    this.name = 'StorageBucketError';
  }
}

function isMissingBucket(message: string): boolean {
  const normalized = message.toLowerCase();
  return (
    normalized.includes('bucket not found')
    || normalized.includes('not found')
    || normalized.includes('does not exist')
  );
}

export async function assertPrivateBucketAvailable(): Promise<void> {
  const supabase = requireClient();
  const { error } = await supabase.storage.from(PRIVATE_BUCKET).list('', { limit: 1 });
  if (error && isMissingBucket(error.message)) {
    throw new StorageBucketError();
  }
}

export async function uploadPrivateFile(
  pathWithoutUser: string,
  file: File,
): Promise<string> {
  await assertPrivateBucketAvailable();
  const userId = await requireUserId();
  const compressed = await compressImageFile(file);
  const storagePath = `${userId}/${pathWithoutUser}`;
  const supabase = requireClient();
  const { error } = await supabase.storage.from(PRIVATE_BUCKET).upload(storagePath, compressed, {
    upsert: true,
    contentType: compressed.type,
  });

  if (error) {
    if (isMissingBucket(error.message)) {
      throw new StorageBucketError();
    }
    throw new Error(error.message);
  }

  signedCache.delete(signedKey(PRIVATE_BUCKET, storagePath));
  return storagePath;
}

const signedCache = new Map<string, { url: string; expires: number }>();
const signedPending = new Map<string, Promise<string | null>>();
watch(cacheScope, () => { signedCache.clear(); signedPending.clear(); }, { flush: 'sync' });

const signedKey = (bucket: string, path: string) => bucket + ':' + path;
export async function signPaths(bucket: string, paths: string[]): Promise<Record<string, string>> {
  const output: Record<string, string> = {};
  const waiters: Promise<void>[] = [];
  const missing: string[] = [];
  const epoch = cacheGeneration();
  for (const path of new Set(paths)) {
    const key = signedKey(bucket, path);
    const cached = signedCache.get(key);
    const pending = signedPending.get(key);
    if (cached && cached.expires > Date.now()) output[path] = cached.url;
    else if (pending) waiters.push(pending.then((url) => { if (url) output[path] = url; }));
    else missing.push(path);
  }
  for (let offset = 0; offset < missing.length; offset += 100) {
    const batch = missing.slice(offset, offset + 100);
    const task = Promise.resolve().then(async () => {
      const { data, error } = await requireClient().storage.from(bucket).createSignedUrls(batch, 30 * 60);
      return error ? [] : data ?? [];
    }).catch(() => []);
    for (const path of batch) {
      const key = signedKey(bucket, path);
      const promise = task.then((rows) => {
        const url = rows.find((row) => row.path === path)?.signedUrl ?? null;
        if (url && epoch === cacheGeneration()) {
          signedCache.set(key, { url, expires: Date.now() + 25 * 60_000 });
          if (signedCache.size > 2000) signedCache.delete(signedCache.keys().next().value!);
        }
        return url;
      }).finally(() => { if (signedPending.get(key) === promise) signedPending.delete(key); });
      signedPending.set(key, promise);
      waiters.push(promise.then((url) => { if (url) output[path] = url; }));
    }
  }
  await Promise.all(waiters);
  return epoch === cacheGeneration() ? output : {};
}

export async function createPrivateSignedUrl(storagePath: string): Promise<string | null> {
  return (await signPaths(PRIVATE_BUCKET, [storagePath]))[storagePath] ?? null;
}

export async function removePrivateFile(storagePath: string): Promise<void> {
  const supabase = requireClient();
  await supabase.storage.from(PRIVATE_BUCKET).remove([storagePath]);
  signedCache.delete(signedKey(PRIVATE_BUCKET, storagePath));
}

/** Reference images are stored outside each user's private uploads. */
export async function createCatalogSignedUrl(storagePath: string): Promise<string | null> {
  return (await signPaths('catalog-reference', [storagePath]))[storagePath] ?? null;
}
