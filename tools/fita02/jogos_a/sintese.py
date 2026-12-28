#!/usr/bin/env python3
"""Sintetizador dos jogos do fliperama (Passo Certo e Rota 13): FM de 2 operadores, pulso e triângulo de
console, bateria em "PCM" de 8 bits, eco e reverberação. Tudo nasce daqui, sem amostra gravada.
Usado por musicas.py e sons.py. Tempo sempre em segundos; nota em nome ('Bb4') ou número MIDI."""
import numpy as np
from scipy.signal import butter, sosfilt, fftconvolve

SR = 44100
TAU = 2 * np.pi
_acaso = np.random.default_rng(13)
_NOTA = {"C": 0, "D": 2, "E": 4, "F": 5, "G": 7, "A": 9, "B": 11}


def midi(n):
    if not isinstance(n, str): return n
    p, i = _NOTA[n[0]], 1
    while n[i] in "#b":
        p += 1 if n[i] == "#" else -1; i += 1
    return p + 12 * (int(n[i:]) + 1)


def hz(n): return 440.0 * 2 ** ((midi(n) - 69) / 12)


def filtro(x, tipo, f, ordem=2):
    return sosfilt(butter(ordem, f, tipo, fs=SR, output="sos"), x)


def adsr(dur, a, d, s, r):
    """Envelope exponencial com solta de `r` s depois de `dur`."""
    n = int((dur + r * 5) * SR); t = np.arange(n) / SR
    e = np.minimum(t / a, 1.0) * (s + (1 - s) * np.exp(-np.maximum(t - a, 0) / d))
    k = min(int(dur * SR), n - 1)
    e[k:] = e[k] * np.exp(-(t[k:] - t[k]) / r)
    return e


def fase(f, n, vib=0.0, atraso=0.16, hzv=5.6, desliza=0.0, tau=0.03):
    """Fase em ciclos. vib em semitons; desliza = semitons que a nota sobe até chegar ao tom."""
    t = np.arange(n) / SR
    s = np.zeros(n)
    if vib: s += vib * np.sin(TAU * hzv * t) * np.clip((t - atraso) / 0.18, 0, 1)
    if desliza: s -= desliza * np.exp(-t / tau)
    inst = f * 2 ** (s / 12)
    return np.concatenate([[0.0], np.cumsum(inst)[:-1]]) / SR, inst / SR


def _blep(p, dt):
    p = p % 1.0; y = np.zeros_like(p)
    m = p < dt; x = p[m] / dt[m]; y[m] = x + x - x * x - 1
    m = p > 1 - dt; x = (p[m] - 1) / dt[m]; y[m] = x * x + x + x + 1
    return y


def serra(p, dt): return 2 * (p % 1.0) - 1 - _blep(p, dt)


def onda_pulso(p, dt, largura=0.5): return 0.5 * (serra(p, dt) - serra(p + 1 - largura, dt))


def onda_tri(p): return np.round((4 * np.abs((p + 0.25) % 1.0 - 0.5) - 1) * 7.5) / 7.5   # 4 bits, como no console


# ------------------------------------------------------------------ instrumentos (devolvem mono)
def solo_fm(n, dur, forca=1.0):
    """Metal sintético: dois pares FM desafinados, vibrato que chega depois."""
    e = adsr(dur, 0.006, 0.18, 0.72, 0.05); k = len(e); f = hz(n); t = np.arange(k) / SR
    ind = (1.35 + 1.1 * np.exp(-t / 0.09)) * (0.75 + 0.35 * forca) * min(1.0, 700 / f + 0.35)
    y = 0
    for cent, g in ((-5, 0.5), (6, 0.5)):
        p, _ = fase(f * 2 ** (cent / 1200), k, 0.16, desliza=0.35, tau=0.012)
        y = y + g * np.sin(TAU * p + ind * np.sin(TAU * p + 0.6 * np.sin(TAU * p)))
    return y * e * forca * 0.55


def solo_pulso(n, dur, forca=1.0, largura=0.25, vib=0.14):
    e = adsr(dur, 0.004, 0.14, 0.62, 0.035); k = len(e)
    p, dt = fase(hz(n), k, vib, desliza=0.2, tau=0.008)
    y = onda_pulso(p, dt, largura)
    return filtro(y, "low", 7500) * e * forca * 0.42


