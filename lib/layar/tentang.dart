import 'package:flutter/material.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:url_launcher/url_launcher.dart';

import '../tema.dart';
import '../widget/tombol.dart';

const _emailKontak = '[EMAIL KONTAK]'; // TODO: isi sebelum rilis
const _sumberAudio =
    'archive.org/details/murottal-anak-juz-30-metode-ummi';

/// Samakan dengan versi yang dicetak tool/unduh_arti.py.
const _versiArti = '1.0.1';

const _kebijakan = [
  'Bukit Amma dibuat untuk membantu anak menghafal Juz 30. Aplikasi ini tidak '
      'meminta pendaftaran akun, tidak menampilkan iklan, dan tidak melacak '
      'kegiatan penggunanya.',
  'Yang disimpan hanya nama panggilan yang diisi, daftar ayat yang sudah '
      'dihafal, dan riwayat quiz. Semuanya tersimpan di perangkat ini supaya '
      'progres dan papan juara bisa ditampilkan. Kami tidak mengirimkannya ke '
      'server mana pun dan tidak membagikannya kepada siapa pun.',
  'Jika pencadangan otomatis perangkat aktif, data aplikasi bisa ikut '
      'tersimpan di akun pemilik perangkat. Untuk anak, sebaiknya isi nama '
      'panggilan saja, bukan nama lengkap.',
  'Semua data bisa dihapus kapan saja lewat hapus data aplikasi di pengaturan '
      'perangkat. Tautan sumber audio membuka situs archive.org, yang punya '
      'kebijakan privasinya sendiri.',
  'Ada pertanyaan? Orang tua bisa menghubungi $_emailKontak. Kebijakan ini '
      'berlaku sejak 23 Desember 2026 dan akan diperbarui di halaman ini jika '
      'ada perubahan.',
];

/// Kredit, versi aplikasi, dan kebijakan privasi.
class TentangLayar extends StatefulWidget {
  const TentangLayar({super.key});

  @override
  State<TentangLayar> createState() => _TentangLayarState();
}

class _TentangLayarState extends State<TentangLayar> {
  // Dibaca dari aplikasi yang terpasang, jadi selalu sama dengan pubspec.yaml.
  late final Future<PackageInfo> _info = PackageInfo.fromPlatform();

  Future<void> _bukaSumber() async {
    var terbuka = false;
    try {
      terbuka = await launchUrl(Uri.parse('https://$_sumberAudio'),
          mode: LaunchMode.externalApplication);
    } catch (_) {}
    if (terbuka || !mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
          const SnackBar(content: Text('Tautan tidak bisa dibuka')));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            const KepalaLayar(teks: 'Tentang Aplikasi'),
            Expanded(
              child: Material(
                color: Colors.white,
                borderRadius:
                    const BorderRadius.vertical(top: Radius.circular(28)),
                clipBehavior: Clip.antiAlias,
                child: ListView(
                  padding: EdgeInsets.fromLTRB(
                      24, 24, 24, 32 + MediaQuery.paddingOf(context).bottom),
                  children: [
                    _butir('Author Aplikasi',
                        Text('Wahyu Hanafi', style: judul(22))),
                    _butir(
                      'Versi Aplikasi',
                      FutureBuilder<PackageInfo>(
                        future: _info,
                        builder: (_, snap) => Text(
                            snap.data?.version ?? (snap.hasError ? '-' : ''),
                            style: judul(22)),
                      ),
                    ),
                    _butir(
                      'Source Audio',
                      Semantics(
                        link: true,
                        child: InkWell(
                          onTap: _bukaSumber,
                          child: const Padding(
                            padding: EdgeInsets.symmetric(vertical: 4),
                            child: Text(
                              _sumberAudio,
                              style: TextStyle(
                                fontSize: 17,
                                height: 1.45,
                                fontWeight: FontWeight.w700,
                                color: Color(0xFF1F5FA8),
                                decoration: TextDecoration.underline,
                                decorationColor: Color(0xFF1F5FA8),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                    _butir(
                      'Terjemahan',
                      const Text(
                        'Kementerian Agama RI, dari QuranEnc.com '
                        'versi $_versiArti',
                        style: TextStyle(
                            fontSize: 17,
                            height: 1.45,
                            fontWeight: FontWeight.w700,
                            color: Warna.tinta),
                      ),
                    ),
                    const Divider(height: 24, thickness: 2, color: Warna.garis),
                    const SizedBox(height: 10),
                    Text('Kebijakan Privasi', style: judul(24)),
                    for (final p in _kebijakan)
                      Padding(
                        padding: const EdgeInsets.only(top: 14),
                        child: Text(p,
                            style: const TextStyle(
                                fontSize: 16,
                                height: 1.55,
                                color: Warna.tinta)),
                      ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _butir(String label, Widget isi) => Padding(
        padding: const EdgeInsets.only(bottom: 14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label,
                style: const TextStyle(
                    fontSize: 16, height: 1.4, color: Warna.tinta)),
            const SizedBox(height: 2),
            isi,
          ],
        ),
      );
}
