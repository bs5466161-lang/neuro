import 'package:flutter/material.dart';
import 'package:neuro_assistant/app/theme.dart';
import 'package:neuro_assistant/services/native_bridge.dart';

class VoiceSettingsScreen extends StatefulWidget {
  const VoiceSettingsScreen({super.key});

  @override
  State<VoiceSettingsScreen> createState() => _VoiceSettingsScreenState();
}

class _VoiceSettingsScreenState extends State<VoiceSettingsScreen> {
  final _native = NativeBridge();
  bool _heyNeuroEnabled = true;
  bool _spokenAck = true;
  bool _confirmEveryCall = true;
  double _sensitivity = 0.6;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Voice Assistant Settings')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          SwitchListTile(
            tileColor: NeuroTheme.surface,
            title: const Text('Enable "Hey Neuro"'),
            subtitle: const Text('Wake-word detection when service is active'),
            value: _heyNeuroEnabled,
            onChanged: (v) => setState(() => _heyNeuroEnabled = v),
          ),
          const SizedBox(height: 10),
          SwitchListTile(
            tileColor: NeuroTheme.surface,
            title: const Text('Spoken Wake Acknowledgement'),
            subtitle: const Text('Say "Yes, I\'m listening" on wake word'),
            value: _spokenAck,
            onChanged: (v) => setState(() => _spokenAck = v),
          ),
          const SizedBox(height: 10),
          SwitchListTile(
            tileColor: NeuroTheme.surface,
            title: const Text('Confirm Every Call'),
            subtitle: const Text('Ask before calling untrusted contacts'),
            value: _confirmEveryCall,
            onChanged: (v) => setState(() => _confirmEveryCall = v),
          ),
          const SizedBox(height: 16),
          Text('Wake-Word Sensitivity: ${(_sensitivity * 100).round()}%'),
          Slider(
            value: _sensitivity,
            min: 0.1,
            max: 1.0,
            onChanged: (v) => setState(() => _sensitivity = v),
          ),
          const SizedBox(height: 20),
          ElevatedButton.icon(
            style: ElevatedButton.styleFrom(backgroundColor: NeuroTheme.errorRed),
            onPressed: () async {
              await _native.stopListening();
              await _native.stopSpeaking();
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Emergency stop: listening & speech halted.')),
                );
              }
            },
            icon: const Icon(Icons.stop_circle_outlined),
            label: const Text('Emergency Stop Listening'),
          ),
        ],
      ),
    );
  }
}