def arpejo(n, dur, forca=1.0, largura=0.125):
    e = adsr(dur, 0.002, 0.07, 0.25, 0.03); k = len(e); p, dt = fase(hz(n), k)
    return onda_pulso(p, dt, largura) * e * forca * 0.36


def baixo_fm(n, dur, forca=1.0):
    e = adsr(dur, 0.003, 0.22, 0.55, 0.025); k = len(e); t = np.arange(k) / SR
    p, _ = fase(hz(n), k)
    y = np.sin(TAU * p + (0.7 + 3.2 * np.exp(-t / 0.055)) * np.sin(TAU * p)) + 0.35 * np.sin(TAU * p) + 0.12 * np.sin(TAU * 3 * p) * np.exp(-t / 0.03)
    return np.tanh(y * 1.2) * e * forca * 0.52


def baixo_tri(n, dur, forca=1.0):
    e = adsr(dur, 0.004, 0.5, 0.7, 0.05); k = len(e); p, _ = fase(hz(n), k)
    return onda_tri(p) * e * forca * 0.5


def piano(n, dur, forca=1.0):
    """Piano de pista de dança: ataque duro, corpo que morre rápido."""
    f = hz(n); e = adsr(dur, 0.002, 0.42, 0.10, 0.07); k = len(e); t = np.arange(k) / SR
    y = 0
    for cent in (-4, 4):
        p, dt = fase(f * 2 ** (cent / 1200), k)
        y = y + np.sin(TAU * p + (0.5 + 1.9 * np.exp(-t / 0.10)) * np.sin(TAU * p)) + 0.35 * np.sin(TAU * p + 0.9 * np.exp(-t / 0.03) * np.sin(TAU * 7 * p)) + 0.18 * serra(p, dt) * np.exp(-t / 0.12)
    return y * e * forca * 0.20


def eletrico(n, dur, forca=1.0):
    """Piano elétrico de sala de espera."""
    e = adsr(dur, 0.003, 0.9, 0.12, 0.12); k = len(e); t = np.arange(k) / SR; p, _ = fase(hz(n), k)
    y = np.sin(TAU * p + 0.9 * np.exp(-t / 0.5) * np.sin(TAU * p)) + 0.5 * np.sin(TAU * p + 0.6 * np.exp(-t / 0.05) * np.sin(TAU * 14 * p))
    return y * (1 + 0.18 * np.sin(TAU * 4.6 * t)) * e * forca * 0.34


def sino(n, dur, forca=1.0, brilho=1.0):
    """Caixinha de música: lâmina que soa e some."""
    k = int((dur + 1.6) * SR); t = np.arange(k) / SR; f = hz(n); p = f * t
    tau = 0.55 * (523 / f) ** 0.35
    y = np.sin(TAU * p) * np.exp(-t / tau) + 0.34 * brilho * np.sin(TAU * 3.0 * p + 0.5 * np.sin(TAU * p)) * np.exp(-t / (tau * 0.32)) + 0.13 * brilho * np.sin(TAU * 6.27 * p) * np.exp(-t / 0.045)
    return y * np.minimum(t / 0.0015, 1) * forca * 0.42


def colchao(ns, dur, forca=1.0, corte=1900):
    e = adsr(dur, 0.10, 1.2, 0.85, 0.16); k = len(e); y = np.zeros(k)
    for n in ns:
        for cent in (-9, 0, 8):
            p, dt = fase(hz(n) * 2 ** (cent / 1200), k); y += serra(p + _acaso.random(), dt)
    return filtro(y, "low", corte) * e * forca * 0.05


# ------------------------------------------------------------------ bateria
def ruido(k): return _acaso.uniform(-1, 1, k)


def pcm8(y, passo=2):
    """Passa pela memória de som do gabinete: 22 kHz e 8 bits."""
    y = np.repeat(y[::passo], passo)[:len(y)]
    return np.round(np.clip(y, -1, 1) * 96) / 96


