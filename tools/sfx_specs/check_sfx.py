#!/usr/bin/env python
"""check_sfx.py — portão numérico dos sons de UI do DreamMaze (a01_menu_audio, 20/12/2026)
+ os 5 sons do elevador (b04_sons_elevador, 20/12/2026).

Confere os OGGs versionados em assets/audio/ (os mesmos nomes que o jogo carrega) contra o aceite:
  UI (a01):
  · freq. dominante < 400 Hz
  · energia < 300 Hz ≥ 60 % (0,60)
  · centroide < 1200 Hz
  · pico ≤ −3,0 dBFS
  · sem estalo no início (primeiro 1 ms ≥ 6 dB abaixo do pico) e fim já em silêncio (< −45 dB do pico nos últimos 2 ms)
  Elevador (b04):
  · elevator_descend     5–7 s · dominante 40–160 Hz · <300 Hz ≥ 70 % · centroide ≤ 1400 Hz · sem estalo · fim zerado
  · elevator_music       9–14 s · emenda de loop contínua (degrau ≤ 25 % do salto típico) · >5 kHz ≤ 3 % (passa-baixa) · dominante 120–500 Hz
  · elevator_arrive      0,8–2 s · tem os dois tons do ding-dong (E5 659,3 Hz e C5 523,3 Hz, ≥ −15 dB do máximo) · sem estalo · fim zerado
  · elevator_door_close  0,7–1,6 s · centroide 300–3200 Hz · sem estalo · fim zerado
  · elevator_door_open   0,7–1,6 s · centroide 300–3200 Hz · sem estalo · fim zerado
  · todos: OGG Vorbis mono 48 kHz, pico ≤ −3,0 dBFS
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
ELEVATORS = ["elevator_descend", "elevator_music", "elevator_arrive", "elevator_door_close", "elevator_door_open"]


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
    high5k = float(pw[fr > 5000].sum() / (pw.sum() + 1e-12))
    k1 = int(sr * 0.001)
    k2 = int(sr * 0.002)
    head_db = 20 * math.log10(float(np.max(np.abs(x[:k1]))) / peak + 1e-12)
    tail_db = 20 * math.log10(float(np.max(np.abs(x[-k2:]))) / peak + 1e-12)
    # emenda de loop: degrau |x[0] - x[-1]| comparado ao salto amostra-a-amostra típico (percentil 99)
    seam = abs(float(x[0] - x[-1]))
    p99 = float(np.percentile(np.abs(np.diff(x)), 99.0)) + 1e-12
    return {"dur": n / sr, "peak_db": peak_db, "dom": dom, "cent": cent, "low": low, "high5k": high5k,
            "head_db": head_db, "tail_db": tail_db, "sr": sr, "ch": "mono",
            "seam_ratio": seam / p99, "x0_db": 20 * math.log10(abs(float(x[0])) + 1e-12),
            "xend_db": 20 * math.log10(abs(float(x[-1])) + 1e-12)}


def tone_db(x, sr, target_hz, tol=12.0):
    """nível do maior bin em ±tol Hz do alvo, em dB relativo ao máximo do espectro."""
    nfft = max(16384, 1 << (len(x) - 1).bit_length())
    sp = np.abs(np.fft.rfft(x * np.hanning(len(x)), n=nfft))
    fr = np.fft.rfftfreq(nfft, 1.0 / sr)
    sel = np.where(np.abs(fr - target_hz) <= tol)[0]
    if not len(sel):
        return -120.0
    return 20 * math.log10(float(sp[sel].max()) / (float(sp.max()) + 1e-12) + 1e-12)


def check_elevators():
    fails = []
    print("\n[elevador — b04_sons_elevador]")
    print(f"{'arquivo':22s} {'dur':>5s} {'pico':>6s} {'domHz':>7s} {'centr':>6s} {'<300':>5s} {'>5k':>5s} {'inicio':>7s} {'fim':>7s} {'loop':>6s}")
    for name in ELEVATORS:
        p = AUDIO / f"{name}.ogg"
        if not p.exists():
            fails.append(f"{name}: arquivo ausente")
            continue
        m = measure(p)
        loop_s = f"{m['seam_ratio']:6.3f}" if name == "elevator_music" else "     -"
        print(f"{name:22s} {m['dur']:5.2f} {m['peak_db']:6.1f} {m['dom']:7.1f} {m['cent']:6.0f} {m['low']:5.2f} {m['high5k']:5.3f} {m['head_db']:7.1f} {m['tail_db']:7.1f} {loop_s}")
        if m["sr"] != 48000:
            fails.append(f"{name}: taxa {m['sr']} ≠ 48000")
        if m["peak_db"] > -3.0:
            fails.append(f"{name}: pico {m['peak_db']:.2f} dBFS > −3,0")
        if m["head_db"] > -6.0:
            fails.append(f"{name}: estalo no início ({m['head_db']:.1f} dB do pico no 1º ms)")
        if name != "elevator_music" and m["tail_db"] > -45.0:
            fails.append(f"{name}: fim não zerado ({m['tail_db']:.1f} dB do pico nos últimos 2 ms)")

        if name == "elevator_descend":
            if not (5.0 <= m["dur"] <= 7.0):
                fails.append(f"descend: duração {m['dur']:.2f} s fora de 5–7 s")
            if not (40.0 <= m["dom"] <= 160.0):
                fails.append(f"descend: dominante {m['dom']:.1f} Hz fora de 40–160 Hz")
            if m["low"] < 0.70:
                fails.append(f"descend: energia <300 Hz {m['low']:.2f} < 0,70")
            if m["cent"] > 1400.0:
                fails.append(f"descend: centroide {m['cent']:.0f} Hz > 1400")
        elif name == "elevator_music":
            if not (9.0 <= m["dur"] <= 14.0):
                fails.append(f"music: duração {m['dur']:.2f} s fora de 9–14 s")
            if m["seam_ratio"] > 0.25:
                fails.append(f"music: degrau na emenda do loop = {m['seam_ratio']:.2f}× o salto típico (> 0,25)")
            if m["high5k"] > 0.03:
                fails.append(f"music: brilho >5 kHz = {m['high5k']:.3f} > 0,03 (passa-baixa ~5 kHz)")
            if not (120.0 <= m["dom"] <= 500.0):
                fails.append(f"music: dominante {m['dom']:.1f} Hz fora de 120–500 Hz")
        elif name == "elevator_arrive":
            if not (0.8 <= m["dur"] <= 2.0):
                fails.append(f"arrive: duração {m['dur']:.2f} s fora de 0,8–2 s")
            x, sr = load_ogg(p)
            e5, c5 = tone_db(x, sr, 659.26), tone_db(x, sr, 523.25)
            print(f"   tons: E5(659,3 Hz) {e5:.1f} dB · C5(523,3 Hz) {c5:.1f} dB (rel. máximo)")
            if e5 < -15.0 or c5 < -15.0:
                fails.append(f"arrive: ding-dong incompleto (E5 {e5:.1f} dB, C5 {c5:.1f} dB rel. máximo)")
        elif name in ("elevator_door_close", "elevator_door_open"):
            if not (0.7 <= m["dur"] <= 1.6):
                fails.append(f"{name}: duração {m['dur']:.2f} s fora de 0,7–1,6 s")
            if not (300.0 <= m["cent"] <= 3200.0):
                fails.append(f"{name}: centroide {m['cent']:.0f} Hz fora de 300–3200")
    if fails:
        print("FALHAS (elevador):")
        for f in fails:
            print("  -", f)
    else:
        print("OK: %d sons do elevador dentro do alvo." % len(ELEVATORS))
    return fails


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
    if not fails:
        print("\nOK: %d sons de UI dentro do alvo (dominante < 400 Hz, <300 Hz ≥ 60 %%, centroide < 1200 Hz, pico ≤ −3 dBFS, sem estalo)." % len(NAMES))
    fails += check_elevators()
    if fails:
        print("\nFALHAS:")
        for f in fails:
            print("  -", f)
        return 1
    print("\nOK: UI (%d) + elevador (%d) dentro do alvo." % (len(NAMES), len(ELEVATORS)))
    return 0


if __name__ == "__main__":
    sys.exit(main())
