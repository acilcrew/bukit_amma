import 'dart:convert';

import 'package:flutter/services.dart';

/// Tiap surat: {no, nama, arab, ayat: [teks, ...]}, urut dari An-Nas ke An-Naba'.
Future<List<Map<String, dynamic>>> muatJuz30() async {
  final isi = await rootBundle.loadString('assets/data/juz30.json');
  return (jsonDecode(isi) as List).cast<Map<String, dynamic>>();
}

/// Relatif terhadap folder assets/, sesuai AssetSource milik audioplayers.
String pathAudio(int noSurat, int noAyat) => 'audio/$noSurat/$noAyat.mp3';
