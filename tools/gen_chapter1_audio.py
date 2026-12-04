#!/usr/bin/env python3.12
"""Foley e ambiência do Capítulo 1 — camada de campo, não de biblioteca.

Passos concretos e de madeira, respiração, corredor, câmera, papel e madeira.
Tudo procedural; sem samples de terceiros.
"""
from __future__ import annotations

import numpy as np

from gen_audio import SR, _fft_filter, rng, save, t


def env(n: int, attack: float, decay: float) -> np.ndarray:
    tt = np.arange(n) / SR
    return np.clip(tt / max(attack, 1e-4), 0, 1) * np.exp(-tt / max(decay, 1e-4))


def click(dur: float = 0.06, lo: float = 900, hi: float = 6000) -> np.ndarray:
    tt = t(dur)
    return _fft_filter(rng.normal(size=len(tt)), lo, hi) * env(len(tt), 0.001, 0.012)


def thump(f: float = 72.0, dur: float = 0.32) -> np.ndarray:
    tt = t(dur)
    freq = f * (0.70 + 0.30 * np.exp(-tt / 0.045))
    x = np.sin(2 * np.pi * freq * tt) * np.exp(-tt / 0.11)
    x += np.sin(2 * np.pi * f * 2.02 * tt) * 0.25 * np.exp(-tt / 0.05)
    return x


def add_at(buf: np.ndarray, sig: np.ndarray, at: float, gain: float = 1.0) -> None:
    i = int(SR * at)
    n = min(len(sig), len(buf) - i)
    if n <= 0:
        return
    buf[i:i + n] += sig[:n] * gain


def step_concrete(i: int) -> None:
    dur = 0.34
    tt = t(dur)
    x = np.zeros(len(tt))
    # contato do calcanhar: ruído curto e corpo ressonante
    x += _fft_filter(rng.normal(size=len(tt)), 180, 1900) * env(len(tt), 0.001, 0.035) * 0.7
    add_at(x, thump(70 + i * 2.0, 0.24), 0.0, 0.55)
    # brita/grão no concreto
    grit = _fft_filter(rng.normal(size=len(tt)), 2400, 8500) * env(len(tt), 0.001, 0.020)
    x += grit * (0.18 + 0.03 * i)
    # reflexo curto de corredor
    n = int(SR * 0.055)
    refl = _fft_filter(rng.normal(size=n), 500, 3000) * env(n, 0.001, 0.05)
    add_at(x, refl, 0.045, 0.15)
    save(f"step_concrete_{i}", x * 0.45)


def step_wood(i: int) -> None:
    dur = 0.40
    tt = t(dur)
    x = np.zeros(len(tt))
    # madeira cede antes de estalar
    creak = _fft_filter(rng.normal(size=len(tt)), 220, 1100)
    creak *= np.clip(tt / 0.02, 0, 1) * np.exp(-tt / 0.12) * (0.35 + 0.08 * i)
    x += creak
    add_at(x, thump(95 + i * 3.0, 0.30), 0.0, 0.65)
    x += _fft_filter(rng.normal(size=len(tt)), 1600, 5000) * env(len(tt), 0.001, 0.025) * 0.12
    # pequena madeira "falando"
    x += np.sin(2 * np.pi * (210 + i * 12) * tt) * np.exp(-tt / 0.16) * 0.08
    save(f"step_wood_{i}", x * 0.42)


def breath() -> None:
    dur = 10.0
    tt = t(dur)
    cycle = 0.5 + 0.5 * np.sin(2 * np.pi * 0.18 * tt - 0.5)
    inhale = _fft_filter(rng.normal(size=len(tt)), 520, 2600) * cycle ** 2
    exhale = _fft_filter(rng.normal(size=len(tt)), 180, 1200) * (1.0 - cycle) ** 2
    x = inhale * 0.42 + exhale * 0.55
    x *= 0.7 + 0.3 * np.sin(2 * np.pi * 0.035 * tt)
    save("breath", x, loop=True)


