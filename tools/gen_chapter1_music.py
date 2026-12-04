#!/usr/bin/env python3.12
"""Tema e camadas do Capítulo 1 de DreamMaze.

Motivo: uma queda de terça menor que nunca resolve, sobre cordas graves e fita.
As faixas são loops longos para o jogo não repetir o ataque a cada 30 s.
"""
from __future__ import annotations

import numpy as np

from gen_audio import SR, _fft_filter, rng, save, t


def add_at(buf: np.ndarray, sig: np.ndarray, at: float, gain: float = 1.0) -> None:
    i = int(SR * at)
    n = min(len(sig), len(buf) - i)
    if n > 0:
        buf[i:i + n] += sig[:n] * gain


def env(n: int, attack: float, decay: float) -> np.ndarray:
    tt = np.arange(n) / SR
    return np.clip(tt / max(attack, 1e-4), 0, 1) * np.exp(-tt / max(decay, 1e-4))


def pad(dur: float, freqs: list[tuple[float, float]], wobble: float = 0.03) -> np.ndarray:
    tt = t(dur)
    x = np.zeros(len(tt))
    for f, a in freqs:
        x += np.sin(2 * np.pi * f * tt + rng.uniform(0, 6.28)) * a
        x += np.sin(2 * np.pi * f * 1.005 * tt + rng.uniform(0, 6.28)) * a * 0.45
        x += np.sin(2 * np.pi * f * 0.5 * tt) * a * 0.18
    x *= 0.78 + 0.22 * np.sin(2 * np.pi * wobble * tt)
    return x


def piano(f: float, dur: float, gain: float = 1.0) -> np.ndarray:
    tt = t(dur)
    x = np.sin(2 * np.pi * f * tt) * np.exp(-tt / 2.4)
    x += np.sin(2 * np.pi * f * 2.01 * tt) * 0.28 * np.exp(-tt / 1.4)
    x += np.sin(2 * np.pi * f * 3.02 * tt) * 0.10 * np.exp(-tt / 0.9)
    x += np.sin(2 * np.pi * f * 4.01 * tt) * 0.04 * np.exp(-tt / 0.5)
    return x * gain


def low_hit(f: float = 46.0, dur: float = 2.5) -> np.ndarray:
    tt = t(dur)
    x = np.sin(2 * np.pi * (f * (0.72 + 0.28 * np.exp(-tt / 0.12))) * tt) * np.exp(-tt / 0.75)
    x += _fft_filter(rng.normal(size=len(tt)), 45, 240) * np.exp(-tt / 0.28) * 0.18
    return x


def string_cluster(dur: float, freqs: list[float], gain: float = 1.0) -> np.ndarray:
    tt = t(dur)
    x = np.zeros(len(tt))
    for f in freqs:
        x += np.sin(2 * np.pi * f * tt + 0.35 * np.sin(2 * np.pi * 0.18 * tt))
        x += np.sin(2 * np.pi * f * 1.007 * tt) * 0.45
    x *= np.sin(np.pi * np.clip(tt / dur, 0, 1)) ** 1.5
    return x * gain


def theme_motif(buf: np.ndarray, at: float, transpose: float = 1.0, gain: float = 0.18) -> None:
    # D–F–E–C: o intervalo de terça menor é a assinatura do capítulo
    for k, f in enumerate([293.66, 349.23, 329.63, 261.63, 293.66]):
        add_at(buf, piano(f * transpose, 7.0, 0.2), at + k * 2.15, gain * (0.9 if k < 4 else 0.55))


def menu() -> None:
    dur = 64.0
    tt = t(dur)
    x = pad(dur, [(36.71, 0.24), (55.0, 0.12), (73.42, 0.07), (110.0, 0.025)], 0.022)
    x += _fft_filter(rng.normal(size=len(tt)), 110, 760) * 0.026
    for at in (2.0, 18.0, 34.0, 49.0):
        theme_motif(x, at, 1.0, 0.20)
    for at in (9.0, 27.0, 43.0, 57.0):
        add_at(x, low_hit(40.0, 3.6), at, 0.18)
    x += _fft_filter(rng.normal(size=len(tt)), 2500, 6500) * 0.006
    save("music_menu", np.tanh(x * 1.1), loop=True)


