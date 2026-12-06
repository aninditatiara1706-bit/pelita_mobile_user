
import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';

import '../models/peserta_model.dart';
import '../viewmodels/profil_peserta_viewmodel.dart';

class ProfilPesertaPage extends StatefulWidget {
  final Peserta peserta;

  const ProfilPesertaPage({
    super.key,
    required this.peserta,
  });

  @override
  State<ProfilPesertaPage> createState() => _ProfilPesertaPageState();
}

class _ProfilPesertaPageState extends State<ProfilPesertaPage> {
  late ProfilPesertaViewModel viewModel;

  static const Color warnaUtama = Color(0xFF9148D8);
  static const Color warnaKedua = Color(0xFFE47788);
  static const Color warnaDiastolik = Color(0xFFF2B36B);

  @override
  void initState() {
    super.initState();

    viewModel = ProfilPesertaViewModel(
      peserta: widget.peserta,
    );

    viewModel.muatDetailPeserta();
  }

  @override
  void dispose() {
    viewModel.dispose();
    super.dispose();
  }

  // ==========================================
  // TAB GRAFIK
  // ==========================================

  Widget grafikTab(String title, int index) {
    final aktif = viewModel.selectedGrafik == index;

    return GestureDetector(
      onTap: () {
        viewModel.pilihGrafik(index);
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        margin: const EdgeInsets.only(right: 8),
        padding: const EdgeInsets.symmetric(
          horizontal: 13,
          vertical: 10,
        ),
        decoration: BoxDecoration(
          color: aktif ? warnaUtama : Colors.white,
          borderRadius: BorderRadius.circular(13),
          border: Border.all(
            color: warnaUtama.withValues(alpha: 0.5),
          ),
        ),
        child: Text(
          title,
          style: TextStyle(
            fontSize: 12,
            fontWeight: aktif ? FontWeight.bold : FontWeight.w500,
            color: aktif ? Colors.white : warnaUtama,
          ),
        ),
      ),
    );
  }

  // ==========================================
  // TOMBOL PERIODE
  // ==========================================

  Widget tombolPeriode(String title, int bulan) {
    final aktif = viewModel.selectedPeriode == bulan;

    return GestureDetector(
      onTap: () {
        viewModel.pilihPeriode(bulan);
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
        padding: const EdgeInsets.symmetric(
          horizontal: 12,
          vertical: 9,
        ),
        decoration: BoxDecoration(
          color: aktif
              ? viewModel.getWarnaGrafik()
              : const Color(0xFFF6F1FB),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          title,
          style: TextStyle(
            fontSize: 11,
            fontWeight: aktif ? FontWeight.bold : FontWeight.w500,
            color: aktif
                ? Colors.white
                : const Color(0xFF9187A5),
          ),
        ),
      ),
    );
  }

  // ==========================================
  // LEGENDA GRAFIK
  // ==========================================

