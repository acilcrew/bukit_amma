import 'dart:async';

import 'package:flutter/material.dart';
import 'package:just_audio/just_audio.dart';

import '../../data/juz30.dart';
import '../../data/simpanan.dart';
import '../../logika/quiz.dart';
import '../../logika/suara.dart';
import '../../tema.dart';
import '../../widget/gambar.dart';
import '../../widget/tombol.dart';
import 'efek_beruntun.dart';
import 'hasil.dart';

/// Layar soal quiz.
class PermainanLayar extends StatefulWidget {
  const PermainanLayar({
    super.key,
    required this.simpanan,
    required this.juz,
    required this.pemain,
  });

  final Simpanan simpanan;
  final List<Surat> juz;
  final String pemain;

  @override
  State<PermainanLayar> createState() => _PermainanLayarState();
}

class _PermainanLayarState extends State<PermainanLayar> {
  late final _quiz = PermainanQuiz(widget.juz);
  final _player = AudioPlayer();
  late final StreamSubscription<void> _selesai;

  bool _bunyi = false;
  bool _tanpaSuara = false; // file audio soal ini belum ada
  bool _tanyaAkhir = false;
  bool _berakhir = false; // cegah hasil tercatat dua kali

  @override
  void initState() {
    super.initState();
    _selesai = _player.processingStateStream.listen((s) {
      if (s != ProcessingState.completed) return;
      _player.pause();
      if (mounted) setState(() => _bunyi = false);
    });
    WidgetsBinding.instance.addPostFrameCallback((_) => _bunyikan());
  }

  @override
  void dispose() {
    _selesai.cancel();
    _player.dispose();
    super.dispose();
  }

  Future<void> _bunyikan() async {
    if (!mounted) return;
    final soal = _quiz.soal;
    setState(() {
      _bunyi = true;
      _tanpaSuara = false;
    });
    try {
      final path = pathAudio(soal.surat.no, soal.noAyat);
      if (!await adaSuara(path)) throw StateError('$path tidak ada');
      await muatSuara(_player, [path]);
      if (!mounted || soal != _quiz.soal || _quiz.sudahJawab) return;
      unawaited(_player.play());
    } catch (_) {
      if (!mounted || soal != _quiz.soal) return;
      setState(() {
        _bunyi = false;
        _tanpaSuara = true;
      });
    }
  }

  void _jawab(int i) {
    if (_quiz.sudahJawab || _tanyaAkhir) return;
    _player.pause();
    setState(() {
      _quiz.pilih(i);
      _bunyi = false;
    });
  }

  void _lanjut() {
    if (!_quiz.soalBerikutnya()) {
      _akhiri();
      return;
    }
    setState(() {});
    _bunyikan();
  }

  Future<void> _akhiri() async {
    if (_berakhir) return;
    _berakhir = true;
    await _player.stop();
    // Permainan tanpa jawaban tidak dicatat.
    if (_quiz.jawab > 0) {
      await widget.simpanan.tambahRiwayat(Riwayat(
        nama: widget.pemain,
        benar: _quiz.benar,
        jawab: _quiz.jawab,
        terbaik: _quiz.terbaik,
        waktu: DateTime.now(),
      ));
    }
    if (!mounted) return;
    final navigator = Navigator.of(context);
    if (_quiz.jawab == 0) {
      // PopScope di bawah menahan pop biasa, jadi pakai pop langsung.
      navigator.pop();
      return;
    }
    navigator.pushReplacement(MaterialPageRoute<void>(
        builder: (_) => HasilLayar(
              simpanan: widget.simpanan,
              juz: widget.juz,
              pemain: widget.pemain,
              quiz: _quiz,
            )));
  }

