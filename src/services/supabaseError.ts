export function throwIfError(
  error: { message: string } | null | undefined,
  fallback = 'No se pudo completar la operación.',
): void {
  if (error) {
    throw new Error(error.message || fallback);
  }
}
