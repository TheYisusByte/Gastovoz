import 'gasto_detectado.dart';

class Gasto {
  final int id;
  final int monto;
  final String categoria;
  final String metodoPago;
  final String subMetodoPago;
  final String descripcion;
  final String fecha;
  final String createdAt;
  final String updatedAt;

  Gasto({
    required this.id,
    required this.monto,
    required this.categoria,
    required this.metodoPago,
    this.subMetodoPago = '',
    required this.descripcion,
    required this.fecha,
    required this.createdAt,
    required this.updatedAt,
  });

  factory Gasto.fromJson(Map<String, dynamic> json) {
    return Gasto(
      id: json['id'] as int,
      monto: json['monto'] as int,
      categoria: json['categoria'] as String,
      metodoPago: json['metodo_pago'] as String,
      subMetodoPago: json['sub_metodo_pago'] as String? ?? '',
      descripcion: json['descripcion'] as String,
      fecha: json['fecha'] as String,
      createdAt: json['created_at'] as String? ?? '',
      updatedAt: json['updated_at'] as String? ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'monto': monto,
      'categoria': categoria,
      'metodo_pago': metodoPago,
      'sub_metodo_pago': subMetodoPago,
      'descripcion': descripcion,
      'fecha': fecha,
      'created_at': createdAt,
      'updated_at': updatedAt,
    };
  }
}

extension GastoDetectadoExt on Gasto {
  GastoDetectado toGastoDetectado() {
    return GastoDetectado(
      monto: monto,
      categoria: categoria,
      metodoPago: metodoPago,
      subMetodoPago: subMetodoPago,
      descripcion: descripcion,
      fecha: fecha,
      transcripcion: '',
    );
  }
}
