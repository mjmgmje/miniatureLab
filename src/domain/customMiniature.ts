export interface CustomMiniatureDraft {
  name: string;
  gameOrCategory: string;
  description: string;
  scheme: string;
  hasImage: boolean;
}

export interface CustomMiniatureValidation {
  ok: boolean;
  errors: ('name' | 'gameOrCategory' | 'image')[];
}

export function validateCustomMiniature(draft: CustomMiniatureDraft): CustomMiniatureValidation {
  const errors: CustomMiniatureValidation['errors'] = [];

  if (!draft.name.trim()) {
    errors.push('name');
  }

  if (!draft.gameOrCategory.trim()) {
    errors.push('gameOrCategory');
  }

  if (!draft.hasImage) {
    errors.push('image');
  }

  return {
    ok: errors.length === 0,
    errors,
  };
}

export function optionalText(value: string | null | undefined): string | null {
  const trimmed = value?.trim() ?? '';
  return trimmed.length > 0 ? trimmed : null;
}
