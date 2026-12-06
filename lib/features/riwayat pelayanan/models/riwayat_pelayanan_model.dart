
class RiwayatPelayananModel {
  final String id;
  final String pesertaId;

  // Detail Pendaftaran
  final String nomorAntrean;
  final String kategoriLayanan;
  final String waktuDaftar;

  // Identitas
  final String name;
  final String category;
  final String date;
  final String location;
  final String avatar;

  // Data umum / Balita
  final String beratBadan;
  final String tinggiBadan;
  final String lingkarKepala;
  final String statusPertumbuhan;
  final String jenisVaksin;
  final String dosisKe;

  // Data khusus Ibu Hamil
  final String tekananDarah;
  final String usiaKehamilan;
  final String kehamilanKe;
  final String lila;
  final String imunisasiTT;
  final String tabletTambahDarah;
  final String pemberianPmt;

  // Data khusus Lansia
  final String gulaDarah;
  final String denyutNadi;
  final String asamUrat;
  final String keluhanUtama;
  final String riwayatPenyakit;

  // Catatan umum
  final String catatan;
  final String status;

  RiwayatPelayananModel({
    required this.id,
    required this.pesertaId,
    this.nomorAntrean = '-',
    this.kategoriLayanan = '-',
    this.waktuDaftar = '-',
    required this.name,
    required this.category,
    required this.date,
    required this.location,
    required this.avatar,

    // Balita
    this.beratBadan = '-',
    this.tinggiBadan = '-',
    this.lingkarKepala = '-',
    this.statusPertumbuhan = '-',
    this.jenisVaksin = '-',
    this.dosisKe = '-',

    // Ibu Hamil
    this.tekananDarah = '-',
    this.usiaKehamilan = '-',
    this.kehamilanKe = '-',
    this.lila = '-',
    this.imunisasiTT = '-',
    this.tabletTambahDarah = '-',
    this.pemberianPmt = '-',

    // Lansia
    this.gulaDarah = '-',
    this.denyutNadi = '-',
    this.asamUrat = '-',
    this.keluhanUtama = '-',
    this.riwayatPenyakit = '-',

    required this.catatan,
    required this.status,
  });

  factory RiwayatPelayananModel.fromJson(
    Map<String, dynamic> json,
  ) {
    final peserta =
        json['peserta'] as Map<String, dynamic>? ?? {};

    final jadwal =
        json['jadwal'] as Map<String, dynamic>? ?? {};

    // Mengambil data antrean
    Map<String, dynamic> antrean = {};

    if (json['antrean'] is Map<String, dynamic>) {
      antrean = json['antrean'] as Map<String, dynamic>;
    } else if (json['antrean'] is List &&
        (json['antrean'] as List).isNotEmpty) {
      final first = (json['antrean'] as List).first;

      if (first is Map<String, dynamic>) {
        antrean = first;
      }
    }

    final rawKategori =
        peserta['kategori']?.toString() ?? '';

    final formattedKategori = _formatKategori(rawKategori);

    final rawNoAntrean =
        json['noAntrean'] ?? antrean['noAntrean'];

    final rawWaktuDaftar =
        antrean['tanggal'] ??
        antrean['createdAt'] ??
        json['createdAt'];

    return RiwayatPelayananModel(
      id: json['id']?.toString() ?? '',
      pesertaId: json['pesertaId']?.toString() ?? '',

      // Detail Pendaftaran
      nomorAntrean: rawNoAntrean?.toString() ?? '-',
      kategoriLayanan: formattedKategori == '-'
          ? '-'
          : 'Pemeriksaan $formattedKategori',
      waktuDaftar: _formatWaktu(
        rawWaktuDaftar?.toString() ?? '',
      ),

      // Identitas
      name: peserta['nama']?.toString() ?? '-',
      category: formattedKategori,
      date: _formatTanggal(
        json['tanggalPemeriksaan']?.toString() ?? '',
      ),
      location: jadwal['lokasi']?.toString() ?? '-',
      avatar: 'assets/images/avatar_raka.png',

      // Data Balita
      beratBadan: _formatNilai(json['beratBadan'], 'kg'),
      tinggiBadan: _formatNilai(json['tinggiBadan'], 'cm'),
      lingkarKepala: _formatNilai(
        json['lingkarKepala'],
        'cm',
      ),
      statusPertumbuhan:
          _formatText(json['statusPertumbuhan']),
      jenisVaksin: _formatText(json['jenisVaksin']),
      dosisKe: json['dosisKe'] != null
          ? 'Dosis ke-${json['dosisKe']}'
          : '-',

      // Data Ibu Hamil
      tekananDarah: _formatTekananDarah(
        json['tekananSistolik'],
        json['tekananDiastolik'],
      ),
      usiaKehamilan: _formatNilai(
        json['usiaKehamilan'],
        'minggu',
      ),
      kehamilanKe: peserta['kehamilanKe'] != null
          ? 'Ke-${peserta['kehamilanKe']}'
          : '-',
      lila: _formatNilai(
        json['lingkarLenganAtas'],
        'cm',
      ),

      // Field baru dari backend
      imunisasiTT: _formatText(json['imunisasiTT']),

      // jumlahTTD adalah field terbaru.
      // pemberianTTD digunakan sebagai fallback data lama.
      tabletTambahDarah: _formatText(
        json['jumlahTTD'] ?? json['pemberianTTD'],
      ),

      pemberianPmt: _formatBoolean(
        json['pemberianPMT'],
      ),

      // Data Lansia
      gulaDarah: _formatNilai(
        json['gulaDarah'],
        'mg/dL',
      ),
      denyutNadi: _formatNilai(
        json['denyutNadi'],
        'bpm',
      ),
      asamUrat: _formatNilai(
        json['asamUrat'],
        'mg/dL',
      ),
      keluhanUtama: _formatText(json['keluhanUtama']),
      riwayatPenyakit: _formatText(
        json['riwayatPenyakit'],
      ),

      // Catatan dan Status
      catatan: _formatText(json['catatan']),
      status: json['statusPemeriksaan']?.toString() ?? '-',
    );
  }

