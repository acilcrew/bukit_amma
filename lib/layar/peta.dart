import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../data/juz30.dart';
import '../data/simpanan.dart';
import '../tema.dart';
import '../widget/gambar.dart';
import '../widget/tombol.dart';
import 'hafalan_ayat.dart';

// Ukuran kanvas desain. Seluruh peta diskalakan mengikuti lebar layar.
const _lebar = 390.0;
const _jarak = 116.0; // jarak antar surat
const _dasar = 250.0; // jarak surat pertama dari bawah

/// Home: peta bukit surat. An-Nas di kaki bukit, An-Naba' di puncak.
class PetaLayar extends StatefulWidget {
  const PetaLayar({super.key, required this.simpanan, required this.juz});

  final Simpanan simpanan;
  final List<Surat> juz;

  @override
  State<PetaLayar> createState() => _PetaLayarState();
}

class _PetaLayarState extends State<PetaLayar> {
  final _gulir = ScrollController();

  List<Surat> get _juz => widget.juz;
  Simpanan get _simpanan => widget.simpanan;

  late final double _tinggi = _dasar + (_juz.length - 1) * _jarak + 254;

  Offset _posisi(int i) => Offset(
      (195 - 92 * cos(i * pi / 2 + .7)).roundToDouble(),
      _tinggi - _dasar - i * _jarak);

