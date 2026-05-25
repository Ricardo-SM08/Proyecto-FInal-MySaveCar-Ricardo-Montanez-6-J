class ResenaModel {
  final String id;
  final String publicacionId;
  final String autorId;
  final double calificacion; // 1.0 a 5.0 estrellas
  final String comentario;
  final DateTime fecha;

  ResenaModel({
    required this.id,
    required this.publicacionId,
    required this.autorId,
    required this.calificacion,
    required this.comentario,
    required this.fecha,
  });

  Map<String, dynamic> toJson() {
    return {
      'publicacion_id': publicacionId,
      'autor_id': autorId,
      'calificacion': calificacion,
      'comentario': comentario,
      'fecha': fecha.toIso8601String(),
    };
  }

  factory ResenaModel.fromJson(Map<String, dynamic> json, String documentId) {
    return ResenaModel(
      id: documentId,
      publicacionId: json['publicacion_id'] ?? '',
      autorId: json['autor_id'] ?? '',
      calificacion: (json['calificacion'] ?? 5.0).toDouble(),
      comentario: json['comentario'] ?? '',
      fecha: DateTime.parse(json['fecha']),
    );
  }
}
