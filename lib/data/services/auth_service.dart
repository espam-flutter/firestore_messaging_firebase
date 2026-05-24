import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

/// Autenticación con Firebase Auth (sesión anónima persistente).
class AuthService {
  AuthService({FirebaseAuth? auth}) : _auth = auth ?? FirebaseAuth.instance;

  final FirebaseAuth _auth;

  User? get currentUser => _auth.currentUser;

  Stream<User?> get authStateChanges => _auth.authStateChanges();

  /// Inicia sesión anónima si no hay usuario activo.
  Future<User> signInAnonymouslyIfNeeded() async {
    final existing = _auth.currentUser;
    if (existing != null) {
      debugPrint('Auth: sesión existente (${existing.uid})');
      return existing;
    }

    final credential = await _auth.signInAnonymously();
    final user = credential.user;
    if (user == null) {
      throw StateError('Firebase Auth no devolvió un usuario.');
    }

    debugPrint('Auth: sesión anónima creada (${user.uid})');
    return user;
  }

  /// Token JWT del usuario autenticado (sesión anónima).
  Future<String?> getIdToken() async {
    final user = _auth.currentUser;
    if (user == null) return null;
    return user.getIdToken();
  }
}