def bumbo(forca=1.0, f1=47, f0=175, tau=0.15):
    k = int(0.42 * SR); t = np.arange(k) / SR
    p = f1 * t + (f0 - f1) * 0.028 * (1 - np.exp(-t / 0.028))
    y = np.sin(TAU * p) * np.exp(-t / tau) + 0.35 * filtro(ruido(k), "high", 1800) * np.exp(-t / 0.004)
    return pcm8(np.tanh(1.7 * y)) * forca * 0.85


def caixa(forca=1.0, corpo=0.09):
    k = int(0.32 * SR); t = np.arange(k) / SR
    y = 0.7 * np.sin(TAU * (185 * t + 1.6 * (1 - np.exp(-t / 0.02)))) * np.exp(-t / 0.055)
    y += 0.85 * filtro(ruido(k), "band", (1100, 8500)) * (np.exp(-t / corpo) * (t < 0.17) + 0.25 * np.exp(-t / 0.03))
    return pcm8(np.tanh(1.5 * y)) * forca * 0.62


def palma(forca=1.0):
    k = int(0.30 * SR); t = np.arange(k) / SR; e = np.zeros(k)
    for a in (0.0, 0.011, 0.023): e += (t >= a) * np.exp(-np.maximum(t - a, 0) / 0.006)
    e += (t >= 0.030) * np.exp(-np.maximum(t - 0.03, 0) / 0.075)
    return pcm8(np.tanh(1.8 * filtro(ruido(k), "band", (900, 3600)) * e)) * forca * 0.75


def _metal(k):
    t = np.arange(k) / SR
    return sum(np.sign(np.sin(TAU * f * t)) for f in (2 * 205.3, 2 * 304.4, 2 * 369.6, 2 * 522.7, 2 * 800, 2 * 540)) / 6


def chimbal(forca=1.0, aberto=False):
    k = int((0.32 if aberto else 0.09) * SR); t = np.arange(k) / SR
    y = filtro(0.6 * _metal(k) + 0.6 * ruido(k), "high", 7200) * np.exp(-t / (0.11 if aberto else 0.022))
    return y * forca * 0.42


def prato(forca=1.0, tau=0.55):
    k = int(1.9 * SR); t = np.arange(k) / SR
    y = filtro(0.45 * _metal(k) + 0.8 * ruido(k), "high", 4200) * np.exp(-t / tau) * np.minimum(t / 0.002, 1)
    return y * forca * 0.34


def tom(n, forca=1.0):
    k = int(0.34 * SR); t = np.arange(k) / SR; f = hz(n)
    p = f * t + f * 0.7 * 0.04 * (1 - np.exp(-t / 0.04))
    return pcm8(np.tanh(1.5 * (np.sin(TAU * p) * np.exp(-t / 0.12) + 0.2 * ruido(k) * np.exp(-t / 0.012)))) * forca * 0.6


def aro(forca=1.0):
    k = int(0.07 * SR); t = np.arange(k) / SR
    return (np.sin(TAU * 1720 * t) + 0.6 * np.sin(TAU * 1080 * t)) * np.exp(-t / 0.010) * forca * 0.42


def ganza(forca=1.0):
    k = int(0.08 * SR); t = np.arange(k) / SR
    return filtro(ruido(k), "high", 5200) * np.minimum(t / 0.012, 1) * np.exp(-t / 0.024) * forca * 0.30


