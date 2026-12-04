#!/usr/bin/env python3.12
"""Trilha do Capítulo 1 — versão 2 (DreamMaze).

Direção: fita analógica gasta, cordas graves, piano de feltro e relógio.
O motivo do capítulo é D–F–E–C: uma terça menor que nunca resolve. A trilha
evita loops de 30 s e ataques repetidos; cada estado tem uma função clara:

- menu: convite lento, quase uma canção de ninar;
- explore: prédio respirando, passos distantes e fragmentos do motivo;
- office: zumbido de lâmpada, relógio e rádio abafado;
- safe: a única faixa com acorde sustentado, ainda sem resolução;
- tension: pulso cardíaco e cluster;
- chase: baixo distorcido, bateria e cordas em ostinato.

Tudo é sintetizado localmente (sem samples), 22050 Hz mono, loops com crossfade.
"""
from __future__ import annotations

import numpy as np

from gen_audio import SR, _fft_filter, loopify, rng, save, t


# ---------------------------------------------------------------- utilidades

def add_at(buf: np.ndarray, sig: np.ndarray, at: float, gain: float = 1.0) -> None:
    i = int(SR * at)
    n = min(len(sig), len(buf) - i)
    if n > 0:
        buf[i:i + n] += sig[:n] * gain


def save_music(name: str, x: np.ndarray) -> None:
    """Loop com crossfade e micro-fades nas bordas, para não estalar no salto."""
    x = loopify(x, 420.0)
    n = max(1, int(SR * 0.018))
    x[:n] *= np.linspace(0.0, 1.0, n)
    x[-n:] *= np.linspace(1.0, 0.0, n)
    save(name, x, loop=False)


def fade_env(n: int, attack: float, release: float) -> np.ndarray:
    tt = np.arange(n) / SR
    a = np.clip(tt / max(attack, 1e-4), 0.0, 1.0)
    r = np.clip((tt[-1] - tt) / max(release, 1e-4), 0.0, 1.0)
    return a * r


def bell(freq: float, dur: float, amp: float = 1.0, decay: float = 2.8) -> np.ndarray:
    """Sino/piano de feltro com parciais curtas; não usa ataque de sirene."""
    tt = t(dur)
    x = np.sin(2 * np.pi * freq * tt) * np.exp(-tt / decay)
    x += np.sin(2 * np.pi * freq * 2.01 * tt) * 0.26 * np.exp(-tt / (decay * 0.55))
    x += np.sin(2 * np.pi * freq * 3.01 * tt) * 0.09 * np.exp(-tt / (decay * 0.35))
    x += np.sin(2 * np.pi * freq * 4.02 * tt) * 0.035 * np.exp(-tt / (decay * 0.20))
    x *= fade_env(len(tt), 0.006, 0.35)
    return x * amp


def bowed(freq: float, dur: float, amp: float = 1.0, detune: float = 0.004) -> np.ndarray:
    """Corda friccionada: dentes de serra filtrados e vibrato lento."""
    tt = t(dur)
    vib = 1.0 + 0.0035 * np.sin(2 * np.pi * 0.21 * tt + 0.7)
    x = np.zeros(len(tt))
    for mult, a in [(1.0, 0.45), (2.0, 0.18), (3.0, 0.08), (4.0, 0.035)]:
        x += np.sin(2 * np.pi * freq * mult * detune * tt * vib + rng.uniform(0, 6.28)) * a
    x += _fft_filter(rng.normal(size=len(tt)), max(80, freq * 0.7), freq * 7.0) * 0.06
    x *= np.sin(np.pi * np.clip(tt / dur, 0, 1)) ** 0.45
    return x * amp


def pad(dur: float, freqs: list[tuple[float, float]], amp: float = 1.0) -> np.ndarray:
    tt = t(dur)
    x = np.zeros(len(tt))
    for f, a in freqs:
        x += np.sin(2 * np.pi * f * tt + rng.uniform(0, 6.28)) * a
        x += np.sin(2 * np.pi * f * 1.004 * tt + rng.uniform(0, 6.28)) * a * 0.42
        x += np.sin(2 * np.pi * f * 0.5 * tt) * a * 0.16
    x *= 0.80 + 0.20 * np.sin(2 * np.pi * 0.017 * tt + 1.1)
    # filtro suave para não competir com o foley
    x = _fft_filter(x, 40, 900)
    return x * amp


