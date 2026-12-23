import 'package:flutter/material.dart';

import '../../data/juz30.dart';
import '../../data/simpanan.dart';
import '../../tema.dart';
import '../../widget/gambar.dart';
import '../../widget/tombol.dart';
import '../isi_nama.dart';
import 'papan.dart';
import 'permainan.dart';

const _bukitMalam =
    '<path d="M0 640C90 570 170 600 240 640S340 660 390 610V844H0z" fill="#29478C"/>'
    '<path d="M0 730C100 670 200 690 270 715S350 720 390 700V844H0z" fill="#14234D"/>';

/// Tiga lentera bergantung di menu quiz.
final _lenteraGantung = [
  '<path d="M196 0V52M268 0V112M336 0V36" stroke="#FFF6DC" stroke-width="3"/>',
  for (final (x, y) in [(162, 50), (234, 110), (302, 34)])
    '<g transform="translate($x $y) scale(1.7)">'
        '<path d="M8 22L20 11l12 11z" fill="#D12F5B"/>'
        '<path d="M6 22h28l-4 26H10z" fill="#FFB81C"/>'
        '<ellipse cx="20" cy="35" rx="6" ry="9" fill="#FFFFFF"/>'
        '<path d="M10 48h20v6H10z" fill="#FFF6DC"/></g>',
].join();

/// Latar layar nama pemain: satu lentera besar.
const _lenteraBesar =
    '<circle cx="195" cy="424" r="14" fill="none" stroke="#FFF6DC" stroke-width="6"/>'
    '<path d="M65 490L195 434L325 490z" fill="#D12F5B"/>'
    '<path d="M73 490h244l-14 110H87z" fill="#FFB81C"/>'
    '<path d="M83 600h224v18H83z" fill="#D12F5B"/>'
    '$_bukitMalam';

class MenuQuizLayar extends StatelessWidget {
  const MenuQuizLayar({super.key, required this.simpanan, required this.juz});

  final Simpanan simpanan;
  final List<Surat> juz;

  void _buka(BuildContext context, Widget layar) =>
      Navigator.push(context, MaterialPageRoute<void>(builder: (_) => layar));

  /// Tanya nama pemain, lalu mulai.
  Widget _namaPemain() => LayarIsiNama(
        tanya: 'Siapa yang main?',
        keterangan: 'Namamu akan muncul di papan juara.',
        tombol: 'Mulai main',
        latar: _lenteraBesar,
        warnaLatar: Warna.malam,
        warnaTeks: Colors.white,
        namaAwal: simpanan.nama,
        bisaKembali: true,
        pratinjau: (nama) => Positioned(
          left: 87,
          top: 490,
          width: 216,
          height: 110,
          child: Center(
              child: FittedBox(
                  fit: BoxFit.scaleDown, child: Text(nama, style: judul(30)))),
        ),
        onSelesai: (context, nama) => Navigator.pushReplacement(
            context,
            MaterialPageRoute<void>(
                builder: (_) => PermainanLayar(
                    simpanan: simpanan, juz: juz, pemain: nama))),
      );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Warna.malam,
      body: Stack(
        fit: StackFit.expand,
        children: [
          const LatarSvg(_bukitMalam),
          LatarSvg(_lenteraGantung, atas: true),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(28, 16, 28, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  TombolBulat(
                      ikon: Icons.chevron_left_rounded,
                      label: 'Kembali ke halaman awal',
                      onTap: () => Navigator.pop(context)),
                  const Spacer(flex: 3),
                  Text('Quiz Hafiz Pintar',
                      style: judul(56,
                          tebal: FontWeight.w900, warna: Colors.white)),
                  const SizedBox(height: 14),
                  const Text(
                      'Dengarkan ayatnya, pilih A, B, atau C. Salah sekali, '
                      'satu lentera padam. Benar 5 kali, satu lentera '
                      'menyala lagi.',
                      style: TextStyle(
                          fontSize: 18, height: 1.4, color: Colors.white)),
                  const Spacer(),
                  TombolBesar.utama(
                      teks: 'Mulai quiz',
                      onTap: () => _buka(context, _namaPemain())),
                  const SizedBox(height: 20),
                  Row(
                    children: [
                      for (final (teks, riwayat) in [
                        ('Papan juara', false),
                        ('Riwayat', true)
                      ]) ...[
                        if (riwayat) const SizedBox(width: 12),
                        Expanded(
                          child: TombolBesar(
                              teks: teks,
                              ukuranTeks: 19,
                              onTap: () => _buka(
                                  context,
                                  PapanLayar(
                                      simpanan: simpanan, riwayat: riwayat))),
                        ),
                      ]
                    ],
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
