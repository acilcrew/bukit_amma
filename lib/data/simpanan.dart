import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'juz30.dart';

/// Hasil satu permainan quiz.
class Riwayat {
  const Riwayat({
    required this.nama,
    required this.benar,
    required this.jawab,
    required this.terbaik,
    required this.waktu,
  });

  factory Riwayat.fromJson(Map<String, dynamic> j) => Riwayat(
        nama: j['nama'] as String,
        benar: j['benar'] as int,
        jawab: j['jawab'] as int,
        terbaik: j['terbaik'] as int,
        waktu: DateTime.fromMillisecondsSinceEpoch(j['waktu'] as int),
      );

  final String nama;
  final int benar;
  final int jawab;
  final int terbaik;
  final DateTime waktu;

  Map<String, dynamic> toJson() => {
        'nama': nama,
        'benar': benar,
        'jawab': jawab,
        'terbaik': terbaik,
        'waktu': waktu.millisecondsSinceEpoch,
      };
}

/// Semua data yang disimpan di perangkat. Layar ikut berubah lewat
/// [ListenableBuilder].
class Simpanan extends ChangeNotifier {
  Simpanan._(this._pref);

  static const _kunciNama = 'nama';
  static const _kunciHafal = 'hafal';
  static const _kunciRiwayat = 'quiz.riwayat';
  static const maksRiwayat = 50;

  final SharedPreferences _pref;

  static Future<Simpanan> muat() async =>
      Simpanan._(await SharedPreferences.getInstance());

  String get nama => _pref.getString(_kunciNama) ?? '';

  Future<void> simpanNama(String nama) async {
    await _pref.setString(_kunciNama, nama.trim());
    notifyListeners();
  }

  // Ayat hafal disimpan sebagai "noSurat:noAyat", noAyat mulai dari 1.
  Set<String> get _hafal => {...?_pref.getStringList(_kunciHafal)};

  bool sudahHafal(int noSurat, int noAyat) =>
      _hafal.contains('$noSurat:$noAyat');

  Future<void> tandaiHafal(int noSurat, int noAyat) async {
    final hafal = _hafal;
    final kunci = '$noSurat:$noAyat';
    if (!hafal.remove(kunci)) hafal.add(kunci);
    await _pref.setStringList(_kunciHafal, hafal.toList());
    notifyListeners();
  }

  int jumlahHafal(Surat s) {
    final hafal = _hafal;
    return [
      for (var a = 1; a <= s.ayat.length; a++)
        if (hafal.contains('${s.no}:$a')) a
    ].length;
  }

  /// Terbaru di urutan pertama.
  List<Riwayat> get riwayat => [
        for (final r in _pref.getStringList(_kunciRiwayat) ?? const <String>[])
          Riwayat.fromJson(jsonDecode(r) as Map<String, dynamic>)
      ];

  Future<void> tambahRiwayat(Riwayat baru) async {
    final semua = [baru, ...riwayat].take(maksRiwayat);
    await _pref.setStringList(
        _kunciRiwayat, [for (final r in semua) jsonEncode(r.toJson())]);
    notifyListeners();
  }

  /// Skor terbaik tiap nama, urut dari yang tertinggi.
  List<Riwayat> get papanJuara {
    final terbaik = <String, Riwayat>{};
    for (final r in riwayat.where((r) => r.benar > 0)) {
      final kunci = r.nama.toLowerCase();
      if (r.benar > (terbaik[kunci]?.benar ?? 0)) terbaik[kunci] = r;
    }
    return terbaik.values.toList()..sort((a, b) => b.benar - a.benar);
  }
}