def low_pulse(dur: float, bpm: float = 60.0, freq: float = 42.0, amp: float = 0.22) -> np.ndarray:
    x = np.zeros(int(SR * dur))
    beat = 60.0 / bpm
    n = int(SR * 0.7)
    tt = np.arange(n) / SR
    hit = np.sin(2 * np.pi * (freq * (0.72 + 0.28 * np.exp(-tt / 0.09))) * tt) * np.exp(-tt / 0.26)
    hit += _fft_filter(rng.normal(size=n), 35, 220) * np.exp(-tt / 0.11) * 0.14
    for at in np.arange(1.0, dur - 0.6, beat):
        add_at(x, hit, float(at), amp)
    return x


def creak(dur: float = 1.7, gain: float = 0.06) -> np.ndarray:
    n = int(SR * dur)
    tt = np.arange(n) / SR
    f = 240 + 460 * tt / dur + 32 * np.sin(2 * np.pi * 6.4 * tt)
    x = np.sin(2 * np.pi * np.cumsum(f) / SR) * 0.20
    x *= np.sin(np.pi * np.clip(tt / dur, 0, 1)) ** 1.4
    x += _fft_filter(rng.normal(size=n), 380, 2800) * np.exp(-tt / 0.34) * 0.08
    return x * gain


def tape_wow(x: np.ndarray, depth: float = 0.0018, rate: float = 0.13) -> np.ndarray:
    """Flutuação lenta de velocidade de fita, sem alterar o comprimento."""
    tt = np.arange(len(x)) / SR
    mod = 1.0 + depth * np.sin(2 * np.pi * rate * tt) + depth * 0.45 * np.sin(2 * np.pi * rate * 2.7 * tt + 1.4)
    idx = np.clip(np.arange(len(x)) * mod, 0, len(x) - 1)
    return np.interp(idx, np.arange(len(x)), x)


def echo(x: np.ndarray, delay: float = 0.23, feedback: float = 0.28, mix: float = 0.20) -> np.ndarray:
    """Eco simples de fita, com um tap longo e um curto."""
    out = x.copy()
    for seconds, gain in [(delay, 1.0), (delay * 2.03, 0.48)]:
        d = int(SR * seconds)
        if d < len(x):
            out[d:] += x[:-d] * gain * mix
    return out


def motif(buf: np.ndarray, at: float, transpose: float = 1.0, gain: float = 0.15,
          octave: float = 1.0) -> None:
    """D–F–E–C, a assinatura do capítulo; cada nota é um sino de feltro."""
    for k, f in enumerate([293.66, 349.23, 329.63, 261.63, 293.66]):
        add_at(buf, bell(f * transpose * octave, 7.4, 0.22), at + k * 2.28,
               gain * (0.9 if k < 4 else 0.52))


def clock_tick() -> np.ndarray:
    n = int(SR * 0.10)
    tt = np.arange(n) / SR
    x = _fft_filter(rng.normal(size=n), 1400, 6200) * np.exp(-tt / 0.011)
    x += np.sin(2 * np.pi * 2150 * tt) * np.exp(-tt / 0.016) * 0.32
    return x


def metal_slam() -> np.ndarray:
    n = int(SR * 1.1)
    tt = np.arange(n) / SR
    x = _fft_filter(rng.normal(size=n), 90, 2600) * np.exp(-tt / 0.20) * 0.5
    x += np.sin(2 * np.pi * 68 * tt) * np.exp(-tt / 0.22) * 0.35
    return x


# ---------------------------------------------------------------- faixas

def menu() -> None:
    dur = 78.0
    x = pad(dur, [(36.71, 0.22), (55.0, 0.10), (73.42, 0.06), (110.0, 0.018)])
    x = tape_wow(x, 0.0022, 0.11)
    x += _fft_filter(rng.normal(size=len(x)), 90, 520) * 0.016
    x += low_pulse(dur, 52.0, 38.0, 0.10)
    # motivo lento, com eco; o primeiro ataque acontece depois do fade-in
    for at in (4.0, 22.0, 40.0, 59.0):
        note = np.zeros(len(x))
        motif(note, float(at), 1.0, 0.15, 1.0)
        x += echo(note, 0.31, 0.24, 0.15)
    for at in (13.0, 31.0, 50.0, 67.0):
        add_at(x, creak(1.8, 0.035), at)
    for at in (9.0, 35.0, 63.0):
        add_at(x, metal_slam(), at, 0.12)
    # uma respiração de cordas no meio
    add_at(x, bowed(146.83, 18.0, 0.022), 8.0, 1.0)
    x += _fft_filter(rng.normal(size=len(x)), 2600, 6500) * 0.004
    save_music("music_menu", np.tanh(x * 1.15))


