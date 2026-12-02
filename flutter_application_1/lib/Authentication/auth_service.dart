import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

//This Has been reused from my previous project (Hang out) which I have modified.
class AuthService {
  final _auth = FirebaseAuth.instance;
  final _db = FirebaseFirestore.instance;

  static String toEmail(String email) => email.trim().toLowerCase();

  Stream<User?> get authState => _auth.authStateChanges();
  User? get currentUser => _auth.currentUser;

  Future<User> signInAsGuest() async {
    
    // keep the current user, whether a guest or a real account
    final current = _auth.currentUser;
    if (current != null) return current;
    final cred = await _auth.signInAnonymously();
    return cred.user!;
  }

  Future<User> signUp(String email, String password) async {
    final cred = await _auth.createUserWithEmailAndPassword(
      email: toEmail(email),

      // min 6 chars
      password: password, 
    );
    final user = cred.user!;
    try {
      await _db.collection('users').doc(user.uid).set({
        'email': toEmail(email),
        'createdAt': FieldValue.serverTimestamp(),
      });
    } catch (_) {
      try {
        await user.delete();
      } catch (_) {}
      rethrow;
    }
    return user;
  }

  Future<User> logIn(String email, String password) async {
    final cred = await _auth.signInWithEmailAndPassword(
      email: toEmail(email),
      password: password,
    );
    return cred.user!;
  }

  Future<void> logOut() => _auth.signOut();

  // true when the signed in user has the admin custom claim
  Future<bool> isAdmin() async {
    final user = _auth.currentUser;
    if (user == null || user.isAnonymous) {

      // temporary debug line, remove once the admin check is confirmed
      debugPrint('isAdmin: no real account (email: ${user?.email}, anonymous: ${user?.isAnonymous})');
      return false;
    }

    // true = refresh first
    final token = await user.getIdTokenResult(true);
    
    // temporary debug line, remove once the admin check is confirmed
    debugPrint('isAdmin: ${user.email} claims: ${token.claims}');
    return token.claims?['admin'] == true;
  }
}

String authErrorMessage(Object error) {
  if (error is FirebaseAuthException) {
    switch (error.code) {
      case 'email-already-in-use':
        return 'That email is already registered.';
      case 'weak-password':
        return 'That password is too weak. Use at least 6 characters.';
      case 'invalid-email':
        return 'Enter a valid email address.';
      case 'user-not-found':
      case 'wrong-password':
      case 'invalid-credential':
        return 'Incorrect email or password.';
      case 'user-disabled':
        return 'This account has been disabled.';
      case 'too-many-requests':
        return 'Too many attempts. Please wait a bit and try again.';
      case 'network-request-failed':
        return 'No internet connection. Check your network and try again.';
      case 'operation-not-allowed':
        return 'Email/password sign-in is not enabled for this project.';
      default:
        return 'Authentication failed. Please try again.';
    }
  }
  if (error is FirebaseException) {
    return 'Could not reach the server. Please try again.';
  }
  return 'Something went wrong. Please try again.';
}