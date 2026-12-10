
import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/room_model.dart';

class FirebaseService {
  FirebaseService._();

  static final FirebaseService instance = FirebaseService._();

  final FirebaseFirestore _db = FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get _rooms =>
      _db.collection('rooms');

  // Create a new live room
  Future<String> createRoom({
    required String title,
    required String hostId,
    required String hostName,
    String country = 'Bangladesh',
    String category = 'General',
  }) async {
    final doc = _rooms.doc();

    final room = RoomModel(
      id: doc.id,
      title: title,
      hostId: hostId,
      hostName: hostName,
      country: country,
      category: category,
      memberCount: 1,
      isLive: true,
    );

    await doc.set({
      ...room.toMap(),
      'createdAt': FieldValue.serverTimestamp(),
    });

    return doc.id;
  }

  // Get all live rooms
  Stream<List<RoomModel>> liveRoomsStream() {
    return _rooms
        .where('isLive', isEqualTo: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs
          .map((doc) => RoomModel.fromMap(doc.id, doc.data()))
          .toList();
    });
  }

  // Get one room
  Future<RoomModel?> getRoom(String roomId) async {
    final doc = await _rooms.doc(roomId).get();

    if (!doc.exists || doc.data() == null) {
      return null;
    }

    return RoomModel.fromMap(doc.id, doc.data()!);
  }

  // Join a room
  Future<void> joinRoom(String roomId) async {
    await _rooms.doc(roomId).update({
      'memberCount': FieldValue.increment(1),
    });
  }

  // Leave a room
  Future<void> leaveRoom(String roomId) async {
    await _rooms.doc(roomId).update({
      'memberCount': FieldValue.increment(-1),
    });
  }

  // Close a room
  Future<void> closeRoom(String roomId) async {
    await _rooms.doc(roomId).update({
      'isLive': false,
      'closedAt': FieldValue.serverTimestamp(),
    });
  }

  // Send room chat message
  Future<void> sendMessage({
    required String roomId,
    required String userId,
    required String userName,
    required String message,
  }) async {
    final text = message.trim();

    if (text.isEmpty) return;

    await _rooms
        .doc(roomId)
        .collection('messages')
        .add({
      'userId': userId,
      'userName': userName,
      'message': text,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  // Listen to room messages
  Stream<QuerySnapshot<Map<String, dynamic>>> messagesStream(
    String roomId,
  ) {
    return _rooms
        .doc(roomId)
        .collection('messages')
        .orderBy('createdAt', descending: false)
        .snapshots();
  }
}
