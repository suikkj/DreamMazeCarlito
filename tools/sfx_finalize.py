#!/usr/bin/env python
"""sfx_finalize.py — fecha um SFX sintetizado no SoundCraft (saída WAV do sc_sfx.py) para o jogo.

Por que existe: o `sc_sfx.py --ogg` converte o WAV estéreo do SoundCraft para mono com `-ac 1`,
e o ffmpeg soma os canais a 1/√2 cada: com L = R (o normal depois de pôr `"pan": -1.0` nas faixas)
o OGG sai ~3 dB mais alto que o WAV e pode estourar. Este script faz o downmix certo (média dos
canais), normaliza o PICO medido no OGG já decodificado (compensando o overshoot do Vorbis) e grava
WAV PCM24 mono 48 kHz + OGG Vorbis mono q5.

Uso: py -3.12 tools/sfx_finalize.py <wav_do_sc_sfx> <saida.ogg> [--wav_out <wav_mono.wav>] [--peak -3.0]

Receita completa de um som (ex.: tools/sfx_specs/door_locked.json):
  1. py -3.12 <agents>/tools/sc_sfx.py tools/sfx_specs/door_locked.json --out out
  2. py -3.12 tools/sfx_finalize.py out/door_locked_final.wav assets/audio/door_locked.ogg --peak -3.0
"""
import argparse
import math
import os
import subprocess
from pathlib import Path

import numpy as np
import soundfile as sf

FFMPEG = os.environ.get("FFMPEG", r"C:/yt-dlp/ffmpeg.exe")


def decode_peak(path):
    tmp = Path(os.environ.get("TMPDIR", ".")) / "_sfx_finalize_dec.wav"
    subprocess.run([FFMPEG, "-y", "-loglevel", "error", "-i", str(path), str(tmp)], check=True)
    x, sr = sf.read(str(tmp), always_2d=True)
    return float(np.max(np.abs(x))), len(x) / sr, sr


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("wav_in")
    ap.add_argument("ogg_out")
    ap.add_argument("--wav_out", default="")
    ap.add_argument("--peak", type=float, default=-3.0)
    a = ap.parse_args()
    x, sr = sf.read(a.wav_in, always_2d=True)
    mono = x.mean(axis=1).astype("float64")
    target = 10 ** (a.peak / 20.0)
    tmp_wav = Path(os.environ.get("TMPDIR", ".")) / "_sfx_finalize_mono.wav"
    wav_out = Path(a.wav_out) if a.wav_out else None
    gain = target / (float(np.max(np.abs(mono))) or 1.0)
    pk = 0.0
    for it in range(5):
        sf.write(str(tmp_wav), (mono * gain).astype("float32"), sr, subtype="PCM_24")
        subprocess.run([FFMPEG, "-y", "-loglevel", "error", "-i", str(tmp_wav), "-ac", "1",
                        "-c:a", "libvorbis", "-q:a", "5", str(a.ogg_out)], check=True)
        pk, dur, osr = decode_peak(a.ogg_out)
        if abs(20 * math.log10(pk + 1e-12) - a.peak) <= 0.1:
            break
        gain *= target / pk
    if wav_out:
        sf.write(str(wav_out), (mono * gain).astype("float32"), sr, subtype="PCM_24")
    print("ogg=%s  ganho=%.2f dB  pico_ogg=%.2f dBFS  dur=%.3f s  sr=%d  iters=%d" % (
        a.ogg_out, 20 * math.log10(gain), 20 * math.log10(pk + 1e-12), dur, osr, it + 1))


if __name__ == "__main__":
    main()
