
import 'package:flutter/material.dart';
import 'package:zego_uikit_prebuilt_live_audio_room/zego_uikit_prebuilt_live_audio_room.dart';

class ZegoService {
  ZegoService._();

  static const int appID = int.fromEnvironment('ZEGO_APP_ID');
  static const String appSign = String.fromEnvironment('ZEGO_APP_SIGN');

  static Widget buildRoom({
    required String roomID,
    required String userID,
    required String userName,
    required bool isHost,
  }) {
    if (appID == 0 || appSign.isEmpty) {
      return const Scaffold(
        backgroundColor: Color(0xFF160D2B),
        body: Center(
          child: Text(
            'ZEGOCLOUD configuration is missing.',
            style: TextStyle(color: Colors.white),
            textAlign: TextAlign.center,
          ),
        ),
      );
    }

    return SafeArea(
      child: ZegoUIKitPrebuiltLiveAudioRoom(
        appID: appID,
        appSign: appSign,
        userID: userID,
        userName: userName,
        roomID: roomID,
        config: isHost
            ? ZegoUIKitPrebuiltLiveAudioRoomConfig.host()
            : ZegoUIKitPrebuiltLiveAudioRoomConfig.audience(),
      ),
    );
  }
}
