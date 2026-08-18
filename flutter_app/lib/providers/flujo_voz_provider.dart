import 'package:flutter/foundation.dart';

import '../models/gasto_detectado.dart';
import '../services/extractor_gasto.dart';
import '../services/formateo.dart';
import '../services/voz_service.dart';

enum PasoFlujo { descripcion, monto, metodoPago, subMetodoPago, completado }

class FlujoVozProvider extends ChangeNotifier {
  PasoFlujo _pasoActual = PasoFlujo.descripcion;
  bool _grabando = false;
  bool _inicializando = false;
  bool _procesando = false;
  String? _error;
  int _segundos = 0;

  String _respuestaDescripcion = '';
  String _categoriaDetectada = '';
  int _respuestaMonto = 0;
  String _respuestaMetodoPago = '';
  String _respuestaSubMetodoPago = '';
  String _transcripcionParcial = '';
  String _textoEscuchando = '';

  PasoFlujo get pasoActual => _pasoActual;
  bool get grabando => _grabando;
  bool get inicializando => _inicializando;
  bool get procesando => _procesando;
  String? get error => _error;
  int get segundos => _segundos;
  String get transcripcionParcial => _transcripcionParcial;

  String get respuestaDescripcion => _respuestaDescripcion;
  String get categoriaDetectada => _categoriaDetectada;
  int get respuestaMonto => _respuestaMonto;
  String get respuestaMetodoPago => _respuestaMetodoPago;
  String get respuestaSubMetodoPago => _respuestaSubMetodoPago;
  String get textoEscuchando => _textoEscuchando;

  String get preguntaActual {
    switch (_pasoActual) {
      case PasoFlujo.descripcion:
        return '¿Qué compraste o en qué gastaste?';
      case PasoFlujo.monto:
        return '¿Cuánto pagaste?';
      case PasoFlujo.metodoPago:
        return '¿Con qué pagaste?';
      case PasoFlujo.subMetodoPago:
        return '¿Cuál billetera digital?';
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
        return 'Ej: "efectivo", "tarjeta", "billetera digital"';
      case PasoFlujo.subMetodoPago:
        return 'Selecciona una opción abajo';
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
      case PasoFlujo.subMetodoPago:
        return 3;
      case PasoFlujo.completado:
        return 3;
    }
  }

  bool get necesitaSubMetodoPago =>
      _respuestaMetodoPago == 'Billetera digital' &&
      _respuestaSubMetodoPago.isEmpty;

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
      subMetodoPago: _respuestaSubMetodoPago,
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
      _inicializando = true;
      notifyListeners();

      final ok = await VozService.inicializar();
      if (!ok) {
        _inicializando = false;
        _error = VozService.error ?? 'Reconocimiento de voz no disponible.';
        notifyListeners();
        return;
      }
    }

    try {
      VozService.onTextoParcial = (texto) {
        _textoEscuchando = texto;
        notifyListeners();
      };
      await VozService.iniciar();
      if (VozService.error != null) {
        _inicializando = false;
        _error = VozService.error;
        notifyListeners();
        return;
      }
      _inicializando = false;
      _grabando = true;
      _segundos = 0;
      notifyListeners();
    } catch (e) {
      _inicializando = false;
      _error = 'No se pudo iniciar el micrófono.';
      notifyListeners();
    }
  }

  Future<void> detenerGrabacion() async {
    if (!_grabando) return;
    _grabando = false;
    _procesando = true;
    VozService.onTextoParcial = null;
    _textoEscuchando = '';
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

  void seleccionarSubMetodoPago(String subMetodo) {
    _respuestaSubMetodoPago = subMetodo;
    _pasoActual = PasoFlujo.completado;
    notifyListeners();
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
        if (_respuestaMetodoPago == 'Billetera digital') {
          _respuestaSubMetodoPago = ExtractorGasto.extraerSubMetodoPago(texto);
          if (_respuestaSubMetodoPago.isNotEmpty) {
            _pasoActual = PasoFlujo.completado;
          } else {
            _pasoActual = PasoFlujo.subMetodoPago;
          }
        } else {
          _pasoActual = PasoFlujo.completado;
        }
        break;
      case PasoFlujo.subMetodoPago:
        _respuestaSubMetodoPago = texto.trim();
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
    _inicializando = false;
    _procesando = false;
    _error = null;
    _segundos = 0;
    _respuestaDescripcion = '';
    _categoriaDetectada = '';
    _respuestaMonto = 0;
    _respuestaMetodoPago = '';
    _respuestaSubMetodoPago = '';
    _transcripcionParcial = '';
    _textoEscuchando = '';
    VozService.onTextoParcial = null;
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
