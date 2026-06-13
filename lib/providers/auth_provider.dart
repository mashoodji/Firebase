import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../services/auth_service.dart';

/// Provider class that handles Authentication state for the UI.
/// Implements ChangeNotifier to notify UI screens about changes in loading,
/// authentication errors, or the current user state.
class AuthProvider with ChangeNotifier {
  final AuthService _authService = AuthService();

  bool _isLoading = false;
  String? _errorMessage;

  /// Exposes the loading state to the UI to show indicators.
  bool get isLoading => _isLoading;

  /// Exposes any current error messages to show in dialogs or SnackBars.
  String? get errorMessage => _errorMessage;

  /// Exposes the current authenticated user.
  User? get currentUser => _authService.currentUser;

  /// Stream to listen to Authentication state changes.
  Stream<User?> get authStateChanges => _authService.authStateChanges;

  /// Update loading state and notify listeners.
  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }

  /// Update error message and notify listeners.
  void _setError(String? message) {
    _errorMessage = message;
    notifyListeners();
  }

  /// Clears any cached error message.
  void clearError() {
    if (_errorMessage != null) {
      _errorMessage = null;
      notifyListeners();
    }
  }

  /// Login user using AuthService.
  /// Returns [true] if login is successful, [false] otherwise.
  Future<bool> login(String email, String password) async {
    _setLoading(true);
    _setError(null);
    try {
      await _authService.signInWithEmail(email, password);
      _setLoading(false);
      return true;
    } catch (e) {
      _setError(e.toString());
      _setLoading(false);
      return false;
    }
  }

  /// Register user using AuthService.
  /// Returns [true] if signup is successful, [false] otherwise.
  Future<bool> signup(String email, String password) async {
    _setLoading(true);
    _setError(null);
    try {
      await _authService.signUpWithEmail(email, password);
      _setLoading(false);
      return true;
    } catch (e) {
      _setError(e.toString());
      _setLoading(false);
      return false;
    }
  }

  /// Sign out the current user.
  Future<void> logout() async {
    _setLoading(true);
    _setError(null);
    try {
      await _authService.signOut();
    } catch (e) {
      _setError(e.toString());
    } finally {
      _setLoading(false);
    }
  }
}
