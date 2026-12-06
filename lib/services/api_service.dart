import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

class ApiService {
  static String get baseUrl {
    const configuredUrl = String.fromEnvironment('API_BASE_URL');
    if (configuredUrl.isNotEmpty) {
      // Hapus '/api' di akhir jika pemanggil sudah menambahkan '/api/...'
      return configuredUrl.endsWith('/api')
          ? configuredUrl.substring(0, configuredUrl.length - 4)
          : configuredUrl;
    }

    final host = !kIsWeb && defaultTargetPlatform == TargetPlatform.android
        ? '10.0.2.2'
        : 'localhost';
    return 'http://$host:4000';
  }

  static Future<void> testConnection() async {
    try {
      final response = await http
          .get(Uri.parse('$baseUrl/api/jadwal'))
          .timeout(const Duration(seconds: 15));

      print('Status koneksi: ${response.statusCode}');
      print('Respons backend: ${response.body}');
    } catch (e) {
      print('Koneksi gagal: $e');
    }
  }
}