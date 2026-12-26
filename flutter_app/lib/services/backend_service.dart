import 'dart:convert';
import 'package:http/http.dart' as http;

class BackendService {
  BackendService({this.baseUrl = 'https://predicted-camping-horses-softball.trycloudflare.com'});

  final String baseUrl;

  Future<Map<String, dynamic>> checkHealth() async {
    final resp = await http.get(Uri.parse('$baseUrl/api/v1/health')).timeout(
          const Duration(seconds: 5),
        );
    return jsonDecode(resp.body) as Map<String, dynamic>;
  }

  Future<Map<String, dynamic>> sendChat(String message, {String language = 'auto'}) async {
    final resp = await http
        .post(
          Uri.parse('$baseUrl/api/v1/assistant/chat'),
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode({'message': message, 'language': language}),
        )
        .timeout(const Duration(seconds: 30));
    return jsonDecode(resp.body) as Map<String, dynamic>;
  }

  Future<List<dynamic>> fetchAuditLogs({int limit = 50}) async {
    final resp = await http.get(Uri.parse('$baseUrl/api/v1/audit?limit=$limit'));
    final data = jsonDecode(resp.body) as Map<String, dynamic>;
    return (data['logs'] as List<dynamic>?) ?? [];
  }
}
