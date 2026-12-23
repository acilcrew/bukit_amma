import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../data/juz30.dart';
import '../data/simpanan.dart';
import '../tema.dart';
import '../widget/tombol.dart';
import 'daftar_surat.dart';
import 'isi_nama.dart';
import 'peta.dart';
import 'quiz/menu.dart';
import 'tentang.dart';

class SplashLayar extends StatelessWidget {
  const SplashLayar({super.key, required this.simpanan, required this.juz});

  final Simpanan simpanan;
  final List<Surat> juz;

  void _buka(BuildContext context, Widget layar) =>
      Navigator.push(context, MaterialPageRoute<void>(builder: (_) => layar));

  @override
  Widget build(BuildContext context) {
    // Di layar pendek judul diperkecil agar tidak menimpa gambar.
    final pendek = MediaQuery.sizeOf(context).height < 720;
    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          const _MatahariTerbit(),
          _gambar('splash.svg'),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(28, 20, 28, 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Ketuk sapaan untuk mengganti nama.
                  InkWell(
                    onTap: () => _buka(
                        context, LayarNamaAnak(simpanan: simpanan, juz: juz)),
                    child: ListenableBuilder(
                      listenable: simpanan,
                      builder: (_, __) => SizedBox(
                        width: 260,
                        child: Text(
                            'Hallo ${simpanan.nama}, ayo lanjutkan menghafal!',
                            style: judul(20)),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  Text('Bukit\nAmma',
                      style: judul(pendek ? 56 : 76, tebal: FontWeight.w900)
                          .copyWith(height: .9)),
                  const SizedBox(height: 14),
                  const SizedBox(
                    width: 250,
                    child: Text('Hafalan Juz 30 dengan murotal metode Ummi',
                        style: TextStyle(
                            fontSize: 20, height: 1.4, color: Warna.tinta)),
                  ),
                  const Spacer(),
                  TombolBesar.utama(
                      teks: 'Ayo mendaki',
                      onTap: () => _buka(
                          context, PetaLayar(simpanan: simpanan, juz: juz))),
                  const SizedBox(height: 16),
                  TombolBesar(
                      teks: 'Hafalan bebas',
                      onTap: () => _buka(context,
                          DaftarSuratLayar(simpanan: simpanan, juz: juz))),
                  const SizedBox(height: 16),
                  TombolBesar(
                      teks: 'Quiz Hafiz Pintar',
                      warna: Warna.merah,
                      bayangan: Warna.merahTua,
                      warnaTeks: Colors.white,
                      onTap: () => _buka(context,
                          MenuQuizLayar(simpanan: simpanan, juz: juz))),
                  const SizedBox(height: 12),
                  Center(
                    child: TextButton(
                      onPressed: () => _buka(context, const TentangLayar()),
                      // Latar hijau menutup jalan setapak di belakang teks.
                      style: TextButton.styleFrom(
                        backgroundColor: Warna.hijau,
                        foregroundColor: Colors.white,
                        minimumSize: const Size(0, 44),
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                      ),
                      child: const Text('Tentang Aplikasi',
                          style: TextStyle(
                              fontFamily: 'Andika',
                              fontSize: 17,
                              fontWeight: FontWeight.w700,
                              decoration: TextDecoration.underline,
                              decorationColor: Colors.white)),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

Widget _gambar(String nama) => SvgPicture.asset('assets/images/$nama',
    fit: BoxFit.cover,
    alignment: Alignment.bottomCenter,
    excludeFromSemantics: true);

/// Matahari naik dari balik bukit saat layar dibuka.
class _MatahariTerbit extends StatelessWidget {
  const _MatahariTerbit();

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 150, end: 0),
      duration: MediaQuery.disableAnimationsOf(context)
          ? Duration.zero
          : const Duration(milliseconds: 1800),
      curve: Curves.easeOutCubic,
      builder: (_, turun, child) =>
          Transform.translate(offset: Offset(0, turun), child: child),
      child: _gambar('splash_matahari.svg'),
    );
  }
}
