import 'package:flutter/material.dart';
import '../models/cart_item_model.dart';
import '../models/publicacion_model.dart';
import '../models/orden_model.dart';
import '../services/database_service.dart';

class CartProvider with ChangeNotifier {
  final Map<String, CartItemModel> _items = {};

  final DatabaseService _dbService = DatabaseService();
  bool _isProcessing = false;

  Map<String, CartItemModel> get items => _items;
  int get itemCount => _items.length;
  bool get isProcessing => _isProcessing;

  double get totalAmount {
    var total = 0.0;
    _items.forEach((key, cartItem) {
      total += cartItem.publicacion.precio * cartItem.cantidad;
    });
    return total;
  }

  void addItem(PublicacionModel pub) {
    if (_items.containsKey(pub.id)) {
      _items.update(
        pub.id,
        (existingItem) => CartItemModel(
          publicacion: existingItem.publicacion,
          cantidad: existingItem.cantidad + 1,
        ),
      );
    } else {
      _items.putIfAbsent(pub.id, () => CartItemModel(publicacion: pub));
    }
    notifyListeners();
  }

  void decrementItem(String id) {
    if (!_items.containsKey(id)) return;

    if (_items[id]!.cantidad > 1) {
      _items.update(
        id,
        (existingItem) => CartItemModel(
          publicacion: existingItem.publicacion,
          cantidad: existingItem.cantidad - 1,
        ),
      );
    } else {
      _items.remove(id);
    }
    notifyListeners();
  }

  void clear() {
    _items.clear();
    notifyListeners();
  }

  // ---------------- LÓGICA DE CHECKOUT DEL CARRITO ----------------
  // Ahora pedimos la dirección y el método de pago al momento de llamar la función
  Future<void> checkout(
      String compradorId, String direccionEnvio, String metodoPago) async {
    if (_items.isEmpty) return;

    _isProcessing = true;
    notifyListeners();

    try {
      // 1. Extraemos los títulos de TODOS los artículos en el carrito
      final titulosArticulos =
          _items.values.map((item) => item.publicacion.titulo).toList();

      // 2. Tomamos el vendedor del primer artículo (Simplificación para el modelo actual)
      final vendedorPrincipal = _items.values.first.publicacion.vendedorId;

      // 3. Armamos la orden
      final nuevaOrden = OrdenModel(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        compradorId: compradorId,
        vendedorId: vendedorPrincipal,
        total:
            totalAmount, // Usamos el getter totalAmount que ya calcula todo el carrito
        fecha: DateTime.now(),
        fechaEntrega: DateTime.now().add(const Duration(days: 3)),
        articulos: titulosArticulos, // Pasamos la lista de todos los títulos
        direccionEnvio: direccionEnvio,
        metodoPago: metodoPago,
      );

      // 4. Guardamos en Firestore
      await _dbService.createOrden(nuevaOrden);

      // 5. Vaciamos el carrito si todo salió bien
      clear();
    } catch (e) {
      _isProcessing = false;
      notifyListeners();
      rethrow;
    }

    _isProcessing = false;
    notifyListeners();
  }
}
