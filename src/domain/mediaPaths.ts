export function isPdfPath(path: string): boolean {
  return path.trim().toLocaleLowerCase('es').endsWith('.pdf');
}

export function isImagePath(path: string): boolean {
  return /\.(jpe?g|png|webp|gif)$/i.test(path.trim());
}
