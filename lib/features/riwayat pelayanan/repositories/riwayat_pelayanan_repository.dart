import 'dart:convert';

import '../../../services/auth_service.dart';
import '../models/riwayat_pelayanan_model.dart';

class RiwayatPelayananRepository {
  Future<List<RiwayatPelayananModel>> getRiwayatPelayanan() async {
    final response = await AuthService.client.get(
      Uri.parse('${AuthService.baseUrl}/pemeriksaan/saya'),
      headers: const {
        'Accept': 'application/json',
      },
    );

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw Exception(
        'Gagal mengambil riwayat pelayanan. '
        'Kode server: ${response.statusCode}.',
      );
    }

    final dynamic decoded = jsonDecode(response.body);

    if (decoded is! Map<String, dynamic>) {
      throw Exception('Format respons riwayat pelayanan tidak valid.');
    }

    if (decoded['success'] != true) {
      final message = decoded['message'] ??
          decoded['error'] ??
          'Gagal mengambil riwayat pelayanan.';
      throw Exception(message.toString());
    }

    final dynamic data = decoded['data'];

    if (data == null) {
      return [];
    }

    if (data is! List) {
      throw Exception('Data riwayat pelayanan dari server bukan berupa daftar.');
    }

    return data.map((item) {
      if (item is! Map<String, dynamic>) {
        throw Exception('Terdapat data riwayat pelayanan dengan format tidak valid.');
      }

      return RiwayatPelayananModel.fromJson(item);
    }).toList();
  }
}
