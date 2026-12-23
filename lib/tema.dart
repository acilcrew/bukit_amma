import 'package:flutter/material.dart';

class Warna {
  static const tinta = Color(0xFF14305A);
  static const langit = Color(0xFFBDE3F0);
  static const matahari = Color(0xFFFFB81C);
  static const matahariTua = Color(0xFFC98300);
  static const hijau = Color(0xFF1F7A4D);
  static const hijauTua = Color(0xFF14613C);
  static const merah = Color(0xFFD12F5B);
  static const merahTua = Color(0xFF8F1A3A);
  static const bayangan = Color(0xFFA5D3E4);
  static const garis = Color(0xFFDCEBF2);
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
    color: warna);

/// Tombol besar dengan bayangan padat di bawahnya.
class TombolBesar extends StatelessWidget {
  const TombolBesar({
    super.key,
    required this.teks,
    required this.onTap,
    this.warna = Colors.white,
    this.bayangan = Warna.bayangan,
    this.warnaTeks = Warna.tinta,
    this.tinggi = 56,
  });

  final String teks;
  final VoidCallback onTap;
  final Color warna;
  final Color bayangan;
  final Color warnaTeks;
  final double tinggi;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(22);
    return Container(
      decoration: BoxDecoration(
        borderRadius: radius,
        boxShadow: [BoxShadow(color: bayangan, offset: const Offset(0, 6))],
      ),
      child: Material(
        color: warna,
        borderRadius: radius,
        child: InkWell(
          onTap: onTap,
          borderRadius: radius,
          child: SizedBox(
            height: tinggi,
            width: double.infinity,
            child: Center(child: Text(teks, style: judul(22, warna: warnaTeks))),
          ),
        ),
      ),
    );
  }
}

/// Tombol bulat, dipakai untuk kembali dan kontrol pemutar.
class TombolBulat extends StatelessWidget {
  const TombolBulat({
    super.key,
    required this.ikon,
    required this.label,
    required this.onTap,
    this.ukuran = 52,
    this.warna = Colors.white,
    this.warnaIkon = Warna.tinta,
  });

  final IconData ikon;
  final String label;
  final VoidCallback onTap;
  final double ukuran;
  final Color warna;
  final Color warnaIkon;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: label,
      child: Material(
        color: warna,
        shape: const CircleBorder(),
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: onTap,
          child: SizedBox.square(
            dimension: ukuran,
            child: Icon(ikon, size: ukuran * .55, color: warnaIkon),
          ),
        ),
      ),
    );
  }
}
