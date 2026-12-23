import 'dart:math';

import '../data/juz30.dart';

class Soal {
  const Soal({
    required this.surat,
    required this.noAyat,
    required this.tebakSurat,
    required this.opsi,
    required this.betul,
  });

  final Surat surat;
  final int noAyat;

  /// true: "ayat ini dari surat apa?", false: "apa ayat selanjutnya?".
  final bool tebakSurat;
  final List<String> opsi;

  /// Indeks jawaban yang benar di [opsi].
  final int betul;

  String get teks => surat.ayat[noAyat - 1];
}

typedef _Posisi = ({int surat, int ayat}); // indeks, mulai dari 0

/// Harakat dan tanda waqaf, dibuang saat membandingkan dua ayat.
final _tanda = RegExp(r'[\u0610-\u061A\u0640\u064B-\u065F\u0670\u06D6-\u06ED\u08F0-\u08F2]');

String _inti(String teks) => teks.replaceAll(_tanda, '').trim();

/// Aturan main Quiz Hafiz Pintar. Tidak bergantung pada tampilan.
class PermainanQuiz {
  PermainanQuiz(this.juz, {Random? acak}) : _acak = acak ?? Random() {
    _semua = [
      for (var s = 0; s < juz.length; s++)
        for (var a = 0; a < juz[s].ayat.length; a++) (surat: s, ayat: a)
    ];
    _dek = [..._semua]..shuffle(_acak);
    soal = buatSoal(_dek.removeLast());
  }

  static const maksNyawa = 3;
  static const tiapBonus = 5; // benar sekian kali, lentera bertambah
  static const batasMembara = 5; // beruntun di atas ini, efek menyala

  final List<Surat> juz;
  final Random _acak;
  late final List<_Posisi> _semua;
  late final List<_Posisi> _dek;

  late Soal soal;
  int nyawa = maksNyawa;
  int benar = 0;
  int jawab = 0;
  int runtun = 0;
  int terbaik = 0;
  int? pilihan;
  bool lenteraBaru = false;

  int get jumlahSoal => _semua.length;
  bool get sudahJawab => pilihan != null;
  bool get tepat => pilihan == soal.betul;
  bool get membara => runtun > batasMembara;
  bool get habis => nyawa <= 0 || _dek.isEmpty;

  /// Titik bonus yang terisi, 0 sampai [tiapBonus].
  int get bonusTerisi {
    final sisa = benar % tiapBonus;
    return sisa == 0 && sudahJawab && tepat ? tiapBonus : sisa;
  }

  void pilih(int i) {
    if (sudahJawab) return;
    pilihan = i;
    jawab++;
    if (tepat) {
      benar++;
      runtun++;
      terbaik = max(terbaik, runtun);
      lenteraBaru = benar % tiapBonus == 0 && nyawa < maksNyawa;
      if (lenteraBaru) nyawa++;
    } else {
      runtun = 0;
      nyawa--;
      lenteraBaru = false;
    }
  }

  /// Mengembalikan false jika permainan sudah berakhir.
  bool soalBerikutnya() {
    if (habis) return false;
    soal = buatSoal(_dek.removeLast());
    pilihan = null;
    lenteraBaru = false;
    return true;
  }

  String _teks(_Posisi p) => juz[p.surat].ayat[p.ayat];

  List<T> _kocok<T>(Iterable<T> isi) => isi.toList()..shuffle(_acak);

  /// Pengecoh tidak boleh ikut benar: ayat yang sama bisa muncul di lebih
  /// dari satu tempat.
  Soal buatSoal(({int surat, int ayat}) p) {
    final surat = juz[p.surat];
    final kunci = _inti(_teks(p));
    final kembar = _semua.where((y) => _inti(_teks(y)) == kunci).toList();
    final ayatTerakhir = p.ayat == surat.ayat.length - 1;
    final tebakSurat = ayatTerakhir || _acak.nextBool();

    final String benar;
    final List<String> salah;
    if (tebakSurat) {
      final larang = {for (final y in kembar) y.surat};
      benar = surat.nama;
      salah = _kocok([
        for (var s = 0; s < juz.length; s++)
          if (!larang.contains(s)) juz[s].nama
      ]).take(2).toList();
    } else {
      benar = surat.ayat[p.ayat + 1];
      final larang = {kunci};
      for (final y in kembar) {
        final ayat = juz[y.surat].ayat;
        if (y.ayat + 1 < ayat.length) larang.add(_inti(ayat[y.ayat + 1]));
      }
      // Utamakan ayat dari surat yang sama atau berdekatan.
      final calon = [
        ..._kocok(_semua.where((y) => y.surat == p.surat)).take(3),
        ..._kocok(_semua.where((y) => (y.surat - p.surat).abs() < 4)),
        ..._kocok(_semua),
      ];
      salah = [];
      for (final y in calon) {
        if (salah.length == 2) break;
        if (larang.add(_inti(_teks(y)))) salah.add(_teks(y));
      }
    }

    final opsi = _kocok([benar, ...salah]);
    return Soal(
      surat: surat,
      noAyat: p.ayat + 1,
      tebakSurat: tebakSurat,
      opsi: opsi,
      betul: opsi.indexOf(benar),
    );
  }
}
