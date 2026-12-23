# Peta kode Bukit Amma

Aplikasi Flutter untuk hafalan Juz 30 anak. Desain acuan: canvas
"Aplikasi hafalan Juz 30 anak" (kanvas ponsel 390 x 844).

## Struktur

```
lib/
  main.dart               Titik awal: muat simpanan + data, tentukan layar pertama
  tema.dart               Warna dan gaya huruf (judul, mushaf)
  data/
    juz30.dart            Model Surat, muatJuz30(), pathAudio()
    simpanan.dart         Nama, ayat hafal, riwayat quiz (shared_preferences)
  logika/                 Tanpa tampilan
    pemutar.dart          PemutarAyat: putar, jeda, ulang, lanjut ayat
    quiz.dart             PermainanQuiz: soal, pengecoh, lentera, skor
    suara.dart            Muat daftar putar (just_audio), cek file audio ada
  widget/
    tombol.dart           TombolBesar, TombolBulat, TombolKontrol, KepalaLayar
    gambar.dart           LatarSvg, bungkusSvg(), Lentera
  layar/
    isi_nama.dart         LayarIsiNama (umum) dan LayarNamaAnak
    splash.dart           Halaman awal, tiga menu
    peta.dart             Home: peta bukit surat dan progres
    hafalan_ayat.dart     Hafalan per ayat
    daftar_surat.dart     Hafalan bebas: daftar surat
    putar_surat.dart      Hafalan bebas: putar otomatis satu surat
    tentang.dart          Author, versi, sumber audio, kebijakan privasi
    quiz/
      menu.dart           Menu quiz dan isi nama pemain
      permainan.dart      Layar soal
      efek_beruntun.dart  Animasi saat beruntun di atas 5
      hasil.dart          Akhir permainan
      papan.dart          Papan juara dan riwayat
test/
  widget_test.dart        Data, aturan quiz, simpanan
tool/
  unduh_audio.py          Unduh murotal mentah
  potong_audio.py         Potong jadi per ayat
  unduh_arti.py           Isi terjemahan ke juz30.json
```

## Alur layar

```
(belum ada nama) LayarNamaAnak -> Splash
Splash -> Peta -> HafalanAyat
       -> Tentang
       -> DaftarSurat -> PutarSurat
       -> MenuQuiz -> nama pemain -> Permainan -> Hasil
                   -> PapanLayar (juara / riwayat)
Ketuk sapaan di Splash untuk ganti nama.
```

## Aset

| Aset | Lokasi |
|---|---|
| Teks ayat | `assets/data/juz30.json` |
| Audio per ayat | `assets/audio/{noSurat}/{noAyat}.mp3` |
| Hening pembuka daftar putar | `assets/audio/hening.mp3` |
| Gambar splash | `assets/images/splash.svg`, `splash_matahari.svg` |
| Huruf | `assets/fonts/` |

- **Menambah audio:** taruh file sesuai pola di atas. Folder tiap surat sudah
  terdaftar di `pubspec.yaml`, jadi kode tidak perlu diubah. Selama file belum
  ada, layar menampilkan "belum tersedia".
- **Terjemahan:** `python tool/unduh_arti.py` mengisi kunci `"arti": [...]`
  tiap surat di `juz30.json`. Muncul otomatis di layar per ayat dan putar
  surat. Teks dari QuranEnc.com tidak boleh diubah.

## Data tersimpan di perangkat

| Kunci | Isi |
|---|---|
| `nama` | Nama anak |
| `hafal` | Daftar `"noSurat:noAyat"` |
| `quiz.riwayat` | Maksimal 50 permainan, terbaru di depan (JSON) |

## Aturan quiz

- Tiap ayat keluar paling banyak sekali per permainan.
- Dua jenis soal: tebak nama surat, atau tebak ayat selanjutnya. Ayat
  terakhir surat selalu tebak nama surat.
- 3 lentera (nyawa). Tiap 5 jawaban benar mengembalikan satu.
- Beruntun di atas 5 menyalakan efek.
- Papan juara hanya berisi pemain di perangkat ini (skor terbaik tiap nama).

## Batasan yang diketahui

- Sorotan kata dikira-kira dari lama audio dan panjang kata, belum memakai
  data waktu per kata.
- Bukit di layar per ayat hanya hiasan, bukan petunjuk nada.
- Teks ayat perlu ditashih sebelum rilis.

## Perintah

```
flutter pub get
flutter run
flutter analyze
flutter test
```
