import 'dart:async';
import 'dart:convert';

// ignore_for_file: unused_field
import 'package:flutter/foundation.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:vosk_flutter_service/vosk_flutter_service.dart';

class VozService {
  VozService._();

  static final VoskFlutterPlugin _vosk = VoskFlutterPlugin.instance();
  static ModelLoader? _modelLoader;
  static SpeechService? _speechService;
  static Recognizer? _recognizer;
  static bool _inicializado = false;
  static String _textoReconocido = '';
  static String? _error;
  static StreamSubscription<String>? _subPartial;
  static StreamSubscription<String>? _subResult;

  static Function(String)? onTextoParcial;

  static final Map<String, String> _diccionarioCorrecciones = {
    // --- Nequi ---
    'ne ki': 'nequi', 'ne que': 'nequi', 'neque': 'nequi',
    'neqi': 'nequi', 'ne ky': 'nequi', 'ne kui': 'nequi',
    'nekui': 'nequi',
    // --- Daviplata ---
    'da bi plata': 'daviplata', 'davi plasta': 'daviplata',
    'davi plata': 'daviplata', 'daviplasta': 'daviplata',
    'da vi platan': 'daviplata',
    // --- Bancolombia ---
    'banco lombia': 'bancolombia', 'bango lombia': 'bancolombia',
    'bancoombia': 'bancolombia',
    // --- RappiPay ---
    'rapy pay': 'rappipay', 'rapipay': 'rappipay',
    'rapi pai': 'rappipay', 'rapi pay': 'rappipay',
    // --- Mercado Pago ---
    'mercao pago': 'mercado pago', 'mercadopago': 'mercado pago',
    'merca o pago': 'mercado pago',
    // --- PayPal ---
    'paypol': 'paypal', 'pai pol': 'paypal',
    'pai pal': 'paypal', 'pay pal': 'paypal',
    // --- Nu ---
    'new': 'nu', 'nuu': 'nu',
    // --- Dale ---
    'dale': 'dale',
    // --- Pizza ---
    'pisa': 'pizza', 'piza': 'pizza',
    // --- Números corregidos ---
    'siento': 'ciento', 'sien to': 'ciento',
    'sinko': 'cinco', 'cinko': 'cinco',
    'seisenta': 'sesenta', 'se senta': 'sesenta',
    'quarenta': 'cuarenta', 'cuarrenta': 'cuarenta',
    'nobenta': 'noventa', 'noBenta': 'noventa',
    'milles': 'mil', 'milis': 'mil',
    'dolares': 'dólares', 'dolar': 'dólar',
  };

  static String _corregirTexto(String texto) {
    var corregido = texto.toLowerCase();

    final entradas = _diccionarioCorrecciones.entries.toList()
      ..sort((a, b) => b.key.length.compareTo(a.key.length));

    for (final entrada in entradas) {
      corregido = corregido.replaceAll(entrada.key, entrada.value);
    }

    return corregido;
  }

  static Future<bool> inicializar() async {
    debugPrint('[VozService] Iniciando Vosk...');

    try {
      _error = null;

      final permiso = await Permission.microphone.status;
      debugPrint('[VozService] Permiso micrófono: $permiso');

      if (!permiso.isGranted) {
        final resultado = await Permission.microphone.request();
        debugPrint('[VozService] Resultado permiso: $resultado');

        if (!resultado.isGranted) {
          if (resultado.isPermanentlyDenied) {
            _error = 'Permiso de micrófono bloqueado. Ve a Configuración > Apps > GastoVoz > Permisos.';
          } else {
            _error = 'Permiso de micrófono denegado.';
          }
          return false;
        }
      }

      _modelLoader = ModelLoader();

      final modelPath = await _modelLoader!.loadFromAssets(
        'assets/models/vosk-model-small-es-0.42.zip',
      );
      debugPrint('[VozService] Modelo cargado: $modelPath');

      final model = await _vosk.createModel(modelPath);
      debugPrint('[VozService] Model creado');

      _recognizer = await _vosk.createRecognizer(
        model: model,
        sampleRate: 16000,
      );
      debugPrint('[VozService] Recognizer creado');

      _speechService = await _vosk.initSpeechService(_recognizer!);
      debugPrint('[VozService] SpeechService inicializado');

      _subPartial = _speechService!.onPartial().listen((partial) {
        debugPrint('[VozService] PARCIAL: $partial');
        try {
          final decoded = jsonDecode(partial);
          var texto = decoded['partial'] as String? ?? '';
          if (texto.isNotEmpty) {
            texto = _corregirTexto(texto);
            _textoReconocido = texto;
            onTextoParcial?.call(texto);
          }
        } catch (_) {
          if (partial.isNotEmpty) {
            final texto = _corregirTexto(partial);
            _textoReconocido = texto;
            onTextoParcial?.call(texto);
          }
        }
      });

      _subResult = _speechService!.onResult().listen((result) {
        debugPrint('[VozService] RESULTADO: $result');
        try {
          final decoded = jsonDecode(result);
          var texto = decoded['text'] as String? ?? '';
          if (texto.isNotEmpty) {
            texto = _corregirTexto(texto);
            _textoReconocido = texto;
          }
        } catch (_) {
          if (result.isNotEmpty) {
            _textoReconocido = _corregirTexto(result);
          }
        }
      });

      _inicializado = true;
      debugPrint('[VozService] Vosk inicializado correctamente');
      return true;
    } catch (e) {
      debugPrint('[VozService] EXCEPCIÓN: $e');
      _error = 'Error al inicializar Vosk: $e';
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

    debugPrint('[VozService] Iniciando escucha Vosk...');
    await _speechService?.start();
    debugPrint('[VozService] Escucha activada');
  }

  static Future<String?> detener() async {
    await _speechService?.stop();
    final texto = _textoReconocido.trim();
    _textoReconocido = '';
    return texto.isEmpty ? null : texto;
  }

  static Future<void> cancelar() async {
    await _speechService?.cancel();
    _textoReconocido = '';
    _error = null;
  }

  static int get maxSegundos => 60;
}
