import initSqlJs from 'sql.js';
import fs from 'fs';
import path from 'path';
import { config } from '../config/env';
import { Gasto, GastoCreate, FiltrosGasto } from '../types/gasto.types';

type SqlJsStatic = Awaited<ReturnType<typeof initSqlJs>>;
type SqlDatabase = InstanceType<SqlJsStatic['Database']>;

let db: SqlDatabase | null = null;

export async function conectarBaseDatos(): Promise<void> {
  const rutaModulo = require.resolve('sql.js');
  const dirDist = path.join(path.dirname(rutaModulo), '..', 'dist');

  const SQL = await initSqlJs({
    locateFile: (filename: string) => path.join(dirDist, filename),
  });

  let buffer: Uint8Array | undefined;
  if (fs.existsSync(config.dbPath)) {
    const bufferData = fs.readFileSync(config.dbPath);
    buffer = new Uint8Array(bufferData);
  }

  db = new SQL.Database(buffer);
}

export function obtenerBaseDatos(): SqlDatabase {
  if (!db) {
    throw new Error('Base de datos no inicializada. Llama a conectarBaseDatos() primero.');
  }
  return db;
}

export function guardarBaseDatos(): void {
  if (!db) return;
  const buffer = db.export();
  const dir = path.dirname(config.dbPath);
  if (!fs.existsSync(dir)) {
    fs.mkdirSync(dir, { recursive: true });
  }
  fs.writeFileSync(config.dbPath, Buffer.from(buffer));
}

function mapearFila(objeto: Record<string, unknown>): Gasto {
  return {
    id: objeto.id as number,
    monto: objeto.monto as number,
    categoria: objeto.categoria as Gasto['categoria'],
    metodo_pago: objeto.metodo_pago as Gasto['metodo_pago'],
    descripcion: objeto.descripcion as string,
    fecha: objeto.fecha as string,
    created_at: objeto.created_at as string,
    updated_at: objeto.updated_at as string,
  };
}

function resultadosAGastos(result: initSqlJs.QueryExecResult[]): Gasto[] {
  if (!result[0] || !result[0].values || result[0].values.length === 0) return [];

  const { columns, values } = result[0];
  return values.map((row: initSqlJs.SqlValue[]) => {
    const objeto: Record<string, unknown> = {};
    columns.forEach((col: string, i: number) => {
      objeto[col] = row[i];
    });
    return mapearFila(objeto);
  });
}

export class GastoRepository {
  private get db(): SqlDatabase {
    return obtenerBaseDatos();
  }

  async crear(gasto: GastoCreate): Promise<number> {
    const stmt = this.db.prepare(
      'INSERT INTO gastos (monto, categoria, metodo_pago, descripcion, fecha) VALUES (?, ?, ?, ?, ?)'
    );
    stmt.bind([gasto.monto, gasto.categoria, gasto.metodo_pago, gasto.descripcion, gasto.fecha]);
    stmt.run();
    stmt.free();

    const idStmt = this.db.prepare('SELECT last_insert_rowid() as id');
    idStmt.bind([]);
    const row = idStmt.getAsObject({});
    idStmt.free();

    guardarBaseDatos();

    return Number(row.id) || 0;
  }

  obtenerPorId(id: number): Gasto | null {
    const result = this.db.exec('SELECT * FROM gastos WHERE id = ?', [id]);
    const gastos = resultadosAGastos(result);
    return gastos.length > 0 ? gastos[0] : null;
  }

  listar(opciones: { limite?: number; offset?: number } = {}): Gasto[] {
    const limite = opciones.limite ?? 100;
    const offset = opciones.offset ?? 0;
    const result = this.db.exec(
      'SELECT * FROM gastos ORDER BY fecha DESC, created_at DESC LIMIT ? OFFSET ?',
      [limite, offset]
    );
    return resultadosAGastos(result);
  }

  buscar(termino: string): Gasto[] {
    const pattern = '%' + termino + '%';
    const result = this.db.exec(
      'SELECT * FROM gastos WHERE descripcion LIKE ? OR categoria LIKE ? OR metodo_pago LIKE ? ORDER BY fecha DESC, created_at DESC LIMIT 100',
      [pattern, pattern, pattern]
    );
    return resultadosAGastos(result);
  }

  filtrar(opciones: FiltrosGasto & { limite?: number; offset?: number }): Gasto[] {
    const condiciones: string[] = [];
    const parametros: initSqlJs.SqlValue[] = [];

    if (opciones.categoria) {
      condiciones.push('categoria = ?');
      parametros.push(opciones.categoria);
    }
    if (opciones.metodo_pago) {
      condiciones.push('metodo_pago = ?');
      parametros.push(opciones.metodo_pago);
    }
    if (opciones.fecha_desde) {
      condiciones.push('fecha >= ?');
      parametros.push(opciones.fecha_desde);
    }
    if (opciones.fecha_hasta) {
      condiciones.push('fecha <= ?');
      parametros.push(opciones.fecha_hasta);
    }
    if (opciones.buscar) {
      const pattern = '%' + opciones.buscar + '%';
      condiciones.push('(descripcion LIKE ? OR categoria LIKE ? OR metodo_pago LIKE ?)');
      parametros.push(pattern, pattern, pattern);
    }

    const whereClause = condiciones.length > 0 ? 'WHERE ' + condiciones.join(' AND ') : '';
    const limite = opciones.limite ?? 100;
    const offset = opciones.offset ?? 0;

    const sql = `
      SELECT * FROM gastos ${whereClause}
      ORDER BY fecha DESC, created_at DESC LIMIT ? OFFSET ?
    `;

    const result = this.db.exec(sql, [...parametros, limite, offset]);
    return resultadosAGastos(result);
  }

