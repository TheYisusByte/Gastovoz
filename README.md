<div align="center">

# Gastovoz

**Aplicación para registrar gastos personales mediante comandos de voz, con reconocimiento offline en español.**

[![Estado](https://img.shields.io/badge/estado-en--desarrollo-yellow.svg)]()
[![Versión](https://img.shields.io/badge/versi%C3%B3n-1.0.0-blue.svg)]()
[![Stack](https://img.shields.io/badge/stack-Flutter+%2B+Dart-informational.svg)]()

</div>

---

## Descripción General

Gastovoz permite capturar gastos hablando de forma natural: la app transcribe la voz, extrae automáticamente el monto, la categoría y la descripción del gasto, y pide confirmación antes de guardarlo. Resuelve el problema de registrar gastos manualmente, ofreciendo historial filtrable y estadísticas por categoría, todo almacenado localmente en el dispositivo.

## Stack Tecnológico

| Tecnología | Uso |
|------------|-----|
| Flutter (Material 3, tema oscuro) | Framework de interfaz multiplataforma |
| Dart ^3.8.1 | Lenguaje principal |
| `provider` ^6.1.2 | Gestión de estado (`ChangeNotifier`) |
| `vosk_flutter_service` ^0.1.2 | Reconocimiento de voz offline en Android |
| Modelo Vosk `vosk-model-small-es-0.42` | Modelo acústico en español (empaquetado como asset) |
| Speech API del navegador (`SpeechRecognition`/`webkitSpeechRecognition`) | Reconocimiento de voz en Web |
| `shared_preferences` ^2.3.0 | Persistencia local de gastos |
| `permission_handler` ^12.0.3 | Solicitud de permiso de micrófono |
| `intl` ^0.20.0 | Formateo de fechas y moneda |
| `google_fonts` ^6.2.1 | Tipografía (DM Sans) |
| `speech_to_text` ^7.0.0 | Dependencia declarada de reconocimiento de voz |
| `cupertino_icons` ^1.0.8 | Iconografía |

## Guía de Inicio Rápido

Requiere Flutter SDK (canal estable, compatible con Dart ^3.8.1) y un dispositivo o emulador Android, o un navegador para la build web.

```bash
git clone <url-del-repositorio>
cd Gastovoz/flutter_app
flutter pub get
flutter run
```

Para compilar la versión web:

```bash
flutter build web
```

## Arquitectura y Componentes

El código de la aplicación vive en `flutter_app/lib`, organizado por capas:

```
Gastovoz/
├── flutter_app/
│   ├── lib/
│   │   ├── main.dart                  # Punto de entrada, tema global y providers
│   │   ├── main_screen.dart           # Contenedor con navegación inferior
│   │   ├── config/
│   │   │   ├── app_config.dart        # Parámetros de la app (máx. 60 s por grabación)
│   │   │   └── constantes.dart        # Paleta de colores y constantes visuales
│   │   ├── models/
│   │   │   ├── gasto.dart             # Entidad Gasto
│   │   │   ├── gasto_detectado.dart   # Resultado intermedio de la extracción por voz
│   │   │   └── estadisticas.dart      # Agregados para la pantalla de estadísticas
│   │   ├── providers/
│   │   │   ├── gastos_provider.dart       # Estado y operaciones sobre la lista de gastos
│   │   │   ├── grabacion_provider.dart    # Ciclo de grabación de voz
│   │   │   └── flujo_voz_provider.dart    # Flujo guiado de registro por voz
│   │   ├── services/
│   │   │   ├── voz_service.dart           # Export condicional Android/Web
│   │   │   ├── voz_service_android.dart   # Vosk offline con modelo español
│   │   │   ├── voz_service_web.dart       # Speech API del navegador
│   │   │   ├── extractor_gasto.dart       # Parsea monto, categoría y descripción del texto
│   │   │   ├── almacenamiento_local.dart  # Lectura/escritura con SharedPreferences
│   │   │   └── formateo.dart              # Formateo de moneda y fechas
│   │   ├── screens/
│   │   │   ├── intro_screen.dart          # Onboarding inicial
│   │   │   ├── inicio_screen.dart         # Resumen rápido y botón de grabación
│   │   │   ├── flujo_voz_screen.dart      # Grabación paso a paso
│   │   │   ├── confirmar_screen.dart      # Revisión del gasto detectado
│   │   │   ├── editar_screen.dart         # Edición manual del gasto
│   │   │   ├── historial_screen.dart      # Listado con filtros por categoría
│   │   │   └── estadisticas_screen.dart   # Totales y desglose por categoría
│   │   └── widgets/                       # Tarjetas, navegación, emblema y campos compartidos
│   ├── assets/
│   │   ├── models/vosk-model-small-es-0.42.zip  # Modelo de voz offline
│   │   └── fonts/                               # Fuente personalizada Splatink
│   ├── android/                     # Proyecto Android
│   └── web/                         # Proyecto Web
```

## Uso

1. Al abrir la app se muestra el onboarding (`IntroScreen`) y luego la pantalla de inicio con el resumen rápido.
2. Mantén pulsado el botón de micrófono y dicta el gasto (por ejemplo: «gasté 25 mil pesos en supermercado»).
3. El servicio de voz transcribe el audio y `ExtractorGasto` deduce monto, categoría y descripción.
4. Revisa el gasto detectado en la pantalla de confirmación; edítalo manualmente si hace falta.
5. Consulta el historial con filtros por categoría y las estadísticas agregadas desde la navegación inferior.
6. Los gastos quedan guardados en el dispositivo; no requieren cuenta ni conexión a un servidor.

## Plataformas Soportadas

| Plataforma | Estado |
|------------|--------|
| Android | Soportada (reconocimiento offline con Vosk) |
| Web | Soportada (requiere navegador con Speech API, p. ej. Chrome) |
| iOS | No configurada (sin carpeta `ios/`) |
| Windows | No configurada |
| macOS | No configurada |
| Linux | No configurada |

## Convenciones y Seguridad

- Commits: Conventional Commits en español (`feat:`, `fix:`, `refactor:`, `chore:`).
- Secretos: nunca hardcodear API keys; usar variables de entorno (`.env` en `.gitignore`). La app actual no consume servicios externos ni requiere credenciales.
- Permisos: el acceso al micrófono se solicita en tiempo de ejecución mediante `permission_handler`.

## Notas Técnicas y Límites

- El modelo Vosk pequeño en español viaja dentro de los assets de la app, lo que aumenta el tamaño del binario a cambio de funcionamiento sin conexión.
- Cada grabación está limitada a 60 segundos (`AppConfig.maxGrabacionSegundos`).
- La extracción del gasto es heurística (parseo de texto local); no usa servicios de IA en la nube.
- La persistencia es local vía `SharedPreferences`; no hay sincronización entre dispositivos ni respaldo en la nube.
- En web, el reconocimiento depende de la implementación del navegador y normalmente requiere conexión al servicio de voz del proveedor del navegador.
- El proyecto está en desarrollo: la versión 1.0.0+1 aún no contempla plataformas de escritorio ni iOS.

## Licencia

Propietario © 2026 Jesus Adrian Anaya Sarria. Todos los derechos reservados.
