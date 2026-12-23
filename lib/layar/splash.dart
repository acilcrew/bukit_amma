import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../tema.dart';
import 'daftar_surat.dart';

class SplashLayar extends StatelessWidget {
  const SplashLayar({super.key});

  void _belumAda(BuildContext context) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(const SnackBar(content: Text('Menu ini belum tersedia')));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          SvgPicture.asset('assets/images/splash.svg',
              fit: BoxFit.cover,
              alignment: Alignment.bottomCenter,
              excludeFromSemantics: true),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(28, 48, 28, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Bukit\nAmma',
                      style: judul(76, tebal: FontWeight.w900)
                          .copyWith(height: .9)),
                  const SizedBox(height: 14),
                  const SizedBox(
                    width: 250,
                    child: Text('Hafalan Juz 30 dengan murotal metode Ummi',
                        style: TextStyle(
                            fontSize: 20, height: 1.4, color: Warna.tinta)),
                  ),
                  const Spacer(),
                  TombolBesar(
                      teks: 'Ayo mendaki',
                      tinggi: 64,
                      warna: Warna.matahari,
                      bayangan: Warna.matahariTua,
                      onTap: () => _belumAda(context)),
                  const SizedBox(height: 16),
                  TombolBesar(
                    teks: 'Hafalan bebas',
                    onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute<void>(
                            builder: (_) => const DaftarSuratLayar())),
                  ),
                  const SizedBox(height: 16),
                  TombolBesar(
                      teks: 'Quiz Hafiz Pintar',
                      warna: Warna.merah,
                      bayangan: Warna.merahTua,
                      warnaTeks: Colors.white,
                      onTap: () => _belumAda(context)),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
