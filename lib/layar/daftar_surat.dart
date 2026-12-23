import 'package:flutter/material.dart';

import '../juz30.dart';
import '../tema.dart';
import 'putar_surat.dart';

class DaftarSuratLayar extends StatefulWidget {
  const DaftarSuratLayar({super.key});

  @override
  State<DaftarSuratLayar> createState() => _DaftarSuratLayarState();
}

class _DaftarSuratLayarState extends State<DaftarSuratLayar> {
  late final Future<List<Map<String, dynamic>>> _data = muatJuz30();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 18),
              child: Row(
                children: [
                  TombolBulat(
                      ikon: Icons.chevron_left_rounded,
                      label: 'Kembali',
                      onTap: () => Navigator.pop(context)),
                  Expanded(
                    child: Text('Hafalan bebas',
                        textAlign: TextAlign.center,
                        style: judul(28, tebal: FontWeight.w900)),
                  ),
                  const SizedBox(width: 52),
                ],
              ),
            ),
            Expanded(
              child: Material(
                color: Colors.white,
                borderRadius:
                    const BorderRadius.vertical(top: Radius.circular(28)),
                clipBehavior: Clip.antiAlias,
                child: FutureBuilder<List<Map<String, dynamic>>>(
                  future: _data,
                  builder: (context, snap) {
                    if (snap.hasError) {
                      return const Center(
                          child: Text('Daftar surat gagal dimuat'));
                    }
                    if (!snap.hasData) {
                      return const Center(child: CircularProgressIndicator());
                    }
                    final surat = snap.data!;
                    return ListView.separated(
                      padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
                      itemCount: surat.length,
                      separatorBuilder: (_, __) => const Divider(
                          height: 2, thickness: 2, color: Warna.garis),
                      itemBuilder: (_, i) => _baris(surat[i]),
                    );
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _baris(Map<String, dynamic> s) {
    return InkWell(
      onTap: () => Navigator.push(
          context,
          MaterialPageRoute<void>(
              builder: (_) => PutarSuratLayar(surat: s))),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Row(
          children: [
            const CircleAvatar(
              radius: 26,
              backgroundColor: Warna.matahari,
              child: Icon(Icons.play_arrow_rounded,
                  size: 34, color: Warna.tinta),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(s['nama'] as String, style: judul(21)),
                  Text('${(s['ayat'] as List).length} ayat',
                      style:
                          const TextStyle(fontSize: 16, color: Warna.tinta)),
                ],
              ),
            ),
            Text(s['arab'] as String,
                textDirection: TextDirection.rtl,
                style: mushaf(28)
                    .copyWith(fontWeight: FontWeight.w700, height: 1.5)),
          ],
        ),
      ),
    );
  }
}
