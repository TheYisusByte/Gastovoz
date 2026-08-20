# Product

<!-- impeccable:product-schema 1 -->

## Platform

adaptive

## Users

Uso personal. El usuario registra gastos del día a día hablando, sin escribir. Situación típica: camino, conduciendo, o en cualquier momento donde las manos no están libres para tipear.

## Product Purpose

Registrar gastos personales rápidamente mediante voz. El sistema extrae los datos del gasto de forma automática de la transcripción. El éxito es capturar gastos con precisión y mínima fricción.

## Positioning

100% offline: usa Vosk (Android) o Web Speech API (navegador) para transcribir sin internet, y un parser inteligente en cliente para extraer monto, categoría, método de pago y fecha. Sin dependencias externas ni costos de API.

## Operating Context

### Plataformas

- **Android (nativo):** Vosk offline con modelo `vosk-model-small-es-0.42` (16kHz, español)
- **Web:** Web Speech API nativa del navegador (`SpeechRecognition`), lang `es-CO`, `interimResults: true`
- Export condicional en `voz_service.dart`: misma interfaz, implementaciones distintas por plataforma

### Flujo de usuario

1. Splash animado (IntroScreen, 3.5s) → MainScreen
2. MainScreen: 3 tabs (Inicio, Historial, Estadísticas) con `IndexedStack`
3. Tab Inicio: botón de micrófono → **Flujo conversacional paso a paso** (FlujoVozScreen)
   - Paso 1: "¿Qué compraste?" → extrae descripción + categoría
   - Paso 2: "¿Cuánto pagaste?" → extrae monto
   - Paso 3: "¿Con qué pagaste?" → extrae método de pago
   - Si billetera digital → bottom sheet selector de marca (Nequi, Daviplata, etc.)
   - → ConfirmarScreen → guardar o editar
4. Alternativa: campo de texto manual (entrada directa → parser → confirmar)
5. Tab Historial: búsqueda con debounce, filtros por categoría/método, tap para editar
6. Tab Estadísticas: total del mes, barras por categoría

### Moneda y métodos de pago

- Moneda: COP (pesos colombianos)
- Métodos de pago: Efectivo, Tarjeta de crédito, Tarjeta débito, Transferencia, Billetera digital
- Billeteras: Nequi, Daviplata, Bancolombia, RappiPay, Mercado Pago, PayPal, Nu
- Categorías: Alimentación, Transporte, Hogar, Salud, Educación, Entretenimiento, Tecnología, Compras, Servicios, Viajes, Otros

### Diccionario de corrección STT

El servicio Android incluye ~40 correcciones automáticas para errores comunes del reconocimiento de voz en español colombiano:
- Billeteras: "ne ki" → "nequi", "davi plasta" → "daviplata"
- Montos: "siento" → "ciento", "milo" → "mil"
- Lugares: "trasmilenio" → "transmilenio", "corrientaso" → "corrientazo"
- Se aplican por longitud descendente para evitar sobreescrituras

### Capacidad de entrada dual

- **Single-shot (GrabacionProvider):** toda la info de una vez → parser → confirmar
- **Conversacional (FlujoVozProvider):** guía paso a paso con preguntas secuenciales
- Ambos coexisten y comparten `VozService`

## Capabilities and Constraints

- Reconocimiento de voz offline con Vosk (Android) y Web Speech API (Web)
- Parser inteligente NLP basado en reglas: ~120 keywords, regex, mapas de unidades/dieces/decenas/centenas en español
- Detección de monto en dígitos y letras ("cincuenta mil pesos", "50000")
- Detección de fecha: "hoy", "ayer", "15 de marzo", "3/15/2025"
- CRUD de gastos con filtros por categoría, método de pago y búsqueda de texto
- Estadísticas mensuales por categoría y método de pago
- Persistencia local con SharedPreferences (JSON serializado, patrón read-all → modify → write-all)
- Límite de grabación: 60 segundos
- Sin autenticación (app personal)
- Sin API keys ni servicios externos de IA
- Soportado en: Android (nativo), Web (Chrome, Edge)

## Brand Commitments

- Nombre: GastoVoz
- Moneda: COP (pesos colombianos)
- Fuente personalizada: Splatink (splash)
- Paleta: Midnight Ember (fondo oscuro #0F0E0C, acento dorado #FBBF24)
- Tema: Material 3, modo oscuro, tonalidad dorada

## Evidence on Hand

- Código funcional completo Flutter/Dart (25 archivos en lib/)
- Modelo Vosk offline incluido como asset (assets/models/vosk-model-small-es-0.42.zip)
- Fuente Splatink incluida (assets/fonts/Splatink-Regular.ttf)
- Build de producción para web (flutter_web_build/)
- Tests unitarios del extractor de gastos
- Configuración de Android (flutter_app/android/)
- Paleta visual completa centralizada en `Constantes`

## Product Principles

1. Rapidez sobre precisión: es mejor capturar un gasto rápido que pedir demasiados datos
2. El parser interpreta, no interrogar: el usuario habla una vez, el parser completa el resto
3. Simpleza radical: pocas pantallas, flujos directos, sin configuración compleja
4. Sin costos: cero dependencias de IA, cero API keys, cero suscripciones
5. Offline first: funciona sin internet en cualquier lugar

## Accessibility & Inclusion

- Sin requisitos específicos de accesibilidad establecidos aún
- Interface móvil-first con botón grande de grabación (80dp)
- Respeta prefers-reduced-motion para animaciones
- Touch targets ≥48dp
