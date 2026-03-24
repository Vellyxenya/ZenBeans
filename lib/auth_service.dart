import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // Stream of auth state changes
  Stream<User?> get authStateChanges => _auth.authStateChanges();

  // Anonymous Sign in
  Future<UserCredential?> signInAnonymously() async {
    try {
      return await _auth.signInAnonymously();
    } catch (e) {
      debugPrint("Error signing in anonymously: $e");
      return null;
    }
  }

  // Google Sign in (Placeholder)
  Future<UserCredential?> signInWithGoogle() async {
    try {
      // NOTE: Setup GoogleSignIn plugin and configuration before using this in production
      throw UnimplementedError("Google Sign-In requires google_sign_in package and Firebase configuration.");
    } catch (e) {
      debugPrint("Error signing in with Google: $e");
      return null;
    }
  }

  // Sign out
  Future<void> signOut() async {
    await _auth.signOut();
  }
}
