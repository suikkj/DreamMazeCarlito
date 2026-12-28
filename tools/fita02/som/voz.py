#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""Fala sem palavras por formantes: melodia, ritmo e timbre de gente, sem dizer nada (o texto está na tela).

  fala(silabas, f0, trato)      frase falada; trato > 1 = garganta curta (mulher, criança)
  cantarola(notas, trato)       boca fechada em cima de notas [(início, duração, midi), ...]
  sussurro(silabas, trato)      a mesma fala só com ar
"""
import numpy as np
import sintese as sx
from sintese import am, bordas, g, lento, normal, pb, pf, poe, ruido, tempo, u, um_de

# F1 F2 F3 F4 das vogais do português (voz de homem)
VOGAL = {"a": (730, 1250, 2500, 3500), "e": (420, 1950, 2550, 3500), "E": (560, 1780, 2500, 3500), "i": (290, 2200, 2950, 3600),
         "o": (440, 850, 2450, 3400), "O": (590, 950, 2450, 3400), "u": (320, 760, 2300, 3300), "A": (480, 1200, 2350, 3300), "m": (240, 1050, 2200, 3200)}
LARG = (70, 95, 130, 190)


def _glote(f0, ar=0.05, aspero=0.0):
    """pulso de Rosenberg derivado, a partir de uma curva de altura em Hz"""
    SR = sx.SR
    f = f0 * (1 + g(0.004 + 0.02 * aspero, len(f0) // 400 + 2).repeat(400)[:len(f0)])
    p = np.cumsum(f / SR) % 1.0
    y = np.where(p < 0.42, 0.5 * (1 - np.cos(np.pi * p / 0.42)), np.where(p < 0.60, np.cos(np.pi * (p - 0.42) / 0.36), 0.0))
    d = np.diff(y, prepend=0.0)
    d = d / (np.abs(d).max() + 1e-9)
    return d + ar * g(1.0, len(d)) * (0.35 + 0.65 * y)


def _trato(x, curvas, larg=1.0):
    """filtro de formantes que muda no tempo (janela a janela). curvas = (4, n) em Hz"""
    SR, J, H = sx.SR, 1024, 256
    n = len(x)
    w = np.hanning(J + 1)[:-1]
    y, soma = np.zeros(n + 2 * J), np.zeros(n + 2 * J)
    z = np.concatenate([np.zeros(J), x, np.zeros(J)])
    f = np.fft.rfftfreq(J * 2, 1 / SR)
    for i in range(0, n + J, H):
        c = curvas[:, min(max(i - J // 2, 0), n - 1)]
        h = np.ones(len(f), complex)
        for k in range(4):
            s = 1j * f
            b = LARG[k] * larg
            h = h * (c[k] ** 2) / (s * s + b * s + c[k] ** 2)
        q = np.fft.irfft(np.fft.rfft(z[i:i + J] * w, J * 2) * h, J * 2)[:J]
        y[i:i + J] += q * w
        soma[i:i + J] += w * w
    return (y / np.maximum(soma, 0.2))[J:J + n]


def fala(silabas=9, f0=112.0, trato=1.0, veloc=1.0, entona=0.16, ar=0.05, aspero=0.0, pergunta=False, larg=1.0, pausa=0.16):
    SR = sx.SR
    sil = []
    t = 0.03
    for i in range(silabas):
        d = float(u(0.105, 0.20)) / veloc * (1.55 if i == silabas - 1 else 1.0)
        sil.append((t, d, um_de("aaaeeEiooOuuA"), um_de(["", "p", "p", "n", "n", "s", "x", "r", "r"]), float(u(0.55, 1.0))))
        t += d + (float(u(0.12, 0.26)) if u() < pausa and 1 < i < silabas - 2 else 0.0)
    dur = t + 0.14
    n = am(dur)
    tt = np.arange(n) / SR
    # altura: cai ao longo da frase, com acentos; pergunta sobe no fim
    alt = np.ones(n) * (1.0 + entona * 0.6) - entona * 1.1 * (tt / dur)
    for (a, d, v, c, f) in sil:
        alt += entona * 0.75 * (f - 0.6) * np.exp(-((tt - a - d * 0.45) / (d * 0.7)) ** 2)
    if pergunta:
        alt += entona * 1.9 * np.clip((tt - dur * 0.72) / (dur * 0.28), 0, 1) ** 1.5
    f = f0 * alt * (1 + 0.012 * (2 * lento(dur, 6.0) - 1))
    amp = np.zeros(n)
    cur = np.zeros((4, n))
    peso = np.zeros(n) + 1e-6
    extra = np.zeros(n)
    for (a, d, v, c, fo) in sil:
        jan = np.clip(np.minimum((tt - a) / 0.028, (a + d - tt) / 0.05), 0, 1)
        jan = jan * jan * (3 - 2 * jan)
        amp += jan * fo
        lg = np.exp(-((tt - a - d * 0.5) / (d * 0.62)) ** 2)
        for k in range(4):
            cur[k] += lg * VOGAL[v][k] * trato
        peso += lg
        i = am(a)
        if c == "p":
            b = pf(ruido(0.02, 0), 700 * trato, 3600 * trato) * np.exp(-tempo(0.02) * 260)
            poe(extra, normal(b), a - 0.012, 0.10 * fo)
            amp[max(0, i - am(0.035)):i] *= 0.15
        elif c in "sx" and c:
            lo, hi = (4300, 9000) if c == "s" else (2100, 5200)
            k = float(u(0.055, 0.095))
            b = pf(ruido(k, 0), lo, hi) * np.sin(np.pi * np.linspace(0, 1, am(k))) ** 0.7
            poe(extra, normal(b), a - k * 0.8, 0.075 * fo)
        elif c == "n":
            z = np.exp(-((tt - a) / 0.03) ** 2)
            for k in range(4):
                cur[k] += 1.6 * z * VOGAL["m"][k] * trato
            peso += 1.6 * z
        elif c == "r":
            amp *= 1 - 0.75 * np.exp(-((tt - a - 0.012) / 0.011) ** 2)
    cur = cur / peso
    fundo = np.array(VOGAL["A"])[:, None] * trato
    m = np.clip(peso / 0.4, 0, 1)
    cur = cur * m + fundo * (1 - m)
    y = _trato(_glote(f, ar, aspero) * amp, cur, larg)
    return bordas(normal(normal(y) + extra), 0.004, 0.05)


def sussurro(silabas=8, trato=1.0, veloc=0.9):
    y = fala(silabas, 100.0, trato, veloc, ar=6.0, aspero=0.4)
    return normal(sx.pa(y, 320, 2))


def cantarola(notas, trato=1.0, boca="m", vibra=0.012, ar=0.06, folga=0.05):
    """notas = [(início s, duração s, midi)]. Desliza de uma nota para a outra, como quem canta sem pensar."""
    SR = sx.SR
    dur = max(a + d for a, d, _ in notas) + 0.35
    n = am(dur)
    tt = np.arange(n) / SR
    alvo, amp = np.zeros(n), np.zeros(n)
    ult = notas[0][2]
    for a, d, m in notas:
        i, j = am(a), min(n, am(a + d))
        alvo[i:j] = m
        amp[i:j] = 1
        k = min(j - i, am(0.05))
        amp[i:i + k] *= np.linspace(0.35, 1, k)
        k = min(j - i, am(folga))
        amp[j - k:j] *= np.linspace(1, 0.25, k)
        ult = m
    z = alvo > 0
    alvo = np.interp(np.arange(n), np.flatnonzero(z), alvo[z])
    k = am(0.045)
    liso = np.convolve(np.pad(alvo, k, mode="edge"), np.ones(k) / k, "same")[k:-k]
    amp = np.convolve(amp, np.ones(am(0.03)) / am(0.03), "same")
    f = 440 * 2 ** ((liso - 69) / 12) * (1 + vibra * np.sin(2 * np.pi * 5.1 * tt) * np.clip(np.convolve(amp, np.ones(am(0.25)) / am(0.25), "same") * 1.4 - 0.4, 0, 1)) * (1 + 0.006 * (2 * lento(dur, 1.3) - 1))
    c = np.array(VOGAL[boca])[:, None] * trato * np.ones((4, n))
    return bordas(normal(_trato(_glote(f, ar) * amp, c, 1.25)), 0.01, 0.12)


def burburinho(dur, gente=14, trato=(0.92, 1.25), circ=True):
    """muita gente falando junto, em círculo"""
    y = np.zeros(am(dur))
    for _ in range(gente):
        t = float(u(0, 1.2))
        tr = float(u(*trato))
        while t < dur:
            x = fala(int(u(5, 14)), float(u(95, 130)) * (1.0 if tr < 1.08 else 1.75), tr, float(u(0.9, 1.3)))
            poe(y, x, t, float(u(0.3, 1.0)), laco=circ)
            t += len(x) / sx.SR + float(u(0.2, 1.6))
    return normal(y)
