import 'package:flutter/foundation.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;

class VozService {
  VozService._();

  static final stt.SpeechToText _voz = stt.SpeechToText();
  static bool _inicializado = false;
  static String _textoReconocido = '';
  static String? _error;

  static Future<bool> inicializar() async {
    debugPrint('[VozService] Iniciando...');

    try {
      _error = null;

      final permiso = await Permission.microphone.status;
      debugPrint('[VozService] Permiso micrófono: $permiso');

      if (!permiso.isGranted) {
        debugPrint('[VozService] Solicitando permiso...');
        final resultado = await Permission.microphone.request();
        debugPrint('[VozService] Resultado permiso: $resultado');

        if (!resultado.isGranted) {
          if (resultado.isPermanentlyDenied) {
            _error = 'Permiso de micrófono bloqueado. Ve a Configuración > Apps > GastoVoz > Permisos y actívalo.';
          } else {
            _error = 'Permiso de micrófono denegado.';
          }
          return false;
        }
      }

      _inicializado = await _voz.initialize(
        onError: (error) {
          debugPrint('[VozService] ERROR: ${error.errorMsg}');
          _error = _traducirError(error.errorMsg);
        },
        onStatus: (status) {
          debugPrint('[VozService] STATUS: $status');
        },
      );

      debugPrint('[VozService] inicializado: $_inicializado');

      if (!_inicializado) {
        _error = 'No se pudo inicializar el motor de reconocimiento de voz.';
      }

      return _inicializado;
    } catch (e) {
      debugPrint('[VozService] EXCEPCIÓN: $e');
      _error = 'Error: $e';
      _inicializado = false;
      return false;
    }
  }

  static bool get disponible => _inicializado;
  static String? get error => _error;

  static Future<void> iniciar() async {
    _textoReconocido = '';
    _error = null;

    if (!disponible) {
      final ok = await inicializar();
      if (!ok) return;
    }

    debugPrint('[VozService] Iniciando escucha...');

    await _voz.listen(
      onResult: (resultado) {
        debugPrint('[VozService] TEXTO: "${resultado.recognizedWords}"');
        if (resultado.recognizedWords.isNotEmpty) {
          _textoReconocido = resultado.recognizedWords;
        }
      },
      listenOptions: stt.SpeechListenOptions(
        listenMode: stt.ListenMode.dictation,
        partialResults: true,
        cancelOnError: false,
        listenFor: const Duration(seconds: 60),
        pauseFor: const Duration(seconds: 10),
      ),
    );

    debugPrint('[VozService] Escucha activada');
  }

  static Future<String?> detener() async {
    await _voz.stop();
    final texto = _textoReconocido.trim();
    _textoReconocido = '';
    return texto.isEmpty ? null : texto;
  }

  static Future<void> cancelar() async {
    if (_voz.isListening) {
      await _voz.stop();
    }
    _textoReconocido = '';
    _error = null;
  }

  static int get maxSegundos => 60;

  static String _traducirError(String? codigo) {
    switch (codigo) {
      case 'no_match':
        return 'No te escuchamos. Intenta de nuevo.';
      case 'not-allowed':
        return 'Permiso de micrófono no concedido.';
      case 'network':
        return 'Sin conexión a internet.';
      case 'client-side-error':
        return 'Error del motor de voz.';
      case 'server-side-error':
        return 'Error del servidor.';
      case 'audio-capture':
        return 'No se pudo capturar audio.';
      case 'service-error':
        return 'Servicio de voz no disponible.';
      default:
        return 'Error: $codigo';
    }
  }
}
