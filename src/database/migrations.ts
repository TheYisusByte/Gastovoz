import { obtenerBaseDatos, guardarBaseDatos, conectarBaseDatos } from './database';
import { CATEGORIAS_PERMITIDAS, METODOS_PAGO_PERMITIDOS } from '../utils/validation';

export async function inicializarBaseDatos(): Promise<void> {
  await conectarBaseDatos();

  const db = obtenerBaseDatos();

  db.exec(`
    CREATE TABLE IF NOT EXISTS gastos (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      monto INTEGER NOT NULL,
      categoria TEXT NOT NULL,
      metodo_pago TEXT NOT NULL,
      descripcion TEXT NOT NULL,
      fecha TEXT NOT NULL,
      created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
      updated_at DATETIME DEFAULT CURRENT_TIMESTAMP
    )
  `);

  db.exec(`
    CREATE INDEX IF NOT EXISTS idx_gastos_fecha ON gastos(fecha);
    CREATE INDEX IF NOT EXISTS idx_gastos_categoria ON gastos(categoria);
    CREATE INDEX IF NOT EXISTS idx_gastos_metodo_pago ON gastos(metodo_pago)
  `);

  guardarBaseDatos();
  console.log('Base de datos inicializada correctamente');
}

export function obtenerCategorias(): string[] {
  return [...CATEGORIAS_PERMITIDAS];
}

export function obtenerMetodosPago(): string[] {
  return [...METODOS_PAGO_PERMITIDOS];
}

export function obtenerFechaActualISO(): string {
  return new Date().toISOString().slice(0, 10);
}
