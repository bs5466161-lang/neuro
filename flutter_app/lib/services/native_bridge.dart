import 'dart:async';
import 'package:battery_plus/battery_plus.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:speech_to_text/speech_to_text.dart';
import 'package:torch_light/torch_light.dart';
import 'package:url_launcher/url_launcher.dart';

class NativeBridge {
  final SpeechToText _stt = SpeechToText();
  final FlutterTts _tts = FlutterTts();
  final Battery _battery = Battery();

  Future<String> startListening({String language = 'en_IN'}) async {
    final available = await _stt.initialize();
    if (!available) {
      throw Exception('Speech recognition is not available on this device.');
    }

    final completer = Completer<String>();
    await _stt.listen(
      localeId: language,
      onResult: (result) {
        if (result.finalResult && !completer.isCompleted) {
          completer.complete(result.recognizedWords);
        }
      },
    );

    return completer.future.timeout(
      const Duration(seconds: 10),
      onTimeout: () async {
        await _stt.stop();
        return _stt.lastRecognizedWords;
      },
    );
  }

  Future<void> stopListening() async {
    await _stt.stop();
  }

  Future<void> speak(String text, {String language = 'en-IN'}) async {
    await _tts.setLanguage(language);
    await _tts.setSpeechRate(0.5);
    await _tts.speak(text);
  }

  Future<void> stopSpeaking() async {
    await _tts.stop();
  }

  Future<Map<String, dynamic>> executeTool(String toolName, Map<String, dynamic> args) async {
    switch (toolName) {
      case 'toggle_flashlight':
        final enabled = (args['enabled'] as bool?) ?? false;
        try {
          if (enabled) {
            await TorchLight.enableTorch();
          } else {
            await TorchLight.disableTorch();
          }
          return {'success': true, 'message': enabled ? 'Flashlight turned on.' : 'Flashlight turned off.'};
        } catch (e) {
          return {'success': false, 'message': 'Flashlight error: $e'};
        }

      case 'get_battery_status':
        final level = await _battery.batteryLevel;
        final state = await _battery.batteryState;
        return {'success': true, 'message': 'Battery is at $level% (${state.name}).'};

      case 'dial_contact':
        final number = (args['phone_number'] as String?) ?? '';
        final uri = Uri(scheme: 'tel', path: number);
        final ok = await launchUrl(uri);
        return {'success': ok, 'message': ok ? 'Opened dialer.' : 'Could not open dialer.'};

      case 'send_message':
        final recipient = (args['recipient'] as String?) ?? '';
        final message = (args['message'] as String?) ?? '';
        final channel = ((args['channel'] as String?) ?? 'whatsapp').toLowerCase();
        final digits = recipient.replaceAll(RegExp(r'[^0-9+]'), '');
        final Uri uri;
        if (channel == 'whatsapp') {
          final encoded = Uri.encodeComponent(message);
          uri = Uri.parse(digits.isNotEmpty
              ? 'https://wa.me/$digits?text=$encoded'
              : 'https://wa.me/?text=$encoded');
        } else {
          uri = Uri(scheme: 'sms', path: digits, queryParameters: {'body': message});
        }
        final ok = await launchUrl(uri, mode: LaunchMode.externalApplication);
        return {
          'success': ok,
          'message': ok
              ? 'Opened $channel composer with your message.'
              : 'Could not open $channel.',
        };

      default:
        return {'success': false, 'message': 'Tool $toolName is not yet mapped in Dart.'};
    }
  }
}
