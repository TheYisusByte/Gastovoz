import { HfInference } from '@huggingface/inference';
import fs from 'fs';
import path from 'path';
import { config } from '../config/env';

export class ServicioASR {
  private cliente: HfInference;

  constructor() {
    this.cliente = new HfInference(config.hfApiKey);
  }

  async transcribir(rutaArchivo: string): Promise<string> {
    if (!fs.existsSync(rutaArchivo)) {
      throw new Error('Archivo de audio no encontrado');
    }

    const contenido = fs.readFileSync(rutaArchivo);
    const extension = path.extname(rutaArchivo).toLowerCase();
    const mapeoTipo: Record<string, string> = {
      '.wav': 'audio/wav',
      '.webm': 'audio/webm',
      '.mp3': 'audio/mpeg',
      '.mp4': 'audio/mp4',
      '.ogg': 'audio/ogg',
      '.m4a': 'audio/mp4',
    };
    const tipoMime = mapeoTipo[extension] || 'audio/wav';
    const datosAudio = new Blob([contenido], { type: tipoMime });

    try {
      const resultado = await this.cliente.automaticSpeechRecognition({
        model: 'openai/whisper-large-v3',
        data: datosAudio,
        provider: 'hf-inference',
      });

      const texto = typeof resultado === 'string' ? resultado : resultado?.text ?? '';

      if (!texto || texto.trim().length < 2) {
        throw new Error('La transcripción retornó texto vacío');
      }

      return texto.trim();
    } catch (error) {
      const mensaje = error instanceof Error ? error.message : 'Error desconocido';
      console.error('[ServicioASR.transcribir]', mensaje);

      if (mensaje.includes('429') || mensaje.includes('quota') || mensaje.includes('rate')) {
        throw new Error('Límite de solicitudes excedido. Intenta más tarde.');
      }
      if (mensaje.includes('401') || mensaje.includes('token') || mensaje.includes('Unauthorized')) {
        throw new Error('Credenciales de HuggingFace inválidas.');
      }

      throw error;
    }
  }
}

export const servicioASR = new ServicioASR();
