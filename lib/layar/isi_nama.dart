import 'package:flutter/material.dart';

import '../data/juz30.dart';
import '../data/simpanan.dart';
import '../tema.dart';
import '../widget/gambar.dart';
import '../widget/tombol.dart';
import 'splash.dart';

/// Layar "tulis namamu": nama langsung muncul di gambar ([pratinjau]).
/// Dipakai untuk nama anak dan nama pemain quiz.
class LayarIsiNama extends StatefulWidget {
  const LayarIsiNama({
    super.key,
    required this.tanya,
    required this.keterangan,
    required this.tombol,
    required this.latar,
    required this.warnaLatar,
    required this.pratinjau,
    required this.onSelesai,
    this.warnaTeks = Warna.tinta,
    this.namaAwal = '',
    this.bisaKembali = false,
  });

  final String tanya;
  final String keterangan;
  final String tombol;
  final String latar; // potongan SVG
  final Color warnaLatar;
  final Color warnaTeks;
  final String namaAwal;
  final bool bisaKembali;

  /// Ditaruh di atas latar, memakai koordinat kanvas desain 390 x 844.
  final Widget Function(String nama) pratinjau;
  final void Function(BuildContext context, String nama) onSelesai;

  @override
  State<LayarIsiNama> createState() => _LayarIsiNamaState();
}

class _LayarIsiNamaState extends State<LayarIsiNama> {
  late final _isi = TextEditingController(text: widget.namaAwal);

  String get _nama => _isi.text.trim();

  @override
  void dispose() {
    _isi.dispose();
    super.dispose();
  }

  void _kirim() {
    if (_nama.isNotEmpty) widget.onSelesai(context, _nama);
  }

  @override
  Widget build(BuildContext context) {
    final keyboard = MediaQuery.viewInsetsOf(context).bottom;
    final pendek = MediaQuery.sizeOf(context).height < 720;
    final judulTanya = Text(widget.tanya,
        style: judul(50, tebal: FontWeight.w900, warna: widget.warnaTeks));
    return Scaffold(
      backgroundColor: widget.warnaLatar,
      resizeToAvoidBottomInset: false,
      body: Stack(
        fit: StackFit.expand,
        children: [
          FittedBox(
            fit: BoxFit.cover,
            // Di layar pendek gambar diturunkan agar tidak tertimpa isian.
            alignment: pendek ? const Alignment(0, .5) : Alignment.bottomCenter,
            child: SizedBox(
              width: 390,
              height: 844,
              child: Stack(
                children: [
                  Positioned.fill(child: LatarSvg(widget.latar)),
                  widget.pratinjau(_nama.isEmpty ? '...' : _nama),
                ],
              ),
            ),
          ),
          SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(28, 16, 28, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (widget.bisaKembali)
                    TombolBulat(
                        ikon: Icons.chevron_left_rounded,
                        label: 'Kembali',
                        onTap: () => Navigator.pop(context)),
                  SizedBox(height: pendek ? 8 : 24),
                  // Di layar pendek judul dibuat satu baris.
                  pendek
                      ? FittedBox(fit: BoxFit.scaleDown, child: judulTanya)
                      : judulTanya,
                  SizedBox(height: pendek ? 8 : 14),
                  Text(widget.keterangan,
                      style: TextStyle(
                          fontSize: pendek ? 17 : 19, color: widget.warnaTeks)),
                  SizedBox(height: pendek ? 12 : 20),
                  TextField(
                    controller: _isi,
                    maxLength: 12,
                    textInputAction: TextInputAction.done,
                    textCapitalization: TextCapitalization.words,
                    onChanged: (_) => setState(() {}),
                    onSubmitted: (_) => _kirim(),
                    style: judul(30),
                    decoration: InputDecoration(
                      hintText: 'Namaku...',
                      counterText: '',
                      filled: true,
                      fillColor: Colors.white,
                      contentPadding: const EdgeInsets.symmetric(
                          horizontal: 22, vertical: 18),
                      enabledBorder: _garis(Warna.tinta),
                      focusedBorder: _garis(Warna.merah),
                    ),
                  ),
                ],
              ),
            ),
          ),
          Positioned(
            left: 28,
            right: 28,
            bottom: keyboard > 0 ? keyboard + 12 : 32,
            child: TombolBesar.utama(
              teks: _nama.isEmpty ? 'Isi namamu dulu, ya' : widget.tombol,
              onTap: _nama.isEmpty ? null : _kirim,
            ),
          ),
        ],
      ),
    );
  }

  OutlineInputBorder _garis(Color warna) => OutlineInputBorder(
        borderRadius: BorderRadius.circular(24),
        borderSide: BorderSide(color: warna, width: 4),
      );
}

