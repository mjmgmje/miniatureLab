import { readFileSync } from 'node:fs';
import path from 'node:path';
import { describe, expect, it } from 'vitest';

const root = path.resolve(import.meta.dirname, '../..');

describe('menú inferior de añadir', () => {
  it('sustituye los action sheets de añadir por una hoja reutilizable', () => {
    const sheet = readFileSync(path.join(root, 'src/components/ChoiceSheet.vue'), 'utf8');
    const paints = readFileSync(path.join(root, 'src/views/PaintsPage.vue'), 'utf8');
    const collection = readFileSync(path.join(root, 'src/views/CollectionPage.vue'), 'utf8');

    expect(sheet).toContain('ml-choice-sheet');
    expect(sheet).toContain('pointerdown');
    expect(sheet).toContain("t('common.close')");
    expect(sheet).toContain('route.fullPath');
    expect(sheet).not.toContain('common.cancel');
    expect(paints).toContain('ChoiceSheet');
    expect(paints).toContain("t('paints.addTitle')");
    expect(paints).toContain('onIonViewWillLeave');
    expect(paints).not.toContain('ion-action-sheet');
    expect(collection).toContain('ChoiceSheet');
    expect(collection).toContain("t('collection.addTitle')");
    expect(collection).toContain('onIonViewWillLeave');
    expect(collection).not.toContain('ion-action-sheet');
  });
});
