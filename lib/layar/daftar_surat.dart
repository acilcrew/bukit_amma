import 'package:flutter/material.dart';

import '../data/juz30.dart';
import '../data/simpanan.dart';
import '../tema.dart';
import '../widget/tombol.dart';
import 'putar_surat.dart';

/// Hafalan bebas: pilih surat mana saja.
class DaftarSuratLayar extends StatelessWidget {
  const DaftarSuratLayar(
      {super.key, required this.simpanan, required this.juz});

  final Simpanan simpanan;
  final List<Surat> juz;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            KepalaLayar(
                teks: 'Hafalan bebas',
                keterangan: 'Mau hafalan surat apa, ${simpanan.nama}?'),
            Expanded(
              child: Material(
                color: Colors.white,
                borderRadius:
                    const BorderRadius.vertical(top: Radius.circular(28)),
                clipBehavior: Clip.antiAlias,
                child: ListView.separated(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
                  itemCount: juz.length,
                  separatorBuilder: (_, __) => const Divider(
                      height: 2, thickness: 2, color: Warna.garis),
                  itemBuilder: (context, i) => _baris(context, juz[i]),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _baris(BuildContext context, Surat s) {
    return InkWell(
      onTap: () => Navigator.push(
          context,
          MaterialPageRoute<void>(
              builder: (_) =>
                  PutarSuratLayar(surat: s, namaAnak: simpanan.nama))),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Row(
          children: [
            const CircleAvatar(
              radius: 26,
              backgroundColor: Warna.matahari,
              child:
                  Icon(Icons.play_arrow_rounded, size: 34, color: Warna.tinta),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(s.nama, style: judul(21)),
                  Text('${s.ayat.length} ayat',
                      style: const TextStyle(fontSize: 16, color: Warna.tinta)),
                ],
              ),
            ),
            Text(s.arab,
                textDirection: TextDirection.rtl,
                style: mushaf(28)
                    .copyWith(fontWeight: FontWeight.w700, height: 1.5)),
          ],
        ),
      ),
    );
  }
}
