import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:neuro_assistant/app/theme.dart';
import 'package:neuro_assistant/features/home/neuro_orb.dart';
import 'package:neuro_assistant/services/backend_service.dart';
import 'package:neuro_assistant/services/native_bridge.dart';
import 'package:neuro_assistant/services/permission_service.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _controller = TextEditingController();
  final _native = NativeBridge();
  BackendService _backend = BackendService();
  NeuroVoiceState _voiceState = NeuroVoiceState.idle;
  String _statusText = 'NEURO Ready (Local Qwen)';
  String _lastReply = 'Tap the mic or type a command below.';

  @override
  void initState() {
    super.initState();
    PermissionService().requestAllCorePermissions();
  }

  Future<void> _listenAndSend() async {
    setState(() {
      _voiceState = NeuroVoiceState.listening;
      _statusText = 'Listening...';
    });
    try {
      final transcript = await _native.startListening();
      if (transcript.isEmpty) {
        setState(() {
          _voiceState = NeuroVoiceState.idle;
          _statusText = 'No speech detected.';
        });
        return;
      }
      _controller.text = transcript;
      await _sendCommand();
    } catch (e) {
      setState(() {
        _voiceState = NeuroVoiceState.error;
        _lastReply = 'Mic error (grant Microphone permission in Settings): $e';
        _statusText = 'Mic Error';
      });
    }
  }

  Future<void> _sendCommand() async {
    final text = _controller.text.trim();
    if (text.isEmpty) return;
    _controller.clear();
    setState(() {
      _voiceState = NeuroVoiceState.processing;
      _statusText = 'Thinking with Local Qwen...';
    });

    try {
      final res = await _backend.sendChat(text);
      String reply = (res['reply'] as String?) ?? '';

      if (res['tool_call'] != null) {
        setState(() {
          _voiceState = NeuroVoiceState.executing;
          _statusText = 'Executing action...';
        });
        final tc = res['tool_call'] as Map<String, dynamic>;
        final toolResult = await _native.executeTool(
          tc['tool'] as String,
          Map<String, dynamic>.from(tc['arguments'] as Map),
        );
        final toolMsg = (toolResult['message'] as String?) ?? 'Action completed.';
        reply = reply.isEmpty ? toolMsg : '$reply\n$toolMsg';
      }

      if (reply.isEmpty) reply = 'Done.';

      setState(() {
        _voiceState = res['status'] == 'ok' ? NeuroVoiceState.speaking : NeuroVoiceState.error;
        _lastReply = reply;
        _statusText = res['status'] == 'ok'
            ? 'Provider: ${res['provider']} (${res['model']})'
            : 'Qwen Unreachable';
      });

      await _native.speak(reply);
    } catch (e) {
      setState(() {
        _voiceState = NeuroVoiceState.error;
        _lastReply = 'Backend connection failed: $e';
        _statusText = 'Offline / Backend Error';
      });
    }
  }

  Future<void> _editBackendUrl() async {
    final urlController = TextEditingController(text: _backend.baseUrl);
    final updated = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Backend Server URL'),
        content: TextField(
          controller: urlController,
          decoration: const InputDecoration(hintText: 'http://192.168.1.X:8000'),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, urlController.text.trim()),
            child: const Text('Save'),
          ),
        ],
      ),
    );
    if (updated != null && updated.isNotEmpty) {
      setState(() {
        _backend = BackendService(baseUrl: updated);
        _statusText = 'Server: $updated';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('NEURO', style: TextStyle(letterSpacing: 4, fontWeight: FontWeight.bold)),
        actions: [
          IconButton(
            icon: const Icon(Icons.dns_outlined),
            tooltip: 'Backend URL',
            onPressed: _editBackendUrl,
          ),
          IconButton(
            icon: const Icon(Icons.fact_check_outlined),
            tooltip: 'AI Action Audit',
            onPressed: () => context.push('/audit'),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Text(_statusText, style: const TextStyle(color: NeuroTheme.cyanAccent, fontSize: 13)),
            const Spacer(),
            NeuroOrb(state: _voiceState),
            const SizedBox(height: 24),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: NeuroTheme.surface,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: NeuroTheme.electricBlue.withValues(alpha: 0.3)),
              ),
              child: Text(_lastReply, style: const TextStyle(fontSize: 15)),
            ),
            const Spacer(),
            Row(
              children: [
                FloatingActionButton(
                  heroTag: 'mic_btn',
                  onPressed: _listenAndSend,
                  backgroundColor: NeuroTheme.cyanAccent,
                  foregroundColor: Colors.black,
                  child: const Icon(Icons.mic),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: TextField(
                    controller: _controller,
                    onSubmitted: (_) => _sendCommand(),
                    decoration: InputDecoration(
                      hintText: 'Ask NEURO (English / Telugu / Tenglish)...',
                      filled: true,
                      fillColor: NeuroTheme.surface,
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                FloatingActionButton(
                  heroTag: 'send_btn',
                  onPressed: _sendCommand,
                  backgroundColor: NeuroTheme.electricBlue,
                  child: const Icon(Icons.send),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
