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

  return storagePath;
}

export async function createPrivateSignedUrl(storagePath: string): Promise<string | null> {
  const supabase = requireClient();
  const { data, error } = await supabase.storage
    .from(PRIVATE_BUCKET)
    .createSignedUrl(storagePath, 60 * 30);

  if (error || !data?.signedUrl) {
    return null;
  }

  return data.signedUrl;
}

export async function removePrivateFile(storagePath: string): Promise<void> {
  const supabase = requireClient();
  await supabase.storage.from(PRIVATE_BUCKET).remove([storagePath]);
}

/** Reference images are stored outside each user's private uploads. */
export async function createCatalogSignedUrl(storagePath: string): Promise<string | null> {
  const { data, error } = await requireClient().storage
    .from('catalog-reference')
    .createSignedUrl(storagePath, 60 * 30);
  return error ? null : (data?.signedUrl ?? null);
}
