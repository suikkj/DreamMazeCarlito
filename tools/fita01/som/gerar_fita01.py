#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""Sons do Andar 1 da Fita 01 (Túnel viário).  -> assets/fita01/som/<nome>.ogg
  C:/Python312/python.exe tools/fita01/som/gerar_fita01.py [nome ...]"""
import json
import os
import sys
from concurrent.futures import ProcessPoolExecutor

import numpy as np

AQUI = os.path.dirname(os.path.abspath(__file__))
RAIZ = os.path.abspath(os.path.join(AQUI, "..", "..", ".."))
sys.path.insert(0, os.path.join(RAIZ, "tools", "fita02", "som"))
import sintese as sx  # noqa: E402

sx.SR = 44100
import voz  # noqa: E402
from sintese import (Cena, ad, alto_falante, am, atrito, bate, bordas, db, estalos, fecha, g, gota, gravar, instantes, junta, lento,  # noqa: E402
                     longe, modal, modos, motor, na_sala, normal, pa, pb, pf, poe, pontos, rms1, rola, ruido, ruido_vivo, satura, semear, tempo, u, vento, zumbido)

SR = 44100
PASTA = os.path.join(RAIZ, "assets", "fita01", "som")
R = {}
sx.SALAS["tunel"] = ((150, 14, 7), 4.6, "duro")
sx.SALAS["galeria"] = ((24, 60, 4), 2.2, "metal")


def som(nome, pico=-1.5, lufs=None, laco=False, canais=1, cauda=None):
    def deco(fn):
        R[nome] = dict(fn=fn, pico=pico, alvo=lufs, laco=laco, canais=canais, cauda=cauda)
        return fn
    return deco


def seno(f, dur):
    f = np.broadcast_to(np.asarray(f, float), am(dur))
    return np.sin(2 * np.pi * np.cumsum(f) / SR)


# ================================================================ a van
def _diesel(dur, rpm, circ=True, vel=None):
    """quatro cilindros: explosões irregulares num bloco de ferro, a válvula batendo e o escapamento"""
    n = am(dur)
    v = np.ones(n) if vel is None else vel
    f = rpm / 60 * 2                                   # explosões por segundo
    y = np.zeros(n)
    bloco = [bate("ferro_fundido", f0=float(u(150, 210)), forca=1, dur=.10) for _ in range(6)]
    tuc = [bate("bloco_pedra", f0=float(u(52, 64)), forca=1, dur=.16) for _ in range(6)]
    t, k = 0.0, 0
    total = int(round(dur * f))
    passo = dur / total
    cil = [1.0, .82, .94, .72]
    while (k < total) if vel is None else (t < dur - .02):
        a = cil[k % 4] * float(u(.82, 1.1))
        poe(y, tuc[k % 6], t, a, laco=circ)
        poe(y, pa(bloco[(k * 5) % 6], 500), t + .004, .20 * a, laco=circ)
        k += 1
        t = k * passo if vel is None else t + passo / max(.2, float(v[min(n - 1, int(t * SR))]))
    esc = pb(ruido(dur, -4), 240, 2, circ) * (.6 + .4 * np.abs(seno(fecha(f / 2, dur) if circ else f / 2 * v, dur)))
    lata = pf(ruido(dur, -1), 900, 3800, 1, circ) * (.3 + .7 * np.abs(seno(fecha(f, dur) if circ else f * v, dur)) ** 4)
    return rms1(rms1(y) + .55 * rms1(esc) + .09 * rms1(lata))


@som("van_motor", lufs=-21, laco=True)
def _():
    return pb(_diesel(6.0, 780), 5200, 1, True)


@som("radio_chiado", lufs=-26, laco=True)
def _():
    d = 11.0
    chia = pf(ruido(d, -1), 350, 4800, 1, True) * lento(d, .8, .45, 1.0)
    apito = .10 * seno(1450 + 380 * (lento(d, .25) - .5), d) * lento(d, .3, 0, 1, 2)
    x = rms1(chia) + apito
    for t0, s in ((2.1, 7), (7.0, 5)):
        x = junta((x, 0.0), (rms1(voz.fala(s, f0=118, veloc=1.05, entona=.08)), t0, .42), dur=d)
    x += .7 * rms1(estalos(d, 9, 700, 5000, circ=True)) * lento(d, .5, 0, 1, 3)
    return alto_falante(x, 330, 4200, sat=1.8, circ=True)


@som("van_porta_abre", pico=-3)
def _():
    return junta((bate("trinco", forca=.8), 0), (bate("chapa_fina", f0=260, forca=.5), .02), (bate("trinco", f0=980, forca=.7), .07),
                 (atrito(.55, pontos([(0, 90), (.3, 150), (.55, 70)], .55), modos("chapa", 330, 18, .10), .2, forca=ad(.55, .1, .3)), .16, .22), (bate("borracha", forca=.4), .10))


@som("van_porta_fecha", pico=-2)
def _():
    x = junta((bate("chapa", f0=78, forca=1.0, t60=.5), .02), (bate("bloco_pedra", f0=70, forca=.8), .02), (bate("trinco", forca=.6), .035), (bate("chapa_fina", forca=.35, t60=.5), .05), (bate("vidro", f0=620, forca=.10, t60=.3), .03))
    return na_sala(x, "tunel", 3.0, molhado=.5)


@som("van_passa", pico=-3)
def _():
    d = 6.4
    v = pontos([(0, 2.1), (3.2, 2.35), (4.4, 2.0), (6.4, 1.75)], d)
    y = _diesel(d, 780, False, v)
    vento_ = rms1(pf(ruido(d, -3), 120, 1800, 1))
    forca = pontos([(0, .03), (2.0, .16), (3.6, .85), (4.3, 1.0), (4.9, .55), (6.4, .06)], d)
    seco = (y + .5 * vento_) * forca
    boca = na_sala(seco, "tunel", 26, molhado=1.4)[:len(seco) + am(2.0)]
    m = np.zeros(len(boca))
    k = pontos([(0, .0), (3.7, .0), (4.4, 1.0), (d, 1.0)], d)
    m[:len(seco)] = seco * (1 - .75 * k)
    kk = np.ones(len(boca))
    kk[:len(k)] = k
    return m + boca * kk * 1.4


@som("freada", pico=-1.5)
def _():
    d = 3.1
    n = am(d)
    env = pontos([(0, 0), (.06, 1), (1.9, .85), (2.7, .6), (3.02, .35), (3.1, 0)], d)
    y = np.zeros(n)
    for f0, a in ((742, 1.0), (1016, .75), (1375, .42), (556, .45)):       # quatro pneus, cada um no seu tom
        f = f0 * pontos([(0, 1.05), (1.2, 1.0), (2.6, .90), (3.1, .78)], d) * (1 + .012 * (lento(d, 9) - .5) + .004 * ruido(d, -2) / 2)
        am_ = .55 + .45 * lento(d, 14)
        s = seno(f, d) + .45 * seno(f * 2.01, d) + .22 * seno(f * 3.02, d)
        y += a * satura(s, 1.6) * am_
    chia = rms1(pf(ruido(d, -1), 600, 5200, 1))
    ronco = rms1(pb(ruido(d, -4), 140))
    seco = (rms1(y) + .40 * chia + .55 * ronco) * env
    return na_sala(seco, "tunel", 34, molhado=1.25)                          # e para de repente: nenhuma batida


# ================================================================ lâmpadas, refletor, força
@som("lampada_apaga", pico=-3)
def _():
    x = junta((bate("chapa_fina", f0=310, forca=1.0, t60=.6), 0), (bate("trinco", f0=900, forca=.9), .004), (bate("ferro_fundido", f0=240, forca=.6), .009),
              (zumbido(.32, 120, (1, .7, .5, .35, .3), circ=False) * ad(.32, .002, .10), .01, .18))
    return na_sala(x, "tunel", 11, molhado=1.5)


@som("lampada_acende", pico=-3)
def _():
    d = 1.6
    z = zumbido(d, 120, (1, .8, .6, .5, .4, .3), circ=False) * pontos([(0, 0), (.05, 1), (.3, .35), (.5, .8), (1.6, 0)], d)
    x = junta((bate("chapa_fina", f0=250, forca=1.0, t60=.7), 0), (bate("ferro_fundido", f0=200, forca=.8), .006), (z, .02, .20), (bate("vidro", f0=2300, forca=.07), .30), (bate("vidro", f0=2700, forca=.05), .62))
    return na_sala(x, "tunel", 12, molhado=1.3)


@som("refletor_liga", pico=-1.5)
def _():
    x = junta((bate("chapa", f0=82, forca=1.0, t60=.7), 0), (bate("ferro_fundido", f0=170, forca=1.0), .004), (bate("trinco", forca=.7), .05), (bate("bloco_pedra", f0=60, forca=.9), 0),
              (zumbido(1.5, 60, (1, .9, .7, .6, .4, .4, .3), circ=False) * pontos([(0, 1), (.2, .5), (1.5, 0)], 1.5), .03, .16), (atrito(.5, 1900, modos("taca", 3100, 8, .3), .3, forca=ad(.5, .15, .2)), .08, .05))
    return na_sala(x, "tunel", 14, molhado=1.5)


@som("refletor_desliga", pico=-2)
def _():
    tique = [(bate("chapa_fina", f0=float(u(900, 1500)), forca=float(u(.05, .12)), t60=.3), t) for t in (.7, 1.0, 1.42, 1.95, 2.6)]
    return na_sala(junta((bate("chapa", f0=95, forca=1.0, t60=.6), 0), (bate("ferro_fundido", f0=190, forca=.9), .003), (bate("trinco", forca=.5), .03), *tique), "tunel", 9, molhado=1.4)


@som("claquete", pico=-1.5)
def _():
    x = junta((bate("tabua", f0=310, forca=1.0, duro=2.2), 0), (bate("madeira", f0=620, forca=.8, duro=2.5), .0015), (bate("madeira", f0=430, forca=.25), .034))
    return na_sala(x, "tunel", 8, molhado=1.6)


@som("comporta", pico=-1.0)
def _():
    d = 2.1
    solta = junta((bate("ferro_fundido", f0=180, forca=1.0), 0), (bate("chapa", f0=60, forca=.7), .02))
    corre = rola(1.45, pontos([(0, .2), (.6, .8), (1.45, 1.6)], 1.45), modos("chapa", 70, 34, .30), 7.0, .8, 60, 2400)
    corrente = estalos(1.45, 46, 900, 5200, (.01, .05)) * pontos([(0, .4), (1.45, 1)], 1.45)
    boom = junta((bate("chapa", f0=34, forca=1.0, t60=2.4, dur=3.0), 0), (bate("bloco_pedra", f0=38, forca=1.0, t60=2.0), 0), (bate("chapa", f0=71, forca=.6, t60=1.8, dur=2.4), .012), (bate("chapa_fina", f0=130, forca=.35, t60=1.6), .05))
    seco = junta((solta, 0.0, .5), (rms1(corre) * .10, .62), (rms1(corrente) * .05, .62), (boom, d, 1.0))
    return na_sala(satura(seco, 1.3), "tunel", 60, molhado=1.5)


# ================================================================ a marca
@som("voz_da_marca", pico=-2)
def _():
    """ninguém: três vozes na mesma frase, sem palavra que se entenda, saindo do próprio refletor"""
    d = 2.6
    x = np.zeros(am(d))
    for f0, trato, a in ((88, .92, 1.0), (89.5, .90, .7), (176, 1.05, .22)):
        semear("voz_da_marca")                                             # as três dizem as mesmas sílabas
        poe(x, rms1(voz.fala(7, f0=f0, trato=trato, veloc=.86, entona=.05, ar=.10)), .05, a)
    x = pf(x, 90, 4200, 1)
    return na_sala(satura(normal(x), 1.4), "tunel", 7, molhado=1.8)


# ================================================================ ventilação e lugares
@som("ventilador_gira", lufs=-19, laco=True)
def _():
    d = 4 * 2 * np.pi / 3.8175                                             # quatro voltas de pá, emenda exata
    n = am(d)
    ph = np.linspace(0, 2 * np.pi * 20, n, endpoint=False)                 # vinte passagens de pá
    corta = (.5 + .5 * np.cos(ph)) ** 2.2
    volta = 1 + .22 * np.cos(ph / 5)                                       # uma pá é mais pesada
    grave = rms1(pb(ruido(d, -4), 170, 2, True)) * (.35 + corta * volta)
    ar = rms1(pf(ruido(d, -2), 160, 1500, 1, True)) * (.18 + .95 * corta * volta)
    ima = zumbido(d, 60, (1, .8, .3, .4, .12, .1))
    mancal = rms1(pf(ruido(d, 0), 1800, 4200, 1, True)) * (.5 + .5 * np.cos(ph / 5 + 1)) ** 6
    return rms1(grave) + .62 * rms1(ar) + .28 * rms1(ima) + .07 * mancal


@som("amb_tunel", lufs=-27, laco=True, canais=2)
def _():
    d = 38.0
    c = Cena(d)
    c.cama(ruido_vivo(d, [(35, 90, 0), (90, 240, -5), (240, 700, -15)]), -2)
    c.cama(vento(d, None, .5, .25), -11)
    for f, a in ((58.5, -14), (87.2, -20), (116.8, -23)):                   # o tubo tem nota
        c.cama(seno(fecha(f, d), d) * lento(d, .09, .25, 1), a)
    c.cama(zumbido(d, 120, (1, .5, .4, .2, .2)), -27)
    for t in instantes(d, 9, .4):
        c.poe(gota(float(u(1.4, 3.0)), float(u(.4, .9))), t, -21, float(u(-.8, .8)), "tunel", float(u(9, 40)))
    for t in instantes(d, 3, .5):                                           # alguma coisa de metal assenta, longe
        c.poe(bate("chapa", f0=float(u(48, 75)), forca=.8, t60=1.5), t, -27, float(u(-.7, .7)), "tunel", float(u(60, 110)))
    return c.y


@som("amb_galeria", lufs=-24, laco=True, canais=2)
def _():
    d = 26.0
    c = Cena(d)
    c.cama(ruido_vivo(d, [(40, 120, 0), (120, 420, -4), (420, 1600, -14)]), -3)
    c.cama(motor(d, 24.5, 5, .3, 10), -14)
    c.cama(motor(d, 24.1, 5, .3, 10), -16)
    c.cama(pf(ruido(d, -1), 300, 900, 1, True) * lento(d, .4, .3, 1), -15)
    for t in instantes(d, 6, .4):
        c.poe(bate("chapa_fina", f0=float(u(120, 220)), forca=.6, t60=1.2), t, -26, float(u(-.8, .8)), "galeria", float(u(8, 26)))
    return c.y


def faz(nome):
    r = R[nome]
    semear("f01_" + nome)
    x = r["fn"]()
    if r["laco"]:
        q = .05 if r["canais"] == 2 else .004
        x = bordas(x, q, q)
    os.makedirs(PASTA, exist_ok=True)
    return gravar(nome, x, alvo=r["alvo"], pico=r["pico"], laco=r["laco"], canais=r["canais"], pasta=PASTA, cauda=r["cauda"])


def main():
    nomes = [x for x in sys.argv[1:] if x in R] or list(R)
    med, ruins = {}, 0
    with ProcessPoolExecutor(min(14, len(nomes))) as ex:
        for n, f in {n: ex.submit(faz, n) for n in nomes}.items():
            try:
                m = f.result()
                med[n] = m
                print("%-18s dur=%6.2f ch=%d lufs=%6.1f pico=%5.1f centro=%5d emenda=%s" % (n, m["dur"], m["canais"], m["lufs"], m["pico"], m["centro"], m.get("emenda", "")), flush=True)
            except Exception as e:  # noqa: BLE001
                ruins += 1
                print("FALHOU %-18s %s: %s" % (n, type(e).__name__, e), flush=True)
    print("feitos %d, falhas %d" % (len(med), ruins))
    return 1 if ruins else 0


if __name__ == "__main__":
    sys.exit(main())