# ------------------------------------------------------------------ mesa
class Mesa:
    """Canais estéreo que se somam: cada canal tem ganho, lado, eco e sala próprios."""

    def __init__(self, dur):
        self.n = int(dur * SR); self.c = {}; self.cache = {}

    def canal(self, nome, ganho=1.0, lado=0.0, eco=0.0, sala=0.0, corte=None):
        self.c[nome] = {"b": np.zeros((self.n, 2)), "g": ganho, "l": lado, "e": eco, "s": sala, "corte": corte}

    def por(self, canal, t, som, *a, lado=None, **k):
        """Toca som(*a) no instante t (s). O mesmo som com os mesmos argumentos só é calculado uma vez."""
        ch = (som.__name__, repr(a), repr(sorted(k.items())))
        if ch not in self.cache: self.cache[ch] = som(*a, **k)
        y = self.cache[ch]; i = int(round(t * SR)); j = min(self.n, i + len(y))
        if i < 0 or j <= i: return
        l = self.c[canal]["l"] if lado is None else lado
        ang = (l + 1) * np.pi / 4
        self.c[canal]["b"][i:j, 0] += y[:j - i] * np.cos(ang) * 1.414
        self.c[canal]["b"][i:j, 1] += y[:j - i] * np.sin(ang) * 1.414

    def misturar(self, t_eco, volta=0.38, sala_s=1.1, telefone=()):
        seco = np.zeros((self.n, 2)); eco = np.zeros((self.n, 2)); sala = np.zeros((self.n, 2))
        for c in self.c.values():
            b = c["b"]
            if c["corte"]: b = np.stack([filtro(b[:, i], *c["corte"]) for i in (0, 1)], 1)
            b = b * c["g"]; seco += b; eco += b * c["e"]; sala += b * c["s"]
        if eco.any():
            d = int(t_eco * SR); f = np.zeros((self.n, 2)); x = eco[:, ::-1]; g = 1.0
            for v in range(1, 6):
                if d * v >= self.n: break
                f[d * v:] += x[:-d * v] * g; g *= volta; x = x[:, ::-1]
            seco += np.stack([filtro(f[:, i], "band", (250, 5200)) for i in (0, 1)], 1)
        if sala.any():
            k = int(sala_s * 2.2 * SR); t = np.arange(k) / SR
            ir = np.stack([filtro(ruido(k), "low", 5200) for _ in (0, 1)], 1) * np.exp(-t / (sala_s / 3.2))[:, None]
            ir[:int(0.012 * SR)] *= 0.1; ir /= np.sqrt((ir ** 2).sum(0))
            seco += np.stack([fftconvolve(sala[:, i], ir[:, i])[:self.n] for i in (0, 1)], 1)
        for a, b in telefone:       # trecho ouvido pelo telefone: 300 a 3400 Hz, mono
            i, j = int(a * SR), int(b * SR); m = seco[i:j].mean(1)
            m = np.tanh(2.2 * filtro(filtro(m, "high", 330, 3), "low", 3300, 4)) * 0.85
            r = np.minimum(1, np.minimum(np.arange(j - i), np.arange(j - i)[::-1]) / (0.012 * SR))[:, None]
            seco[i:j] = seco[i:j] * (1 - r) + np.stack([m, m], 1) * r
        return seco


def mestre(x, alvo_rms=-15.0, teto=0.92):
    """Corta o subgrave, segura os picos e deixa no volume pedido (RMS dos trechos cheios, em dB)."""
    x = np.stack([filtro(x[:, i], "high", 32) for i in (0, 1)], 1)
    q = int(0.4 * SR); m = np.sqrt((x[:len(x) // q * q] ** 2).mean(1).reshape(-1, q).mean(1)); cheio = np.percentile(m[m > 1e-4], 75)
    x = x * 10 ** (alvo_rms / 20) / cheio
    pico = np.abs(x).max(1); j = int(0.004 * SR)
    pico = np.maximum.reduceat(np.pad(pico, (0, -len(pico) % j)), np.arange(0, len(pico) + (-len(pico) % j), j))
    pico = np.maximum(pico, np.roll(pico, -1)); g = np.minimum(1.0, 0.80 / np.maximum(pico, 1e-6)); s = 1.0; sai = np.empty_like(g)
    for i, v in enumerate(g):
        s = min(v, s + (1 - s) * 0.035); sai[i] = s
    x = x * np.interp(np.arange(len(x)), (np.arange(len(sai)) + 0.5) * j, sai)[:, None]
    return np.tanh(x / teto * 1.05) * teto / np.tanh(1.05)


def pontas(x, entra=0.002, sai=0.02):
    a, b = int(entra * SR), int(sai * SR); x = x.copy(); f = np.linspace(0, 1, a); g = np.linspace(1, 0, b)
    x[:a] *= f if x.ndim == 1 else f[:, None]; x[-b:] *= g if x.ndim == 1 else g[:, None]
    return x
