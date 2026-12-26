import 'package:flutter/material.dart';
import 'package:neuro_assistant/app/theme.dart';
import 'package:neuro_assistant/services/backend_service.dart';

class AuditHistoryScreen extends StatefulWidget {
  const AuditHistoryScreen({super.key});

  @override
  State<AuditHistoryScreen> createState() => _AuditHistoryScreenState();
}

class _AuditHistoryScreenState extends State<AuditHistoryScreen> {
  final _backend = BackendService();
  late Future<List<dynamic>> _logsFuture;

  @override
  void initState() {
    super.initState();
    _logsFuture = _backend.fetchAuditLogs();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('AI Action Audit')),
      body: FutureBuilder<List<dynamic>>(
        future: _logsFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text('Failed to load audit logs: ${snapshot.error}'));
          }
          final logs = snapshot.data ?? [];
          if (logs.isEmpty) {
            return const Center(child: Text('No AI actions audited yet.'));
          }
          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: logs.length,
            separatorBuilder: (_, __) => const SizedBox(height: 10),
            itemBuilder: (context, index) {
              final item = logs[index] as Map<String, dynamic>;
              return ListTile(
                tileColor: NeuroTheme.surface,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                title: Text('${item['tool_name']} (${item['risk_level']})'),
                subtitle: Text('${item['execution_status']} • ${item['result_summary'] ?? ''}'),
                trailing: Text(
                  (item['provider_used'] as String?) ?? 'local',
                  style: const TextStyle(color: NeuroTheme.cyanAccent, fontSize: 12),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
