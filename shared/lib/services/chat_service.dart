import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/models.dart';
import 'websocket_service.dart';

final chatMessagesProvider = StateNotifierProvider<ChatNotifier, List<Message>>((ref) {
  final ws = ref.watch(webSocketServiceProvider);
  return ChatNotifier(ws, ref);
});

final typingIndicatorProvider = StateProvider<Map<String, bool>>((ref) => {});

class ChatNotifier extends StateNotifier<List<Message>> {
  final WebSocketService _ws;
  final Ref ref;

  ChatNotifier(this._ws, this.ref) : super([]) {
    _ws.messages.listen((event) {
      if (event['type'] == 'sync_response') {
        final List<dynamic> msgs = event['payload']['messages'];
        state = msgs.map((m) => Message.fromJson(m)).toList();
      } else if (event['type'] == 'new_message') {
        final msg = Message.fromJson(event['payload']);
        // If the message is already in state (optimistic), replace it
        if (!state.any((m) => m.id == msg.id)) {
          state = [...state, msg];
        }
      } else if (event['type'] == 'message_read') {
        final msg = Message.fromJson(event['payload']);
        state = [
          for (final m in state)
            if (m.id == msg.id) msg else m
        ];
      } else if (event['type'] == 'typing') {
        final payload = event['payload'];
        // Show typing indicator
        final typingMap = ref.read(typingIndicatorProvider);
        ref.read(typingIndicatorProvider.notifier).state = {
          ...typingMap,
          payload['userId']: true
        };
        // Auto-hide after 2 seconds
        Future.delayed(const Duration(seconds: 2), () {
          final currentMap = ref.read(typingIndicatorProvider);
          ref.read(typingIndicatorProvider.notifier).state = {
            ...currentMap,
            payload['userId']: false
          };
        });
      }
    });
  }

  void sendMessage(Message message) {
    // Optimistic UI update
    if (!state.any((m) => m.id == message.id)) {
      state = [...state, message];
    }
    _ws.send('send_message', message.toJson());
  }

  void markAsRead(String messageId) {
    _ws.send('read_message', {'id': messageId});
  }

  void sendTyping(String userId, String chatId) {
    _ws.send('typing', {'userId': userId, 'chatId': chatId});
  }
}
