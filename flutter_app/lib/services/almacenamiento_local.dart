import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/estadisticas.dart';
import '../models/gasto.dart';

class AlmacenamientoLocal {
  AlmacenamientoLocal._();

  static const String _claveGastos = 'gastos';
  static const String _claveProximoId = 'proximo_id';

  static Future<List<Gasto>> cargarGastos() async {
    final prefs = await SharedPreferences.getInstance();
    final cadena = prefs.getString(_claveGastos);
    if (cadena == null || cadena.isEmpty) return [];

    final lista = jsonDecode(cadena) as List<dynamic>;
    return lista
        .map((item) => Gasto.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  static Future<List<Gasto>> guardarGasto(Gasto gasto) async {
    final gastos = await cargarGastos();
    gastos.add(gasto);
    await _persistir(gastos);
    return gastos;
  }

  static Future<List<Gasto>> actualizarGasto(int id, Map<String, dynamic> datos) async {
    final gastos = await cargarGastos();
    final indice = gastos.indexWhere((gasto) => gasto.id == id);
    if (indice == -1) return gastos;

    final existente = gastos[indice];
    gastos[indice] = Gasto(
      id: existente.id,
      monto: datos['monto'] as int,
      categoria: datos['categoria'] as String,
      metodoPago: datos['metodo_pago'] as String,
      subMetodoPago: datos['sub_metodo_pago'] as String? ?? '',
      descripcion: datos['descripcion'] as String,
      fecha: datos['fecha'] as String,
      createdAt: existente.createdAt,
      updatedAt: DateTime.now().toIso8601String(),
    );

    await _persistir(gastos);
    return gastos;
  }

  static Future<List<Gasto>> eliminarGasto(int id) async {
    final gastos = await cargarGastos();
    gastos.removeWhere((gasto) => gasto.id == id);
    await _persistir(gastos);
    return gastos;
  }

  static Future<int> proximoId() async {
    final prefs = await SharedPreferences.getInstance();
    final proximo = prefs.getInt(_claveProximoId) ?? 1;
    await prefs.setInt(_claveProximoId, proximo + 1);
    return proximo;
  }

  static Future<void> _persistir(List<Gasto> gastos) async {
    final prefs = await SharedPreferences.getInstance();
    final ordenados = gastos
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    await prefs.setString(
      _claveGastos,
      jsonEncode(ordenados.map((gasto) => gasto.toJson()).toList()),
    );
  }

  static Estadisticas calcularEstadisticas(List<Gasto> gastos) {
    final ahora = DateTime.now();
    final inicioMes = DateTime(ahora.year, ahora.month, 1);

    final gastosMes = gastos.where((gasto) {
      final fecha = DateTime.tryParse(gasto.fecha);
      return fecha != null && !fecha.isBefore(inicioMes);
    }).toList();

    final totalMes = gastosMes.fold<int>(0, (suma, gasto) => suma + gasto.monto);

    final porCategoria = <String, double>{};
    final porMetodo = <String, double>{};

    for (final gasto in gastosMes) {
      porCategoria.update(
        gasto.categoria,
        (valor) => valor + gasto.monto,
        ifAbsent: () => gasto.monto.toDouble(),
      );
      porMetodo.update(
        gasto.metodoPago,
        (valor) => valor + gasto.monto,
        ifAbsent: () => gasto.monto.toDouble(),
      );
    }

    String categoriaPrincipal = 'N/A';
    var montoCategoriaPrincipal = 0;
    for (final entrada in porCategoria.entries) {
      if (entrada.value > montoCategoriaPrincipal) {
        montoCategoriaPrincipal = entrada.value.round();
        categoriaPrincipal = entrada.key;
      }
    }

    return Estadisticas(
      totalMes: totalMes,
      categoriaPrincipal: categoriaPrincipal,
      montoCategoriaPrincipal: montoCategoriaPrincipal,
      gastosPorCategoria: porCategoria,
      gastosPorMetodoPago: porMetodo,
      totalGastos: gastos.length,
    );
  }
}
