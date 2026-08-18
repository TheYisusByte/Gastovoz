class GastoDetectado {
  final int monto;
  final String categoria;
  final String metodoPago;
  final String subMetodoPago;
  final String descripcion;
  final String fecha;
  final String transcripcion;

  GastoDetectado({
    required this.monto,
    required this.categoria,
    required this.metodoPago,
    this.subMetodoPago = '',
    required this.descripcion,
    required this.fecha,
    required this.transcripcion,
  });

  factory GastoDetectado.fromJson(Map<String, dynamic> json) {
    return GastoDetectado(
      monto: json['monto'] as int,
      categoria: json['categoria'] as String,
      metodoPago: json['metodo_pago'] as String,
      subMetodoPago: json['sub_metodo_pago'] as String? ?? '',
      descripcion: json['descripcion'] as String,
      fecha: json['fecha'] as String,
      transcripcion: json['transcripcion'] as String? ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'monto': monto,
      'categoria': categoria,
      'metodo_pago': metodoPago,
      'sub_metodo_pago': subMetodoPago,
      'descripcion': descripcion,
      'fecha': fecha,
    };
  }
}
