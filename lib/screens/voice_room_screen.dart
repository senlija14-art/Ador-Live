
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

  // Ador Live-এর ZEGOCLOUD App ID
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
      Navigator.pop(context);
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
        config: ZegoUIKitPrebuiltLiveAudioRoomConfig.host()
          ..turnOnMicrophoneWhenJoining = true
          ..turnOnCameraWhenJoining = false
          ..useSpeakerWhenJoining = true
          ..onLeaveConfirmation = (context) async {
            return true;
          },
      ),
    );
  }
}
