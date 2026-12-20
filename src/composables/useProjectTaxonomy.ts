import { computed, ref, type ComputedRef, type Ref } from 'vue';
import { useI18n } from 'vue-i18n';

import { useAppStore } from '@/stores/app';
import { useCollectionStore } from '@/stores/collection';

interface TaxonomyButton {
  text: string;
  role?: string;
  handler?: () => void;
}

/** Shared game/faction pickers for project create and edit forms. */
export function useProjectTaxonomy(
  gameId: Ref<string>,
  factionId: Ref<string>,
): {
  gameOpen: Ref<boolean>;
  factionOpen: Ref<boolean>;
  selectedGameName: ComputedRef<string>;
  selectedFactionName: ComputedRef<string>;
  gameButtons: ComputedRef<TaxonomyButton[]>;
  factionButtons: ComputedRef<TaxonomyButton[]>;
  selectGame: (nextGameId: string) => void;
} {
  const { t } = useI18n();
  const appStore = useAppStore();
  const collectionStore = useCollectionStore();
  const locale = computed(() => appStore.locale);
  const gameOpen = ref(false);
  const factionOpen = ref(false);

  const visibleFactions = computed(() =>
    collectionStore.factions.filter((faction) => !gameId.value || faction.gameId === gameId.value),
  );
  const selectedGameName = computed(() => {
    const game = collectionStore.games.find((entry) => entry.id === gameId.value);
    if (!game) {
      return t('common.none');
    }
    return locale.value === 'en' ? game.nameEn : game.nameEs;
  });
  const selectedFactionName = computed(() => {
    const faction = visibleFactions.value.find((entry) => entry.id === factionId.value);
    if (!faction) {
      return t('projects.noFaction');
    }
    return locale.value === 'en' ? faction.nameEn : (faction.nameEs || faction.nameEn);
  });

  function selectGame(nextGameId: string): void {
    gameId.value = nextGameId;
    factionId.value = '';
  }

  const gameButtons = computed(() => [
    {
      text: t('common.none'),
      handler: () => {
        selectGame('');
      },
    },
    ...collectionStore.games.map((game) => ({
      text: locale.value === 'en' ? game.nameEn : game.nameEs,
      handler: () => {
        selectGame(game.id);
      },
    })),
    { text: t('common.cancel'), role: 'cancel' as const },
  ]);
  const factionButtons = computed(() => [
    {
      text: t('projects.noFaction'),
      handler: () => {
        factionId.value = '';
      },
    },
    ...visibleFactions.value.map((faction) => ({
      text: locale.value === 'en' ? faction.nameEn : (faction.nameEs || faction.nameEn),
      handler: () => {
        factionId.value = faction.id;
      },
    })),
    { text: t('common.cancel'), role: 'cancel' as const },
  ]);

  return {
    gameOpen,
    factionOpen,
    selectedGameName,
    selectedFactionName,
    gameButtons,
    factionButtons,
    selectGame,
  };
}