def explore() -> None:
    dur = 92.0
    x = pad(dur, [(36.71, 0.20), (43.65, 0.08), (55.0, 0.05), (73.42, 0.025)])
    x = tape_wow(x, 0.0014, 0.075)
    x += _fft_filter(rng.normal(size=len(x)), 95, 540) * 0.026
    x += low_pulse(dur, 55.0, 41.0, 0.10)
    # respiração do prédio
    for at, note in [(12.0, 146.83), (34.0, 130.81), (58.0, 174.61), (78.0, 130.81)]:
        add_at(x, bowed(note, 12.0, 0.020), at, 1.0)
    # fragmentos do motivo, quase cobertos pelo ruído
    for at, tr in [(7.0, 1.0), (28.0, 0.89), (47.0, 1.0), (70.0, 0.75)]:
        note = np.zeros(len(x))
        motif(note, float(at), tr, 0.075, 0.5)
        x += echo(note, 0.37, 0.22, 0.18)
    # canos e passos distantes
    for at in (5.0, 18.0, 39.0, 63.0, 84.0):
        add_at(x, creak(1.6, 0.06), at)
    for at in (9.0, 24.0, 45.0, 66.0, 88.0):
        add_at(x, metal_slam(), at, 0.075)
    save_music("music_explore", np.tanh(x * 1.08))


def office() -> None:
    dur = 80.0
    tt = t(dur)
    x = np.sin(2 * np.pi * 60.0 * tt) * 0.017
    x += np.sin(2 * np.pi * 120.0 * tt + 0.4) * 0.010
    x += _fft_filter(rng.normal(size=len(x)), 70, 760) * 0.030
    x = tape_wow(x, 0.0008, 0.06)
    # rádio abafado: acorde de Dó maior filtrado, quase irreconhecível
    for at, freqs in [(6.0, (261.63, 329.63, 392.0)), (31.0, (220.0, 261.63, 329.63)),
                      (56.0, (174.61, 220.0, 261.63))]:
        n = int(SR * 12.0)
        p = np.arange(n) / SR
        radio = np.zeros(n)
        for f in freqs:
            radio += np.sin(2 * np.pi * f * p) * 0.12
            radio += np.sin(2 * np.pi * f * 1.006 * p) * 0.05
        radio *= fade_env(n, 0.8, 1.6)
        radio = _fft_filter(radio, 280, 1800)
        add_at(x, radio, at, 0.09)
    # relógio de parede, fora do compasso
    at = 1.4
    while at < dur - 1.0:
        add_at(x, clock_tick(), float(at), rng.uniform(0.045, 0.085))
        at += rng.uniform(1.92, 2.08)
    # tubulação, passos no corredor, porta ao longe
    for at2 in (14.0, 38.0, 65.0):
        add_at(x, creak(1.5, 0.045), at2)
    add_at(x, metal_slam(), 47.0, 0.045)
    x += _fft_filter(rng.normal(size=len(x)), 2200, 6200) * 0.0035
    save_music("music_office", np.tanh(x * 1.20))


def safe() -> None:
    dur = 68.0
    tt = t(dur)
    # progressão Dm–B♭–Gm–A, sem resolver no fim
    chords = [
        (0.0, 18.0, [(73.42, 0.12), (87.31, 0.08), (110.0, 0.05)]),
        (17.0, 18.0, [(58.27, 0.12), (87.31, 0.07), (116.54, 0.04)]),
        (34.0, 17.0, [(98.0, 0.10), (116.54, 0.07), (146.83, 0.035)]),
        (50.0, 18.0, [(55.0, 0.12), (82.41, 0.07), (110.0, 0.04)]),
    ]
    x = np.zeros(len(tt))
    for at, length, freqs in chords:
        n = int(SR * length)
        p = np.arange(n) / SR
        seg = pad(length, freqs)
        # fade entre acordes para não estalar
        seg *= fade_env(n, 0.9, 1.2)
        add_at(x, seg, at, 0.85)
    x = _fft_filter(x, 45, 850)
    x += _fft_filter(rng.normal(size=len(x)), 80, 620) * 0.018
    # melodia de cordas, uma frase por acorde
    for at, f in [(3.0, 293.66), (11.0, 349.23), (21.0, 261.63), (30.0, 329.63),
                  (40.0, 293.66), (55.0, 261.63), (61.0, 220.0)]:
        n = int(SR * 7.0)
        tt2 = np.arange(n) / SR
        seg = bowed(f, 7.0, 0.055)
        seg *= np.clip(tt2 / 0.9, 0, 1) * np.exp(-tt2 / 4.2)
        add_at(x, seg, float(at), 0.75)
    # pequeno relógio e respiração
    at = 2.0
    while at < dur - 2.0:
        add_at(x, clock_tick(), float(at), 0.022)
        at += 2.0
    save_music("music_safe", np.tanh(x * 1.12))


