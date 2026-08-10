import 'package:speech_to_text/speech_to_text.dart' as stt;

class VozService {
  VozService._();

  static final stt.SpeechToText _voz = stt.SpeechToText();
  static bool _inicializado = false;
  static String _textoReconocido = '';
  static String? _error;

  static Future<bool> inicializar() async {
    if (_inicializado) return true;
    _inicializado = await _voz.initialize();
    return _inicializado;
  }

  static bool get disponible => _voz.isAvailable;
  static String? get error => _error;

  static Future<void> iniciar() async {
    _textoReconocido = '';
    _error = null;
    await _voz.listen(
      onResult: (resultado) {
        if (resultado.recognizedWords.isNotEmpty) {
          _textoReconocido = resultado.recognizedWords;
        }
      },
      listenOptions: stt.SpeechListenOptions(
        localeId: 'es_ES',
        listenMode: stt.ListenMode.dictation,
        partialResults: true,
      ),
    );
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
}
