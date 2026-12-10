
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class FirebaseService {
  FirebaseService._();

  static final FirebaseAuth auth = FirebaseAuth.instance;

  static final FirebaseFirestore firestore =
      FirebaseFirestore.instance;

  static CollectionReference<Map<String, dynamic>> get users =>
      firestore.collection('users');

  static CollectionReference<Map<String, dynamic>> get rooms =>
      firestore.collection('rooms');

  static DocumentReference<Map<String, dynamic>> userDocument(
    String uid,
  ) {
    return users.doc(uid);
  }

  static Future<void> saveUserProfile({
    required String uid,
    required String name,
    String? photoUrl,
  }) async {
    await userDocument(uid).set({
      'uid': uid,
      'name': name,
      'photoUrl': photoUrl,
      'updatedAt': FieldValue.serverTimestamp(),
      'createdAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  static Future<DocumentSnapshot<Map<String, dynamic>>> getUserProfile(
    String uid,
  ) {
    return userDocument(uid).get();
  }

  static Stream<User?> get authStateChanges {
    return auth.authStateChanges();
  }

  static User? get currentUser => auth.currentUser;
}
