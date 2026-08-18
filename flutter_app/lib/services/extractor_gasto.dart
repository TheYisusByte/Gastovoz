import '../models/gasto_detectado.dart';

class ExtractorGasto {
  ExtractorGasto._();

  static GastoDetectado extraer(String transcripcion) {
    final texto = _normalizar(transcripcion);
    final monto = _extraerMonto(texto);
    final metodoPago = _extraerMetodoPago(texto);
    final subMetodoPago = metodoPago == 'Billetera digital'
        ? _extraerSubMetodoPago(texto)
        : '';
    final fecha = _extraerFecha(texto);
    final categoria = _extraerCategoria(texto);
    final descripcion = _construirDescripcion(texto);

    return GastoDetectado(
      monto: monto,
      categoria: categoria,
      metodoPago: metodoPago,
      subMetodoPago: subMetodoPago,
      descripcion: descripcion,
      fecha: fecha,
      transcripcion: transcripcion,
    );
  }

  static int extraerMonto(String transcripcion) {
    return _extraerMonto(_normalizar(transcripcion));
  }

  static String extraerMetodoPago(String transcripcion) {
    return _extraerMetodoPago(_normalizar(transcripcion));
  }

  static String extraerSubMetodoPago(String transcripcion) {
    return _extraerSubMetodoPago(_normalizar(transcripcion));
  }

  static String extraerCategoria(String transcripcion) {
    return _extraerCategoria(_normalizar(transcripcion));
  }

  static String extraerDescripcion(String transcripcion) {
    return _construirDescripcion(_normalizar(transcripcion));
  }

  static String _normalizar(String texto) {
    const sustituciones = {
      'á': 'a', 'é': 'e', 'í': 'i', 'ó': 'o', 'ú': 'u',
      'ü': 'u', 'ñ': 'n',
    };
    final buffer = StringBuffer();
    for (final caracter in texto.toLowerCase().split('')) {
      buffer.write(sustituciones[caracter] ?? caracter);
    }
    return buffer.toString();
  }

  // ------------------------------------------------------------------
  // Monto
  // ------------------------------------------------------------------

  static const Map<String, int> _unidades = {
    'cero': 0, 'uno': 1, 'una': 1, 'un': 1,
    'dos': 2, 'tres': 3, 'cuatro': 4, 'cinco': 5,
    'seis': 6, 'siete': 7, 'ocho': 8, 'nueve': 9,
  };

  static const Map<String, int> _dieces = {
    'diez': 10, 'once': 11, 'doce': 12, 'trece': 13,
    'catorce': 14, 'quince': 15, 'dieciseis': 16, 'diecisiete': 17,
    'dieciocho': 18, 'diecinueve': 19, 'veinte': 20, 'veintiun': 21,
    'veintiuno': 21, 'veintidos': 22, 'veintitres': 23,
    'veinticuatro': 24, 'veinticinco': 25, 'veintiseis': 26,
    'veintisiete': 27, 'veintiocho': 28, 'veintinueve': 29,
  };

  static const Map<String, int> _decenas = {
    'treinta': 30, 'cuarenta': 40, 'cincuenta': 50, 'sesenta': 60,
    'setenta': 70, 'ochenta': 80, 'noventa': 90,
  };

  static const Map<String, int> _centenas = {
    'cien': 100, 'ciento': 100,
    'doscientos': 200, 'doscientas': 200,
    'trescientos': 300, 'trescientas': 300,
    'cuatrocientos': 400, 'cuatrocientas': 400,
    'quinientos': 500, 'quinientas': 500,
    'seiscientos': 600, 'seiscientas': 600,
    'setecientos': 700, 'setecientas': 700,
    'ochocientos': 800, 'ochocientas': 800,
    'novecientos': 900, 'novecientas': 900,
  };

  static int _extraerMonto(String texto) {
    final numeroEnDigitos = _extraerMontoDigital(texto);
    if (numeroEnDigitos != null) return numeroEnDigitos;

    return _extraerMontoEnLetras(texto);
  }

  static int? _extraerMontoDigital(String texto) {
    final patronDigitos = RegExp(
      r'(\d[\d.,]*)\s*(mil|millones|million|k)?',
      caseSensitive: false,
    );
    final coincidencia = patronDigitos.firstMatch(texto);
    if (coincidencia == null) return null;

    var cifra = coincidencia.group(1)!.replaceAll('.', '').replaceAll(',', '');
    final multiplicador = coincidencia.group(2) ?? '';
    if (multiplicador == 'mil') cifra += '000';
    if (multiplicador == 'millones' || multiplicador == 'million') cifra += '000000';
    if (multiplicador == 'k') cifra += '000';

    return int.tryParse(cifra);
  }

