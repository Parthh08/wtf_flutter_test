import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:web_socket_channel/web_socket_channel.dart';

final webSocketServiceProvider = Provider<WebSocketService>((ref) {
  return WebSocketService();
});

class WebSocketService {
  WebSocketChannel? _channel;
  final StreamController<Map<String, dynamic>> _messageController = StreamController.broadcast();

  Stream<Map<String, dynamic>> get messages => _messageController.stream;

  void connect() {
    final String host = Platform.isAndroid ? '172.31.2.19' : 'localhost';
    final String wsUrl = 'ws://$host:3000';
    
    try {
      _channel = WebSocketChannel.connect(Uri.parse(wsUrl));
      _channel!.stream.listen(
        (data) {
          final decoded = jsonDecode(data);
          _messageController.add(decoded);
        },
        onError: (error) {
          print('WebSocket Error: $error');
        },
        onDone: () {
          print('WebSocket Closed');
          Future.delayed(const Duration(seconds: 2), () {
            connect();
          });
        },
      );
      
      // Request initial sync
      send('sync_request', {});
    } catch (e) {
      print('WebSocket Connection Error: $e');
    }
  }

  void send(String type, Map<String, dynamic> payload) {
    if (_channel != null) {
      _channel!.sink.add(jsonEncode({'type': type, 'payload': payload}));
    }
  }

  void dispose() {
    _channel?.sink.close();
    _messageController.close();
  }
}
