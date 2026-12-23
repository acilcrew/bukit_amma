import 'package:flutter/services.dart';
import 'package:just_audio/just_audio.dart';

/// Hening 0,7 detik di depan setiap daftar putar. Saat jalur audio baru
/// dibuka, HP bisa menelan awal suara; biar heningnya yang tertelan.
const _hening = 'assets/audio/hening.mp3';

Future<Set<String>>? _aset;

Future<Set<String>> _siapkan() async {
  // just_audio menyimpan salinan aset dan tidak memperbaruinya sendiri,
  // jadi dikosongkan sekali tiap aplikasi dibuka.
  try {
    await AudioPlayer.clearAssetCache();
  } catch (_) {}
  final daftar = await AssetManifest.loadFromAssetBundle(rootBundle);
  return daftar.listAssets().toSet();
}

/// [path] relatif terhadap assets/, seperti hasil pathAudio().
Future<bool> adaSuara(String path) async =>
    (await (_aset ??= _siapkan())).contains('assets/$path');

/// Memuat [paths] sebagai satu daftar putar tanpa putus. Item ke-0 selalu
/// hening, jadi paths[0] berada di indeks 1.
Future<void> muatSuara(AudioPlayer player, List<String> paths) =>
    player.setAudioSources(
      [
        AudioSource.asset(_hening),
        for (final p in paths) AudioSource.asset('assets/$p'),
      ],
      initialIndex: 0,
      initialPosition: Duration.zero,
    );
