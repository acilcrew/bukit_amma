#!/usr/bin/env python3
"""Mengunduh murotal Juz 30 metode Ummi (37 file per surat, sekitar 33 MB)
ke tool/audio_mentah/, lalu memotongnya per ayat lewat potong_audio.py.

  python tool/unduh_audio.py                unduh lalu potong
  python tool/unduh_audio.py --unduh-saja   hanya unduh

Aman dijalankan ulang: file yang sudah lengkap dilewati.
Sumber: https://archive.org/details/murottal-anak-juz-30-metode-ummi
"""
import hashlib
import json
import re
import shutil
import subprocess
import sys
import time
import urllib.parse
import urllib.request
from pathlib import Path

ID = "murottal-anak-juz-30-metode-ummi"
SITUS = "https://archive.org"
TUJUAN = Path(__file__).resolve().parent / "audio_mentah"


def buka(url):
    r = urllib.request.Request(url, headers={"User-Agent": "bukit-amma/0.1"})
    return urllib.request.urlopen(r, timeout=60)


def daftar_file():
    with buka(f"{SITUS}/metadata/{ID}") as r:
        files = json.load(r).get("files", [])
    hasil = {}
    for f in files:
        m = re.fullmatch(r"Metode-Ummi-(\d{3})-[^/]*\.mp3", f.get("name", ""))
        if m and 78 <= int(m[1]) <= 114 and f.get("source") == "original":
            hasil[int(m[1])] = f
    return hasil


def cocok(berkas, info):
    if not berkas.exists():
        return False
    if info.get("md5"):
        return hashlib.md5(berkas.read_bytes()).hexdigest() == info["md5"]
    return berkas.stat().st_size == int(info.get("size", -1))


def unduh(no, info):
    akhir = TUJUAN / f"{no:03}.mp3"
    if cocok(akhir, info):
        return "sudah ada"
    sementara = akhir.with_suffix(".part")
    url = f"{SITUS}/download/{ID}/{urllib.parse.quote(info['name'])}"
    for coba in range(3):
        try:
            with buka(url) as r, sementara.open("wb") as f:
                shutil.copyfileobj(r, f)
            if cocok(sementara, info):
                sementara.replace(akhir)
                return "ok"
        except OSError as e:
            print(f"   percobaan {coba + 1} gagal: {e}")
        time.sleep(2)
    sementara.unlink(missing_ok=True)
    return "GAGAL"


def main():
    TUJUAN.mkdir(parents=True, exist_ok=True)
    try:
        files = daftar_file()
    except OSError as e:
        sys.exit(f"Tidak bisa membuka archive.org: {e}")
    if not files:
        sys.exit("Daftar file di archive.org kosong atau berubah")
    gagal = [n for n in range(78, 115) if n not in files]
    for no in sorted(files, reverse=True):
        status = unduh(no, files[no])
        print(f"{no}: {status}")
        if status == "GAGAL":
            gagal.append(no)
    print(f"\nTerunduh {37 - len(gagal)} dari 37 surat" + (f", belum: {sorted(gagal)}" if gagal else ""))
    if "--unduh-saja" in sys.argv:
        sys.exit(1 if gagal else 0)
    if not shutil.which("ffmpeg"):
        sys.exit("ffmpeg belum terpasang. Pasang dengan: winget install Gyan.FFmpeg\n"
                 "Buka terminal baru, lalu jalankan: python tool/potong_audio.py")
    print("\nMemotong per ayat...", flush=True)
    sys.exit(subprocess.run([sys.executable, str(Path(__file__).with_name("potong_audio.py"))]).returncode or bool(gagal))


if __name__ == "__main__":
    main()
