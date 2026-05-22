import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared/shared.dart';

class SessionsScreen extends ConsumerWidget {
  const SessionsScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final sessionsAsync = ref.watch(sessionLogsProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('My Sessions')),
      body: sessionsAsync.when(
        data: (sessions) {
          if (sessions.isEmpty) return const Center(child: Text('No sessions yet.'));
          return ListView.builder(
            itemCount: sessions.length,
            itemBuilder: (context, index) {
              final log = sessions[index];
              return ListTile(
                leading: const Icon(Icons.videocam),
                title: const Text('Session with Aarav'),
                subtitle: Text('Date: ${log.startedAt.toLocal().toString().split('.')[0]}\nDuration: ${log.durationSec} sec'),
                isThreeLine: true,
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
