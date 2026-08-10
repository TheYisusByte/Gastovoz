import { Categoria, MetodoPago } from '../types/gasto.types';

export const CATEGORIAS_PERMITIDAS: readonly Categoria[] = [
  'Alimentación',
  'Transporte',
  'Hogar',
  'Salud',
  'Educación',
  'Entretenimiento',
  'Tecnología',
  'Compras',
  'Servicios',
  'Viajes',
  'Otros',
];

export const METODOS_PAGO_PERMITIDOS: readonly MetodoPago[] = [
  'Efectivo',
  'Tarjeta de crédito',
  'Tarjeta débito',
  'Transferencia',
  'Nequi',
  'Daviplata',
  'Bancolombia',
  'Otro',
  'Desconocido',
];

export const FORMATOS_AUDIO_PERMITIDOS: readonly string[] = [
  'audio/webm',
  'audio/mp4',
  'audio/wav',
  'audio/mpeg',
  'audio/ogg',
  'application/octet-stream',
];

export function esCategoriaValida(valor: string): valor is Categoria {
  return CATEGORIAS_PERMITIDAS.includes(valor as Categoria);
}

export function esMetodoPagoValido(valor: string): valor is MetodoPago {
  return METODOS_PAGO_PERMITIDOS.includes(valor as MetodoPago);
}

export function esMontoValido(valor: number): boolean {
  return typeof valor === 'number' && valor > 0 && Number.isFinite(valor) && valor <= 1000000000;
}

export function esFechaValida(valor: string): boolean {
  if (!/^\d{4}-\d{2}-\d{2}$/.test(valor)) return false;
  const fecha = new Date(valor + 'T00:00:00');
  return !Number.isNaN(fecha.getTime()) && fecha.toISOString().slice(0, 10) === valor;
}

export function esIdValido(valor: string | number): boolean {
  const id = typeof valor === 'string' ? parseInt(valor, 10) : valor;
  return Number.isInteger(id) && id > 0;
}

export function normalizarDescripcion(valor: string): string {
  const limpio = valor.trim().replace(/\s+/g, ' ');
  return limpio.length > 200 ? limpio.slice(0, 200) : limpio;
}
