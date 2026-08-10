# GastoVoz

Aplicación para registrar gastos personales utilizando comandos de voz. Captura audio, transcribe con **Hugging Face Inference API (Whisper)**, extrae datos con **GPT-4o-mini** y guarda en SQLite.

## Arquitectura

```
GastoVoz/
├── src/                    # Backend (Node.js + TypeScript)
│   ├── server.ts           # Servidor Express
│   ├── config/             # Variables de entorno
│   ├── routes/             # Rutas API REST
│   ├── controllers/        # Controladores
│   ├── services/           # ASR (HuggingFace), IA, audio
│   ├── database/           # SQLite (sql.js) + migraciones
│   ├── types/              # Interfaces TypeScript
│   └── utils/              # Validación
├── public/                 # Frontend (HTML + Tailwind + JS)
├── uploads/                # Archivos temporales
├── data/                   # Base de datos SQLite
├── package.json
├── tsconfig.json
├── capacitor.config.json   # Configuración para Android
├── .env.example
└── README.md
```

## Requisitos

- **Node.js** 20+
- **npm** 10+
- **API Key de Hugging Face** (gratis, sin tarjeta de crédito)
- **API Key de OpenAI** (para extracción de gastos con GPT-4o-mini)

## Instalación

```bash
npm install
```

## Configuración

1. Obtén una **API Key gratuita** en [Hugging Face Settings](https://huggingface.co/settings/tokens):
   - Crea una cuenta gratuita (sin tarjeta de crédito)
   - Genera un "Access Token" con permisos de lectura

2. (Opcional) Obtén una **API Key de OpenAI** en [platform.openai.com](https://platform.openai.com/api-keys) para extracción de IA.

3. Copia las variables de entorno:

```bash
cp .env.example .env
```

4. Edita `.env`:

```env
HF_API_KEY=hf_tu-api-key-aqui
OPENAI_API_KEY=sk-tu-api-key-aqui
```

## Desarrollo

```bash
npm run dev
```

El servidor escucha en `http://localhost:3000`. La API está disponible en `http://localhost:3000/api`.

## Compilación

```bash
npm run build
npm start
```

## API REST

| Método | Endpoint | Descripción |
|--------|----------|-------------|
| `POST` | `/api/gasto-voz` | Procesa audio y devuelve gasto detectado |
| `GET`  | `/api/gastos` | Lista gastos con filtros y paginación |
| `GET`  | `/api/gastos/:id` | Obtiene un gasto |
| `POST` | `/api/gastos` | Crea un gasto |
| `PUT`  | `/api/gastos/:id` | Actualiza un gasto |
| `DELETE` | `/api/gastos/:id` | Elimina un gasto |
| `GET`  | `/api/estadisticas` | Estadísticas del período |
| `GET`  | `/api/categorias` | Lista de categorías |
| `GET`  | `/api/metodos-pago` | Lista de métodos de pago |

### Formato de respuesta

```json
{ "ok": true, "data": {} }
```

### Error

```json
{ "ok": false, "error": "Descripción del error" }
```

## Flujo de captura de voz

1. El usuario pulsa y mantiene el botón de grabación.
2. Se captura audio con `MediaRecorder` (WebM/Opus).
3. El audio se envía al backend vía `FormData` (campo: `audio`).
4. El backend transcribe con **Hugging Face Whisper (es-CO)** y extrae datos con **GPT-4o-mini**.
5. El gasto detectado se muestra para confirmar o editar.
6. Al confirmar, se guarda en **SQLite**.

## Base de datos

SQLite con `sql.js` (compilación pura de JavaScript, sin dependencias nativas). La tabla `gastos` se crea automáticamente y persiste en `data/gastos.db`.

- `id` INTEGER PRIMARY KEY AUTOINCREMENT
- `monto` INTEGER
- `categoria`, `metodo_pago` TEXT
- `descripcion` TEXT
- `fecha` TEXT (YYYY-MM-DD)
- `created_at`, `updated_at` DATETIME

## Sin conexión

| Funcionalidad | Requiere internet |
|---|---|
| Captura y grabación de audio | No |
| Visualización de historial | No |
| Edición y eliminación | No |
| Estadísticas locales | No |
| **Transcripción (HuggingFace)** | **Sí** |
| **Extracción de IA (OpenAI)** | **Sí** |

El frontend está desacoplado del backend: las funciones de IA pueden ser reemplazadas por modelos locales (ej. Whisper local + LLaMA.cpp).

## Android con Capacitor

```bash
npm install @capacitor/core @capacitor/cli
npx cap init gastovoz com.tudominio.gastovoz
npm install @capacitor/android
npm run build
npx cap add android
npx cap sync
npx cap open android
```

El frontend funciona dentro de Android WebView. La app detecta automáticamente si está en Android WebView y solicita permisos de micrófono adecuados.

### Permisos Android

El archivo `AndroidManifest.xml` (generado por Capacitor) incluye:

```xml
<uses-permission android:name="android.permission.RECORD_AUDIO" />
<uses-permission android:name="android.permission.INTERNET" />
<uses-permission android:name="android.permission.ACCESS_NETWORK_STATE" />
```

### Configuración para Android

En `capacitor.config.json`:

```json
{
  "appId": "com.gastovoz.app",
  "appName": "GastoVoz",
  "webDir": "public",
  "bundledWebRuntime": false,
  "server": {
    "url": "http://10.0.2.2:3000",
    "cleartext": true
  }
}
```

## Tecnologías

- **Backend**: Node.js, TypeScript, Express, sql.js
- **Transcripción**: Hugging Face Inference API (Whisper large-v3)
- **Extracción IA**: OpenAI GPT-4o-mini
- **Frontend**: HTML5, Tailwind CSS, JavaScript (Vanilla)
- **Mobile**: Capacitor (WebView)
- **Audio**: MediaRecorder API, WebM/Opus

## Seguridad

- Las API keys de OpenAI y Hugging Face **nunca** se exponen en el frontend.
- Validación de tipo MIME, tamaño y contenido de archivos de audio.
- Validación de todos los inputs del usuario.
- Los archivos temporales se eliminan después de procesar.
- Moneda predeterminada: COP (pesos colombianos).
