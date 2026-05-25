import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/usuario_model.dart';
import '../models/publicacion_model.dart';
import '../models/orden_model.dart';
import '../models/mensaje_model.dart';
import '../models/oferta_model.dart';
import '../models/chat_model.dart';
import '../models/resena_model.dart';

class DatabaseService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // ---------------- USUARIOS ----------------
  Future<void> saveUser(String uid, UsuarioModel user) async {
    await _firestore.collection('usuarios').doc(uid).set(user.toJson());
  }

  Future<UsuarioModel?> getUser(String uid) async {
    try {
      DocumentSnapshot doc =
          await _firestore.collection('usuarios').doc(uid).get();
      if (doc.exists && doc.data() != null) {
        return UsuarioModel.fromJson(
            doc.data() as Map<String, dynamic>, doc.id);
      }
      return null;
    } catch (e) {
      throw Exception('Error al obtener el usuario: $e');
    }
  }

  // ---------------- PUBLICACIONES ----------------
  Future<void> createPublicacion(PublicacionModel publicacion) async {
    try {
      await _firestore
          .collection('publicaciones')
          .doc(publicacion.id)
          .set(publicacion.toJson());
    } catch (e) {
      throw Exception('Error al crear la publicación: $e');
    }
  }

  Stream<List<PublicacionModel>> getPublicacionesStream() {
    return _firestore
        .collection('publicaciones')
        .where('estado', isEqualTo: 'activa')
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) {
        return PublicacionModel.fromJson(doc.data(), doc.id);
      }).toList();
    });
  }

  // ---------------- ÓRDENES ----------------
  Future<void> createOrden(OrdenModel orden) async {
    try {
      await _firestore.collection('ordenes').doc(orden.id).set(orden.toJson());
    } catch (e) {
      throw Exception('Error al crear la orden: $e');
    }
  }

  // ---------------- CHAT Y MENSAJERÍA ----------------
  Future<String> createOrGetChat(
      String compradorId, String vendedorId, String publicacionId) async {
    String chatId = '${compradorId}_${vendedorId}_$publicacionId';
    DocumentSnapshot doc =
        await _firestore.collection('chats').doc(chatId).get();

    if (!doc.exists) {
      await _firestore.collection('chats').doc(chatId).set({
        'participantes': [compradorId, vendedorId],
        'publicacion_id': publicacionId,
        'ultimo_mensaje': 'Chat iniciado',
        'actualizado_en': DateTime.now().toIso8601String(),
      });
    }
    return chatId;
  }

  // ---------------- FAVORITOS ----------------

  // 1. Obtener los IDs de los favoritos del usuario
  Stream<List<String>> getFavoritosIdsStream(String userId) {
    return _firestore
        .collection('usuarios')
        .doc(userId)
        .collection('favoritos')
        .snapshots()
        .map((snapshot) => snapshot.docs.map((doc) => doc.id).toList());
  }

  // 2. Método Toggle Favoritos (Agregar/Quitar)
  Future<void> toggleFavorito(String uid, String publicacionId) async {
    final ref = _firestore
        .collection('usuarios')
        .doc(uid)
        .collection('favoritos')
        .doc(publicacionId);
    final doc = await ref.get();

    if (doc.exists) {
      await ref.delete();
    } else {
      await ref.set({'agregado_en': FieldValue.serverTimestamp()});
    }
  }

  // 3. Obtener una publicación por su ID
  Future<PublicacionModel?> getPublicacionById(String id) async {
    try {
      DocumentSnapshot doc =
          await _firestore.collection('publicaciones').doc(id).get();
      if (doc.exists && doc.data() != null) {
        return PublicacionModel.fromJson(
            doc.data() as Map<String, dynamic>, doc.id);
      }
      return null;
    } catch (e) {
      return null;
    }
  }

  Future<void> sendMessage(String chatId, MensajeModel mensaje) async {
    try {
      await _firestore
          .collection('chats')
          .doc(chatId)
          .collection('mensajes')
          .doc(mensaje.id)
          .set(mensaje.toJson());
      await _firestore.collection('chats').doc(chatId).update({
        'ultimo_mensaje': mensaje.texto,
        'actualizado_en': DateTime.now().toIso8601String(),
      });
    } catch (e) {
      throw Exception('Error al enviar mensaje: $e');
    }
  }

  Stream<List<MensajeModel>> getMessagesStream(String chatId) {
    return _firestore
        .collection('chats')
        .doc(chatId)
        .collection('mensajes')
        .orderBy('enviado_en', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => MensajeModel.fromJson(doc.data(), doc.id))
            .toList());
  }

  Stream<List<ChatModel>> getUserChatsStream(String userId) {
    return _firestore
        .collection('chats')
        .where('participantes', arrayContains: userId)
        .snapshots()
        .map((snapshot) {
      final chats = snapshot.docs
          .map((doc) => ChatModel.fromJson(doc.data(), doc.id))
          .toList();
      chats.sort((a, b) => b.actualizadoEn.compareTo(a.actualizadoEn));
      return chats;
    });
  }

  // ---------------- GESTIÓN DE VENDEDORES Y OFERTAS ----------------
  Future<void> upgradeToVendedor(
      String uid, Map<String, dynamic> datosVendedor) async {
    try {
      await _firestore.collection('usuarios').doc(uid).update({
        'rol': 'vendedor',
        'tipoVendedor': datosVendedor['tipoVendedor'],
        'nombreNegocio': datosVendedor['nombreNegocio'],
        'rfc': datosVendedor['rfc'],
        'telefono': datosVendedor['telefono'],
        'verificado': true,
      });
    } catch (e) {
      throw Exception('Error al registrarse como vendedor: $e');
    }
  }

  Stream<List<OfertaModel>> getVendedorOfertasStream(String vendedorId) {
    return _firestore
        .collection('ofertas')
        .where('vendedor_id', isEqualTo: vendedorId)
        .snapshots()
        .map((snapshot) {
      final ofertas = snapshot.docs
          .map((doc) => OfertaModel.fromJson(doc.data(), doc.id))
          .toList();
      ofertas.sort((a, b) => b.fecha.compareTo(a.fecha));
      return ofertas;
    });
  }

  Future<void> updateOfertaEstado(String ofertaId, String nuevoEstado) async {
    await _firestore
        .collection('ofertas')
        .doc(ofertaId)
        .update({'estado': nuevoEstado});
  }

  // ---------------- RESEÑAS ----------------
  Stream<List<ResenaModel>> getResenasStream(String publicacionId) {
    return _firestore
        .collection('resenas')
        .where('publicacion_id', isEqualTo: publicacionId)
        .orderBy('fecha', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) {
        final data = doc.data();
        return ResenaModel.fromJson(data, doc.id);
      }).toList();
    }).handleError((error) {
      print("Error en el stream de reseñas: $error");
      return <ResenaModel>[]; // Retorna lista vacía en caso de error para que no cargue infinito
    });
  }

  // En lib/services/database_service.dart
  Future<void> addResena(ResenaModel resena) async {
    try {
      await _firestore
          .collection('resenas')
          .doc(resena.id)
          .set(resena.toJson());
    } catch (e) {
      throw Exception('Error al publicar reseña: $e');
    }
  }

  Stream<List<OrdenModel>> getUserOrdersStream(String userId) {
    return _firestore
        .collection('ordenes')
        .where('compradorId', isEqualTo: userId)
        .snapshots()
        .map((snapshot) {
      final ordenes = snapshot.docs
          .map((doc) => OrdenModel.fromJson(doc.data(), doc.id))
          .toList();
      ordenes.sort((a, b) => b.fecha.compareTo(a.fecha));
      return ordenes;
    });
  }
  // --- OPERACIONES CRUD PARA EL ADMIN ---

  // Eliminar cualquier documento de cualquier colección
  Future<void> deleteDocument(String collectionPath, String documentId) async {
    await _firestore.collection(collectionPath).doc(documentId).delete();
  }

  // Actualizar cualquier documento de cualquier colección
  Future<void> updateDocument(String collectionPath, String documentId,
      Map<String, dynamic> data) async {
    await _firestore.collection(collectionPath).doc(documentId).update(data);
  }

  // Obtener streams genéricos para colecciones que aún no tienen modelo propio (resenas, ofertas, chats)
  Stream<List<Map<String, dynamic>>> getGenericCollectionStream(
      String collectionPath) {
    return _firestore.collection(collectionPath).snapshots().map((snapshot) {
      return snapshot.docs.map((doc) => {'id': doc.id, ...doc.data()}).toList();
    });
  }
  // --- CONSULTAS PARA EL PANEL DE ADMIN ---

  // 1. Obtener TODOS los usuarios
  Stream<List<UsuarioModel>> getAllUsersStream() {
    return _firestore.collection('usuarios').snapshots().map((snapshot) {
      return snapshot.docs
          .map((doc) => UsuarioModel.fromJson(doc.data(), doc.id))
          .toList();
    });
  }

  // 2. Obtener TODAS las órdenes (ventas) globales
  Stream<List<OrdenModel>> getAllOrdersStream() {
    return _firestore
        .collection('ordenes')
        .orderBy('fecha', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs
          .map((doc) => OrdenModel.fromJson(doc.data(), doc.id))
          .toList();
    });
  }
}
