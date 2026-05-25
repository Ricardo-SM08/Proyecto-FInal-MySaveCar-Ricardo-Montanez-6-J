import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart'; // <--- AGREGADO PARA LEER ROLES
import '../services/database_service.dart';
import '../models/usuario_model.dart';

class AuthProvider with ChangeNotifier {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final DatabaseService _dbService = DatabaseService();

  User? _user;
  String? _rol; // <--- VARIABLE PARA GUARDAR EL ROL ACTUAL
  bool _isLoading = false;

  User? get user => _user;
  String? get rol => _rol; // <--- GETTER PARA USARLO EN LA UI
  bool get isAuthenticated => _user != null;
  bool get isLoading => _isLoading;

  AuthProvider() {
    _auth.authStateChanges().listen((User? user) async {
      _user = user;
      if (user != null) {
        // Si hay usuario, vamos a Firestore a leer su rol
        await _cargarRol(user.uid);
      } else {
        _rol = null; // Si cierra sesión, borramos el rol
      }
      notifyListeners();
    });
  }

  // MÉTODO INTERNO PARA BUSCAR EL ROL
  Future<void> _cargarRol(String uid) async {
    try {
      DocumentSnapshot doc = await FirebaseFirestore.instance
          .collection('usuarios')
          .doc(uid)
          .get();
      if (doc.exists && doc.data() != null) {
        final data = doc.data() as Map<String, dynamic>;
        _rol = data['rol'] ?? 'comprador';
      }
    } catch (e) {
      _rol = 'comprador'; // Rol por defecto si hay error de conexión
    }
  }

  // LOGIN NORMAL (Optimizado para no bloquear la UI)
  Future<void> signIn(String email, String password) async {
    // Ya no usamos _isLoading = true aquí porque usamos Optimistic UI en la pantalla
    await _auth.signInWithEmailAndPassword(email: email, password: password);
    // El listener de arriba (authStateChanges) se encargará de actualizar el estado y traer el rol
  }

  // REGISTRO PROFESIONAL (Auth + Firestore)
  Future<void> signUp(String email, String password, String nombre) async {
    _isLoading = true;
    notifyListeners();
    try {
      // 1. Creamos la credencial en Firebase Auth
      UserCredential cred = await _auth.createUserWithEmailAndPassword(
          email: email, password: password);

      if (cred.user != null) {
        // 2. Armamos el perfil completo usando el modelo UsuarioModel
        final nuevoUsuario = UsuarioModel(
          id: cred.user!.uid,
          nombre: nombre,
          email: email,
          rol: 'comprador', // Por defecto todos nacen como compradores
        );

        // 3. Lo guardamos en la colección "usuarios" de Firestore
        await _dbService.saveUser(nuevoUsuario.id, nuevoUsuario);
        // El rol se cargará automáticamente gracias al listener
      }
    } catch (e) {
      _isLoading = false;
      notifyListeners();
      rethrow;
    }
    _isLoading = false;
    notifyListeners();
  }

  // CERRAR SESIÓN
  Future<void> signOut() async {
    await _auth.signOut();
  }
}