  Widget legenda(String title, Color color) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          Icons.circle,
          size: 11,
          color: color,
        ),
        const SizedBox(width: 5),
        Text(
          title,
          style: const TextStyle(
            fontSize: 11,
            color: Color(0xFF625875),
          ),
        ),
      ],
    );
  }

  // ==========================================
  // GRAFIK PEMERIKSAAN
  // ==========================================

  Widget buildGrowthChart() {
    final semuaData = viewModel.getCurrentData();
    final semuaTanggal = viewModel.getCurrentDates();

    final tekananDarah =
        (viewModel.isIbuHamil || viewModel.isLansia) &&
            viewModel.selectedGrafik == 1;

    final dataKedua = tekananDarah
        ? viewModel.getCurrentSecondaryData()
        : <double>[];

    final tanggalKedua = tekananDarah
        ? viewModel.getCurrentSecondaryDates()
        : <String>[];

    final data = semuaData;
    final diastolik = dataKedua;

    final jumlahTitik = data.length > diastolik.length
        ? data.length
        : diastolik.length;

    if (jumlahTitik == 0) {
      return const SizedBox(
        height: 245,
        child: Center(
          child: Text(
            'Belum ada data pemeriksaan',
            style: TextStyle(
              fontSize: 12,
              color: Color(0xFF9187A5),
            ),
          ),
        ),
      );
    }

    // ==========================================
    // TANGGAL GRAFIK
    // ==========================================

    final bulan = List<String>.generate(
      jumlahTitik,
      (index) {
        if (index < semuaTanggal.length) {
          return semuaTanggal[index];
        }

        if (index < tanggalKedua.length) {
          return tanggalKedua[index];
        }

        return '-';
      },
    );

    // ==========================================
    // WARNA GRAFIK
    // ==========================================

    final warnaGrafik = viewModel.getWarnaGrafik();

    // ==========================================
    // HITUNG NILAI MINIMUM DAN MAKSIMUM
    // ==========================================

    final nilaiSemua = <double>[
      ...data,
      if (tekananDarah) ...diastolik,
    ];

    final minimum = nilaiSemua.reduce(
      (a, b) => a < b ? a : b,
    );

    final maksimum = nilaiSemua.reduce(
      (a, b) => a > b ? a : b,
    );

    final selisih = maksimum - minimum;

    final jarak = selisih == 0
        ? (maksimum.abs() * 0.15 + 2)
        : selisih * 0.2;

    final minY = (minimum - jarak).floorToDouble();
    final maxY = (maksimum + jarak).ceilToDouble();

    final interval = (maxY - minY) / 4;

    // ==========================================
    // GARIS GRAFIK UTAMA
    // ==========================================

    final garisGrafik = <LineChartBarData>[];

    if (data.isNotEmpty) {
      garisGrafik.add(
        LineChartBarData(
          spots: List.generate(
            data.length,
            (index) => FlSpot(
              index.toDouble(),
              data[index],
            ),
          ),
          isCurved: true,
          curveSmoothness: 0.2,
          preventCurveOverShooting: true,
          color: warnaGrafik,
          barWidth: 2.5,
          dotData: FlDotData(
            show: true,
            getDotPainter: (spot, percent, barData, index) {
              return FlDotCirclePainter(
                radius: 3.5,
                color: warnaGrafik,
                strokeWidth: 1.5,
                strokeColor: Colors.white,
              );
            },
          ),
          belowBarData: BarAreaData(
            show: !tekananDarah,
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                warnaGrafik.withValues(alpha: 0.18),
                warnaGrafik.withValues(alpha: 0.01),
              ],
            ),
          ),
        ),
      );
    }

    // ==========================================
    // GARIS DIASTOLIK
    // ==========================================

    if (tekananDarah && diastolik.isNotEmpty) {
      garisGrafik.add(
        LineChartBarData(
          spots: List.generate(
            diastolik.length,
            (index) => FlSpot(
              index.toDouble(),
              diastolik[index],
            ),
          ),
          isCurved: true,
          curveSmoothness: 0.2,
          preventCurveOverShooting: true,
          color: warnaDiastolik,
          barWidth: 2.5,
          dotData: FlDotData(
            show: true,
            getDotPainter: (spot, percent, barData, index) {
              return FlDotCirclePainter(
                radius: 3.5,
                color: warnaDiastolik,
                strokeWidth: 1.5,
                strokeColor: Colors.white,
              );
            },
          ),
          belowBarData: BarAreaData(show: false),
        ),
      );
    }

    return Column(
      children: [
        // LEGENDA TEKANAN DARAH
        if (tekananDarah)
          Padding(
            padding: const EdgeInsets.only(bottom: 14),
            child: Row(
              children: [
                legenda('Sistolik', warnaGrafik),
                const SizedBox(width: 16),
                legenda('Diastolik', warnaDiastolik),
              ],
            ),
          ),

        SizedBox(
          height: 245,
          child: LineChart(
            LineChartData(
              minX: 0,
              maxX: jumlahTitik <= 1
                  ? 1
                  : (jumlahTitik - 1).toDouble(),
              minY: minY,
              maxY: maxY,
              gridData: FlGridData(
                show: true,
                drawVerticalLine: false,
                horizontalInterval: interval,
                getDrawingHorizontalLine: (value) {
                  return const FlLine(
                    color: Color(0xFFEAE5F2),
                    strokeWidth: 0.8,
                  );
                },
              ),
              borderData: FlBorderData(show: false),
              titlesData: FlTitlesData(
                topTitles: const AxisTitles(
                  sideTitles: SideTitles(showTitles: false),
                ),
                rightTitles: const AxisTitles(
                  sideTitles: SideTitles(showTitles: false),
                ),
                bottomTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    interval: 1,
                    reservedSize: 30,
                    getTitlesWidget: (value, meta) {
                      final index = value.toInt();

                      if (index < 0 ||
                          index >= bulan.length ||
                          value != index.toDouble()) {
                        return const SizedBox();
                      }

                      return SideTitleWidget(
                        axisSide: meta.axisSide,
                        space: 8,
                        child: Text(
                          bulan[index],
                          style: const TextStyle(
                            fontSize: 10,
                            color: Color(0xFF9187A5),
                          ),
                        ),
                      );
                    },
                  ),
                ),
                leftTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    reservedSize: 58,
                    interval: interval,
                    getTitlesWidget: (value, meta) {
                      if (value <= minY + 0.001 ||
                          value >= maxY - 0.001) {
                        return const SizedBox();
                      }

                      return SideTitleWidget(
                        axisSide: meta.axisSide,
                        space: 5,
                        child: Text(
                          value.toStringAsFixed(1),
                          style: const TextStyle(
                            fontSize: 9,
                            color: Color(0xFF9187A5),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),
              lineTouchData: LineTouchData(
                enabled: true,
                touchTooltipData: LineTouchTooltipData(
                  getTooltipColor: (spot) {
                    return const Color(0xFF49376B);
                  },
                  getTooltipItems: (spots) {
                    return spots.map((spot) {
                      final index = spot.x.toInt();

                      if (index < 0 || index >= bulan.length) {
                        return null;
                      }

                      String namaGaris;

                      if (tekananDarah) {
                        namaGaris = spot.barIndex == 0
                            ? 'Sistolik'
                            : 'Diastolik';
                      } else {
                        namaGaris = viewModel
                            .jenisGrafik[viewModel.selectedGrafik];
                      }

                      return LineTooltipItem(
                        '${bulan[index]}\n'
                        '$namaGaris: '
                        '${spot.y.toStringAsFixed(1)} '
                        '${viewModel.getCurrentUnit()}',
                        const TextStyle(
                          color: Colors.white,
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                        ),
                      );
                    }).toList();
                  },
                ),
              ),
              lineBarsData: garisGrafik,
            ),
            duration: const Duration(milliseconds: 650),
            curve: Curves.easeInOutCubic,
          ),
        ),
      ],
    );
  }

  // ==========================================
  // INFORMASI PESERTA BERDASARKAN KATEGORI
  // ==========================================

  Widget buildInformasiPeserta(Peserta peserta) {
    final nik = nilaiDetail(peserta, ['nik'], fallback: peserta.nik);
    final tanggalLahir = tanggalUntukForm(
      nilaiDetail(
        peserta,
        ['tanggalLahir'],
        fallback: peserta.tanggalLahir,
      ),
    );
    final jenisKelamin = nilaiDetail(
      peserta,
      ['jenisKelamin'],
      fallback: peserta.jenisKelamin,
    );
    final namaOrangTua = nilaiDetail(
      peserta,
      ['namaOrangTua', 'namaWali'],
      fallback: peserta.namaOrangTua,
    );
    final alamat = nilaiDetail(peserta, ['alamat'], fallback: peserta.alamat);
    final noTelepon = nilaiDetail(
      peserta,
      ['noTelepon', 'nomorTelepon'],
      fallback: peserta.noTelepon,
    );
    final kontakKeluarga = nilaiDetail(
      peserta,
      ['kontakKeluarga', 'noTeleponWali'],
      fallback: peserta.kontakKeluarga,
    );
    final kehamilanKe = nilaiDetail(
      peserta,
      ['kehamilanKe'],
      fallback: peserta.kehamilanKe?.toString() ?? '',
    );

    if (viewModel.isBalita) {
      return Column(
        children: [
          infoRow('NIK', nik),
          infoRow('Tanggal Lahir', tanggalLahir),
          infoRow('Jenis Kelamin', formatJenisKelamin(jenisKelamin)),
          infoRow('Nama Orang Tua', namaOrangTua),
          infoRow('Alamat', alamat),
        ],
      );
    }

    if (viewModel.isIbuHamil) {
      return Column(
        children: [
          infoRow('NIK', nik),
          infoRow('Tanggal Lahir', tanggalLahir),
          infoRow(
            'Kehamilan Ke-',
            kehamilanKe,
          ),
          infoRow('Alamat', alamat),
          infoRow('Nomor Kontak', noTelepon),
        ],
      );
    }

    if (viewModel.isLansia) {
      return Column(
        children: [
          infoRow('NIK', nik),
          infoRow('Tanggal Lahir', tanggalLahir),
          infoRow('Jenis Kelamin', formatJenisKelamin(jenisKelamin)),
          infoRow('Alamat', alamat),
          infoRow('Nomor Kontak', noTelepon),
          infoRow('Kontak Keluarga', kontakKeluarga),
        ],
      );
    }

    return Column(
      children: [
        infoRow('NIK', nik),
        infoRow('Tanggal Lahir', tanggalLahir),
        infoRow('Jenis Kelamin', formatJenisKelamin(jenisKelamin)),
        infoRow('Nama Orang Tua', namaOrangTua),
        infoRow('Alamat', alamat),
      ],
    );
  }

  // ==========================================
  // FORMAT JENIS KELAMIN
  // ==========================================

  String formatJenisKelamin(String value) {
    switch (value.toUpperCase()) {
      case 'LAKI_LAKI':
        return 'Laki-laki';

      case 'PEREMPUAN':
        return 'Perempuan';

      default:
        return value.isEmpty ? '-' : value;
    }
  }


  // ==========================================
  // MEMBACA DATA TERBARU DARI BACKEND
  // ==========================================

  String nilaiDetail(
    Peserta peserta,
    List<String> keys, {
    String fallback = '',
  }) {
    final detail = viewModel.detailPeserta;

    for (final key in keys) {
      final value = detail[key];
      if (value != null && value.toString().trim().isNotEmpty) {
        return value.toString();
      }
    }

    return fallback;
  }

  String tanggalUntukForm(String value) {
    if (value.isEmpty || value == '-') return '';
    final parsed = DateTime.tryParse(value);
    if (parsed == null) return value;

    return '${parsed.day.toString().padLeft(2, '0')}-'
        '${parsed.month.toString().padLeft(2, '0')}-'
        '${parsed.year}';
  }

  String? tanggalKeIso(String value) {
    final input = value.trim();
    if (input.isEmpty) return null;

    DateTime? parsed = DateTime.tryParse(input);

    if (parsed == null) {
      final parts = input.split('-');
      if (parts.length == 3) {
        // Format yang ditampilkan pada form: dd-MM-yyyy.
        final hari = int.tryParse(parts[0]);
        final bulan = int.tryParse(parts[1]);
        final tahun = int.tryParse(parts[2]);

        if (hari != null && bulan != null && tahun != null) {
          parsed = DateTime.tryParse(
            '${tahun.toString().padLeft(4, '0')}-'
            '${bulan.toString().padLeft(2, '0')}-'
            '${hari.toString().padLeft(2, '0')}',
          );
        }
      }
    }

    if (parsed == null) return null;

    return '${parsed.year.toString().padLeft(4, '0')}-'
        '${parsed.month.toString().padLeft(2, '0')}-'
        '${parsed.day.toString().padLeft(2, '0')}T00:00:00.000Z';
  }

  Widget fieldEdit(
    String label,
    TextEditingController controller, {
    TextInputType keyboardType = TextInputType.text,
    String? hint,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextField(
        controller: controller,
        keyboardType: keyboardType,
        decoration: InputDecoration(
          labelText: label,
          hintText: hint,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 13,
            vertical: 12,
          ),
        ),
      ),
    );
  }

  Future<void> tampilkanDialogEdit(Peserta peserta) async {
    final namaController = TextEditingController(
      text: nilaiDetail(peserta, ['nama'], fallback: peserta.nama),
    );
    final nikController = TextEditingController(
      text: nilaiDetail(peserta, ['nik'], fallback: peserta.nik),
    );
    final tanggalController = TextEditingController(
      text: tanggalUntukForm(
        nilaiDetail(
          peserta,
          ['tanggalLahir'],
          fallback: peserta.tanggalLahir,
        ),
      ),
    );
    final alamatController = TextEditingController(
      text: nilaiDetail(peserta, ['alamat'], fallback: peserta.alamat),
    );
    final namaOrangTuaController = TextEditingController(
      text: nilaiDetail(
        peserta,
        ['namaOrangTua', 'namaWali'],
        fallback: peserta.namaOrangTua,
      ),
    );
    final noTeleponController = TextEditingController(
      text: nilaiDetail(
        peserta,
        ['noTelepon', 'nomorTelepon'],
        fallback: peserta.noTelepon,
      ),
    );
    final kontakKeluargaController = TextEditingController(
      text: nilaiDetail(
        peserta,
        ['kontakKeluarga', 'noTeleponWali'],
        fallback: peserta.kontakKeluarga,
      ),
    );
    final kehamilanController = TextEditingController(
      text: nilaiDetail(
        peserta,
        ['kehamilanKe'],
        fallback: peserta.kehamilanKe?.toString() ?? '',
      ),
    );

    String jenisKelamin = nilaiDetail(
      peserta,
      ['jenisKelamin'],
      fallback: peserta.jenisKelamin,
    ).toUpperCase();
    if (jenisKelamin == 'LAKI-LAKI') jenisKelamin = 'LAKI_LAKI';
    if (jenisKelamin != 'LAKI_LAKI' && jenisKelamin != 'PEREMPUAN') {
      jenisKelamin = 'PEREMPUAN';
    }

    final formKey = GlobalKey<FormState>();

    final berhasil = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (contextDialog, setDialogState) {
            return AlertDialog(
              title: const Text(
                'Edit Data Peserta',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              content: SizedBox(
                width: 420,
                child: SingleChildScrollView(
                  child: Form(
                    key: formKey,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        fieldEdit('Nama Lengkap', namaController),
                        fieldEdit(
                          'NIK',
                          nikController,
                          keyboardType: TextInputType.number,
                        ),
                        fieldEdit(
                          'Tanggal Lahir',
                          tanggalController,
                          hint: 'dd-mm-yyyy',
                        ),
                        if (viewModel.isBalita || viewModel.isLansia)
                          DropdownButtonFormField<String>(
                            value: jenisKelamin,
                            decoration: InputDecoration(
                              labelText: 'Jenis Kelamin',
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            items: const [
                              DropdownMenuItem(
                                value: 'LAKI_LAKI',
                                child: Text('Laki-laki'),
                              ),
                              DropdownMenuItem(
                                value: 'PEREMPUAN',
                                child: Text('Perempuan'),
                              ),
                            ],
                            onChanged: (value) {
                              if (value != null) {
                                setDialogState(() {
                                  jenisKelamin = value;
                                });
                              }
                            },
                          ),
                        if (viewModel.isBalita)
                          Padding(
                            padding: const EdgeInsets.only(top: 12),
                            child: fieldEdit(
                              'Nama Orang Tua',
                              namaOrangTuaController,
                            ),
                          ),
                        if (viewModel.isIbuHamil)
                          fieldEdit(
                            'Kehamilan Ke-',
                            kehamilanController,
                            keyboardType: TextInputType.number,
                          ),
                        if (viewModel.isIbuHamil || viewModel.isLansia)
                          fieldEdit(
                            'Nomor Kontak',
                            noTeleponController,
                            keyboardType: TextInputType.phone,
                          ),
                        if (viewModel.isLansia)
                          fieldEdit(
                            'Kontak Keluarga',
                            kontakKeluargaController,
                            keyboardType: TextInputType.phone,
                          ),
                        fieldEdit('Alamat', alamatController),
                        const Align(
                          alignment: Alignment.centerLeft,
                          child: Text(
                            'Tanggal lahir gunakan format dd-mm-yyyy.',
                            style: TextStyle(
                              fontSize: 11,
                              color: Colors.black54,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(dialogContext, false),
                  child: const Text('Batal'),
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: warnaUtama,
                    foregroundColor: Colors.white,
                  ),
                  onPressed: () async {
                    if (namaController.text.trim().isEmpty ||
                        nikController.text.trim().isEmpty ||
                        tanggalController.text.trim().isEmpty ||
                        alamatController.text.trim().isEmpty) {
                      ScaffoldMessenger.of(contextDialog).showSnackBar(
                        const SnackBar(
                          content: Text('Lengkapi data wajib terlebih dahulu.'),
                        ),
                      );
                      return;
                    }

                    final tanggalIso = tanggalKeIso(tanggalController.text);
                    if (tanggalIso == null) {
                      ScaffoldMessenger.of(contextDialog).showSnackBar(
                        const SnackBar(
                          content: Text('Format tanggal lahir tidak valid.'),
                        ),
                      );
                      return;
                    }

                    final data = <String, dynamic>{
                      'nama': namaController.text.trim(),
                      'nik': nikController.text.trim(),
                      'tanggalLahir': tanggalIso,
                      'alamat': alamatController.text.trim(),
                    };

                    if (viewModel.isBalita || viewModel.isLansia) {
                      data['jenisKelamin'] = jenisKelamin;
                    }

                    if (viewModel.isBalita) {
                      data['namaOrangTua'] =
                          namaOrangTuaController.text.trim();
                    }

                    if (viewModel.isIbuHamil) {
                      final kehamilan =
                          int.tryParse(kehamilanController.text.trim());
                      if (kehamilan == null || kehamilan < 1) {
                        ScaffoldMessenger.of(contextDialog).showSnackBar(
                          const SnackBar(
                            content: Text('Isi urutan kehamilan dengan benar.'),
                          ),
                        );
                        return;
                      }
                      data['kehamilanKe'] = kehamilan;
                      data['noTelepon'] = noTeleponController.text.trim();
                    }

                    if (viewModel.isLansia) {
                      data['noTelepon'] = noTeleponController.text.trim();
                      data['kontakKeluarga'] =
                          kontakKeluargaController.text.trim();
                    }

                    final sukses = await viewModel.updatePeserta(data);

                    if (!mounted) return;

                    if (sukses) {
                      Navigator.pop(dialogContext, true);
                    } else {
                      ScaffoldMessenger.of(contextDialog).showSnackBar(
                        SnackBar(
                          content: Text(
                            viewModel.actionError ??
                                'Gagal memperbarui data peserta.',
                          ),
                        ),
                      );
                    }
                  },
                  child: viewModel.savingPeserta
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Text('Simpan'),
                ),
              ],
            );
          },
        );
      },
    );

    namaController.dispose();
    nikController.dispose();
    tanggalController.dispose();
    alamatController.dispose();
    namaOrangTuaController.dispose();
    noTeleponController.dispose();
    kontakKeluargaController.dispose();
    kehamilanController.dispose();

    if (berhasil == true && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Data peserta berhasil diperbarui.'),
          backgroundColor: Colors.green,
        ),
      );
    }
  }

  Future<void> konfirmasiHapusPeserta() async {
    final konfirmasi = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Hapus Peserta'),
          content: const Text(
            'Apakah kamu yakin ingin menghapus data peserta ini? '
            'Data yang sudah dihapus tidak dapat ditampilkan kembali.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Batal'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
              ),
              onPressed: () => Navigator.pop(dialogContext, true),
              child: const Text('Hapus'),
            ),
          ],
        );
      },
    );

    if (konfirmasi != true || !mounted) return;

    final sukses = await viewModel.hapusPeserta();

    if (!mounted) return;

    if (sukses) {
      Navigator.pop(context, true);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            viewModel.actionError ?? 'Gagal menghapus peserta.',
          ),
          duration: const Duration(seconds: 4),
        ),
      );
    }
  }

  Widget tombolAksiPeserta(Peserta peserta) {
    return Row(
      children: [
        Expanded(
          child: OutlinedButton.icon(
            onPressed: viewModel.savingPeserta || viewModel.deletingPeserta
                ? null
                : () => tampilkanDialogEdit(peserta),
            icon: const Icon(Icons.edit_outlined, size: 18),
            label: const Text('Edit'),
            style: OutlinedButton.styleFrom(
              foregroundColor: warnaUtama,
              side: const BorderSide(color: warnaUtama),
              padding: const EdgeInsets.symmetric(vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: ElevatedButton.icon(
            onPressed: viewModel.savingPeserta || viewModel.deletingPeserta
                ? null
                : konfirmasiHapusPeserta,
            icon: viewModel.deletingPeserta
                ? const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                : const Icon(Icons.delete_outline, size: 18),
            label: const Text('Hapus'),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
        ),
      ],
    );
  }

  // ==========================================
  // BUILD HALAMAN
  // ==========================================

  @override
  Widget build(BuildContext context) {
    final peserta = widget.peserta;

    return AnimatedBuilder(
      animation: viewModel,
      builder: (context, child) {
        return Scaffold(
          backgroundColor: Colors.white,
          appBar: AppBar(
            backgroundColor: Colors.white,
            elevation: 0,
            leading: IconButton(
              icon: const Icon(
                Icons.arrow_back,
                color: Colors.black,
                size: 30,
              ),
              onPressed: () => Navigator.pop(context),
            ),
          ),
          body: viewModel.loadingDetail
              ? const Center(
                  child: CircularProgressIndicator(
                    color: warnaUtama,
                  ),
                )
              : viewModel.errorDetail != null
                  ? Center(
                      child: Padding(
                        padding: const EdgeInsets.all(24),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.error_outline,
                              color: Colors.red,
                              size: 36,
                            ),
                            const SizedBox(height: 10),
                            const Text(
                              'Gagal memuat detail peserta',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              viewModel.errorDetail!,
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: 10),
                            ElevatedButton(
                              onPressed: viewModel.muatDetailPeserta,
                              child: const Text('Coba Lagi'),
                            ),
                          ],
                        ),
                      ),
                    )
                  : SingleChildScrollView(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 24,
                        vertical: 12,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Center(
                            child: Text(
                              'Profil Peserta',
                              style: TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),

                          const SizedBox(height: 35),

                          // ==========================================
                          // KARTU PROFIL PESERTA
                          // ==========================================

                          Container(
                            decoration: BoxDecoration(
                              border: Border.all(color: Colors.black54),
                              borderRadius: BorderRadius.circular(15),
                            ),
                            child: Column(
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(20),
                                  decoration: BoxDecoration(
                                    border: Border.all(color: Colors.black54),
                                    borderRadius: BorderRadius.circular(15),
                                    color: Colors.white,
                                  ),
                                  child: Row(
                                    children: [
                                      CircleAvatar(
                                        radius: 35,
                                        backgroundColor: peserta.warnaAvatar,
                                        child: Icon(
                                          peserta.avatar,
                                          size: 38,
                                          color: Colors.white,
                                        ),
                                      ),
                                      const SizedBox(width: 20),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              nilaiDetail(
                                                peserta,
                                                ['nama'],
                                                fallback: peserta.nama,
                                              ),
                                              style: const TextStyle(
                                                fontSize: 18,
                                                fontWeight: FontWeight.bold,
                                              ),
                                            ),
                                            Text(
                                              peserta.kategori,
                                              style: const TextStyle(
                                                fontSize: 13,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                ),

                                Padding(
                                  padding: const EdgeInsets.all(20),
                                  child: Column(
                                    children: [
                                      buildInformasiPeserta(peserta),
                                      const SizedBox(height: 18),
                                      tombolAksiPeserta(peserta),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),

                          const SizedBox(height: 12),

                          // ==========================================
                          // RIWAYAT PEMERIKSAAN
                          // ==========================================

                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(15),
                            decoration: BoxDecoration(
                              border: Border.all(color: Colors.black54),
                              borderRadius: BorderRadius.circular(15),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'Riwayat Pemeriksaan',
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                const Text(
                                  'Terakhir diperiksa',
                                  style: TextStyle(fontSize: 13),
                                ),
                                Text(
                                  viewModel.terakhirDiperiksa,
                                  style: const TextStyle(fontSize: 13),
                                ),
                              ],
                            ),
                          ),

                          const SizedBox(height: 12),

                          // ==========================================
                          // KARTU GRAFIK
                          // ==========================================

                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              border: Border.all(
                                color: const Color(0xFFD4DBF5),
                              ),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  viewModel.isLansia
                                      ? 'Grafik Pemantauan Kesehatan'
                                      : viewModel.isIbuHamil
                                          ? 'Grafik Pemantauan Kehamilan'
                                          : 'Grafik Pertumbuhan',
                                  style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.black,
                                  ),
                                ),

                                const SizedBox(height: 15),

                                // TAB GRAFIK
                                SingleChildScrollView(
                                  scrollDirection: Axis.horizontal,
                                  child: Row(
                                    children: List.generate(
                                      viewModel.jenisGrafik.length,
                                      (index) => grafikTab(
                                        viewModel.jenisGrafik[index],
                                        index,
                                      ),
                                    ),
                                  ),
                                ),

                                const SizedBox(height: 18),

                                // FILTER PERIODE
                                SingleChildScrollView(
                                  scrollDirection: Axis.horizontal,
                                  child: Row(
                                    children: [
                                      tombolPeriode('3 Bulan', 3),
                                      const SizedBox(width: 6),
                                      tombolPeriode('6 Bulan', 6),
                                      const SizedBox(width: 6),
                                      tombolPeriode('12 Bulan', 12),
                                    ],
                                  ),
                                ),

                                const SizedBox(height: 16),

                                buildGrowthChart(),

                                const SizedBox(height: 12),

                                const Row(
                                  children: [
                                    Icon(
                                      Icons.info_outline,
                                      size: 14,
                                      color: warnaUtama,
                                    ),
                                    SizedBox(width: 7),
                                    Expanded(
                                      child: Text(
                                        'Grafik berdasarkan data pemeriksaan peserta.',
                                        style: TextStyle(
                                          fontSize: 10,
                                          color: Color(0xFF9187A5),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
        );
      },
    );
  }

  // ==========================================
  // BARIS INFORMASI
  // ==========================================

  Widget infoRow(String label, String value) {
    final isi = value.trim().isEmpty ? '-' : value;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 105,
            child: Text(
              label,
              style: const TextStyle(fontSize: 12),
            ),
          ),
          const Text(
            ': ',
            style: TextStyle(fontSize: 12),
          ),
          Expanded(
            child: Text(
              isi,
              style: const TextStyle(fontSize: 12),
            ),
          ),
        ],
      ),
    );
  }
}

// ==========================================
// GRAFIK PAINTER LAMA
// ==========================================

class GrafikPainter extends CustomPainter {
  final List<double> values;
  final int jenis;

  GrafikPainter({
    required this.values,
    required this.jenis,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final gridPaint = Paint()
      ..color = const Color(0xFFABB7FF)
      ..strokeWidth = 0.8;

    final linePaint = Paint()
      ..color = const Color(0xFF818DDC)
      ..strokeWidth = 1.5;

    final dotPaint = Paint()
      ..color = const Color(0xFF818DDC);

    const left = 30.0;
    const top = 10.0;
    final right = size.width - 8;
    final bottom = size.height - 28;

    for (int i = 0; i <= 3; i++) {
      final y = top + (bottom - top) * i / 3;

      canvas.drawLine(
        Offset(left, y),
        Offset(right, y),
        gridPaint,
      );
    }

    if (values.isEmpty) return;

    final minValue = values.reduce(
      (a, b) => a < b ? a : b,
    );

    final maxValue = values.reduce(
      (a, b) => a > b ? a : b,
    );

    final range = maxValue - minValue;
    final points = <Offset>[];

    for (int i = 0; i < values.length; i++) {
      final x = left +
          (right - left) *
              (values.length == 1
                  ? 0.5
                  : i / (values.length - 1));

      canvas.drawLine(
        Offset(x, top),
        Offset(x, bottom),
        gridPaint,
      );

      final normalized = range == 0
          ? 0.5
          : (values[i] - minValue) / range;

      final y = bottom -
          15 -
          normalized * (bottom - top - 30);

      points.add(Offset(x, y));

      final label = TextPainter(
        text: TextSpan(
          text: ['Jan', 'Feb', 'Mar', 'Apr', 'Mei'][i % 5],
          style: const TextStyle(
            color: Color(0xFF818DDC),
            fontSize: 10,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();

      label.paint(
        canvas,
        Offset(x - label.width / 2, bottom + 8),
      );
    }

    for (int i = 0; i < points.length - 1; i++) {
      canvas.drawLine(
        points[i],
        points[i + 1],
        linePaint,
      );
    }

    for (final point in points) {
      canvas.drawCircle(point, 3.5, dotPaint);
    }
  }

  @override
  bool shouldRepaint(covariant GrafikPainter oldDelegate) {
    return oldDelegate.values != values ||
        oldDelegate.jenis != jenis;
  }
}