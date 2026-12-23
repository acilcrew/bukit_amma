import 'package:flutter/material.dart';

class Warna {
  static const tinta = Color(0xFF14305A);
  static const langit = Color(0xFFBDE3F0);
  static const krem = Color(0xFFFFE3A3);
  static const matahari = Color(0xFFFFB81C);
  static const matahariTua = Color(0xFFC98300);
  static const hijau = Color(0xFF1F7A4D);
  static const hijauTua = Color(0xFF14613C);
  static const hijauMuda = Color(0xFF9AD48A);
  static const merah = Color(0xFFD12F5B);
  static const merahTua = Color(0xFF8F1A3A);
  static const bayangan = Color(0xFFA5D3E4);
  static const garis = Color(0xFFDCEBF2);
  static const malam = Color(0xFF1B2F66);
  static const malamTua = Color(0xFF14234D);
}

TextStyle judul(double ukuran,
        {Color warna = Warna.tinta, FontWeight tebal = FontWeight.w800}) =>
    TextStyle(
        fontFamily: 'Grandstander',
        fontWeight: tebal,
        fontSize: ukuran,
        height: 1.1,
        color: warna);

TextStyle mushaf(double ukuran, {Color warna = Warna.tinta}) => TextStyle(
    fontFamily: 'Mushaf',
    fontWeight: FontWeight.w500,
    fontSize: ukuran,
    height: 1.8,
    // cv62 = kasrah tetap di bawah huruf walau ada tasydid
    fontFeatures: const [FontFeature('cv62', 1)],
    color: warna);
