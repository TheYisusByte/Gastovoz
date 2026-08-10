import 'package:intl/intl.dart';

class Formateo {
  Formateo._();

  static String moneda(int valor) {
    final formato = NumberFormat.currency(
      locale: 'es_CO',
      symbol: '\$',
      decimalDigits: 0,
    );
    return formato.format(valor);
  }

  static String fecha(String iso) {
    if (iso.isEmpty) return '';
    final partes = iso.split('-');
    if (partes.length != 3) return iso;
    return '${partes[2]}/${partes[1]}/${partes[0]}';
  }

  static String fechaHoy() {
    final ahora = DateTime.now();
    final mes = ahora.month.toString().padLeft(2, '0');
    final dia = ahora.day.toString().padLeft(2, '0');
    return '${ahora.year}-$mes-$dia';
  }
}
