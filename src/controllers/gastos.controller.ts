import { Request, Response } from 'express';
import { GastoRepository } from '../database/database';
import { servicioASR } from '../services/asr.service';
import { servicioGastoIA } from '../services/gasto-ai.service';
import { limpiarArchivo } from '../services/audio.service';
import {
  Gasto,
  GastoCreate,
  GastoDetectado,
  Estadisticas,
  ListaGastosResponse,
  RespuestaAPI,
} from '../types/gasto.types';
import {
  esCategoriaValida,
  esMetodoPagoValido,
  esMontoValido,
  esFechaValida,
  esIdValido,
  normalizarDescripcion,
} from '../utils/validation';
import { obtenerCategorias, obtenerMetodosPago, obtenerFechaActualISO } from '../database/migrations';

const repository = new GastoRepository();

export class GastosController {
  async procesarAudio(req: Request, res: Response): Promise<void> {
    const archivo = req.file;

    if (!archivo) {
      res.status(400).json({ ok: false, error: 'No se recibió el archivo de audio' });
      return;
    }

    const rutaArchivo = archivo.path;

    try {
      const transcripcion = await servicioASR.transcribir(rutaArchivo);

      if (!transcripcion || transcripcion.length < 2) {
        res.status(400).json({ ok: false, error: 'No se pudo transcribir el audio. Intenta nuevamente.' });
        return;
      }

      const gastoDetectado = await servicioGastoIA.extraerGasto(transcripcion);

      res.json({ ok: true, data: gastoDetectado } as RespuestaAPI<GastoDetectado>);
    } catch (error) {
      const mensaje = error instanceof Error ? error.message : 'Error desconocido';
      console.error('[procesarAudio]', mensaje);

      if (mensaje.includes('OPENAI_API_KEY') || mensaje.includes('API key')) {
        res.status(500).json({ ok: false, error: 'Servicio de IA no disponible. Intenta más tarde.' });
      } else if (mensaje.includes('HuggingFace') || mensaje.includes('token') || mensaje.includes('Unauthorized') || mensaje.includes('429') || mensaje.includes('quota') || mensaje.includes('rate')) {
        res.status(500).json({ ok: false, error: 'Servicio de voz no disponible. Intenta más tarde.' });
      } else if (mensaje.includes('audio') || mensaje.includes('transcripci')) {
        res.status(400).json({ ok: false, error: 'No se pudo procesar el audio. Intenta nuevamente.' });
      } else {
        res.status(500).json({ ok: false, error: 'No pudimos procesar tu gasto. Intenta nuevamente.' });
      }
    } finally {
      await limpiarArchivo(rutaArchivo);
    }
  }

  async crearGasto(req: Request, res: Response): Promise<void> {
    const { monto, categoria, metodo_pago, descripcion, fecha } = req.body;

    if (!esMontoValido(monto)) {
      res.status(400).json({ ok: false, error: 'El monto es inválido o no es un número positivo' });
      return;
    }
    if (!esCategoriaValida(categoria)) {
      res.status(400).json({ ok: false, error: 'La categoría no es válida' });
      return;
    }
    if (!esMetodoPagoValido(metodo_pago)) {
      res.status(400).json({ ok: false, error: 'El método de pago no es válido' });
      return;
    }
    if (!descripcion || typeof descripcion !== 'string' || descripcion.trim().length === 0) {
      res.status(400).json({ ok: false, error: 'La descripción es requerida' });
      return;
    }
    if (!esFechaValida(fecha)) {
      res.status(400).json({ ok: false, error: 'La fecha es inválida. Use formato YYYY-MM-DD' });
      return;
    }

    try {
      const gastoACrear: GastoCreate = {
        monto: Math.round(monto),
        categoria,
        metodo_pago,
        descripcion: normalizarDescripcion(descripcion),
        fecha,
      };

      const id = await repository.crear(gastoACrear);
      const gasto = repository.obtenerPorId(id);

      if (gasto) {
        res.status(201).json({ ok: true, data: gasto } as RespuestaAPI<Gasto>);
      } else {
        res.status(500).json({ ok: false, error: 'Error al guardar el gasto' });
      }
    } catch (error) {
      console.error('[crearGasto]', error);
      res.status(500).json({ ok: false, error: 'Error interno del servidor' });
    }
  }

  async listarGastos(req: Request, res: Response): Promise<void> {
    try {
      const pagina = Math.max(1, parseInt(req.query.pagina as string, 10) || 1);
      const limite = Math.min(100, Math.max(1, parseInt(req.query.limite as string, 10) || 50));
      const offset = (pagina - 1) * limite;

      const filtros = {
        categoria: req.query.categoria as string | undefined,
        metodo_pago: req.query.metodo_pago as string | undefined,
        fecha_desde: req.query.fecha_desde as string | undefined,
        fecha_hasta: req.query.fecha_hasta as string | undefined,
        buscar: req.query.buscar as string | undefined,
      };

      const gastos = repository.filtrar({ ...filtros, limite, offset });
      const total = repository.contar(filtros);

      const respuesta: ListaGastosResponse = {
        gastos,
        paginacion: {
          pagina,
          limite,
          total,
          total_paginas: Math.ceil(total / limite),
        },
      };

      res.json({ ok: true, data: respuesta } as RespuestaAPI<ListaGastosResponse>);
    } catch (error) {
      console.error('[listarGastos]', error);
      res.status(500).json({ ok: false, error: 'Error al obtener la lista de gastos' });
    }
  }