def ambience() -> None:
    dur = 50.0
    tt = t(dur)
    hum = np.sin(2 * np.pi * 60 * tt) * 0.11 + np.sin(2 * np.pi * 120 * tt) * 0.055
    air = _fft_filter(rng.normal(size=len(tt)), 70, 900) * 0.11
    drone = np.sin(2 * np.pi * 36.71 * tt) * 0.13 + np.sin(2 * np.pi * 55.0 * tt) * 0.06
    x = hum + air + drone
    x *= 0.72 + 0.28 * np.sin(2 * np.pi * 0.017 * tt)
    # metal distante e gotas
    for at in (6.7, 17.2, 29.8, 41.1):
        n = int(SR * 2.0)
        p = np.arange(n) / SR
        clank = np.sin(2 * np.pi * 310 * p) * np.exp(-p / 0.25)
        clank += _fft_filter(rng.normal(size=n), 800, 2400) * np.exp(-p / 0.12) * 0.3
        i = int(SR * at)
        x[i:i + n] += clank * 0.10
    save("ambience", x, loop=True)


def intro_whisper() -> None:
    dur = 7.0
    tt = t(dur)
    # sussurro sem palavras: bandas de voz, amplitude silábica
    carrier = _fft_filter(rng.normal(size=len(tt)), 380, 2300)
    syl = 0.25 + 0.75 * np.abs(np.sin(2 * np.pi * 2.2 * tt + 0.7))
    x = carrier * syl * np.exp(-tt / 4.0) * 0.4
    x += np.sin(2 * np.pi * 92 * tt) * 0.05
    save("intro_whisper", x)


def camera_on() -> None:
    dur = 2.4
    tt = t(dur)
    x = np.zeros(len(tt))
    c = click(0.08, 700, 5000)
    x[:len(c)] += c * 0.8
    # motor de fita / auto-foco
    motor = np.sin(2 * np.pi * (95 + 8 * np.sin(2 * np.pi * 9 * tt)) * tt) * 0.12
    motor *= np.clip((tt - 0.12) / 0.2, 0, 1) * np.exp(-(tt - 0.12).clip(min=0) / 1.1)
    x += motor
    x += _fft_filter(rng.normal(size=len(tt)), 1400, 8000) * 0.045
    save("camera_on", x)


def map_paper() -> None:
    dur = 1.1
    tt = t(dur)
    x = _fft_filter(rng.normal(size=len(tt)), 900, 6000) * env(len(tt), 0.01, 0.18)
    x *= 0.65 + 0.35 * np.abs(np.sin(2 * np.pi * 7 * tt))
    save("map_paper", x)


def door_creak() -> None:
    dur = 2.8
    tt = t(dur)
    x = _fft_filter(rng.normal(size=len(tt)), 180, 1200)
    x *= (0.35 + 0.65 * np.abs(np.sin(2 * np.pi * 1.6 * tt))) * np.exp(-tt / 1.4)
    x += np.sin(2 * np.pi * (90 + 20 * np.sin(2 * np.pi * 0.7 * tt)) * tt) * 0.12 * np.exp(-tt / 1.1)
    save("door_creak", x)


def door_locked() -> None:
    dur = 1.1
    tt = t(dur)
    x = np.zeros(len(tt))
    c = click(0.08, 500, 3000)
    x[:len(c)] += c * 0.8
    for at in (0.0, 0.09, 0.2):
        n = int(SR * 0.22)
        p = np.arange(n) / SR
        rattle = _fft_filter(rng.normal(size=n), 600, 3200) * np.exp(-p / 0.07)
        i = int(SR * at)
        x[i:i + n] += rattle[:len(x) - i] * 0.5
    save("door_locked", x)


def safe_open() -> None:
    dur = 2.0
    tt = t(dur)
    x = np.zeros(len(tt))
    c = click(0.12, 300, 2500)
    x[:len(c)] += c * 0.8
    add_at(x, thump(58, 0.65), 0.0, 0.65)
    x += _fft_filter(rng.normal(size=len(tt)), 200, 900) * env(len(tt), 0.05, 0.5) * 0.2
    save("safe_open", x)


def stingers() -> None:
    # golpe grave para as falas da Voz
    dur = 2.8
    tt = t(dur)
    x = np.sin(2 * np.pi * 41.2 * tt) * np.exp(-tt / 0.95)
    x += np.sin(2 * np.pi * 43.65 * tt) * 0.55 * np.exp(-tt / 0.85)
    x += _fft_filter(rng.normal(size=len(tt)), 60, 500) * np.exp(-tt / 0.4) * 0.12
    save("stinger_voice", x)

    dur = 2.2
    tt = t(dur)
    x = np.sin(2 * np.pi * 55 * tt) * np.exp(-tt / 0.7)
    x += _fft_filter(rng.normal(size=len(tt)), 120, 2200) * np.exp(-tt / 0.15) * 0.22
    save("stinger_low", x)


