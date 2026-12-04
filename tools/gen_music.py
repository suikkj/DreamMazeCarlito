#!/usr/bin/env python3.12
"""Trilha de terror do DreamMaze: Carlito.

Drone dissonante, respiração de fita e batidas lentas. Tudo sintetizado.
"""
from __future__ import annotations

import numpy as np

from gen_audio import SR, _fft_filter, rng, save, t

BAR = 2.4


def env(n: int, attack: float, decay: float) -> np.ndarray:
    tt = np.arange(n) / SR
    a = np.clip(tt / max(attack, 1e-4), 0, 1)
    return a * np.exp(-tt / max(decay, 1e-4))


def add(buf: np.ndarray, sig: np.ndarray, at: float, gain: float = 1.0) -> None:
    i = int(SR * at)
    if i >= len(buf):
        return
    n = min(len(sig), len(buf) - i)
    buf[i:i + n] += sig[:n] * gain


def drone(dur: float, freqs: list[tuple[float, float]], wobble: float = 0.04) -> np.ndarray:
    tt = t(dur)
    x = np.zeros(len(tt))
    for f, a in freqs:
        x += np.sin(2 * np.pi * f * tt + rng.uniform(0, 6.28)) * a
        x += np.sin(2 * np.pi * (f * 1.006) * tt + rng.uniform(0, 6.28)) * a * 0.55
    x *= 0.80 + 0.20 * np.sin(2 * np.pi * wobble * tt)
    return x


def bell(f: float, dur: float = 5.0, gain: float = 1.0) -> np.ndarray:
    tt = t(dur)
    x = np.sin(2 * np.pi * f * tt) * np.exp(-tt / 2.2)
    x += np.sin(2 * np.pi * f * 2.01 * tt) * 0.22 * np.exp(-tt / 1.4)
    x += np.sin(2 * np.pi * f * 3.02 * tt) * 0.08 * np.exp(-tt / 0.8)
    return x * gain


def creak(dur: float = 1.8) -> np.ndarray:
    tt = t(dur)
    x = _fft_filter(rng.normal(size=len(tt)), 500, 2400)
    x *= (0.4 + 0.6 * np.abs(np.sin(2 * np.pi * 3.3 * tt))) * np.exp(-tt / 0.9)
    return x


def thump(f: float = 48.0, dur: float = 1.4) -> np.ndarray:
    tt = t(dur)
    x = np.sin(2 * np.pi * (f * (0.7 + 0.3 * np.exp(-tt / 0.08))) * tt)
    return x * np.exp(-tt / 0.35)


def menu_track() -> None:
    dur = 52.0
    tt = t(dur)
    x = drone(dur, [(36.71, 0.26), (55.0, 0.16), (73.42, 0.10)], 0.025)
    x += _fft_filter(rng.normal(size=len(tt)), 120, 850) * 0.035
    # motivo de sino em Ré menor com segunda menor
    for k, f in enumerate([146.83, 155.56, 110.0, 146.83, 138.59, 110.0]):
        add(x, bell(f, 7.0, 0.22), 2.5 + k * 7.3)
    # sub-golpe distante
    for at in (13.0, 31.0, 45.0):
        add(x, thump(42.0, 2.2), at, 0.25)
    x += _fft_filter(rng.normal(size=len(tt)), 1800, 7000) * 0.01
    save("music_menu", x, loop=True)


def explore_track() -> None:
    dur = 66.0
    tt = t(dur)
    x = drone(dur, [(36.71, 0.28), (43.65, 0.12), (73.42, 0.075)], 0.018)
    wind = _fft_filter(rng.normal(size=len(tt)), 90, 550)
    wind *= 0.55 + 0.45 * np.sin(2 * np.pi * 0.017 * tt)
    x += wind * 0.12
    # acordes suspensos e desafinados
    for at, fs in [(8.0, [146.83, 174.61, 220.0]), (27.0, [138.59, 164.81, 207.65]), (48.0, [130.81, 155.56, 196.0])]:
        n = int(SR * 9.0)
        tt2 = np.arange(n) / SR
        chord = np.zeros(n)
        for f in fs:
            chord += np.sin(2 * np.pi * f * tt2 + rng.uniform(0, 6.28))
        chord *= np.sin(np.pi * tt2 / 9.0) ** 2 * 0.055
        add(x, chord, at)
    # passos distantes e madeira
    for at in (11.0, 23.5, 34.0, 52.0, 60.0):
        add(x, creak(2.6), at, 0.14)
    # batimento cardíaco lento
    for at in np.arange(4.0, dur - 2.0, 3.9):
        add(x, thump(44.0, 0.55), float(at), 0.16)
    save("music_explore", x, loop=True)


