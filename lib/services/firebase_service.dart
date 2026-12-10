

import 'package:cloud_firestore/cloud_firestore.dart';

class FirebaseService {
  static final FirebaseFirestore _firestore =
      FirebaseFirestore.instance;

  // Create or update a user profile
  static Future<void> saveUserProfile({
    required String userId,
    required String userName,
  }) async {
    await _firestore.collection('users').doc(userId).set({
      'userId': userId,
      'userName': userName,
      'coins': 0,
      'level': 1,
      'createdAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  // Get a user profile
  static Future<DocumentSnapshot<Map<String, dynamic>>> getUserProfile(
    String userId,
  ) async {
    return await _firestore.collection('users').doc(userId).get();
  }

  // Create a live room record
  static Future<void> createRoom({
    required String roomId,
    required String roomName,
    required String hostId,
    required String hostName,
  }) async {
    await _firestore.collection('rooms').doc(roomId).set({
      'roomId': roomId,
      'roomName': roomName,
      'hostId': hostId,
      'hostName': hostName,
      'isLive': true,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  // Get live rooms
  static Stream<QuerySnapshot<Map<String, dynamic>>> getLiveRooms() {
    return _firestore
        .collection('rooms')
        .where('isLive', isEqualTo: true)
        .snapshots();
  }

  // Close a room
  static Future<void> closeRoom(String roomId) async {
    await _firestore.collection('rooms').doc(roomId).update({
      'isLive': false,
    });
  }

  // Send a room chat message
  static Future<void> sendRoomMessage({
    required String roomId,
    required String userId,
    required String userName,
    required String message,
  }) async {
    await _firestore
        .collection('rooms')
        .doc(roomId)
        .collection('messages')
        .add({
      'userId': userId,
      'userName': userName,
      'message': message,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  // Listen to room chat messages
  static Stream<QuerySnapshot<Map<String, dynamic>>> getRoomMessages(
    String roomId,
  ) {
    return _firestore
        .collection('rooms')
        .doc(roomId)
        .collection('messages')
        .orderBy('createdAt')
        .snapshots();
  }
}
