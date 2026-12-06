
import 'package:flutter/material.dart';

import '../models/riwayat_pelayanan_model.dart';
import '../viewmodels/riwayat_pelayanan_viewmodel.dart';

class RiwayatPelayananPage extends StatefulWidget {
  const RiwayatPelayananPage({super.key});

  @override
  State<RiwayatPelayananPage> createState() =>
      _RiwayatPelayananPageState();
}

class _RiwayatPelayananPageState
    extends State<RiwayatPelayananPage> {
  late final RiwayatPelayananViewModel _viewModel;

  @override
  void initState() {
    super.initState();
    _viewModel = RiwayatPelayananViewModel();
    _viewModel.loadRiwayatPelayanan();
  }

  @override
  void dispose() {
    _viewModel.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _viewModel,
      builder: (context, child) {
        final riwayat = _viewModel.hasilPencarian;

        return Scaffold(
          backgroundColor: Colors.white,
          body: SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: const Icon(
                      Icons.arrow_back,
                      size: 28,
                      color: Colors.black,
                    ),
                  ),
                  const SizedBox(height: 20),
                  const Center(
                    child: Text(
                      'Riwayat Pelayanan',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(30),
                      border: Border.all(
                        color: Colors.grey.shade300,
                      ),
                    ),
                    child: TextField(
                      onChanged: _viewModel.searchRiwayat,
                      decoration: const InputDecoration(
                        hintText: 'Cari nama peserta....',
                        hintStyle: TextStyle(color: Colors.grey),
                        border: InputBorder.none,
                        contentPadding: EdgeInsets.symmetric(
                          horizontal: 20,
                          vertical: 15,
                        ),
                        suffixIcon: Icon(
                          Icons.search,
                          color: Colors.black54,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  Expanded(
                    child: _viewModel.isLoading
                        ? const Center(
                            child: CircularProgressIndicator(),
                          )
                        : _viewModel.errorMessage != null
                            ? Center(
                                child: Text(
                                  _viewModel.errorMessage!,
                                  textAlign: TextAlign.center,
                                ),
                              )
                            : riwayat.isEmpty
                                ? _buildEmptyState()
                                : ListView.builder(
                                    itemCount: riwayat.length,
                                    itemBuilder: (context, index) {
                                      final item = riwayat[index];
                                      return _buildHistoryCard(item);
                                    },
                                  ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildEmptyState() {
    final isSearching =
        _viewModel.searchQuery.trim().isNotEmpty;

    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Image.asset(
              'assets/images/emptyspace_riwayat.png',
              width: 180,
              height: 180,
              fit: BoxFit.contain,
            ),
            const SizedBox(height: 16),
            Text(
              isSearching
                  ? 'Riwayat tidak ditemukan'
                  : 'Belum ada Riwayat Pelayanan',
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Colors.black,
              ),
            ),
            if (!isSearching) ...[
              const SizedBox(height: 8),
              const Text(
                'Data riwayat pemeriksaan dan pelayanan akan muncul di sini setelah anda melakukan pendaftaran atau pemeriksaan di posyandu',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.black87,
                  height: 1.4,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildHistoryCard(RiwayatPelayananModel item) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) =>
                DetailRiwayatPelayananPage(riwayat: item),
          ),
        );
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.black54),
        ),
        child: Row(
          children: [
            CircleAvatar(
              radius: 25,
              backgroundColor: Colors.brown.shade200,
              backgroundImage: AssetImage(item.avatar),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.name,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                  ),
                  Text(
                    item.category,
                    style: const TextStyle(
                      fontSize: 12,
                      color: Colors.black87,
                    ),
                  ),
                  Text(
                    item.date,
                    style: const TextStyle(
                      fontSize: 12,
                      color: Colors.black87,
                    ),
                  ),
                  Text(
                    item.location,
                    style: const TextStyle(
                      fontSize: 12,
                      color: Colors.black87,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(
              Icons.chevron_right,
              size: 28,
              color: Colors.black,
            ),
          ],
        ),
      ),
    );
  }
}

class DetailRiwayatPelayananPage extends StatelessWidget {
  final RiwayatPelayananModel riwayat;

  const DetailRiwayatPelayananPage({
    super.key,
    required this.riwayat,
  });

  String _clean(String val) {
    final trimmed = val.trim();
    return trimmed.isEmpty ? '-' : trimmed;
  }

  bool _hasValue(String value) {
    return value.trim().isNotEmpty && value.trim() != '-';
  }

  @override
  Widget build(BuildContext context) {
    final cat = riwayat.category.toLowerCase();

    final isIbuHamil =
        cat.contains('ibu hamil') || cat.contains('bumil');

    final isLansia = cat.contains('lansia');

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              GestureDetector(
                onTap: () => Navigator.pop(context),
                child: const Icon(
                  Icons.arrow_back,
                  size: 28,
                  color: Colors.black,
                ),
              ),
              const SizedBox(height: 20),
              const Center(
                child: Text(
                  'Detail Riwayat Pelayanan',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Colors.black,
                  ),
                ),
              ),
              const SizedBox(height: 24),

              // IDENTITAS PESERTA
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: Colors.black54),
                ),
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 35,
                      backgroundColor: Colors.brown.shade200,
                      backgroundImage: AssetImage(riwayat.avatar),
                    ),
                    const SizedBox(width: 20),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            riwayat.name,
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            riwayat.category,
                            style: const TextStyle(fontSize: 12),
                          ),
                          Text(
                            riwayat.date,
                            style: const TextStyle(fontSize: 12),
                          ),
                          Text(
                            riwayat.location,
                            style: const TextStyle(fontSize: 12),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 20),

              // DETAIL PENDAFTARAN DAN PEMERIKSAAN
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: Colors.black54),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildSectionTitle('Detail Pendaftaran'),

                    if (_hasValue(riwayat.nomorAntrean))
                      _buildRowItem(
                        'Nomor Antrean',
                        _clean(riwayat.nomorAntrean),
                      ),

                    _buildRowItem(
                      'Kategori Layanan',
                      _clean(riwayat.kategoriLayanan),
                    ),

                    _buildRowItem(
                      'Waktu Daftar',
                      _clean(riwayat.waktuDaftar),
                    ),

                    const SizedBox(height: 16),
                    const Divider(
                      color: Colors.grey,
                      thickness: 0.5,
                      height: 1,
                    ),
                    const SizedBox(height: 16),

                    _buildSectionTitle('Detail Pemeriksaan'),

                    // =========================
                    // IBU HAMIL
                    // =========================
                    if (isIbuHamil) ...[
                      _buildRowItem(
                        'Berat Badan',
                        _clean(riwayat.beratBadan),
                      ),
                      _buildRowItem(
                        'Tinggi Badan',
                        _clean(riwayat.tinggiBadan),
                      ),
                      _buildRowItem(
                        'Tekanan Darah',
                        _clean(riwayat.tekananDarah),
                      ),
                      _buildRowItem(
                        'Usia Kehamilan',
                        _clean(riwayat.usiaKehamilan),
                      ),
                      _buildRowItem(
                        'Kehamilan Ke-',
                        _clean(riwayat.kehamilanKe),
                      ),
                      _buildRowItem(
                        'Lingkar Lengan Atas (LILA)',
                        _clean(riwayat.lila),
                      ),
                      _buildRowItem(
                        'Imunisasi TT',
                        _clean(riwayat.imunisasiTT),
                      ),
                      _buildRowItem(
                        'Tablet Tambah Darah (TTD)',
                        _clean(riwayat.tabletTambahDarah),
                      ),
                      _buildRowItem(
                        'Pemberian PMT',
                        _clean(riwayat.pemberianPmt),
                      ),
                    ]

                    // =========================
                    // LANSIA
                    // =========================
                    else if (isLansia) ...[
                      _buildRowItem(
                        'Berat Badan',
                        _clean(riwayat.beratBadan),
                      ),
                      _buildRowItem(
                        'Tinggi Badan',
                        _clean(riwayat.tinggiBadan),
                      ),
                      _buildRowItem(
                        'Tekanan Darah',
                        _clean(riwayat.tekananDarah),
                      ),
                      _buildRowItem(
                        'Gula Darah',
                        _clean(riwayat.gulaDarah),
                      ),
                      _buildRowItem(
                        'Denyut Nadi',
                        _clean(riwayat.denyutNadi),
                      ),
                      _buildRowItem(
                        'Asam Urat',
                        _clean(riwayat.asamUrat),
                      ),
                      _buildRowItem(
                        'Keluhan Utama',
                        _clean(riwayat.keluhanUtama),
                      ),
                      _buildRowItem(
                        'Riwayat Penyakit',
                        _clean(riwayat.riwayatPenyakit),
                      ),
                    ]

                    // =========================
                    // BALITA
                    // =========================
                    else ...[
                      _buildRowItem(
                        'Berat Badan',
                        _clean(riwayat.beratBadan),
                      ),
                      _buildRowItem(
                        'Tinggi Badan',
                        _clean(riwayat.tinggiBadan),
                      ),
                      _buildRowItem(
                        'Lingkar Kepala',
                        _clean(riwayat.lingkarKepala),
                      ),
                      _buildRowItem(
                        'Status Pertumbuhan',
                        _clean(riwayat.statusPertumbuhan),
                      ),
                      _buildRowItem(
                        'Jenis Vaksin',
                        _clean(riwayat.jenisVaksin),
                      ),
                      _buildRowItem(
                        'Dosis Vaksin',
                        _clean(riwayat.dosisKe),
                      ),
                    ],

                    const SizedBox(height: 16),
                    const Divider(
                      color: Colors.grey,
                      thickness: 0.5,
                      height: 1,
                    ),
                    const SizedBox(height: 16),

                    _buildSectionTitle('Diagnosa/Catatan'),
                    const SizedBox(height: 8),

                    Text(
                      riwayat.catatan.trim() == '-' ||
                              riwayat.catatan.trim().isEmpty
                          ? 'Tidak ada catatan pemeriksaan.'
                          : riwayat.catatan.trim(),
                      style: const TextStyle(
                        fontSize: 14,
                        height: 1.5,
                      ),
                    ),

                    const SizedBox(height: 16),
                    const Divider(
                      color: Colors.grey,
                      thickness: 0.5,
                      height: 1,
                    ),
                    const SizedBox(height: 16),

                    _buildSectionTitle('Status Pemeriksaan'),
                    _buildRowItem(
                      'Status',
                      _clean(riwayat.status),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Text(
        title,
        style: const TextStyle(
          fontWeight: FontWeight.bold,
          fontSize: 16,
          color: Colors.black,
        ),
      ),
    );
  }

  Widget _buildRowItem(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 2,
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 14,
                color: Colors.black87,
              ),
            ),
          ),
          Expanded(
            flex: 3,
            child: Text(
              value,
              style: const TextStyle(
                fontSize: 14,
                color: Colors.black,
              ),
            ),
          ),
        ],
      ),
    );
  }
}