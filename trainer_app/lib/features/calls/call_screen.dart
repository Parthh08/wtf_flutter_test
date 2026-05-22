import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hmssdk_flutter/hmssdk_flutter.dart';
import 'package:shared/shared.dart';

class CallScreen extends ConsumerStatefulWidget {
  final String roomId;
  const CallScreen({Key? key, required this.roomId}) : super(key: key);

  @override
  ConsumerState<CallScreen> createState() => _CallScreenState();
}

class _CallScreenState extends ConsumerState<CallScreen> implements HMSUpdateListener {
  bool _isAudioMuted = false;
  bool _isVideoMuted = false;

  @override
  void onHMSError({required HMSException error}) {
    // Handle errors if needed
  }


  @override
  void initState() {
    super.initState();
    final hms = ref.read(hmsServiceProvider);
    hms.hmsSDK.addUpdateListener(listener: this);
    hms.joinRoom(widget.roomId, 'trainer'); // Role trainer
  }

  @override
  void dispose() {
    ref.read(hmsServiceProvider).hmsSDK.removeUpdateListener(listener: this);
    super.dispose();
  }

  void _endCall() {
    ref.read(hmsServiceProvider).leaveRoom();
    
    // Auto write SessionLog
    final ws = ref.read(webSocketServiceProvider);
    ws.send('save_session_log', SessionLog(
      memberId: 'u_dk',
      trainerId: 'u_aarav',
      startedAt: DateTime.now().subtract(const Duration(minutes: 30)),
      endedAt: DateTime.now(),
      durationSec: 1800,
    ).toJson());
    
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: const Center(child: Text('Video Grid Placeholder', style: TextStyle(color: Colors.white))),
            ),
            _buildControls(),
          ],
        ),
      ),
    );
  }

  Widget _buildControls() {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 24),
      color: Colors.black87,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          IconButton(
            icon: Icon(_isAudioMuted ? Icons.mic_off : Icons.mic, color: Colors.white),
            onPressed: () {
              setState(() => _isAudioMuted = !_isAudioMuted);
              ref.read(hmsServiceProvider).toggleAudio(_isAudioMuted);
            },
          ),
          IconButton(
            icon: Icon(_isVideoMuted ? Icons.videocam_off : Icons.videocam, color: Colors.white),
            onPressed: () {
              setState(() => _isVideoMuted = !_isVideoMuted);
              ref.read(hmsServiceProvider).toggleVideo(_isVideoMuted);
            },
          ),
          IconButton(
            icon: const Icon(Icons.flip_camera_ios, color: Colors.white),
            onPressed: () => ref.read(hmsServiceProvider).switchCamera(),
          ),
          CircleAvatar(
            backgroundColor: Colors.red,
            child: IconButton(
              icon: const Icon(Icons.call_end, color: Colors.white),
              onPressed: _endCall,
            ),
          )
        ],
      ),
    );
  }

  @override void onJoin({required HMSRoom room}) {}
  @override void onMessage({required HMSMessage message}) {}
  @override void onPeerUpdate({required HMSPeer peer, required HMSPeerUpdate update}) {}
  @override void onRoomUpdate({required HMSRoom room, required HMSRoomUpdate update}) {}
  @override void onTrackUpdate({required HMSTrack track, required HMSTrackUpdate trackUpdate, required HMSPeer peer}) {}
  @override void onError({required HMSException error}) {}
  @override void onUpdateSpeakers({required List<HMSSpeaker> updateSpeakers}) {}
  @override void onReconnecting() {}
  @override void onReconnected() {}
  @override void onRoleChangeRequest({required HMSRoleChangeRequest roleChangeRequest}) {}
  @override void onChangeTrackStateRequest({required HMSTrackChangeRequest hmsTrackChangeRequest}) {}
  @override void onRemovedFromRoom({required HMSPeerRemovedFromPeer hmsPeerRemovedFromPeer}) {}
  @override void onAudioDeviceChanged({HMSAudioDevice? currentAudioDevice, List<HMSAudioDevice>? availableAudioDevice}) {}
  @override void onSessionStoreAvailable({HMSSessionStore? hmsSessionStore}) {}
  @override void onPeerListUpdate({required List<HMSPeer> addedPeers, required List<HMSPeer> removedPeers}) {}
}
