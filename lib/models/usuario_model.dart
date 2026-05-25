class UsuarioModel {
  final String id;
  final String nombre;
  final String email;
  final String? telefono;
  final String rol;
  final bool activo;
  final bool verificado;
  final String? direccion;
  final String? metodoPago;
  final String? fotoUrl; // <--- NUEVO: Para la imagen de perfil

  // Datos exclusivos de vendedor
  final String? tipoVendedor;
  final String? nombreNegocio;
  final String? rfc;

  UsuarioModel({
    required this.id,
    required this.nombre,
    required this.email,
    this.telefono,
    this.rol = 'comprador',
    this.activo = true,
    this.verificado = false,
    this.tipoVendedor,
    this.nombreNegocio,
    this.rfc,
    this.direccion,
    this.metodoPago,
    this.fotoUrl, // <--- NUEVO
  });

  factory UsuarioModel.fromJson(Map<String, dynamic> json, String documentId) {
    return UsuarioModel(
      id: documentId,
      nombre: json['nombre'] ?? 'Sin Nombre',
      email: json['email'] ?? '',
      telefono: json['telefono'],
      rol: json['rol'] ?? 'comprador',
      activo: json['activo'] ?? true,
      verificado: json['verificado'] ?? false,
      tipoVendedor: json['tipoVendedor'],
      nombreNegocio: json['nombreNegocio'],
      rfc: json['rfc'],
      direccion: json[
          'direccion'], // <--- CORREGIDO: Ahora sí lee la dirección de la base de datos
      metodoPago:
          json['metodoPago'], // <--- CORREGIDO: Ahora sí lee el método de pago
      fotoUrl: json['fotoUrl'], // <--- NUEVO
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'nombre': nombre,
      'email': email,
      'telefono': telefono,
      'rol': rol,
      'activo': activo,
      'verificado': verificado,
      'tipoVendedor': tipoVendedor,
      'nombreNegocio': nombreNegocio,
      'rfc': rfc,
      'actualizado_en': DateTime.now().toIso8601String(),
      'direccion': direccion,
      'metodoPago': metodoPago,
      'fotoUrl': fotoUrl, // <--- NUEVO
    };
  }
}
