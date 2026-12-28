"""sintese.py: biblioteca de síntese sonora da Fita 02 (numpy + scipy; ffmpeg grava o .ogg).

COMO CRIAR UM SOM NOVO
  1. Abra o arquivo de receitas do lugar (receitas_base.py, receitas_lugares1.py, ...) e escreva uma função:
         @receita("porta_nova", desc="porta de madeira batendo", pico=-1.5)
         def _():
             batida = bate("madeira_oca", f0=95, forca=1.0)            # corpo da folha
             trinco = bate("trinco", forca=.4)
             seco = junta((batida, 0.0), (trinco, 0.035))              # (som, instante em s, ganho)
             return na_sala(seco, "corredor", dist=3)                  # eco do lugar
  2. C:/Python312/python.exe tools/fita02/som/receitas.py porta_nova
     Grava assets/fita02/som/porta_nova.ogg (48 kHz, Vorbis q5), mede e atualiza medidas.json.
  3. C:/Python312/python.exe tools/fita02/som/conferir.py --folha saida.png porta_nova      (espectrograma)

REGRAS DA CASA
  - Todo som é um vetor float64: (n,) mono ou (n, 2) estéreo, a 48 kHz. Durações em segundos, frequências em Hz.
  - O sorteio vem de `semear(nome)`, chamado pelo receitas.py: a mesma receita dá sempre o mesmo arquivo.
  - receita(...): canais=1 (padrão) ou 2; laco=True para som que repete; lufs=-24 nivela por volume percebido
    (ambiência, voz, música); sem lufs, nivela pelo `pico` (dBFS): -1.5 no efeito forte, -3 no curto.
  - LAÇO PERFEITO sem crossfade: ruido(), lento(), vento(), ruido_vivo() e zumbido() já nascem periódicos na duração
    pedida. Filtre com circ=True, some eventos com Cena(dur) (o rabo dá a volta e cai no começo) e afine tons
    contínuos com fecha(f, dur). laca(x, s) faz o crossfade quando a fonte não é periódica.

O QUE TEM AQUI (procure pelo nome)
  sorteio      semear u g logu um_de
  tempo        am tempo db pontos ad arco lento fecha fase
  montagem     poe junta normal rms1 bordas estereo laca Cena
  ruído        ruido ruido_vivo faixa_movel
  filtros      pb pa pf molda pico_eq varre            (circ=True em laço)
  modal        modos modal pulso bate MATERIAIS quica  (metal, madeira, vidro, pedra, plástico...)
  atrito       atrito rola                             (rangido, arrasto, coisa rolando)
  partículas   estalos                                 (areia, papel, chuva, folha, celofane, cascalho)
  água         bolha bolhas gota respingo
  ar           vento rajadas uivo
  máquina      zumbido reator motor
  cordas       corda                                   (Karplus-Strong)
  instrumentos amostra piano caixinha tubo_orgao vibrafone cordas_amostra   (VSCO 2 CE, CC0, se a pasta existir)
  canção       cancao("dorme"|"chama", "direita"|"esquerda") hz
  espaço       ri_sala ri_tubo SALAS na_sala conv longe
  meio         velocidade fita telefone alto_falante satura limita
  medida       lufs pico_real medir gravar
  voz          está em voz.py: fala tagarela cantarola sussurra grita risada respira burburinho
"""
import functools
import json
import math
import os
import subprocess
import zlib

import numpy as np
import soundfile as sf
from scipy import signal as sg
from scipy.fft import irfft, next_fast_len, rfft
from scipy.ndimage import gaussian_filter1d, minimum_filter1d, uniform_filter1d

SR = 48000
AQUI = os.path.dirname(os.path.abspath(__file__))
RAIZ = os.path.dirname(os.path.dirname(os.path.dirname(AQUI)))
SAIDA = os.path.join(RAIZ, "assets", "fita02", "som")
VSCO = os.path.join(RAIZ, "assets_sourced", "vsco2ce")
CANCAO = os.path.join(RAIZ, "data", "fita02", "cancao.json")
FFMPEG = "ffmpeg"
C = 343.0  # velocidade do som

# ===================================================================== sorteio
_g = np.random.default_rng(0)


def semear(chave):
    """Reinicia o sorteio a partir de um nome. O receitas.py chama antes de cada som."""
    global _g
    _g = np.random.default_rng(zlib.crc32(str(chave).encode("utf-8")))


def rng():
    return _g


def u(a=0.0, b=1.0, n=None):
    """uniforme entre a e b"""
    return _g.uniform(a, b, n)


def g(dp=1.0, n=None):
    """normal com desvio dp"""
    return _g.normal(0.0, dp, n)


def logu(a, b, n=None):
    """sorteio uniforme na escala logarítmica (bom para frequência e tempo)"""
    return np.exp(_g.uniform(math.log(a), math.log(b), n))


def um_de(seq):
    return seq[int(_g.integers(len(seq)))]


# ===================================================================== tempo e curvas
def am(s):
    """segundos -> amostras"""
    return max(1, int(round(s * SR)))


def tempo(dur):
    return np.arange(am(dur)) / SR


def db(v):
    """dB -> ganho"""
    return 10.0 ** (np.asarray(v, float) / 20.0)


def pontos(ps, dur=None, suave=True):
    """curva por pontos [(t, v), ...]; suave=True liga com cosseno, False com reta"""
    ts = np.array([p[0] for p in ps], float)
    vs = np.array([p[1] for p in ps], float)
    t = tempo(dur if dur else ts[-1])
    if not suave or len(ts) < 2:
        return np.interp(t, ts, vs)
    k = np.clip(np.searchsorted(ts, t, "right") - 1, 0, len(ts) - 2)
    w = np.clip((t - ts[k]) / np.maximum(ts[k + 1] - ts[k], 1e-9), 0, 1)
    w = 0.5 - 0.5 * np.cos(np.pi * w)
    return vs[k] * (1 - w) + vs[k + 1] * w


def ad(dur, a=0.002, d=0.2):
    """ataque em `a` s e queda exponencial; `d` = tempo para cair 60 dB"""
    t = tempo(dur)
    return np.minimum(1.0, t / max(a, 1e-5)) * np.exp(-6.91 * np.maximum(t - a, 0) / max(d, 1e-4))


def arco(dur, forma=1.0, pico=0.5):
    """sobe e desce sem quina (0..1..0); pico = onde fica o topo"""
    t = np.arange(am(dur)) / am(dur)
    x = np.where(t < pico, t / pico, (1 - t) / (1 - pico))
    return (0.5 - 0.5 * np.cos(np.pi * np.clip(x, 0, 1))) ** forma


