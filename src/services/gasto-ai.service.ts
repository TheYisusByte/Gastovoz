import OpenAI from 'openai';
import { config } from '../config/env';
import { GastoDetectado } from '../types/gasto.types';
import { esCategoriaValida, esMetodoPagoValido, esMontoValido, esFechaValida, normalizarDescripcion } from '../utils/validation';

export class ServicioGastoIA {
  private cliente: OpenAI;

  constructor() {
    this.cliente = new OpenAI({
      apiKey: config.openaiApiKey,
    });
  }

  async extraerGasto(transcripcion: string): Promise<GastoDetectado> {
    const prompt = [
      'Eres un asistente experto en extraer información de gastos personales.',
      'Analiza la siguiente transcripción de voz y extrae los datos del gasto en formato JSON.',
      'Moneda: COP (pesos colombianos).',
      'Conversaciones comunes en Colombia: "lucas", "mil", "plata", "pesos",',
      '"quinientos", "millón", "millones", "cincuenta mil", "veinte mil", etc.',
      'Nunca uses "mil" como multiplicador a menos que esté acompañado de un número.',
      'Ejemplos de conversión:',
      '"25 mil" = 25000, "80 mil" = 80000, "15 mil" = 15000,',
      '"180 mil" = 180000, "30 mil" = 30000, "35 mil" = 35000,',
      '"veinte mil" = 20000, "cincuenta mil" = 50000, "medio millón" = 500000,',
      '"25 lucas" = 25000, "30 lucas" = 30000.',
      'Métodos de pago comunes: efectivo, tarjeta, crédito, débito, Nequi, Daviplata, Bancolombia, transferencia.',
      'La fecha debe estar en formato YYYY-MM-DD. Si no se menciona fecha, usa la fecha de hoy.',
      'Si la fecha dice "ayer" usa el día anterior. Si dice "hoy" usa la fecha actual.',
      'Responde SOLO con JSON válido, sin texto adicional, sin markdown, sin etiquetas.',
      'JSON debe tener exactamente estas claves: monto, categoria, metodo_pago, descripcion, fecha.',
      'Categorías permitidas: Alimentación, Transporte, Hogar, Salud, Educación, Entretenimiento, Tecnología, Compras, Servicios, Viajes, Otros.',
      'Métodos de pago permitidos: Efectivo, Tarjeta de crédito, Tarjeta débito, Transferencia, Nequi, Daviplata, Bancolombia, Otro, Desconocido.',
    ].join('\n');

    const response = await this.cliente.chat.completions.create({
      model: config.openaiModelChat,
      messages: [
        { role: 'system', content: prompt },
        { role: 'user', content: transcripcion },
      ],
      response_format: { type: 'json_object' },
      temperature: 0.3,
      max_tokens: 500,
    });

    const content = response.choices[0]?.message?.content;

    if (!content) {
      throw new Error('La IA no retornó respuesta');
    }

    let parsed: Record<string, unknown>;
    try {
      parsed = JSON.parse(content);
    } catch (error) {
      throw new Error('La IA retornó JSON inválido: ' + content);
    }

    const resultado = this.validarYNormalizar(parsed, transcripcion);

    if (!resultado) {
      throw new Error('La respuesta de la IA no pudó ser validada');
    }

    return resultado;
  }

  private validarYNormalizar(parsed: Record<string, unknown>, transcripcion: string): GastoDetectado | null {
    const monto = parsed.monto;
    const categoria = typeof parsed.categoria === 'string' ? parsed.categoria.trim() : '';
    const metodoPago = typeof parsed.metodo_pago === 'string' ? parsed.metodo_pago.trim() : '';
    const descripcion = typeof parsed.descripcion === 'string' ? parsed.descripcion.trim() : '';
    const fecha = typeof parsed.fecha === 'string' ? parsed.fecha.trim() : '';

    if (!esMontoValido(monto as number)) return null;
    if (!esCategoriaValida(categoria)) return null;
    if (!esMetodoPagoValido(metodoPago)) return null;

    const descripcionNormalizada = normalizarDescripcion(descripcion);
    if (!descripcionNormalizada) return null;

    const fechaValida = esFechaValida(fecha) ? fecha : new Date().toISOString().slice(0, 10);

    return {
      monto: Math.round(monto as number),
      categoria,
      metodo_pago: metodoPago,
      descripcion: descripcionNormalizada,
      fecha: fechaValida,
      transcripcion,
    };
  }
}

export const servicioGastoIA = new ServicioGastoIA();
