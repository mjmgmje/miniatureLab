import {
  fitWithin,
  isCompressibleImage,
  isPdfFile,
  JPEG_QUALITY,
  MAX_UPLOAD_BYTES,
} from '@/domain/imageCompression';

function loadImage(file: File): Promise<HTMLImageElement> {
  return new Promise((resolve, reject) => {
    const url = URL.createObjectURL(file);
    const image = new Image();
    image.onload = () => {
      URL.revokeObjectURL(url);
      resolve(image);
    };
    image.onerror = () => {
      URL.revokeObjectURL(url);
      reject(new Error('No se pudo leer la imagen.'));
    };
    image.src = url;
  });
}

function canvasToBlob(canvas: HTMLCanvasElement, type: string, quality: number): Promise<Blob> {
  return new Promise((resolve, reject) => {
    canvas.toBlob(
      (blob) => {
        if (!blob) {
          reject(new Error('No se pudo comprimir la imagen.'));
          return;
        }
        resolve(blob);
      },
      type,
      quality,
    );
  });
}

export async function compressImageFile(file: File): Promise<File> {
  if (isPdfFile(file)) {
    if (file.size > MAX_UPLOAD_BYTES) {
      throw new Error('El PDF supera el límite de 5 MB.');
    }
    return file;
  }

  if (!isCompressibleImage(file.type)) {
    throw new Error('El archivo debe ser JPEG, PNG, WebP o PDF.');
  }

  const image = await loadImage(file);
  const size = fitWithin(image.naturalWidth, image.naturalHeight);
  const canvas = document.createElement('canvas');
  canvas.width = size.width;
  canvas.height = size.height;
  const context = canvas.getContext('2d');
  if (!context) {
    throw new Error('No se pudo comprimir la imagen.');
  }

  context.drawImage(image, 0, 0, size.width, size.height);
  const blob = await canvasToBlob(canvas, 'image/jpeg', JPEG_QUALITY);
  if (blob.size > MAX_UPLOAD_BYTES) {
    throw new Error('La imagen comprimida sigue superando el límite de 5 MB.');
  }

  const baseName = file.name.replace(/\.[^.]+$/, '') || 'foto';
  return new File([blob], `${baseName}.jpg`, { type: 'image/jpeg' });
}
