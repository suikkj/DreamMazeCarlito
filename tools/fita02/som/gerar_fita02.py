#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""Sons da Fita 02 por síntese (mono, 44,1 kHz, OGG Vorbis q5) -> assets/fita02/som/<nome>.ogg.

  C:/Python312/python.exe tools/fita02/som/gerar_fita02.py              # todos
  C:/Python312/python.exe tools/fita02/som/gerar_fita02.py amb_patio tecla
  C:/Python312/python.exe tools/fita02/som/gerar_fita02.py --listar

Usa a biblioteca sintese.py (ao lado) com SR = 44100. Cada receita chama semear(nome): o mesmo arquivo sai
sempre igual. Níveis da casa: evento forte = pico -1.5 dBFS; curto/fino = -3; ambiência = LUFS -24 (discreta).
Laço sem emenda: curvas e ruídos periódicos na duração (lento, ruido, ruido_vivo, vento, faixa_movel), eventos
com poe(..., laco=True) (o rabo dá a volta) e o gravar(laco=True) filtra em círculo.

O QUE TEM AQUI
  ambiências  amb_patio  amb_vila  amb_becos  amb_maquinas
  eventos     sino_badala  maquina_bate  tecla  papel  acerto  erro  orelhao_gancho  porta_abre
              escada_sobe  escada_desce  trancado  tel_brinquedo  borracha_arrasta
              passo_concreto  passo_madeira  passo_grama  barraca_ziper  descansar
