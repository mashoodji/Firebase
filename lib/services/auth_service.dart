import 'package:firebase_auth/firebase_auth.dart';

/// Service class to encapsulate all Firebase Authentication logic.
/// This isolates the UI and State Management from direct Firebase calls,
/// keeping the business logic clean and testable.
class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;

  /// Stream to listen to the user authentication state changes (login, logout).
  Stream<User?> get authStateChanges => _auth.authStateChanges();

  /// Gets the currently authenticated user, if any.
  User? get currentUser => _auth.currentUser;

  /// Sign in a user with email and password.
  /// Throws user-friendly messages for standard Firebase Auth errors.
  Future<User?> signInWithEmail(String email, String password) async {
    try {
      final UserCredential credential = await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      return credential.user;
    } on FirebaseAuthException catch (e) {
      throw _handleAuthException(e);
    } catch (e) {
      throw 'An unexpected error occurred. Please try again.';
    }
  }

  /// Sign up a new user with email and password.
  /// Throws user-friendly messages for standard Firebase Auth errors.
  Future<User?> signUpWithEmail(String email, String password) async {
    try {
      final UserCredential credential = await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      return credential.user;
    } on FirebaseAuthException catch (e) {
      throw _handleAuthException(e);
    } catch (e) {
      throw 'An unexpected error occurred. Please try again.';
    }
  }

  /// Sign out the current user.
  Future<void> signOut() async {
    try {
      await _auth.signOut();
    } catch (e) {
      throw 'Failed to sign out. Please try again.';
    }
  }

  /// Helper method to translate Firebase Auth codes to clean, user-friendly messages.
  String _handleAuthException(FirebaseAuthException e) {
    switch (e.code) {
      case 'invalid-email':
        return 'The email address is not formatted correctly.';
      case 'user-disabled':
        return 'This account has been disabled. Please contact support.';
      case 'user-not-found':
        return 'No account found with this email.';
      case 'wrong-password':
        return 'Incorrect password. Please try again.';
      case 'email-already-in-use':
        return 'An account already exists with this email address.';
      case 'weak-password':
        return 'The password is too weak. Use a stronger password (at least 6 characters).';
      case 'operation-not-allowed':
        return 'Email/Password sign-in is not enabled. Please contact support.';
      case 'invalid-credential':
        return 'Invalid email or password. Please try again.';
      default:
        // Return raw message or default error if code is unrecognized
        return e.message ?? 'Authentication failed. Please try again.';
    }
  }
}
