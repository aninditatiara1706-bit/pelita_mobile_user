
import 'package:flutter/material.dart';

import '../repositories/profil_peserta_repository.dart';
import '../models/peserta_model.dart';

class ProfilPesertaViewModel extends ChangeNotifier {
  final Peserta peserta;
  final ProfilPesertaRepository _repository;

  ProfilPesertaViewModel({
    required this.peserta,
    ProfilPesertaRepository? repository,
  }) : _repository = repository ?? ProfilPesertaRepository();

  // =========================
  // STATE
  // =========================

  bool _loadingDetail = true;
  String? _errorDetail;

  int _selectedGrafik = 0;
  int _selectedPeriode = 3;

  List<MapEntry<String, double>> _dataBerat = [];
  List<MapEntry<String, double>> _dataTinggi = [];
  List<MapEntry<String, double>> _dataLingkarKepala = [];

  List<MapEntry<String, double>> _dataSistolik = [];
  List<MapEntry<String, double>> _dataDiastolik = [];
  List<MapEntry<String, double>> _dataGulaDarah = [];
  List<MapEntry<String, double>> _dataUsiaKehamilan = [];

  String _terakhirDiperiksa = '-';

  // STATE EDIT DAN HAPUS PESERTA
  Map<String, dynamic> _detailPeserta = {};
  bool _savingPeserta = false;
  bool _deletingPeserta = false;
  String? _actionError;

  // =========================
  // GETTER STATE
  // =========================

  bool get loadingDetail => _loadingDetail;

  String? get errorDetail => _errorDetail;

  int get selectedGrafik => _selectedGrafik;

  int get selectedPeriode => _selectedPeriode;

  List<MapEntry<String, double>> get dataBerat => _dataBerat;

  List<MapEntry<String, double>> get dataTinggi => _dataTinggi;

  List<MapEntry<String, double>> get dataLingkarKepala =>
      _dataLingkarKepala;

  List<MapEntry<String, double>> get dataSistolik => _dataSistolik;

  List<MapEntry<String, double>> get dataDiastolik => _dataDiastolik;

  List<MapEntry<String, double>> get dataGulaDarah => _dataGulaDarah;

  List<MapEntry<String, double>> get dataUsiaKehamilan =>
      _dataUsiaKehamilan;

  String get terakhirDiperiksa => _terakhirDiperiksa;

  Map<String, dynamic> get detailPeserta => _detailPeserta;

  bool get savingPeserta => _savingPeserta;

  bool get deletingPeserta => _deletingPeserta;

  String? get actionError => _actionError;

  // =========================
  // KATEGORI PESERTA
  // =========================

  bool get isBalita =>
      peserta.kategori.toLowerCase().contains('balita');

  bool get isIbuHamil =>
      peserta.kategori.toLowerCase().contains('ibu_hamil') ||
      peserta.kategori.toLowerCase().contains('ibu hamil');

  bool get isLansia =>
      peserta.kategori.toLowerCase().contains('lansia');

  List<String> get jenisGrafik {
    if (isBalita) {
      return [
        'Berat Badan',
        'Tinggi Badan',
        'Lingkar Kepala',
      ];
    }

    if (isIbuHamil) {
      return [
        'Berat Badan',
        'Tekanan Darah',
        'Usia Kehamilan',
      ];
    }

    if (isLansia) {
      return [
        'Berat Badan',
        'Tekanan Darah',
        'Gula Darah',
      ];
    }

    return [
      'Berat Badan',
      'Tinggi Badan',
      'Lingkar Kepala',
    ];
  }

  // =========================
  // LOAD DETAIL PESERTA
  // =========================