  async obtenerGasto(req: Request, res: Response): Promise<void> {
    const { id } = req.params;

    if (!esIdValido(id)) {
      res.status(400).json({ ok: false, error: 'El ID del gasto es inválido' });
      return;
    }

    try {
      const gasto = repository.obtenerPorId(parseInt(id, 10));

      if (!gasto) {
        res.status(404).json({ ok: false, error: 'Gasto no encontrado' });
        return;
      }

      res.json({ ok: true, data: gasto } as RespuestaAPI<Gasto>);
    } catch (error) {
      console.error('[obtenerGasto]', error);
      res.status(500).json({ ok: false, error: 'Error al obtener el gasto' });
    }
  }

  async actualizarGasto(req: Request, res: Response): Promise<void> {
    const { id } = req.params;

    if (!esIdValido(id)) {
      res.status(400).json({ ok: false, error: 'El ID del gasto es inválido' });
      return;
    }

    const { monto, categoria, metodo_pago, descripcion, fecha } = req.body;
    const actualizacion: Record<string, unknown> = {};

    if (monto !== undefined) {
      if (!esMontoValido(monto)) {
        res.status(400).json({ ok: false, error: 'El monto es inválido' });
        return;
      }
      actualizacion.monto = Math.round(monto);
    }
    if (categoria !== undefined) {
      if (!esCategoriaValida(categoria)) {
        res.status(400).json({ ok: false, error: 'La categoría no es válida' });
        return;
      }
      actualizacion.categoria = categoria;
    }
    if (metodo_pago !== undefined) {
      if (!esMetodoPagoValido(metodo_pago)) {
        res.status(400).json({ ok: false, error: 'El método de pago no es válido' });
        return;
      }
      actualizacion.metodo_pago = metodo_pago;
    }
    if (descripcion !== undefined) {
      if (!descripcion || typeof descripcion !== 'string' || descripcion.trim().length === 0) {
        res.status(400).json({ ok: false, error: 'La descripción no puede estar vacía' });
        return;
      }
      actualizacion.descripcion = normalizarDescripcion(descripcion);
    }
    if (fecha !== undefined) {
      if (!esFechaValida(fecha)) {
        res.status(400).json({ ok: false, error: 'La fecha es inválida. Use formato YYYY-MM-DD' });
        return;
      }
      actualizacion.fecha = fecha;
    }

    if (Object.keys(actualizacion).length === 0) {
      res.status(400).json({ ok: false, error: 'No se proporcionaron campos para actualizar' });
      return;
    }

    try {
      const existe = repository.obtenerPorId(parseInt(id, 10));
      if (!existe) {
        res.status(404).json({ ok: false, error: 'Gasto no encontrado' });
        return;
      }

      const actualizado = await repository.actualizar(parseInt(id, 10), actualizacion as Partial<Gasto>);

      if (!actualizado) {
        res.status(500).json({ ok: false, error: 'Error al actualizar el gasto' });
        return;
      }

      const gastoActualizado = repository.obtenerPorId(parseInt(id, 10));
      res.json({ ok: true, data: gastoActualizado } as RespuestaAPI<Gasto>);
    } catch (error) {
      console.error('[actualizarGasto]', error);
      res.status(500).json({ ok: false, error: 'Error interno del servidor' });
    }
  }

  async eliminarGasto(req: Request, res: Response): Promise<void> {
    const { id } = req.params;

    if (!esIdValido(id)) {
      res.status(400).json({ ok: false, error: 'El ID del gasto es inválido' });
      return;
    }

    try {
      const existe = repository.obtenerPorId(parseInt(id, 10));
      if (!existe) {
        res.status(404).json({ ok: false, error: 'Gasto no encontrado' });
        return;
      }

      const eliminado = await repository.eliminar(parseInt(id, 10));

      if (!eliminado) {
        res.status(500).json({ ok: false, error: 'Error al eliminar el gasto' });
        return;
      }

      res.json({ ok: true, data: { id: parseInt(id, 10) } } as RespuestaAPI<{ id: number }>);
    } catch (error) {
      console.error('[eliminarGasto]', error);
      res.status(500).json({ ok: false, error: 'Error interno del servidor' });
    }
  }

  async obtenerEstadisticas(req: Request, res: Response): Promise<void> {
    try {
      const fechaFin = req.query.fecha_hasta as string | undefined;
      const fechaInicio = req.query.fecha_desde as string | undefined;

      let inicio = fechaInicio;
      let fin = fechaFin;

      if (!inicio || !fin) {
        const ahora = new Date();
        const anio = ahora.getFullYear();
        const mes = ahora.getMonth();
        inicio = new Date(anio, mes, 1).toISOString().slice(0, 10);
        fin = new Date(anio, mes + 1, 0).toISOString().slice(0, 10);
      }

      const stats = repository.obtenerEstadisticas(inicio, fin);
      const estadisticas: Estadisticas = {
        total_mes: stats.total_mes,
        categoria_principal: stats.categoria_principal,
        monto_categoria_principal: stats.monto_categoria_principal,
        gastos_por_categoria: stats.gastos_por_categoria,
        gastos_por_metodo_pago: stats.gastos_por_metodo_pago,
        total_gastos: stats.total_gastos,
      };

      res.json({ ok: true, data: estadisticas } as RespuestaAPI<Estadisticas>);
    } catch (error) {
      console.error('[obtenerEstadisticas]', error);
      res.status(500).json({ ok: false, error: 'Error al obtener estadísticas' });
    }
  }

  async obtenerCategorias(_req: Request, res: Response): Promise<void> {
    res.json({ ok: true, data: obtenerCategorias() } as RespuestaAPI<string[]>);
  }

  async obtenerMetodosPago(_req: Request, res: Response): Promise<void> {
    res.json({ ok: true, data: obtenerMetodosPago() } as RespuestaAPI<string[]>);
  }
}

export const gastosController = new GastosController();
