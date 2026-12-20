import { computed, ref, watch, type ComputedRef, type Ref } from 'vue';

const DEFAULT_PAGE_SIZE = 40;

/** Shows a growing slice of a list and resets when the source filters change. */
export function usePagedList<T>(
  source: Ref<T[]>,
  resetOn: Ref<unknown> | Ref<unknown>[],
  pageSize = DEFAULT_PAGE_SIZE,
): {
  shown: ComputedRef<T[]>;
  hasMore: ComputedRef<boolean>;
  showMore: () => void;
} {
  const shownCount = ref(pageSize);
  const shown = computed(() => source.value.slice(0, shownCount.value));
  const hasMore = computed(() => shown.value.length < source.value.length);

  function showMore(): void {
    shownCount.value += pageSize;
  }

  watch(
    resetOn,
    () => {
      shownCount.value = pageSize;
    },
    { deep: true },
  );

  return { shown, hasMore, showMore };
}
