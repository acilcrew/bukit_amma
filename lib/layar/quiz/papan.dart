import 'package:flutter/material.dart';

import '../../data/simpanan.dart';
import '../../tema.dart';
import '../../widget/tombol.dart';

const _bulan = [
  'Januari', 'Februari', 'Maret', 'April', 'Mei', 'Juni', //
  'Juli', 'Agustus', 'September', 'Oktober', 'November', 'Desember',
];

String _waktu(DateTime t) =>
    '${t.day} ${_bulan[t.month - 1]}, ${t.hour.toString().padLeft(2, '0')}.'
    '${t.minute.toString().padLeft(2, '0')}';

/// Papan juara atau riwayat permainan di perangkat ini.
class PapanLayar extends StatelessWidget {
  const PapanLayar({super.key, required this.simpanan, required this.riwayat});

  final Simpanan simpanan;
  final bool riwayat;

  @override
  Widget build(BuildContext context) {
    final data = riwayat ? simpanan.riwayat : simpanan.papanJuara;
    return Scaffold(
      backgroundColor: Warna.malam,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            KepalaLayar(
                teks: riwayat ? 'Riwayat' : 'Papan juara',
                warnaTeks: Colors.white),
            if (!riwayat && data.isNotEmpty) _podium(data),
            Expanded(
              child: Container(
                width: double.infinity,
                clipBehavior: Clip.antiAlias,
                decoration: const BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
                ),
                child: data.isEmpty
                    ? _kosong()
                    : ListView(
                        padding: const EdgeInsets.fromLTRB(24, 8, 24, 32),
                        children: [
                          if (riwayat)
                            for (final r in data) _barisRiwayat(r)
                          else
                            for (var i = 3; i < data.length; i++)
                              _barisJuara(i + 1, data[i]),
                        ],
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _kosong() => const Center(
        child: Padding(
          padding: EdgeInsets.all(32),
          child: Text(
              'Belum ada permainan. Main quiz dulu, hasilnya akan muncul '
              'di sini.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 18)),
        ),
      );

  /// Tiga besar, juara 1 di tengah.
  Widget _podium(List<Riwayat> data) {
    Widget kolom(int no, double tinggi, Color warna) {
      final r = no <= data.length ? data[no - 1] : null;
      return Expanded(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            Text(r?.nama ?? '-',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: judul(19, warna: Colors.white)),
            Text(r == null ? '' : '${r.benar} benar',
                style: const TextStyle(fontSize: 16, color: Colors.white)),
            const SizedBox(height: 4),
            Container(
              height: tinggi,
              width: double.infinity,
              padding: const EdgeInsets.only(top: 14),
              alignment: Alignment.topCenter,
              decoration: BoxDecoration(
                color: warna,
                borderRadius:
                    const BorderRadius.vertical(top: Radius.circular(48)),
              ),
              child: Text('$no', style: judul(44, tebal: FontWeight.w900)),
            ),
          ],
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: SizedBox(
        height: 220,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            kolom(2, 112, Warna.langit),
            const SizedBox(width: 8),
            kolom(1, 150, Warna.matahari),
            const SizedBox(width: 8),
            kolom(3, 84, const Color(0xFFF29DB4)),
          ],
        ),
      ),
    );
  }

  Widget _barisJuara(int no, Riwayat r) {
    final aku = r.nama.toLowerCase() == simpanan.nama.toLowerCase();
    return Container(
      constraints: const BoxConstraints(minHeight: 64),
      padding: const EdgeInsets.symmetric(horizontal: 8),
      decoration: BoxDecoration(
        color: aku ? Warna.krem : null,
        border: const Border(bottom: BorderSide(color: Warna.garis, width: 2)),
      ),
      child: Row(
        children: [
          SizedBox(width: 36, child: Text('$no', style: judul(20))),
          Expanded(
              child: Text(r.nama,
                  style: const TextStyle(
                      fontSize: 19, fontWeight: FontWeight.w700))),
          Text('${r.benar} benar', style: const TextStyle(fontSize: 17)),
        ],
      ),
    );
  }

  Widget _barisRiwayat(Riwayat r) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12),
      decoration: const BoxDecoration(
          border: Border(bottom: BorderSide(color: Warna.garis, width: 2))),
      child: Row(
        children: [
          CircleAvatar(
            radius: 30,
            backgroundColor: Warna.hijau,
            child: Text('${r.benar}', style: judul(24, warna: Colors.white)),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('${r.nama}: ${r.benar} benar dari ${r.jawab} soal',
                    style: const TextStyle(
                        fontSize: 17, fontWeight: FontWeight.w700)),
                Text('Beruntun terbaik ${r.terbaik}'),
                Text(_waktu(r.waktu), style: const TextStyle(fontSize: 14)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
