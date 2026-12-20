/** PostgREST returns nested rows as an object or a one-item array depending on the join. */
export function firstRelation<T>(value: T | T[] | null | undefined): T | null {
  if (!value) {
    return null;
  }
  return Array.isArray(value) ? (value[0] ?? null) : value;
}
