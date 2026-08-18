export 'voz_service_android.dart'
    if (dart.library.js_interop) 'voz_service_web.dart'
    if (dart.library.html) 'voz_service_web.dart';
