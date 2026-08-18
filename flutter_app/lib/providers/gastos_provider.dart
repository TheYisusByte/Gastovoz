import 'package:flutter/foundation.dart';

import '../config/constantes.dart';
import '../models/estadisticas.dart';
import '../models/gasto.dart';
import '../models/gasto_detectado.dart';
import '../services/almacenamiento_local.dart';

class GastosProvider extends ChangeNotifier {
  List<String> categorias = Constantes.categoriasPermitidas;
  List<String> metodosPago = Constantes.metodosPagoPermitidos;
  List<Gasto> gastos = [];
  Estadisticas? estadisticas;
  GastoDetectado? gastoDetectado;
  Gasto? gastoEditando;

  bool cargandoDatosIniciales = false;
  String? error;

  String buscar = '';
  String categoriaSeleccionada = '';
  String metodoPagoSeleccionado = '';

  Future<void> cargarDatosIniciales() async {
    cargandoDatosIniciales = true;
    error = null;
    notifyListeners();

    try {
      gastos = await AlmacenamientoLocal.cargarGastos();
      _calcularEstadisticas();
    } catch (e) {
      error = 'No pudimos cargar tus gastos.';
      debugPrint('[cargarDatosIniciales] $e');
    } finally {
      cargandoDatosIniciales = false;
      notifyListeners();
    }
  }

  Future<bool> guardarDetectado(GastoDetectado gasto) async {
    try {
      final nuevo = Gasto(
        id: await AlmacenamientoLocal.proximoId(),
        monto: gasto.monto,
        categoria: gasto.categoria,
        metodoPago: gasto.metodoPago,
        subMetodoPago: gasto.subMetodoPago,
        descripcion: gasto.descripcion,
        fecha: gasto.fecha,
        createdAt: DateTime.now().toIso8601String(),
        updatedAt: DateTime.now().toIso8601String(),
      );

      gastos = await AlmacenamientoLocal.guardarGasto(nuevo);
      gastoDetectado = null;
      _calcularEstadisticas();
      notifyListeners();
      return true;
    } catch (e) {
      error = 'No se pudo guardar el gasto.';
      debugPrint('[guardarDetectado] $e');
      notifyListeners();
      return false;
    }
  }

  Future<bool> guardarEdicion(Map<String, dynamic> datos) async {
    try {
      if (gastoEditando != null) {
        gastos = await AlmacenamientoLocal.actualizarGasto(
          gastoEditando!.id,
          datos,
        );
      } else if (gastoDetectado != null) {
        final nuevo = Gasto(
          id: await AlmacenamientoLocal.proximoId(),
          monto: datos['monto'] as int,
          categoria: datos['categoria'] as String,
          metodoPago: datos['metodo_pago'] as String,
          subMetodoPago: datos['sub_metodo_pago'] as String? ?? '',
          descripcion: datos['descripcion'] as String,
          fecha: datos['fecha'] as String,
          createdAt: DateTime.now().toIso8601String(),
          updatedAt: DateTime.now().toIso8601String(),
        );
        gastos = await AlmacenamientoLocal.guardarGasto(nuevo);
      } else {
        return false;
      }

      gastoEditando = null;
      gastoDetectado = null;
      _calcularEstadisticas();
      notifyListeners();
      return true;
    } catch (e) {
      error = 'Error al guardar el gasto.';
      debugPrint('[guardarEdicion] $e');
      notifyListeners();
      return false;
    }
  }

  Future<bool> eliminarGasto(int id) async {
    try {
      gastos = await AlmacenamientoLocal.eliminarGasto(id);
      _calcularEstadisticas();
      notifyListeners();
      return true;
    } catch (e) {
      error = 'Error al eliminar.';
      debugPrint('[eliminarGasto] $e');
      notifyListeners();
      return false;
    }
  }

  void aplicarFiltros({
    String? categoria,
    String? metodoPago,
    String? busqueda,
  }) {
    categoriaSeleccionada = categoria ?? categoriaSeleccionada;
    metodoPagoSeleccionado = metodoPago ?? metodoPagoSeleccionado;
    buscar = busqueda ?? buscar;
    notifyListeners();
  }

  List<Gasto> get gastosFiltrados {
    var resultado = gastos;

    if (categoriaSeleccionada.isNotEmpty) {
      resultado = resultado
          .where((gasto) => gasto.categoria == categoriaSeleccionada)
          .toList();
    }
    if (metodoPagoSeleccionado.isNotEmpty) {
      resultado = resultado
          .where((gasto) => gasto.metodoPago == metodoPagoSeleccionado)
          .toList();
    }
    if (buscar.isNotEmpty) {
      final termino = buscar.toLowerCase();
      resultado = resultado
          .where((gasto) =>
              gasto.descripcion.toLowerCase().contains(termino) ||
              gasto.categoria.toLowerCase().contains(termino))
          .toList();
    }

    return resultado;
  }

  void cargarGastoParaEditar(int id) {
    for (final gasto in gastos) {
      if (gasto.id == id) {
        gastoEditando = gasto;
        gastoDetectado = null;
        notifyListeners();
        return;
      }
    }
  }

  void _calcularEstadisticas() {
    estadisticas = AlmacenamientoLocal.calcularEstadisticas(gastos);
  }

  void limpiarGastoDetectado() {
    gastoDetectado = null;
    gastoEditando = null;
    notifyListeners();
  }
}
