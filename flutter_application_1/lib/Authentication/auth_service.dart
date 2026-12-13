import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

//This Has been reused from my previous project (Hang out) which I have modified.
enum AuthRole { admin, artist }  // added an enum for user roles, admin and artist

class ArtistNotApprovedException implements Exception {
  const ArtistNotApprovedException();
}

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

    if (!await isApprovedArtist(user)) { // check if the user is an approved artist
      await _auth.signOut();
      throw const ArtistNotApprovedException();
    }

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

  Future<AuthRole?> resolveRole(User user) async {
    if (user.isAnonymous) return null;

    final token = await user.getIdTokenResult(true);
    if (token.claims?['admin'] == true) return AuthRole.admin; // check if the user is an admin
    if (await isApprovedArtist(user)) return AuthRole.artist;
    return null;
  }

  Future<bool> isAdmin({User? user}) async {
    final signedInUser = user ?? _auth.currentUser;
    if (signedInUser == null || signedInUser.isAnonymous) return false;

    final token = await signedInUser.getIdTokenResult(true);
    return token.claims?['admin'] == true;
  }

  Future<bool> isApprovedArtist(User user) async {
    final email = user.email;
    if (user.isAnonymous || email == null) return false;

    final approvedEmail = toEmail(email);
    final approval = await _db
        .collection('approved_artists')
        .doc(approvedEmail)
        .get();
    return approval.exists;
  }
}

String authErrorMessage(Object error) {
  if (error is ArtistNotApprovedException) {
    return 'This email is not approved for an artist account.';  //extra error message for unapproved artist accounts
  }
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
        return 'Authentication failed (${error.code}:${error.message}). Please try again.';
  }
  }
  if (error is FirebaseException) {
    return 'Could not reach the server. Please try again.';
  }
  return 'Something went wrong. Please try again.';
}