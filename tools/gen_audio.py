"""Gera o áudio procedural do DreamMaze: Carlito.

Tudo sintetizado (sem samples de terceiros), 22050 Hz mono 16-bit.
Rodar com python3.12:
    python3.12 tools/gen_audio.py
"""
from __future__ import annotations

import math
import os
import wave

import numpy as np

SR = 22050
OUT = os.path.join(os.path.dirname(os.path.dirname(os.path.abspath(__file__))), "assets", "audio")
os.makedirs(OUT, exist_ok=True)
rng = np.random.default_rng(7)


def t(seconds: float) -> np.ndarray:
    return np.arange(int(SR * seconds)) / SR


def fade(x: np.ndarray, ms: float = 8.0) -> np.ndarray:
    n = max(1, int(SR * ms / 1000.0))
    if len(x) < 2 * n:
        return x
    w = np.linspace(0, 1, n)
    x[:n] *= w
    x[-n:] *= w[::-1]
    return x


def loopify(x: np.ndarray, ms: float = 350.0) -> np.ndarray:
    """Crossfade do fim com o começo para o loop não estalar."""
    n = int(SR * ms / 1000.0)
    n = min(n, len(x) // 4)
    if n <= 0:
        return x
    head = x[:n].copy()
    tail = x[-n:].copy()
    w = np.linspace(0, 1, n)
    x[-n:] = tail * (1 - w) + head * w
    return x


def save(name: str, x: np.ndarray, loop: bool = False) -> None:
    x = np.asarray(x, dtype=np.float64)
    if loop:
        x = loopify(x)
    else:
        x = fade(x, 10)
    peak = np.max(np.abs(x)) or 1.0
    x = x / peak * 0.88
    data = (np.clip(x, -1, 1) * 32767).astype(np.int16)
    path = os.path.join(OUT, name + ".wav")
    with wave.open(path, "wb") as wf:
        wf.setnchannels(1)
        wf.setsampwidth(2)
        wf.setframerate(SR)
        wf.writeframes(data.tobytes())
    print("  ", name, f"{len(x)/SR:.1f}s")


def _fft_filter(x: np.ndarray, lo: float | None, hi: float | None) -> np.ndarray:
    """Filtro vetorizado no domínio da FFT (passa-baixa/alta/faixa)."""
    n = len(x)
    if n == 0:
        return x
    spec = np.fft.rfft(x)
    freqs = np.fft.rfftfreq(n, 1.0 / SR)
    mask = np.ones_like(freqs)
    if hi is not None:
        mask *= 1.0 / (1.0 + (freqs / max(hi, 1e-6)) ** 4)
    if lo is not None:
        mask *= 1.0 / (1.0 + (max(lo, 1e-6) / np.maximum(freqs, 1e-6)) ** 4)
    return np.fft.irfft(spec * mask, n)


def lowpass(x: np.ndarray, cutoff: float, order: int = 2) -> np.ndarray:
    y = x
    for _ in range(max(1, order)):
        y = _fft_filter(y, None, cutoff)
    return y


def highpass(x: np.ndarray, cutoff: float) -> np.ndarray:
    return _fft_filter(x, cutoff, None)


def bandpass(x: np.ndarray, lo: float, hi: float) -> np.ndarray:
    return _fft_filter(x, lo, hi)


def exp_env(n: int, attack: float = 0.005, decay: float = 0.3) -> np.ndarray:
    tt = np.arange(n) / SR
    a = np.clip(tt / max(attack, 1e-4), 0, 1)
    return a * np.exp(-tt / max(decay, 1e-4))


def thump(freq: float = 55.0, dur: float = 0.5, drop: float = 0.5) -> np.ndarray:
    tt = t(dur)
    f = freq * (1 + drop * np.exp(-tt * 18))
    phase = 2 * np.pi * np.cumsum(f) / SR
    x = np.sin(phase) * exp_env(len(tt), 0.003, dur * 0.35)
    x += np.sin(phase * 0.5) * 0.3 * exp_env(len(tt), 0.003, dur * 0.5)
    return x


# ------------------------------------------------------------------ peças

def ambience() -> None:
    dur = 44.0
    tt = t(dur)
    drone = (
        np.sin(2 * np.pi * 55.0 * tt) * 0.45
        + np.sin(2 * np.pi * 82.5 * tt + 0.4) * 0.24
        + np.sin(2 * np.pi * 110.0 * tt + 1.1) * 0.18
        + np.sin(2 * np.pi * 164.8 * tt + 2.0) * 0.08
    )
    lfo = 0.7 + 0.3 * np.sin(2 * np.pi * 0.035 * tt + 0.2)
    drone *= lfo
    # vento/ar condicionado
    air = bandpass(rng.normal(size=len(tt)), 180.0, 1400.0)
    air *= 0.10 + 0.05 * np.sin(2 * np.pi * 0.017 * tt)
    # zumbido elétrico
    hum = np.sin(2 * np.pi * 50.0 * tt) * 0.035 + np.sin(2 * np.pi * 100.0 * tt) * 0.02
    x = drone + air + hum
    # clanks distantes
    for _ in range(9):
        pos = rng.integers(0, len(x) - SR * 3)
        f = rng.uniform(180, 900)
        cl = thump(f, 1.6, 0.1) * 0.35
        cl += bandpass(rng.normal(size=len(cl)), 400, 3000) * exp_env(len(cl), 0.001, 0.25) * 0.12
        x[pos:pos + len(cl)] += cl
    save("ambience", x, loop=True)


def heartbeat() -> None:
    dur = 1.9
    x = np.zeros(int(SR * dur))
    for start, amp in [(0.10, 1.0), (0.46, 0.68)]:
        b = thump(48, 0.45, 0.6) * amp
        i = int(SR * start)
        x[i:i + len(b)] += b[:max(0, len(x) - i)]
    x += bandpass(rng.normal(size=len(x)), 30, 200) * 0.04
    save("heartbeat", x, loop=True)


def chase() -> None:
    dur = 12.0
    tt = t(dur)
    # cordas dissonantes
    x = np.zeros(len(tt))
    for f, a in [(110.0, 0.35), (116.5, 0.28), (155.6, 0.22), (233.1, 0.10)]:
        saw = 2.0 * ((tt * f) % 1.0) - 1.0
        x += saw * a
    x = lowpass(x, 1800, 1) * (0.55 + 0.45 * np.sin(2 * np.pi * 0.5 * tt))
    # percussão
    step = int(SR * 0.62)
    for i in range(0, len(x) - step, step):
        b = thump(64, 0.35, 0.4) * 0.8
        x[i:i + len(b)] += b[:len(x) - i]
    # chiado agudo
    screech = bandpass(rng.normal(size=len(x)), 2500, 7000) * 0.05
    screech *= 0.5 + 0.5 * np.sin(2 * np.pi * 0.23 * tt + 1.0) ** 2
    x += screech
    save("chase", x, loop=True)


def creature_breath() -> None:
    dur = 7.0
    tt = t(dur)
    n = bandpass(rng.normal(size=len(tt)), 220, 1800)
    env = np.zeros_like(tt)
    for c in (0.9, 3.8):
        env += np.exp(-((tt - c) ** 2) / 0.11) * 1.0
        env += np.exp(-((tt - c - 0.8) ** 2) / 0.18) * 0.5
    n *= env
    growl = np.sin(2 * np.pi * 62.0 * tt) * (0.25 + 0.1 * np.sin(2 * np.pi * 0.7 * tt))
    growl *= 0.5 + 0.5 * np.sin(2 * np.pi * 0.13 * tt) ** 2
    save("creature_breath", n * 0.22 + growl * 0.10, loop=True)


def player_breath() -> None:
    dur = 8.0
    tt = t(dur)
    n = bandpass(rng.normal(size=len(tt)), 300, 2200)
    env = np.zeros_like(tt)
    for c in (1.0, 4.6, 6.9):
        env += np.exp(-((tt - c) ** 2) / 0.16)
        env += np.exp(-((tt - c - 0.55) ** 2) / 0.22) * 0.6
    save("breath", n * env * 0.10, loop=True)


def steps() -> None:
    for i in range(4):
        dur = 0.20 + i * 0.012
        n = bandpass(rng.normal(size=int(SR * dur)), 350 + i * 90, 1600 + i * 200)
        n *= exp_env(len(n), 0.002, 0.05 + i * 0.004)
        body = thump(72 + i * 4, 0.16, 0.3)
        m = min(len(n), len(body))
        x = n[:m] * 0.55 + body[:m] * 0.45
        save(f"step_{i+1}", x)


def door() -> None:
    dur = 1.6
    tt = t(dur)
    # rangido: varredura com vibrato
    f = 260 + 520 * (tt / dur) + 40 * np.sin(2 * np.pi * 7 * tt)
    creak = np.sin(2 * np.pi * np.cumsum(f) / SR) * 0.25
    creak *= np.sin(np.pi * np.clip(tt / dur, 0, 1)) ** 1.5
    creak += bandpass(rng.normal(size=len(tt)), 500, 2500) * 0.06
    thud = thump(48, 0.6, 0.2) * 0.7
    x = creak
    i = int(SR * 1.05)
    x[i:i + len(thud)] += thud[:len(x) - i]
    save("door", x)


def paper() -> None:
    dur = 0.5
    n = bandpass(rng.normal(size=int(SR * dur)), 1200, 6000)
    env = np.zeros(len(n))
    for c in np.linspace(0.04, 0.44, 7):
        env += np.exp(-((np.arange(len(n)) / SR - c) ** 2) / 0.0016) * rng.uniform(0.4, 1.0)
    save("paper", n * env * 0.32)


def pickup() -> None:
    dur = 0.35
    tt = t(dur)
    n = bandpass(rng.normal(size=len(tt)), 900, 5000) * exp_env(len(tt), 0.001, 0.06)
    ping = np.sin(2 * np.pi * 880 * tt) * exp_env(len(tt), 0.001, 0.09) * 0.3
    save("pickup", n * 0.35 + ping)


def switch() -> None:
    dur = 0.16
    x = bandpass(rng.normal(size=int(SR * dur)), 800, 5000) * exp_env(int(SR * dur), 0.0005, 0.02)
    x += np.sin(2 * np.pi * 1200 * t(dur)) * exp_env(int(SR * dur), 0.0005, 0.01) * 0.2
    save("switch", x)


def stinger() -> None:
    dur = 3.0
    tt = t(dur)
    x = np.zeros(len(tt))
    for f, a in [(58.0, 0.5), (61.5, 0.4), (87.0, 0.25), (174.0, 0.12), (233.0, 0.08)]:
        x += np.sin(2 * np.pi * f * tt + rng.uniform(0, 6)) * a
    x *= np.exp(-tt / 1.1)
    impact = thump(38, 1.2, 0.7) * 1.0
    x[:len(impact)] += impact
    noise = bandpass(rng.normal(size=len(tt)), 200, 4000) * exp_env(len(tt), 0.01, 0.5) * 0.35
    save("stinger", x + noise)


def glitch() -> None:
    dur = 0.7
    n = int(SR * dur)
    x = np.zeros(n)
    for _ in range(14):
        i = rng.integers(0, n - 600)
        l = rng.integers(200, 900)
        x[i:i + l] += rng.normal(size=l) * rng.uniform(0.2, 0.8)
    x = highpass(x, 700)
    save("glitch", x)


def vhs_hiss() -> None:
    dur = 5.0
    n = highpass(rng.normal(size=int(SR * dur)), 2000)
    n *= 0.5 + 0.5 * rng.random(len(n)) ** 4
    save("vhs_hiss", n * 0.12, loop=True)


def ui_sounds() -> None:
    # hover: tick curto e seco
    dur = 0.09
    tt = t(dur)
    n = bandpass(rng.normal(size=len(tt)), 1200, 5200) * exp_env(len(tt), 0.001, 0.02)
    n += np.sin(2 * np.pi * 2100 * tt) * exp_env(len(tt), 0.001, 0.012) * 0.2
    save("ui_hover", n * 0.5)
    # click: dois estalos mecânicos
    dur = 0.14
    tt = t(dur)
    x = np.zeros(len(tt))
    for pos in (0.0, 0.045):
        i = int(SR * pos)
        b = bandpass(rng.normal(size=len(tt)), 700, 3800) * exp_env(len(tt), 0.0005, 0.012)
        x[i:i + len(b)] += b[:len(x) - i]
    save("ui_click", x * 0.55)
    # nv_on: clique + chiado elétrico subindo
    dur = 0.8
    tt = t(dur)
    click = bandpass(rng.normal(size=len(tt)), 900, 5000) * exp_env(len(tt), 0.001, 0.02)
    whine = np.sin(2 * np.pi * (900 + 600 * tt / dur) * tt) * 0.10
    whine *= np.clip(tt / 0.12, 0, 1) * np.exp(-tt / 0.5)
    save("nv_on", click * 0.45 + whine)
    # nv_off: clique + queda
    dur = 0.5
    tt = t(dur)
    click = bandpass(rng.normal(size=len(tt)), 800, 4200) * exp_env(len(tt), 0.001, 0.02)
    whine = np.sin(2 * np.pi * (1500 - 700 * tt / dur) * tt) * 0.08 * np.exp(-tt / 0.25)
    save("nv_off", click * 0.4 + whine)
    # battery_low: bip seco
    dur = 0.9
    tt = t(dur)
    beep = np.sin(2 * np.pi * 880 * tt) * 0.25
    beep *= (np.sin(2 * np.pi * 3.0 * tt) > 0).astype(float)
    beep *= np.exp(-tt / 0.6)
    save("battery_low", beep)
    # room_tone: zumbido de sala
    dur = 22.0
    tt = t(dur)
    hum = np.sin(2 * np.pi * 60 * tt) * 0.12 + np.sin(2 * np.pi * 120 * tt) * 0.06
    air = bandpass(rng.normal(size=len(tt)), 120, 900) * 0.05
    hum *= 0.8 + 0.2 * np.sin(2 * np.pi * 0.05 * tt)
    save("room_tone", hum + air, loop=True)


def music_menu() -> None:
    dur = 46.0
    tt = t(dur)
    x = np.zeros(len(tt))
    # drone em Lá menor
    for f, a in [(55.0, 0.25), (82.5, 0.14), (110.0, 0.10), (164.8, 0.05)]:
        x += np.sin(2 * np.pi * f * tt + rng.uniform(0, 6)) * a * (0.7 + 0.3 * np.sin(2 * np.pi * 0.03 * tt))
    # sino/motivo lento
    notes = [220.0, 261.63, 311.13, 293.66, 220.0, 196.0]
    for k, f in enumerate(notes):
        start = 2.0 + k * 6.5
        if start > dur - 6:
            break
        i = int(SR * start)
        bell = np.sin(2 * np.pi * f * tt[:int(SR * 6.0)]) * np.exp(-np.arange(int(SR * 6.0)) / SR / 1.8)
        bell += np.sin(2 * np.pi * f * 2.01 * tt[:len(bell)]) * 0.25 * np.exp(-np.arange(len(bell)) / SR / 1.2)
        x[i:i + len(bell)] += bell[:len(x) - i] * 0.22
    # fita
    x += bandpass(rng.normal(size=len(tt)), 1500, 7000) * 0.012
    save("music_menu", x, loop=True)


def main() -> None:
    print("áudio em", OUT)
    ambience()
    heartbeat()
    chase()
    creature_breath()
    player_breath()
    steps()
    door()
    paper()
    pickup()
    switch()
    stinger()
    glitch()
    vhs_hiss()
    ui_sounds()
    music_menu()


if __name__ == "__main__":
    main()
