export interface ProjectRecord {
  id: string;
  userId: string;
  name: string;
  description: string | null;
  coverPhotoId: string | null;
  coverStoragePath: string | null;
  gameId: string | null;
  factionId: string | null;
  gameNameEs: string | null;
  gameNameEn: string | null;
  factionNameEs: string | null;
  factionNameEn: string | null;
  createdAt: string;
  updatedAt: string;
}

export interface ProjectDraft {
  name: string;
  description: string;
}

export function validateProjectName(name: string): boolean {
  return name.trim().length > 0;
}

export function projectGameLabel(project: ProjectRecord, locale: 'es' | 'en' = 'es'): string {
  if (locale === 'es') {
    return project.gameNameEs?.trim() || project.gameNameEn?.trim() || '';
  }
  return project.gameNameEn?.trim() || project.gameNameEs?.trim() || '';
}

export function projectFactionLabel(project: ProjectRecord, locale: 'es' | 'en' = 'es'): string {
  if (locale === 'es') {
    return project.factionNameEs?.trim() || project.factionNameEn?.trim() || '';
  }
  return project.factionNameEn?.trim() || project.factionNameEs?.trim() || '';
}
