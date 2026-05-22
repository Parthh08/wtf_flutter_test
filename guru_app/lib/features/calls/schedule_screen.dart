import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared/shared.dart';

class ScheduleScreen extends ConsumerStatefulWidget {
  const ScheduleScreen({Key? key}) : super(key: key);

  @override
  ConsumerState<ScheduleScreen> createState() => _ScheduleScreenState();
}

class _ScheduleScreenState extends ConsumerState<ScheduleScreen> {
  DateTime _selectedDate = DateTime.now();
  TimeOfDay? _selectedTime;
  final TextEditingController _noteController = TextEditingController();

  void _schedule() {
    if (_selectedTime == null) return;
    final user = ref.read(authStateProvider);
    if (user == null) return;

    final dt = DateTime(
      _selectedDate.year,
      _selectedDate.month,
      _selectedDate.day,
      _selectedTime!.hour,
      _selectedTime!.minute,
    );

    if (dt.isBefore(DateTime.now())) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Cannot schedule in the past')),
      );
      return;
    }

    final req = CallRequest(
      memberId: user.id,
      trainerId: user.assignedTrainerId!,
      scheduledFor: dt,
      note: _noteController.text,
    );

    ref.read(callRequestsProvider.notifier).createRequest(req);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Call requested. Waiting for trainer approval.')),
    );
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Schedule Call')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ListTile(
              title: const Text('Date'),
              subtitle: Text('${_selectedDate.toLocal()}'.split(' ')[0]),
              trailing: const Icon(Icons.calendar_today),
              onTap: () async {
                final d = await showDatePicker(
                  context: context,
                  initialDate: _selectedDate,
                  firstDate: DateTime.now(),
                  lastDate: DateTime.now().add(const Duration(days: 30)),
                );
                if (d != null) setState(() => _selectedDate = d);
              },
            ),
            ListTile(
              title: const Text('Time'),
              subtitle: Text(_selectedTime?.format(context) ?? 'Select a time'),
              trailing: const Icon(Icons.access_time),
              onTap: () async {
                final t = await showTimePicker(
                  context: context,
                  initialTime: TimeOfDay.now(),
                );
                if (t != null) setState(() => _selectedTime = t);
              },
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _noteController,
              decoration: const InputDecoration(
                labelText: 'Note (max 140 chars)',
                border: OutlineInputBorder(),
              ),
              maxLength: 140,
            ),
            const Spacer(),
            ElevatedButton(
              onPressed: _schedule,
              child: const Text('Request Call'),
            )
          ],
        ),
      ),
    );
  }
}
