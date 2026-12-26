import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:neuro_assistant/app/theme.dart';
import 'package:neuro_assistant/features/history/audit_history_screen.dart';
import 'package:neuro_assistant/features/home/home_screen.dart';

final _router = GoRouter(
  routes: [
    GoRoute(path: '/', builder: (_, __) => const HomeScreen()),
    GoRoute(path: '/audit', builder: (_, __) => const AuditHistoryScreen()),
  ],
);

void main() {
  runApp(const ProviderScope(child: NeuroApp()));
}

class NeuroApp extends StatelessWidget {
  const NeuroApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'NEURO',
      debugShowCheckedModeBanner: false,
      theme: NeuroTheme.darkTheme(),
      routerConfig: _router,
    );
  }
}
