class OrdenModel {
  final String id;
  final String compradorId;
  final String vendedorId; // Agregado para trazabilidad
  final double total;
  final String estado;
  final DateTime fecha;
  final DateTime fechaEntrega; // Fecha estimada de llegada
  final List<dynamic> articulos;
  final String direccionEnvio; // Dirección seleccionada
  final String metodoPago; // Método de pago seleccionado

  OrdenModel({
    required this.id,
    required this.compradorId,
    required this.vendedorId,
    required this.total,
    this.estado = 'pendiente',
    required this.fecha,
    required this.fechaEntrega,
    required this.articulos,
    required this.direccionEnvio,
    required this.metodoPago,
  });

  Map<String, dynamic> toJson() {
    return {
      'compradorId': compradorId,
      'vendedorId': vendedorId,
      'total': total,
      'estado': estado,
      'fecha': fecha.toIso8601String(),
      'fechaEntrega': fechaEntrega.toIso8601String(),
      'articulos': articulos,
      'direccionEnvio': direccionEnvio,
      'metodoPago': metodoPago,
    };
  }

  factory OrdenModel.fromJson(Map<String, dynamic> json, String documentId) {
    return OrdenModel(
      id: documentId,
      compradorId: json['compradorId'] ?? '',
      vendedorId: json['vendedorId'] ?? '',
      total: (json['total'] ?? 0.0).toDouble(),
      estado: json['estado'] ?? 'pendiente',
      fecha: json['fecha'] != null
          ? DateTime.parse(json['fecha'])
          : DateTime.now(),
      fechaEntrega: json['fechaEntrega'] != null
          ? DateTime.parse(json['fechaEntrega'])
          : DateTime.now().add(const Duration(days: 3)), // Default 3 días
      articulos: json['articulos'] ?? [],
      direccionEnvio: json['direccionEnvio'] ?? '',
      metodoPago: json['metodoPago'] ?? '',
    );
  }
}
