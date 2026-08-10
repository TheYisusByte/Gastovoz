import path from 'path';
import dotenv from 'dotenv';

dotenv.config({ path: path.resolve(process.cwd(), '.env') });

export const config = {
  port: process.env.PORT ? parseInt(process.env.PORT, 10) : 3000,
  openaiApiKey: process.env.OPENAI_API_KEY || '',
  hfApiKey: process.env.HF_API_KEY || '',
  maxFileSize: process.env.MAX_FILE_SIZE ? parseInt(process.env.MAX_FILE_SIZE, 10) : 10 * 1024 * 1024,
  uploadDir: path.resolve(process.cwd(), 'uploads'),
  dbPath: path.resolve(process.cwd(), 'data', 'gastos.db'),
  openaiModelChat: 'gpt-4o-mini',
};

export function validarConfig(): void {
  if (!config.openaiApiKey) {
    console.warn('⚠️ OPENAI_API_KEY no configurada (solo para extracción de IA)');
  }
  if (!config.hfApiKey) {
    console.warn('⚠️ HF_API_KEY no configurada (solo para transcripción de voz)');
  }
  if (config.maxFileSize <= 0) {
    throw new Error('MAX_FILE_SIZE debe ser un número positivo');
  }
}