"""
import json
import math
import os
import sys

import numpy as np

AQUI = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, AQUI)

import sintese as sx  # noqa: E402

sx.SR = 44100  # a Fita 02 é 44,1 kHz (a biblioteca nasceu em 48 kHz)

from sintese import (  # noqa: E402
    ad, alto_falante, am, atrito, bate, bordas, caixinha, db, estalos, faixa_movel, fecha, g, gravar, junta,
    lento, longe, logu, modal, modos, na_sala, normal, pa, pb, pf, poe, pontos, pulso, rajadas, rms1, ruido,
    ruido_vivo, satura, semear, tempo, telefone, u, varre, vento, zumbido,
)

SR = 44100
RECEITAS = {}


def som(nome, pico=-1.5, lufs=None, laco=False, cauda=None, fade=None):
    """registra uma receita; pico em dBFS (sem lufs) ou alvo LUFS (ambiências).
    fade = segundos de fade nas duas pontas do laço (o Vorbis deixa o primeiro/último bloco torto)."""
    def deco(fn):
        RECEITAS[nome] = dict(fn=fn, pico=pico, alvo=lufs, laco=laco, cauda=cauda,
                              fade=fade if fade is not None else (0.008 if laco else 0.0))
        return fn
    return deco


def _r(x):
    return float(np.sqrt(np.mean(np.square(x))) + 1e-12)


# ===================================================================== ajudantes
def _grilos(dur, f, pulso, periodo):
    """um grilo: portadora estreita em f, trinado em `pulso` Hz, janelas a cada `periodo` s (divide dur)."""
    t = np.arange(am(dur)) / SR
    port = faixa_movel(dur, f, 105.0) + 0.35 * faixa_movel(dur, f * 1.045, 60.0)
    ph = (t % periodo) / periodo
    jan = np.where(ph < 0.52, np.sin(np.pi * np.clip(ph / 0.52, 0.0, 1.0)) ** 0.7, 0.0)
    trill = (0.5 + 0.5 * np.cos(2.0 * np.pi * pulso * t)) ** 4
    return port * jan * trill


def _clique_tecla(forca=0.8, f0=900.0, duro=1.0, corpo=1.0):
    """uma tecla de máquina de escrever: botão de plástico, alavanca de aço e a barra batendo no rolete."""
    plast = bate("plastico", f0=f0 * u(0.9, 1.1), forca=0.8, dur=0.05, duro=1.5 * duro, t60=0.5, sorteio=0.9)
    aco = bate("ferro_fundido", f0=f0 * u(2.0, 2.6), forca=0.32, dur=0.05, duro=1.4, t60=0.5, sorteio=0.9)
    rolete = bate("mdf", f0=u(185, 240), forca=0.5, dur=0.075, duro=0.9, sorteio=0.5)
    return junta((plast, 0.0, 0.9), (aco, 0.0006, 0.42), (rolete, 0.0018, 0.6 * corpo)) * forca


def _barra_espaco(forca=0.6):
    a = bate("mdf", f0=u(145, 170), forca=0.9, dur=0.11, duro=0.75, sorteio=0.4)
    b = bate("plastico_oco", f0=u(200, 240), forca=0.4, dur=0.09, duro=0.9, sorteio=0.4)
    c = bate("ferro_fundido", f0=u(1500, 1800), forca=0.18, dur=0.06, duro=1.2, t60=0.5)
    return junta((a, 0.0, 1.0), (b, 0.004, 0.7), (c, 0.0, 0.35)) * forca


def _retorno_carro(forca=0.6):
    """retorno do carro: trinco, catraca correndo e a campainha da margem."""
    dur = 0.28
    clique = bate("trinco", forca=0.45, dur=0.06, duro=1.0)
    corpo = modos("bloco", 1750.0, 10, 0.05, 0.45, -1.2, 0.09, 0.4)
    taxa = pontos([(0, 85), (0.08, 190), (0.2, 165), (dur, 70)], dur)
    fo = pontos([(0, 0.35), (0.05, 1.0), (0.2, 0.75), (dur, 0.0)], dur)
    des = atrito(dur, taxa, corpo, irregular=0.1, forca=fo, toque_ms=0.3, sopro=0.02, peso=0.35)
    sino = bate("latao", f0=u(2300, 2650), forca=0.5, dur=0.5, duro=0.8, t60=1.0)
    return junta((clique, 0.0, 0.55), (des, 0.012, 0.55), (sino, 0.13, 0.24)) * forca


def _frase_maquina(forca=0.6, oitava=1.0):
    """uma frase datilografada: 4 a 9 teclas, espaços e, às vezes, o retorno do carro."""
    dur = 2.2
    y = np.zeros(am(dur))
    t = 0.0
    for _ in range(int(u(4, 9))):
        poe(y, _clique_tecla(forca * u(0.62, 0.95), f0=u(760, 990) * oitava, duro=u(0.86, 1.14)), t + u(0, 0.006), 1.0)
        t += u(0.085, 0.132)
        if u() < 0.2:
            poe(y, _barra_espaco(forca * 0.9), t, 1.0)
            t += u(0.1, 0.15)
    if u() < 0.45 and t < 1.5:
        poe(y, _retorno_carro(forca * 0.8), t + 0.04, 1.0)
        t += 0.45
    return y[:am(min(dur, t + 0.22))]


_SALA_MAQ = ((12.0, 8.0, 3.2), 0.8, "macio")     # sala de máquinas
_BECO = ((9.0, 3.2, 14.0), 1.6, "duro")           # corredor/beco estreito


def _degrau(forca=1.0, f0=120.0, duro=1.0, t60=1.0, range_=0.12):
    """um degrau de escada de madeira: tábua oca, tábua de cima, bico do sapato e um rangido curto."""
    oco = bate("madeira_oca", f0=f0 * u(0.95, 1.06), forca=0.85, dur=0.45, duro=duro * 1.1, t60=t60)
    tab = bate("tabua", f0=f0 * u(1.7, 2.1), forca=0.5, dur=0.3, duro=duro * 1.3, t60=t60 * 0.8)
    bico = bate("madeira", f0=u(420, 540), forca=0.28, dur=0.1, duro=1.4)
    y = junta((oco, 0.0, 1.0), (tab, 0.003, 0.62), (bico, 0.002, 0.4))
    if range_ > 0:
        corpo = modos("caixa", 215.0, 18, 0.24, 0.5, -2.2, 0.05, 0.5)
        taxa = pontos([(0, 32), (0.22, 68)], 0.22)
        r = atrito(0.22, taxa, corpo, irregular=0.26, toque_ms=0.5, sopro=0.02, peso=0.4)
        y = junta((y, 0.0, 1.0), (normal(r), 0.02, range_))
    return y * forca


# ===================================================================== ambiências (laço, 28-32 s)
@som("amb_patio", lufs=-24.0, laco=True, fade=0.05)
def amb_patio():
    """pátio: vento abafado entre paredes e grilos atrás dos muros (32 s, laço)."""
    dur = 32.0
    r = rajadas(dur, taxa=0.09, minimo=0.22, curva=1.35)
    w = pb(vento(dur, r=r, corpo=-7.0, agudo=0.16, canais=1), 950, 2)
    gr = ruido(dur, -6, hi=90) * (0.45 + 0.55 * lento(dur, 0.07))
    cr = (0.95 * _grilos(dur, 4180.0, 27.0, 1.0) * (0.2 + 0.8 * lento(dur, 0.16))
          + 0.55 * _grilos(dur, 3520.0, 31.0, 1.6) * lento(dur, 0.22)
          + 0.35 * _grilos(dur, 4860.0, 24.0, 2.0) * lento(dur, 0.12))
    cr = pb(cr, 2400, 2)
    return rms1(w) + db(-13.0) * rms1(gr) + db(-10.0) * rms1(cr)


@som("amb_vila", lufs=-24.0, laco=True, fade=0.05)
def amb_vila():
    """vila: rua abafada, respiro de tráfego longe e zumbido de poste (28 s, laço)."""
    dur = 28.0
    r = rajadas(dur, taxa=0.07, minimo=0.35, curva=1.2)
    base = ruido_vivo(dur, [(55, 0.0, 0.5 + 0.5 * r), (110, -2.5, 0.55 + 0.45 * r), (220, -8.0, 0.5 + 0.5 * r),
                            (440, -14.0, 0.45 + 0.55 * r), (880, -21.0, 0.4 + 0.6 * r),
                            (1760, -29.0, 0.32 + 0.68 * r), (3500, -37.0, 0.25 + 0.75 * r),
                            (6500, -45.0, 0.2 + 0.8 * r)], canais=1)
    z = zumbido(dur, 60.0, (1.0, 0.55, 0.38, 0.22, 0.13, 0.08)) * (0.72 + 0.28 * lento(dur, 0.18))
    buzz = pf(ruido(dur, -3), 85, 300, 2)
    buzz = buzz * (0.55 + 0.45 * np.abs(np.sin(np.pi * fecha(60.0, dur) * tempo(dur))))
    ar = ruido(dur, -3, 1500, 5500) * (0.35 + 0.65 * lento(dur, 0.1))
    return rms1(base) + db(-14.0) * rms1(z) + db(-21.0) * rms1(buzz) + db(-30.0) * rms1(ar)


@som("amb_becos", lufs=-24.0, laco=True, fade=0.05)
def amb_becos():
    """becos: ar de corredor de casas e, de vez em quando, uma porta, um metal, passos — tudo com eco (30 s, laço)."""
    dur = 30.0
    r = rajadas(dur, taxa=0.1, minimo=0.2)
    ar = ruido_vivo(dur, [(60, -2.0, 0.5 + 0.5 * r), (120, -4.0, 0.5 + 0.5 * r), (240, -9.0, 0.45 + 0.55 * r),
                          (480, -16.0, 0.4 + 0.6 * r), (960, -23.0, 0.35 + 0.65 * r), (1920, -31.0, 0.3 + 0.7 * r),
                          (3840, -40.0, 0.25 + 0.75 * r)], canais=1)

    def passos(n=3, f0=150.0):
        x = np.zeros(am(0.62 * n))
        for i in range(n):
            poe(x, bate("concreto", f0=f0 * u(0.9, 1.08), forca=0.5 * u(0.8, 1.0), dur=0.2, duro=0.8), i * u(0.5, 0.58) + 0.02)
        return x

    def porta():
        return junta((bate("madeira_oca", f0=78.0, forca=1.0, dur=0.5, duro=0.55, t60=1.1), 0.0),
                     (bate("trinco", forca=0.3, dur=0.08), 0.02))

    def metal():
        return junta((bate("ferro_fundido", f0=u(430, 520), forca=0.5, dur=0.7, t60=1.3, duro=0.8), 0.0),
                     (bate("latao", f0=u(900, 1100), forca=0.25, dur=0.9, t60=1.1), 0.03))

    def baque():
        return pb(bate("bloco_pedra", f0=70.0, forca=1.0, dur=0.5, duro=0.7, t60=1.3), 320, 2)

    # (instante s, som, distância m, altura do pico acima do RMS do leito em dB)
    eventos = [(1.4, passos(4), 8.5, 5.0), (4.6, porta(), 11.0, 8.0), (7.9, metal(), 13.0, 4.0),
               (11.2, baque(), 9.5, 6.0), (14.6, passos(3, 165.0), 12.0, 4.0), (18.3, porta(), 6.5, 8.0),
               (21.9, metal(), 10.0, 5.0), (25.2, passos(5), 7.5, 5.0), (28.4, baque(), 12.5, 4.0)]
    y = np.zeros(am(dur))
    poe(y, rms1(ar), 0.0, db(-6.0))
    for em, x, dist, nivel in eventos:
        e = normal(longe(na_sala(normal(x), _BECO, dist, 0.0, 1.25, mono=True), dist * 1.5))
        poe(y, e, em, db(-6.0 + nivel), laco=True)
    return y


@som("amb_maquinas", lufs=-24.0, laco=True, fade=0.10)
def amb_maquinas():
    """sala com máquinas de escrever ao longe: três ritmos, abafados pela parede, sobre o zumbido da sala (30 s, laço)."""
    dur = 30.0
    ar = ruido_vivo(dur, [(50, -4.0, 0.55 + 0.45 * lento(dur, 0.09)), (100, -8.0, 0.55 + 0.45 * lento(dur, 0.12)),
                          (200, -14.0, 0.5 + 0.5 * lento(dur, 0.2)), (400, -21.0, 0.45 + 0.55 * lento(dur, 0.25)),
                          (800, -28.0, 0.4 + 0.6 * lento(dur, 0.3)), (1600, -36.0, 0.35 + 0.65 * lento(dur, 0.3)),
                          (3200, -45.0, 0.3 + 0.7 * lento(dur, 0.3))], canais=1)
    z = zumbido(dur, 60.0, (1.0, 0.5, 0.3, 0.15, 0.08)) * (0.75 + 0.25 * lento(dur, 0.15))
    y = np.zeros(am(dur))
    poe(y, rms1(ar), 0.0, db(-4.0))
    poe(y, rms1(z), 0.0, db(-24.0))
    # (período s, atraso s, distância m, pico acima do RMS do leito em dB, força, oitava)
    maquinas = [(2.9, 0.62, 5.0, 6.0, 0.72, 1.0), (4.3, 0.40, 8.0, 3.0, 0.55, 1.08),
                (6.8, 0.33, 11.0, 0.0, 0.42, 0.93)]
    for periodo, desloca, dist, nivel, forca, oitava in maquinas:
        t = desloca
        while t < dur + periodo - 0.5:
            e = normal(longe(na_sala(_frase_maquina(forca, oitava), _SALA_MAQ, dist, 0.0, 0.55, mono=True), dist * 1.6))
            poe(y, e, t % dur, db(-4.0 + nivel), laco=True)
            t += periodo * u(0.75, 1.35)
    return y


# ===================================================================== objetos e eventos
@som("sino_badala", pico=-1.5, cauda=0.25)
def sino_badala():
    """sino de torre: badalada com o zumbido grave, a prima e os parciais metálicos, 3 s de cauda."""
    dur = 3.0
    N = am(dur)
    t = np.arange(N) / SR
    mm = modos("sino", f0=330.0, n=18, t1=5.0, p=0.55, queda=-1.2, abre=0.004, sorteio=0.35)
    exc = np.zeros(N)
    k = pulso(3.0)                          # badalo: contato curto e duro
    exc[:len(k)] = k
    k2 = pulso(1.2)                         # ricochete do badalo
    i2 = am(0.088)
    exc[i2:i2 + len(k2)] += 0.32 * k2
    nz = am(0.028)                          # raspão metálico do golpe
    exc[:nz] += g(0.22, nz) * np.exp(-np.arange(nz) / am(0.007)) * 0.6
    y = normal(modal(exc, mm)) * np.exp(-t / 0.66)
    # duas reflexões do pátio (a torre toca do outro lado, ao ar)
    y = (y + db(-10.0) * np.concatenate([np.zeros(am(0.17)), y[:N - am(0.17)]])
         + db(-17.0) * np.concatenate([np.zeros(am(0.35)), y[:N - am(0.35)]]))
    y = longe(y, 8.0)
    return y * np.minimum(1.0, (dur - t) / 0.18) ** 1.5


@som("maquina_bate", pico=-3.0, laco=True)
def maquina_bate():
    """máquina de escrever: três palavras curtas (15 teclas) em laço de 2 s."""
    dur = 2.0
    y = np.zeros(am(dur))
    for ini, n, tom in [(0.02, 5, 0.97), (0.74, 6, 1.02), (1.46, 4, 0.94)]:
        t = ini
        for _ in range(n):
            poe(y, _clique_tecla(u(0.62, 0.95), f0=u(800, 1020) * tom, duro=u(0.88, 1.12)), t, 1.0, laco=True)
            t += u(0.092, 0.128)
        if n >= 5:
            poe(y, _barra_espaco(u(0.5, 0.7)), t - 0.055, 1.0, laco=True)
    return y


@som("tecla", pico=-3.0, cauda=0.02)
def tecla():
    """uma tecla de máquina de escrever, com o retorno da mola."""
    y = _clique_tecla(1.0, 950.0, 1.0, 1.0)
    mola = bate("aco_barra", f0=u(2100, 2500), forca=0.18, dur=0.05, duro=1.5, t60=0.4)
    return junta((y, 0.0, 1.0), (mola, 0.012, 0.5))


@som("papel", pico=-3.0, cauda=0.03)
def papel():
    """uma folha de papel sendo puxada/virada."""
    dur = 0.58
    env = pontos([(0, 0.0), (0.04, 0.2), (0.1, 0.55), (0.17, 1.0), (0.27, 0.55), (0.37, 0.8), (0.47, 0.35), (dur, 0.0)], dur)
    sw = pf(ruido(dur, -3), 1100, 8500, 2) * env
    cr = estalos(dur, 950, 1600, 9500, (0.001, 0.0045), 16, 1.4, env=env ** 1.5)
    dobra = pf(ruido(0.12, -1), 500, 3500, 2) * ad(0.12, 0.003, 0.05)
    z = np.zeros(am(dur + 0.05))
    poe(z, normal(rms1(sw) + db(-2.5) * cr), 0.0, 1.0)
    poe(z, normal(dobra), 0.30, 0.16)
    poe(z, normal(bate("mdf", f0=260, forca=0.3, dur=0.05, duro=1.2)), 0.005, 0.12)
    return z


@som("acerto", pico=-3.0, cauda=0.05)
def acerto():
    """acerto: dois tons ascendentes de caixinha de música (E5 -> B5)."""
    a = caixinha("E5", forca=0.62, dur=0.36)
    b = caixinha("B5", forca=0.72, dur=0.52)
    return junta((a, 0.0, 1.0), (b, 0.11, 1.0))


@som("erro", pico=-3.0, cauda=0.03)
def erro():
    """erro: tom grave curto que cai um pouco de altura."""
    dur = 0.30
    t = tempo(dur)
    f = 130.0 * (1.0 - 0.13 * (t / dur))
    ph = 2.0 * np.pi * np.cumsum(f) / SR
    y = np.sin(ph) + 0.42 * np.sin(2 * ph + 0.3) + 0.22 * np.sin(3 * ph + 0.6) + 0.10 * np.sin(4 * ph + 0.9)
    y = y * np.minimum(1.0, t / 0.006) * np.exp(-t / 0.10)
    y = pb(satura(y, 1.6, 0.2), 900.0, 2)
    return y


@som("orelhao_gancho", pico=-3.0, cauda=0.03)
def orelhao_gancho():
    """orelhão: o gancho do monofone, o tom de discar (425 Hz) e dois bipes de teclado."""
    dur = 1.15
    t = tempo(dur)
    y = np.zeros(am(dur))
    gancho = junta((bate("plastico_oco", f0=u(360, 420), forca=0.8, dur=0.08, duro=1.3), 0.0),
                   (bate("ferro_fundido", f0=u(1400, 1600), forca=0.35, dur=0.05, duro=1.5), 0.004),
                   (bate("mdf", f0=200.0, forca=0.5, dur=0.06, duro=0.9), 0.002))
    poe(y, normal(gancho), 0.0, 1.0)
    # tom de discar
    tt = tempo(0.42)
    tom = (np.sin(2 * np.pi * 425.0 * tt) + 0.22 * np.sin(2 * np.pi * 850.0 * tt))
    tom = tom * np.minimum(1.0, tt / 0.01) * np.minimum(1.0, (0.42 - tt) / 0.02)
    poe(y, tom, 0.085, 0.30)

    def dtmf(f1, f2, d=0.085):
        td = tempo(d)
        s = np.sin(2 * np.pi * f1 * td) + 0.8 * np.sin(2 * np.pi * f2 * td)
        return s * np.minimum(1.0, td / 0.004) * np.minimum(1.0, (d - td) / 0.004)

    poe(y, dtmf(697.0, 1209.0), 0.60, 0.30)
    poe(y, dtmf(770.0, 1336.0), 0.73, 0.28)
    y = telefone(y, chiado=-44.0, aspero=1.5, estalo=0.15)
    return y


@som("porta_abre", pico=-1.5, cauda=0.12)
def porta_abre():
    """porta abrindo: o trinco destrava e a dobradiça range curto numa madeira oca."""
    dur = 0.95
    trinco = junta((bate("trinco", forca=0.5, dur=0.09, duro=1.2), 0.0),
                   (bate("ferro_fundido", f0=420.0, forca=0.22, dur=0.14), 0.02))
    taxa = pontos([(0, 55), (0.2, 150), (0.55, 115), (0.8, 60)], dur)
    forca = pontos([(0, 0.4), (0.15, 1.0), (0.5, 0.75), (0.85, 0.25), (dur, 0.0)], dur)
    corpo = modos("caixa", 190.0, 26, 0.42, 0.55, -1.8, 0.09, 0.5)
    r = atrito(dur, taxa, corpo, irregular=0.22, forca=forca, toque_ms=0.55, sopro=0.03, peso=0.45)
    ar = varre(ruido(dur, -2), 600.0 + 700.0 * forca, "low", 1.1) * forca
    y = np.zeros(am(dur + 0.02))
    poe(y, normal(trinco), 0.0, 0.55)
    poe(y, normal(r), 0.07, 1.0)
    poe(y, normal(ar), 0.07, 0.14)
    return pb(y, 5200.0, 1)


@som("escada_sobe", pico=-1.5, cauda=0.15)
def escada_sobe():
    """subindo degraus de madeira: quatro passos que sobem de altura e de força."""
    y = np.zeros(am(1.6))
    t = 0.0
    for i, (g_, f0) in enumerate([(0.72, 104.0), (0.82, 112.0), (0.92, 121.0), (1.0, 130.0)]):
        poe(y, _degrau(g_, f0, duro=1.0, t60=1.0, range_=0.10 if i else 0.0), t, 1.0)
        t += [0.30, 0.28, 0.27, 0.0][i]
    return y


@som("escada_desce", pico=-1.5, cauda=0.15)
def escada_desce():
    """descendo degraus de madeira: passos mais rápidos, que descem de altura e de força, e o baque no chão."""
    y = np.zeros(am(1.5))
    t = 0.0
    for i, (g_, f0) in enumerate([(1.0, 138.0), (0.86, 126.0), (0.72, 116.0), (0.58, 108.0)]):
        poe(y, _degrau(g_, f0, duro=1.08, t60=0.95, range_=0.09 if i < 2 else 0.0), t, 1.0)
        t += [0.25, 0.23, 0.22, 0.0][i]
    chao = pb(bate("madeira_oca", f0=75.0, forca=0.5, dur=0.32, duro=0.8), 700.0, 2)
    poe(y, chao, t + 0.08, 1.0)
    return y


@som("trancado", pico=-1.5, cauda=0.08)
def trancado():
    """porta trancada: baque surdo da folha e o trinco raspando, duas tentativas."""
    def batida(f0=76.0, g_=1.0, metal=0.5):
        surdo = pb(bate("madeira_oca", f0=f0, forca=1.0, dur=0.32, duro=0.55, t60=0.8, queda=-3.5), 480.0, 2)
        punho = bate("corpo_mole", f0=90.0, forca=0.5, dur=0.2, duro=0.8)
        tin = junta((bate("trinco", forca=0.42, dur=0.08), 0.0),
                    (bate("ferro_fundido", f0=560.0, forca=0.18, dur=0.12, t60=1.5), 0.02))
        return junta((surdo, 0.0, 1.0), (punho, 0.002, 0.45), (normal(tin), 0.003, 0.55 * metal)) * g_

    y = np.zeros(am(0.75))
    poe(y, batida(76.0, 1.0, 0.5), 0.0, 1.0)
    poe(y, batida(82.0, 0.62, 0.42), 0.2, 1.0)
    return y


def _sininho_telefone(dur=0.38, fA=1860.0, fB=2230.0, batidas=23.0):
    """campainha mecânica: o badalo alterna entre dois sininhos agudos sobre a caixinha de plástico."""
    n = am(dur)
    y = np.zeros(n + am(0.22))
    k, tt = 0, 0.0
    while tt < dur:
        f = (fA if k % 2 == 0 else fB) * (1.0 + g(0.004))
        m = modos("taca", f, 6, 0.11 * u(0.85, 1.15), p=0.75, queda=-2.4, abre=0.003, sorteio=0.12)
        N = am(0.2)
        exc = np.zeros(N)
        pk = pulso(0.45)
        exc[:len(pk)] = pk
        b = normal(modal(exc, m))
        corpo = normal(modal(exc, modos("caixa", 380.0, 8, 0.03, 0.6, -2.0, 0.05, 0.4)))
        i = int(tt * SR)
        k2 = min(len(b), len(y) - i)
        w = 1.0 if k % 2 else 0.82
        y[i:i + k2] += (w * b[:k2] + 0.14 * corpo[:k2])
        tt += (1.0 / batidas) * u(0.95, 1.05)
        k += 1
    return bordas(y, 0.003, 0.09)


@som("tel_brinquedo", pico=-3.0, laco=True)
def tel_brinquedo():
    """telefone de brinquedo AHOY: ring-ring agudo de campainha mecânica, duas vezes, em laço de 3 s."""
    dur = 3.0
    y = np.zeros(am(dur))
    for grupo in (0.02, 1.52):
        for i in range(2):
            poe(y, _sininho_telefone(0.38), grupo + i * 0.44, 1.0, laco=True)
    # alto-falante de brinquedo: banda estreita, ressonâncias de plástico e distorção
    y = alto_falante(y, lo=650.0, hi=6200.0, res=((1650.0, 7.0, 3.0), (2900.0, 5.0, 4.0), (4300.0, 3.0, 6.0)), sat=1.7)
    return y


@som("borracha_arrasta", pico=-3.0, cauda=0.03)
def borracha_arrasta():
    """borracha de apagar arrastada no papel: atrito granulado que prende e solta."""
    dur = 0.55
    t = tempo(dur)
    env = pontos([(0, 0.0), (0.03, 0.6), (0.12, 1.0), (0.28, 0.75), (0.42, 0.9), (0.5, 0.3), (dur, 0.0)], dur)
    gr = estalos(dur, 1400, 400, 5200, (0.001, 0.007), 16, 1.2, env=env)
    corpo = pf(ruido(dur, -2), 280, 3800, 2) * env
    sol = 1.0 + 0.25 * np.sin(2 * np.pi * 47.0 * t + 0.5 * np.sin(2 * np.pi * 3.1 * t)) * (0.5 + 0.5 * lento(dur, 3.0))
    y = (rms1(corpo) + 0.5 * gr) * sol
    return pf(y, 220, 6000, 1)


@som("passo_concreto", pico=-3.0, cauda=0.05)
def passo_concreto():
    """passo em concreto: calcanhar com corpo, poeira seca e a ponta do pé."""
    cal = pb(bate("concreto", f0=u(112, 124), forca=0.95, dur=0.22, duro=1.0, t60=1.2), 1400.0, 2)
    sub = pb(bate("bloco_pedra", f0=u(88, 100), forca=0.55, dur=0.2, duro=0.8, t60=1.0), 500.0, 2)
    poeira = pf(ruido(0.16, -2), 900, 5000, 2) * ad(0.16, 0.004, 0.055)
    ponta = pb(bate("concreto", f0=u(150, 175), forca=0.32, dur=0.14, duro=1.3, t60=0.7), 2000.0, 1)
    y = np.zeros(am(0.3))
    poe(y, cal, 0.0, 1.0)
    poe(y, sub, 0.0, 0.5)
    poe(y, normal(poeira), 0.002, 0.26)
    poe(y, ponta, 0.085, 0.5)
    poe(y, normal(poeira[::1] * 0.4), 0.09, 0.14)
    return y


@som("passo_madeira", pico=-3.0, cauda=0.05)
def passo_madeira():
    """passo em assoalho de madeira: tábua oca, tábua de cima, bico do sapato e um rangido curto."""
    oco = bate("madeira_oca", f0=u(118, 134), forca=0.85, dur=0.32, duro=1.1, t60=0.9)
    tab = bate("tabua", f0=u(205, 240), forca=0.42, dur=0.22, duro=1.25, t60=0.8)
    bico = bate("madeira", f0=u(460, 560), forca=0.3, dur=0.09, duro=1.4)
    corpo = modos("caixa", 230.0, 16, 0.18, 0.5, -2.4, 0.04, 0.5)
    fo = pontos([(0, 0.5), (0.05, 1.0), (0.12, 0.5), (0.2, 0.0)], 0.2)
    r = atrito(0.2, 55.0, corpo, irregular=0.3, forca=fo, toque_ms=0.5, sopro=0.02, peso=0.4)
    return junta((oco, 0.0, 1.0), (tab, 0.004, 0.6), (bico, 0.002, 0.32), (normal(r), 0.03, 0.08))


@som("passo_grama", pico=-3.0, cauda=0.05)
def passo_grama():
    """passo na grama: folhas amassando, terra abafada e nenhum estalo duro."""
    dur = 0.38
    env = pontos([(0, 0.0), (0.018, 0.9), (0.05, 1.0), (0.11, 0.45), (0.2, 0.55), (0.3, 0.2), (dur, 0.0)], dur)
    folhas = estalos(dur, 2600, 1800, 8000, (0.001, 0.006), 16, 1.0, env=env)
    terra = pf(ruido(dur, -3), 160, 1400, 2) * env
    baque = pb(bate("corpo_mole", f0=u(95, 110), forca=0.5, dur=0.14, duro=0.9), 320.0, 2)
    y = np.zeros(am(0.36))
    poe(y, normal(rms1(terra) + 0.55 * folhas), 0.0, 1.0)
    poe(y, baque, 0.012, 0.32)
    return y


@som("barraca_ziper", pico=-1.5, cauda=0.1)
def barraca_ziper():
    """ziper da barraca: puxador, dentes correndo cada vez mais rápido e o batente no fim."""
    dur = 1.05
    t = tempo(dur)
    taxa = pontos([(0, 95), (0.08, 128), (0.6, 150), (0.95, 175), (dur, 120)], dur)
    forca = pontos([(0, 0.5), (0.06, 1.0), (0.75, 0.9), (0.95, 0.7), (dur, 0.0)], dur)
    dentes = modos("bloco", 1500.0, 14, 0.02, 0.4, -1.0, 0.08, 0.4)
    cor = modos("caixa", 760.0, 16, 0.012, 0.5, -1.5, 0.1, 0.4)
    z = normal(atrito(dur, taxa, dentes, irregular=0.13, forca=forca, toque_ms=0.22, sopro=0.0, peso=0.35))
    z2 = normal(atrito(dur, taxa, cor, irregular=0.13, forca=forca, toque_ms=0.3, sopro=0.0, peso=0.4))
    tecido = pf(ruido(dur, -2), 1100, 7000, 2) * forca ** 2
    tecido = rms1(tecido) * (1.0 + 0.3 * np.sin(2 * np.pi * 38.0 * t))
    y = normal(0.62 * z + 0.5 * z2 + 0.12 * tecido) * forca ** 0.5
    cursor0 = bate("plastico_oco", f0=310.0, forca=0.55, dur=0.08, duro=1.1)
    fim = junta((bate("plastico_oco", f0=250.0, forca=0.6, dur=0.1, duro=0.9), 0.0),
                (bate("mdf", f0=180.0, forca=0.4, dur=0.08, duro=0.8), 0.003))
    tot = np.zeros(am(dur + 0.12))
    poe(tot, cursor0, 0.0, 0.6)
    poe(tot, y, 0.035, 1.0)
    poe(tot, fim, dur - 0.04, 0.8)
    return tot


@som("descansar", pico=-3.0, cauda=0.25)
def descansar():
    """descansar: o suspiro que sai devagar e o corpo que assenta no saco de dormir."""
    dur = 1.75
    env = pontos([(0, 0.0), (0.12, 0.35), (0.36, 1.0), (0.72, 0.62), (1.15, 0.3), (1.45, 0.12), (dur, 0.0)], dur)
    f = pontos([(0, 980.0), (0.4, 800.0), (1.1, 520.0), (dur, 380.0)], dur)
    ar = faixa_movel(dur, f, 430.0) + 0.35 * faixa_movel(dur, f * 2.08, 700.0) + 0.18 * faixa_movel(dur, f * 0.5, 260.0)
    ar = pf(ar * env, 180, 5200, 1)
    peito = ruido_vivo(dur, [(110, -3.0, env), (220, -7.0, env), (440, -12.0, env), (880, -19.0, env),
                             (1760, -26.0, env), (3520, -34.0, env)], canais=1)
    y = rms1(ar) + db(-9.0) * rms1(peito)
    tec = rms1(pf(ruido(0.35, -2), 1200, 6000, 2)) * pontos([(0, 0.0), (0.05, 1.0), (0.18, 0.5), (0.35, 0.0)], 0.35)
    z = np.zeros(am(dur))
    poe(z, y, 0.0, 1.0)
    poe(z, normal(tec), 0.0, 0.10)
    poe(z, normal(bate("corpo_mole", f0=70.0, forca=0.4, dur=0.2, duro=0.7)), 0.05, 0.14)
    return z


# ===================================================================== gravação e relatório
def main(argv=None):
    argv = list(sys.argv[1:] if argv is None else argv)
    if "--listar" in argv:
        for n, r in RECEITAS.items():
            print("%-18s %s  %s" % (n, "laço " if r["laco"] else "evento", (r["fn"].__doc__ or "").split("\n")[0]))
        return 0
    nomes = [a for a in argv if not a.startswith("-")] or list(RECEITAS)
    ruins = [n for n in nomes if n not in RECEITAS]
    if ruins:
        print("receita desconhecida:", ", ".join(ruins))
        return 2
    caminho = os.path.join(AQUI, "medidas_fita02.json")
    medidas = {}
    if os.path.exists(caminho):
        try:
            with open(caminho, encoding="utf-8") as f:
                medidas = json.load(f)
        except ValueError:
            medidas = {}
    for nome in nomes:
        r = RECEITAS[nome]
        semear(nome)
        x = r["fn"]()
        if r["fade"]:
            # o Vorbis reconstrói mal os blocos das pontas (sobra degrau na emenda do laço):
            # um fade curto nas duas pontas zera o conteúdo ali e mata o clique da volta.
            x = bordas(x, r["fade"], r["fade"])
        m = gravar(nome, x, alvo=r["alvo"], pico=r["pico"], laco=r["laco"], cauda=r["cauda"])
        medidas[nome] = m
        if r["laco"]:
            extra = "emenda=%5s degrau=%6s" % (m.get("emenda", "-"), m.get("degrau", "-"))
        else:
            extra = "ponta=%6s" % m.get("ponta", "-")
        print("%-17s dur=%6.2fs ch=%d lufs=%6.1f pico=%5.1f centro=%5dHz dc=%.4f  %s"
              % (nome, m["dur"], m["canais"], m["lufs"], m["pico"], m["centro"], m["dc"], extra), flush=True)
    with open(caminho, "w", encoding="utf-8", newline="\n") as f:
        json.dump(medidas, f, ensure_ascii=False, indent=1, sort_keys=True)
        f.write("\n")
    return 0


if __name__ == "__main__":
    sys.exit(main())
