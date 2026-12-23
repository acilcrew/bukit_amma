import 'package:flutter/material.dart';

import 'data/juz30.dart';
import 'data/simpanan.dart';
import 'layar/isi_nama.dart';
import 'layar/splash.dart';
import 'tema.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(BukitAmma(
    simpanan: await Simpanan.muat(),
    juz: await muatJuz30(),
  ));
}

class BukitAmma extends StatelessWidget {
  const BukitAmma({super.key, required this.simpanan, required this.juz});

  final Simpanan simpanan;
  final List<Surat> juz;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Bukit Amma',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        fontFamily: 'Andika',
        scaffoldBackgroundColor: Warna.langit,
        colorScheme: ColorScheme.fromSeed(seedColor: Warna.hijau),
        textTheme: const TextTheme().apply(bodyColor: Warna.tinta),
      ),
      // Di layar lebar (desktop, web) tampilan tetap selebar ponsel.
      builder: (context, child) => ColoredBox(
        color: Warna.malamTua,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 430),
            child: ClipRect(child: child),
          ),
        ),
      ),
      home: simpanan.nama.isEmpty
          ? LayarNamaAnak(simpanan: simpanan, juz: juz)
          : SplashLayar(simpanan: simpanan, juz: juz),
    );
  }
}
