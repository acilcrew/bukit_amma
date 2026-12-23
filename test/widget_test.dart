import 'package:bukit_amma/juz30.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('data Juz 30 lengkap: 37 surat, 564 ayat', () async {
    final surat = await muatJuz30();
    expect(surat.length, 37);
    expect(surat.first['no'], 114);
    expect(surat.last['no'], 78);
    expect(
        surat.fold<int>(0, (n, s) => n + (s['ayat'] as List).length), 564);
  });
}
