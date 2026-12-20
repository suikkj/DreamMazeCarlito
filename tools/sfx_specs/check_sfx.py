#!/usr/bin/env python
"""check_sfx.py — portão numérico dos sons de UI do DreamMaze (a01_menu_audio, 20/12/2026).

Confere os OGGs versionados em assets/audio/ (os mesmos nomes que o jogo carrega) contra o aceite:
  · freq. dominante < 400 Hz
  · energia < 300 Hz ≥ 60 % (0,60)
  · centroide < 1200 Hz
  · pico ≤ −3,0 dBFS
  · sem estalo no início (primeiro 1 ms ≥ 6 dB abaixo do pico) e fim já em silêncio (< −45 dB do pico nos últimos 2 ms)
Uso:  py -3.12 tools/sfx_specs/check_sfx.py      (rc 0 = tudo ok; rc 1 = alguma falha)
"""
import math
import os
import subprocess
import sys
import tempfile
from pathlib import Path

import numpy as np
import soundfile as sf

FFMPEG = os.environ.get("FFMPEG", r"C:/yt-dlp/ffmpeg.exe")
ROOT = Path(__file__).resolve().parents[2]
AUDIO = ROOT / "assets" / "audio"
NAMES = ["ui_hover", "ui_click", "ui_clunk", "ui_error", "ui_tick",
         "os_window_open", "os_window_close", "os_notify", "os_hdd", "os_boot_chime"]


def load_ogg(path):
    with tempfile.TemporaryDirectory() as td:
        wav = Path(td) / "a.wav"
        subprocess.run([FFMPEG, "-y", "-loglevel", "error", "-i", str(path), str(wav)], check=True)
        x, sr = sf.read(str(wav), always_2d=True)
    return x.mean(axis=1), sr


def measure(path):
    x, sr = load_ogg(path)
    n = len(x)
    peak = float(np.max(np.abs(x))) or 1e-12
    peak_db = 20 * math.log10(peak)
    idx = np.where(np.abs(x) > peak * 0.01)[0]
    seg = x[idx[0]: idx[-1] + 1] if len(idx) else x
    nfft = max(8192, 1 << (len(seg) - 1).bit_length())
    sp = np.abs(np.fft.rfft(seg * np.hanning(len(seg)), n=nfft))
    fr = np.fft.rfftfreq(nfft, 1.0 / sr)
    sp[fr < 20] = 0.0
    dom = float(fr[int(np.argmax(sp))])
    cent = float((fr * sp).sum() / (sp.sum() + 1e-12))
    pw = sp ** 2
    low = float(pw[fr < 300].sum() / (pw.sum() + 1e-12))
    k1 = int(sr * 0.001)
    k2 = int(sr * 0.002)
    head_db = 20 * math.log10(float(np.max(np.abs(x[:k1]))) / peak + 1e-12)
    tail_db = 20 * math.log10(float(np.max(np.abs(x[-k2:]))) / peak + 1e-12)
    return {"dur": n / sr, "peak_db": peak_db, "dom": dom, "cent": cent, "low": low,
            "head_db": head_db, "tail_db": tail_db, "sr": sr, "ch": "mono"}


def main():
    fails = []
    print(f"{'arquivo':20s} {'dur':>5s} {'pico':>6s} {'domHz':>7s} {'centr':>6s} {'<300':>5s} {'inicio':>7s} {'fim':>7s}")
    for name in NAMES:
        p = AUDIO / f"{name}.ogg"
        if not p.exists():
            fails.append(f"{name}: arquivo ausente")
            continue
        m = measure(p)
        print(f"{name:20s} {m['dur']:5.2f} {m['peak_db']:6.1f} {m['dom']:7.1f} {m['cent']:6.0f} {m['low']:5.2f} {m['head_db']:7.1f} {m['tail_db']:7.1f}")
        if m["peak_db"] > -3.0:
            fails.append(f"{name}: pico {m['peak_db']:.1f} dBFS > −3,0")
        if m["dom"] >= 400.0:
            fails.append(f"{name}: dominante {m['dom']:.1f} Hz ≥ 400")
        if m["low"] < 0.60:
            fails.append(f"{name}: energia <300 Hz {m['low']:.2f} < 0,60")
        if m["cent"] >= 1200.0:
            fails.append(f"{name}: centroide {m['cent']:.0f} Hz ≥ 1200")
        if m["head_db"] > -6.0:
            fails.append(f"{name}: estalo no início ({m['head_db']:.1f} dB do pico no 1º ms)")
        if m["tail_db"] > -45.0:
            fails.append(f"{name}: fim não zerado ({m['tail_db']:.1f} dB do pico nos últimos 2 ms)")
        if m["sr"] != 48000:
            fails.append(f"{name}: taxa {m['sr']} ≠ 48000")
    if fails:
        print("\nFALHAS:")
        for f in fails:
            print("  -", f)
        return 1
    print("\nOK: %d sons de UI dentro do alvo (dominante < 400 Hz, <300 Hz ≥ 60 %%, centroide < 1200 Hz, pico ≤ −3 dBFS, sem estalo)." % len(NAMES))
    return 0


if __name__ == "__main__":
    sys.exit(main())
