class Estadisticas {
  final int totalMes;
  final String categoriaPrincipal;
  final int montoCategoriaPrincipal;
  final Map<String, double> gastosPorCategoria;
  final Map<String, double> gastosPorMetodoPago;
  final int totalGastos;

  Estadisticas({
    required this.totalMes,
    required this.categoriaPrincipal,
    required this.montoCategoriaPrincipal,
    required this.gastosPorCategoria,
    required this.gastosPorMetodoPago,
    required this.totalGastos,
  });

  factory Estadisticas.fromJson(Map<String, dynamic> json) {
    Map<String, double> parsearMapa(Map<String, dynamic>? mapa) {
      if (mapa == null) return {};
      return mapa.map((clave, valor) => MapEntry(clave, (valor as num).toDouble()));
    }

    return Estadisticas(
      totalMes: json['total_mes'] as int? ?? 0,
      categoriaPrincipal: json['categoria_principal'] as String? ?? 'N/A',
      montoCategoriaPrincipal: json['monto_categoria_principal'] as int? ?? 0,
      gastosPorCategoria: parsearMapa(
        (json['gastos_por_categoria'] as Map<String, dynamic>?)?.cast<String, dynamic>(),
      ),
      gastosPorMetodoPago: parsearMapa(
        (json['gastos_por_metodo_pago'] as Map<String, dynamic>?)?.cast<String, dynamic>(),
      ),
      totalGastos: json['total_gastos'] as int? ?? 0,
    );
  }
}
