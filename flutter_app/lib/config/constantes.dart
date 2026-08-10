import 'package:flutter/material.dart';

class Constantes {
  Constantes._();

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
    'Nequi',
    'Daviplata',
    'Bancolombia',
    'Otro',
    'Desconocido',
  ];

  static const Map<String, IconData> iconosCategoria = {
    'Alimentación': Icons.restaurant,
    'Transporte': Icons.directions_bus,
    'Hogar': Icons.home,
    'Salud': Icons.local_hospital,
    'Educación': Icons.school,
    'Entretenimiento': Icons.movie,
    'Tecnología': Icons.phone_android,
    'Compras': Icons.shopping_bag,
    'Servicios': Icons.lightbulb,
    'Viajes': Icons.flight,
    'Otros': Icons.help_outline,
  };

  static const Map<String, Color> coloresCategoria = {
    'Alimentación': Color(0xFF22c55e),
    'Transporte': Color(0xFF3b82f6),
    'Hogar': Color(0xFFf59e0b),
    'Salud': Color(0xFFef4444),
    'Educación': Color(0xFF8b5cf6),
    'Entretenimiento': Color(0xFFec4899),
    'Tecnología': Color(0xFF06b6d4),
    'Compras': Color(0xFFf97316),
    'Servicios': Color(0xFFeab308),
    'Viajes': Color(0xFF10b981),
    'Otros': Color(0xFF64748b),
  };

  static const Color colorPrimario = Color(0xFF22c55e);
  static const Color colorPrimarioOscuro = Color(0xFF16a34a);
  static const Color colorFondo = Color(0xFF0f172a);
  static const Color colorTarjeta = Color(0xFF1e293b);
  static const Color colorBorde = Color(0xFF334155);
  static const Color colorTextoPrimario = Color(0xFFf8fafc);
  static const Color colorTextoSecundario = Color(0xFFcbd5e1);
  static const Color colorTextoTerciario = Color(0xFF94a3b8);
}
