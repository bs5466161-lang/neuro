import 'package:flutter/material.dart';
import 'package:neuro_assistant/app/theme.dart';

enum NeuroVoiceState { idle, listening, processing, executing, speaking, error }

class NeuroOrb extends StatefulWidget {
  const NeuroOrb({super.key, required this.state});

  final NeuroVoiceState state;

  @override
  State<NeuroOrb> createState() => _NeuroOrbState();
}

class _NeuroOrbState extends State<NeuroOrb> with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1600),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Color _stateColor() {
    switch (widget.state) {
      case NeuroVoiceState.listening:
        return NeuroTheme.cyanAccent;
      case NeuroVoiceState.processing:
      case NeuroVoiceState.executing:
        return NeuroTheme.electricBlue;
      case NeuroVoiceState.speaking:
        return NeuroTheme.successGreen;
      case NeuroVoiceState.error:
        return NeuroTheme.errorRed;
      case NeuroVoiceState.idle:
        return NeuroTheme.electricBlue.withValues(alpha: 0.7);
    }
  }

  @override
  Widget build(BuildContext context) {
    final color = _stateColor();
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        final scale = 1.0 + (_controller.value * (widget.state == NeuroVoiceState.idle ? 0.04 : 0.12));
        return Transform.scale(
          scale: scale,
          child: Container(
            width: 180,
            height: 180,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(
                colors: [
                  color.withValues(alpha: 0.9),
                  color.withValues(alpha: 0.25),
                  Colors.transparent,
                ],
              ),
              boxShadow: [
                BoxShadow(
                  color: color.withValues(alpha: 0.45),
                  blurRadius: 36,
                  spreadRadius: 8,
                ),
              ],
            ),
            child: Center(
              child: Text(
                widget.state.name.toUpperCase(),
                style: const TextStyle(
                  letterSpacing: 2.2,
                  fontWeight: FontWeight.w700,
                  fontSize: 13,
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