  contar(opciones: FiltrosGasto = {}): number {
    const condiciones: string[] = [];
    const parametros: initSqlJs.SqlValue[] = [];

    if (opciones.categoria) {
      condiciones.push('categoria = ?');
      parametros.push(opciones.categoria);
    }
    if (opciones.metodo_pago) {
      condiciones.push('metodo_pago = ?');
      parametros.push(opciones.metodo_pago);
    }
    if (opciones.fecha_desde) {
      condiciones.push('fecha >= ?');
      parametros.push(opciones.fecha_desde);
    }
    if (opciones.fecha_hasta) {
      condiciones.push('fecha <= ?');
      parametros.push(opciones.fecha_hasta);
    }
    if (opciones.buscar) {
      const pattern = '%' + opciones.buscar + '%';
      condiciones.push('(descripcion LIKE ? OR categoria LIKE ? OR metodo_pago LIKE ?)');
      parametros.push(pattern, pattern, pattern);
    }

    const whereClause = condiciones.length > 0 ? 'WHERE ' + condiciones.join(' AND ') : '';
    const result = this.db.exec(`SELECT COUNT(*) as total FROM gastos ${whereClause}`, parametros);

    if (!result[0] || !result[0].values || result[0].values.length === 0) return 0;
    return result[0].values[0][0] as number;
  }

  async actualizar(id: number, datos: Partial<Omit<Gasto, 'id' | 'created_at' | 'updated_at'>>): Promise<boolean> {
    const campos: string[] = [];
    const parametros: initSqlJs.SqlValue[] = [];

    for (const [clave, valor] of Object.entries(datos)) {
      if (valor !== undefined) {
        campos.push(clave + ' = ?');
        parametros.push(valor);
      }
    }

    if (campos.length === 0) return false;

    parametros.push(id);

    const stmt = this.db.prepare(
      `UPDATE gastos SET ${campos.join(', ')}, updated_at = datetime('now') WHERE id = ?`
    );
    stmt.bind(parametros);
    stmt.run();
    stmt.free();

    const modificados = this.db.getRowsModified();
    guardarBaseDatos();

    return modificados > 0;
  }

  async eliminar(id: number): Promise<boolean> {
    const stmt = this.db.prepare('DELETE FROM gastos WHERE id = ?');
    stmt.bind([id]);
    stmt.run();
    stmt.free();

    const modificados = this.db.getRowsModified();
    guardarBaseDatos();

    return modificados > 0;
  }

  obtenerEstadisticas(fechaInicio?: string, fechaFin?: string): {
    total_mes: number;
    categoria_principal: string;
    monto_categoria_principal: number;
    gastos_por_categoria: Record<string, number>;
    gastos_por_metodo_pago: Record<string, number>;
    total_gastos: number;
  } {
    let query = 'SELECT * FROM gastos';
    const params: initSqlJs.SqlValue[] = [];

    if (fechaInicio && fechaFin) {
      query += ' WHERE fecha >= ? AND fecha <= ?';
      params.push(fechaInicio, fechaFin);
    }

    const gastos = resultadosAGastos(this.db.exec(query, params));

    const gastosPorCategoria: Record<string, number> = {};
    const gastosPorMetodoPago: Record<string, number> = {};
    let totalMes = 0;

    for (const gasto of gastos) {
      totalMes += gasto.monto;
      gastosPorCategoria[gasto.categoria] = (gastosPorCategoria[gasto.categoria] || 0) + gasto.monto;
      gastosPorMetodoPago[gasto.metodo_pago] = (gastosPorMetodoPago[gasto.metodo_pago] || 0) + gasto.monto;
    }

    let categoriaPrincipal = '';
    let montoCategoriaPrincipal = 0;
    for (const [categoria, monto] of Object.entries(gastosPorCategoria)) {
      if (monto > montoCategoriaPrincipal) {
        montoCategoriaPrincipal = monto;
        categoriaPrincipal = categoria;
      }
    }

    return {
      total_mes: totalMes,
      categoria_principal: categoriaPrincipal || 'N/A',
      monto_categoria_principal: montoCategoriaPrincipal,
      gastos_por_categoria: gastosPorCategoria,
      gastos_por_metodo_pago: gastosPorMetodoPago,
      total_gastos: gastos.length,
    };
  }
}
