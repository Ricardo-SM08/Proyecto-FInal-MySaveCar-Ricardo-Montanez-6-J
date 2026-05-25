class MensajeModel {
  final String id;
  final String remitenteId;
  final String texto;
  final DateTime enviadoEn;

  MensajeModel({
    required this.id,
    required this.remitenteId,
    required this.texto,
    required this.enviadoEn,
  });

  factory MensajeModel.fromJson(Map<String, dynamic> json, String documentId) {
    return MensajeModel(
      id: documentId,
      remitenteId: json['remitente_id'] ?? '',
      texto: json['texto'] ?? '',
      enviadoEn: DateTime.parse(json['enviado_en']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'remitente_id': remitenteId,
      'texto': texto,
      'enviado_en': enviadoEn.toIso8601String(),
    };
  }
}
