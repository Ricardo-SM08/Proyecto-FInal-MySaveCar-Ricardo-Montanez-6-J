class OfertaModel {
  final String id;
  final String publicacionId;
  final String compradorId;
  final String vendedorId;
  final double montoOfrecido;
  final String estado; // 'pendiente', 'aceptada', 'rechazada'
  final DateTime fecha;

  OfertaModel({
    required this.id,
    required this.publicacionId,
    required this.compradorId,
    required this.vendedorId,
    required this.montoOfrecido,
    this.estado = 'pendiente',
    required this.fecha,
  });

  Map<String, dynamic> toJson() {
    return {
      'publicacion_id': publicacionId,
      'comprador_id': compradorId,
      'vendedor_id': vendedorId,
      'monto_ofrecido': montoOfrecido,
      'estado': estado,
      'fecha': fecha.toIso8601String(),
    };
  }

  factory OfertaModel.fromJson(Map<String, dynamic> json, String documentId) {
    return OfertaModel(
      id: documentId,
      publicacionId: json['publicacion_id'] ?? '',
      compradorId: json['comprador_id'] ?? '',
      vendedorId: json['vendedor_id'] ?? '',
      montoOfrecido: (json['monto_ofrecido'] ?? 0.0).toDouble(),
      estado: json['estado'] ?? 'pendiente',
      fecha: DateTime.parse(json['fecha']),
    );
  }
}