  static int _extraerMontoEnLetras(String texto) {
    final palabras = texto.split(RegExp(r'\s+'));
    var total = 0;
    var acumulado = 0;
    var enNumero = false;

    for (final palabra in palabras) {
      int? valor;

      if (_unidades.containsKey(palabra)) {
        valor = _unidades[palabra];
      } else if (_dieces.containsKey(palabra)) {
        valor = _dieces[palabra];
      } else if (_decenas.containsKey(palabra)) {
        valor = _decenas[palabra];
      } else if (_centenas.containsKey(palabra)) {
        valor = _centenas[palabra];
      } else if (palabra == 'y' || palabra == 'mil') {
        if (palabra == 'mil') {
          acumulado = acumulado == 0 ? 1000 : acumulado * 1000;
          total += acumulado;
          acumulado = 0;
        }
        enNumero = acumulado != 0 || total != 0;
        continue;
      } else {
        if (enNumero) break;
        continue;
      }

      acumulado += valor ?? 0;
      enNumero = true;
    }
    total += acumulado;

    return total;
  }

  // ------------------------------------------------------------------
  // Método de pago
  // ------------------------------------------------------------------

  static String _extraerMetodoPago(String texto) {
    final reglas = <Map<String, String>>[
      {'patron': 'tarjeta de credito', 'metodo': 'Tarjeta de crédito'},
      {'patron': 'tarjeta debito', 'metodo': 'Tarjeta débito'},
      {'patron': 'credito', 'metodo': 'Tarjeta de crédito'},
      {'patron': 'debito', 'metodo': 'Tarjeta débito'},
      {'patron': 'tarjeta', 'metodo': 'Tarjeta débito'},
      {'patron': 'efectivo', 'metodo': 'Efectivo'},
      {'patron': 'transferencia', 'metodo': 'Transferencia'},
      {'patron': 'transferi', 'metodo': 'Transferencia'},
      {'patron': 'nequi', 'metodo': 'Billetera digital'},
      {'patron': 'daviplata', 'metodo': 'Billetera digital'},
      {'patron': 'bancolombia', 'metodo': 'Billetera digital'},
      {'patron': 'rappipay', 'metodo': 'Billetera digital'},
      {'patron': 'rappi', 'metodo': 'Billetera digital'},
      {'patron': 'mercado pago', 'metodo': 'Billetera digital'},
      {'patron': 'mercadopago', 'metodo': 'Billetera digital'},
      {'patron': 'paypal', 'metodo': 'Billetera digital'},
      {'patron': 'nu', 'metodo': 'Billetera digital'},
      {'patron': 'billetera', 'metodo': 'Billetera digital'},
    ];

    for (final regla in reglas) {
      if (texto.contains(regla['patron']!)) {
        return regla['metodo']!;
      }
    }
    return 'Desconocido';
  }

  static String _extraerSubMetodoPago(String texto) {
    final marcas = [
      'nequi', 'daviplata', 'bancolombia', 'rappipay', 'rappi',
      'mercado pago', 'mercadopago', 'paypal', 'nu',
    ];
    for (final marca in marcas) {
      if (texto.contains(marca)) {
        return marca[0].toUpperCase() + marca.substring(1);
      }
    }
    return '';
  }

  // ------------------------------------------------------------------
  // Categoría
  // ------------------------------------------------------------------

  static String _extraerCategoria(String texto) {
    final reglas = <String, List<String>>{
      'Alimentación': [
        'alimentacion', 'supermercado', 'mercado', 'comida', 'restaurante',
        'almuerzo', 'cena', 'desayuno', 'pan', 'leche', 'fruta', 'verdura',
        'tienda', 'corrientazo', 'domicilio', 'mercancia', 'cafe', 'lonchera',
        'pizza', 'perro', 'hamburguesa', 'salchipapa', 'arroz chino',
      ],
      'Transporte': [
        'taxi', 'bus', 'buseta', 'transporte', 'gasolina', 'parqueadero',
        'metro', 'transmilenio', 'uber', 'didi', 'bicicleta', 'pasaje',
        'peaje', 'pasaporte',
      ],
      'Hogar': [
        'arriendo', 'hogar', 'mueble', 'casa', 'limpieza', 'jabon',
        'detergente', 'papel',
      ],
      'Salud': [
        'farmacia', 'medico', 'medicina', 'doctor', 'hospital',
        'consulta', 'drogueria', 'cita medica',
      ],
      'Educación': [
        'curso', 'universidad', 'colegio', 'matricula', 'libros',
        'capacitacion', 'estudio', 'academia', 'clases',
      ],
      'Entretenimiento': [
        'cine', 'pelicula', 'concierto', 'fiesta', 'videojuego',
        'streaming', 'netflix', 'spotify', 'partido', 'salida', 'cerveza',
        'bar', 'piscina', 'teatro', 'evento',
      ],
      'Tecnología': [
        'celular', 'telefono', 'datos', 'computador', 'audifonos',
        'cargador', 'recarga', 'aplicacion',
      ],
      'Compras': [
        'ropa', 'zapatos', 'zapatillas', 'regalo', 'vestido', 'camisa',
        'pantalon', 'compras',
      ],
      'Servicios': [
        'servicio', 'factura', 'recibo', 'agua', 'luz', 'gas', 'internet',
        'cable', 'plan', 'suscripcion',
      ],
      'Viajes': [
        'viaje', 'tiquete', 'hotel', 'vuelo', 'avion', 'reserva', 'maleta',
        'pasaje aereo',
      ],
    };

    for (final entrada in reglas.entries) {
      for (final palabra in entrada.value) {
        final patron = RegExp('\\b${RegExp.escape(palabra)}\\b');
        if (patron.hasMatch(texto)) {
          return entrada.key;
        }
      }
    }
    return 'Otros';
  }

