# Product

<!-- impeccable:product-schema 1 -->

## Platform

web

## Users

Uso personal. El usuario registra gastos del día a día hablando, sin escribir. Situación típica: camino, conduciendo, o en cualquier momento donde las manos no están libres para tipear.

## Product Purpose

Registrar gastos personales rápidamente mediante voz. El navegador transcribe la voz y el sistema extrae los datos del gasto de forma automática. El éxito es capturar gastos con precisión y mínima fricción.

## Positioning

Sin dependencias externas ni costos de API: usa el Web Speech API del navegador para transcribir, y un parser inteligente en cliente para extraer monto, categoría, método de pago y fecha. Todo funciona sin internet una vez cargada la app.

## Operating Context

- Flujo: tocar botón → hablar → navegador transcribe → parser extrae datos → confirmar/editar → guardar
- Moneda: COP (pesos colombianos)
- Métodos de pago: Efectivo, Tarjeta de crédito/débito, Transferencia, Nequi, Daviplata, Bancolombia, Otro
- Categorías: Alimentación, Transporte, Hogar, Salud, Educación, Entretenimiento, Tecnología, Compras, Servicios, Viajes, Otros
- Requiere internet solo para la transcripción del navegador (Chrome/Edge)
- Android vía Capacitor (WebView)

## Capabilities and Constraints

- Reconocimiento de voz en tiempo real (Web Speech API)
- Parser inteligente con detección de monto, categoría, método de pago y fecha
- CRUD de gastos con filtros y paginación
- Estadísticas por categoría y método de pago
- Backend: Node.js, TypeScript, Express, sql.js (SQLite)
- Frontend: HTML5, Tailwind CSS, JavaScript Vanilla
- Sin autenticación (app personal)
- Sin API keys ni servicios externos de IA
- Soportado en: Chrome, Edge, Safari (parcial)

## Brand Commitments

- Nombre: GastoVoz
- Moneda: COP (pesos colombianos)

## Evidence on Hand

- Código funcional completo (backend + frontend)
- README con documentación de API y arquitectura
- Configuración Capacitor para Android
- Base de datos SQLite con esquema definido

## Product Principles

1. Rapidez sobre precisión: es mejor capturar un gasto rápido que pedir demasiados datos
2. El navegador interpreta, no interrogar: el usuario habla una vez, el parser completa el resto
3. Simpleza radical: pocas pantallas, flujos directos, sin configuración compleja
4. Sin costos: cero dependencias de IA, cero API keys, cero suscripciones

## Accessibility & Inclusion

- Sin requisitos específicos de accesibilidad establecidos aún
- Interface móvil-first con botón grande de grabación
- Respeta prefers-reduced-motion para animaciones
