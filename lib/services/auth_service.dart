
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';

import 'firebase_service.dart';

class AuthService {
  AuthService._();

  static final GoogleSignIn _googleSignIn = GoogleSignIn.instance;

  static final Future<void> _googleInitialization =
      _googleSignIn.initialize();

  static User? get currentUser => FirebaseService.currentUser;

  static Future<UserCredential> signInWithGoogle() async {
    await _googleInitialization;

    final GoogleSignInAccount googleUser =
        await _googleSignIn.authenticate();

    final String? idToken = googleUser.authentication.idToken;

    if (idToken == null) {
      throw Exception('Google ID Token পাওয়া যায়নি।');
    }

    final OAuthCredential credential =
        GoogleAuthProvider.credential(
      idToken: idToken,
    );

    final UserCredential result =
        await FirebaseService.auth.signInWithCredential(credential);

    final User? user = result.user;

    if (user == null) {
      throw Exception('Firebase Login সফল হয়নি।');
    }

    await FirebaseService.saveUserProfile(
      uid: user.uid,
      name: user.displayName ?? 'Ador User',
      photoUrl: user.photoURL,
    );

    return result;
  }

  static Future<void> signOut() async {
    await FirebaseService.auth.signOut();
    await _googleInitialization;
    await _googleSignIn.signOut();
  }
}