def safe_track() -> None:
    dur = 48.0
    tt = t(dur)
    x = drone(dur, [(55.0, 0.12), (82.41, 0.08), (110.0, 0.04)], 0.012)
    x += _fft_filter(rng.normal(size=len(tt)), 100, 600) * 0.025
    # piano de sala: notas isoladas, sem resolver
    for k, f in enumerate([220.0, 246.94, 196.0, 220.0, 164.81]):
        n = int(SR * 6.0)
        tt2 = np.arange(n) / SR
        note = (np.sin(2 * np.pi * f * tt2) + 0.2 * np.sin(2 * np.pi * f * 2.0 * tt2)) * np.exp(-tt2 / 2.0)
        add(x, note, 3.0 + k * 8.0, 0.16)
    # fita e lâmpada
    x += np.sin(2 * np.pi * 120.0 * tt) * 0.008
    save("music_safe", x, loop=True)


def tension_track() -> None:
    dur = 48.0
    tt = t(dur)
    x = drone(dur, [(36.71, 0.22), (38.89, 0.20), (51.91, 0.10), (73.42, 0.08)], 0.07)
    # pulso cardíaco acelerado
    for at in np.arange(1.0, dur - 2.0, 1.15):
        add(x, thump(52.0, 0.75), float(at), 0.32)
    # corda dissonante
    for f in (146.83, 155.56, 220.0):
        x += np.sin(2 * np.pi * f * tt + 0.7 * np.sin(2 * np.pi * 0.11 * tt)) * 0.035
    x += _fft_filter(rng.normal(size=len(tt)), 150, 1800) * 0.05
    save("music_tension", x, loop=True)


def chase_track() -> None:
    dur = 44.0
    tt = t(dur)
    bpm = 138.0
    beat = 60.0 / bpm
    x = drone(dur, [(36.71, 0.20), (55.0, 0.12), (77.78, 0.075)], 0.12)
    # bumbo e metal
    n_kick = int(SR * 0.50)
    tk = np.arange(n_kick) / SR
    kick = np.sin(2 * np.pi * (58.0 * np.exp(-tk / 0.10) + 32.0) * tk) * np.exp(-tk / 0.18)
    for at in np.arange(0.0, dur - 0.2, beat):
        add(x, kick, float(at), 0.55)
    hat_n = int(SR * 0.10)
    for at in np.arange(0.0, dur - 0.2, beat * 0.5):
        add(x, _fft_filter(rng.normal(size=hat_n), 5000, 11000) * np.exp(-np.arange(hat_n) / SR / 0.03), float(at), 0.12)
    # cordas dissonantes em semicolcheias
    for k, at in enumerate(np.arange(0.0, dur - 1.0, beat / 2.0)):
        f = [233.08, 246.94, 277.18, 220.0][k % 4]
        n = int(SR * beat * 0.9)
        tt2 = np.arange(n) / SR
        sig = (np.sin(2 * np.pi * f * tt2) + 0.35 * np.sin(2 * np.pi * f * 2.01 * tt2)) * env(n, 0.008, 0.22)
        add(x, sig, float(at), 0.075)
    # respiração/ruído de perseguição
    x += _fft_filter(rng.normal(size=len(tt)), 120, 900) * 0.06
    save("music_chase", x, loop=True)


if __name__ == "__main__":
    menu_track()
    explore_track()
    safe_track()
    tension_track()
    chase_track()