  // ------------------------------------------------------------------
  // Fecha
  // ------------------------------------------------------------------

  static const Map<String, int> _meses = {
    'enero': 1, 'febrero': 2, 'marzo': 3, 'abril': 4, 'mayo': 5,
    'junio': 6, 'julio': 7, 'agosto': 8, 'septiembre': 9,
    'octubre': 10, 'noviembre': 11, 'diciembre': 12,
  };

  static String _extraerFecha(String texto) {
    final ahora = DateTime.now();

    if (texto.contains('ayer')) {
      return _formatearIso(ahora.subtract(const Duration(days: 1)));
    }

    if (texto.contains('hoy')) {
      return _formatearIso(ahora);
    }

    final patronMencionada = RegExp(
      r'(?:el\s+)?(\d{1,2}|primero|uno|dos|tres|cuatro|cinco|seis|siete|ocho|nueve|diez|once|doce|trece|catorce|quince|dieciseis|diecisiete|dieciocho|diecinueve|veinte|veintiuno|veintidos|veintitres|veinticuatro|veinticinco|veintiseis|veintisiete|veintiocho|veintinueve|treinta|treinta y uno)\s+de\s+(enero|febrero|marzo|abril|mayo|junio|julio|agosto|septiembre|octubre|noviembre|diciembre)',
    );
    final coincidencia = patronMencionada.firstMatch(texto);
    if (coincidencia != null) {
      final dia = _diaDesdePalabra(coincidencia.group(1)!);
      final mes = _meses[coincidencia.group(2)!];
      if (mes != null) {
        final anio = ahora.month >= mes ? ahora.year : ahora.year - 1;
        return _formatearIso(DateTime(anio, mes, dia));
      }
    }

    final patronNumerica = RegExp(r'(\d{1,2})[/\-](\d{1,2})[/\-](\d{2,4})');
    final coincidenciaNumerica = patronNumerica.firstMatch(texto);
    if (coincidenciaNumerica != null) {
      final dia = int.parse(coincidenciaNumerica.group(1)!);
      final mes = int.parse(coincidenciaNumerica.group(2)!);
      var anio = int.parse(coincidenciaNumerica.group(3)!);
      if (anio < 100) anio += 2000;
      if (mes >= 1 && mes <= 12 && dia >= 1 && dia <= 31) {
        return _formatearIso(DateTime(anio, mes, dia));
      }
    }

    return _formatearIso(ahora);
  }

  static int _diaDesdePalabra(String palabra) {
    if (palabra == 'primero') return 1;
    return _unidades[palabra] ?? _dieces[palabra] ?? int.tryParse(palabra) ?? 1;
  }

  static String _formatearIso(DateTime fecha) {
    final mes = fecha.month.toString().padLeft(2, '0');
    final dia = fecha.day.toString().padLeft(2, '0');
    return '${fecha.year}-$mes-$dia';
  }

  // ------------------------------------------------------------------
  // Descripción
  // ------------------------------------------------------------------

  static String _construirDescripcion(String texto) {
    final numerosEnLetras = [
      ..._unidades.keys, ..._dieces.keys, ..._decenas.keys, ..._centenas.keys,
      'mil', 'millon', 'millones',
    ].join('|');
    final monedas = 'pesos|euros|dolares|dólares|libras|bolivares';
    final genericas = 'con|en|por|un|una|el|la|los|las|de|del|gaste|gasto|pague|pago|gasteen|pagué|pagamos|compramos|compra|compre|hoy|ayer';
    final metodosPago = 'nequi|daviplata|bancolombia|rappipay|rappi|mercadopago|paypal|nu|efectivo|tarjeta|credito|debito|transferencia|billetera|digital';

    final textoLimpio = texto
        .replaceAll(RegExp(r'\d[\d.,]*(mil|millones|million|k)?'), '')
        .replaceAll(RegExp(r'(?:el\s+)?(?:primero|uno|dos|tres|cuatro|cinco|seis|siete|ocho|nueve|diez|once|doce|trece|catorce|quince|dieciseis|diecisiete|dieciocho|diecinueve|veinte|veintiuno|veintidos|veintitres|veinticuatro|veinticinco|veintiseis|veintisiete|veintiocho|veintinueve|treinta)\s+de\s+(enero|febrero|marzo|abril|mayo|junio|julio|agosto|septiembre|octubre|noviembre|diciembre)'), '')
        .replaceAll(RegExp('\\b($numerosEnLetras|$monedas|$genericas|$metodosPago)\\b'), ' ')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();

    return textoLimpio.isEmpty
        ? texto.trim()
        : _capitalizar(textoLimpio);
  }

  static String _capitalizar(String texto) {
    if (texto.isEmpty) return texto;
    return texto[0].toUpperCase() + texto.substring(1);
  }
}
