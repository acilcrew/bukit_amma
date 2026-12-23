import 'dart:async';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';

import '../data/juz30.dart';

/// Memutar ayat-ayat satu surat, lengkap dengan pengulangan.
class PemutarAyat extends ChangeNotifier {
  PemutarAyat({
    required this.surat,
    this.ulang = 1,
    this.lanjutOtomatis = true,
    int mulai = 0,
  })  : indeks = mulai,
        sisa = ulang {
    _langganan = [
      _player.onPlayerComplete.listen((_) => _ayatSelesai()),
      _player.onDurationChanged.listen((d) => _durasi = d),
      _player.onPositionChanged.listen(_posisiBerubah),
    ];
  }

  final Surat surat;

  /// false: berhenti setelah satu ayat selesai diulang.
  final bool lanjutOtomatis;

  final _player = AudioPlayer();
  late final List<StreamSubscription<Object?>> _langganan;

  int indeks; // ayat aktif, mulai dari 0
  int ulang; // berapa kali tiap ayat diputar
  int sisa; // sisa putaran ayat aktif
  bool main = false;
  bool _dijeda = false;
  double progres = 0; // 0..1 di dalam ayat aktif
  String? pesan;

  Duration _durasi = Duration.zero;
  int _permintaan = 0; // untuk mengabaikan hasil play yang sudah basi
  bool _mati = false;

  Future<void> putar([int? ke, bool ulangi = false]) async {
    final permintaan = ++_permintaan;
    indeks = ke ?? indeks;
    if (!ulangi) sisa = ulang;
    main = true;
    _dijeda = false;
    progres = 0;
    pesan = null;
    _kabari();
    try {
      await _player.play(AssetSource(pathAudio(surat.no, indeks + 1)));
    } catch (_) {
      if (permintaan != _permintaan) return;
      main = false;
      pesan = 'Suara ayat ${indeks + 1} belum tersedia';
      _kabari();
    }
  }

  Future<void> putarAtauJeda() async {
    if (main) {
      main = false;
      _dijeda = true;
      _kabari();
      await _player.pause();
    } else if (_dijeda) {
      main = true;
      _dijeda = false;
      _kabari();
      await _player.resume();
    } else {
      await putar();
    }
  }

  /// Pindah ayat. Langsung diputar jika sedang memutar.
  Future<void> pindah(int ke) async {
    if (ke < 0 || ke >= surat.ayat.length) return;
    if (main) return putar(ke);
    _permintaan++;
    indeks = ke;
    sisa = ulang;
    _dijeda = false;
    progres = 0;
    pesan = null;
    _kabari();
    await _player.stop();
  }

  void gantiUlang() {
    const urutan = {1: 3, 3: 5, 5: 7, 7: 1};
    ulang = urutan[ulang]!;
    sisa = ulang;
    _kabari();
  }

  void _posisiBerubah(Duration posisi) {
    if (!main || _durasi == Duration.zero) return;
    progres = (posisi.inMilliseconds / _durasi.inMilliseconds).clamp(0, 1);
    _kabari();
  }

  void _ayatSelesai() {
    if (!main) return;
    if (sisa > 1) {
      sisa--;
      putar(indeks, true);
    } else if (lanjutOtomatis && indeks < surat.ayat.length - 1) {
      putar(indeks + 1);
    } else {
      if (lanjutOtomatis) indeks = 0;
      sisa = ulang;
      main = false;
      progres = 0;
      _kabari();
    }
  }

  void _kabari() {
    if (!_mati) notifyListeners();
  }

  @override
  void dispose() {
    _mati = true;
    for (final l in _langganan) {
      l.cancel();
    }
    _player.dispose();
    super.dispose();
  }
}
