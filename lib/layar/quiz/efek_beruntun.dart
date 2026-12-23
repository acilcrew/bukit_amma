import 'dart:math';

import 'package:flutter/material.dart';

import '../../tema.dart';

/// Sinar berputar dan bintang berjatuhan saat jawaban beruntun.
class EfekBeruntun extends StatefulWidget {
  const EfekBeruntun({super.key});

  @override
  State<EfekBeruntun> createState() => _EfekBeruntunState();
}

class _EfekBeruntunState extends State<EfekBeruntun>
    with SingleTickerProviderStateMixin {
  late final _jam =
      AnimationController(vsync: this, duration: const Duration(seconds: 40));

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _jam.stop();
    } else if (!_jam.isAnimating) {
      _jam.repeat();
    }
  }

  @override
  void dispose() {
    _jam.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      CustomPaint(painter: _Pelukis(_jam), size: Size.infinite);
}

class _Pelukis extends CustomPainter {
  _Pelukis(this.jam) : super(repaint: jam);

  final Animation<double> jam;

  @override
  void paint(Canvas canvas, Size size) {
    final detik = jam.value * 40;
    final pusat = Offset(size.width / 2, size.height * .39);
    final sinar = Paint()..color = const Color(0xFFC72C56);
    for (var i = 0; i < 12; i++) {
      final sudut = i * pi / 6 + jam.value * 2 * pi;
      canvas.drawArc(Rect.fromCircle(center: pusat, radius: size.height), sudut,
          .26, true, sinar);
    }
    final bintang = Paint()..color = Warna.matahari;
    for (var i = 0; i < 14; i++) {
      final jatuh = (detik / (2.8 + i % 4 * .6) + i * .21) % 1;
      final x = ((i * 83 + 26) % 380) / 390 * size.width;
      final y = jatuh * (size.height + 40) - 20;
      canvas.drawPath(
          _bintang(Offset(x, y), 9 + i % 3 * 4, jatuh * 5), bintang);
    }
  }

  Path _bintang(Offset p, double r, double putar) {
    final titik = [
      for (var k = 0; k < 10; k++)
        p +
            Offset.fromDirection(
                putar + k * pi / 5 - pi / 2, k.isEven ? r : r * .45)
    ];
    return Path()..addPolygon(titik, true);
  }

  @override
  bool shouldRepaint(_Pelukis lama) => false;
}
