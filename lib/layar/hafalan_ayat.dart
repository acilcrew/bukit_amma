import 'dart:math';

import 'package:flutter/material.dart';

import '../data/juz30.dart';
import '../data/simpanan.dart';
import '../logika/pemutar.dart';
import '../tema.dart';
import '../widget/tombol.dart';

/// Hafalan per ayat: dengar berulang, tutup ayat, lalu tandai hafal.
class HafalanAyatLayar extends StatefulWidget {
  const HafalanAyatLayar(
      {super.key, required this.surat, required this.simpanan});

  final Surat surat;
  final Simpanan simpanan;

  @override
  State<HafalanAyatLayar> createState() => _HafalanAyatLayarState();
}

class _HafalanAyatLayarState extends State<HafalanAyatLayar> {
  late final PemutarAyat _pemutar;
  final _kunciAktif = GlobalKey(); // tombol nomor ayat yang sedang dibuka
  bool _tutup = false;
  final Set<int> _intip = {}; // indeks kata yang sedang diintip
  int _terakhir = -1;

  Surat get _surat => widget.surat;
  int get _i => _pemutar.indeks;
  bool _hafal(int k) => widget.simpanan.sudahHafal(_surat.no, k + 1);

  @override
  void initState() {
    super.initState();
    // Mulai dari ayat pertama yang belum hafal.
    var mulai = 0;
    while (mulai < _surat.ayat.length - 1 && _hafal(mulai)) {
      mulai++;
    }
    _pemutar = PemutarAyat(
        surat: _surat, ulang: 3, lanjutOtomatis: false, mulai: mulai)
      ..addListener(_perbarui);
    WidgetsBinding.instance.addPostFrameCallback((_) => _tampilkanNomor());
  }

  @override
  void dispose() {
    _pemutar.dispose();
    super.dispose();
  }

  void _perbarui() {
    if (_i != _terakhir) {
      _intip.clear();
      WidgetsBinding.instance.addPostFrameCallback((_) => _tampilkanNomor());
    }
    setState(() {});
  }

  void _tampilkanNomor() {
    _terakhir = _i;
    final ctx = _kunciAktif.currentContext;
    if (mounted && ctx != null) Scrollable.ensureVisible(ctx, alignment: .5);
  }

  /// Kata yang sedang dibaca, dikira-kira dari panjang tiap kata.
  int _kataAktif(List<String> kata) {
    final total = kata.fold<int>(0, (n, k) => n + k.length);
    var jalan = 0;
    for (var k = 0; k < kata.length; k++) {
      jalan += kata[k].length;
      if (_pemutar.progres * total <= jalan) return k;
    }
    return kata.length - 1;
  }

