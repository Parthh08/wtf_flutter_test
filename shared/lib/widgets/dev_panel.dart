import 'package:flutter/material.dart';

class DevPanel extends StatelessWidget {
  final Widget child;
  const DevPanel({Key? key, required this.child}) : super(key: key);

  void _showDevPanel(BuildContext context) {
    showModalBottomSheet(
      context: context,
      builder: (context) {
        return Container(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Developer Panel', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
              const Divider(),
              const Text('Env Vars (Masked): HMS_ACCESS_KEY=***, HMS_SECRET=***'),
              const SizedBox(height: 8),
              const Text('Logs:'),
              Expanded(
                child: ListView(
                  children: const [
                    Text('[AUTH] Seeded user DK loaded'),
                    Text('[RTC] WebSocket connected to 10.0.2.2:3000'),
                    Text('[CHAT] Messages synced'),
                  ],
                ),
              )
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        child,
        Positioned(
          bottom: 100,
          right: 16,
          child: FloatingActionButton(
            mini: true,
            backgroundColor: Colors.black54,
            child: const Icon(Icons.more_vert, color: Colors.white),
            onPressed: () => _showDevPanel(context),
          ),
        )
      ],
    );
  }
}