  @override
  Widget build(BuildContext context) {
    final membara = _quiz.membara;
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (sudahPop, _) {
        if (!sudahPop) setState(() => _tanyaAkhir = true);
      },
      child: Scaffold(
        backgroundColor: membara ? const Color(0xFFA81E46) : Warna.malam,
        body: Stack(
          fit: StackFit.expand,
          children: [
            if (membara) const EfekBeruntun(),
            Column(
              children: [
                Expanded(
                  child: SafeArea(
                    bottom: false,
                    child: Column(
                      children: [
                        _kepala(),
                        _bonus(),
                        Expanded(child: _soal()),
                      ],
                    ),
                  ),
                ),
                _panel(),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _kepala() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
      child: Row(
        children: [
          TombolBulat(
              ikon: Icons.close_rounded,
              label: 'Akhiri permainan',
              onTap: () => setState(() => _tanyaAkhir = true)),
          Expanded(
            child: Semantics(
              label: '${_quiz.nyawa} dari ${PermainanQuiz.maksNyawa} '
                  'lentera menyala',
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  for (var i = 0; i < PermainanQuiz.maksNyawa; i++)
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 5),
                      child: Lentera(
                          menyala: i < _quiz.nyawa, membara: _quiz.membara),
                    ),
                ],
              ),
            ),
          ),
          SizedBox(
            width: 52,
            child: Column(
              children: [
                Text('${_quiz.benar}',
                    style:
                        judul(28, tebal: FontWeight.w900, warna: Colors.white)),
                const Text('benar',
                    style: TextStyle(fontSize: 15, color: Colors.white)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _bonus() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 10, 20, 0),
      child: SizedBox(
        height: 44,
        child: Row(
          children: [
            for (var i = 0; i < PermainanQuiz.tiapBonus; i++)
              Container(
                width: 16,
                height: 16,
                margin: const EdgeInsets.only(right: 6),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: i < _quiz.bonusTerisi ? Warna.matahari : null,
                  border: Border.all(color: Warna.matahari, width: 3),
                ),
              ),
            Text(_quiz.membara ? 'bonus' : 'bonus lentera',
                style: const TextStyle(fontSize: 15, color: Colors.white)),
            const Spacer(),
            if (_quiz.runtun > 1)
              TweenAnimationBuilder<double>(
                key: ValueKey(_quiz.runtun),
                tween: Tween(begin: .6, end: 1),
                duration: MediaQuery.disableAnimationsOf(context)
                    ? Duration.zero
                    : const Duration(milliseconds: 450),
                curve: Curves.easeOutBack,
                builder: (_, skala, child) =>
                    Transform.scale(scale: skala, child: child),
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                  decoration: BoxDecoration(
                    color: _quiz.membara
                        ? Warna.matahari
                        : const Color(0xFF29478C),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text('${_quiz.runtun} beruntun',
                      style: judul(_quiz.membara ? 21 : 17,
                          warna: _quiz.membara ? Warna.tinta : Colors.white)),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _soal() {
    final soal = _quiz.soal;
    final panjang = soal.teks.length;
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
      children: [
        Text(
            soal.tebakSurat
                ? 'Ayat ini dari surat apa?'
                : 'Apa ayat selanjutnya?',
            textAlign: TextAlign.center,
            style: judul(27, tebal: FontWeight.w900, warna: Colors.white)),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
              color: Colors.white, borderRadius: BorderRadius.circular(28)),
          child: Column(
            children: [
              Text(soal.teks,
                  textDirection: TextDirection.rtl,
                  textAlign: TextAlign.center,
                  style: mushaf(panjang > 150
                      ? 23
                      : panjang > 70
                          ? 28
                          : 38)),
              const SizedBox(height: 6),
              FilledButton.icon(
                onPressed: _bunyikan,
                style: FilledButton.styleFrom(
                    backgroundColor: Warna.matahari,
                    foregroundColor: Warna.tinta,
                    minimumSize: const Size(0, 48)),
                icon: Icon(_bunyi
                    ? Icons.graphic_eq_rounded
                    : Icons.play_arrow_rounded),
                label: Text(_tanpaSuara
                    ? 'Suara belum tersedia'
                    : _bunyi
                        ? 'Sedang diputar'
                        : 'Putar lagi'),
              ),
            ],
          ),
        ),
        for (var i = 0; i < soal.opsi.length; i++) _pilihan(i),
      ],
    );
  }

  Widget _pilihan(int i) {
    final soal = _quiz.soal;
    final teks = soal.opsi[i];
    final hijau = _quiz.sudahJawab && i == soal.betul;
    final merah = _quiz.sudahJawab && i == _quiz.pilihan && !_quiz.tepat;
    final latar = hijau
        ? Warna.hijau
        : merah
            ? const Color(0xFF7D1433)
            : Colors.white;
    final warnaTeks = hijau || merah ? Colors.white : Warna.tinta;
    return Padding(
      padding: const EdgeInsets.only(top: 16),
      child: Material(
        color: latar,
        borderRadius: BorderRadius.circular(24),
        child: InkWell(
          borderRadius: BorderRadius.circular(24),
          onTap: () => _jawab(i),
          child: Container(
            constraints: const BoxConstraints(minHeight: 68),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 22,
                  backgroundColor: hijau || merah ? Colors.white : Warna.langit,
                  child:
                      Text('ABC'[i], style: judul(22, tebal: FontWeight.w900)),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: soal.tebakSurat
                      ? Text(teks, style: judul(23, warna: warnaTeks))
                      : Text(teks,
                          textDirection: TextDirection.rtl,
                          textAlign: TextAlign.right,
                          style: mushaf(
                              teks.length > 150
                                  ? 19
                                  : teks.length > 70
                                      ? 22
                                      : 29,
                              warna: warnaTeks)),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  String get _pesan {
    final q = _quiz;
    if (_tanyaAkhir) return 'Akhiri permainan ini?';
    if (!q.sudahJawab) return 'Soal ${q.jawab + 1} dari ${q.jumlahSoal}';
    if (!q.tepat) {
      return 'Belum tepat. Ini ${q.soal.surat.nama} ayat ${q.soal.noAyat}';
    }
    if (q.lenteraBaru) return 'Benar! Satu lentera menyala lagi';
    if (q.membara) return 'Masyaallah, ${q.runtun} beruntun!';
    return 'Benar, alhamdulillah!';
  }

  /// Bilah bawah: pesan, tombol lanjut, atau konfirmasi mengakhiri.
  Widget _panel() {
    final warna = !_tanyaAkhir && _quiz.sudahJawab
        ? (_quiz.tepat ? Warna.hijauTua : const Color(0xFFA81E46))
        : (_quiz.membara ? const Color(0xFF7D1433) : Warna.malamTua);
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: warna,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 18, 20, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Semantics(
                liveRegion: true,
                child: Text(_pesan,
                    textAlign: TextAlign.center,
                    style: judul(20, warna: Colors.white)),
              ),
              if (_tanyaAkhir) ...[
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(
                      child: TombolBesar.utama(
                          teks: 'Main terus',
                          ukuranTeks: 20,
                          onTap: () => setState(() => _tanyaAkhir = false)),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: TombolBesar(
                          teks: 'Akhiri', tinggi: 64, onTap: _akhiri),
                    ),
                  ],
                ),
              ] else if (_quiz.sudahJawab) ...[
                const SizedBox(height: 14),
                TombolBesar.utama(
                    teks: _quiz.nyawa <= 0 ? 'Lihat hasil' : 'Soal berikutnya',
                    onTap: _lanjut),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
