import 'package:flutter/material.dart';

import '../data/juz30.dart';
import '../logika/pemutar.dart';
import '../tema.dart';
import '../widget/tombol.dart';

const _basmalah = 'بِسۡمِ ٱللَّهِ ٱلرَّحۡمَٰنِ ٱلرَّحِيمِ';

/// Memutar satu surat, otomatis lanjut dari ayat ke ayat.
class PutarSuratLayar extends StatefulWidget {
  const PutarSuratLayar(
      {super.key, required this.surat, required this.namaAnak});

  final Surat surat;
  final String namaAnak;

  @override
  State<PutarSuratLayar> createState() => _PutarSuratLayarState();
}

class _PutarSuratLayarState extends State<PutarSuratLayar> {
  late final _pemutar = PemutarAyat(surat: widget.surat);
  late final List<String> _ayat = widget.surat.ayat;
  late final List<GlobalKey> _kunci =
      List.generate(_ayat.length, (_) => GlobalKey());

  bool _tutup = false;
  final Set<int> _intip = {};
  int _terakhir = 0; // ayat yang terakhir digulir

  @override
  void initState() {
    super.initState();
    _pemutar.addListener(_perbarui);
    WidgetsBinding.instance.addPostFrameCallback((_) => _pemutar.putar(0));
  }

  @override
  void dispose() {
    _pemutar.dispose();
    super.dispose();
  }

  void _perbarui() {
    setState(() {});
    if (_pemutar.indeks != _terakhir) {
      _terakhir = _pemutar.indeks;
      _gulirKe(_terakhir);
    }
  }

  void _gulirKe(int i) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final ctx = _kunci[i].currentContext;
      if (!mounted || ctx == null) return;
      Scrollable.ensureVisible(ctx,
          alignment: .3,
          duration: MediaQuery.disableAnimationsOf(context)
              ? Duration.zero
              : const Duration(milliseconds: 350),
          curve: Curves.easeOut);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          SafeArea(
            bottom: false,
            child: KepalaLayar(
              teks: widget.surat.nama,
              labelKembali: 'Kembali ke daftar surat',
              keterangan: _pemutar.pesan ??
                  'Semangat, ${widget.namaAnak}! '
                      'Ayat ${_pemutar.indeks + 1} dari ${_ayat.length}',
            ),
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
              child: Column(
                children: [
                  Text(_basmalah,
                      textDirection: TextDirection.rtl, style: mushaf(28)),
                  const SizedBox(height: 8),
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
    final aktif = k == _pemutar.indeks;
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
              _pemutar.putar(k);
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
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Container(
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
                                  warna:
                                      sembunyi ? Colors.transparent : Warna.tinta)),
                        ),
                      ),
                      // Tetap terlihat saat ayat ditutup, sebagai petunjuk.
                      if (k < widget.surat.arti.length)
                        Padding(
                          padding: const EdgeInsets.fromLTRB(6, 4, 6, 0),
                          child: Text(widget.surat.arti[k],
                              style: const TextStyle(
                                  fontSize: 16,
                                  height: 1.45,
                                  fontStyle: FontStyle.italic,
                                  color: Warna.tinta)),
                        ),
                    ],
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
                child: TombolKontrol(
                  label: 'Per ayat',
                  onTap: _pemutar.gantiUlang,
                  isi: Text(
                      '${_pemutar.main ? _pemutar.sisa : _pemutar.ulang}x',
                      style: judul(22, warna: Colors.white)),
                ),
              ),
              TombolBulat(
                  ikon: Icons.skip_previous_rounded,
                  label: 'Ayat sebelumnya',
                  warna: Warna.hijauTua,
                  warnaIkon: Colors.white,
                  onTap: () => _pemutar.pindah(_pemutar.indeks - 1)),
              const SizedBox(width: 8),
              TombolBulat(
                  ikon: _pemutar.main
                      ? Icons.pause_rounded
                      : Icons.play_arrow_rounded,
                  label: _pemutar.main ? 'Jeda' : 'Putar',
                  ukuran: 88,
                  warna: Warna.matahari,
                  onTap: _pemutar.putarAtauJeda),
              const SizedBox(width: 8),
              TombolBulat(
                  ikon: Icons.skip_next_rounded,
                  label: 'Ayat berikutnya',
                  warna: Warna.hijauTua,
                  warnaIkon: Colors.white,
                  onTap: () => _pemutar.pindah(_pemutar.indeks + 1)),
              Expanded(
                child: TombolKontrol(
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
}
