
import '../../../services/peserta_service.dart';

class ProfilPesertaRepository {
  final PesertaService _pesertaService;

  ProfilPesertaRepository({
    PesertaService? pesertaService,
  }) : _pesertaService = pesertaService ?? PesertaService();

  // =====================================================
  // AMBIL DETAIL PESERTA
  // =====================================================

  Future<Map<String, dynamic>> getDetailPeserta(
    String pesertaId,
  ) async {
    final result = await _pesertaService.getParticipantDetail(
      pesertaId,
    );

    return Map<String, dynamic>.from(result);
  }

  // =====================================================
  // EDIT DATA PESERTA
  // =====================================================

  Future<Map<String, dynamic>> updatePeserta(
    String pesertaId,
    Map<String, dynamic> data,
  ) async {
    final result = await _pesertaService.updateParticipant(
      pesertaId,
      data,
    );

    return Map<String, dynamic>.from(result);
  }

  // =====================================================
  // HAPUS PESERTA
  // =====================================================

  Future<void> hapusPeserta(
    String pesertaId,
  ) async {
    await _pesertaService.deleteParticipant(pesertaId);
  }
}