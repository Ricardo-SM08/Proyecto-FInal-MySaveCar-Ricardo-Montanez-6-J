class ChatModel {
  final String id;
  final List<String> participantes;
  final String publicacionId;
  final String ultimoMensaje;
  final DateTime actualizadoEn;

  ChatModel({
    required this.id,
    required this.participantes,
    required this.publicacionId,
    required this.ultimoMensaje,
    required this.actualizadoEn,
  });

  factory ChatModel.fromJson(Map<String, dynamic> json, String documentId) {
    return ChatModel(
      id: documentId,
      participantes: List<String>.from(json['participantes'] ?? []),
      publicacionId: json['publicacion_id'] ?? '',
      ultimoMensaje: json['ultimo_mensaje'] ?? '',
      actualizadoEn: DateTime.parse(json['actualizado_en']),
    );
  }
}
