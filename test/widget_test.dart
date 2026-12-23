import 'dart:math';

import 'package:bukit_amma/data/juz30.dart';
import 'package:bukit_amma/data/simpanan.dart';
import 'package:bukit_amma/logika/quiz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late List<Surat> juz;
  setUpAll(() async => juz = await muatJuz30());

  test('data Juz 30 lengkap: 37 surat, 564 ayat', () {
    expect(juz.length, 37);
    expect(juz.first.no, 114);
    expect(juz.last.no, 78);
    expect(juz.fold<int>(0, (n, s) => n + s.ayat.length), 564);
  });

  test('soal quiz selalu punya 3 pilihan berbeda dengan jawaban benar', () {
    final quiz = PermainanQuiz(juz, acak: Random(1));
    do {
      final soal = quiz.soal;
      expect(soal.opsi.toSet().length, 3, reason: soal.teks);
      expect(soal.opsi[soal.betul],
          soal.tebakSurat ? soal.surat.nama : soal.surat.ayat[soal.noAyat]);
      quiz.pilih(soal.betul);
    } while (quiz.soalBerikutnya());
    expect(quiz.benar, 564);
  });

  test('salah memadamkan lentera, 5 benar menyalakannya lagi', () {
    final quiz = PermainanQuiz(juz, acak: Random(2));
    quiz.pilih((quiz.soal.betul + 1) % 3);
    expect(quiz.nyawa, 2);
    for (var i = 0; i < 5; i++) {
      quiz.soalBerikutnya();
      quiz.pilih(quiz.soal.betul);
    }
    expect(quiz.nyawa, 3);
    expect(quiz.lenteraBaru, isTrue);
  });

  test('permainan berakhir setelah 3 kali salah', () {
    final quiz = PermainanQuiz(juz, acak: Random(3));
    for (var i = 0; i < 3; i++) {
      quiz.pilih((quiz.soal.betul + 1) % 3);
      expect(quiz.soalBerikutnya(), i < 2);
    }
  });

  test('simpanan: nama, hafalan, dan papan juara', () async {
    SharedPreferences.setMockInitialValues({});
    final s = await Simpanan.muat();
    await s.simpanNama(' Roy ');
    expect(s.nama, 'Roy');

    await s.tandaiHafal(114, 1);
    expect(s.jumlahHafal(juz.first), 1);
    await s.tandaiHafal(114, 1);
    expect(s.jumlahHafal(juz.first), 0);

    for (final (nama, benar) in [('Roy', 3), ('roy', 9), ('Ana', 5)]) {
      await s.tambahRiwayat(Riwayat(
          nama: nama,
          benar: benar,
          jawab: 10,
          terbaik: 2,
          waktu: DateTime(2026)));
    }
    expect(s.papanJuara.map((r) => r.benar), [9, 5]);
    expect(s.riwayat.length, 3);
  });
}
