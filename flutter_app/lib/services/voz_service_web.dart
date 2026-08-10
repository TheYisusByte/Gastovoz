import 'dart:async';
import 'dart:js_interop';
import 'dart:js_interop_unsafe';

import 'package:web/web.dart' as web;

extension type _SpeechRecognition._(JSObject _) implements JSObject {
  external void start();
  external void stop();
  external void abort();
  external set lang(String value);
  external set interimResults(bool value);
  external set continuous(bool value);
  external set onresult(JSFunction value);
  external set onerror(JSFunction value);
  external set onend(JSFunction value);
}

class VozService {
  VozService._();

  static _SpeechRecognition? _reconocedor;
  static bool _disponible = false;
  static String _textoFinal = '';
  static String _textoParcial = '';
  static String? _error;
  static Completer<String?>? _completador;

  static _SpeechRecognition? _crearReconocedor() {
    const nombres = ['SpeechRecognition', 'webkitSpeechRecognition'];
    for (final nombre in nombres) {
      final propiedad = nombre.toJS;
      if (!web.window.hasProperty(propiedad).toDart) continue;
      final constructor = web.window.getProperty(propiedad) as JSFunction;
      return _SpeechRecognition._(constructor.callAsConstructor());
    }
    return null;
  }

  static Future<bool> inicializar() async {
    _reconocedor = _crearReconocedor();

    if (_reconocedor == null) {
      _disponible = false;
      return false;
    }

    _disponible = true;
    return true;
  }

  static bool get disponible => _disponible;
  static String? get error => _error;
  static String get textoParcial => _textoParcial;

  static Future<void> iniciar() async {
    final reconocedor = _reconocedor;
    if (reconocedor == null) return;

    _textoFinal = '';
    _textoParcial = '';
    _error = null;
    _completador = null;

    reconocedor.lang = 'es-ES';
    reconocedor.interimResults = true;
    reconocedor.continuous = true;

    reconocedor.onresult = ((web.Event evento) {
      final speechEvent = evento as web.SpeechRecognitionEvent;
      final resultados = speechEvent.results;
      if (resultados.length == 0) return;

      final ultimo = resultados.item(resultados.length - 1);
      if (ultimo.length == 0) return;

      final transcript = ultimo.item(0).transcript;
      if (ultimo.isFinal) {
        _textoFinal += transcript;
        _textoParcial = '';
      } else {
        _textoParcial = transcript;
      }
    }).toJS;

    reconocedor.onerror = ((web.Event evento) {
      _error = 'El navegador no pudo acceder al micrófono. '
          'Verifica que el permiso esté habilitado.';
      _completar(null);
    }).toJS;

    reconocedor.onend = ((web.Event _) {
      _completar(_textoFinal.trim());
    }).toJS;

    try {
      reconocedor.start();
    } catch (_) {
      _error = 'No se pudo iniciar el reconocimiento de voz.';
      _completar(null);
    }
  }

  static void _completar(String? texto) {
    if (_completador != null && !_completador!.isCompleted) {
      _completador!.complete(texto);
    }
  }

  static Future<String?> detener() async {
    final reconocedor = _reconocedor;
    if (reconocedor == null) return null;

    _completador = Completer<String?>();
    reconocedor.stop();

    final texto = await _completador!.future.timeout(
      const Duration(seconds: 5),
      onTimeout: () => _textoFinal.trim().isEmpty
          ? _textoParcial.trim()
          : _textoFinal.trim(),
    );

    _textoFinal = '';
    _textoParcial = '';
    _completador = null;

    final limpio = texto?.trim();
    return limpio == null || limpio.isEmpty ? null : limpio;
  }

  static Future<void> cancelar() async {
    _reconocedor?.abort();
    _textoFinal = '';
    _textoParcial = '';
    _error = null;
    _completador = null;
  }

  static int get maxSegundos => 60;
}
