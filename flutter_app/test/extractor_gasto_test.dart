import 'package:flutter_test/flutter_test.dart';

import 'package:gastovoz_app/services/extractor_gasto.dart';

void main() {
  group('ExtractorGasto.extraer', () {
    test('Extrae monto en letras y categoría', () {
      final resultado = ExtractorGasto.extraer(
        'Gasté quince euros en alimentación',
      );

      expect(resultado.monto, 15);
      expect(resultado.categoria, 'Alimentación');
    });

    test('Extrae monto en letras con miles', () {
      final resultado = ExtractorGasto.extraer(
        'Pagué dos mil quinientos pesos por el mercado',
      );

      expect(resultado.monto, 2500);
      expect(resultado.categoria, 'Alimentación');
    });

    test('Extrae monto en dígitos', () {
      final resultado = ExtractorGasto.extraer(
        'Compré un almuerzo por 15000 pesos',
      );

      expect(resultado.monto, 15000);
    });

    test('Extrae método de pago tarjeta de crédito', () {
      final resultado = ExtractorGasto.extraer(
        'Gasté cincuenta mil en el mercado con tarjeta de crédito',
      );

      expect(resultado.metodoPago, 'Tarjeta de crédito');
    });

    test('Extrae método de pago efectivo', () {
      final resultado = ExtractorGasto.extraer(
        'Pagué diez mil por el taxi en efectivo',
      );

      expect(resultado.metodoPago, 'Efectivo');
      expect(resultado.categoria, 'Transporte');
    });

    test('Extrae fecha mencionada el diez de agosto', () {
      final resultado = ExtractorGasto.extraer(
        'Gasté cinco mil el diez de agosto en un café',
      );

      expect(resultado.fecha, matches(RegExp(r'^\d{4}-08-10$')));
    });

    test('Extrae fecha numérica', () {
      final resultado = ExtractorGasto.extraer(
        'Pagué 30000 pesos en farmacia el 05/12/2025',
      );

      expect(resultado.fecha, '2025-12-05');
      expect(resultado.categoria, 'Salud');
    });

    test('Usa fecha de hoy si no menciona fecha', () {
      final resultado = ExtractorGasto.extraer(
        'Compré pan por cinco mil',
      );

      final ahora = DateTime.now();
      final esperado = '${ahora.year}-'
          '${ahora.month.toString().padLeft(2, '0')}-'
          '${ahora.day.toString().padLeft(2, '0')}';
      expect(resultado.fecha, esperado);
    });

    test('Monto desconocido devuelve cero y categoría Otros', () {
      final resultado = ExtractorGasto.extraer('hola mundo');

      expect(resultado.monto, 0);
      expect(resultado.categoria, 'Otros');
    });

    test('Descripción se construye sin el monto', () {
      final resultado = ExtractorGasto.extraer(
        'Gasté veinte mil pesos en el supermercado',
      );

      expect(resultado.descripcion, isNotEmpty);
      expect(resultado.descripcion.toLowerCase(), isNot(contains('veinte')));
    });
  });
}