def lento(dur, taxa=0.2, lo=0.0, hi=1.0, curva=1.0):
    """curva aleatória lenta entre lo e hi, periódica em `dur` (fecha no laço). taxa = Hz mais rápido;
    curva > 1 passa mais tempo perto de lo"""
    n = am(dur)
    K = max(1, int(round(taxa * dur)))
    m = max(64, K * 24)
    X = np.zeros(m // 2 + 1, complex)
    k = np.arange(1, K + 1)
    X[k] = (g(1, K) + 1j * g(1, K)) / k ** 0.25
    y = irfft(X, m)
    y = (np.argsort(np.argsort(y)) + 0.5) / m
    y = gaussian_filter1d(y, 3, mode="wrap") ** curva
    y = np.interp(np.arange(n) * (m / n), np.arange(m + 1), np.append(y, y[0]))
    return lo + (hi - lo) * y


def fecha(f, dur):
    """frequência mais próxima que dá um número inteiro de ciclos em `dur`"""
    return max(1, round(f * dur)) / dur


def fase(f, dur=None, circ=False):
    """integra a frequência (número ou curva) em fase; circ=True acerta para fechar no laço"""
    if np.isscalar(f):
        f = np.full(am(dur), float(f))
    ph = np.cumsum(f) / SR
    if circ:
        ph = ph * (max(1.0, round(ph[-1])) / ph[-1])
    return 2 * np.pi * ph


# ===================================================================== montagem
def poe(base, x, em=0.0, ganho=1.0, laco=False):
    """soma x em base a partir do instante `em` (s). laco=True dá a volta no fim"""
    i, n = int(round(em * SR)), len(base)
    if base.ndim == 2 and x.ndim == 1:
        x = x[:, None]
    if base.ndim == 1 and x.ndim == 2:
        x = x.mean(1)
    if laco:
        i %= n
        while len(x):
            k = min(n - i, len(x))
            base[i:i + k] += x[:k] * ganho
            x = x[k:]
            i = 0
        return base
    if i < 0:
        x, i = x[-i:], 0
    k = min(n - i, len(x))
    if k > 0:
        base[i:i + k] += x[:k] * ganho
    return base


def junta(*partes, dur=None):
    """soma pedaços: cada parte é (som, instante_s[, ganho])"""
    fim = max(int(round(p[1] * SR)) + len(p[0]) for p in partes)
    n = am(dur) if dur else fim
    y = np.zeros((n, 2)) if any(p[0].ndim == 2 for p in partes) else np.zeros(n)
    for p in partes:
        poe(y, p[0], p[1], p[2] if len(p) > 2 else 1.0)
    return y


def normal(x, pico=1.0):
    return x * (pico / (np.abs(x).max() + 1e-12))


def rms1(x, v=1.0):
    return x * (v / (np.sqrt(np.mean(np.square(x))) + 1e-12))


def bordas(x, entra=0.001, sai=0.012):
    """fade de cosseno no começo e no fim"""
    y = np.array(x, float)
    for s, fim in ((entra, False), (sai, True)):
        k = min(am(s), len(y) // 2)
        if s <= 0 or k < 2:
            continue
        r = 0.5 - 0.5 * np.cos(np.pi * (np.arange(k) + 0.5) / k)
        r = r if y.ndim == 1 else r[:, None]
        if fim:
            y[-k:] *= r[::-1]
        else:
            y[:k] *= r
    return y


def ajusta(x, dur):
    """corta ou completa com silêncio"""
    n = am(dur)
    if len(x) >= n:
        return x[:n]
    return np.concatenate([x, np.zeros((n - len(x),) + x.shape[1:])])


def estereo(x, pan=0.0):
    """mono -> estéreo: diferença de nível, de tempo e sombra da cabeça. pan de -1 (esq.) a 1 (dir.)"""
    if x.ndim == 2:
        return x
    if abs(pan) < 0.01:
        return np.stack([x, x], 1) * 0.7071
    a = (np.clip(pan, -1, 1) + 1) * np.pi / 4
    longe_ = x * (math.cos(a) if pan > 0 else math.sin(a))
    perto = x * (math.sin(a) if pan > 0 else math.cos(a))
    k = int(abs(pan) * 0.0006 * SR)
    if k:
        longe_ = np.concatenate([np.zeros(k), longe_[:-k]])
    longe_ = (1 - 0.6 * abs(pan)) * longe_ + 0.6 * abs(pan) * sg.lfilter([0.18], [1, -0.82], longe_)
    return np.stack([longe_, perto] if pan > 0 else [perto, longe_], 1)


def laca(x, s=0.5):
    """laço por crossfade de potência constante: o rabo entra no começo. Devolve len(x) - s segundos"""
    k = am(s)
    w = (np.arange(k) + 0.5) / k * np.pi / 2
    a, b = np.sin(w), np.cos(w)
    if x.ndim == 2:
        a, b = a[:, None], b[:, None]
    y = np.array(x[:-k], float)
    y[:k] = y[:k] * a + x[-k:] * b
    return y


# ===================================================================== ruído
def ruido(dur, queda=0.0, lo=None, hi=None):
    """ruído periódico em `dur`, RMS 1. queda em dB/oitava: 0 branco, -3 rosa, -6 marrom. lo/hi = banda suave"""
    n = am(dur)
    f = np.fft.rfftfreq(n, 1 / SR)
    X = g(1, len(f)) + 1j * g(1, len(f))
    if queda:
        X *= (np.maximum(f, 15.0) / 1000.0) ** (queda / 6.0206)
    if lo:
        X *= 1 / np.sqrt(1 + (lo / np.maximum(f, 0.01)) ** 6)
    if hi:
        X *= 1 / np.sqrt(1 + (f / hi) ** 6)
    X[0] = 0
    return rms1(irfft(X, n))


def ruido_vivo(dur, faixas, canais=2, junto=0.25):
    """ruído partido em faixas que respiram separadas. faixas = [(centro Hz, dB, curva ou None), ...] em ordem.
    Cada curva (vetor de `dur`) multiplica a sua faixa. Periódico. junto = semelhança entre esq. e dir."""
    n = am(dur)
    f = np.fft.rfftfreq(n, 1 / SR)
    lf = np.log2(np.maximum(f, 1.0))
    c = np.array([math.log2(b[0]) for b in faixas])
    y = np.zeros((n, canais)) if canais == 2 else np.zeros(n)
    comum = g(1, len(f)) + 1j * g(1, len(f))
    lados = [g(1, len(f)) + 1j * g(1, len(f)) for _ in range(canais)] if canais == 2 else [comum]
    for i, (fc, nivel, env) in enumerate(faixas):
        esq = c[i - 1] if i else c[0] - 1.0
        dir_ = c[i + 1] if i + 1 < len(c) else c[-1] + 1.0
        d = np.where(lf < c[i], (c[i] - lf) / (c[i] - esq), (lf - c[i]) / (dir_ - c[i]))
        w = np.where(d < 1, np.cos(np.pi / 2 * np.minimum(d, 1)), 0.0)
        w[0] = 0
        r = 0.92 if fc < 160 else junto
        for k in range(canais):
            X = lados[k] if canais == 1 else r * comum + math.sqrt(1 - r * r) * lados[k]
            b = rms1(irfft(X * w, n), db(nivel))
            if env is not None:
                b = b * env
            if canais == 2:
                y[:, k] += b
            else:
                y += b
    return y


def faixa_movel(dur, f, larg, circ=True):
    """faixa estreita de ruído que anda pela frequência f (curva ou número), largura `larg` Hz. RMS 1.
    É o assobio do vento, o ar num cano, o chiado que varre."""
    n = am(dur)
    fr = np.fft.fftfreq(n, 1 / SR)
    X = (g(1, n) + 1j * g(1, n)) * np.exp(-0.5 * (fr / (larg / 2.0)) ** 2)
    base = np.fft.ifft(X)
    return rms1(np.real(base * np.exp(1j * fase(f, dur, circ))))


# ===================================================================== filtros
def _aplica(sos, x, circ):
    if not circ:
        return sg.sosfilt(sos, x, axis=0)
    n = len(x)
    H = sg.sosfreqz(sos, worN=2 * np.pi * np.fft.rfftfreq(n))[1]
    return irfft(rfft(x, axis=0) * (H if x.ndim == 1 else H[:, None]), n, axis=0)


def pb(x, fc, ordem=2, circ=False):
    """passa-baixa"""
    return _aplica(sg.butter(ordem, min(fc, SR * 0.49), "low", fs=SR, output="sos"), x, circ)


def pa(x, fc, ordem=2, circ=False):
    """passa-alta"""
    return _aplica(sg.butter(ordem, fc, "high", fs=SR, output="sos"), x, circ)


def pf(x, lo, hi, ordem=2, circ=False):
    """passa-faixa"""
    return _aplica(sg.butter(ordem, [lo, min(hi, SR * 0.49)], "band", fs=SR, output="sos"), x, circ)


def pico_eq(x, f, ganho_db, q=1.0, circ=False):
    """sino de equalização (reforça ou corta em volta de f)"""
    A, w = 10 ** (ganho_db / 40), 2 * np.pi * f / SR
    al = math.sin(w) / (2 * q)
    b = np.array([1 + al * A, -2 * math.cos(w), 1 - al * A])
    a = np.array([1 + al / A, -2 * math.cos(w), 1 - al / A])
    return _aplica(np.concatenate([b / a[0], a / a[0]])[None], x, circ)


def molda(x, pts, circ=False):
    """equalização por desenho: pts = [(Hz, dB), ...], reta entre os pontos em escala log. Sem atraso de fase"""
    n = len(x)
    N = n if circ else next_fast_len(n + am(0.05))
    lf = np.log2(np.maximum(np.fft.rfftfreq(N, 1 / SR), 1.0))
    H = db(np.interp(lf, [math.log2(p[0]) for p in pts], [p[1] for p in pts]))
    return irfft(rfft(x, N, axis=0) * (H if x.ndim == 1 else H[:, None]), N, axis=0)[:n]


def varre(x, fc, tipo="low", q=0.9, bloco=64):
    """filtro que anda: fc é uma curva em Hz do tamanho de x. tipo low, high ou band"""
    y = np.empty_like(x)
    zi = np.zeros((1, 2))
    for i in range(0, len(x), bloco):
        w = 2 * np.pi * min(max(fc[min(i + bloco // 2, len(fc) - 1)], 20), SR * 0.45) / SR
        cs, al = math.cos(w), math.sin(w) / (2 * q)
        if tipo == "low":
            b = ((1 - cs) / 2, 1 - cs, (1 - cs) / 2)
        elif tipo == "high":
            b = ((1 + cs) / 2, -(1 + cs), (1 + cs) / 2)
        else:
            b = (al, 0, -al)
        a0 = 1 + al
        s = np.array([[b[0] / a0, b[1] / a0, b[2] / a0, 1, -2 * cs / a0, (1 - al) / a0]])
        y[i:i + bloco], zi = sg.sosfilt(s, x[i:i + bloco], zi=zi)
    return y


# ===================================================================== modal
def _proporcoes(tipo, n):
    k = np.arange(1, n + 1)
    if tipo == "barra":        # barra solta: xilofone, cano, chave
        return ((2 * k + 1) / 3.0) ** 2 * np.where(k == 1, 1.0, 0.992)
    if tipo == "lingua":       # lâmina presa numa ponta: pente de caixa de música
        return np.array([1, 6.267, 17.55, 34.39, 56.84, 84.9])[:n]
    if tipo == "membrana":
        r = np.array([1, 1.594, 2.136, 2.296, 2.653, 2.918, 3.156, 3.5, 3.6, 3.652, 4.06, 4.154, 4.602, 4.832, 4.904])
        return r[:n]
    if tipo == "sino":         # zumbido, prima, terça, quinta, nominal...
        r = np.array([0.5, 1, 1.183, 1.506, 2, 2.514, 2.662, 3.011, 4.166, 5.433, 6.796, 8.215, 9.6, 11.1, 12.7])
        return r[:n]
    if tipo == "taca":         # copo, prato, campânula
        return np.array([1, 2.32, 4.25, 6.63, 9.38, 12.22, 15.5, 19.0, 22.9])[:n]
    if tipo == "placa":        # placa retangular
        a = np.arange(1, 14)
        r = np.sort((a[:, None] ** 2 + (a[None, :] / 0.73) ** 2).ravel())
        return r[:n] / r[0]
    if tipo == "corda":
        return k * np.sqrt(1 + 0.0004 * k * k)
    if tipo == "tubo":
        return k.astype(float)
    if tipo == "tubo_fechado":
        return 2.0 * k - 1
    if tipo == "chapa":        # chapa fina: modos densos e irregulares
        return 1 + np.concatenate([[0], np.cumsum(_g.exponential(0.42, n - 1))])
    if tipo == "caixa":        # caixa de madeira, móvel, porta
        return 1 + np.concatenate([[0], np.cumsum(u(0.18, 0.75, n - 1))])
    if tipo == "bloco":        # pedra, tijolo, cerâmica maciça
        return 1 + np.concatenate([[0], np.cumsum(u(0.35, 1.0, n - 1))])
    raise ValueError(tipo)


def modos(tipo, f0, n=20, t1=0.5, p=0.6, queda=-1.5, abre=0.01, sorteio=0.6):
    """tabela de modos (k, 3) = Hz, T60 em s, ganho. t1 = T60 em 1 kHz; p = quanto o agudo morre antes;
    queda = dB/oitava das amplitudes; abre = desafinação; sorteio = quanto cada batida muda o desenho"""
    f = f0 * _proporcoes(tipo, n)
    f = f * (1 + g(abre, len(f)))
    t = np.minimum(t1 * (f / 1000.0) ** (-p), t1 * 6)
    a = db(queda * np.log2(np.maximum(f / f0, 0.25))) * (1 - sorteio * u(0, 1, len(f))) * _g.choice([-1, 1], len(f))
    m = np.stack([f, t, a], 1)
    return m[(f > 18) & (f < SR * 0.46)]


def modal(exc, m):
    """excitação -> banco de ressoadores"""
    y = np.zeros(len(exc))
    for f, t, a in m:
        w, r = 2 * np.pi * f / SR, 10 ** (-3.0 / (t * SR))
        y += sg.lfilter([a * math.sin(w)], [1, -2 * r * math.cos(w), r * r], exc)
    return y


def pulso(ms):
    """toque: força do contato que dura `ms` milissegundos (curto = duro = agudo)"""
    k = max(2, int(ms * SR / 1000))
    w = np.hanning(k + 2)[1:-1]
    return w / w.sum()


# nome: (tipo de modos, f0, n, T60 em 1 kHz, p, queda dB/oit, contato ms, chiado do contato, duração)
MATERIAIS = {
    "aco_barra": ("barra", 420, 9, 1.8, 0.45, -1.0, 0.16, 0.10, 2.2),
    "cano": ("barra", 310, 10, 0.9, 0.5, -1.5, 0.25, 0.12, 1.4),
    "chapa": ("chapa", 95, 46, 0.55, 0.35, -1.2, 0.45, 0.18, 1.3),
    "chapa_fina": ("chapa", 210, 46, 0.30, 0.30, -0.6, 0.22, 0.25, 0.8),
    "ferro_fundido": ("bloco", 380, 18, 0.32, 0.4, -1.5, 0.25, 0.15, 0.7),
    "trinco": ("bloco", 1450, 14, 0.09, 0.4, -1.0, 0.10, 0.35, 0.22),
    "moeda": ("taca", 3900, 6, 0.45, 0.35, -1.0, 0.05, 0.08, 0.6),
    "latao": ("taca", 1250, 8, 1.6, 0.6, -1.5, 0.14, 0.06, 2.0),
    "madeira_oca": ("caixa", 92, 26, 0.10, 0.75, -3.0, 1.3, 0.16, 0.5),
    "madeira": ("caixa", 240, 22, 0.075, 0.7, -2.5, 0.6, 0.18, 0.35),
    "tabua": ("caixa", 118, 24, 0.13, 0.65, -2.5, 0.9, 0.15, 0.6),
    "mdf": ("caixa", 160, 20, 0.05, 0.8, -3.5, 0.9, 0.2, 0.3),
    "plastico": ("caixa", 520, 18, 0.045, 0.55, -1.5, 0.35, 0.25, 0.2),
    "plastico_oco": ("caixa", 165, 22, 0.085, 0.6, -2.5, 0.8, 0.15, 0.4),
    "vidro": ("taca", 1500, 9, 0.55, 0.5, -1.0, 0.09, 0.08, 0.9),
    "ceramica": ("taca", 980, 9, 0.22, 0.45, -1.5, 0.15, 0.12, 0.5),
    "porcelana": ("taca", 1700, 9, 0.35, 0.45, -1.2, 0.10, 0.08, 0.6),
    "pedra": ("bloco", 520, 16, 0.045, 0.45, -1.5, 0.25, 0.35, 0.25),
    "bloco_pedra": ("bloco", 105, 18, 0.12, 0.6, -2.5, 1.2, 0.3, 0.6),
    "concreto": ("bloco", 140, 14, 0.035, 0.6, -3.0, 1.0, 0.35, 0.25),
    "borracha": ("caixa", 70, 12, 0.03, 0.8, -5.0, 4.0, 0.12, 0.3),
    "corpo_mole": ("caixa", 48, 10, 0.03, 0.9, -7.0, 9.0, 0.06, 0.35),
    "papelao": ("caixa", 130, 16, 0.03, 0.7, -3.5, 1.6, 0.3, 0.25),
}


def bate(material, f0=None, forca=1.0, dur=None, duro=1.0, t60=1.0, abre=0.015, sorteio=0.6, queda=None):
    """uma batida no material (ver MATERIAIS). f0 = tamanho do objeto (grande = grave), duro = dureza do que bate,
    t60 = multiplica o tempo de soar. Pico = forca"""
    tipo, f, n, t1, p, qd, cont, chi, d = MATERIAIS[material]
    m = modos(tipo, f0 or f, n, t1 * t60, p, qd if queda is None else queda, abre, sorteio)
    N = am(dur or d * max(1.0, t60 ** 0.7))
    exc = np.zeros(N)
    k = pulso(cont / duro)
    exc[:len(k)] += k[:N]
    kn = min(N, max(8, len(k) * 3))
    exc[:kn] += g(chi, kn) * np.exp(-np.arange(kn) / (kn / 4)) / len(k) * 1.2
    return bordas(normal(modal(exc, m), forca), 0, 0.02)


def quica(faz, t0=0.0, intervalo=0.22, perda=0.62, n=8, queda=0.6):
    """objeto que cai e quica: `faz(forca)` devolve uma batida; os intervalos encurtam por `perda`"""
    ps, t, f = [], t0, 1.0
    for _ in range(n):
        ps.append((faz(f), t, f))
        t += intervalo
        intervalo *= perda * u(0.92, 1.08)
        f *= queda * u(0.85, 1.1)
        if intervalo < 0.012:
            break
    return junta(*ps)


# ===================================================================== atrito e rolamento
def atrito(dur, taxa, corpo, irregular=0.12, forca=None, toque_ms=0.2, sopro=0.0, peso=0.35):
    """prende-e-solta: `taxa` solavancos por segundo (curva ou número) batendo num corpo modal.
    20-60/s = madeira que estala; 80-400/s = rangido; 600+ = guincho. irregular = quão falho"""
    n = am(dur)
    tx = np.full(n, float(taxa)) if np.isscalar(taxa) else np.asarray(taxa)
    fo = np.ones(n) if forca is None else forca
    exc = np.zeros(n + 1)
    t = u(0, 0.01)
    while t < dur - 0.001:
        i = min(int(t * SR), n - 1)
        r = tx[i]
        if r < 1:
            t += 0.004
            continue
        x = t * SR
        a = fo[i] * math.exp(g(peso))
        exc[int(x)] += a * (1 - x % 1)
        exc[min(int(x) + 1, n)] += a * (x % 1)
        t += max(0.25, 1 + g(irregular)) / r
    exc = np.convolve(exc[:n], pulso(toque_ms))[:n]
    if sopro:
        exc = exc + ruido(dur, 0) * sopro * fo * np.std(exc) * 3
    return normal(modal(exc, corpo))


def rola(dur, vel, corpo, volta_hz=3.0, aspero=0.5, grave=80, agudo=900, solavancos=2.0):
    """coisa rolando: ruído de contato que clareia com a velocidade (curva 0..1), marca da volta e solavancos"""
    n = am(dur)
    v = np.full(n, float(vel)) if np.isscalar(vel) else np.asarray(vel)
    r = pa(varre(ruido(dur, -2), grave + (agudo - grave) * v ** 1.3, "low", 0.7), 25)
    giro = np.cumsum(volta_hz * v) / SR * 2 * np.pi
    mar = 1 + aspero * (0.6 * np.sin(giro) + 0.3 * np.sin(2 * giro + 1.1) + 0.2 * np.sin(3 * giro + 2))
    exc = rms1(r) * mar * v
    p = np.where(u(0, 1, n) < solavancos * v / SR)[0]
    if len(p):
        e = np.zeros(n)
        e[p] = np.exp(g(0.6, len(p))) * v[p] * 6
        exc = exc + np.convolve(e, pulso(1.5) * 30)[:n]
    return normal(modal(exc * 0.02, corpo) + 0.0 * exc)


# ===================================================================== partículas
def _sorteia_pos(N, n, env):
    if env is None:
        return _g.integers(0, n, N)
    c = np.cumsum(np.maximum(env, 0))
    return np.minimum(np.searchsorted(c, u(0, c[-1], N)), n - 1)


def estalos(dur, taxa, lo=1500, hi=9000, t60=(0.002, 0.012), classes=18, peso=1.0, env=None, circ=False):
    """nuvem de estalinhos (areia, papel, folha, chuva, celofane...). taxa por segundo; cada classe tem a sua
    frequência entre lo e hi e o seu T60; peso = quanto os fortes se destacam; env = densidade no tempo. RMS 1"""
    n = am(dur)
    ex = am(max(t60) * 1.3)
    y = np.zeros(n + ex)
    for _ in range(classes):
        N = _g.poisson(taxa * dur / classes)
        if not N:
            continue
        e = np.bincount(_sorteia_pos(N, n, env), np.exp(g(peso, N)) * _g.choice([-1.0, 1.0], N), n + ex)
        y += modal(e, [(logu(lo, hi), logu(*t60), 1.0)])
    if circ:
        y[:ex] += y[n:]
    return rms1(y[:n])


# ===================================================================== água
def bolha(raio_mm, subida=0.1, dur=None):
    """uma bolha (ressonância de Minnaert): grande = grave. subida > 0 = o 'plic' que sobe"""
    r = raio_mm / 1000.0
    f0, d = 3.26 / r, 0.13 / r + 0.0072 * r ** -1.5
    t = tempo(dur or min(7.0 / d, 0.7))
    k = min(len(t), am(0.0008))
    y = np.sin(2 * np.pi * f0 * (t + subida * d * t * t / 2)) * np.exp(-d * t)
    y[:k] *= np.linspace(0, 1, k)
    return y


def bolhas(dur, taxa, raio=(0.6, 6.0), subida=(0.0, 0.25), env=None, circ=False, lei=1.3):
    """água corrente, fervura, gorgolejo: muitas bolhas. taxa por segundo; lei = peso do tamanho no volume. RMS 1"""
    n = am(dur)
    y = np.zeros(n)
    N = _g.poisson(taxa * dur)
    for i in _sorteia_pos(N, n, env):
        r = logu(*raio)
        poe(y, bolha(r, u(*subida)), i / SR, (r / raio[1]) ** lei * math.exp(g(0.5)), laco=circ)
    return rms1(y)


def gota(raio_mm=2.0, forca=1.0):
    """gota caindo em água: estalo do impacto e, logo depois, a bolha presa"""
    im = pf(g(1, am(0.012)), 1800, 9000) * ad(0.012, 0.0004, 0.006)
    b = bolha(raio_mm, u(0.12, 0.35))
    return junta((normal(im), 0, 0.22), (normal(b), u(0.012, 0.03), 1.0)) * forca


def respingo(dur=0.6, tamanho=1.0, espirro=1.0):
    """corpo batendo na água: tapa, cavidade que fecha, nuvem de bolhas e pingos voltando. tamanho 0.2 a 3"""
    tapa = pf(ruido(0.12, -2), 180, 5200) * ad(0.12, 0.002, 0.07 * tamanho ** 0.4)
    cav = bolha(9 * tamanho ** 0.5, u(0.15, 0.4), 0.3) if tamanho > 0.15 else np.zeros(10)
    n = am(dur)
    e = np.exp(-tempo(dur) * 5 / dur)
    nuvem = bolhas(dur, 260 * tamanho, (0.7, 5.5 * tamanho ** 0.3), (0, 0.3), env=e) * np.exp(-tempo(dur) * 4.5 / dur)
    chuva = estalos(dur, 700 * espirro, 2200, 11000, (0.001, 0.006), env=arco(dur, 1, 0.25)) * np.exp(-tempo(dur) * 4 / dur)
    y = np.zeros(n)
    poe(y, normal(tapa), 0, 0.8)
    poe(y, normal(cav), 0.03 + 0.03 * tamanho, 0.55)
    return normal(y + nuvem * 0.18 + chuva * 0.07 * espirro)


# ===================================================================== ar
def rajadas(dur, taxa=0.12, minimo=0.12, curva=1.4):
    """força do vento no tempo (0..1), periódica"""
    return np.clip(lento(dur, taxa, minimo, 1.0, curva) * lento(dur, taxa * 5, 0.8, 1.0), 0, 1)


def vento(dur, r=None, corpo=0.0, agudo=1.0, canais=2):
    """vento: quanto mais forte a rajada, mais agudo o sopro. r = curva de rajadas(); corpo em dB no grave;
    agudo 0..1 = quanto de chiado. RMS perto de 1"""
    r = rajadas(dur) if r is None else r
    fs = [45, 90, 180, 360, 720, 1440, 2900, 5800, 11000]
    y = ruido_vivo(dur, [(f, (corpo if f < 130 else 0) - 4.2 * i, (0.1 + 0.9 * r) ** (0.7 + 0.28 * i) *
                          (1 if i < 5 else agudo)) for i, f in enumerate(fs)], canais, 0.2)
    return rms1(y)


def uivo(dur, r, f0=420, sobe=260, larg=26, limiar=0.35):
    """vento assobiando numa fresta: só aparece quando a rajada passa do limiar"""
    f = f0 + sobe * gaussian_filter1d(r, am(0.12), mode="wrap")
    y = faixa_movel(dur, f, larg) + 0.35 * faixa_movel(dur, f * 2.03, larg * 1.8)
    return y * np.clip((r - limiar) / (1 - limiar), 0, 1) ** 1.5


# ===================================================================== máquina e eletricidade
def zumbido(dur, f=60.0, harm=(1, 0.5, 0.35, 0.2, 0.12, 0.08), treme=0.03, circ=True):
    """soma de harmônicos da rede (60 Hz no Brasil) com leve deriva de volume. RMS 1"""
    f = fecha(f, dur) if circ else f
    t = tempo(dur)
    y = np.zeros(len(t))
    for k, a in enumerate(harm, 1):
        if a:
            y += a * np.sin(2 * np.pi * f * k * t + u(0, 6.28)) * (1 + treme * 8 * (lento(dur, 0.6) - 0.5))
    return rms1(y)


def reator(dur, f=120.0, brilho=(1200, 5200), falha=0.0, circ=True):
    """lâmpada fluorescente, néon, letreiro: um estalo de gás a cada meia onda da rede. RMS 1.
    falha 0..1 = tubo ruim, que pisca e engasga"""
    f = fecha(f, dur)
    n = am(dur)
    N = int(round(f * dur))
    pos = (np.arange(N) * n / N + g(1.1, N)).astype(int) % n
    a = 1 + g(0.10, N)
    if falha:
        a = a * np.where(lento(dur, 9, 0, 1)[pos] < falha, u(0, 0.25, N), 1.0)
    e = np.bincount(pos, a * np.where(np.arange(N) % 2, 1.0, 0.86), n)
    b = pf(e, brilho[0], brilho[1], 1, circ) * 1.0 + pf(e, 240, 900, 1, circ) * 0.7
    chi = ruido(dur, 0, 2500, 9000) * np.repeat(np.abs(a), int(np.ceil(n / N)))[:n]
    return rms1(rms1(b) + 0.10 * chi + 0.8 * zumbido(dur, f, (1, 0.5, 0.2, 0.1)))


def motor(dur, rot=29.0, pas=0, aspero=0.4, harm=14, queda=-3.5, vel=None, circ=True):
    """motor elétrico: harmônicos da rotação, 120 Hz do ímã, pás e rolamento. vel = curva de velocidade
    (liga/desliga; use circ=False). RMS 1"""
    n = am(dur)
    v = np.ones(n) if vel is None else vel
    base = fecha(rot, dur) if circ else rot
    osc = lento(dur, 1.5, 0.997, 1.003)
    ph = fase(np.maximum(base * v * osc, 0.01), circ=circ and vel is None)
    y = np.zeros(n)
    for k in range(1, harm + 1):
        y += db(queda * math.log2(k)) * u(0.5, 1) * np.sin(k * ph + u(0, 6.28)) * (1 + 0.15 * np.sin(ph + u(0, 6.28)))
    if pas:
        y += 0.8 * np.sin(pas * ph) + 0.35 * np.sin(2 * pas * ph + 1)
    y += 0.5 * np.sin(2 * np.pi * fecha(120, dur) * tempo(dur)) * v
    chi = pf(ruido(dur, -2), 500, 5000, 1, circ) * (0.6 + 0.4 * np.sin(ph)) * v
    return rms1(rms1(y * v) + aspero * chi)


# ===================================================================== cordas
def corda(f, dur=2.0, t60=2.0, brilho=0.5, onde=0.18, dedo=0.5):
    """corda dedilhada (Karplus-Strong). brilho 0..1, onde = ponto do toque, dedo = maciez do ataque"""
    D = SR / f
    N = max(2, int(D) - 1)
    g_ = 10 ** (-3.0 / (f * t60))
    s = 0.5 * (1 - brilho) * 0.55 + 0.01
    a = np.zeros(N + 2)
    a[0] = 1
    a[N - 1] -= g_ * s
    a[N] -= g_ * (1 - 2 * s)
    a[N + 1] -= g_ * s
    e = ruido(max(N, 8) / SR, 0)[:N]
    e = sg.lfilter([1 - dedo * 0.85], [1, -dedo * 0.85], e)
    e = e - np.roll(e, int(N * onde))
    x = np.zeros(am(dur * 1.02) + N)
    x[:N] = e * np.hanning(N) ** 0.3
    y = sg.lfilter([1], a, x)
    pos = np.arange(am(dur)) * (N / D)      # afina: o laço inteiro soa em SR/N
    return normal(np.interp(pos, np.arange(len(y)), y))


# ===================================================================== amostras reais (VSCO 2 CE, CC0)
@functools.lru_cache(maxsize=64)
def _le(nome):
    p = os.path.join(VSCO, nome + ".wav")
    if not os.path.exists(p):
        return None
    x, sr = sf.read(p, always_2d=True)
    if sr != SR:
        k = math.gcd(int(sr), int(SR))
        x = sg.resample_poly(x, int(SR) // k, int(sr) // k, axis=0)
    m = np.abs(x).max(1)
    i = max(0, int(np.argmax(m > m.max() * 0.02)) - 60)
    return x[i:]


def amostra(nome, passo=0.0, dur=None, mono=True, corte=0.05):
    """toca um arquivo de assets_sourced/vsco2ce (sem extensão), `passo` semitons acima. None se não existir"""
    x = _le(nome)
    if x is None:
        return None
    x = x.mean(1) if mono else x
    if passo:
        x = velocidade(x, 2 ** (passo / 12))
    if dur:
        x = ajusta(x, dur)
    return bordas(normal(x), 0, corte)


def hz(m):
    """nota ('Bb4', 'C#5') ou número MIDI -> Hz"""
    return 440.0 * 2 ** ((midi(m) - 69) / 12)


def midi(m):
    if not isinstance(m, str):
        return m
    i = 2 if len(m) > 2 and m[1] in "#b" else 1
    return {"C": 0, "D": 2, "E": 4, "F": 5, "G": 7, "A": 9, "B": 11}[m[0]] + {"#": 1, "b": -1}.get(m[1:i], 0) + 12 * (int(m[i:]) + 1)


def cancao(nome="dorme", mao="direita", bpm=None):
    """notas da canção que costura o jogo: [(início s, duração s, midi), ...] lidas de data/fita02/cancao.json"""
    d = json.load(open(CANCAO, encoding="utf-8"))[nome]
    b = 60.0 / (bpm or d["bpm"])
    return [(i * b, k * b, midi(n)) for i, k, n in d[mao]]


_PIANO = {1: [6, 8, 10, 12, 14, 16, 18, 20, 22, 24, 26, 28, 32, 34, 36], 2: [6, 8, 12, 14, 16, 18, 20, 22, 24, 26, 28, 30, 32, 34]}


def piano(nota, dur=1.0, forca=0.6, solta=0.25):
    """piano real (VSCO) na nota; dur = tecla presa; solta = abafador. Cai para corda sintética sem as amostras"""
    m = midi(nota)
    cam = 2
    i = min(_PIANO[cam], key=lambda k: abs(21 + 2 * k - m))
    x = amostra("Keys__Upright_Piano__Player_dyn%d_rr1_%03d" % (cam, i), m - (21 + 2 * i), dur + solta + 0.3)
    if x is None:
        x = corda(hz(m), dur + solta + 0.3, 4 * (220 / hz(m)) ** 0.5, 0.6, 0.12, 0.3)
    x = pb(x, 900 + 7500 * forca ** 1.5, 1)
    e = np.ones(len(x))
    k = am(dur)
    e[k:] = np.exp(-np.arange(len(x) - k) / SR * 6.91 / solta)
    return bordas(normal(x * e), 0, 0.03) * forca


def caixinha(nota, forca=0.7, dur=2.4, gasta=0.0):
    """dente de caixa de música: lâmina de aço presa numa ponta, pino soltando e a madeira da caixa.
    gasta 0..1 = desafina e zumbe"""
    f = hz(nota) * 2 ** (g(0.03 + 0.25 * gasta) / 12)
    t = 1.9 * (600 / f) ** 0.45
    m = np.array([[f, t, 1.0], [f * 1.0011, t * 0.8, 0.45], [f * 2.0, t * 0.3, 0.07], [f * 6.27, 0.16, 0.20], [f * 17.4, 0.05, 0.10]])
    exc = np.zeros(am(dur))
    k = pulso(0.22)
    exc[:len(k)] = k
    y = normal(modal(exc, m[m[:, 0] < 21000]))
    pino = pf(g(1, am(0.012)), 2500, 11000) * ad(0.012, 0.0003, 0.007)
    cx = bate("madeira", f0=u(330, 380), forca=1, dur=0.12)
    y = y + junta((normal(pino), 0, 0.10), (cx, 0.0004, 0.10), dur=dur)
    if gasta:
        z = np.tanh(3 * y) - y
        y = y + gasta * 0.12 * pa(z, 1800) * np.exp(-tempo(dur) * 5)
    return bordas(y, 0.0003, 0.05) * forca


def tubo_orgao(nota, dur, registro="flauta", treme=0.0):
    """tubo de realejo: sopro no ataque, ar no corpo. registro flauta | principal | palheta"""
    f = hz(nota) * 2 ** (g(0.035) / 12)
    hs = {"flauta": (1, 0.10, 0.22, 0.03, 0.07, 0.01), "principal": (1, 0.62, 0.36, 0.2, 0.13, 0.08, 0.05, 0.03),
          "palheta": (0.7, 0.8, 1, 0.8, 0.7, 0.5, 0.42, 0.3, 0.25, 0.2, 0.15, 0.1)}[registro]
    D = dur + 0.12
    t = tempo(D)
    fr = f * (1 + treme * 0.004 * np.sin(2 * np.pi * 6.1 * t + u(0, 6)) - 0.012 * np.exp(-t / 0.018))
    ph = fase(fr)
    e = np.minimum(1, t / 0.035) ** 0.7 * np.where(t < dur, 1, np.exp(-(t - dur) / 0.022))
    y = sum(a * np.sin((k + 1) * ph + u(0, 6)) * (1 - np.exp(-t / (0.012 + 0.006 * k))) for k, a in enumerate(hs) if f * (k + 1) < 18000)
    ar = pf(ruido(D, -1), f * 1.4, min(f * 7, 15000), 1)
    y = y * (1 + treme * 0.12 * np.sin(2 * np.pi * 6.1 * t)) + ar * (0.05 + 0.55 * np.exp(-t / 0.028))
    return bordas(y * e, 0.001, 0.01) * 0.5


def vibrafone(nota, forca=0.6, dur=3.0, gira=5.2):
    """lâmina de alumínio com tubo e ventilador girando (o tremolo de música de elevador)"""
    f = hz(nota)
    m = np.array([[f, 3.8 * (400 / f) ** 0.5, 1], [f * 3.98, 0.9, 0.16 * forca], [f * 10.2, 0.16, 0.10 * forca]])
    exc = np.zeros(am(dur))
    k = pulso(0.9 - 0.4 * forca)
    exc[:len(k)] = k
    y = normal(modal(exc, m[m[:, 0] < 20000]))
    y *= 1 - 0.32 * (0.5 + 0.5 * np.sin(2 * np.pi * gira * tempo(dur) + u(0, 6)))
    return bordas(y, 0.0004, 0.08) * forca


_CORDAS = {"cello_trem": ("Strings__Cello_Section__trem__trem_%s_v1_1", {"E1": 40, "D2": 50, "A2": 57, "C3": 60, "E3": 64}),
           "cello": ("Strings__Cello_Section__susvib__susvib_%s_v1_1", {"B1": 47, "D2": 50, "F2": 53, "A2": 57, "C3": 60, "E3": 64, "G3": 67, "B3": 71, "D4": 74}),
           "cello_spic": ("Strings__Cello_Section__spic__spic_%s_v2_RR1", {"B1": 47, "D2": 50, "F2": 53, "A2": 57, "C3": 60, "E3": 64}),
           "viola_trem": ("Strings__Viola_Section__trem__Violas_trem_%s_v1_rr1", {"B2": 59, "D3": 62, "F3": 65, "A3": 69, "C4": 72, "E4": 76, "G4": 79, "B4": 83}),
           "violino": ("Strings__Violin_Section__susVib__VlnEns_susVib_%s_v1", {"E4": 76, "G4": 79, "B4": 83, "D5": 86}),
           "violino_spic": ("Strings__Violin_Section__Spic__VlnEns_Spic_%s_v2_rr1", {"C4": 72, "E4": 76, "G4": 79, "B4": 83, "D5": 86}),
           "baixo": ("Strings__Solo_Contrabass__SusNV__BKCtbss_SusNV_%s_v1_rr1", {"C1": 36, "D1": 38, "E1": 40, "F#1": 42, "G#1": 44, "A1": 45, "C#2": 49}),
           "baixo_pizz": ("Strings__Solo_Contrabass__Pizz__BKCtbss_Pizz_%s_v1_rr1", {"D1": 38, "G#2": 56, "B2": 59, "C#2": 49, "E2": 52})}


def cordas_amostra(naipe, nota, dur=None, mono=True):
    """naipe real de cordas (chaves de _CORDAS) na nota pedida; None se as amostras não estiverem na máquina"""
    molde, mapa = _CORDAS[naipe]
    m = midi(nota)
    k = min(mapa, key=lambda z: abs(mapa[z] - m))
    return amostra(molde % k, m - mapa[k], dur, mono)


# ===================================================================== espaço
_FB = np.array([125, 250, 500, 1000, 2000, 4000, 8000, 16000.0])
_AR = np.array([0.0004, 0.001, 0.002, 0.005, 0.009, 0.029, 0.105, 0.35])   # dB por metro de ar
_FORMA = {"duro": (1.1, 1.1, 1.05, 1, 0.9, 0.7, 0.45, 0.25), "macio": (1.8, 1.45, 1.15, 1, 0.85, 0.7, 0.5, 0.35),
          "metal": (0.8, 0.95, 1.05, 1, 0.95, 0.8, 0.5, 0.3)}
# nome: ((comprimento, largura, altura) em m, T60 em 1 kHz, jeito das paredes)
SALAS = {
    "patio": ((60, 50, 16), 3.4, "duro"), "galpao": ((76, 72, 18), 3.8, "metal"), "piscina": ((62, 32, 14), 5.2, "duro"),
    "azulejo": ((24, 14, 4), 2.6, "duro"), "banheiro": ((4, 3, 2.8), 0.9, "duro"), "corredor": ((40, 4, 3.4), 1.5, "duro"),
    "fliperama": ((56, 42, 8), 1.1, "macio"), "boliche": ((44, 30, 6), 1.2, "macio"), "carrossel": ((30, 30, 14), 1.9, "metal"),
    "rua": ((140, 60, 40), 2.6, "duro"), "escola": ((76, 5, 4), 2.2, "duro"), "sala_aula": ((12, 10, 4), 0.95, "duro"),
    "teatro": ((36, 40, 16), 1.7, "macio"), "torre": ((9, 9, 22), 3.0, "duro"), "atrio": ((64, 40, 28), 4.2, "duro"),
    "loja": ((34, 26, 6), 0.9, "macio"), "servico": ((80, 3, 3), 1.7, "duro"), "garagem": ((90, 60, 4), 2.8, "duro"),
    "cupula": ((120, 90, 30), 4.5, "duro"), "hotel": ((60, 3, 3), 0.40, "macio"), "saguao": ((44, 32, 12), 2.0, "macio"),
    "bar": ((26, 20, 6), 1.0, "macio"), "obra": ((80, 46, 4.2), 1.8, "duro"), "telefonia": ((80, 46, 4), 0.9, "macio"),
    "quarto": ((5, 4, 3), 0.35, "macio"), "cozinha": ((4, 3, 2.8), 0.55, "duro"), "predios": ((80, 70, 40), 1.6, "duro"),
    "ginasio": ((90, 60, 20), 3.4, "metal"), "estufa": ((80, 80, 16), 2.4, "duro"), "caixa": ((0.5, 0.4, 0.3), 0.06, "macio"),
    "cabine": ((1.6, 1.4, 2.2), 0.14, "macio"),
}


def _pesos(N):
    lf = np.log2(np.maximum(np.fft.rfftfreq(N, 1 / SR), 1.0))
    c = np.log2(_FB)
    return [np.interp(lf, c, np.eye(8)[b]) for b in range(8)]


def _de_caminhos(d, a, N):
    """caminhos (distância m, ganho por faixa (8, k)) -> resposta ao impulso em 8 faixas"""
    x = d / C * SR
    i = x.astype(int)
    fr = x - i
    ok = i < N - 2
    out = np.zeros((8, N))
    for b in range(8):
        out[b] = np.bincount(i[ok], a[b, ok] * (1 - fr[ok]), N) + np.bincount(i[ok] + 1, a[b, ok] * fr[ok], N)
    return out


@functools.lru_cache(maxsize=96)
def ri_sala(sala, dist=3.0, pan=0.0, t60=None, difuso=1.0, semente=7):
    """resposta ao impulso estéreo de uma sala (nome em SALAS ou ((c, l, a), t60, jeito)): reflexões por fonte-imagem
    e cauda difusa com a energia que a física pede. O som direto sai com ganho 1/dist"""
    dim, tt, jeito = SALAS[sala] if isinstance(sala, str) else sala
    L, W, H = dim
    tb = (t60 or tt) * np.array(_FORMA[jeito])
    V, S = L * W * H, 2 * (L * W + L * H + W * H)
    r = np.sqrt(np.clip(np.exp(-0.161 * V / (S * tb)), 0.02, 0.995))
    R_ = np.random.default_rng(semente)
    ouv = np.array([L * 0.47, W * 0.53, min(1.6, H * 0.55)])
    an = math.radians(pan * 60)
    fo = ouv + np.array([math.cos(an) * dist, -math.sin(an) * dist, 0.15 * H * 0.3])
    fo = np.clip(fo, [0.12 * min(1, L / 4)] * 3, np.array(dim) - 0.12 * min(1, L / 4))
    te = float(np.clip(1.5e-3 * math.sqrt(V), 0.05, 0.28))
    te = max(te, 1.35 * float(np.linalg.norm(fo - ouv)) / C)      # fonte longe em sala pequena: o som direto tem de caber
    eixos = []
    for k in range(3):
        n = np.arange(-int(C * te / (2 * dim[k])) - 1, int(C * te / (2 * dim[k])) + 2)
        pos = np.concatenate([2 * n * dim[k] + fo[k], 2 * n * dim[k] - fo[k]]) - ouv[k]
        eixos.append((pos, np.concatenate([2 * np.abs(n), np.abs(n - 1) + np.abs(n)])))
    X = eixos[0][0][:, None, None]
    Y = eixos[1][0][None, :, None]
    Z = eixos[2][0][None, None, :]
    E = (eixos[0][1][:, None, None] + eixos[1][1][None, :, None] + eixos[2][1][None, None, :])
    d = np.sqrt(X ** 2 + Y ** 2 + Z ** 2)
    ok = d < C * te
    x, y, z = (np.broadcast_to(v, d.shape)[ok] for v in (X, Y, Z))
    d, E = np.maximum(d[ok], 0.05), E[ok]
    d0 = d.min()
    dj = d + np.where(E > 0, R_.normal(0, 0.03 * difuso, len(d)) * np.minimum(E, 6), 0)
    N = next_fast_len(int(min(1.15 * tb.max(), 7.0) * SR) + am(te) + 512)
    pes = _pesos(N)
    t = np.arange(N) / SR
    w = np.clip((t - 0.55 * te) / (0.45 * te), 0, 1)
    sig = math.sqrt(4 * np.pi * C / (V * SR)) * 0.577
    out = np.zeros((N, 2))
    base = R_.normal(0, 1, N)
    for ch, s in enumerate((1, -1)):
        lado = 0.09 * min(1.0, L / 3)
        dm = np.sqrt(x ** 2 + (y - s * lado) ** 2 + z ** 2) + (dj - d) - d0 + 0.35
        gm = 0.5 + 0.5 * (x / d * math.cos(0.87) + s * y / d * math.sin(0.87))
        a = (gm / d)[None] * r[:, None] ** E[None] * 10 ** (-_AR[:, None] * d[None] / 20)
        ced = _de_caminhos(np.maximum(dm, 0), a, N) * np.cos(w * np.pi / 2)
        nz = 0.35 * base + 0.94 * R_.normal(0, 1, N)
        tard = nz * np.sin(w * np.pi / 2) * sig * np.exp(-6.91 * (t + d0 / C) / tb[:, None])
        F = rfft(ced + tard, axis=1)
        out[:, ch] = irfft(sum(F[b] * pes[b] for b in range(8)), N)
    out = sg.sosfilt(sg.butter(2, 28, "high", fs=SR, output="sos"), out, axis=0)
    return bordas(out, 0, min(0.3, N / SR * 0.2))


@functools.lru_cache(maxsize=16)
def ri_tubo(comp=12.0, diam=0.8, onde=0.75, perda=0.7, dur=1.6, semente=3):
    """dentro de um tubo comprido: cada eco escorrega do agudo para o grave (o 'piu' de manilha). Mono.
    onde = distância da fonte (fração do comprimento), perda = reflexão nas pontas"""
    r = np.array([0.985, 0.98, 0.975, 0.965, 0.95, 0.92, 0.86, 0.75])
    k = np.arange(0, 90)
    ds, gs, ks = [], [], []
    x = comp * onde
    for v in range(14):
        for eixo in (2 * v * comp + x, 2 * (v + 1) * comp - x):
            q = 2 * v + (eixo != 2 * v * comp + x)
            ds.append(np.sqrt(eixo ** 2 + (k * diam) ** 2))
            gs.append(np.full(len(k), (-perda) ** q / math.sqrt(max(eixo, 1))) * np.where(k, 1.4, 1))
            ks.append(k)
    d, gg, kk = np.concatenate(ds), np.concatenate(gs), np.concatenate(ks)
    R_ = np.random.default_rng(semente)
    d = d - d.min() + 0.3 + np.abs(R_.normal(0, 0.012, len(d)))
    N = am(dur)
    a = gg[None] * r[:, None] ** kk[None] * 10 ** (-_AR[:, None] * d[None] * 2 / 20)
    F = rfft(_de_caminhos(d, a, N), axis=1)
    y = irfft(sum(F[b] * w for b, w in enumerate(_pesos(N))), N)
    return bordas(pa(y, 60), 0, 0.2) / np.abs(y).max()


def conv(x, h, circ=False):
    """convolução; circ=True dá a volta (laço). Mono com resposta estéreo -> estéreo"""
    if x.ndim == 1 and h.ndim == 2:
        return np.stack([conv(x, h[:, k], circ) for k in range(2)], 1)
    if x.ndim == 2:
        return np.stack([conv(x[:, k], h if h.ndim == 1 else h[:, k], circ) for k in range(2)], 1)
    if circ:
        n = len(x)
        if len(h) > n:
            h = np.pad(h, (0, -len(h) % n)).reshape(-1, n).sum(0)
        return irfft(rfft(x) * rfft(h, n), n)
    return sg.oaconvolve(x, h)


def na_sala(x, sala, dist=3.0, pan=0.0, molhado=1.0, circ=False, t60=None, mono=True):
    """põe o som num lugar: distância em metros manda na mistura de direto e eco. molhado > 1 exagera o eco.
    mono=True devolve um canal só (efeito que o jogo posiciona em 3D)"""
    h = ri_sala(sala, round(float(dist), 2), round(float(pan), 2), t60)
    if molhado != 1.0:
        k = am(0.004)
        h = np.concatenate([h[:k], h[k:] * molhado])
    if mono and x.ndim == 1:
        return conv(x, h[:, 0], circ)
    return conv(x, h, circ)


def longe(x, metros, circ=False):
    """ar e chão entre o ouvinte e a fonte: come o agudo. Não muda o volume"""
    pts = [(20, 0)] + [(f, -float(a) * metros * 1.6) for f, a in zip(_FB, _AR)]
    pts += [(23000, pts[-1][1] * 1.5)]
    return molda(x, [(f, max(v, -70.0)) for f, v in pts], circ)


class Cena:
    """tela estéreo de duração fixa. Em laço (padrão) tudo que passa do fim volta no começo.
        c = Cena(48); c.cama(vento(48), -6); c.poe(latido, em=12.3, dB=-10, pan=-.5, sala="rua", dist=40); return c.y"""

    def __init__(self, dur, laco=True):
        self.dur, self.n, self.laco = dur, am(dur), laco
        self.y = np.zeros((self.n, 2))

    def cama(self, x, dB=0.0):
        """som contínuo do tamanho da cena"""
        self.y += (estereo(x) if x.ndim == 1 else x)[:self.n] * db(dB)
        return self

    def poe(self, x, em=0.0, dB=0.0, pan=0.0, sala=None, dist=None, molhado=1.0):
        """evento. Com sala, a distância já traz a queda de volume (1/dist)"""
        if sala is not None:
            x = na_sala(x, sala, dist or 4.0, pan, molhado, mono=False)
        elif x.ndim == 1:
            x = estereo(x, pan)
        poe(self.y, x, em, float(db(dB)), self.laco)
        return self

    def corre(self, x, sala, dist=6.0, pan=0.0, dB=0.0, molhado=1.0):
        """fluxo contínuo mono passando pelo eco da sala, sem emenda"""
        self.y += na_sala(x, sala, dist, pan, molhado, circ=self.laco, mono=False)[:self.n] * db(dB)
        return self


def instantes(dur, n, folga=0.5, ini=0.0, fim=None):
    """n instantes espalhados sem ritmo óbvio, com pelo menos `folga` s entre eles"""
    fim = dur if fim is None else fim
    sobra = max(0.0, (fim - ini) - folga * n)
    return ini + np.sort(u(0, sobra, n)) + folga * np.arange(n)


# ===================================================================== meio: fita, telefone, alto-falante
def velocidade(x, v, circ=False):
    """toca x com a velocidade v (número ou curva): muda altura e duração juntas. Interpolação cúbica"""
    n = len(x)
    if np.isscalar(v):
        pos = np.arange(0, n - 1, v)
    else:
        pos = np.cumsum(v) - v[0]
        if circ:
            pos = pos * (n / (pos[-1] + v[-1]))
        else:
            pos = pos[pos < n - 1]
    i = pos.astype(int)
    f = pos - i
    f = f if x.ndim == 1 else f[:, None]
    p = [x[(i + k) % n] if circ else x[np.clip(i + k, 0, n - 1)] for k in (-1, 0, 1, 2)]
    return p[1] + 0.5 * f * (p[2] - p[0] + f * (2 * p[0] - 5 * p[1] + 4 * p[2] - p[3] + f * (3 * (p[1] - p[2]) + p[3] - p[0])))


def satura(x, ganho=2.0, torto=0.0):
    """saturação suave; torto > 0 = assimétrica (válvula, carvão de telefone)"""
    k = np.abs(x).max() + 1e-12
    y = np.tanh(ganho * x / k + torto) - math.tanh(torto)
    return y * (k / np.tanh(ganho))


def fita(x, onda=0.003, treme=0.001, sat=1.6, agudo=7500, chiado=-46, falhas=0.0, circ=False):
    """fita gasta: wow (onda), flutter (treme), saturação, agudo comido, chiado e falhas por segundo"""
    dur = len(x) / SR
    v = 1 + onda * (2 * lento(dur, 0.9) - 1) + treme * (2 * lento(dur, 11) - 1)
    y = velocidade(x, v, circ)
    y = ajusta(y, dur) if not circ else y
    y = pb(pa(satura(y, sat, 0.12), 60, 1, circ), agudo, 1, circ)
    if falhas:
        e = np.ones(len(y))
        for t in u(0, dur, _g.poisson(falhas * dur)):
            k = am(logu(0.02, 0.16))
            poe(e, -np.hanning(k) * u(0.4, 0.95), t, laco=circ)
        e = np.clip(e, 0.03, 1)
        y = y * (e if y.ndim == 1 else e[:, None])
    if chiado is not None:
        c = molda(ruido(dur, 0), [(60, -30), (400, -14), (2000, -3), (6000, 0), (12000, -6), (20000, -24)], True)
        c = rms1(c, np.abs(y).max() * db(chiado))
        y = y + (c if y.ndim == 1 else c[:, None])
    return y


def telefone(x, chiado=-40, aspero=1.8, estalo=0.4, circ=False):
    """linha telefônica: 300-3400 Hz, microfone de carvão, compressão e ruído de linha"""
    dur = len(x) / SR
    y = pf(x, 300, 3300, 3, circ)
    y = pico_eq(pico_eq(y, 950, 4, 1.2, circ), 2300, 5, 1.6, circ)
    e = np.sqrt(np.maximum(uniform_filter1d(y * y, am(0.03), mode="wrap" if circ else "nearest"), 0.0)) + 1e-6
    y = y * (e / e.max() + 0.05) ** -0.35
    y = pf(satura(y, aspero, 0.25), 260, 3500, 2, circ)
    k = np.abs(y).max()
    ln = rms1(molda(ruido(dur, -1), [(100, -20), (300, -4), (1500, 0), (3200, -3), (4200, -30)], True))
    ln = ln + 0.35 * zumbido(dur, 60, (0.2, 1, 0.3, 0.6, 0.1, 0.35, 0, 0.2))
    y = y + ln * k * db(chiado)
    if estalo:
        y = y + estalos(dur, 5 * estalo, 700, 3000, (0.001, 0.003), 6, 1.2, circ=circ) * k * db(chiado + 2)
    return y


def alto_falante(x, lo=220, hi=5200, res=((430, 5, 5), (1150, 4, 4), (2700, 5, 5)), sat=2.0, circ=False):
    """caixa de som ruim: banda curta, papelão ressoando e distorção. res = [(Hz, dB, q), ...]"""
    y = pf(x, lo, hi, 2, circ)
    for f, a, q in res:
        y = pico_eq(y, f, a, q, circ)
    return pf(satura(y, sat, 0.15), lo * 0.8, hi * 1.3, 1, circ)


def limita(x, teto=0.8, circ=False, s=0.004):
    """limitador de pico transparente"""
    a = np.abs(x) if x.ndim == 1 else np.abs(x).max(1)
    if a.max() <= teto:
        return x
    k = am(s) | 1
    m = "wrap" if circ else "nearest"
    r = uniform_filter1d(minimum_filter1d(np.minimum(1.0, teto / np.maximum(a, 1e-9)), 2 * k + 1, mode=m), k, mode=m)
    return x * (r if x.ndim == 1 else r[:, None])


# ===================================================================== medida e gravação
def _k(x):
    y = sg.lfilter([1.53512485958697, -2.69169618940638, 1.19839281085285], [1, -1.69065929318241, 0.73248077421585], x, axis=0)
    return sg.lfilter([1, -2, 1], [1, -1.99004745483398, 0.99007225036621], y, axis=0)


def lufs(x):
    """volume percebido integrado (BS.1770-4). Som com menos de 0,4 s: um bloco só"""
    x = x[:, None] if x.ndim == 1 else x
    y = np.concatenate([np.zeros((1, x.shape[1])), np.cumsum(_k(x) ** 2, 0)])
    n, w, h = len(x), int(0.4 * SR), int(0.1 * SR)
    if n < w:
        return float(-0.691 + 10 * np.log10(y[-1].sum() / n + 1e-12))
    i = np.arange(0, n - w + 1, h)
    z = ((y[i + w] - y[i]) / w).sum(1)
    b = -0.691 + 10 * np.log10(z + 1e-12)
    ok = b > -70
    if not ok.any():
        return -70.0
    ok &= b > -0.691 + 10 * np.log10(z[ok].mean()) - 10
    return float(-0.691 + 10 * np.log10(z[ok].mean()))


def pico_real(x):
    """pico em dBFS com 4x de sobreamostragem"""
    y = np.abs(sg.resample_poly(x, 4, 1, axis=0)).max() if len(x) < SR * 70 else np.abs(x).max()
    return float(20 * np.log10(max(y, np.abs(x).max()) + 1e-12))


def decodifica(caminho):
    """lê um .ogg com o ffmpeg -> (n,) ou (n, 2)"""
    info = sf.info(caminho)
    r = subprocess.run([FFMPEG, "-loglevel", "error", "-i", caminho, "-f", "f32le", "-"], capture_output=True)
    x = np.frombuffer(r.stdout, np.float32).astype(float)
    return x if info.channels == 1 else x.reshape(-1, info.channels)


def _codifica(x, caminho, q=5):
    ch = 1 if x.ndim == 1 else x.shape[1]
    r = subprocess.run([FFMPEG, "-y", "-loglevel", "error", "-f", "f32le", "-ar", str(SR), "-ac", str(ch), "-i", "-",
                        "-map_metadata", "-1", "-c:a", "libvorbis", "-q:a", str(q), "-fflags", "+bitexact", "-flags:a", "+bitexact", caminho],
                       input=x.astype(np.float32).tobytes(), capture_output=True)
    if r.returncode:
        raise RuntimeError(r.stderr.decode()[-400:])


def _tira_rabo(x, piso=-66):
    m = np.abs(x) if x.ndim == 1 else np.abs(x).max(1)
    ok = np.where(m > m.max() * db(piso))[0]
    return x[:min(len(x), ok[-1] + am(0.03))] if len(ok) else x


def gravar(nome, x, alvo=None, pico=-1.5, laco=False, canais=1, pasta=None, cauda=None):
    """nivela, grava em Vorbis q5, relê e corrige até o pico real ficar no teto. alvo = LUFS (None: nivela pelo pico).
    Em som sem laço: tira DC, apara o silêncio do fim e amacia as pontas. Devolve as medidas do arquivo gravado"""
    x = np.asarray(x, float)
    if not np.isfinite(x).all():
        raise ValueError(nome + ": NaN/inf")
    if canais == 1 and x.ndim == 2:
        x = x.mean(1)
    if canais == 2 and x.ndim == 1:
        x = estereo(x)
    x = pa(x, 22, 2, circ=True) if laco else pa(x, 22, 1)
    if not laco:
        x = bordas(_tira_rabo(x), 0.0012, cauda if cauda is not None else min(0.06, len(x) / SR * 0.12))
    teto = float(db(pico))
    y = normal(x, teto)
    if alvo is not None:
        for _ in range(4):
            y = limita(y * db(alvo - lufs(y)), teto * 0.94, laco)
    pasta = pasta or SAIDA
    os.makedirs(pasta, exist_ok=True)
    arq = os.path.join(pasta, nome + ".ogg")
    for _ in range(5):
        _codifica(y, arq)
        z = decodifica(arq)
        p = np.abs(z).max()
        if p <= teto * 1.012 and (alvo is not None or p > teto * 0.93):
            break
        y = y * (teto * 0.985 / p) if alvo is None or p > teto else y
    return medir(arq, laco, z)


def medir(arq, laco=False, x=None):
    """números de um arquivo: duração, canais, LUFS, pico, centro espectral, ponta e emenda"""
    x = decodifica(arq) if x is None else x
    m = x if x.ndim == 1 else x.mean(1)
    n = len(m)
    P = np.abs(rfft(m * np.hanning(n))) ** 2
    f = np.fft.rfftfreq(n, 1 / SR)
    P[0] = 0
    pk = np.abs(x).max() + 1e-12
    r = dict(dur=round(n / SR, 3), canais=1 if x.ndim == 1 else 2, laco=bool(laco), lufs=round(lufs(x), 1),
             pico=round(float(20 * np.log10(pk)), 2), centro=int((P * f).sum() / P.sum()), dc=round(float(np.abs(m.mean()) / pk), 5))
    if laco:       # emenda: salto e quebra de inclinação no ponto de volta, contra o normal do próprio som
        k = am(0.02)
        c = np.concatenate([m[-k:], m[:k]])
        d2 = np.abs(np.diff(c, 2))
        viz = np.abs(np.diff(np.concatenate([m[-am(0.5):], m[:am(0.5)]]), 2))
        r["emenda"] = round(float(d2[k - 3:k + 2].max() / (np.percentile(viz, 99.5) + 1e-9)), 2)
        a, b = (np.sqrt(np.mean(np.square(v))) + 1e-9 for v in (m[-am(0.08):], m[:am(0.08)]))
        r["degrau"] = round(float(20 * np.log10(b / a)), 1)
    else:
        r["ponta"] = round(float(20 * np.log10(max(abs(m[:3]).max(), abs(m[-3:]).max()) / pk + 1e-9)), 1)
    return r
