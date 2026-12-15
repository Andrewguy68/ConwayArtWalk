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

    // every account gets a users document
    await _ensureUserDoc(user);

    // check if the user is an approved artist
    if (!await isApprovedArtist(user)) {
      // request the admins
      await requestArtistAccess(user);

      await _auth.signOut();
      throw const ArtistNotApprovedException();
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

    // makes sure older accounts get a users document too
    await _ensureUserDoc(user);

    if (await isAdmin(user: user)) return AuthRole.admin;
    if (await isApprovedArtist(user)) return AuthRole.artist;
    return null;
  }

  Future<bool> isAdmin({User? user}) async {
    final signedInUser = user ?? _auth.currentUser;
    if (signedInUser == null || signedInUser.isAnonymous) return false;

    // the users document is the source of truth
    try {
      final doc = await _db.collection('users').doc(signedInUser.uid).get();
      if (doc.data()?['isAdmin'] == true) return true;
    } catch (_) {}

    // the old admin claim still counts for now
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

  // leaves a pending request for admins to review, only if there isn't one yet
  Future<void> requestArtistAccess(User user) async {
    final email = user.email;
    if (user.isAnonymous || email == null) return;
    final id = toEmail(email);
    final ref = _db.collection('artist_requests').doc(id);
    try {
      final existing = await ref.get();
      if (existing.exists) return; // already pending, approved or denied
      await ref.set({
        'email': id,
        'requestedAt': FieldValue.serverTimestamp(),
        'status': 'pending',
      });
    } catch (_) {
      // failing to leave a request shouldn't break sign up or login
    }
  }

  // every account gets a users document, so an admin can flip isAdmin on it
  Future<void> _ensureUserDoc(User user) async {
    final email = user.email;
    if (user.isAnonymous || email == null) return;
    final ref = _db.collection('users').doc(user.uid);
    try {
      final existing = await ref.get();
      if (existing.exists) return;
      await ref.set({
        'email': toEmail(email),
        'createdAt': FieldValue.serverTimestamp(),
        'isAdmin': false,
      });
    } catch (_) {
      // not being able to write it shouldn't block sign up or login
    }
  }
}

String authErrorMessage(Object error) {
  if (error is ArtistNotApprovedException) {
    return 'Your request was sent. An admin needs to approve this email before you can log in.';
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
        // the phone couldn't verify Google's certificate, usually a network that filters secure traffic
        if (error.message?.contains('CertPathValidatorException') == true) {
          return 'Your network is blocking a secure connection. Try mobile data or a different Wi-Fi network.';
        }
        return 'Authentication failed. Please try again.';
    }
  }
  if (error is FirebaseException) {
    return 'Could not reach the server. Please try again.';
  }
  return 'Something went wrong. Please try again.';
}