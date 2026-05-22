import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hmssdk_flutter/hmssdk_flutter.dart';
import 'package:http/http.dart' as http;
import 'auth_service.dart';

final hmsServiceProvider = Provider((ref) => HmsService(ref));

class HmsService implements HMSUpdateListener, HMSActionResultListener {
  late HMSSDK hmsSDK;
  final Ref ref;

  
  @override
  void onHMSError({required HMSException error}) {
    // Handle errors if needed
  }


  HmsService(this.ref) {
    hmsSDK = HMSSDK();
    hmsSDK.build();
    hmsSDK.addUpdateListener(listener: this);
  }

  Future<String?> fetchToken(String roomId, String role) async {
    final user = ref.read(authStateProvider);
    if (user == null) return null;

    final String host = Platform.isAndroid ? '10.0.2.2' : 'localhost';
    final url = Uri.parse('http://$host:3000/token?userId=${user.id}&role=$role&roomId=$roomId');
    
    try {
      final response = await http.get(url);
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return data['token'];
      }
    } catch (e) {
      if (kDebugMode) {
        print('Error fetching HMS token: $e');
      }
    }
    return null;
  }

  Future<void> joinRoom(String roomId, String role) async {
    final token = await fetchToken(roomId, role);
    if (token == null) return;
    
    final user = ref.read(authStateProvider);
    final config = HMSConfig(
      authToken: token,
      userName: user!.name,
    );
    hmsSDK.join(config: config);
  }

  void leaveRoom() {
    hmsSDK.leave(hmsActionResultListener: this);
  }

  void toggleAudio(bool isMute) {
    hmsSDK.toggleMicMuteState();
  }

  void toggleVideo(bool isMute) {
    hmsSDK.toggleCameraMuteState();
  }

  void switchCamera() {
    hmsSDK.switchCamera(hmsActionResultListener: this);
  }

  // HMSUpdateListener implementation
  @override
  void onJoin({required HMSRoom room}) {
    if (kDebugMode) {
      print('Joined Room: ${room.id}');
    }
  }

  @override
  void onMessage({required HMSMessage message}) {}
  @override
  void onPeerUpdate({required HMSPeer peer, required HMSPeerUpdate update}) {}
  @override
  void onRoomUpdate({required HMSRoom room, required HMSRoomUpdate update}) {}
  @override
  void onTrackUpdate({required HMSTrack track, required HMSTrackUpdate trackUpdate, required HMSPeer peer}) {}
  void onError({required HMSException error}) {
    if (kDebugMode) {
      print('HMS Error: ${error.message}');
    }
  }
  @override
  void onUpdateSpeakers({required List<HMSSpeaker> updateSpeakers}) {}
  @override
  void onReconnecting() {}
  @override
  void onReconnected() {}
  @override
  void onRoleChangeRequest({required HMSRoleChangeRequest roleChangeRequest}) {}
  @override
  void onChangeTrackStateRequest({required HMSTrackChangeRequest hmsTrackChangeRequest}) {}
  @override
  void onRemovedFromRoom({required HMSPeerRemovedFromPeer hmsPeerRemovedFromPeer}) {}
  @override
  void onAudioDeviceChanged({HMSAudioDevice? currentAudioDevice, List<HMSAudioDevice>? availableAudioDevice}) {}
  @override
  void onSessionStoreAvailable({HMSSessionStore? hmsSessionStore}) {}
  @override
  void onPeerListUpdate({required List<HMSPeer> addedPeers, required List<HMSPeer> removedPeers}) {}

  // HMSActionResultListener
  @override
  void onSuccess({HMSActionResultListenerMethod methodType = HMSActionResultListenerMethod.unknown, Map<String, dynamic>? arguments}) {}
  
  @override
  void onException({HMSActionResultListenerMethod methodType = HMSActionResultListenerMethod.unknown, Map<String, dynamic>? arguments, required HMSException hmsException}) {}
}