  @override
  Widget build(BuildContext context) {
    final kata = _surat.ayat[_i].split(' ');
    final aktif = _kataAktif(kata);
    final nama = widget.simpanan.nama;
    // Di layar pendek bukit disembunyikan supaya ayat tetap lega.
    final adaBukit = MediaQuery.sizeOf(context).height >= 720;

    return Scaffold(
      backgroundColor: Warna.krem,
      body: Column(
        children: [
          SafeArea(
            bottom: false,
            child: KepalaLayar(
              teks: _surat.nama,
              labelKembali: 'Kembali ke peta surat',
              keterangan: _pemutar.pesan ??
                  (_hafal(_i)
                      ? 'Ayat ${_i + 1} hafal, $nama hebat!'
                      : 'Ayo hafalkan ayat ${_i + 1}, $nama!'),
            ),
          ),
          _nomorAyat(),
          Expanded(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Column(
                  children: [
                    Wrap(
                      textDirection: TextDirection.rtl,
                      alignment: WrapAlignment.center,
                      spacing: 4,
                      runSpacing: 6,
                      children: [
                        for (var k = 0; k < kata.length; k++)
                          _kata(kata[k], k, _pemutar.main && k == aktif),
                      ],
                    ),
                    if (_i < _surat.arti.length) ...[
                      const SizedBox(height: 14),
                      Text(_surat.arti[_i],
                          textAlign: TextAlign.center,
                          style: const TextStyle(fontSize: 18)),
                    ],
                  ],
                ),
              ),
            ),
          ),
          if (adaBukit)
            SizedBox(
              height: 130,
              width: double.infinity,
              child: CustomPaint(
                  painter: _Bukit(
                      jumlah: kata.length,
                      aktif: aktif,
                      menyala: _pemutar.main)),
            ),
          _kontrol(),
        ],
      ),
    );
  }

  Widget _nomorAyat() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: [
          for (var k = 0; k < _surat.ayat.length; k++)
            Padding(
              key: k == _i ? _kunciAktif : null,
              padding: const EdgeInsets.symmetric(horizontal: 5),
              child: Semantics(
                button: true,
                label: 'Ayat ${k + 1}${_hafal(k) ? ', sudah hafal' : ''}',
                excludeSemantics: true,
                child: InkWell(
                  customBorder: const CircleBorder(),
                  onTap: () => _pemutar.pindah(k),
                  child: Container(
                    width: 48,
                    height: 48,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: _hafal(k) ? Warna.hijau : Colors.white,
                      border: Border.all(
                          width: 4,
                          color: k == _i
                              ? Warna.merah
                              : _hafal(k)
                                  ? Warna.hijau
                                  : Colors.white),
                    ),
                    child: Text('${k + 1}',
                        style: judul(20,
                            warna: _hafal(k) ? Colors.white : Warna.tinta)),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _kata(String teks, int k, bool dibaca) {
    final sembunyi = _tutup && !_intip.contains(k);
    return Semantics(
      label: sembunyi ? 'Intip kata ke-${k + 1}' : teks,
      excludeSemantics: true,
      child: GestureDetector(
        onTap: _tutup
            ? () => setState(() {
                  if (!_intip.remove(k)) _intip.add(k);
                })
            : null,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(22),
            color: sembunyi
                ? Colors.white
                : dibaca
                    ? Warna.matahari
                    : Colors.transparent,
          ),
          child: Text(teks,
              textDirection: TextDirection.rtl,
              style: mushaf(44,
                  warna: sembunyi ? Colors.transparent : Warna.tinta)),
        ),
      ),
    );
  }

  Widget _kontrol() {
    final terakhir = _surat.ayat.length - 1;
    final hafal = _hafal(_i);
    return Container(
      color: Warna.hijau,
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
          child: Column(
            children: [
              Row(
                children: [
                  Expanded(
                    child: TombolKontrol(
                      label: _pemutar.main ? 'Sisa ulang' : 'Ulangi',
                      onTap: _pemutar.gantiUlang,
                      isi: Text(
                          '${_pemutar.main ? _pemutar.sisa : _pemutar.ulang}x',
                          style: judul(22, warna: Colors.white)),
                    ),
                  ),
                  TombolBulat(
                      ikon: _pemutar.main
                          ? Icons.pause_rounded
                          : Icons.play_arrow_rounded,
                      label: _pemutar.main ? 'Jeda murotal' : 'Putar murotal',
                      ukuran: 88,
                      warna: Warna.matahari,
                      onTap: _pemutar.putarAtauJeda),
                  Expanded(
                    child: TombolKontrol(
                      label: _tutup ? 'Buka ayat' : 'Tutup ayat',
                      onTap: () => setState(() {
                        _tutup = !_tutup;
                        _intip.clear();
                      }),
                      isi: Icon(
                          _tutup
                              ? Icons.visibility_rounded
                              : Icons.visibility_off_rounded,
                          color: Colors.white),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  TombolBulat(
                      ikon: Icons.chevron_left_rounded,
                      label: 'Ayat sebelumnya',
                      warna: Warna.hijauTua,
                      warnaIkon: Colors.white,
                      onTap: _i == 0 ? null : () => _pemutar.pindah(_i - 1)),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TombolBesar(
                      teks: hafal
                          ? 'Alhamdulillah, ${widget.simpanan.nama}!'
                          : 'Aku sudah hafal',
                      ukuranTeks: 20,
                      warna: hafal ? Warna.hijauMuda : Colors.white,
                      bayangan: hafal ? Warna.hijauTua : Warna.bayangan,
                      onTap: () async {
                        await widget.simpanan.tandaiHafal(_surat.no, _i + 1);
                        if (mounted) setState(() {});
                      },
                    ),
                  ),
                  const SizedBox(width: 12),
                  TombolBulat(
                      ikon: Icons.chevron_right_rounded,
                      label: 'Ayat berikutnya',
                      warna: Warna.hijauTua,
                      warnaIkon: Colors.white,
                      onTap: _i == terakhir
                          ? null
                          : () => _pemutar.pindah(_i + 1)),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Bukit dengan matahari yang berjalan mengikuti kata yang dibaca.
/// Naik turunnya hanya hiasan, bukan petunjuk nada.
class _Bukit extends CustomPainter {
  const _Bukit(
      {required this.jumlah, required this.aktif, required this.menyala});

  final int jumlah;
  final int aktif;
  final bool menyala;

  @override
  void paint(Canvas canvas, Size size) {
    // Kata pertama di kanan, sesuai arah baca Arab.
    Offset titik(int k) {
      final x =
          size.width * (.87 - (jumlah == 1 ? .37 : .74 * k / (jumlah - 1)));
      return Offset(x, size.height * (.5 - .18 * sin(k * 1.7 + 1)));
    }

    final semua = [
      Offset(size.width, titik(0).dy + 12),
      for (var k = 0; k < jumlah; k++) titik(k),
      Offset(0, titik(jumlah - 1).dy + 12),
    ];
    final bukit = Path()..moveTo(semua[0].dx, semua[0].dy);
    for (var k = 1; k < semua.length; k++) {
      final a = semua[k - 1], b = semua[k];
      final m = (a.dx + b.dx) / 2;
      bukit.cubicTo(m, a.dy, m, b.dy, b.dx, b.dy);
    }
    bukit
      ..lineTo(0, size.height)
      ..lineTo(size.width, size.height)
      ..close();

    final matahari = titik(aktif).translate(0, -23);
    canvas
      ..drawCircle(matahari, 25, Paint()..color = Colors.white)
      ..drawCircle(matahari, 19, Paint()..color = Warna.matahari)
      ..drawPath(bukit, Paint()..color = Warna.hijau);
    for (var k = 0; k < jumlah; k++) {
      canvas.drawCircle(
          titik(k).translate(0, 16),
          5,
          Paint()
            ..color = menyala && k == aktif ? Warna.matahari : Warna.hijauMuda);
    }
  }

  @override
  bool shouldRepaint(_Bukit lama) =>
      lama.jumlah != jumlah || lama.aktif != aktif || lama.menyala != menyala;
}
