
import 'dart:convert';
import 'auth_service.dart';

class PesertaService {
  static final String baseUrl = AuthService.baseUrl;

  // =====================================================
  // AMBIL PESERTA MILIK USER
  // =====================================================
  Future<List<Map<String, dynamic>>> getMyParticipants() async {
    final response = await AuthService.client
        .get(
          Uri.parse('$baseUrl/peserta/saya'),
          headers: {'Accept': 'application/json'},
        )
        .timeout(const Duration(seconds: 15));

    final responseData =
        jsonDecode(response.body) as Map<String, dynamic>;

    if (response.statusCode != 200 ||
        responseData['success'] != true) {
      throw Exception(
        responseData['message'] ?? 'Gagal mengambil data peserta',
      );
    }

    final List<dynamic> data = responseData['data'] ?? [];

    return data
        .map((item) => Map<String, dynamic>.from(item as Map))
        .toList();
  }

  // =====================================================
  // AMBIL DETAIL PESERTA
  // =====================================================
  Future<Map<String, dynamic>> getParticipantDetail(
    String pesertaId,
  ) async {
    final response = await AuthService.client
        .get(
          Uri.parse('$baseUrl/peserta/$pesertaId'),
          headers: {'Accept': 'application/json'},
        )
        .timeout(const Duration(seconds: 15));

    final responseData =
        jsonDecode(response.body) as Map<String, dynamic>;

    if (response.statusCode != 200 ||
        responseData['success'] != true) {
      throw Exception(
        responseData['message'] ?? 'Gagal mengambil detail peserta',
      );
    }

    return Map<String, dynamic>.from(
      responseData['data'] as Map,
    );
  }

  // =====================================================
  // EDIT PESERTA
  // =====================================================
  Future<Map<String, dynamic>> updateParticipant(
    String pesertaId,
    Map<String, dynamic> data,
  ) async {
    final response = await AuthService.client
        .put(
          Uri.parse('$baseUrl/peserta/$pesertaId'),
          headers: {
            'Accept': 'application/json',
            'Content-Type': 'application/json',
          },
          body: jsonEncode(data),
        )
        .timeout(const Duration(seconds: 15));

    final responseData =
        jsonDecode(response.body) as Map<String, dynamic>;

    if (response.statusCode != 200 ||
        responseData['success'] != true) {
      throw Exception(
        responseData['message'] ?? 'Gagal memperbarui data peserta',
      );
    }

    return Map<String, dynamic>.from(
      responseData['data'] as Map,
    );
  }

  // =====================================================
  // HAPUS PESERTA
  // =====================================================
  Future<void> deleteParticipant(String pesertaId) async {
    final response = await AuthService.client
        .delete(
          Uri.parse('$baseUrl/peserta/$pesertaId'),
          headers: {'Accept': 'application/json'},
        )
        .timeout(const Duration(seconds: 15));

    final responseData =
        jsonDecode(response.body) as Map<String, dynamic>;

    if (response.statusCode != 200 ||
        responseData['success'] != true) {
      throw Exception(
        responseData['message'] ?? 'Gagal menghapus peserta',
      );
    }
  }
}