  Future<void> muatDetailPeserta() async {
    _loadingDetail = true;
    _errorDetail = null;

    notifyListeners();

    try {
      final detail = await _repository.getDetailPeserta(peserta.id);

      // Simpan seluruh data peserta dari backend untuk ditampilkan
      // dan digunakan sebagai nilai awal pada form edit.
      _detailPeserta = Map<String, dynamic>.from(detail);

      final rawPemeriksaan =
          detail['pemeriksaan'] as List<dynamic>? ?? [];

      final daftar = rawPemeriksaan
          .map(
            (item) => Map<String, dynamic>.from(item as Map),
          )
          .toList();

      // URUTKAN DARI TANGGAL TERLAMA
      daftar.sort((a, b) {
        final tanggalA = DateTime.tryParse(
              (a['tanggalPemeriksaan'] ?? '').toString(),
            ) ??
            DateTime(2000);

        final tanggalB = DateTime.tryParse(
              (b['tanggalPemeriksaan'] ?? '').toString(),
            ) ??
            DateTime(2000);

        return tanggalA.compareTo(tanggalB);
      });

      // AMBIL DATA BERAT BADAN
      _dataBerat = ambilDataGrafik(
        daftar,
        'beratBadan',
      );

      // AMBIL DATA TINGGI BADAN
      _dataTinggi = ambilDataGrafik(
        daftar,
        'tinggiBadan',
      );

      // AMBIL DATA LINGKAR KEPALA
      _dataLingkarKepala = ambilDataGrafik(
        daftar,
        'lingkarKepala',
      );

      // AMBIL DATA TEKANAN DARAH
      _dataSistolik = ambilDataGrafik(
        daftar,
        'tekananSistolik',
      );

      _dataDiastolik = ambilDataGrafik(
        daftar,
        'tekananDiastolik',
      );

      // AMBIL DATA GULA DARAH
      _dataGulaDarah = ambilDataGrafik(
        daftar,
        'gulaDarah',
      );

      // AMBIL DATA USIA KEHAMILAN
      _dataUsiaKehamilan = ambilDataGrafik(
        daftar,
        'usiaKehamilan',
      );

      // PEMERIKSAAN TERAKHIR
      if (daftar.isNotEmpty) {
        _terakhirDiperiksa = formatTanggalPemeriksaan(
          daftar.last['tanggalPemeriksaan'],
        );
      } else {
        _terakhirDiperiksa = '-';
      }

      _loadingDetail = false;
    } catch (e) {
      _loadingDetail = false;
      _errorDetail = e.toString();
    }

    notifyListeners();
  }

  // =========================
  // AMBIL DATA GRAFIK
  // =========================

  List<MapEntry<String, double>> ambilDataGrafik(
    List<Map<String, dynamic>> daftar,
    String field,
  ) {
    final hasil = <MapEntry<String, double>>[];

    // BATAS PERIODE GRAFIK
    final sekarang = DateTime.now();

    final batasTanggal = DateTime(
      sekarang.year,
      sekarang.month - _selectedPeriode + 1,
      1,
    );

    for (final pemeriksaan in daftar) {
      final tanggal = DateTime.tryParse(
        (pemeriksaan['tanggalPemeriksaan'] ?? '').toString(),
      );

      if (tanggal == null) continue;

      // FILTER BERDASARKAN PERIODE
      if (tanggal.isBefore(batasTanggal)) continue;

      final nilai = double.tryParse(
        (pemeriksaan[field] ?? '').toString(),
      );

      if (nilai == null) continue;

      hasil.add(
        MapEntry(
          labelTanggalGrafik(tanggal),
          nilai,
        ),
      );
    }

    return hasil;
  }

  // =========================
  // FORMAT TANGGAL
  // =========================

  String formatTanggalPemeriksaan(dynamic value) {
    if (value == null) return '-';

    final tanggal = DateTime.tryParse(value.toString());

    if (tanggal == null) return '-';

    return '${tanggal.day.toString().padLeft(2, '0')}-'
        '${tanggal.month.toString().padLeft(2, '0')}-'
        '${tanggal.year}';
  }

