import 'dart:async';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';

import '../juz30.dart';
import '../tema.dart';

/// Memutar satu surat, otomatis lanjut dari ayat ke ayat.
class PutarSuratLayar extends StatefulWidget {
  const PutarSuratLayar({super.key, required this.surat});

  final Map<String, dynamic> surat;

  @override
  State<PutarSuratLayar> createState() => _PutarSuratLayarState();
}

class _PutarSuratLayarState extends State<PutarSuratLayar> {
  final _player = AudioPlayer();
  late final StreamSubscription<void> _selesaiSub;
  late final int _no = widget.surat['no'] as int;
  late final List<String> _ayat = (widget.surat['ayat'] as List).cast<String>();
  late final List<GlobalKey> _kunci =
      List.generate(_ayat.length, (_) => GlobalKey());

  int _i = 0;
  int _ulang = 1;
  int _sisa = 1;
  bool _main = false;
  bool _dijeda = false;
  bool _tutup = false;
  final Set<int> _intip = {};
  String? _pesan;

  @override
  void initState() {
    super.initState();
    _selesaiSub = _player.onPlayerComplete.listen((_) => _ayatSelesai());
    WidgetsBinding.instance.addPostFrameCallback((_) => _putar(0));
  }

  @override
  void dispose() {
    _selesaiSub.cancel();
    _player.dispose();
    super.dispose();
  }

  Future<void> _putar(int i, {bool ulangi = false}) async {
    if (!mounted) return;
    setState(() {
      _i = i;
      if (!ulangi) _sisa = _ulang;
      _main = true;
      _dijeda = false;
      _pesan = null;
    });
    _gulirKe(i);
    try {
      await _player.play(AssetSource(pathAudio(_no, i + 1)));
    } catch (_) {
      if (!mounted || _i != i) return;
      setState(() {
        _main = false;
        _pesan = 'Suara ayat ${i + 1} belum tersedia';
      });
    }
  }

  void _ayatSelesai() {
    if (!mounted || !_main) return;
    if (_sisa > 1) {
      _sisa--;
      _putar(_i, ulangi: true);
    } else if (_i < _ayat.length - 1) {
      _putar(_i + 1);
    } else {
      setState(() {
        _i = 0;
        _sisa = _ulang;
        _main = false;
      });
      _gulirKe(0);
    }
  }

  Future<void> _putarAtauJeda() async {
    if (_main) {
      setState(() {
        _main = false;
        _dijeda = true;
      });
      await _player.pause();
    } else if (_dijeda) {
      setState(() {
        _main = true;
        _dijeda = false;
      });
      await _player.resume();
    } else {
      await _putar(_i);
    }
  }

  Future<void> _pindah(int i) async {
    if (i < 0 || i >= _ayat.length) return;
    if (_main) return _putar(i);
    await _player.stop();
    if (!mounted) return;
    setState(() {
      _i = i;
      _sisa = _ulang;
      _dijeda = false;
      _pesan = null;
    });
    _gulirKe(i);
  }

