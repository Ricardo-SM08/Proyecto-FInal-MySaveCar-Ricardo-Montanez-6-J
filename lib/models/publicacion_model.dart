class PublicacionModel {
  final String id;
  final String vendedorId;
  final String tipo;
  final String titulo;
  final String descripcion;
  final double precio;
  final String estado;
  final List<String> imagenes;
  final DateTime fecha; // <--- AÑADIDO: El campo fecha obligatorio

  final Map<String, dynamic>? vehiculoInfo;
  final Map<String, dynamic>? productoInfo;

  PublicacionModel({
    required this.id,
    required this.vendedorId,
    required this.tipo,
    required this.titulo,
    required this.descripcion,
    required this.precio,
    required this.fecha, // <--- AÑADIDO: Requerido en el constructor
    this.estado = 'activa',
    this.imagenes = const [],
    this.vehiculoInfo,
    this.productoInfo,
  });

  factory PublicacionModel.fromJson(
      Map<String, dynamic> json, String documentId) {
    return PublicacionModel(
      id: documentId,
      vendedorId: json['vendedor_id'] ?? '',
      tipo: json['tipo'] ?? 'auto',
      titulo: json['titulo'] ?? '',
      descripcion: json['descripcion'] ?? '',
      precio: (json['precio'] ?? 0).toDouble(),
      estado: json['estado'] ?? 'activa',
      fecha: json['fecha'] != null
          ? DateTime.parse(json['fecha'])
          : DateTime.now(), // <--- AÑADIDO: Lectura de fecha
      imagenes: List<String>.from(json['imagenes'] ?? []),
      vehiculoInfo: json['vehiculo_info'],
      productoInfo: json['producto_info'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'vendedor_id': vendedorId,
      'tipo': tipo,
      'titulo': titulo,
      'descripcion': descripcion,
      'precio': precio,
      'estado': estado,
      'fecha': fecha.toIso8601String(), // <--- AÑADIDO: Guardado de fecha
      'imagenes': imagenes,
      'vehiculo_info': vehiculoInfo,
      'producto_info': productoInfo,
      'actualizado_en': DateTime.now().toIso8601String(),
    };
  }
}
