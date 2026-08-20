---
name: GastoVoz
description: App de registro de gastos por voz con paleta oscura y acentos dorados
colors:
  primary: "#FBBF24"
  primary-dark: "#F59E0B"
  primary-light: "#FCD34D"
  background: "#0F0E0C"
  background-elevated: "#171513"
  surface: "#1E1C19"
  surface-elevated: "#262320"
  outline: "#33302C"
  on-surface: "#FAFAF9"
  on-surface-secondary: "#D6D3D1"
  on-surface-tertiary: "#78716C"
  on-primary: "#0F0E0C"
  error: "#F87171"
  success: "#4ADE80"
  warning: "#FBBF24"
typography:
  display:
    fontFamily: "Splatink, serif"
    fontWeight: 700
  headline:
    fontFamily: "DM Sans, sans-serif"
    fontWeight: 700
    fontSize: "28px"
  title:
    fontFamily: "DM Sans, sans-serif"
    fontWeight: 600
    fontSize: "18px"
  body:
    fontFamily: "DM Sans, sans-serif"
    fontWeight: 400
    fontSize: "15px"
  label:
    fontFamily: "DM Sans, sans-serif"
    fontWeight: 600
    fontSize: "13px"
rounded:
  sm: "10px"
  md: "14px"
  lg: "20px"
  xl: "24px"
  full: "100px"
spacing:
  xs: "4px"
  sm: "8px"
  md: "16px"
  lg: "24px"
  xl: "32px"
  xxl: "48px"
components:
  button-primary:
    backgroundColor: "{colors.primary}"
    textColor: "{colors.on-primary}"
    rounded: "{rounded.md}"
    padding: "18px 28px"
  card:
    backgroundColor: "{colors.surface}"
    rounded: "{rounded.lg}"
    border: "0.5px solid {colors.outline}"
  input:
    backgroundColor: "{colors.background-elevated}"
    rounded: "{rounded.md}"
    border: "0.5px solid {colors.outline}"
---

# Design System: GastoVoz

## Overview

**Creative North Star: "The Midnight Ledger"**

GastoVoz es una app personal de finanzas que habla el idioma del usuario. La paleta Midnight Ember crea una atmósfera de confianza y sofisticación: fondos oscuros con profundidad por capas, acentos dorados que guían la atención hacia lo que importa (el monto, la acción, el estado). El diseño es minimalista pero no frío — cada interacción tiene peso y feedback táctil.

