import 'package:flutter/material.dart';
import 'package:neuro_assistant/app/theme.dart';

class PermissionsScreen extends StatelessWidget {
  const PermissionsScreen({super.key});

  static const _permissions = [
    ('Microphone', 'Required for voice commands and wake-word detection.'),
    ('Contacts', 'Required to search contacts and resolve call/message recipients.'),
    ('Notifications', 'Required to read and summarize recent notifications.'),
    ('Camera (Flashlight)', 'Required to toggle the device torch.'),
    ('Alarms & Reminders', 'Required to schedule alarms and reminders.'),
    ('Location', 'Required only when you ask for location-aware help.'),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Permissions')),
      body: ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: _permissions.length,
        separatorBuilder: (_, __) => const SizedBox(height: 10),
        itemBuilder: (context, index) {
          final (name, reason) = _permissions[index];
          return ListTile(
            tileColor: NeuroTheme.surface,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            title: Text(name, style: const TextStyle(fontWeight: FontWeight.w600)),
            subtitle: Text(reason),
            trailing: const Icon(Icons.shield_outlined, color: NeuroTheme.cyanAccent),
          );
        },
      ),
    );
  }
}
