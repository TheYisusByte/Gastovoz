export type Categoria =
  | 'Alimentación'
  | 'Transporte'
  | 'Hogar'
  | 'Salud'
  | 'Educación'
  | 'Entretenimiento'
  | 'Tecnología'
  | 'Compras'
  | 'Servicios'
  | 'Viajes'
  | 'Otros';

export type MetodoPago =
  | 'Efectivo'
  | 'Tarjeta de crédito'
  | 'Tarjeta débito'
  | 'Transferencia'
  | 'Nequi'
  | 'Daviplata'
  | 'Bancolombia'
  | 'Otro'
  | 'Desconocido';

export interface Gasto {
  id: number;
  monto: number;
  categoria: Categoria;
  metodo_pago: MetodoPago;
  descripcion: string;
  fecha: string;
  created_at: string;
  updated_at: string;
}

export interface GastoCreate {
  monto: number;
  categoria: Categoria;
  metodo_pago: MetodoPago;
  descripcion: string;
  fecha: string;
}

export interface GastoUpdate {
  monto?: number;
  categoria?: Categoria;
  metodo_pago?: MetodoPago;
  descripcion?: string;
  fecha?: string;
}

export interface RespuestaAPI<T = unknown> {
  ok: boolean;
  data?: T;
  error?: string;
}

export interface GastoDetectado {
  monto: number;
  categoria: string;
  metodo_pago: string;
  descripcion: string;
  fecha: string;
  transcripcion: string;
}

export interface Estadisticas {
  total_mes: number;
  categoria_principal: string;
  monto_categoria_principal: number;
  gastos_por_categoria: Record<string, number>;
  gastos_por_metodo_pago: Record<string, number>;
  total_gastos: number;
}

export interface Paginacion {
  pagina: number;
  limite: number;
  total: number;
  total_paginas: number;
}

export interface ListaGastosResponse {
  gastos: Gasto[];
  paginacion: Paginacion;
}

export interface FiltrosGasto {
  categoria?: string;
  metodo_pago?: string;
  fecha_desde?: string;
  fecha_hasta?: string;
  buscar?: string;
}