/// Nama anak, dipakai untuk sapaan di seluruh aplikasi.
class LayarNamaAnak extends StatelessWidget {
  const LayarNamaAnak({super.key, required this.simpanan, required this.juz});

  final Simpanan simpanan;
  final List<Surat> juz;

  static const _latar = '<circle cx="290" cy="560" r="104" fill="#FFE3A3"/>'
      '<circle cx="290" cy="560" r="72" fill="#FFB81C"/>'
      '<path d="M0 625C50 565 70 545 100 545S220 660 390 580V844H0z" fill="#9AD48A"/>'
      '<path d="M0 690C70 620 150 640 220 680S330 690 390 640V844H0z" fill="#55B06B"/>'
      '<path d="M0 760C90 700 190 720 260 750S350 760 390 732V844H0z" fill="#1F7A4D"/>'
      '<path d="M150 844C130 780 270 750 230 700C200 660 90 660 100 556" fill="none" stroke="#FFF6DC" stroke-width="20" stroke-linecap="round"/>'
      '<path d="M100 550V394" stroke="#14305A" stroke-width="7" stroke-linecap="round"/>';

  @override
  Widget build(BuildContext context) {
    final sudahPunyaNama = simpanan.nama.isNotEmpty;
    return LayarIsiNama(
      tanya: 'Siapa namamu?',
      keterangan: 'Tulis namamu, lihat benderanya!',
      tombol: 'Ayo mulai',
      latar: _latar,
      warnaLatar: Warna.langit,
      namaAwal: simpanan.nama,
      bisaKembali: sudahPunyaNama,
      pratinjau: (nama) =>
          Positioned(left: 103, top: 398, child: _Bendera(nama)),
      onSelesai: (context, nama) async {
        await simpanan.simpanNama(nama);
        if (!context.mounted) return;
        if (sudahPunyaNama) {
          Navigator.pop(context);
        } else {
          Navigator.pushReplacement(
              context,
              MaterialPageRoute<void>(
                  builder: (_) => SplashLayar(simpanan: simpanan, juz: juz)));
        }
      },
    );
  }
}

class _Bendera extends StatefulWidget {
  const _Bendera(this.nama);

  final String nama;

  @override
  State<_Bendera> createState() => _BenderaState();
}

class _BenderaState extends State<_Bendera>
    with SingleTickerProviderStateMixin {
  late final _kibar = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 1600));

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _kibar.stop();
      _kibar.value = .5;
    } else if (!_kibar.isAnimating) {
      _kibar.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _kibar.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _kibar,
      builder: (_, child) => Transform(
          transform: Matrix4.skewY((_kibar.value - .5) * .1), child: child),
      child: Container(
        height: 68,
        constraints: const BoxConstraints(minWidth: 96, maxWidth: 262),
        padding: const EdgeInsets.symmetric(horizontal: 22),
        decoration: const BoxDecoration(
          color: Warna.merah,
          borderRadius: BorderRadius.horizontal(right: Radius.circular(20)),
        ),
        child: Center(
          widthFactor: 1,
          child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(widget.nama, style: judul(28, warna: Colors.white))),
        ),
      ),
    );
  }
}
