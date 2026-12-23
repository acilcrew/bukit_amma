#!/usr/bin/env python3
"""Mengisi terjemahan tiap ayat ke assets/data/juz30.json (kunci "arti").

  python tool/unduh_arti.py

Sumber: QuranEnc.com, terjemahan Kementerian Agama RI (indonesian_affairs).
Syarat pemakaiannya: teks tidak diubah, sebut penerbit, sumber, dan nomor
versi, serta ikuti versi terbaru. Karena itu teks disimpan apa adanya, dan
nomor versi ditampilkan di lib/layar/tentang.dart.
"""
import json
import re
import sys
import time
import urllib.request
from pathlib import Path

API = "https://quranenc.com/api/v1"
KUNCI = "indonesian_affairs"
AKAR = Path(__file__).resolve().parent.parent
DATA = AKAR / "assets" / "data" / "juz30.json"
TENTANG = AKAR / "lib" / "layar" / "tentang.dart"


def ambil(url):
    for coba in range(3):
        try:
            r = urllib.request.Request(url, headers={"User-Agent": "bukit-amma/0.1"})
            with urllib.request.urlopen(r, timeout=60) as f:
                return json.load(f)
        except (OSError, ValueError) as e:
            if coba == 2:
                sys.exit(f"Gagal mengambil {url}: {e}\njuz30.json tidak diubah.")
            time.sleep(2)


def main():
    mentah = DATA.read_bytes()
    juz = json.loads(mentah.decode("utf-8"))
    daftar = ambil(f"{API}/translations/list/id").get("translations", [])
    versi = next((t.get("version") for t in daftar if t.get("key") == KUNCI), None)
    catatan = 0
    for s in juz:
        isi = ambil(f"{API}/translation/sura/{KUNCI}/{s['no']}").get("result", [])
        isi.sort(key=lambda a: int(a["aya"]))
        nomor = [int(a["aya"]) for a in isi]
        if nomor != list(range(1, len(s["ayat"]) + 1)) or not all(a["translation"].strip() for a in isi):
            sys.exit(f"Surat {s['no']}: jumlah ayat tidak cocok. juz30.json tidak diubah.")
        s["arti"] = [a["translation"] for a in isi]
        catatan += sum(bool(a.get("footnotes")) for a in isi)
        print(f"{s['no']} {s['nama']}: {len(isi)} ayat")
    teks = json.dumps(juz, ensure_ascii=False, indent=1)
    if b"\r\n" in mentah:
        teks = teks.replace("\n", "\r\n")
    sementara = DATA.with_suffix(".tmp")
    sementara.write_bytes(teks.encode("utf-8"))
    sementara.replace(DATA)
    print(f"\nSelesai: {sum(len(s['arti']) for s in juz)} ayat, versi {versi}")
    if catatan:
        print(f"{catatan} ayat punya catatan kaki di sumbernya, nomornya bisa ikut tampil di teks.")
    m = re.search(r"_versiArti = '([^']*)'", TENTANG.read_text("utf-8")) if TENTANG.exists() else None
    if versi and m and m[1] != versi:
        print(f"PERHATIAN: ubah _versiArti di lib/layar/tentang.dart dari {m[1]} menjadi {versi}")


if __name__ == "__main__":
    main()
