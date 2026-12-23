import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

/// Gambar latar dari potongan SVG berukuran kanvas desain (390 x 844),
/// menempel di bagian bawah layar.
class LatarSvg extends StatelessWidget {
  const LatarSvg(this.isi, {super.key, this.atas = false});

  final String isi;

  /// true: menempel di bagian atas layar.
  final bool atas;

  @override
  Widget build(BuildContext context) => SvgPicture.string(
        bungkusSvg(isi),
        fit: BoxFit.cover,
        alignment: atas ? Alignment.topCenter : Alignment.bottomCenter,
        excludeFromSemantics: true,
      );
}

String bungkusSvg(String isi, {num lebar = 390, num tinggi = 844}) =>
    '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 $lebar $tinggi">'
    '$isi</svg>';

/// Lentera quiz: menyala berarti satu nyawa.
class Lentera extends StatelessWidget {
  const Lentera({
    super.key,
    required this.menyala,
    this.membara = false,
    this.lebar = 40,
  });

  final bool menyala;
  final bool membara;
  final double lebar;

  @override
  Widget build(BuildContext context) {
    final (rangka, badan, api) = menyala
        ? ('#FFF6DC', '#FFB81C', '#FFFFFF')
        : membara
            ? ('#E58AA4', '#7D1433', '#7D1433')
            : ('#6E84B8', '#14234D', '#14234D');
    return SvgPicture.string(
      bungkusSvg(
        '<path d="M20 2a6 6 0 1 1 0 12a6 6 0 1 1 0-12" fill="none" '
        'stroke="$rangka" stroke-width="3"/>'
        '<path d="M8 22L20 11l12 11z" fill="$rangka"/>'
        '<path d="M6 22h28l-4 26H10z" fill="$badan"/>'
        '<ellipse cx="20" cy="35" rx="6" ry="9" fill="$api"/>'
        '<path d="M10 48h20v6H10z" fill="$rangka"/>',
        lebar: 40,
        tinggi: 56,
      ),
      width: lebar,
      height: lebar * 1.4,
      excludeFromSemantics: true,
    );
  }
}
