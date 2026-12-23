#!/usr/bin/env python3
"""Memotong rekaman murotal per surat menjadi file per ayat.

Masukan : tool/audio_mentah/*078*.mp3 ... *114*.mp3 (nama file memuat nomor surat)
Keluaran: assets/audio/[no_surat]/[no_ayat].mp3
Laporan : tool/laporan/[no_surat].csv

  python tool/potong_audio.py              semua surat yang ada
  python tool/potong_audio.py 114 113      surat tertentu
  python tool/potong_audio.py 114 --tebak-ulang   abaikan CSV, tebak batasnya lagi

Kalau CSV laporan sudah ada, waktu di CSV itulah yang dipakai. Jadi untuk
memperbaiki batas ayat, ubah kolom mulai/selesai (detik) lalu jalankan lagi.
Tanpa CSV, batas ditebak dari jeda sunyi dan panjang teks, dan hasilnya wajib
didengarkan. Butuh ffmpeg di PATH.
"""
import argparse
import csv
import json
import re
import subprocess
import sys
from pathlib import Path

AKAR = Path(__file__).resolve().parent.parent
MENTAH = AKAR / "tool" / "audio_mentah"
LAPORAN = AKAR / "tool" / "laporan"
AUDIO = AKAR / "assets" / "audio"
TAAWUDZ = "أعوذ بالله من الشيطان الرجيم"
BASMALAH = "بسم الله الرحمن الرحيم"


def ffmpeg(*arg):
    r = subprocess.run(["ffmpeg", "-hide_banner", "-nostdin", *map(str, arg)],
                       capture_output=True, text=True, encoding="utf-8", errors="replace")
    if r.returncode:
        raise RuntimeError(r.stderr.strip()[-500:])
    return r.stderr


def bobot(teks):
    """Perkiraan panjang bacaan: huruf dasar, ditambah mad dan tasydid."""
    huruf = len(re.findall(r"[\u0621-\u063A\u0641-\u064A\u0671]", teks))
    panjang = len(re.findall(r"[\u0651\u0653\u0670]", teks))
    return huruf + panjang + 3


def suara(berkas, ambang, jeda):
    """Daftar bagian bersuara [(mulai, selesai)]."""
    log = ffmpeg("-i", berkas, "-af", f"silencedetect=noise={ambang}dB:d={jeda}", "-f", "null", "-")
    j, m, d = re.findall(r"time=(\d+):(\d+):([\d.]+)", log)[-1]
    total = int(j) * 3600 + int(m) * 60 + float(d)
    awal = [max(0.0, float(x)) for x in re.findall(r"silence_start: (-?[\d.]+)", log)]
    akhir = [float(x) for x in re.findall(r"silence_end: ([\d.]+)", log)]
    if len(akhir) < len(awal):
        akhir.append(total)
    bagian, pos = [], 0.0
    for a, b in zip(awal, akhir):
        if a - pos > 0.12:
            bagian.append((pos, a))
        pos = b
    if total - pos > 0.12:
        bagian.append((pos, total))
    return bagian


def cocokkan(bagian, berat):
    """Bagi potongan suara menjadi len(berat) kelompok berurutan (pemrograman dinamis)."""
    m, n = len(bagian), len(berat)
    if m < n:
        return None
    kum = [0.0]
    for a, b in bagian:
        kum.append(kum[-1] + b - a)
    laju = kum[-1] / sum(berat)
    jeda = [bagian[i][0] - bagian[i - 1][1] for i in range(1, m)]
    rata = sum(jeda) / len(jeda) if jeda else 1
    INF = float("inf")
    biaya = [[INF] * (m + 1) for _ in range(n + 1)]
    asal = [[0] * (m + 1) for _ in range(n + 1)]
    biaya[0][0] = 0.0
    for k in range(1, n + 1):
        harap = laju * berat[k - 1]
        for j in range(k, m - (n - k) + 1):
            for i in range(k - 1, j):
                if biaya[k - 1][i] == INF:
                    continue
                c = biaya[k - 1][i] + ((kum[j] - kum[i] - harap) / harap) ** 2
                if j < m:  # batas ayat lebih mungkin di jeda yang panjang
                    c -= 0.15 * min(jeda[j - 1] / rata, 2.5)
                if c < biaya[k][j]:
                    biaya[k][j], asal[k][j] = c, i
    if biaya[n][m] == INF:
        return None
    hasil, j = [], m
    for k in range(n, 0, -1):
        i = asal[k][j]
        durasi = kum[j] - kum[i]
        hasil.append((bagian[i][0], bagian[j - 1][1], durasi / (laju * berat[k - 1])))
        j = i
    return biaya[n][m] / n, hasil[::-1]


