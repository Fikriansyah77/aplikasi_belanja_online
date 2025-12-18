import 'dart:async';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/user.dart';
import '../services/auth_service.dart';

class AuthProvider extends ChangeNotifier {
  final AuthService _authService = AuthService();
  StreamSubscription<User?>? _authSubscription;

  UserModel? _currentUser;
  bool _isLoading = false;
  String _errorMessage = '';

  // Getters
  UserModel? get currentUser => _currentUser;
  bool get isLoading => _isLoading;
  String get errorMessage => _errorMessage;
  bool get isLoggedIn => _currentUser != null;
  bool get isAdmin => _currentUser?.role == 'admin';
  bool get isClient => _currentUser?.role == 'client';

  // Constructor - check auth state saat app dibuka
  AuthProvider() {
    _checkAuthState();
  }

  // Check auth state
  void _checkAuthState() {
    _authSubscription =
        _authService.authStateChanges.listen((User? user) async {
      if (user != null) {
        _currentUser = await _authService.getUserData(user.uid);
        notifyListeners();
      } else {
        _currentUser = null;
        notifyListeners();
      }
    });
  }

  @override
  void dispose() {
    _authSubscription?.cancel();
    super.dispose();
  }

  // Register
  Future<bool> register({
    required String email,
    required String password,
    required String name,
    required String role,
  }) async {
    try {
      _isLoading = true;
      _errorMessage = '';
      notifyListeners();

      _currentUser = await _authService.register(
        email: email,
        password: password,
        name: name,
        role: role,
      );

      _isLoading = false;
      notifyListeners();
      return _currentUser != null;
    } on FirebaseAuthException catch (e) {
      _isLoading = false;
      _errorMessage = _getErrorMessage(e.code);
      notifyListeners();
      return false;
    } catch (e) {
      _isLoading = false;
      _errorMessage = _getErrorMessage(e.toString());
      notifyListeners();
      return false;
    }
  }

  // Login
  Future<bool> login(String email, String password) async {
    try {
      _isLoading = true;
      _errorMessage = '';
      notifyListeners();

      _currentUser = await _authService.login(email, password);

      _isLoading = false;
      notifyListeners();
      return _currentUser != null;
    } on FirebaseAuthException catch (e) {
      _isLoading = false;
      _errorMessage = _getErrorMessage(e.code);
      notifyListeners();
      return false;
    } catch (e) {
      _isLoading = false;
      _errorMessage = _getErrorMessage(e.toString());
      notifyListeners();
      return false;
    }
  }

  // Logout
  Future<void> logout() async {
    await _authService.logout();
    _currentUser = null;
    notifyListeners();
  }

  // Get pending users (untuk admin)
  Stream<List<UserModel>> getPendingUsers() {
    return _authService.getPendingUsers();
  }

  // Approve user
  Future<void> approveUser(String userId) async {
    await _authService.approveUser(userId);
  }

  // Clear error
  void clearError() {
    _errorMessage = '';
    notifyListeners();
  }

  // Helper untuk error message
  String _getErrorMessage(String error) {
    if (error.contains('user-not-found')) {
      return 'Email tidak terdaftar';
    } else if (error.contains('wrong-password')) {
      return 'Password salah';
    } else if (error.contains('email-already-in-use')) {
      return 'Email sudah digunakan';
    } else if (error.contains('weak-password')) {
      return 'Password terlalu lemah (min 6 karakter)';
    } else if (error.contains('invalid-email')) {
      return 'Format email tidak valid';
    } else if (error.contains('belum disetujui')) {
      return 'Akun Anda belum disetujui oleh admin';
    }
    return 'Terjadi kesalahan: $error';
  }
}
