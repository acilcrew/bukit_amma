import 'package:flutter/material.dart';

import '../../data/juz30.dart';
import '../../data/simpanan.dart';
import '../../logika/quiz.dart';
import '../../tema.dart';
import '../../widget/gambar.dart';
import '../../widget/tombol.dart';
import 'papan.dart';
import 'permainan.dart';

/// Layar akhir permainan.
class HasilLayar extends StatelessWidget {
  const HasilLayar({
    super.key,
    required this.simpanan,
    required this.juz,
    required this.pemain,
    required this.quiz,
  });

  final Simpanan simpanan;
  final List<Surat> juz;
  final String pemain;
  final PermainanQuiz quiz;

  @override
  Widget build(BuildContext context) {
    final (judulHasil, pesan) = quiz.nyawa <= 0
        ? (
            'Permainan selesai',
            'Semua lentera padam. Ulangi hafalannya, lalu coba lagi.'
          )
        : quiz.jawab == quiz.jumlahSoal
            ? (
                'Juz 30 selesai!',
                'Masyaallah, semua ayat Juz 30 sudah kamu jawab.'
              )
            : ('Sampai di sini dulu', 'Hasil permainanmu sudah disimpan.');
    const putih = TextStyle(fontSize: 18, height: 1.4, color: Colors.white);

    return Scaffold(
      backgroundColor: Warna.malam,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, batas) => SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(28, 32, 28, 24),
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: batas.maxHeight - 56),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          for (var i = 0; i < PermainanQuiz.maksNyawa; i++)
                            Padding(
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 8),
                              child:
                                  Lentera(menyala: i < quiz.nyawa, lebar: 64),
                            ),
                        ],
                      ),
                      const SizedBox(height: 28),
                      Text(judulHasil,
                          textAlign: TextAlign.center,
                          style: judul(40,
                              tebal: FontWeight.w900, warna: Colors.white)),
                      const SizedBox(height: 10),
                      Text(pesan, textAlign: TextAlign.center, style: putih),
                      const SizedBox(height: 28),
                      _skor(),
                    ],
                  ),
                  Column(
                    children: [
                      const SizedBox(height: 24),
                      TombolBesar.utama(
                          teks: 'Main lagi',
                          onTap: () => Navigator.pushReplacement(
                              context,
                              MaterialPageRoute<void>(
                                  builder: (_) => PermainanLayar(
                                      simpanan: simpanan,
                                      juz: juz,
                                      pemain: pemain)))),
                      const SizedBox(height: 20),
                      Row(
                        children: [
                          Expanded(
                            child: TombolBesar(
                                teks: 'Papan juara',
                                ukuranTeks: 19,
                                onTap: () => Navigator.push(
                                    context,
                                    MaterialPageRoute<void>(
                                        builder: (_) => PapanLayar(
                                            simpanan: simpanan,
                                            riwayat: false)))),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: TombolBesar(
                                teks: 'Menu quiz',
                                ukuranTeks: 19,
                                onTap: () => Navigator.pop(context)),
                          ),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _skor() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
          color: Colors.white, borderRadius: BorderRadius.circular(28)),
      child: Column(
        children: [
          Text('${quiz.benar}',
              style: judul(72, tebal: FontWeight.w900, warna: Warna.hijau)),
          Text('jawaban benar dari ${quiz.jawab} soal',
              style:
                  const TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
          const Divider(height: 28, thickness: 2, color: Warna.garis),
          Text('Beruntun terbaik ${quiz.terbaik}',
              style: const TextStyle(fontSize: 17)),
        ],
      ),
    );
  }
}