def explore() -> None:
    dur = 76.0
    tt = t(dur)
    x = pad(dur, [(36.71, 0.22), (43.65, 0.09), (55.0, 0.06), (73.42, 0.04)], 0.016)
    x += _fft_filter(rng.normal(size=len(tt)), 80, 500) * (0.05 + 0.03 * np.sin(2 * np.pi * 0.013 * tt))
    # respiração do prédio
    for at in (9.0, 28.0, 51.0, 67.0):
        add_at(x, string_cluster(8.0, [146.83, 174.61, 220.0], 0.035), at)
    # passos distantes, canos, madeira
    for at in (5.0, 15.0, 33.0, 44.0, 61.0, 71.0):
        n = int(SR * 1.8)
        p = np.arange(n) / SR
        creak = _fft_filter(rng.normal(size=n), 300, 1800) * np.exp(-p / 0.5) * (0.4 + 0.5 * np.sin(2 * np.pi * 2.1 * p))
        add_at(x, creak, at, 0.07)
    for at in np.arange(5.0, dur - 3.0, 4.2):
        add_at(x, low_hit(42.0, 0.9), float(at), 0.11)
    save("music_explore", np.tanh(x * 1.05), loop=True)


def safe() -> None:
    dur = 54.0
    tt = t(dur)
    x = pad(dur, [(55.0, 0.13), (82.41, 0.08), (110.0, 0.04)], 0.012)
    x += _fft_filter(rng.normal(size=len(tt)), 90, 650) * 0.022
    for at in (3.0, 15.0, 29.0, 42.0):
        theme_motif(x, at, 1.0, 0.09)
    x += np.sin(2 * np.pi * 120 * tt) * 0.006
    save("music_safe", np.tanh(x), loop=True)


def tension() -> None:
    dur = 48.0
    tt = t(dur)
    x = pad(dur, [(36.71, 0.20), (38.89, 0.18), (51.91, 0.10), (77.78, 0.06)], 0.08)
    for at in np.arange(1.0, dur - 2.0, 1.22):
        add_at(x, low_hit(50.0, 0.70), float(at), 0.26)
    for f in (146.83, 155.56, 220.0):
        x += np.sin(2 * np.pi * f * tt + 0.9 * np.sin(2 * np.pi * 0.08 * tt)) * 0.03
    x += _fft_filter(rng.normal(size=len(tt)), 180, 1600) * 0.04
    save("music_tension", np.tanh(x * 1.2), loop=True)


def chase() -> None:
    dur = 44.0
    tt = t(dur)
    beat = 60.0 / 142.0
    x = pad(dur, [(36.71, 0.20), (55.0, 0.12), (77.78, 0.07)], 0.12)
    n = int(SR * 0.5)
    tk = np.arange(n) / SR
    kick = np.sin(2 * np.pi * (62 * np.exp(-tk / 0.09) + 33) * tk) * np.exp(-tk / 0.16)
    for at in np.arange(0.0, dur - 0.3, beat):
        add_at(x, kick, float(at), 0.55)
    hn = int(SR * 0.1)
    for at in np.arange(0.0, dur - 0.2, beat * 0.5):
        hat = _fft_filter(rng.normal(size=hn), 4500, 11000) * np.exp(-np.arange(hn) / SR / 0.026)
        add_at(x, hat, float(at), 0.10)
    for k, at in enumerate(np.arange(0.0, dur - 1.0, beat * 0.5)):
        f = [233.08, 246.94, 277.18, 220.0][k % 4]
        n2 = int(SR * beat * 0.85)
        p = np.arange(n2) / SR
        sig = (np.sin(2 * np.pi * f * p) + 0.35 * np.sin(2 * np.pi * f * 2.01 * p)) * env(n2, 0.006, 0.20)
        add_at(x, sig, float(at), 0.075)
    x += _fft_filter(rng.normal(size=len(tt)), 110, 900) * 0.055
    save("music_chase", np.tanh(x * 1.15), loop=True)


if __name__ == "__main__":
    menu()
    explore()
    safe()
    tension()
    chase()
