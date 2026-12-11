
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class RoomService {
  static final FirebaseFirestore _db = FirebaseFirestore.instance;

  static final CollectionReference<Map<String, dynamic>> _rooms =
      _db.collection('rooms');

  static User get _user {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      throw Exception('প্রথমে Google দিয়ে Login করুন।');
    }
    return user;
  }

  static String get _userName =>
      _user.displayName ?? 'Ador Member';

  // সব Live Room দেখা
  static Stream<QuerySnapshot<Map<String, dynamic>>> watchLiveRooms() {
    return _rooms.where('isLive', isEqualTo: true).snapshots();
  }

  // নতুন Room তৈরি
  static Future<String> createRoom(String title) async {
    final user = _user;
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
      'announcement': 'Welcome to Ador Live Family 💜',
      'createdAt': FieldValue.serverTimestamp(),
    });

    return room.id;
  }

  // Room-এ Join
  static Future<void> joinRoom(String roomId) async {
    final user = _user;
    final roomRef = _rooms.doc(roomId);

    await _db.runTransaction((transaction) async {
      final snapshot = await transaction.get(roomRef);

      if (!snapshot.exists) {
        throw Exception('Room পাওয়া যায়নি।');
      }

      final data = snapshot.data()!;

      if (data['isLive'] != true) {
        throw Exception('Room বন্ধ আছে।');
      }

      final members = List<String>.from(data['members'] ?? []);

      if (members.contains(user.uid)) return;

      members.add(user.uid);

      transaction.update(roomRef, {
        'members': members,
        'memberCount': members.length,
      });
    });
  }

  // Room থেকে Leave
  static Future<void> leaveRoom(String roomId) async {
    final user = _user;
    final roomRef = _rooms.doc(roomId);

    await _db.runTransaction((transaction) async {
      final snapshot = await transaction.get(roomRef);

      if (!snapshot.exists) return;

      final data = snapshot.data()!;

      if (data['hostId'] == user.uid) {
        throw Exception('Host হিসেবে আগে Room বন্ধ করুন।');
      }

      if (data['isLive'] != true) return;

      final members = List<String>.from(data['members'] ?? []);

      if (!members.contains(user.uid)) return;

      members.remove(user.uid);

      transaction.update(roomRef, {
        'members': members,
        'memberCount': members.length,
      });
    });

    await leaveSeat(roomId);
  }

  // Host Room বন্ধ করবে
  static Future<void> closeRoom(String roomId) async {
    final user = _user;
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

      transaction.update(roomRef, {'isLive': false});
    });
  }

  // ৩০টি মাইক্রোফোন সিটের তথ্য দেখা
  static Stream<QuerySnapshot<Map<String, dynamic>>> watchSeats(
    String roomId,
  ) {
    return _rooms
        .doc(roomId)
        .collection('seats')
        .snapshots();
  }

  // খালি সিটে বসা
  static Future<void> takeSeat(
    String roomId,
    int seatNumber,
  ) async {
    final user = _user;

    if (seatNumber < 1 || seatNumber > 30) {
      throw Exception('সিট নম্বর সঠিক নয়।');
    }

    final roomRef = _rooms.doc(roomId);
    final seatRef =
        roomRef.collection('seats').doc(seatNumber.toString());

    await _db.runTransaction((transaction) async {
      final roomSnapshot = await transaction.get(roomRef);
      final seatSnapshot = await transaction.get(seatRef);

      if (!roomSnapshot.exists ||
          roomSnapshot.data()?['isLive'] != true) {
        throw Exception('Room বন্ধ আছে।');
      }

      final members = List<String>.from(
        roomSnapshot.data()?['members'] ?? [],
      );

      if (!members.contains(user.uid)) {
        throw Exception('আগে Room-এ Join করুন।');
      }

      if (seatSnapshot.exists) {
        throw Exception('এই সিটে ইতিমধ্যে একজন বসেছেন।');
      }

      transaction.set(seatRef, {
        'seatNumber': seatNumber,
        'userId': user.uid,
        'userName': _userName,
        'photoUrl': user.photoURL ?? '',
        'micOn': false,
        'joinedAt': FieldValue.serverTimestamp(),
      });
    });
  }

  // নিজের সিট অথবা Host হিসেবে সিট খালি করা
  static Future<void> releaseSeat(
    String roomId,
    int seatNumber,
  ) async {
    final user = _user;
    final roomRef = _rooms.doc(roomId);
    final seatRef =
        roomRef.collection('seats').doc(seatNumber.toString());

    await _db.runTransaction((transaction) async {
      final roomSnapshot = await transaction.get(roomRef);
      final seatSnapshot = await transaction.get(seatRef);

      if (!seatSnapshot.exists) return;

      final hostId = roomSnapshot.data()?['hostId'];
      final ownerId = seatSnapshot.data()?['userId'];

      if (ownerId != user.uid && hostId != user.uid) {
        throw Exception('এই সিট খালি করার অনুমতি নেই।');
      }

      transaction.delete(seatRef);
    });
  }

  // নিজের মাইক্রোফোন চালু বা বন্ধ
  static Future<void> setSeatMic(
    String roomId,
    int seatNumber,
    bool micOn,
  ) async {
    final user = _user;
    final seatRef = _rooms
        .doc(roomId)
        .collection('seats')
        .doc(seatNumber.toString());

    await _db.runTransaction((transaction) async {
      final snapshot = await transaction.get(seatRef);

      if (!snapshot.exists) {
        throw Exception('আপনি কোনো সিটে বসেননি।');
      }

      if (snapshot.data()?['userId'] != user.uid) {
        throw Exception('শুধু নিজের মাইক নিয়ন্ত্রণ করতে পারবেন।');
      }

      transaction.update(seatRef, {'micOn': micOn});
    });
  }

  // রুমের মেসেজ দেখা
  static Stream<QuerySnapshot<Map<String, dynamic>>> watchMessages(
    String roomId,
  ) {
    return _rooms
        .doc(roomId)
        .collection('messages')
        .orderBy('createdAt')
        .limitToLast(100)
        .snapshots();
  }

  // Chat অথবা Hi মেসেজ পাঠানো
  static Future<void> sendMessage(
    String roomId,
    String message, {
    String type = 'message',
  }) async {
    final user = _user;
    final text = message.trim();

    if (text.isEmpty) return;

    final roomRef = _rooms.doc(roomId);
    final roomSnapshot = await roomRef.get();

    if (!roomSnapshot.exists ||
        roomSnapshot.data()?['isLive'] != true) {
      throw Exception('Room এখন বন্ধ।');
    }

    final members = List<String>.from(
      roomSnapshot.data()?['members'] ?? [],
    );

    if (!members.contains(user.uid)) {
      throw Exception('আপনি এই Room-এর সদস্য নন।');
    }

    await roomRef.collection('messages').add({
      'senderId': user.uid,
      'senderName': _userName,
      'photoUrl': user.photoURL ?? '',
      'text': text,
      'type': type,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  // Room Announcement পরিবর্তন
  static Future<void> updateAnnouncement(
    String roomId,
    String announcement,
  ) async {
    final user = _user;
    final roomRef = _rooms.doc(roomId);
    final snapshot = await roomRef.get();

    if (!snapshot.exists ||
        snapshot.data()?['hostId'] != user.uid) {
      throw Exception('শুধু Host ঘোষণা পরিবর্তন করতে পারবেন।');
    }

    await roomRef.update({
      'announcement': announcement.trim(),
    });
  }

  // সিট থেকে বের হওয়া
  static Future<void> leaveSeat(String roomId) async {
    final user = _user;
    final seats = await _rooms
        .doc(roomId)
        .collection('seats')
        .where('userId', isEqualTo: user.uid)
        .get();

    for (final seat in seats.docs) {
      await seat.reference.delete();
    }
  }
}
