import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

// Esponiamo il provider al resto dell'app
final authNotifierProvider = ChangeNotifierProvider<AuthNotifier>((ref) {
  return AuthNotifier();
});

class AuthNotifier extends ChangeNotifier {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  User? _user;
  String? _userRole;
  bool _isLoading = true;

  User? get user => _user;
  String? get userRole => _userRole;
  bool get isLoading => _isLoading;

  AuthNotifier() {
    _init();
  }

  // Ascolta i cambiamenti di stato di Firebase (login/logout)
  void _init() {
    _auth.authStateChanges().listen((User? user) async {
      _user = user;
      if (user != null) {
        await _fetchUserRole(user.uid);
      } else {
        _userRole = null;
      }
      _isLoading = false;
      notifyListeners(); // Questo fa scattare il GoRouter!
    });
  }

  // Recupera il ruolo dal database
  Future<void> _fetchUserRole(String uid) async {
    try {
      DocumentSnapshot doc = await _firestore.collection('users').doc(uid).get();
      if (doc.exists) {
        _userRole = doc.get('role');
      } else {
        _userRole = 'client'; // Fallback sicuro
      }
    } catch (e) {
      _userRole = 'client';
    }
  }

  // LOGICA DI LOGIN
  Future<void> login(String email, String password) async {
    await _auth.signInWithEmailAndPassword(email: email, password: password);
  }

  // LOGICA DI REGISTRAZIONE (Di default crea un 'client')
  Future<void> register(String email, String password, String name) async {
    UserCredential cred = await _auth.createUserWithEmailAndPassword(email: email, password: password);
    
    if (cred.user != null) {
      // Salva i dati base su Firestore
      await _firestore.collection('users').doc(cred.user!.uid).set({
        'name': name,
        'email': email,
        'role': 'client', // Nessuno può registrarsi come admin da solo!
        'createdAt': FieldValue.serverTimestamp(),
      });
    }
  }

  // LOGICA DI LOGOUT (L'Omega del nostro viaggio)
  Future<void> logout() async {
    await _auth.signOut();
  }
}