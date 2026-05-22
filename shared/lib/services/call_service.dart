import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/models.dart';
import 'websocket_service.dart';

final callRequestsProvider = StateNotifierProvider<CallRequestNotifier, List<CallRequest>>((ref) {
  final ws = ref.watch(webSocketServiceProvider);
  return CallRequestNotifier(ws);
});

class CallRequestNotifier extends StateNotifier<List<CallRequest>> {
  final WebSocketService _ws;

  CallRequestNotifier(this._ws) : super([]) {
    _ws.messages.listen((event) {
      if (event['type'] == 'sync_response') {
        final List<dynamic> reqs = event['payload']['callRequests'];
        state = reqs.map((r) => CallRequest.fromJson(r)).toList();
      } else if (event['type'] == 'call_request_updated') {
        final req = CallRequest.fromJson(event['payload']);
        final idx = state.indexWhere((r) => r.id == req.id);
        if (idx >= 0) {
          state = [
            for (final r in state)
              if (r.id == req.id) req else r
          ];
        } else {
          state = [...state, req];
        }
      }
    });
  }

  void createRequest(CallRequest request) {
    _ws.send('create_call_request', request.toJson());
  }

  void updateRequestStatus(String requestId, String status) {
    _ws.send('update_call_request', {'id': requestId, 'status': status});
  }
}
