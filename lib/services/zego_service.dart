
import 'package:flutter/material.dart';
import 'package:zego_uikit_prebuilt_live_audio_room/zego_uikit_prebuilt_live_audio_room.dart';

class ZegoService {
  // These values will be supplied through GitHub Actions.
  static const int appID = int.fromEnvironment('ZEGO_APP_ID');
  static const String appSign = String.fromEnvironment('ZEGO_APP_SIGN');

  static Widget buildRoom({
    required String roomID,
    required String userID,
    required String userName,
    required bool isHost,
  }) {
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

