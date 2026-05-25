import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';
import '../models/publicacion_model.dart';
import '../services/database_service.dart';

class ListingsProvider with ChangeNotifier {
  final DatabaseService _dbService = DatabaseService();

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  Future<void> createListing({
    required String vendedorId,
    required String tipo,
    required String titulo,
    required String descripcion,
    required double precio,
    required List<String> imagenes, // <--- Ahora recibe URLs directamente
  }) async {
    _isLoading = true;
    notifyListeners();

    try {
      final newListing = PublicacionModel(
        id: const Uuid().v4(),
        vendedorId: vendedorId,
        tipo: tipo,
        titulo: titulo,
        descripcion: descripcion,
        precio: precio,
        imagenes: imagenes,
        fecha: DateTime.now(), // <--- CORREGIDO: Renombrado a 'fecha'
      );

      await _dbService.createPublicacion(newListing);
    } catch (e) {
      _isLoading = false;
      notifyListeners();
      rethrow;
    }

    _isLoading = false;
    notifyListeners();
  }
}
