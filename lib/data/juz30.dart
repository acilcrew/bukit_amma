import 'dart:convert';

import 'package:flutter/services.dart';

class Surat {
  const Surat({
    required this.no,
    required this.nama,
    required this.arab,
    required this.ayat,
    this.arti = const [],
  });

  factory Surat.fromJson(Map<String, dynamic> j) => Surat(
        no: j['no'] as int,
        nama: j['nama'] as String,
        arab: j['arab'] as String,
        ayat: (j['ayat'] as List).cast<String>(),
        arti: (j['arti'] as List? ?? const []).cast<String>(),
      );

  final int no;
  final String nama;
  final String arab;
  final List<String> ayat;

  /// Terjemahan per ayat. Opsional: muncul jika kunci "arti" ada di JSON.
  final List<String> arti;
}

/// Urut dari An-Nas (114) ke An-Naba' (78), yaitu urutan mendaki.
Future<List<Surat>> muatJuz30() async {
  final isi = await rootBundle.loadString('assets/data/juz30.json');
  return (jsonDecode(isi) as List)
      .map((j) => Surat.fromJson(j as Map<String, dynamic>))
      .toList();
}

/// Relatif terhadap folder assets/, sesuai AssetSource milik audioplayers.
String pathAudio(int noSurat, int noAyat) => 'audio/$noSurat/$noAyat.mp3';
