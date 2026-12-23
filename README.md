# Bukit Amma

Aplikasi hafalan Juz 30 untuk anak (Flutter).

## Menjalankan

```
flutter create . --platforms=android,ios
flutter pub get
flutter test
flutter run
```

`flutter create` hanya menambah folder platform; file yang sudah ada tidak ditimpa.

## Audio per ayat

Aplikasi membaca `assets/audio/[no_surat]/[no_ayat].mp3`, contoh `assets/audio/114/1.mp3`.

1. Jalankan `python tool/unduh_audio.py` (butuh Python 3.9+ dan ffmpeg). Skrip ini mengunduh 37 rekaman per surat ke `tool/audio_mentah/`, lalu memotongnya per ayat.
2. Untuk memotong ulang tanpa mengunduh: `python tool/potong_audio.py`. Rekaman lain juga bisa dipakai, asal nama file memuat nomor surat, misalnya `114.mp3`.
3. Dengarkan hasilnya. Kalau batasnya meleset, perbaiki waktu di `tool/laporan/[no_surat].csv`, lalu jalankan `python tool/potong_audio.py 114 --laporan`.

Rekaman dari archive.org tidak mencantumkan lisensi. Dipakai pribadi saja; minta izin dulu sebelum aplikasi disebarkan.

## Status

- Selesai: splash, daftar surat, putar otomatis per ayat
- Belum: mode mendaki, Quiz Hafiz Pintar

Teks ayat berasal dari paket npm `quran-json` dan perlu ditashih sebelum rilis.
