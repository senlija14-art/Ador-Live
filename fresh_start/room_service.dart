
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class RoomService {
  static final FirebaseFirestore _db = FirebaseFirestore.instance;

  static final CollectionReference<Map<String, dynamic>> _rooms =
      _db.collection('rooms');

  // সব Live Room দেখা
  static Stream<QuerySnapshot<Map<String, dynamic>>> watchLiveRooms() {
    return _rooms
        .where('isLive', isEqualTo: true)
        .snapshots();
  }

  // নতুন Room তৈরি
  static Future<String> createRoom(String title) async {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      throw Exception('প্রথমে Google দিয়ে Login করুন।');
    }

    final roomTitle = title.trim();

    if (roomTitle.isEmpty) {
      throw Exception('Room-এর নাম লিখুন।');
    }

    final room = await _rooms.add({
      'title': roomTitle,
      'hostId': user.uid,
      'hostName': user.displayName ?? 'Ador Host',
      'isLive': true,
      'members': [user.uid],
      'memberCount': 1,
      'createdAt': FieldValue.serverTimestamp(),
    });

    return room.id;
  }

  // Room-এ Join করা
  static Future<void> joinRoom(String roomId) async {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      throw Exception('প্রথমে Login করুন।');
    }

    final roomRef = _rooms.doc(roomId);

    await _db.runTransaction((transaction) async {
      final snapshot = await transaction.get(roomRef);

      if (!snapshot.exists) {
        throw Exception('Room পাওয়া যায়নি।');
      }

      final data = snapshot.data()!;

      if (data['isLive'] != true) {
        throw Exception('Room এখন বন্ধ আছে।');
      }

      final members = List<String>.from(data['members'] ?? []);

      if (members.contains(user.uid)) {
        return;
      }

      members.add(user.uid);

      transaction.update(roomRef, {
        'members': members,
        'memberCount': members.length,
      });
    });
  }

  // Room থেকে Leave করা
  static Future<void> leaveRoom(String roomId) async {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      throw Exception('Login পাওয়া যায়নি।');
    }

    final roomRef = _rooms.doc(roomId);

    await _db.runTransaction((transaction) async {
      final snapshot = await transaction.get(roomRef);

      if (!snapshot.exists) {
        return;
      }

      final data = snapshot.data()!;

      if (data['hostId'] == user.uid) {
        throw Exception('Host হিসেবে আগে Room বন্ধ করুন।');
      }

      if (data['isLive'] != true) {
        return;
      }

      final members = List<String>.from(data['members'] ?? []);

      if (!members.contains(user.uid)) {
        return;
      }

      members.remove(user.uid);

      transaction.update(roomRef, {
        'members': members,
        'memberCount': members.length,
      });
    });
  }

  // Host-এর Room বন্ধ করা
  static Future<void> closeRoom(String roomId) async {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      throw Exception('প্রথমে Login করুন।');
    }

    final roomRef = _rooms.doc(roomId);

    await _db.runTransaction((transaction) async {
      final snapshot = await transaction.get(roomRef);

      if (!snapshot.exists) {
        throw Exception('Room পাওয়া যায়নি।');
      }

      final data = snapshot.data()!;

      if (data['hostId'] != user.uid) {
        throw Exception('শুধু Host Room বন্ধ করতে পারবেন।');
      }

      transaction.update(roomRef, {
        'isLive': false,
      });
    });
  }
}