  /// Surat pertama yang belum hafal semua.
  int get _sekarang {
    final i = _juz.indexWhere((s) => _simpanan.jumlahHafal(s) < s.ayat.length);
    return i < 0 ? 0 : i;
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _keSuratSekarang());
  }

  @override
  void dispose() {
    _gulir.dispose();
    super.dispose();
  }

  void _keSuratSekarang() {
    if (!mounted || !_gulir.hasClients) return;
    final skala = context.size!.width / _lebar;
    // Gulir terbalik: offset 0 ada di kaki bukit.
    final dariBawah = (_tinggi - _posisi(_sekarang).dy) * skala;
    final offset = dariBawah - _gulir.position.viewportDimension / 2;
    _gulir.jumpTo(offset.clamp(0, _gulir.position.maxScrollExtent));
  }

  void _bukaSurat(Surat s) => Navigator.push(
      context,
      MaterialPageRoute<void>(
          builder: (_) => HafalanAyatLayar(surat: s, simpanan: _simpanan)));

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: ListenableBuilder(
        listenable: _simpanan,
        builder: (context, _) => Column(
          children: [
            _kepala(),
            Expanded(
              child: SingleChildScrollView(
                controller: _gulir,
                reverse: true,
                child: FittedBox(
                  fit: BoxFit.fitWidth,
                  child: _peta(),
                ),
              ),
            ),
            _tombolLanjut(),
          ],
        ),
      ),
    );
  }

  Widget _kepala() {
    final semuaAyat = _juz.fold<int>(0, (n, s) => n + s.ayat.length);
    final ayatHafal = _juz.fold<int>(0, (n, s) => n + _simpanan.jumlahHafal(s));
    final suratHafal =
        _juz.where((s) => _simpanan.jumlahHafal(s) == s.ayat.length).length;
    return Material(
      color: Colors.white,
      borderRadius: const BorderRadius.vertical(bottom: Radius.circular(28)),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 24, 18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  TombolBulat(
                      ikon: Icons.chevron_left_rounded,
                      label: 'Kembali ke halaman awal',
                      onTap: () => Navigator.pop(context)),
                  const SizedBox(width: 8),
                  Expanded(
                      child: Text("Assalamu'alaikum!",
                          style: judul(27, tebal: FontWeight.w900))),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                  suratHafal == 0
                      ? 'Ayo hafalkan surat pertamamu, ${_simpanan.nama}!'
                      : 'Kamu sudah hafal $suratHafal surat, '
                          '${_simpanan.nama}. Kamu hebat!',
                  style: const TextStyle(fontSize: 18)),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: LinearProgressIndicator(
                      value: semuaAyat == 0 ? 0 : ayatHafal / semuaAyat,
                      minHeight: 16,
                      borderRadius: BorderRadius.circular(8),
                      backgroundColor: Warna.garis,
                      color: Warna.hijau,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Text('$ayatHafal dari $semuaAyat ayat',
                      style: const TextStyle(
                          fontSize: 16, fontWeight: FontWeight.w700)),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _peta() {
    return SizedBox(
      width: _lebar,
      height: _tinggi,
      child: DecoratedBox(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.bottomCenter,
            end: Alignment.topCenter,
            colors: [
              Warna.langit,
              Warna.langit,
              Color(0xFF8CC3E6),
              Color(0xFF3F6CB0),
              Warna.malam,
            ],
            stops: [0, .34, .52, .72, .9],
          ),
        ),
        child: Stack(
          children: [
            SvgPicture.string(_pemandangan(),
                width: _lebar, height: _tinggi, excludeFromSemantics: true),
            for (var i = 0; i < _juz.length; i++) _pos(i),
          ],
        ),
      ),
    );
  }

  /// Bintang, awan, bukit, dan jalan setapak.
  String _pemandangan() {
    final isi = StringBuffer();
    for (var i = 0; i < 46; i++) {
      isi.write('<circle cx="${(i * 137 + 31) % 380 + 5}" '
          'cy="${20 + (i * i * 29 + i * 53) % 1350}" '
          'r="${1.5 + i % 3}" fill="#FFE3A3"/>');
    }
    for (final (x, y) in [(20, 3480), (270, 3270), (40, 2990), (250, 2740)]) {
      isi.write('<path d="M$x ${y}a22 22 0 0 1 22-22 30 30 0 0 1 56-4 '
          '24 24 0 0 1 20 26z" fill="#FFFFFF"/>');
    }
    const bukit = [
      ('#9AD48A', 980),
      ('#7CC67A', 760),
      ('#55B06B', 520),
      ('#3C9A5E', 300),
    ];
    for (var k = 0; k < bukit.length; k++) {
      final (warna, t) = bukit[k];
      final y = _tinggi - t;
      final a = k.isOdd ? -70 : 70;
      isi.write('<path d="M0 ${y + a}C100 ${y - 90 + a} 180 ${y - 60} 240 $y'
          'S340 ${y + 50 - a} 390 ${y - a}V${_tinggi}H0z" fill="$warna"/>');
    }
    final titik = [
      Offset(195, _tinggi - 120),
      for (var i = 0; i < _juz.length; i++) _posisi(i),
    ];
    isi
      ..write(_jalan(titik, '#FFF6DC'))
      ..write(_jalan(titik.take(_sekarang + 2).toList(), '#FFB81C'));
    return bungkusSvg(isi.toString(), lebar: _lebar, tinggi: _tinggi);
  }

  String _jalan(List<Offset> t, String warna) {
    final d = StringBuffer('M${t[0].dx} ${t[0].dy}');
    for (var i = 1; i < t.length; i++) {
      d.write('C${t[i - 1].dx} ${t[i - 1].dy - 58} '
          '${t[i].dx} ${t[i].dy + 58} ${t[i].dx} ${t[i].dy}');
    }
    return '<path d="$d" fill="none" stroke="$warna" stroke-width="22" '
        'stroke-linecap="round"/>';
  }

  /// Satu pos surat: lingkaran dan label nama.
  Widget _pos(int i) {
    final s = _juz[i];
    final hafal = _simpanan.jumlahHafal(s);
    final selesai = hafal == s.ayat.length;
    final aktif = i == _sekarang && !selesai;
    final p = _posisi(i);
    final r = aktif ? 46.0 : 38.0;
    final diKiri = p.dx < 195;
    final warna = selesai
        ? Warna.hijau
        : aktif
            ? Warna.merah
            : Colors.white;
    final warnaTeks = selesai || aktif ? Colors.white : Warna.tinta;
    final ikon = _ikon[s.no];

    final lingkaran = Container(
      width: r * 2,
      height: r * 2,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: Colors.white,
        shape: BoxShape.circle,
        border: Border.all(
            color: selesai || aktif ? warna : const Color(0xFFFFF6DC),
            width: 6),
      ),
      child: ikon == null
          ? Text('${s.no}', style: judul(28))
          : SvgPicture.string(bungkusSvg(ikon, lebar: 48, tinggi: 48),
              width: 52, height: 52),
    );
    final label = Container(
      padding: const EdgeInsets.fromLTRB(14, 7, 14, 6),
      decoration:
          BoxDecoration(color: warna, borderRadius: BorderRadius.circular(16)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(s.nama, style: judul(20, warna: warnaTeks)),
          Text(
              selesai
                  ? 'Hafal semua'
                  : hafal > 0
                      ? '$hafal dari ${s.ayat.length} ayat hafal'
                      : '${s.ayat.length} ayat',
              style: TextStyle(fontSize: 15, color: warnaTeks)),
        ],
      ),
    );

    return Positioned(
      top: p.dy - r,
      left: diKiri ? p.dx - r : null,
      right: diKiri ? null : _lebar - p.dx - r,
      child: GestureDetector(
        onTap: () => _bukaSurat(s),
        child: Semantics(
          button: true,
          child: Row(
            textDirection: diKiri ? TextDirection.ltr : TextDirection.rtl,
            children: [lingkaran, const SizedBox(width: 10), label],
          ),
        ),
      ),
    );
  }

  Widget _tombolLanjut() {
    final s = _juz[_sekarang];
    var ayat = 1;
    while (ayat < s.ayat.length && _simpanan.sudahHafal(s.no, ayat)) {
      ayat++;
    }
    return Material(
      color: Warna.hijau,
      borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 20, 24, 26),
          child: TombolBesar.utama(
              teks: 'Lanjut ${s.nama} ayat $ayat', onTap: () => _bukaSurat(s)),
        ),
      ),
    );
  }
}

