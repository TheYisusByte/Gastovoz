# GastoVoz

Aplicación para registrar gastos personales utilizando comandos de voz. Desarrollada en **Flutter** con reconocimiento de voz local y persistencia en el dispositivo.

## Arquitectura

```
GastoVoz/
├── flutter_app/              # App Flutter completa
│   ├── lib/
│   │   ├── main.dart         # Punto de entrada
│   │   ├── config/           # Constantes y configuración
│   │   ├── models/           # Modelos de datos
│   │   ├── providers/        # Estado (Provider)
│   │   ├── screens/          # Pantallas
│   │   ├── services/         # Servicios (voz, almacenamiento, NLP)
│   │   └── widgets/          # Widgets reutilizables
│   ├── android/              # Configuración Android
│   ├── web/                  # Configuración Web
│   └── pubspec.yaml          # Dependencias Flutter
├── flutter_web_build/        # Build web optimizado
├── PRODUCT.md                # Documento del producto
└── README.md
```

## Requisitos

- **Flutter SDK** 3.8+
- **Dart SDK** 3.8+
- **Android Studio** o **VS Code** con extensiones de Flutter
- **Chrome** o **Edge** (para probar en web)

## Instalación

```bash
cd flutter_app
flutter pub get
```

## Desarrollo

### Web
```bash
flutter run -d chrome
```

### Android
```bash
flutter run -d android
```

### iOS
```bash
flutter run -d ios
```

## Compilación

### Web
```bash
flutter build web
```

### Android (APK)
```bash
flutter build apk
```

### Android (App Bundle)
```bash
flutter build appbundle
```

## Funcionalidades

- **Captura por voz**: Mantén presionado el botón y habla
- **Reconocimiento de voz local**: Usa `speech_to_text` en mobile y Web Speech API en web
- **Parser NLP inteligente**: Extrae monto, categoría, método de pago y fecha del texto
- **CRUD de gastos**: Crear, editar, eliminar gastos
- **Filtros y búsqueda**: Por categoría, método de pago, fechas y texto
- **Estadísticas**: Total del mes, gastos por categoría, por método de pago
- **Persistencia local**: Datos guardados en el dispositivo (SharedPreferences)
- **Sin dependencias externas**: No requiere API keys ni conexión a internet

## Flujo de captura de voz

1. El usuario pulsa y mantiene el botón de grabación.
2. El navegador/dispositivo transcribe la voz en tiempo real.
3. Un parser NLP extrae: monto, categoría, método de pago y fecha.
4. El gasto detectado se muestra para confirmar o editar.
5. Al confirmar, se guarda localmente en el dispositivo.

## Tecnologías

- **Framework**: Flutter 3.8+
- **Lenguaje**: Dart
- **Reconocimiento de voz**: `speech_to_text` (mobile), Web Speech API (web)
- **Estado**: Provider
- **Persistencia**: SharedPreferences (JSON)
- **NLP local**: Parser personalizado para español colombiano

## Plataformas soportadas

| Plataforma | Estado |
|------------|--------|
| Web (Chrome/Edge) | ✅ Soportado |
| Android | ✅ Soportado |
| iOS | ✅ Soportado |
| Windows | ⚠️ Parcial (sin voz) |
| macOS | ⚠️ Parcial (sin voz) |
| Linux | ⚠️ Parcial (sin voz) |

## Moneda

- **Predeterminada**: COP (pesos colombianos)
- **Formato**: $12.345 (sin decimales)

## Seguridad

- Todos los datos se almacenan localmente en el dispositivo
- No se envían datos a servidores externos
- No se requieren API keys ni cuentas
- Sin dependencias de servicios de IA externos