def creature_and_ui() -> None:
    # batimento cardíaco: lub-dub seco, com cauda no peito
    dur = 2.4
    tt = t(dur)
    x = np.zeros(len(tt))
    for at, a in ((0.0, 1.0), (0.24, 0.62)):
        n = int(SR * 0.55)
        p = np.arange(n) / SR
        beat = np.sin(2 * np.pi * 48 * p) * np.exp(-p / 0.12) * a
        beat += _fft_filter(rng.normal(size=n), 40, 220) * np.exp(-p / 0.08) * 0.15 * a
        add_at(x, beat, at, 0.7)
    save("heartbeat", x, loop=True)

    # respiração da criatura: textura úmida, sem voz inteligível
    dur = 8.0
    tt = t(dur)
    x = _fft_filter(rng.normal(size=len(tt)), 90, 1300) * (0.45 + 0.55 * np.abs(np.sin(2 * np.pi * 0.35 * tt)))
    x += np.sin(2 * np.pi * 57 * tt) * 0.04
    save("creature_breath", x * 0.32, loop=True)

    # caçada: pulso mecânico e cordas sem resolução
    dur = 32.0
    tt = t(dur)
    bpm = 136.0
    beat = 60.0 / bpm
    x = np.zeros(len(tt))
    for at in np.arange(0.0, dur - 0.2, beat):
        n = int(SR * 0.35)
        p = np.arange(n) / SR
        k = np.sin(2 * np.pi * (58 * np.exp(-p / 0.08) + 31) * p) * np.exp(-p / 0.15)
        add_at(x, k, float(at), 0.55)
    for at in np.arange(0.0, dur - 0.2, beat * 0.5):
        n = int(SR * 0.08)
        h = _fft_filter(rng.normal(size=n), 4500, 10000) * np.exp(-np.arange(n) / SR / 0.022)
        add_at(x, h, float(at), 0.10)
    for f in (233.08, 246.94, 277.18):
        x += np.sin(2 * np.pi * f * tt + 0.5 * np.sin(2 * np.pi * 0.17 * tt)) * 0.02
    x += _fft_filter(rng.normal(size=len(tt)), 150, 1600) * 0.04
    save("chase", np.tanh(x * 1.25), loop=True)

    # terminal e objetos
    dur = 0.7
    tt = t(dur)
    x = click(0.08, 700, 4500)
    x = np.pad(x, (0, max(0, len(tt) - len(x))))[:len(tt)]
    x += np.sin(2 * np.pi * 180 * tt) * 0.04 * np.exp(-tt / 0.18)
    save("switch", x)
    paper = _fft_filter(rng.normal(size=int(SR * 0.9)), 900, 5500) * env(int(SR * 0.9), 0.01, 0.16)
    save("paper", paper)
    save("pickup", np.pad(click(0.1, 500, 3500), (0, int(SR * 0.5))))

    # stingers: impacto grave e sussurro
    dur = 2.0
    tt = t(dur)
    x = np.sin(2 * np.pi * 44 * tt) * np.exp(-tt / 0.7)
    x += _fft_filter(rng.normal(size=len(tt)), 80, 1600) * np.exp(-tt / 0.12) * 0.3
    save("stinger", np.tanh(x * 1.2))

    # UI de fita: tick seco
    dur = 0.08
    tt = t(dur)
    save("ui_hover", _fft_filter(rng.normal(size=len(tt)), 1200, 5200) * env(len(tt), 0.001, 0.015) * 0.25)
    dur = 0.16
    tt = t(dur)
    x = click(0.06, 600, 3000)
    x = np.pad(x, (0, max(0, len(tt) - len(x))))[:len(tt)]
    save("ui_click", x * 0.6)

    # chiado de fita do viewfinder, loop curto e estável
    dur = 9.0
    tt = t(dur)
    x = _fft_filter(rng.normal(size=len(tt)), 1800, 9000) * 0.055
    x += np.sin(2 * np.pi * 60 * tt) * 0.008
    x *= 0.82 + 0.18 * np.sin(2 * np.pi * 0.21 * tt)
    save("vhs_hiss", x, loop=True)


if __name__ == "__main__":
    for i in range(1, 9):
        step_concrete(i)
    for i in range(1, 7):
        step_wood(i)
    breath()
    ambience()
    intro_whisper()
    camera_on()
    map_paper()
    door_creak()
    door_locked()
    safe_open()
    stingers()
    creature_and_ui()
