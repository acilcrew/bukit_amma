import 'package:flutter/material.dart';

import '../tema.dart';

/// Tombol besar dengan bayangan padat di bawahnya.
/// Jika [onTap] null, tombol tampil pudar dan tidak bisa ditekan.
class TombolBesar extends StatelessWidget {
  const TombolBesar({
    super.key,
    required this.teks,
    required this.onTap,
    this.warna = Colors.white,
    this.bayangan = Warna.bayangan,
    this.warnaTeks = Warna.tinta,
    this.tinggi = 56,
    this.ukuranTeks = 22,
  });

  /// Tombol utama berwarna matahari.
  const TombolBesar.utama({
    super.key,
    required this.teks,
    required this.onTap,
    this.tinggi = 64,
    this.ukuranTeks = 24,
  })  : warna = Warna.matahari,
        bayangan = Warna.matahariTua,
        warnaTeks = Warna.tinta;

  final String teks;
  final VoidCallback? onTap;
  final Color warna;
  final Color bayangan;
  final Color warnaTeks;
  final double tinggi;
  final double ukuranTeks;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(22);
    final aktif = onTap != null;
    return Container(
      decoration: BoxDecoration(
        borderRadius: radius,
        boxShadow: [
          if (aktif) BoxShadow(color: bayangan, offset: const Offset(0, 6))
        ],
      ),
      child: Material(
        color: aktif ? warna : Warna.garis,
        borderRadius: radius,
        child: InkWell(
          onTap: onTap,
          borderRadius: radius,
          child: SizedBox(
            height: tinggi,
            width: double.infinity,
            child: Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(teks,
                      style: judul(ukuranTeks,
                          warna: aktif ? warnaTeks : Warna.tinta)),
                ),
              ),
            ),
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
  final VoidCallback? onTap;
  final double ukuran;
  final Color warna;
  final Color warnaIkon;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: label,
      child: Opacity(
        opacity: onTap == null ? .45 : 1,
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
      ),
    );
  }
}

/// Kontrol berlabel di bilah hijau, misalnya "Per ayat" atau "Tutup ayat".
class TombolKontrol extends StatelessWidget {
  const TombolKontrol({
    super.key,
    required this.label,
    required this.onTap,
    required this.isi,
  });

  final String label;
  final VoidCallback onTap;
  final Widget isi;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 58,
            height: 46,
            alignment: Alignment.center,
            decoration: BoxDecoration(
                color: Warna.hijauTua, borderRadius: BorderRadius.circular(23)),
            child: isi,
          ),
          const SizedBox(height: 6),
          Text(label,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 14, color: Colors.white)),
        ],
      ),
    );
  }
}

/// Judul layar dengan tombol kembali di kiri.
class KepalaLayar extends StatelessWidget {
  const KepalaLayar({
    super.key,
    required this.teks,
    this.keterangan,
    this.warnaTeks = Warna.tinta,
    this.labelKembali = 'Kembali',
  });

  final String teks;
  final String? keterangan;
  final Color warnaTeks;
  final String labelKembali;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 14),
      child: Row(
        children: [
          TombolBulat(
              ikon: Icons.chevron_left_rounded,
              label: labelKembali,
              onTap: () => Navigator.maybePop(context)),
          Expanded(
            child: Column(
              children: [
                Text(teks,
                    textAlign: TextAlign.center,
                    style: judul(28, tebal: FontWeight.w900, warna: warnaTeks)),
                if (keterangan != null)
                  Text(keterangan!,
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 16, color: warnaTeks)),
              ],
            ),
          ),
          const SizedBox(width: 52),
        ],
      ),
    );
  }
}
