
import 'package:cloud_firestore/cloud_firestore.dart';

import 'firebase_service.dart';

class RoomService {
  RoomService._();

  static final FirebaseFirestore _db =
      FirebaseService.firestore;

  static CollectionReference<Map<String, dynamic>> get _rooms =>
      _db.collection('rooms');

  static Stream<QuerySnapshot<Map<String, dynamic>>> watchLiveRooms() {
    return _rooms
        .where('isLive', isEqualTo: true)
        .orderBy('createdAt', descending: true)
        .snapshots();
  }

  static Future<String> createRoom({
    required String title,
    required String hostId,
    required String hostName,
  }) async {
    final DocumentReference<Map<String, dynamic>> room =
        _rooms.doc();

    await room.set({
      'roomId': room.id,
      'title': title.trim(),
      'hostId': hostId,
      'hostName': hostName,
      'isLive': true,
      'memberCount': 1,
      'members': [hostId],
      'createdAt': FieldValue.serverTimestamp(),
    });

    return room.id;
  }

  static Future<void> joinRoom({
    required String roomId,
    required String userId,
  }) async {
    final DocumentReference<Map<String, dynamic>> room =
        _rooms.doc(roomId);

    await _db.runTransaction((transaction) async {
      final snapshot = await transaction.get(room);

      if (!snapshot.exists) {
        throw Exception('রুম পাওয়া যায়নি।');
      }

      final data = snapshot.data()!;

      if (data['isLive'] != true) {
        throw Exception('এই রুমটি এখন বন্ধ।');
      }

      final List<dynamic> members =
          List<dynamic>.from(data['members'] ?? []);

      if (!members.contains(userId)) {
        members.add(userId);

        transaction.update(room, {
          'members': members,
          'memberCount': members.length,
        });
      }
    });
  }

  static Future<void> leaveRoom({
    required String roomId,
    required String userId,
  }) async {
    final DocumentReference<Map<String, dynamic>> room =
        _rooms.doc(roomId);

    await _db.runTransaction((transaction) async {
      final snapshot = await transaction.get(room);

      if (!snapshot.exists) return;

      final data = snapshot.data()!;

      final List<dynamic> members =
          List<dynamic>.from(data['members'] ?? []);

      members.remove(userId);

      transaction.update(room, {
        'members': members,
        'memberCount': members.length,
      });

      if (data['hostId'] == userId) {
        transaction.update(room, {
          'isLive': false,
        });
      }
    });
  }

  static Stream<DocumentSnapshot<Map<String, dynamic>>> watchRoom(
    String roomId,
  ) {
    return _rooms.doc(roomId).snapshots();
  }
}
