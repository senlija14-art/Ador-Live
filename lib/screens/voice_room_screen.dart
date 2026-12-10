
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:zego_uikit_prebuilt_live_audio_room/zego_uikit_prebuilt_live_audio_room.dart';

import '../app_theme.dart';
import '../services/auth_service.dart';
import '../services/room_service.dart';

class VoiceRoomScreen extends StatefulWidget {
  final String roomId;

  const VoiceRoomScreen({
    super.key,
    required this.roomId,
  });

  @override
  State<VoiceRoomScreen> createState() => _VoiceRoomScreenState();
}

class _VoiceRoomScreenState extends State<VoiceRoomScreen> {
  bool _leftRoom = false;

  static const int zegoAppId = 332955563;

  Future<void> _leaveRoom() async {
    if (_leftRoom) return;

    _leftRoom = true;

    final user = AuthService.currentUser;

    if (user != null) {
      try {
        await RoomService.leaveRoom(
          roomId: widget.roomId,
          userId: user.uid,
        );
      } catch (_) {}
    }

    if (mounted) {
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = AuthService.currentUser;

    if (user == null) {
      return const Scaffold(
        body: Center(
          child: Text('প্রথমে লগইন করুন।'),
        ),
      );
    }

    return StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
      stream: RoomService.watchRoom(widget.roomId),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return const Scaffold(
            body: Center(
              child: Text('রুমের তথ্য পাওয়া যায়নি।'),
            ),
          );
        }

        if (!snapshot.hasData) {
          return const Scaffold(
            body: Center(
              child: CircularProgressIndicator(),
            ),
          );
        }

        final roomData = snapshot.data!.data();

        if (roomData == null || roomData['isLive'] != true) {
          return const Scaffold(
            body: Center(
              child: Text('এই রুমটি এখন বন্ধ।'),
            ),
          );
        }

        final bool isHost = roomData['hostId'] == user.uid;

        final config = isHost
            ? ZegoUIKitPrebuiltLiveAudioRoomConfig.host()
            : ZegoUIKitPrebuiltLiveAudioRoomConfig.audience();

        config.turnOnMicrophoneWhenJoining = isHost;
        config.useSpeakerWhenJoining = true;

        return PopScope(
          canPop: false,
          onPopInvokedWithResult: (didPop, result) {
            if (!didPop) {
              _leaveRoom();
            }
          },
          child: ZegoUIKitPrebuiltLiveAudioRoom(
            appID: zegoAppId,
            appSign: const String.fromEnvironment('ZEGO_APP_SIGN'),
            userID: user.uid,
            userName: user.displayName ?? 'Ador User',
            roomID: widget.roomId,
            config: config,
          ),
        );
      },
    );
  }
}
