import 'package:flutter/material.dart';

import 'layar/splash.dart';
import 'tema.dart';

void main() => runApp(const BukitAmma());

class BukitAmma extends StatelessWidget {
  const BukitAmma({super.key});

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
      home: const SplashLayar(),
    );
  }
}
