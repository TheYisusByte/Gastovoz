import 'package:flutter_test/flutter_test.dart';
import 'package:gastovoz_app/services/extractor_gasto.dart';

void main() {
  group('ExtractorGasto.extraer', () {
    // ── Monto digital ──

    test('monto digital con "mil"', () {
      final gasto = ExtractorGasto.extraer('mercado 50 mil pesos');
      expect(gasto.monto, 50000);
    });

    test('monto digital simple', () {
      final gasto = ExtractorGasto.extraer('comida 12000 pesos');
      expect(gasto.monto, 12000);
    });

    test('monto con "k"', () {
      final gasto = ExtractorGasto.extraer('taxi 25k');
      expect(gasto.monto, 25000);
    });

    test('monto con puntos como separador de miles', () {
      final gasto = ExtractorGasto.extraer('algo 15.000 pesos');
      expect(gasto.monto, 15000);
    });

    // ── Monto en letras ──

    test('monto en letras: quinientos', () {
      final gasto = ExtractorGasto.extraer('gaste quinientos en el mercado');
      expect(gasto.monto, 500);
    });

    test('monto en letras: cincuenta mil', () {
      final gasto = ExtractorGasto.extraer('pague cincuenta mil');
      expect(gasto.monto, 50000);
    });

    test('monto en letras: treinta y cinco', () {
      final gasto = ExtractorGasto.extraer('algo de treinta y cinco');
      expect(gasto.monto, 35);
    });

    // ── Input vacío / sin monto ──

    test('input vacío', () {
      final gasto = ExtractorGasto.extraer('');
      expect(gasto.monto, 0);
    });

    test('solo texto sin monto numérico', () {
      final gasto = ExtractorGasto.extraer('mercado');
      expect(gasto.monto, 0);
    });

    // ── Categoría ──

    test('categoría: Alimentación por "mercado"', () {
      final gasto = ExtractorGasto.extraer('mercado 50 mil');
      expect(gasto.categoria, 'Alimentación');
    });

    test('categoría: Transporte por "taxi"', () {
      final gasto = ExtractorGasto.extraer('taxi 15000');
      expect(gasto.categoria, 'Transporte');
    });

    test('categoría: Salud por "farmacia"', () {
      final gasto = ExtractorGasto.extraer('farmacia 20000');
      expect(gasto.categoria, 'Salud');
    });

    test('categoría: Entretenimiento por "netflix"', () {
      final gasto = ExtractorGasto.extraer('netflix 45000');
      expect(gasto.categoria, 'Entretenimiento');
    });

    test('categoría default: Otros', () {
      final gasto = ExtractorGasto.extraer('algo random 1000');
      expect(gasto.categoria, 'Otros');
    });

    // ── Método de pago ──

    test('método de pago: tarjeta de crédito', () {
      final gasto = ExtractorGasto.extraer('mercado 50 mil tarjeta de crédito');
      expect(gasto.metodoPago, 'Tarjeta de crédito');
    });

    test('método de pago: Billetera digital (Nequi)', () {
      final gasto = ExtractorGasto.extraer('nequi 20000');
      expect(gasto.metodoPago, 'Billetera digital');
      expect(gasto.subMetodoPago, 'Nequi');
    });

    test('método de pago: Efectivo', () {
      final gasto = ExtractorGasto.extraer('algo 10000 efectivo');
      expect(gasto.metodoPago, 'Efectivo');
    });

    test('método de pago default: Desconocido', () {
      final gasto = ExtractorGasto.extraer('algo 10000');
      expect(gasto.metodoPago, 'Desconocido');
    });

    // ── Fecha ──

    test('fecha relativa: hoy', () {
      final gasto = ExtractorGasto.extraer('almuerzo 15000 hoy');
      final hoy = DateTime.now();
      expect(gasto.fecha,
          '${hoy.year}-${hoy.month.toString().padLeft(2, '0')}-${hoy.day.toString().padLeft(2, '0')}');
    });

    test('fecha relativa: ayer', () {
      final gasto = ExtractorGasto.extraer('cena 20000 ayer');
      final ayer = DateTime.now().subtract(const Duration(days: 1));
      expect(gasto.fecha,
          '${ayer.year}-${ayer.month.toString().padLeft(2, '0')}-${ayer.day.toString().padLeft(2, '0')}');
    });

    test('fecha explícita: 15 de agosto', () {
      final gasto = ExtractorGasto.extraer('15 de agosto gaste 30000');
      final ahora = DateTime.now();
      final anio = ahora.month >= 8 ? ahora.year : ahora.year - 1;
      expect(gasto.fecha, '$anio-08-15');
    });

    test('fecha numérica: 01/03/2025', () {
      final gasto = ExtractorGasto.extraer('algo 01/03/2025 10000');
      expect(gasto.fecha, '2025-03-01');
    });

    // ── Descripción ──

    test('descripción limpia de números y monedas', () {
      final gasto = ExtractorGasto.extraer('mercado 50 mil pesos');
      expect(gasto.descripcion, isNot(contains('50')));
      expect(gasto.descripcion, isNot(contains('mil')));
      expect(gasto.descripcion, isNot(contains('pesos')));
    });

    test('descripción capitalizada', () {
      final gasto = ExtractorGasto.extraer('mercado 50 mil pesos');
      expect(gasto.descripcion[0], gasto.descripcion[0].toUpperCase());
    });

    // ── Transcripción original ──

    test('transcripción se conserva intacta', () {
      final texto = 'Mercado 50 Mil Pesos';
      final gasto = ExtractorGasto.extraer(texto);
      expect(gasto.transcripcion, texto);
    });

    // ── Normalización de tildes ──

    test('normaliza tildes correctamente', () {
      final gasto = ExtractorGasto.extraer('caf\u00e9 5000');
      expect(gasto.categoria, 'Alimentación');
    });

    // ── Flujo completo ──

    test('flujo completo: frase compleja', () {
      final gasto = ExtractorGasto.extraer(
        'gaste cien mil pesos en el mercado con tarjeta de crédito hoy',
      );
      expect(gasto.monto, 100000);
      expect(gasto.categoria, 'Alimentación');
      expect(gasto.metodoPago, 'Tarjeta de crédito');
    });
  });
}
