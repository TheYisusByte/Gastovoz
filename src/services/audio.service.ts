import multer, { FileFilterCallback } from 'multer';
import path from 'path';
import fs from 'fs';
import { config } from '../config/env';
import { FORMATOS_AUDIO_PERMITIDOS } from '../utils/validation';

const storage = multer.diskStorage({
  destination: (_req, _file, callback) => {
    if (!fs.existsSync(config.uploadDir)) {
      fs.mkdirSync(config.uploadDir, { recursive: true });
    }
    callback(null, config.uploadDir);
  },
  filename: (_req, file, callback) => {
    const sufijo = Date.now() + '-' + Math.round(Math.random() * 1e9);
    const extension = path.extname(file.originalname) || '.webm';
    callback(null, 'audio-' + sufijo + extension);
  },
});

export function filtroAudio(_req: Express.Request, file: Express.Multer.File, callback: FileFilterCallback): void {
  if (FORMATOS_AUDIO_PERMITIDOS.includes(file.mimetype)) {
    callback(null, true);
  } else {
    callback(new Error('Formato de audio no soportado: ' + file.mimetype));
  }
}

export const upload = multer({
  storage,
  limits: {
    fileSize: config.maxFileSize,
    files: 1,
  },
  fileFilter: filtroAudio,
});

export async function limpiarArchivo(rutaArchivo: string): Promise<void> {
  try {
    if (fs.existsSync(rutaArchivo)) {
      await fs.promises.unlink(rutaArchivo);
    }
  } catch (error) {
    console.error('Error al limpiar archivo:', error);
  }
}