  static String _formatText(dynamic nilai) {
    if (nilai == null) return '-';

    final hasil = nilai.toString().trim();

    return hasil.isEmpty ? '-' : hasil;
  }

  static String _formatBoolean(dynamic nilai) {
    if (nilai == null) return '-';

    if (nilai == true || nilai.toString() == 'true') {
      return 'Ya';
    }

    if (nilai == false || nilai.toString() == 'false') {
      return 'Tidak';
    }

    return nilai.toString();
  }

  static String _formatTekananDarah(
    dynamic sistolik,
    dynamic diastolik,
  ) {
    if (sistolik == null && diastolik == null) {
      return '-';
    }

    final s = _bersihkanAngka(sistolik);
    final d = _bersihkanAngka(diastolik);

    if (s == '-' && d == '-') return '-';

    return '$s/$d mmHg';
  }

  static String _bersihkanAngka(dynamic nilai) {
    if (nilai == null) return '-';

    final s = nilai.toString().trim();

    if (s.isEmpty) return '-';

    final parsed = double.tryParse(s);

    if (parsed != null && parsed == parsed.toInt()) {
      return parsed.toInt().toString();
    }

    return s;
  }

  static String _formatKategori(String kategori) {
    switch (kategori.toUpperCase()) {
      case 'BALITA':
        return 'Balita';
      case 'IBU_HAMIL':
        return 'Ibu Hamil';
      case 'LANSIA':
        return 'Lansia';
      default:
        return kategori.isEmpty ? '-' : kategori;
    }
  }

  static String _formatNilai(
    dynamic nilai,
    String satuan,
  ) {
    if (nilai == null) return '-';

    final bersih = _bersihkanAngka(nilai);

    if (bersih == '-') return '-';

    return '$bersih $satuan';
  }

  static String _formatWaktu(String tanggal) {
    if (tanggal.isEmpty) return '-';

    final parsed = DateTime.tryParse(tanggal);

    if (parsed == null) return tanggal;

    final local = parsed.toLocal();

    final hh = local.hour.toString().padLeft(2, '0');
    final mm = local.minute.toString().padLeft(2, '0');

    return '$hh.$mm WIB';
  }

  static String _formatTanggal(String tanggal) {
    if (tanggal.isEmpty) return '-';

    final parsed = DateTime.tryParse(tanggal);

    if (parsed == null) return tanggal;

    const bulan = [
      'Januari',
      'Februari',
      'Maret',
      'April',
      'Mei',
      'Juni',
      'Juli',
      'Agustus',
      'September',
      'Oktober',
      'November',
      'Desember',
    ];

    return '${parsed.day} ${bulan[parsed.month - 1]} ${parsed.year}';
  }
}
