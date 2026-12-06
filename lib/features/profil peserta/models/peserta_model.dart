
import 'package:flutter/material.dart';

class Peserta {
  final String id;
  final String nama;
  final String kategori;
  final String tanggalLahir;
  final String jenisKelamin;
  final String namaOrangTua;
  final String nik;
  final String terakhirDiperiksa;

  // Informasi tambahan peserta
  final String alamat;
  final String noTelepon;
  final String kontakKeluarga;
  final int? kehamilanKe;

  final IconData avatar;
  final Color warnaAvatar;

  // Data grafik
  final List<double> berat;
  final List<double> tinggiBadan;
  final List<double> lingkarKepala;

  // Data tekanan darah
  final List<double> sistolik;
  final List<double> diastolik;

  // Data kesehatan lainnya
  final List<double> gulaDarah;
  final List<double> denyutNadi;

  const Peserta({
    required this.id,
    required this.nama,
    required this.kategori,
    required this.tanggalLahir,
    required this.jenisKelamin,
    required this.namaOrangTua,
    required this.nik,
    required this.terakhirDiperiksa,
    required this.avatar,
    required this.warnaAvatar,
    required this.berat,
    required this.tinggiBadan,
    required this.lingkarKepala,

    this.alamat = '',
    this.noTelepon = '',
    this.kontakKeluarga = '',
    this.kehamilanKe,

    this.sistolik = const [],
    this.diastolik = const [],
    this.gulaDarah = const [],
    this.denyutNadi = const [],
  });
}
