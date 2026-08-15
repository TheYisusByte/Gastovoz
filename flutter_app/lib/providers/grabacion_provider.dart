import 'dart:async';

import 'package:flutter/foundation.dart';

import '../services/extractor_gasto.dart';
import '../services/voz_service.dart';
import 'gastos_provider.dart';

class GrabacionProvider extends ChangeNotifier {
  final GastosProvider _gastosProvider;
  bool _grabando = false;
  bool _procesando = false;
  int _segundos = 0;
  Timer? _temporizador;
  String? _error;
  String _textoParcial = '';

  GrabacionProvider(this._gastosProvider);

  bool get grabando => _grabando;
  bool get procesando => _procesando;
  int get segundos => _segundos;
  String? get error => _error;
  String get textoParcial => _textoParcial;

  String get tiempoFormateado {
    final minutos = (_segundos ~/ 60).toString().padLeft(2, '0');
    final seg = (_segundos % 60).toString().padLeft(2, '0');
    return '$minutos:$seg';
  }

  Future<bool> iniciar() async {
    if (_grabando || _procesando) return false;
    _error = null;
    _textoParcial = '';

    if (!VozService.disponible) {
      final ok = await VozService.inicializar();
      if (!ok) {
        _error = VozService.error ?? 'Reconocimiento de voz no disponible.';
        notifyListeners();
        return false;
      }
    }

    try {
      await VozService.iniciar();
      if (VozService.error != null) {
        _error = VozService.error;
        notifyListeners();
        return false;
      }
      _grabando = true;
      _segundos = 0;
      _temporizador = Timer.periodic(const Duration(seconds: 1), (timer) {
        _segundos++;
        if (_segundos >= VozService.maxSegundos) {
          detener();
        } else {
          notifyListeners();
        }
      });
      notifyListeners();
      return true;
    } catch (e) {
      _error = 'No se pudo iniciar el reconocimiento de voz.';
      debugPrint('[iniciar] $e');
      notifyListeners();
      return false;
    }
  }

  Future<void> detener() async {
    if (!_grabando) return;
    _temporizador?.cancel();
    _temporizador = null;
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
        _error = 'No te escuchamos. Intenta nuevamente.';
        _procesando = false;
        notifyListeners();
        return;
      }

      final detectado = ExtractorGasto.extraer(texto);
      _gastosProvider.gastoDetectado = detectado;
    } catch (e) {
      _error = 'No pudimos procesar tu voz. Intenta nuevamente.';
      debugPrint('[detener] $e');
    } finally {
      _procesando = false;
      notifyListeners();
    }
  }

  Future<void> cancelar() async {
    _temporizador?.cancel();
    _temporizador = null;
    if (_grabando) {
      await VozService.cancelar();
    }
    _grabando = false;
    _segundos = 0;
    _textoParcial = '';
    notifyListeners();
  }

  void limpiarError() {
    _error = null;
    notifyListeners();
  }

  Future<bool> procesarTexto(String texto) async {
    if (_procesando) return false;
    _error = null;
    _procesando = true;
    notifyListeners();

    if (texto.trim().isEmpty) {
      _error = 'Escribe el gasto que quieres registrar.';
      _procesando = false;
      notifyListeners();
      return false;
    }

    final detectado = ExtractorGasto.extraer(texto);
    _gastosProvider.gastoDetectado = detectado;
    _procesando = false;
    notifyListeners();
    return true;
  }
}
