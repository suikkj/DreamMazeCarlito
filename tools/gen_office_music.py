#!/usr/bin/env python3.12
"""Faixa ambiente própria do Escritório: zumbido de lâmpada, relógio e prédio.

Não é uma música melódica; é o som de uma sala vazia com alguém gravando.
"""
from __future__ import annotations

import numpy as np

from gen_audio import SR, _fft_filter, rng, save, t


def add_at(buf: np.ndarray, sig: np.ndarray, at: float, gain: float = 1.0) -> None:
    i = int(SR * at)
    n = min(len(sig), len(buf) - i)
    if n > 0:
        buf[i:i + n] += sig[:n] * gain


def clock_tick() -> np.ndarray:
    n = int(SR * 0.11)
    tt = np.arange(n) / SR
    click = _fft_filter(rng.normal(size=n), 1200, 6200) * np.exp(-tt / 0.012)
    click += np.sin(2 * np.pi * 2100 * tt) * np.exp(-tt / 0.018) * 0.35
    return click


def office() -> None:
    dur = 68.0
    tt = t(dur)
    x = np.zeros(len(tt))
    # zumbido elétrico de luminária antiga
    for f, a in [(60.0, 0.020), (120.0, 0.012), (180.0, 0.005)]:
        x += np.sin(2 * np.pi * f * tt + rng.uniform(0, 6.28)) * a
    x *= 0.82 + 0.18 * np.sin(2 * np.pi * 0.05 * tt)
    # prédio respirando, sem nota definida
    x += _fft_filter(rng.normal(size=len(tt)), 55, 340) * 0.030
    x += _fft_filter(rng.normal(size=len(tt)), 500, 2200) * 0.006
    # relógio de parede, fora do compasso
    at = 1.3
    while at < dur - 1.0:
        add_at(x, clock_tick(), float(at), rng.uniform(0.035, 0.075))
        at += rng.uniform(1.95, 2.08)
    # tubulação e madeira distantes
    for at2 in (7.0, 22.0, 39.0, 55.0):
        n = int(SR * 1.4)
        p = np.arange(n) / SR
        creak = _fft_filter(rng.normal(size=n), 320, 1700) * np.exp(-p / 0.32)
        creak *= 0.3 + 0.7 * np.sin(2 * np.pi * 1.7 * p) ** 2
        add_at(x, creak, at2, 0.045)
    save("music_office", np.tanh(x * 1.15), loop=True)


if __name__ == "__main__":
    office()
