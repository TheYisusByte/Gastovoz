# GastoVoz

Aplicación multiplataforma para registrar gastos personales mediante comandos de voz. Desarrollada en **Flutter** con reconocimiento de voz local offline (**Vosk** en Android y **Web Speech API** en Web) y persistencia local en el dispositivo.

**Autor**: YisusByte (Jesus Adrian Anaya Sarria)  
**Stack**: Flutter/Dart + Provider + Vosk/Web Speech API + SharedPreferences  

---

## Arquitectura

```
GastoVoz/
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
│   │   ├── models/vosk-model-small-es-0.42.zip # Modelo Vosk offline
│   │   └── fonts/Splatink-Regular.ttf
│   ├── pubspec.yaml
│   └── test/
├── flutter_web_build/              # Build de producción para web
├── PRODUCT.md                      # Documentación de producto
└── README.md
```

---

## Requisitos

- **Flutter SDK**: 3.32.4 (Dart ^3.8.1)
- **Android Studio** o **VS Code** con extensiones de Flutter
- **Chrome** o **Edge** (para probar en web)

---

## Instalación y Desarrollo

```bash
# Entrar al directorio de la app
cd flutter_app

# Instalar dependencias
flutter pub get

# Ejecutar en desarrollo (Web)
flutter run -d chrome

# Ejecutar en desarrollo (Android)
flutter run -d android
```

---

## Compilación

### Web
```bash
cd flutter_app
flutter build web
```

### Android (APK)
```bash
cd flutter_app
flutter build apk --release
```

---

## Funcionalidades Principales

- **Captura por voz offline (Android)**: Reconocimiento de voz local mediante **Vosk** y un diccionario especializado de correcciones (~40 correcciones fonéticas).
- **Captura por voz Web**: Integración con la **Web Speech API** nativa del navegador.
- **Parser NLP inteligente**: Extracción automática de monto, categoría, método de pago, submétodo y fecha a partir de ~120 keywords en español.
- **Doble flujo de grabación**:
  - **Single-shot**: Registro rápido de una sola frase (`grabacion_provider.dart`).
  - **Conversacional**: Guía paso a paso interactiva (`flujo_voz_provider.dart`).
- **Gestión completa (CRUD)**: Creación, edición, filtrado y eliminación de gastos.
- **Estadísticas avanzadas**: Resumen mensual y visualización de gastos por categoría con la paleta de diseño *Midnight Ember*.
- **Persistencia local**: Almacenamiento seguro en el dispositivo mediante `SharedPreferences`.

---

## Tecnologías y Stack

| Capa / Tecnología | Detalle |
|-------------------|---------|
| **Framework** | Flutter 3.32.4 / Dart ^3.8.1 |
| **Gestión de Estado** | Provider (`ChangeNotifier`) |
| **Voz Offline (Android)** | `vosk_flutter_service` + modelo local |
| **Voz Web** | Web Speech API |
| **Persistencia** | `shared_preferences` |
| **Interfaz** | Material 3 con tema personalizado *Midnight Ember* |
| **Utilidades** | `intl` (formateo de moneda COP y fechas) |

---

## Seguridad y Privacidad

- **100% Offline**: El procesamiento de voz en Android se realiza localmente con Vosk (sin enviar audio a servidores externos).
- **Sin cuentas ni API keys**: No requiere registro, inicio de sesión ni claves de API de terceros.
- **Datos locales**: Los registros financieros se almacenan exclusivamente en el almacenamiento local del dispositivo.