**Key Characteristics:**
- Fondos oscuros con 4 niveles de profundidad (background → elevated → surface → surface-elevated)
- Acento dorado (#FBBF24) como señal de acción primaria y datos financieros
- Tipografía DM Sans para UI, Splatink para momentos de marca (splash)
- Componentes Material 3 thematizados con bordes sutiles y sombras ambientales
- Animaciones purposeful: fade-through en transiciones, scale en interacciones, glow en estados activos

## Colors

La paleta se organiza en profundidad oscura con un único acento cálido.

### Primary
- **Ember Gold** (#FBBF24): Acción primaria, monto destacado, indicadores de estado activo, iconos de categoría por defecto. Se usa en ~15% de cada pantalla — su rareza genera impacto.
- **Ember Deep** (#F59E0B): Hover/pressed de botones primarios, gradiente de tarjetas hero.
- **Ember Light** (#FCD34D): Glow sutil en botones activos, badges sobre superficies oscuras.

### Neutral
- **Void** (#0F0E0C): Fondo principal de todas las pantallas. Profundidad máxima.
- **Void Lifted** (#171513): Fondo elevado, segunda capa. Usado en gradiente del splash y bottom navigation.
- **Obsidian** (#1E1C19): Tarjetas, contenedores, campos de input. Tercera capa.
- **Obsidian Raised** (#262320): Tarjetas elevadas (dialogs, snackbars, bottom sheets).
- **Ash Border** (#33302C): Bordes de todos los contenedores. Siempre 0.5-1px.

### Text
- **Text Primary** (#FAFAF9): Texto principal, títulos, montos. Máximo contraste.
- **Text Secondary** (#D6D3D1): Descripciones, labels secundarios.
- **Text Tertiary** (#78716C): Hints, placeholders, timestamps. Mínimo contraste aceptable.
- **Text Accent** (#FBBF24): Texto sobre gradiente dorado, labels de categoría activos.

### Semantic
- **Error** (#F87171): Errores, eliminación, estado de grabación activa.
- **Success** (#4ADE80): Confirmaciones, guardado exitoso.
- **On Primary** (#0F0E0C): Texto e iconos sobre superficies doradas.

### Named Rules
**The Ember Spotlight Rule.** El dorado solo ilumina lo que necesita acción o atención. Nunca se usa como fondo de sección completa ni como color de texto extenso.

**The Depth Layer Rule.** Cada superficie vive en su capa de profundidad. Las tarjetas nunca usan el fondo del scaffold; los dialogs siempre son una capa más elevada que las tarjetas.

## Typography

**Display Font:** Splatink (splash y momentos de marca)
**Body Font:** DM Sans, sans-serif (toda la UI)

**Character:** DM Sans es geométrica pero cálida — suaveniza la severidad del fondo oscuro sin perder legibilidad. Splatink aparece solo en el splash como firma de marca, creando contraste con la UI neutral.

### Hierarchy
- **Display** (Splatink, 700, 44px): Nombre de la app en splash.
- **Headline** (DM Sans, 700, 28px): Títulos de pantalla, nombre de app en header.
- **Title** (DM Sans, 600, 18px): Títulos de sección, diálogos.
- **Body** (DM Sans, 400, 15px): Texto de contenido, descripciones, hints.
- **Label** (DM Sans, 600, 13px): Chips, badges, botones de texto pequeño.
- **Caption** (DM Sans, 400, 12px): Timestamps, metadatos, texto tertiary.

### Named Rules
**The Size Contrast Rule.** La diferencia mínima entre niveles tipográficos es 2x (12→15→18→28). Nunca usar tamaños intermedios que rompan la escala.

## Layout

Grid de 4px base. Padding horizontal de 20px en todas las pantallas principales. Safe area respetado en todos los edges.

- **Compacto (phone):** Padding 20px, stack vertical, scroll cuando el contenido excede viewport.
- **Expandido (tablet/web):** Max-width 480px centrado, misma densidad que phone.
- **Bottom navigation:** Siempre visible, 3 destinos, indicador dorado transparente.

### Spacing Scale
- XS (4px): Separación entre elementos inline relacionados.
- SM (8px): Separación entre elementos adyacentes (icono-texto, chip-chip).
- MD (16px): Separación entre bloques de contenido.
- LG (24px): Separación entre secciones.
- XL (32px): Padding top de pantallas con scroll.
- XXL (48px): Espacio generoso en empty states, splash.

## Elevation & Depth

Sistema de profundidad por capas de color, no por sombras. Las sombras se usan solo para elevación funcional (botonesprimarios, tarjetas hero).

### Shadow Vocabulary
- **Subtle** (0 4px 16px rgba(0,0,0,0.1)): Tarjetas en reposo, contenedores.
- **Primary** (0 8px 32px rgba(251,191,36,0.2)): Botón de micrófono, tarjeta hero dorada. Glow dorado como señal de importancia.

### Named Rules
**The Flat-By-Default Rule.** Las superficies son planas en reposo. Las sombras aparecen solo como respuesta a estado (hover, elevation, focus) o en elementos de acción primaria.

## Shapes

Bordes redondeados con 3 radios base:
- **Small** (10px): Chips, badges,botones pequeños.
- **Medium** (14px): Botones principales, inputs, cards pequeñas.
- **Large** (20px): Tarjetas de contenido, bottom sheets.
- **Extra Large** (24px): Tarjetas hero, diálogos.
- **Full** (100px): Botones circulares, avatares, badges de estado.

Bordes: siempre 0.5-1px del token `outline`. Nunca bordes más gruesosexcepto en estados de error/focus.

## Components

### Buttons
- **Shape:** Rounded medium (14px radius).
- **Primary:** Ember Gold background, On Primary text, padding 18px 28px, fontWeight 700. Sombra Primary en reposo.
- **Hover/Focus:** Ember Deep background, scale 1.02, sombra incrementada.
- **Secondary/Outlined:** Surface background, Text Primary text, border 1px outline.
- **Text:** Text Primary color, sin fondo, sin borde.

### Cards
- **Shape:** Rounded large (20px radius).
- **Background:** Surface color.
- **Border:** 0.5px solid Ash Border.
- **Shadow:** Subtle en reposo.
- **Hero Card:** Gradiente primario (Ember Gold → Ember Deep), sombra Primary, sin borde.

### Chips
- **Shape:** Rounded small (10px radius).
- **Default:** Surface background, Text Secondary text, border 0.5px outline.
- **Selected:** Primary background (alpha 0.1), Primary text, border 0.5px Primary.
- **Filter:** Mismo que selected pero con dismiss icon.

### Inputs
- **Shape:** Rounded medium (14px radius).
- **Background:** Background Elevated.
- **Border:** 0.5px solid Ash Border.
- **Focus:** Border 1.5px Primary, sin cambio de fondo.
- **Error:** Border 1px Error.

### Navigation Bar
- **Background:** Background Elevated, borde superior 0.5px outline.
- **Indicator:** Primary transparente (alpha 0.1), rounded full.
- **Active:** Primary text + Primary icon.
- **Inactive:** Text Tertiary text + Text Tertiary icon.

### Empty States
- **Pattern:** Icono circular (56px, Primary alpha 0.08 background) + título (Title, Text Secondary) + subtítulo (Body, Text Tertiary). Padding 40px, centered.

### Bottom Sheets
- **Background:** Surface Elevated.
- **Shape:** Rounded extra large (24px) solo arriba.
- **Handle:** 32px × 4px, Ash Border, centered, marginTop 12px.

## Do's and Don'ts

### Do:
- **Do** usar el sistema de profundidad de 4 capas para todo contenedor.
- **Do** mantener el dorado como señal de acción primaria (~15% de cobertura por pantalla).
- **Do** usar DM Sans en todos los elementos de UI excepto el splash.
- **Do** aplicar animaciones de 200-300ms con Curves.easeOutCubic para transiciones de estado.
- **Do** usar haptic feedback (HapticFeedback.lightImpact) en acciones de confirmación.
- **Do** mantener touch targets ≥48dp con 8dp de separación mínima.
- **Do** usar tokens de Constantes para todos los colores — nunca hardcodear hex.

### Don't:
- **Don't** usar el dorado como color de fondo de secciones completas.
- **Don't** hardcodear colores fuera de Constantes — incluso `Color(0xFF0F0E0C)` debe ser `Constantes.colorFondo`.
- **Don't** usar border width menor a 0.5px — desaparece en pantallas de baja densidad.
- **Don't** crear animaciones mayores a 500ms — la app debe sentirse rápida.
- **Don't** usar sombras con offset zero — las sombras siempre tienen dirección ( offsetY ≥ 4).
- **Don't** mezclar fuentes — DM Sans en UI, Splatink solo en splash.
- **Don't** usar colores semánticos (error, success) para elementos decorativos.
