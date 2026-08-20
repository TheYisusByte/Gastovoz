import 'package:flutter/material.dart';

class Constantes {
  Constantes._();

  // ── Fuente ──
  static const String nombreFuenteSplatink = 'Splatink';
  static const String nombreFuenteUI = 'DM Sans';

  // ── Espaciado (base 4px) ──
  static const double espacioXS = 4;
  static const double espacioS = 8;
  static const double espacioM = 16;
  static const double espacioL = 24;
  static const double espacioXL = 32;
  static const double espacioXXL = 48;

  // ── Border Radius ──
  static const double radioS = 10;
  static const double radioM = 14;
  static const double radioL = 20;
  static const double radioXL = 24;
  static const double radioFull = 100;

  // ── Tipografía (tamaños) ──
  static const double tamanoCaption = 12;
  static const double tamanoLabel = 13;
  static const double tamanoBody = 15;
  static const double tamanoTitle = 18;
  static const double tamanoHeadline = 28;
  static const double tamanoDisplay = 44;

  // ── Duraciones de animación ──
  static const Duration duracionRapida = Duration(milliseconds: 150);
  static const Duration duracionNormal = Duration(milliseconds: 250);
  static const Duration duracionLenta = Duration(milliseconds: 400);

  // ── Categorías ──
  static const List<String> categoriasPermitidas = [
    'Alimentación',
    'Transporte',
    'Hogar',
    'Salud',
    'Educación',
    'Entretenimiento',
    'Tecnología',
    'Compras',
    'Servicios',
    'Viajes',
    'Otros',
  ];

  static const List<String> metodosPagoPermitidos = [
    'Efectivo',
    'Tarjeta de crédito',
    'Tarjeta débito',
    'Transferencia',
    'Billetera digital',
  ];

  static const List<String> billeterasDigitales = [
    'Nequi',
    'Daviplata',
    'Bancolombia',
    'RappiPay',
    'Mercado Pago',
    'PayPal',
    'Nu',
  ];

  static const Map<String, IconData> iconosCategoria = {
    'Alimentación': Icons.restaurant_rounded,
    'Transporte': Icons.directions_bus_rounded,
    'Hogar': Icons.home_rounded,
    'Salud': Icons.local_hospital_rounded,
    'Educación': Icons.school_rounded,
    'Entretenimiento': Icons.movie_rounded,
    'Tecnología': Icons.phone_android_rounded,
    'Compras': Icons.shopping_bag_rounded,
    'Servicios': Icons.lightbulb_rounded,
    'Viajes': Icons.flight_rounded,
    'Otros': Icons.help_outline_rounded,
  };

  static const Map<String, Color> coloresCategoria = {
    'Alimentación': Color(0xFFFBBF24),
    'Transporte': Color(0xFF60A5FA),
    'Hogar': Color(0xFFA78BFA),
    'Salud': Color(0xFFF87171),
    'Educación': Color(0xFF22D3EE),
    'Entretenimiento': Color(0xFFF472B6),
    'Tecnología': Color(0xFF34D399),
    'Compras': Color(0xFFFB923C),
    'Servicios': Color(0xFFFACC15),
    'Viajes': Color(0xFF4ADE80),
    'Otros': Color(0xFF94A3B8),
  };

  // ── Paleta Midnight Ember ──
  static const Color colorPrimario = Color(0xFFFBBF24);
  static const Color colorPrimarioOscuro = Color(0xFFF59E0B);
  static const Color colorPrimarioClaro = Color(0xFFFCD34D);

  // Fondos con profundidad
  static const Color colorFondo = Color(0xFF0F0E0C);
  static const Color colorFondoSuperior = Color(0xFF171513);
  static const Color colorTarjeta = Color(0xFF1E1C19);
  static const Color colorTarjetaElevada = Color(0xFF262320);
  static const Color colorBorde = Color(0xFF33302C);

  // Texto con jerarquía clara
  static const Color colorTextoPrimario = Color(0xFFFAFAF9);
  static const Color colorTextoSecundario = Color(0xFFD6D3D1);
  static const Color colorTextoTerciario = Color(0xFF9CA3AF);
  static const Color colorTextoAcento = Color(0xFFFBBF24);

  // Semánticos
  static const Color colorExito = Color(0xFF4ADE80);
  static const Color colorError = Color(0xFFF87171);
  static const Color colorAdvertencia = Color(0xFFFBBF24);
  static const Color colorGrabando = Color(0xFFEF4444);
  static const Color colorGrabandoOscuro = Color(0xFFDC2626);
  static const Color colorSobrePrimario = Color(0xFF0F0E0C);

  // Opacidades sobre gradiente dorado
  static const Color colorSobrePrimarioBajo = Color(0x990F0E0C);
  static const Color colorSobrePrimarioMedio = Color(0xCC0F0E0C);
  static const Color colorSobrePrimarioAlto = Color(0xE60F0E0C);

  // Sombras
  static const List<BoxShadow> sombraSutil = [
    BoxShadow(
      color: Color(0x1A000000),
      blurRadius: 16,
      offset: Offset(0, 4),
    ),
  ];

  static const List<BoxShadow> sombraPrimaria = [
    BoxShadow(
      color: Color(0x33FBBF24),
      blurRadius: 32,
      offset: Offset(0, 8),
    ),
  ];

  // Gradientes
  static const LinearGradient gradientePrimario = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFFFBBF24), Color(0xFFF59E0B)],
  );

  static const LinearGradient gradienteFondo = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Color(0xFF1E1C19), Color(0xFF0F0E0C)],
  );

  // ── Estilos de tipografía reutilizables ──
  static const TextStyle estiloDisplay = TextStyle(
    fontFamily: nombreFuenteSplatink,
    fontSize: 44,
    fontWeight: FontWeight.w700,
    color: colorTextoPrimario,
    letterSpacing: 2,
  );

  static const TextStyle estiloHeadline = TextStyle(
    fontFamily: nombreFuenteUI,
    fontSize: 28,
    fontWeight: FontWeight.w700,
    color: colorTextoPrimario,
    letterSpacing: -0.8,
    height: 1.1,
  );

  static const TextStyle estiloTitle = TextStyle(
    fontFamily: nombreFuenteUI,
    fontSize: 18,
    fontWeight: FontWeight.w600,
    color: colorTextoPrimario,
    letterSpacing: -0.3,
  );

  static const TextStyle estiloBody = TextStyle(
    fontFamily: nombreFuenteUI,
    fontSize: 15,
    fontWeight: FontWeight.w400,
    color: colorTextoPrimario,
  );

  static const TextStyle estiloLabel = TextStyle(
    fontFamily: nombreFuenteUI,
    fontSize: 13,
    fontWeight: FontWeight.w600,
    color: colorTextoSecundario,
    letterSpacing: -0.1,
  );

  static const TextStyle estiloCaption = TextStyle(
    fontFamily: nombreFuenteUI,
    fontSize: 12,
    fontWeight: FontWeight.w500,
    color: colorTextoTerciario,
  );
}
