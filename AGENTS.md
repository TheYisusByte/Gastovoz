# AGENTS.md — Gastovoz

## Identidad del Sistema

**GastoVoz** — Aplicación multiplataforma para registrar gastos personales mediante comandos de voz. Usa Speech-to-Text offline (Vosk en Android, Web Speech API en web) y persistencia local con SharedPreferences.

**Autor**: YisusByte (Jesus Adrian Anaya Sarria)
**Stack**: Flutter/Dart + Provider + Vosk/Web Speech API + SharedPreferences
**SDK**: Dart ^3.8.1, Flutter 3.32.4
**Plataformas**: Android (nativo), Web (Chrome, Edge)

## Git Workflow

- **Base branch**: `main`
- **Commits**: español, formato Conventional Commits (`feat:`, `fix:`, `refactor:`, `chore:`)

## Estructura del Proyecto

```
.
├── flutter_app/                    # Aplicación Flutter principal
│   ├── lib/
│   │   ├── main.dart               # Punto de entrada, tema Material 3, providers
│   │   ├── main_screen.dart        # Shell de navegación (IndexedStack, 3 tabs)
│   │   ├── config/
│   │   │   ├── app_config.dart     # Configuración global (maxGrabacionSegundos)
│   │   │   └── constantes.dart     # Paleta Midnight Ember, categorías, iconos, gradientes
│   │   ├── models/
│   │   │   ├── gasto.dart          # Entidad persistida (id, monto, categoría, etc.)
│   │   │   ├── gasto_detectado.dart# DTO temporal (sin id, con transcripción)
│   │   │   └── estadisticas.dart   # Resumen mensual de gastos
│   │   ├── providers/
│   │   │   ├── gastos_provider.dart    # Estado central: lista, filtros, CRUD, estadísticas
│   │   │   ├── grabacion_provider.dart # Single-shot: toda la info de una vez
│   │   │   └── flujo_voz_provider.dart # Conversacional: guía paso a paso
│   │   ├── screens/
│   │   │   ├── intro_screen.dart       # Splash animado (3.5s)
│   │   │   ├── inicio_screen.dart      # Tab Inicio: resumen, botón mic, últimos gastos
│   │   │   ├── flujo_voz_screen.dart   # Flujo conversacional paso a paso
│   │   │   ├── confirmar_screen.dart   # Confirmación antes de guardar
│   │   │   ├── editar_screen.dart      # Formulario de edición/creación
│   │   │   ├── historial_screen.dart   # Tab Historial: búsqueda y filtros
│   │   │   └── estadisticas_screen.dart# Tab Estadísticas: barras por categoría
│   │   ├── services/
│   │   │   ├── voz_service.dart         # Barrel export (condicional por plataforma)
│   │   │   ├── voz_service_android.dart # Vosk offline + diccionario ~40 correcciones
│   │   │   ├── voz_service_web.dart     # Web Speech API nativa
│   │   │   ├── extractor_gasto.dart     # NLP basado en reglas (~120 keywords)
│   │   │   ├── almacenamiento_local.dart# SharedPreferences CRUD
│   │   │   └── formateo.dart            # Moneda COP, fechas ISO
│   │   └── widgets/
│   │       ├── tarjeta_gasto.dart       # Card reutilizable de gasto
│   │       └── navegacion_inferior.dart # Bottom nav Material 3
│   ├── assets/
│   │   ├── models/vosk-model-small-es-0.42.zip
│   │   └── fonts/Splatink-Regular.ttf
│   ├── pubspec.yaml
│   └── test/
├── flutter_web_build/              # Build de producción para web
├── PRODUCT.md                      # Documentación de producto
└── README.md
```

## Arquitectura de Estado

```
MultiProvider (main.dart)
├── GastosProvider (global)
│   ├── lista de gastos, filtros, estadísticas
│   ├── CRUD → AlmacenamientoLocal
│   └── gastoDetectado / gastoEditando (estados temporales)
└── GrabacionProvider (proxy, depende de GastosProvider)
    ├── single-shot: grabar → procesar → gastoDetectado
    └── comparte VozService con FlujoVozProvider

FlujoVozProvider (local en FlujoVozScreen)
    └── conversacional: paso a paso (descripción → monto → método)
```

## Convenciones de Código

- **Lenguaje**: Dart
- **Nombres**: `camelCase` para variables, funciones y métodos; `PascalCase` para clases y widgets
- **Archivos**: `snake_case.dart` (ej. `gasto_service.dart`)
- **Widgets**: clases que extienden `StatelessWidget` o `StatefulWidget`
- **Estado**: manejo centralizado con `Provider` (ChangeNotifier)
- **Documentación**: docstrings con `///` en clases y métodos públicos
- **Análisis**: seguir `analysis_options.yaml` del proyecto

## Dependencias Principales

| Paquete | Uso |
|---------|-----|
| `provider` | Gestión de estado |
| `vosk_flutter_service` | Reconocimiento offline con Vosk (Android) |
| `speech_to_text` | Speech-to-Text del sistema (fallback) |
| `shared_preferences` | Persistencia local clave-valor |
| `permission_handler` | Permisos de micrófono |
| `intl` | Formateo de fechas y moneda |
| `web` | Web Speech API (compilación condicional) |

## Comandos de Desarrollo

```bash
# Instalar dependencias
cd flutter_app && flutter pub get

# Ejecutar en desarrollo
flutter run

# Ejecutar en web
flutter run -d chrome

# Build de producción (web)
flutter build web

# Build de producción (Android APK)
flutter build apk --release

# Tests
flutter test

# Lint / análisis estático
flutter analyze
```

Flutter SDK: `C:\flutter\flutter\bin\flutter.bat`

## Variables de Entorno

No requiere API keys externas. El modelo Vosk se incluye como asset local en `assets/models/`.

## Quality Gates

- `flutter analyze` sin errores ni warnings críticos
- `flutter test` todos los tests pasando
- Build exitoso para al menos una plataforma (web/android)
- Widgets con nombres descriptivos que reflejen su función

## Seguridad

- No almacenar datos financieros sensibles en texto plano en SharedPreferences
- El procesamiento de voz es 100% offline (sin envío de audio a servidores externos)
- No exponer datos de gastos en logs de producción