/// Gambar kecil di pos surat (kanvas 48 x 48). Surat lain menampilkan nomor.
const _ikon = {
  114: '<path d="M16 8a6 6 0 1 1 0 12a6 6 0 1 1 0-12M5 40V34a11 11 0 0 1 22 0v6z" fill="#1F7A4D"/>'
      '<path d="M33 16a5 5 0 1 1 0 10a5 5 0 1 1 0-10M24 40v-3a9 9 0 0 1 18 0v3z" fill="#FFB81C"/>',
  113: '<path d="M10 32a14 14 0 0 1 28 0z" fill="#FFB81C"/>'
      '<path d="M24 7v5M8 14l4 4M40 14l-4 4" stroke="#FFB81C" stroke-width="3" stroke-linecap="round"/>'
      '<path d="M4 32h40v3H4zM12 39h24v3H12z" fill="#14305A"/>',
  112:
      '<path d="M24 5l5.5 12.5L43 19l-10 9 3 14-12-7-12 7 3-14L5 19l13.5-1.5z" fill="#FFB81C"/>',
  111: '<path d="M24 4c3 9 14 14 14 26a14 14 0 0 1-28 0c0-7 5-9 7-15 3 2 4 5 4 8 3-5 4-11 3-19z" fill="#D12F5B"/>'
      '<path d="M24 26c2 4 6 6 6 11a6 6 0 0 1-12 0c0-5 5-6 6-11z" fill="#FFB81C"/>',
  110:
      '<path d="M12 44V6" stroke="#14305A" stroke-width="3" stroke-linecap="round"/>'
          '<path d="M14 7h26l-7 9 7 9H14z" fill="#1F7A4D"/>',
  109: '<path d="M5 42V20a8 8 0 0 1 16 0v22z" fill="#4AA3CF"/>'
      '<path d="M27 42V20a8 8 0 0 1 16 0v22z" fill="#FFB81C"/>',
  108: '<path d="M24 5c6 9 10 13 10 19a10 10 0 0 1-20 0c0-6 4-10 10-19z" fill="#4AA3CF"/>'
      '<path d="M4 41c5-5 8-5 13 0s9 5 14 0 8-5 13 0" fill="none" stroke="#14305A" stroke-width="3" stroke-linecap="round"/>',
  107: '<path d="M12 24a12 12 0 0 1 24 0z" fill="#FFB81C"/>'
      '<path d="M5 24h38a19 16 0 0 1-12 15H17A19 16 0 0 1 5 24z" fill="#D12F5B"/>',
  106: '<path d="M24 8L44 40H4z" fill="#FFB81C"/>'
      '<path d="M24 18l8 22H16z" fill="#14305A"/>',
  105:
      '<path d="M12 40V24a12 12 0 0 1 12-12h6a11 11 0 0 1 11 11v15a3 3 0 0 1-6 0V28h-4v12h-6v-7h-6v7z" fill="#4AA3CF"/>'
          '<path d="M24 17a7 7 0 0 1 0 12z" fill="#14305A"/>',
};