  void _gulirKe(int i) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final ctx = _kunci[i].currentContext;
      if (!mounted || ctx == null) return;
      Scrollable.ensureVisible(ctx,
          alignment: .3,
          duration: MediaQuery.of(context).disableAnimations
              ? Duration.zero
              : const Duration(milliseconds: 350),
          curve: Curves.easeOut);
    });
  }

  void _gantiUlang() {
    const urutan = {1: 3, 3: 5, 5: 7, 7: 1};
    setState(() {
      _ulang = urutan[_ulang]!;
      _sisa = _ulang;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          SafeArea(
            bottom: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 14),
              child: Row(
                children: [
                  TombolBulat(
                      ikon: Icons.chevron_left_rounded,
                      label: 'Kembali ke daftar surat',
                      onTap: () => Navigator.pop(context)),
                  Expanded(
                    child: Column(
                      children: [
                        Text(widget.surat['nama'] as String,
                            style: judul(28, tebal: FontWeight.w900)),
                        Text(_pesan ?? 'Ayat ${_i + 1} dari ${_ayat.length}',
                            style: const TextStyle(
                                fontSize: 16, color: Warna.tinta)),
                      ],
                    ),
                  ),
                  const SizedBox(width: 52),
                ],
              ),
            ),
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
              child: Column(
                children: [
                  for (var k = 0; k < _ayat.length; k++) _kartuAyat(k),
                ],
              ),
            ),
          ),
          _kontrol(),
        ],
      ),
    );
  }

  Widget _kartuAyat(int k) {
    final aktif = k == _i;
    final sembunyi = _tutup && !_intip.contains(k);
    return Padding(
      key: _kunci[k],
      padding: const EdgeInsets.only(bottom: 8),
      child: Material(
        color: aktif ? Colors.white : Colors.transparent,
        borderRadius: BorderRadius.circular(24),
        child: InkWell(
          borderRadius: BorderRadius.circular(24),
          onTap: () {
            if (_tutup) {
              setState(() {
                if (!_intip.remove(k)) _intip.add(k);
              });
            } else {
              _putar(k);
            }
          },
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.only(top: 10),
                  child: CircleAvatar(
                    radius: 20,
                    backgroundColor: aktif ? Warna.merah : Colors.white,
                    child: Text('${k + 1}',
                        style: judul(18,
                            warna: aktif ? Colors.white : Warna.tinta)),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 6),
                    decoration: BoxDecoration(
                      color: sembunyi
                          ? (aktif ? Warna.garis : Warna.bayangan)
                          : Colors.transparent,
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: ExcludeSemantics(
                      excluding: sembunyi,
                      child: Text(_ayat[k],
                          textDirection: TextDirection.rtl,
                          textAlign: TextAlign.right,
                          style: mushaf(34,
                              warna: sembunyi
                                  ? Colors.transparent
                                  : Warna.tinta)),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _kontrol() {
    return Container(
      decoration: const BoxDecoration(
        color: Warna.hijau,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 18, 12, 18),
          child: Row(
            children: [
              Expanded(
                child: _pilihan(
                  label: 'Per ayat',
                  onTap: _gantiUlang,
                  isi: Text('${_main ? _sisa : _ulang}x',
                      style: judul(22, warna: Colors.white)),
                ),
              ),
              TombolBulat(
                  ikon: Icons.skip_previous_rounded,
                  label: 'Ayat sebelumnya',
                  warna: Warna.hijauTua,
                  warnaIkon: Colors.white,
                  onTap: () => _pindah(_i - 1)),
              const SizedBox(width: 8),
              TombolBulat(
                  ikon:
                      _main ? Icons.pause_rounded : Icons.play_arrow_rounded,
                  label: _main ? 'Jeda' : 'Putar',
                  ukuran: 88,
                  warna: Warna.matahari,
                  onTap: _putarAtauJeda),
              const SizedBox(width: 8),
              TombolBulat(
                  ikon: Icons.skip_next_rounded,
                  label: 'Ayat berikutnya',
                  warna: Warna.hijauTua,
                  warnaIkon: Colors.white,
                  onTap: () => _pindah(_i + 1)),
              Expanded(
                child: _pilihan(
                  label: _tutup ? 'Buka ayat' : 'Tutup ayat',
                  onTap: () => setState(() {
                    _tutup = !_tutup;
                    _intip.clear();
                  }),
                  isi: Icon(
                      _tutup
                          ? Icons.visibility_rounded
                          : Icons.visibility_off_rounded,
                      color: Colors.white),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _pilihan(
      {required String label,
      required VoidCallback onTap,
      required Widget isi}) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 58,
            height: 46,
            alignment: Alignment.center,
            decoration: BoxDecoration(
                color: Warna.hijauTua,
                borderRadius: BorderRadius.circular(23)),
            child: isi,
          ),
          const SizedBox(height: 6),
          Text(label,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 14, color: Colors.white)),
        ],
      ),
    );
  }
}