def tebak(berkas, ayat, ambang):
    """Coba beberapa jeda dan pembuka, ambil yang paling cocok."""
    terbaik = None
    berat = [bobot(t) for t in ayat]
    for jeda in (0.5, 0.35, 0.25, 0.15):
        bagian = suara(berkas, ambang, jeda)
        for pembuka in ([BASMALAH], [], [TAAWUDZ, BASMALAH]):
            r = cocokkan(bagian, [bobot(t) for t in pembuka] + berat)
            if r and (terbaik is None or r[0] < terbaik[0] - 1e-6):
                terbaik = (r[0], r[1][len(pembuka):], len(pembuka))
    return terbaik


def nomor_surat(nama):
    for x in re.findall(r"\d+", nama):
        if 78 <= int(x) <= 114:
            return int(x)
    return None


def main():
    p = argparse.ArgumentParser(description="Potong murotal per ayat")
    p.add_argument("surat", nargs="*", type=int)
    p.add_argument("--tebak-ulang", action="store_true", help="abaikan CSV laporan, tebak batas lagi")
    p.add_argument("--ambang", type=float, default=-35, help="batas sunyi dalam dB (bawaan -35)")
    o = p.parse_args()
    data = {s["no"]: s for s in json.loads((AKAR / "assets/data/juz30.json").read_text("utf-8"))}
    berkas = {}
    for f in sorted(MENTAH.iterdir()) if MENTAH.exists() else []:
        if f.suffix.lower() in (".mp3", ".m4a", ".wav", ".ogg") and (n := nomor_surat(f.stem)):
            berkas[n] = f
    pilih = o.surat or sorted(berkas, reverse=True)
    if not pilih:
        sys.exit(f"Belum ada rekaman di {MENTAH}")
    LAPORAN.mkdir(exist_ok=True)
    gagal = 0
    for no in pilih:
        if no not in berkas or no not in data:
            print(f"{no}: rekaman tidak ditemukan")
            gagal += 1
            continue
        s, lap = data[no], LAPORAN / f"{no}.csv"
        if lap.exists() and not o.tebak_ulang:
            with lap.open(encoding="utf-8-sig", newline="") as f:
                baris = [(float(r["mulai"]), float(r["selesai"]), r["status"]) for r in csv.DictReader(f)]
            if len(baris) != len(s["ayat"]):
                print(f"{no} {s['nama']}: CSV harus berisi {len(s['ayat'])} baris")
                gagal += 1
                continue
        else:
            t = tebak(berkas[no], s["ayat"], o.ambang)
            if not t:
                print(f"{no} {s['nama']}: jeda yang terdeteksi kurang dari jumlah ayat, coba --ambang -30")
                gagal += 1
                continue
            baris = [(a, b, "ok" if 0.65 <= r <= 1.5 else "PERIKSA") for a, b, r in t[1]]
            with lap.open("w", encoding="utf-8-sig", newline="") as f:
                w = csv.writer(f)
                w.writerow(["ayat", "mulai", "selesai", "status", "teks"])
                for k, (a, b, st) in enumerate(baris):
                    w.writerow([k + 1, f"{a:.2f}", f"{b:.2f}", st, s["ayat"][k]])
        tujuan = AUDIO / str(no)
        tujuan.mkdir(parents=True, exist_ok=True)
        for k, (a, b, _) in enumerate(baris):
            awal = max(0, a - 0.15, (baris[k - 1][1] + a) / 2 if k else 0)
            akhir = min(b + 0.25, (b + baris[k + 1][0]) / 2) if k + 1 < len(baris) else b + 0.25
            ffmpeg("-y", "-i", berkas[no], "-ss", f"{awal:.3f}", "-to", f"{akhir:.3f}", "-vn",
                   "-map_metadata", "-1", "-c:a", "libmp3lame", "-q:a", "3", tujuan / f"{k + 1}.mp3")
        ragu = sum(st == "PERIKSA" for *_, st in baris)
        print(f"{no} {s['nama']}: {len(baris)} ayat" + (f", {ragu} perlu diperiksa" if ragu else ""))
    sys.exit(1 if gagal else 0)


if __name__ == "__main__":
    main()