def tension() -> None:
    dur = 58.0
    tt = t(dur)
    x = pad(dur, [(36.71, 0.16), (38.89, 0.14), (51.91, 0.08), (77.78, 0.045)])
    x = tape_wow(x, 0.003, 0.18)
    x += _fft_filter(rng.normal(size=len(x)), 50, 1800) * 0.036
    # coração: dois batimentos por compasso, acelerando levemente no fim
    for i, at in enumerate(np.arange(1.0, dur - 1.0, 1.05)):
        add_at(x, low_pulse(0.8, 300.0, 36.0, 0.28), float(at), 0.65)
    # cluster de cordas
    for f in (146.83, 155.56, 220.0):
        x += bowed(f, dur, 0.030)
    # aviso agudo, sem virar sirene
    x += np.sin(2 * np.pi * 1180 * tt) * 0.008 * (0.4 + 0.6 * np.sin(2 * np.pi * 0.11 * tt) ** 2)
    for at in (8.0, 21.0, 37.0, 50.0):
        add_at(x, metal_slam(), at, 0.20)
    save_music("music_tension", np.tanh(x * 1.16))


def chase() -> None:
    dur = 52.0
    bpm = 146.0
    beat = 60.0 / bpm
    tt = t(dur)
    x = pad(dur, [(36.71, 0.18), (55.0, 0.08), (73.42, 0.04)])
    # baixo ostinato D–D–F–E♭, em serra filtrada
    bass_notes = [73.42, 73.42, 87.31, 77.78]
    n = int(SR * beat * 0.82)
    p = np.arange(n) / SR
    for k, at in enumerate(np.arange(0.0, dur - 0.5, beat * 0.5)):
        f = bass_notes[k % 4]
        saw = 2.0 * ((p * f) % 1.0) - 1.0
        sig = (saw * 0.42 + np.sin(2 * np.pi * f * p) * 0.36) * np.exp(-p / 0.16)
        sig = _fft_filter(sig, 40, 1800)
        add_at(x, sig, float(at), 0.48)
    # bumbo e caixa
    kick_n = int(SR * 0.35)
    kt = np.arange(kick_n) / SR
    kick = np.sin(2 * np.pi * (64 * np.exp(-kt / 0.08) + 34) * kt) * np.exp(-kt / 0.15)
    for at in np.arange(0.0, dur - 0.3, beat):
        add_at(x, kick, float(at), 0.62)
    snare_n = int(SR * 0.20)
    st = np.arange(snare_n) / SR
    snare = _fft_filter(rng.normal(size=snare_n), 900, 7000) * np.exp(-st / 0.075)
    for at in np.arange(beat, dur - 0.3, beat):
        add_at(x, snare, float(at), 0.27)
    # hats em colcheias, levemente desalinhados
    hat_n = int(SR * 0.06)
    ht = np.arange(hat_n) / SR
    hat = _fft_filter(rng.normal(size=hat_n), 5000, 12000) * np.exp(-ht / 0.015)
    for at in np.arange(0.0, dur - 0.2, beat * 0.5):
        add_at(x, hat, float(at), 0.11)
    # cordas dissonantes por cima
    for f in (233.08, 246.94, 277.18):
        x += bowed(f, dur, 0.020)
    x += _fft_filter(rng.normal(size=len(x)), 120, 900) * 0.045
    save_music("music_chase", np.tanh(x * 1.22))


if __name__ == "__main__":
    print("gerando trilha v2…")
    menu()
    explore()
    office()
    safe()
    tension()
    chase()
    print("trilha pronta.")
