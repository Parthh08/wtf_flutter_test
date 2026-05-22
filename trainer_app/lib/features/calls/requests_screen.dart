import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared/shared.dart';
import 'package:uuid/uuid.dart';

class RequestsScreen extends ConsumerWidget {
  const RequestsScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final requestsAsync = ref.watch(callRequestsProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Call Requests')),
      body: requestsAsync.when(
        data: (allRequests) {
          final requests = allRequests.where((r) => r.status == 'pending').toList();
          if (requests.isEmpty) {
            return const Center(child: Text('No pending requests'));
          }
          return ListView.builder(
            itemCount: requests.length,
            itemBuilder: (context, index) {
              final req = requests[index];
              return Card(
                margin: const EdgeInsets.all(8.0),
                child: ListTile(
                  title: const Text('From: DK (Member)'),
                  subtitle: Text('Time: ${req.scheduledFor}\nNote: ${req.note}'),
                  isThreeLine: true,
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.check, color: Colors.green),
                        onPressed: () {
                          ref.read(callServiceProvider).updateRequestStatus(req.id, 'approved');
                          
                          // Optional: also push RoomMeta to Firestore instead of WS
                          // For now, keeping the WS send for RoomMeta and System message
                          // if Chat is still on WS.
                          final ws = ref.read(webSocketServiceProvider);
                          final roomId = const Uuid().v4();
                          ws.send('create_room_meta', RoomMeta(
                            id: const Uuid().v4(),
                            callRequestId: req.id,
                            hmsRoomId: roomId,
                          ).toJson());
                          
                          ws.send('send_message', Message(
                            chatId: 'c_dk_aarav',
                            senderId: 'system',
                            receiverId: req.memberId,
                            text: 'Call approved for ${req.scheduledFor.toLocal()}',
                          ).toJson());
                          
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Call approved.')),
                          );
                        },
                      ),
                      IconButton(
                        icon: const Icon(Icons.close, color: Colors.red),
                        onPressed: () {
                          ref.read(callServiceProvider).updateRequestStatus(req.id, 'declined');
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Call declined.')),
                          );
                        },
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, st) => Center(child: Text('Error: $e')),
      ),
    );
  }
}
