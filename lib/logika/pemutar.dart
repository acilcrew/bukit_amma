import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:just_audio/just_audio.dart';

import '../data/juz30.dart';
import 'suara.dart';

/// Memutar ayat-ayat satu surat, lengkap dengan pengulangan.
///
/// Sisa surat dimuat sebagai satu daftar putar, supaya jalur audio tidak
/// dibuka ulang di tiap ayat dan awal bacaan tidak hilang.
class PemutarAyat extends ChangeNotifier {
  PemutarAyat({
    required this.surat,
    this.ulang = 1,
    this.lanjutOtomatis = true,
    int mulai = 0,
  })  : indeks = mulai,
        sisa = ulang {
    _langganan = [
      _player.processingStateStream.listen((s) {
        if (s == ProcessingState.completed && _urutan.isNotEmpty) {
          _ayatSelesai();
        }
      }),
      _player.currentIndexStream.listen(_itemBerubah),
      _player.positionStream.listen(_posisiBerubah),
      _player.errorStream.listen((_) => _gagal(_permintaan)),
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

  /// Indeks ayat tiap item daftar putar; item 0 (hening) bernilai -1.
  /// Kosong selama daftar baru belum selesai dimuat.
  List<int> _urutan = const [];
  bool _ulangBerubah = false; // daftar putar perlu disusun ulang
  int _permintaan = 0; // untuk mengabaikan hasil play yang sudah basi
  bool _mati = false;

  Future<void> putar([int? ke, bool ulangi = false]) async {
    final permintaan = ++_permintaan;
    indeks = ke ?? indeks;
    if (!ulangi) sisa = ulang;
    main = true;
    _dijeda = false;
    _ulangBerubah = false;
    _urutan = const [];
    progres = 0;
    pesan = null;
    _kabari();
    try {
      await _player.pause();
      final urutan = <int>[-1];
      final paths = <String>[];
      final akhir = lanjutOtomatis ? surat.ayat.length - 1 : indeks;
      for (var a = indeks; a <= akhir; a++) {
        final path = pathAudio(surat.no, a + 1);
        if (!await adaSuara(path)) break;
        final kali = a == indeks ? sisa : ulang;
        for (var n = 0; n < kali; n++) {
          urutan.add(a);
          paths.add(path);
        }
      }
      if (permintaan != _permintaan) return;
      if (paths.isEmpty) return _gagal(permintaan);
      await muatSuara(_player, paths);
      if (permintaan != _permintaan) return;
      _urutan = urutan;
      if (main) unawaited(_player.play());
    } catch (_) {
      _gagal(permintaan);
    }
  }

  void _gagal(int permintaan) {
    if (_mati || permintaan != _permintaan) return;
    main = false;
    _dijeda = false;
    _urutan = const [];
    pesan = 'Suara ayat ${indeks + 1} belum tersedia';
    _kabari();
  }

  /// Daftar putar pindah ke item berikutnya: ayat baru atau ulangan.
  void _itemBerubah(int? item) {
    if (item == null || item < 2 || item >= _urutan.length) return;
    if (_ulangBerubah) return _ayatSelesai();
    if (_urutan[item] == indeks) {
      sisa--;
    } else {
      indeks = _urutan[item];
      sisa = ulang;
    }
    progres = 0;
    _kabari();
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
      if (_urutan.isNotEmpty) unawaited(_player.play());
    } else {
      await putar();
    }
  }

  /// Pindah ayat. Langsung diputar jika sedang memutar.
  Future<void> pindah(int ke) async {
    if (ke < 0 || ke >= surat.ayat.length) return;
    if (main) return putar(ke);
    _permintaan++;
    _urutan = const [];
    indeks = ke;
    sisa = ulang;
    _dijeda = false;
    progres = 0;
    pesan = null;
    _kabari();
    await _player.pause();
  }

  void gantiUlang() {
    const urutan = {1: 3, 3: 5, 5: 7, 7: 1};
    ulang = urutan[ulang]!;
    sisa = ulang;
    _ulangBerubah = true;
    _kabari();
  }

  void _posisiBerubah(Duration posisi) {
    final durasi = _player.duration?.inMilliseconds ?? 0;
    if (!main || _urutan.isEmpty || durasi == 0) return;
    if (_player.currentIndex == 0) return; // masih hening pembuka
    progres = (posisi.inMilliseconds / durasi).clamp(0, 1);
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
      _urutan = const [];
      _player.pause();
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
