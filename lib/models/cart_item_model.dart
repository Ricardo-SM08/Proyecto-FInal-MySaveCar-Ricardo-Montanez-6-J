import 'publicacion_model.dart';

class CartItemModel {
  final PublicacionModel publicacion;
  int cantidad;

  CartItemModel({
    required this.publicacion,
    this.cantidad = 1,
  });

  // NUEVO: Método para convertir el ítem a JSON y guardarlo en Firestore
  Map<String, dynamic> toOrderItemJson() {
    return {
      'publicacion_id': publicacion.id,
      'vendedor_id': publicacion.vendedorId,
      'titulo': publicacion.titulo,
      'cantidad': cantidad,
      'precio_unitario': publicacion.precio,
      'precio_total': publicacion.precio * cantidad,
    };
  }
}
