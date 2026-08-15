import 'package:flutter/foundation.dart';

import '../models/gasto_detectado.dart';
import '../services/extractor_gasto.dart';
import '../services/formateo.dart';
import '../services/voz_service.dart';

enum PasoFlujo { descripcion, monto, metodoPago, completado }

class FlujoVozProvider extends ChangeNotifier {
  PasoFlujo _pasoActual = PasoFlujo.descripcion;
  bool _grabando = false;
  bool _procesando = false;
  String? _error;
  int _segundos = 0;

  String _respuestaDescripcion = '';
  String _categoriaDetectada = '';
  int _respuestaMonto = 0;
  String _respuestaMetodoPago = '';
  String _transcripcionParcial = '';

  PasoFlujo get pasoActual => _pasoActual;
  bool get grabando => _grabando;
  bool get procesando => _procesando;
  String? get error => _error;
  int get segundos => _segundos;
  String get transcripcionParcial => _transcripcionParcial;

  String get respuestaDescripcion => _respuestaDescripcion;
  String get categoriaDetectada => _categoriaDetectada;
  int get respuestaMonto => _respuestaMonto;
  String get respuestaMetodoPago => _respuestaMetodoPago;

  String get preguntaActual {
    switch (_pasoActual) {
      case PasoFlujo.descripcion:
        return '¿Qué compraste o en qué gastaste?';
      case PasoFlujo.monto:
        return '¿Cuánto pagaste?';
      case PasoFlujo.metodoPago:
        return '¿Con qué pagaste?';
      case PasoFlujo.completado:
        return '';
    }
  }

  String get hintPaso {
    switch (_pasoActual) {
      case PasoFlujo.descripcion:
        return 'Ej: "mercado", "taxi", "farmacia"';
      case PasoFlujo.monto:
        return 'Ej: "50 mil pesos", "20000"';
      case PasoFlujo.metodoPago:
        return 'Ej: "nequi", "efectivo", "tarjeta"';
      case PasoFlujo.completado:
        return '';
    }
  }

  int get totalPasos => 3;
  int get pasoNumero {
    switch (_pasoActual) {
      case PasoFlujo.descripcion:
        return 1;
      case PasoFlujo.monto:
        return 2;
      case PasoFlujo.metodoPago:
        return 3;
      case PasoFlujo.completado:
        return 3;
    }
  }

  GastoDetectado? construirGasto() {
    if (_respuestaMonto <= 0) return null;

    final fechaHoy = Formateo.fechaHoy();
    final descripcion = _respuestaDescripcion.isNotEmpty
        ? _respuestaDescripcion
        : 'Gasto';

    return GastoDetectado(
      monto: _respuestaMonto,
      categoria: _categoriaDetectada.isNotEmpty ? _categoriaDetectada : 'Otros',
      metodoPago: _respuestaMetodoPago.isNotEmpty
          ? _respuestaMetodoPago
          : 'Desconocido',
      descripcion: descripcion,
      fecha: fechaHoy,
      transcripcion: _transcripcionParcial,
    );
  }

  Future<void> iniciarGrabacion() async {
    if (_grabando || _procesando) return;
    _error = null;
    _transcripcionParcial = '';

    if (!VozService.disponible) {
      final ok = await VozService.inicializar();
      if (!ok) {
        _error = VozService.error ?? 'Reconocimiento de voz no disponible.';
        notifyListeners();
        return;
      }
    }

    try {
      await VozService.iniciar();
      if (VozService.error != null) {
        _error = VozService.error;
        notifyListeners();
        return;
      }
      _grabando = true;
      _segundos = 0;
      notifyListeners();
    } catch (e) {
      _error = 'No se pudo iniciar el micrófono.';
      notifyListeners();
    }
  }

  Future<void> detenerGrabacion() async {
    if (!_grabando) return;
    _grabando = false;
    _procesando = true;
    notifyListeners();

    try {
      final texto = await VozService.detener();
      if (VozService.error != null) {
        _error = VozService.error;
        _procesando = false;
        notifyListeners();
        return;
      }
      if (texto == null || texto.trim().isEmpty) {
        _error = 'No te escuchamos. Intenta de nuevo.';
        _procesando = false;
        notifyListeners();
        return;
      }

      _procesarRespuesta(texto);
    } catch (e) {
      _error = 'Error al procesar tu voz.';
      _procesando = false;
      notifyListeners();
    }
  }

  Future<void> procesarTextoManual(String texto) async {
    if (_procesando) return;
    _error = null;
    _procesando = true;
    notifyListeners();

    if (texto.trim().isEmpty) {
      _error = 'Escribe tu respuesta.';
      _procesando = false;
      notifyListeners();
      return;
    }

    _procesarRespuesta(texto);
  }

  void _procesarRespuesta(String texto) {
    _transcripcionParcial += ' $texto';

    switch (_pasoActual) {
      case PasoFlujo.descripcion:
        _respuestaDescripcion = ExtractorGasto.extraerDescripcion(texto);
        _categoriaDetectada = ExtractorGasto.extraerCategoria(texto);
        _pasoActual = PasoFlujo.monto;
        break;
      case PasoFlujo.monto:
        _respuestaMonto = ExtractorGasto.extraerMonto(texto);
        if (_respuestaMonto <= 0) {
          _error = 'No detectamos un monto. Intenta con un número.';
          _procesando = false;
          notifyListeners();
          return;
        }
        _pasoActual = PasoFlujo.metodoPago;
        break;
      case PasoFlujo.metodoPago:
        _respuestaMetodoPago = ExtractorGasto.extraerMetodoPago(texto);
        _pasoActual = PasoFlujo.completado;
        break;
      case PasoFlujo.completado:
        break;
    }

    _procesando = false;
    notifyListeners();
  }

  void reiniciar() {
    _pasoActual = PasoFlujo.descripcion;
    _grabando = false;
    _procesando = false;
    _error = null;
    _segundos = 0;
    _respuestaDescripcion = '';
    _categoriaDetectada = '';
    _respuestaMonto = 0;
    _respuestaMetodoPago = '';
    _transcripcionParcial = '';
    notifyListeners();
  }

  void limpiarError() {
    _error = null;
    notifyListeners();
  }

  void incrementarSegundos() {
    _segundos++;
    notifyListeners();
  }
}