  String labelTanggalGrafik(dynamic value) {
    if (value == null) return '-';

    final tanggal = value is DateTime
        ? value
        : DateTime.tryParse(value.toString());

    if (tanggal == null) return '-';

    const namaBulan = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'Mei',
      'Jun',
      'Jul',
      'Agu',
      'Sep',
      'Okt',
      'Nov',
      'Des',
    ];

    return '${namaBulan[tanggal.month - 1]} ${tanggal.year}';
  }

  // =========================
  // PILIH GRAFIK
  // =========================

  void pilihGrafik(int index) {
    if (index < 0 || index >= jenisGrafik.length) return;

    _selectedGrafik = index;
    notifyListeners();
  }

  // =========================
  // PILIH PERIODE
  // =========================

  void pilihPeriode(int bulan) {
    if (![3, 6, 12].contains(bulan)) return;

    _selectedPeriode = bulan;

    // MUAT ULANG DATA SESUAI PERIODE
    // Data mentah tetap diambil dari backend saat load detail.
    // Karena itu, muat ulang detail agar grafik mengikuti periode.
    muatDetailPeserta();
  }

  // =========================
  // DATA GRAFIK AKTIF
  // =========================

  List<double> getCurrentData() {
    if (isBalita) {
      switch (_selectedGrafik) {
        case 0:
          return _dataBerat.map((item) => item.value).toList();

        case 1:
          return _dataTinggi.map((item) => item.value).toList();

        case 2:
          return _dataLingkarKepala.map((item) => item.value).toList();
      }
    }

    if (isIbuHamil) {
      switch (_selectedGrafik) {
        case 0:
          return _dataBerat.map((item) => item.value).toList();

        case 1:
          return _dataSistolik.map((item) => item.value).toList();

        case 2:
          return _dataUsiaKehamilan.map((item) => item.value).toList();
      }
    }

    if (isLansia) {
      switch (_selectedGrafik) {
        case 0:
          return _dataBerat.map((item) => item.value).toList();

        case 1:
          return _dataSistolik.map((item) => item.value).toList();

        case 2:
          return _dataGulaDarah.map((item) => item.value).toList();
      }
    }

    return [];
  }

  // =========================
  // DATA GARIS KEDUA
  // KHUSUS TEKANAN DARAH
  // =========================

  List<double> getCurrentSecondaryData() {
    if ((isIbuHamil || isLansia) && _selectedGrafik == 1) {
      return _dataDiastolik.map((item) => item.value).toList();
    }

    return [];
  }

  // =========================
  // TANGGAL GRAFIK AKTIF
  // =========================

  List<String> getCurrentDates() {
    if (isBalita) {
      switch (_selectedGrafik) {
        case 0:
          return _dataBerat.map((item) => item.key).toList();

        case 1:
          return _dataTinggi.map((item) => item.key).toList();

        case 2:
          return _dataLingkarKepala.map((item) => item.key).toList();
      }
    }

    if (isIbuHamil) {
      switch (_selectedGrafik) {
        case 0:
          return _dataBerat.map((item) => item.key).toList();

        case 1:
          return _dataSistolik.map((item) => item.key).toList();

        case 2:
          return _dataUsiaKehamilan.map((item) => item.key).toList();
      }
    }

    if (isLansia) {
      switch (_selectedGrafik) {
        case 0:
          return _dataBerat.map((item) => item.key).toList();

        case 1:
          return _dataSistolik.map((item) => item.key).toList();

        case 2:
          return _dataGulaDarah.map((item) => item.key).toList();
      }
    }

    return [];
  }

  // =========================
  // TANGGAL GARIS KEDUA
  // =========================

  List<String> getCurrentSecondaryDates() {
    if ((isIbuHamil || isLansia) && _selectedGrafik == 1) {
      return _dataDiastolik.map((item) => item.key).toList();
    }

    return [];
  }

  // =========================
  // SATUAN GRAFIK
  // =========================

  String getCurrentUnit() {
    if (isBalita) {
      switch (_selectedGrafik) {
        case 0:
          return 'kg';

        case 1:
        case 2:
          return 'cm';
      }
    }

    if (isIbuHamil) {
      switch (_selectedGrafik) {
        case 0:
          return 'kg';

        case 1:
          return 'mmHg';

        case 2:
          return 'minggu';
      }
    }

    if (isLansia) {
      switch (_selectedGrafik) {
        case 0:
          return 'kg';

        case 1:
          return 'mmHg';

        case 2:
          return 'mg/dL';
      }
    }

    return '';
  }

  // =========================
  // WARNA GRAFIK
  // =========================

  Color getWarnaGrafik() {
    return const Color(0xFF9148D8);
  }

  // =========================
  // WARNA GARIS KEDUA
  // =========================

  Color getWarnaGrafikKedua() {
    return const Color(0xFFE5507E);
  }

  // =========================
  // MINIMUM Y
  // =========================

  double getMinY(List<double> data) {
    if (isBalita) {
      switch (_selectedGrafik) {
        case 0:
          return 5;

        case 1:
          return 65;

        case 2:
          return 40;
      }
    }

    if (isIbuHamil) {
      switch (_selectedGrafik) {
        case 0:
          return 30;

        case 1:
          return 40;

        case 2:
          return 0;
      }
    }

    if (isLansia) {
      switch (_selectedGrafik) {
        case 0:
          return 30;

        case 1:
          return 40;

        case 2:
          return 0;
      }
    }

    return 0;
  }

  // =========================
  // MAXIMUM Y
  // =========================

  double getMaxY(List<double> data) {
    if (isBalita) {
      switch (_selectedGrafik) {
        case 0:
          return 13;

        case 1:
          return 105;

        case 2:
          return 52;
      }
    }

    if (isIbuHamil) {
      switch (_selectedGrafik) {
        case 0:
          return 150;

        case 1:
          return 250;

        case 2:
          return 42;
      }
    }

    if (isLansia) {
      switch (_selectedGrafik) {
        case 0:
          return 150;

        case 1:
          return 250;

        case 2:
          return 500;
      }
    }

    return 100;
  }

  // =========================
  // INTERVAL GRAFIK
  // =========================

  double getInterval(List<double> data) {
    if (isBalita) {
      switch (_selectedGrafik) {
        case 0:
          return 2;

        case 1:
          return 10;

        case 2:
          return 3;
      }
    }

    if (isIbuHamil) {
      switch (_selectedGrafik) {
        case 0:
          return 20;

        case 1:
          return 50;

        case 2:
          return 7;
      }
    }

    if (isLansia) {
      switch (_selectedGrafik) {
        case 0:
          return 20;

        case 1:
          return 50;

        case 2:
          return 100;
      }
    }

    return 10;
  }

  // =========================
  // EDIT DATA PESERTA
  // =========================

  Future<bool> updatePeserta(Map<String, dynamic> data) async {
    _savingPeserta = true;
    _actionError = null;
    notifyListeners();

    try {
      final hasil = await _repository.updatePeserta(
        peserta.id,
        data,
      );

      _detailPeserta = Map<String, dynamic>.from(hasil);

      // Muat ulang detail agar data terbaru dari backend digunakan.
      await muatDetailPeserta();

      _savingPeserta = false;
      _actionError = null;
      notifyListeners();

      return true;
    } catch (e) {
      _savingPeserta = false;
      _actionError = e.toString();
      notifyListeners();
      return false;
    }
  }

  // =========================
  // HAPUS DATA PESERTA
  // =========================

  Future<bool> hapusPeserta() async {
    _deletingPeserta = true;
    _actionError = null;
    notifyListeners();

    try {
      await _repository.hapusPeserta(peserta.id);

      _deletingPeserta = false;
      _actionError = null;
      notifyListeners();

      return true;
    } catch (e) {
      _deletingPeserta = false;
      _actionError = e.toString();
      notifyListeners();

      return false;
    }
  }

}
