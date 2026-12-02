import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

class AbotResponse {
  final bool success;
  final int statusCode;
  final String text;
  final String timestamp;
  final Map<String, dynamic>? rawJson;

  AbotResponse({
    required this.success,
    required this.statusCode,
    required this.text,
    required this.timestamp,
    this.rawJson,
  });
}

class AbotApiService {
  Future<AbotResponse> sendQuery({
    required String baseUrl,
    required String apiKey,
    required String input,
  }) async {
    try {
      final uri = Uri.parse(baseUrl.trim())
          .replace(queryParameters: {'key': apiKey.trim(), 'input': input});

      final res = await http.get(uri).timeout(const Duration(seconds: 8));
      final Map<String, dynamic> body = jsonDecode(res.body);

      if (res.statusCode == 200 && body['response'] != null) {
        return AbotResponse(
          success: true,
          statusCode: res.statusCode,
          text: body['response'].toString(),
          timestamp: (body['timestamp'] ?? '').toString(),
          rawJson: body,
        );
      }

      return AbotResponse(
        success: false,
        statusCode: 408,
        text: 'Request timeout. Pastikan server PHP aktif.',
        timestamp: _nowTime(),
      );
    } catch (e) {
      return AbotResponse(
        success: false,
        statusCode: 0,
        text: 'Gagal terhubung ke server: $e',
        timestamp: _nowTime(),
      );
    }
  }

  String _nowTime() {
    final now = DateTime.now();
    return '${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}';
  }
}
