#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""Sons da Fita 02, segunda leva: vozes sem palavras, ambiência de cada andar, trilha (sempre a canção da Oribela),
passos das criaturas, objetos e os efeitos dos fliperamas.  -> assets/fita02/som/<nome>.ogg

  C:/Python312/python.exe tools/fita02/som/gerar_fita02b.py [nome ...]      sem nome: gera todos, em paralelo
  C:/Python312/python.exe tools/fita02/som/gerar_fita02b.py --listar
"""
import json
import os
import sys
from concurrent.futures import ProcessPoolExecutor

import numpy as np

AQUI = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, AQUI)
import sintese as sx  # noqa: E402

sx.SR = 44100
import voz  # noqa: E402
from sintese import (Cena, ad, alto_falante, am, arco, atrito, bate, bolhas, bordas, caixinha, cancao, corda, cordas_amostra, db,  # noqa: E402,F401
                     estalos, estereo, fecha, fita, g, gota, gravar, hz, instantes, junta, lento, limita, longe, logu, modal, modos, motor,
                     na_sala, normal, pa, pb, pf, piano, poe, pontos, pulso, rajadas, reator, respingo, rms1, rola, ruido, ruido_vivo,
                     satura, semear, tempo, telefone, tubo_orgao, u, uivo, um_de, varre, vento, vibrafone, zumbido)

SR = 44100
R = {}


def som(nome, pico=-1.5, lufs=None, laco=False, canais=1, cauda=None):
    def deco(fn):
        R[nome] = dict(fn=fn, pico=pico, alvo=lufs, laco=laco, canais=canais, cauda=cauda)
        return fn
    return deco


def amb(nome, lufs=-24.0):
    return som(nome, pico=-3.0, lufs=lufs, laco=True, canais=2)


def mus(nome, lufs=-20.0, laco=True):
    return som(nome, pico=-1.5, lufs=lufs, laco=laco, canais=2, cauda=None if laco else 1.6)


def seno(f, dur):
    f = np.broadcast_to(np.asarray(f, float), am(dur))
    return np.sin(2 * np.pi * np.cumsum(f) / SR)


def passaro(f=3900.0, n=4, jeito=0):
    """um canto curto de passarinho"""
    y = np.zeros(am(1.6))
    t = 0.0
    for i in range(n):
        d = float(u(0.05, 0.13))
        k = am(d)
        q = np.linspace(0, 1, k)
        f0 = f * float(u(0.88, 1.12))
        c = f0 * (1 + (0.22 * np.sin(np.pi * q) if jeito == 0 else 0.3 * (1 - q) if jeito == 1 else 0.06 * np.sin(2 * np.pi * q * 6)))
        poe(y, np.sin(2 * np.pi * np.cumsum(c) / SR) * np.sin(np.pi * q) ** 0.8, t, float(u(0.5, 1)))
        t += d + float(u(0.02, 0.09))
    return normal(y)


def goteja(c, dur, sala, taxa, dB=-16, raio=(1.0, 3.2)):
    for t in instantes(dur, max(1, int(dur * taxa)), 0.4):
        c.poe(gota(float(u(*raio)), float(u(0.4, 1.0))), t, dB, float(u(-0.8, 0.8)), sala, float(u(4, 18)))


# ================================================================ vozes (o texto está na tela; aqui só há gente falando)
def _fone(x):
    return telefone(x, chiado=-38, aspero=1.7, estalo=0.3)


for _i in range(8):
    @som("voz_%d" % (_i + 1), pico=-2, lufs=-19)
    def _v(i=_i):
        """a voz do telefone: homem calmo, perto demais do bocal"""
        return _fone(voz.fala(7 + (i * 5) % 7, 92 + (i % 3) * 5, 0.94, 0.86, 0.11, 0.09, pergunta=i in (2, 6)))
for _i in range(4):
    @som("atendente_%d" % (_i + 1), pico=-2, lufs=-19)
    def _v(i=_i):
        """o Atendente: educado, sorrindo, um pouco agudo"""
        return _fone(voz.fala(8 + i * 2, 138 + i * 4, 1.07, 1.12, 0.26, 0.05, pergunta=i % 2 == 1))
for _i in range(4):
    @som("aurora_%d" % (_i + 1), pico=-4)
    def _v(i=_i):
        """a mãe: morna, sem pressa, dentro de casa"""
        x = voz.fala(7 + (i * 3) % 6, 196 + i * 6, 1.17, 0.84, 0.21, 0.08, pergunta=i in (0, 2))
        return na_sala(pb(x, 6500, 1), "cozinha", 1.3, 0, 0.5)
for _i in range(5):
    @som("magrelo_%d" % (_i + 1), pico=-3)
    def _v(i=_i):
        """o Magrelo: a voz do Carlito repetida por uma caixinha de som gasta"""
        x = voz.fala(6 + (i * 4) % 6, 118 + (i % 2) * 6, 1.0, 1.0, 0.18, 0.06, 0.5)
        x = fita(alto_falante(x, 320, 3600, sat=2.6), onda=0.022, treme=0.004, sat=2.2, agudo=3400, chiado=-34, falhas=1.6)
        if i in (1, 3):      # engasga e repete o começo
            k = am(0.23)
            x = np.concatenate([x[:k], x[:k], x[:k], x])
        return na_sala(x, "patio", 5.0, 0, 0.55)
for _i in range(3):
    @som("professora_%d" % (_i + 1), pico=-3)
    def _v(i=_i):
        """a Professora: seca, no quadro, de costas"""
        return na_sala(voz.fala(5 + i * 3, 178 + i * 8, 1.13, 1.05, 0.15, 0.06, 0.2, pergunta=i == 1), "sala_aula", 4.0, 0, 0.8)


@som("cantarola_aurora", pico=-4, laco=False)
def _():
    """a mãe cantarola a mão direita da canção na cozinha"""
    n = cancao("dorme", "direita", 76)[:22]
    n = [(a, d, m - 5) for a, d, m in n]
    return na_sala(voz.cantarola(n, 1.16, "m", 0.011, 0.09), "cozinha", 2.4, 0, 0.7)


@som("torcida", pico=-3, lufs=-24, laco=True)
def _():
    """torcida gravada saindo dos alto-falantes do ginásio, muito baixa"""
    d = 24.0
    x = voz.burburinho(d, 22) + 0.5 * normal(pf(ruido(d, -3), 400, 2600)) * (0.3 + 0.7 * lento(d, 0.12, curva=2))
    return na_sala(alto_falante(x, 300, 3800, circ=True), "ginasio", 26, 0, 1.0, circ=True)


# ================================================================ ambiências
@amb("amb_campo", -25)
def _():
    """lado de fora: vento de verdade, capim, passarinho longe. O primeiro lugar aberto do jogo"""
    d = 40.0
    r = rajadas(d, 0.10, 0.2, 1.3)
    c = Cena(d).cama(rms1(vento(d, r, -5, 0.9, 2)), 0)
    c.cama(estereo(estalos(d, 260, 2600, 9500, (0.002, 0.007), env=r + 0.05, circ=True)) * (0.25 + 0.75 * r)[:, None], -13)
    c.cama(rms1(uivo(d, r, 300, 120, 40, 0.55)), -27)
    for t in instantes(d, 9, 1.8):
        c.poe(passaro(float(u(3000, 5200)), int(u(2, 7)), int(u(0, 3))), t, -19, float(u(-0.9, 0.9)), "rua", float(u(28, 70)), 0.4)
    return c.y


@amb("amb_rua", -25)
def _():
    """rua da escola à noite: garoa, poste zumbindo, a cidade que não existe lá longe"""
    d = 36.0
    c = Cena(d).cama(ruido_vivo(d, [(60, 0, lento(d, 0.1, 0.5)), (130, -4, lento(d, 0.1, 0.5)), (300, -13, None), (900, -26, None)]), 0)
    c.cama(estereo(estalos(d, 420, 2400, 9000, (0.001, 0.005), circ=True)), -15)
    c.cama(estereo(rms1(zumbido(d, 60, (0.3, 1, 0.3, 0.5, 0.2, 0.3)))), -24)
    for t in instantes(d, 15, 0.7):
        c.poe(gota(float(u(1.5, 3.5)), 0.6), t, -17, float(u(-0.9, 0.9)), "rua", float(u(5, 20)))
    return c.y


@amb("amb_escola", -26)
def _():
    """corredor vazio de escola: lâmpada, relógio de parede, cano"""
    d = 32.0
    c = Cena(d).cama(ruido_vivo(d, [(70, 0, None), (150, -5, None), (420, -18, None), (1500, -34, None)]), 0)
    c.corre(rms1(reator(d, 120)), "escola", 7, 0.3, -17)
    for i in range(int(d)):
        c.poe(bate("trinco", 2100 if i % 2 else 1750, 0.5, 0.08), i + 0.02, -15, -0.35, "escola", 9)
    for t in instantes(d, 5, 2.5):
        c.poe(bate("cano", float(u(240, 420)), 0.6), t, -15, float(u(-0.8, 0.8)), "escola", float(u(14, 34)))
    return c.y


@amb("amb_ruido", -19)
def _():
    """sala de ruído: doze aparelhos ligados juntos"""
    d = 24.0
    c = Cena(d)
    for i in range(12):
        t = i % 4
        if t == 0:
            x = pf(ruido(d, 0), 900 + 200 * i, 6500)
        elif t == 1:
            x = alto_falante(voz.burburinho(d, 3), 350, 3200, circ=True)
        elif t == 2:
            x = zumbido(d, 60 * (1 + i // 4), treme=0.1) + 0.2 * seno(fecha(1000 + 130 * i, d), d) * (np.sin(2 * np.pi * fecha(0.7, d) * tempo(d)) > 0)
        else:
            x = motor(d, 18 + i, 5)
        c.corre(rms1(x), "sala_aula", 2 + i * 0.4, float(u(-0.95, 0.95)), -6 - float(u(0, 5)), 0.6)
    return c.y


@amb("amb_piscinas", -25)
def _():
    """água presa num galpão de azulejo: marola, bomba embaixo do chão, pingo"""
    d = 36.0
    m = lento(d, 0.35, 0.15)
    c = Cena(d).cama(ruido_vivo(d, [(48, 0, None), (110, -7, m), (260, -13, m), (700, -20, m), (1800, -27, m)]), -3)
    c.corre(rms1(bolhas(d, 13, (1.6, 8), (0, 0.12), env=m, circ=True)), "piscina", 10, 0.0, -11)
    c.cama(estereo(rms1(motor(d, 24, 0, 0.2))), -19)
    goteja(c, d, "piscina", 0.7, -12)
    return c.y


@amb("amb_shopping", -25)
def _():
    """átrio de 28 metros: ar-condicionado, escada rolante e música de elevador que ninguém desligou"""
    d = 48.0
    c = Cena(d).cama(ruido_vivo(d, [(55, 0, None), (120, -3, None), (260, -10, lento(d, 0.1, 0.6)), (700, -20, None), (2200, -33, None)]), 0)
    c.corre(rms1(motor(d, 12, 24, 0.5)), "atrio", 18, -0.5, -17)
    m = np.zeros(am(d))
    ac = [(53, 60, 64, 67), (50, 57, 60, 65), (55, 58, 62, 65), (48, 58, 64, 67)]
    for i in range(16):
        for k, n in enumerate(ac[i % 4]):
            poe(m, tubo_orgao(n, 3.1, "flauta", 0.3), i * 3.0, 0.20, True)
        for k in range(3):
            if u() < 0.75:
                poe(m, vibrafone(um_de(ac[i % 4]) + 12, 0.5, 2.4), i * 3.0 + k + float(um_de([0, 0.5])), 0.5, True)
    c.corre(rms1(alto_falante(m, 260, 4200, sat=1.4, circ=True)), "atrio", 24, 0.25, -11)
    return c.y


@amb("amb_garagem", -25)
def _():
    """garagem baixa: exaustor longe, pingo em poça"""
    d = 30.0
    c = Cena(d).cama(ruido_vivo(d, [(45, 0, None), (95, -4, None), (210, -13, None), (600, -27, None)]), 0)
    c.corre(rms1(motor(d, 9, 6, 0.7)), "garagem", 34, 0.6, -16)
    goteja(c, d, "garagem", 0.35, -10)
    return c.y


@amb("amb_praia", -23)
def _():
    """a praia sem mar: vento seco de galpão e a mesma onda gravada, sempre do mesmo tamanho"""
    d = 32.0
    r = rajadas(d, 0.08, 0.35, 1.2)
    k = 8.0
    q = tempo(k) / k
    e = np.clip(q / 0.34, 0, 1) ** 2.2 * np.clip((0.86 - q) / 0.45, 0, 1) ** 1.3
    o = molda_onda(k) * e
    x = np.tile(alto_falante(o, 180, 5200, sat=1.8), 4)
    c = Cena(d).cama(rms1(vento(d, r, -4, 0.35, 2)), -5)
    c.corre(rms1(x), "cupula", 16, -0.3, -3, 0.8)
    c.cama(estereo(estalos(d, 90, 3500, 11000, (0.001, 0.004), env=r + 0.05, circ=True)), -27)
    return c.y


def molda_onda(k):
    b = ruido(k, -3)
    return varre(b, pontos([(0, 500), (0.3 * k, 3800), (0.5 * k, 2600), (k, 500)], k), "low")


@amb("amb_farol", -25)
def _():
    """dentro do farol: o motor da lente dá uma volta a cada doze segundos"""
    d = 24.0
    c = Cena(d).cama(ruido_vivo(d, [(50, 0, None), (120, -6, None), (330, -16, None), (1200, -32, None)]), 0)
    v = 0.55 + 0.45 * np.sin(2 * np.pi * tempo(d) / 12.0)
    c.corre(rms1(motor(d, 7.5, 9, 0.8) * v), "torre", 5, 0.2, -9)
    for t in (0.6, 12.6):
        c.poe(bate("ferro_fundido", 210, 0.8), t, -11, 0.3, "torre", 6)
    c.cama(rms1(vento(d, rajadas(d, 0.1, 0.3), -3, 0.4, 2)), -13)
    return c.y


@amb("amb_hotel", -27)
def _():
    """corredor de carpete: quase nada, e um telefone tocando atrás de uma porta que nunca é a sua"""
    d = 40.0
    c = Cena(d).cama(ruido_vivo(d, [(60, 0, None), (130, -4, None), (300, -14, lento(d, 0.1, 0.6)), (900, -28, None)]), 0)
    for t in (6.0, 25.0):
        z = junta((_trim(1.1), 0), (_trim(1.1), 1.9), dur=3.4)
        c.poe(pb(z, 900, 2), t, -9, float(u(-0.7, 0.7)), "hotel", 24)
    c.cama(estereo(rms1(zumbido(d, 60))), -22)
    return c.y


def _trim(dur, f=1350.0):
    """campainha de telefone de mesa"""
    n = int(dur * 24)
    y = np.zeros(am(dur + 0.9))
    for i in range(n):
        poe(y, bate("latao", f if i % 2 else f * 1.19, float(u(0.7, 1)), 0.9), i / 24.0, 0.4)
    return normal(y)


@amb("amb_obra", -25)
def _():
    """andar em obra: vento no concreto, lona batendo"""
    d = 32.0
    r = rajadas(d, 0.14, 0.15, 1.5)
    c = Cena(d).cama(rms1(vento(d, r, -2, 0.6, 2)), -2)
    c.corre(rms1(pa(estalos(d, 60, 500, 4200, (0.004, 0.03), env=r ** 2 + 0.02, circ=True), 300, circ=True)), "obra", 9, 0.5, -13)
    for t in instantes(d, 5, 2):
        c.poe(bate("cano", float(u(180, 380)), 0.5), t, -13, float(u(-0.8, 0.8)), "obra", float(u(10, 30)))
    return c.y


@amb("amb_telefonia", -24)
def _():
    """central telefônica: relés, gente demais falando dentro dos fios"""
    d = 30.0
    c = Cena(d).cama(ruido_vivo(d, [(60, 0, None), (120, -2, None), (400, -14, None), (2500, -30, None)]), -2)
    c.corre(rms1(telefone(voz.burburinho(d, 10), -34, circ=True)), "telefonia", 5, -0.3, -13)
    for t in instantes(d, 130, 0.03):
        c.poe(bate("trinco", float(u(1100, 2600)), float(u(0.2, 1)), 0.06), t, -15, float(u(-0.95, 0.95)), "telefonia", float(u(2, 14)))
    return c.y


@amb("amb_fliperama", -24)
def _():
    """salão de máquinas dormindo: ventoinhas, fontes e uma musiquinha de atração lá no fundo"""
    d = 40.0
    c = Cena(d).cama(ruido_vivo(d, [(60, 0, None), (120, -1, None), (240, -9, None), (800, -19, None), (3000, -30, None)]), 0)
    c.cama(estereo(rms1(zumbido(d, 60, (0.2, 1, 0.1, 0.6, 0.1, 0.4)))), -17)
    for t in instantes(d, 6, 4.5):
        b = np.zeros(am(2.6))
        for i, n in enumerate(um_de([(72, 76, 79, 84, 79, 84), (69, 72, 76, 81, 76, 72), (77, 77, 84, 82, 79, 77)])):
            poe(b, _q(hz(n), 0.11), i * 0.14, 0.7)
        c.poe(alto_falante(b, 300, 4600), t, -9, float(u(-0.9, 0.9)), "fliperama", float(u(14, 34)))
    return c.y


@amb("amb_espelhos", -26)
def _():
    """casa dos espelhos: vidro cantando muito baixo"""
    d = 32.0
    c = Cena(d).cama(ruido_vivo(d, [(50, 0, None), (110, -6, None), (400, -22, None)]), -2)
    for f, p in ((523.3, -0.6), (554.4, 0.5), (830.6, 0.1), (1244.5, -0.2)):
        c.corre(seno(fecha(f, d), d) * lento(d, 0.12, 0, 1, 2.5), "banheiro", 2.5, p, -17, 1.0)
    for t in instantes(d, 6, 3):
        c.poe(bate("vidro", float(u(1300, 2800)), 0.4), t, -19, float(u(-0.9, 0.9)), "corredor", float(u(8, 22)))
    return c.y


@amb("amb_boliche", -25)
def _():
    d = 30.0
    c = Cena(d).cama(ruido_vivo(d, [(55, 0, None), (130, -4, None), (420, -15, None), (1800, -31, None)]), 0)
    c.corre(rms1(motor(d, 15, 0, 0.5)), "boliche", 16, 0.4, -14)
    for t in instantes(d, 3, 6):
        c.poe(rola(2.2, pontos([(0, 0.6), (2.2, 0.15)], 2.2), modos("caixa", 118, 24, 0.13), 2.4, 0.3), t, -16, float(u(-0.7, 0.7)), "boliche", 22)
    return c.y


@amb("amb_domingo", -25)
def _():
    """domingo de manhã no conjunto: pardais, rádio de vizinho, louça, criança longe"""
    d = 44.0
    c = Cena(d).cama(ruido_vivo(d, [(70, 0, lento(d, 0.1, 0.5)), (160, -5, None), (450, -15, None), (1500, -28, None)]), -2)
    for t in instantes(d, 34, 0.25):
        c.poe(passaro(float(u(3400, 5600)), int(u(1, 5)), int(u(0, 3))), t, -15, float(u(-0.95, 0.95)), "predios", float(u(14, 45)))
    m = np.zeros(am(d))
    for i in range(int(d / 2)):
        for n in ((53, 60, 65), (50, 57, 62), (55, 59, 65), (48, 58, 64))[i // 2 % 4]:
            poe(m, corda(hz(n), 1.6, 1.2, 0.5) + 0.0, i * 2.0 + float(u(0, 0.02)), 0.5, True)
            poe(m, corda(hz(n + 12), 0.8, 0.6, 0.6), i * 2.0 + 1.0, 0.35, True)
    c.corre(rms1(alto_falante(m, 350, 3400, circ=True)), "predios", 32, -0.6, -13, 0.8)
    for t in instantes(d, 7, 2):
        c.poe(bate(um_de(["porcelana", "ceramica", "aco_barra"]), None, 0.6), t, -17, float(u(-0.8, 0.8)), "predios", float(u(12, 30)))
    for t in instantes(d, 4, 6):
        c.poe(voz.fala(int(u(4, 9)), float(u(290, 360)), 1.32, 1.3, 0.4), t, -16, float(u(-0.9, 0.9)), "predios", float(u(40, 70)))
    return c.y


@amb("amb_apto", -27)
def _():
    """cozinha da mãe: geladeira, relógio, panela no fogo"""
    d = 30.0
    c = Cena(d).cama(ruido_vivo(d, [(60, 0, None), (120, -1, None), (240, -11, None), (900, -27, None)]), 0)
    c.corre(rms1(pf(ruido(d, 0), 2500, 7500) * (0.5 + 0.5 * lento(d, 1.2))), "cozinha", 2.2, 0.5, -25)
    c.corre(rms1(bolhas(d, 24, (1.2, 3.5), circ=True)), "cozinha", 2.4, 0.5, -20)
    for i in range(int(d)):
        c.poe(bate("trinco", 2400 if i % 2 else 2050, 0.4, 0.06), i + 0.03, -18, -0.5, "cozinha", 2.8)
    return c.y


@amb("amb_ginasio", -26)
def _():
    """ginásio vazio à noite: telha trabalhando e um vento que não entra"""
    d = 40.0
    c = Cena(d).cama(ruido_vivo(d, [(42, 0, lento(d, 0.08, 0.4)), (90, -4, lento(d, 0.1, 0.4)), (210, -14, None), (700, -26, None)]), 0)
    c.cama(rms1(vento(d, rajadas(d, 0.08, 0.1, 1.8), -3, 0.3, 2)), -11)
    for t in instantes(d, 7, 2.5):
        c.poe(bate(um_de(["chapa", "cano", "chapa_fina"]), None, float(u(0.3, 0.8))), t, -9, float(u(-0.9, 0.9)), "ginasio", float(u(20, 45)))
    return c.y


@amb("amb_ferragem", -25)
def _():
    """embaixo da arquibancada: a estrutura estala como se alguém tivesse levantado lá em cima"""
    d = 32.0
    c = Cena(d).cama(ruido_vivo(d, [(48, 0, None), (105, -5, None), (260, -15, None)]), 0)
    for t in instantes(d, 12, 1.0):
        c.poe(bate(um_de(["cano", "aco_barra", "ferro_fundido", "tabua"]), None, float(u(0.25, 0.8))), t, -10, float(u(-0.95, 0.95)), "ginasio", float(u(5, 24)))
    c.corre(rms1(atrito(d, lento(d, 0.2, 2, 14), modos("barra", 260, 9, 0.5))) * lento(d, 0.12, 0, 1, 3), "ginasio", 14, 0.4, -16)
    return c.y


@amb("amb_jardim", -25)
def _():
    """estufa viva: folha pingando, bicho pequeno, ar parado e morno"""
    d = 40.0
    r = rajadas(d, 0.06, 0.2, 1.4)
    c = Cena(d).cama(rms1(vento(d, r, -5, 0.5, 2)), -7)
    c.cama(estereo(estalos(d, 90, 1800, 7000, (0.002, 0.01), env=r + 0.1, circ=True)), -20)
    goteja(c, d, "estufa", 1.1, -14, (0.8, 2.4))
    for f, p in ((168, -0.6), (212, 0.5)):
        e = lento(d, 0.14, 0, 1, 3.2)
        c.cama(estereo(pb(np.sign(seno(fecha(f, d) * (1 + 0.03 * (2 * lento(d, 0.8) - 1)), d)), 1500, 1) * e, p), -30)
    for t in instantes(d, 9, 1.5):
        c.poe(passaro(float(u(2500, 4300)), int(u(2, 6)), int(u(0, 3))), t, -17, float(u(-0.9, 0.9)), "estufa", float(u(12, 34)))
    return c.y


@som("agua_lago", lufs=-24, laco=True)
def _():
    d = 18.0
    m = lento(d, 0.4, 0.2)
    return rms1(ruido_vivo(d, [(220, 0, m), (520, -3, m), (1300, -9, m), (3000, -18, m)], 1)) + 0.9 * rms1(bolhas(d, 9, (1.2, 5), env=m, circ=True))


# ================================================================ trilha: tudo nasce da canção "dorme"
@som("caixinha_dorme", lufs=-19, laco=True)
def _():
    """a canção de ninar inteira na caixa de música"""
    return _caixa("dorme")


@som("caixinha_chama", lufs=-19, laco=True)
def _():
    """a outra canção do rolo: a que chama"""
    return _caixa("chama")


def _compassos(nome, bpm=None):
    d = json.load(open(sx.CANCAO, encoding="utf-8"))[nome]
    return d["compassos"] * d["compasso"] * 60.0 / (bpm or d["bpm"])


def _caixa(nome, bpm=None):
    dur = _compassos(nome, bpm)
    y = np.zeros(am(dur))
    for m, f in (("direita", 0.75), ("esquerda", 0.36)):
        for a, d, n in cancao(nome, m, bpm):
            poe(y, caixinha(n + 12, f * float(u(0.85, 1)), 2.6, 0.25), a + float(u(0, 0.012)), 1, True)
    return y + 0.02 * rms1(estalos(dur, 22, 900, 3200, circ=True))


@som("piano_esquerda", lufs=-20, laco=True)
def _():
    """só a mão esquerda da canção, num piano de saguão"""
    dur = _compassos("dorme", 76)
    y = np.zeros(am(dur))
    for a, d, n in cancao("dorme", "esquerda", 76):
        poe(y, piano(n, d * 1.05, 0.42, 0.4), a + float(u(0, 0.018)), 0.8, True)
    return na_sala(y, "saguao", 6, 0, 0.7, circ=True)


@som("carrossel_orgao", lufs=-17, laco=True)
def _():
    """realejo do carrossel: a canção que chama, em três por quatro, com o fole cansado"""
    dur = _compassos("chama", 126)
    y = np.zeros(am(dur))
    for a, d, n in cancao("chama", "direita", 126):
        poe(y, tubo_orgao(n + 12, d * 0.92, "flauta", 0.2) + 0.45 * tubo_orgao(n, d * 0.92, "flauta", 0.2), a, 0.5, True)
    for i, (a, d, n) in enumerate(cancao("chama", "esquerda", 126)):
        poe(y, tubo_orgao(n, d * 0.55, "flauta", 0.0), a, 0.42, True)
        poe(y, bate("latao", 2600, 0.3, 0.3) if i % 3 else bate("borracha", 80, 0.9), a, 0.22, True)
    return fita(y, 0.006, 0.0015, 1.5, 6500, -50, circ=True)


@mus("mus_barraca", -23)
def _():
    """dentro da barraca: o único lugar em que a canção não ameaça"""
    bpm = 66
    d = _compassos("dorme", bpm)
    c = Cena(d)
    for i, (a, k, n) in enumerate(cancao("dorme", "esquerda", bpm)):
        c.poe(corda(hz(n + 12), 2.8, 2.6, 0.34, 0.22, 0.75), a + float(u(0, 0.02)), -10, -0.25 + 0.1 * (i % 3), "quarto", 1.4)
    for a, k, n in cancao("dorme", "direita", bpm)[:27]:
        c.poe(vibrafone(n, 0.34, 3.0), a + float(u(0, 0.02)), -15, 0.3, "saguao", 4)
    c.cama(rms1(ruido_vivo(d, [(200, 0, None), (900, -10, None), (4000, -22, None)])), -46)
    return c.y


@mus("mus_perseguicao", -15)
def _():
    """perigo ativo: coração, surdo e cordas raspando em cima das três primeiras notas da canção"""
    bpm = 138
    b = 60 / bpm
    d = b * 48
    c = Cena(d)
    for i in range(48):
        c.poe(bate("corpo_mole", 46, 1, 0.5), i * b, -4, 0, None)
        if i % 2 == 0:
            c.poe(bate("corpo_mole", 58, 0.7, 0.4), i * b + b * 0.32, -9)
        if i % 8 in (3, 6, 7):
            c.poe(bate("chapa", float(u(70, 110)), 0.8), i * b, -14, float(u(-0.7, 0.7)), "galpao", 7)
    for i in range(12):
        for n in ((57, 58) if i % 4 < 2 else (60, 61) if i % 4 == 2 else (65, 66)):
            x = cordas_amostra("viola_trem", n + 5, b * 4.2)
            x = x if x is not None else corda(hz(n + 5), b * 4, 1.0, 0.9)
            c.poe(normal(x) * arco(len(x) / SR, 0.6, 0.7), i * b * 4, -11, -0.4 if n % 2 else 0.4, "galpao", 6)
    for i in range(96):
        x = cordas_amostra("cello_spic", (45, 45, 48, 45, 53, 45, 52, 45)[i % 8] - 5, 0.4)
        if x is not None:
            c.poe(normal(x), i * b / 2, -12, 0.15, "galpao", 4)
    return satura(c.y, 1.5)


@mus("mus_tensao", -24)
def _():
    """alguma coisa está perto, mas ainda não viu"""
    d = 42.0
    c = Cena(d)
    for f, p in ((55.0, 0), (58.3, -0.4), (82.4, 0.4)):
        x = pb(np.sign(seno(fecha(f, d), d)), 260, 2) * lento(d, 0.1, 0.25, 1)
        c.corre(rms1(x), "galpao", 9, p, -5)
    for t, n in ((4, 69), (15, 72), (26, 77), (34, 76)):
        x = cordas_amostra("violino", n + 12, 6.0)
        x = x if x is not None else seno(hz(n + 12), 6.0)
        c.poe(normal(x) * arco(len(x) / SR, 1.2, 0.6), t, -13, float(u(-0.6, 0.6)), "galpao", 16)
    c.corre(rms1(atrito(d, lento(d, 0.15, 5, 40), modos("chapa", 130, 30, 1.6))) * lento(d, 0.1, 0, 1, 2.4), "galpao", 12, -0.5, -10)
    return c.y


@mus("mus_andar", -26)
def _():
    """andar sozinha: piano de fita, só pedaços da canção"""
    bpm = 58
    d = _compassos("dorme", bpm)
    c = Cena(d)
    for a, k, n in cancao("dorme", "direita", bpm):
        q = a / d
        if (0.0 <= q < 0.125) or (0.33 < q < 0.42) or (0.64 < q < 0.76):
            c.poe(fita(piano(n - 12, k * 1.5, 0.3, 0.8), 0.008, 0.002, 1.4, 3200, None), a, -8, 0.15, "galpao", 9)
    for i in range(4):
        x = cordas_amostra("cello", (41, 45, 46, 48)[i], d / 4)
        if x is not None:
            c.poe(normal(x) * arco(len(x) / SR, 0.8, 0.5), i * d / 4, -15, -0.2, "galpao", 10)
    return c.y


@mus("mus_andar_2", -26)
def _():
    """do Shopping ao Hotel: a mão esquerda aparece por baixo, e um vibrafone longe responde a frase pela metade"""
    bpm = 54
    d = _compassos("dorme", bpm)
    c = Cena(d)
    for a, k, n in cancao("dorme", "esquerda", bpm):
        q = a / d
        if (0.02 <= q < 0.23) or (0.47 < q < 0.70):
            c.poe(fita(piano(n, k * 1.6, 0.27, 0.9), 0.007, 0.002, 1.6, 2600, None), a, -9, -0.18, "galpao", 8)
    for a, k, n in cancao("dorme", "direita", bpm):
        q = a / d
        if (0.24 < q < 0.36) or (0.72 < q < 0.80):
            c.poe(fita(vibrafone(n, 0.26, 3.4), 0.006, 0.002, 1.4, 3000, None), a + float(u(0, 0.03)), -14, 0.45, "galpao", 16)
    for i in range(3):
        x = cordas_amostra("cello", (38, 41, 36)[i], d / 3)
        if x is not None:
            c.poe(normal(x) * arco(len(x) / SR, 0.9, 0.5), i * d / 3, -17, 0.25, "galpao", 12)
    return c.y


@mus("mus_andar_3", -26)
def _():
    """no Ginásio: as duas mãos juntas, mas a fita perde a força antes de a frase terminar"""
    bpm = 60
    d = _compassos("dorme", bpm)
    c = Cena(d)
    for m, dB, p in (("direita", -8, 0.14), ("esquerda", -12, -0.2)):
        for a, k, n in cancao("dorme", m, bpm):
            q = a / d
            if q < 0.21 or 0.50 < q < 0.68:
                cai = min(1.0, max(0.0, (q - (0.14 if q < 0.3 else 0.61)) / 0.07))      # a nota desafina e afunda no fim de cada trecho
                x = fita(piano(n - (12 if m == "direita" else 0), k * 1.5, 0.29 * (1 - 0.5 * cai), 0.9), 0.008 + 0.03 * cai, 0.002, 1.4, 3000 - 1500 * cai, None)
                c.poe(x, a + float(u(0, 0.02)), dB, p, "ginasio", 10)
    for i in range(4):
        x = cordas_amostra("cello", (41, 40, 38, 36)[i], d / 4)
        if x is not None:
            c.poe(normal(x) * arco(len(x) / SR, 0.8, 0.5), i * d / 4, -16, -0.2, "ginasio", 14)
    return c.y


@mus("mus_abertura", -19, False)
def _():
    """cartela de abertura: a primeira frase da canção, e o rolo que engasga"""
    c = Cena(15.0, False)
    for a, k, n in cancao("dorme", "direita", 70)[:11]:
        c.poe(caixinha(n + 12, 0.7, 2.6, 0.3), a + 0.4, -6, 0.1, "saguao", 3)
        c.poe(piano(n - 12, k * 1.3, 0.35, 0.8), a + 0.4, -13, -0.2, "saguao", 5)
    x = cordas_amostra("cello", 41, 9.0)
    if x is not None:
        c.poe(normal(x) * arco(len(x) / SR, 1.0, 0.7), 4.5, -14, 0, "saguao", 8)
    return c.y


@mus("mus_campo", -18, False)
def _():
    """o fim: a canção inteira pela primeira vez, com gente tocando"""
    bpm = 72
    d = _compassos("dorme", bpm) * 2 + 6
    m = _compassos("dorme", bpm)
    c = Cena(d, False)
    for v in range(2):
        t0 = 0.5 + v * m
        for a, k, n in cancao("dorme", "direita", bpm):
            c.poe(piano(n, k * 1.2, 0.42 + 0.1 * v, 0.6), t0 + a + float(u(0, 0.015)), -6, 0.12, "saguao", 4)
            if v:
                x = cordas_amostra("violino", n + 12, k * 1.25)
                if x is not None:
                    c.poe(normal(x) * arco(len(x) / SR, 0.6, 0.35), t0 + a, -13, 0.4, "teatro", 9)
        for a, k, n in cancao("dorme", "esquerda", bpm):
            c.poe(piano(n, k * 1.3, 0.34, 0.6), t0 + a + float(u(0, 0.015)), -10, -0.2, "saguao", 4)
        for i in range(16):
            n = [q for a, k, q in cancao("dorme", "esquerda", bpm) if i * 3 * 60 / bpm <= a + 0.01 < (i + 1) * 3 * 60 / bpm]
            if n and (v or i >= 8):
                x = cordas_amostra("cello", min(n) + (12 if min(n) < 43 else 0), 3 * 60 / bpm * 1.2)
                if x is not None:
                    c.poe(normal(x) * arco(len(x) / SR, 0.7, 0.45), t0 + i * 3 * 60 / bpm, -12, -0.35, "teatro", 8)
    for i, n in enumerate((65, 69, 72, 77)):
        c.poe(piano(n, 4.5, 0.32, 1.5), 0.5 + 2 * m + i * 0.09, -8, 0, "saguao", 4)
    return c.y


# ================================================================ passos
def _passo(nome, faz, n=3):
    for i in range(n):
        @som("%s_%d" % (nome, i + 1), pico=-3)
        def _v():
            return faz()


_passo("passo_salto", lambda: na_sala(junta((bate("madeira", float(u(700, 900)), 1, 0.12, 2.2), 0), (bate("tabua", 160, 0.4, 0.2), 0.004), (bate("madeira", 520, 0.45, 0.1), 0.075)), "escola", 3.5, 0, 0.9))
_passo("passo_molhado", lambda: junta((bate("corpo_mole", 95, 0.8, 0.2), 0), (respingo(0.35, 0.35, 0.7), 0.01, 0.55), (pf(ruido(0.06, 0), 900, 5000) * ad(0.06, 0.004, 0.03), 0.0, 0.5)))
_passo("passo_pelucia", lambda: junta((bate("corpo_mole", 52, 1.0, 0.3), 0), (pb(estalos(0.32, 380, 500, 3200), 2600) * arco(0.32), 0.02, 0.10), (bate("moeda", float(u(3900, 4700)), 0.3, 0.35), 0.05, 0.22)))
_passo("passo_bota", lambda: na_sala(junta((bate("borracha", 74, 1.0, 0.3), 0), (bate("concreto", 150, 0.6, 0.2), 0.003), (estalos(0.2, 220, 1500, 6000) * ad(0.2, 0.01, 0.09), 0.02, 0.07)), "torre", 4, 0, 0.7))
_passo("passo_ponta", lambda: junta((bate("madeira", float(u(900, 1200)), 0.7, 0.08), 0), (pf(ruido(0.16, -3), 700, 3800) * arco(0.16), 0.05, 0.16)))


def _pisa(dur, taxa, lo, hi, grao, terra, corpo, f0, dois=0.55):
    """passo em chão solto: calcanhar afunda, arrasta e a ponta empurra. grao = estalos; terra = (lo, hi) do chiado"""
    env = pontos([(0, 0.0), (0.016, 0.8), (0.055, 1.0), (0.12, 0.38), (0.19, dois), (0.27, 0.18), (dur, 0.0)], dur); y = np.zeros(am(dur))
    poe(y, normal(rms1(pf(ruido(dur, -3), terra[0], terra[1], 2) * env) + grao * estalos(dur, taxa, lo, hi, (0.001, 0.007), 16, 1.0, env=env)), 0.0, 1.0)
    poe(y, pb(bate(corpo, f0=float(u(f0 * 0.92, f0 * 1.08)), forca=0.5, dur=0.15, duro=0.8), 420.0, 2), 0.010, 0.34)
    return y


_passo("passo_areia", lambda: _pisa(0.40, 1500, 2600, 9000, 0.28, (260, 3000), "corpo_mole", 78, 0.72), 4)
_passo("passo_mato", lambda: _pisa(0.38, 2600, 1800, 8000, 0.60, (160, 1500), "corpo_mole", 102), 4)
_passo("passo_brita", lambda: _pisa(0.36, 620, 1100, 5200, 1.30, (500, 4200), "bloco_pedra", 140, 0.65), 4)
_passo("passo_borracha", lambda: junta((bate("borracha", float(u(84, 98)), 0.8, 0.22), 0), (pf(ruido(0.12, -2), 500, 3200) * ad(0.12, 0.004, 0.04), 0.002, 0.16), (bate("borracha", float(u(130, 150)), 0.35, 0.12), 0.08)), 3)
_passo("passo_raso", lambda: junta((pb(bate("corpo_mole", 90, 0.4, 0.16), 600), 0), (respingo(0.42, 0.45, 0.8), 0.0, 0.8), (respingo(0.30, 0.25, 0.5), 0.14, 0.35)), 4)


# ================================================================ sustos e criaturas
@som("captura")
def _():
    """fita mastigada: a imagem é arrancada"""
    d = 2.6
    x = voz.fala(9, 150, 0.9, 1.6, 0.4, 0.3, 0.8)
    x = np.concatenate([x[::-1], x])
    x = sx.velocidade(ajusta(x, 1.9), pontos([(0, 1.7), (0.5, 1.2), (1.9, 0.22)], 1.9))
    y = junta((normal(satura(x, 5)), 0.02, 0.7), (bate("corpo_mole", 38, 1, 1.2), 0, 1.0), (bate("chapa", 62, 1, 2.0), 0.0, 0.5),
              (pf(ruido(0.9, 0), 500, 7000) * np.exp(-tempo(0.9) * 5), 0, 0.5), dur=d)
    return satura(y, 2.4)


def ajusta(x, dur):
    return sx.ajusta(x, dur)


@som("susto_1", pico=-1.0, lufs=-13)
def _():
    return _susto((69, 70, 75, 76), 0.0)


@som("susto_2", pico=-1.0, lufs=-13)
def _():
    return _susto((65, 66, 71, 72), 0.12)


def _susto(ns, atraso):
    y = np.zeros(am(3.4))
    poe(y, bate("corpo_mole", 40, 1, 1.0), atraso, 0.9)
    poe(y, bate("chapa", 85, 1, 1.8), atraso, 0.4)
    for i, n in enumerate(ns):
        x = cordas_amostra("viola_trem", n + 7, 2.4)
        x = normal(x if x is not None else corda(hz(n + 7), 2.4, 2, 0.9))
        poe(y, x * np.exp(-tempo(len(x) / SR) * 1.5) if len(x) else x, atraso + 0.012 * i, 0.42)
    return na_sala(satura(y, 1.6), "galpao", 4, 0, 0.8)


@som("apito_perto")
def _():
    """apito do Salva-vidas, longo e perto"""
    d = 1.25
    f = 2850 * (1 + 0.018 * np.sin(2 * np.pi * 34 * tempo(d))) * pontos([(0, 0.93), (0.05, 1), (1.1, 1.0), (1.25, 0.9)], d)
    x = seno(f, d) + 0.35 * seno(f * 1.31, d) + 0.18 * pf(ruido(d, 0), 2300, 6500)
    e = pontos([(0, 0), (0.02, 1), (1.05, 0.9), (1.25, 0)], d) * (0.72 + 0.28 * np.sin(2 * np.pi * 34 * tempo(d)))
    return na_sala(x * e, "piscina", 5, 0, 0.9)


@som("mascote_guizo", pico=-4)
def _():
    return junta(*[(bate("moeda", float(u(3600, 5200)), float(u(0.4, 1)), 0.4), float(u(0, 0.35)), 0.5) for _ in range(9)])


@som("mascote_respira", lufs=-24, laco=True)
def _():
    """respiração de alguém dentro de uma cabeça de pelúcia"""
    d = 7.2
    q = tempo(d) % 3.6 / 3.6
    e = np.where(q < 0.42, np.sin(np.pi * q / 0.42) ** 1.4 * 0.75, np.where(q < 0.95, np.sin(np.pi * (q - 0.42) / 0.53) ** 1.2, 0))
    x = pf(ruido(d, -2), 260, 1500) * e + 0.4 * pf(ruido(d, 0), 1500, 3300) * e ** 2
    return pb(sx.pico_eq(x, 420, 9, 2.0), 2200, 1)


@som("giz", lufs=-23, laco=True)
def _():
    """giz no quadro, escrevendo sem parar"""
    d = 6.0
    y = np.zeros(am(d))
    t = 0.0
    while t < d - 0.2:
        k = float(u(0.09, 0.32))
        poe(y, normal(atrito(k, float(u(380, 900)), modos("chapa", 700, 18, 0.05), 0.3, arco(k))) + 0.25 * bate("pedra", 1400, 0.6, 0.05)[:1].sum(), t, float(u(0.4, 1)), True)
        poe(y, bate("pedra", float(u(900, 1700)), 0.5, 0.06), t, 0.5, True)
        t += k + float(u(0.02, 0.16))
    return na_sala(y, "sala_aula", 4, 0, 0.8, circ=True)


@som("giz_para")
def _():
    """o giz para no meio da palavra, e o pescoço vira"""
    y = np.zeros(am(1.6))
    poe(y, normal(atrito(0.5, pontos([(0, 500), (0.5, 1900)], 0.5), modos("chapa", 900, 14, 0.12), 0.2)), 0, 0.8)
    for i in range(5):
        poe(y, bate("madeira", float(u(700, 1500)), 0.8, 0.05), 0.72 + i * 0.075 + float(u(0, 0.02)), 0.5)
    return na_sala(y, "sala_aula", 3, 0, 0.9)


@som("facho", lufs=-24, laco=True)
def _():
    """o facho do farol quando está em cima de você"""
    d = 6.0
    return rms1(zumbido(d, 120, (1, 0.6, 0.8, 0.3, 0.5, 0.2), 0.1)) + 0.4 * rms1(pf(ruido(d, 0), 2500, 7000)) + 0.4 * seno(fecha(1880, d), d) * lento(d, 1.2, 0.2)


@som("grava_letra")
def _():
    """o facho grava uma letra"""
    return junta((bate("aco_barra", 640, 1, 1.0), 0, 0.7), (normal(atrito(0.4, 1400, modos("barra", 1900, 8, 0.4))) * arco(0.4), 0.0, 0.5), (bate("corpo_mole", 50, 1), 0, 0.6))


@som("bailarina_gira", lufs=-23, laco=True)
def _():
    """a engrenagem da Bailarina e a ponta do pé raspando"""
    d = 5.0
    y = np.zeros(am(d))
    for i in range(40):
        poe(y, bate("trinco", 1900 + 300 * (i % 5), 0.5, 0.05), i * 0.125, 0.35, True)
    return y + 0.3 * rms1(pf(ruido(d, -2), 500, 3000)) * (0.5 + 0.5 * np.sin(2 * np.pi * 0.8 * tempo(d))) ** 2


# ================================================================ objetos e lugares
@som("caderno_abre", pico=-5)
def _():
    return junta((_folha(0.34), 0), (bate("papelao", 170, 0.8), 0.02), (_folha(0.22), 0.2))


@som("caderno_fecha", pico=-5)
def _():
    return junta((_folha(0.18), 0, 0.7), (bate("papelao", 125, 1), 0.13), (bate("mdf", 180, 0.4), 0.135))


@som("caderno_vira", pico=-6)
def _():
    return _folha(0.42)


def _folha(d):
    e = pontos([(0, 0), (d * 0.25, 1), (d * 0.6, 0.45), (d, 0)], d)
    return normal(estalos(d, 900, 900, 7500, (0.001, 0.006), env=e + 0.01) * e + 0.5 * rms1(varre(ruido(d, 0), pontos([(0, 1200), (d * 0.5, 5200), (d, 1500)], d), "band")) * e)


@som("lapis", pico=-8)
def _():
    y = np.zeros(am(1.1))
    t = 0.0
    while t < 0.95:
        k = float(u(0.05, 0.14))
        poe(y, pf(ruido(k, 0), 1400, 6500) * arco(k) * (0.6 + 0.4 * np.sin(2 * np.pi * 60 * tempo(k))), t, float(u(0.4, 1)))
        t += k + float(u(0.01, 0.06))
    return y + 0.4 * pb(y, 500)


@som("item_pega", pico=-5)
def _():
    return junta((pf(ruido(0.16, -1), 500, 4200) * arco(0.16), 0, 0.35), (bate("plastico", 480, 0.8), 0.07, 0.7), (bate("madeira", 330, 0.4), 0.1, 0.4))


@som("foto_obturador")
def _():
    """câmera instantânea: obturador, flash e o motor cuspindo a foto"""
    m = motor(0.85, 62, 9, 0.6, circ=False) * pontos([(0, 0), (0.04, 1), (0.75, 0.85), (0.85, 0)], 0.85)
    return junta((bate("trinco", 1700, 1, 0.08), 0), (bate("plastico_oco", 210, 0.8), 0.012), (bate("trinco", 1300, 0.8, 0.08), 0.055), (normal(m), 0.18, 0.32),
                 (seno(pontos([(0, 3000), (0.9, 9500)], 0.9), 0.9) * arco(0.9, 1, 0.2), 0.05, 0.03))


@som("foto_album", pico=-5)
def _():
    return junta((_folha(0.25), 0, 0.6), (bate("papelao", 210, 0.8), 0.2, 0.8), (caixinha(84, 0.4, 1.6), 0.3, 0.35), (caixinha(89, 0.4, 1.6), 0.46, 0.35))


@som("foto_vazia", pico=-6)
def _():
    return junta((bate("trinco", 1500, 1, 0.08), 0), (bate("plastico", 420, 0.5), 0.03))


@som("disjuntor")
def _():
    """alavanca grande, contato e o prédio respondendo"""
    d = 3.0
    z = zumbido(d, 60, circ=False) * pontos([(0, 0), (0.25, 0.1), (0.9, 1), (d, 0)], d)
    return na_sala(junta((bate("ferro_fundido", 190, 1), 0), (bate("chapa", 120, 0.9, 1.4), 0.01, 0.6), (bate("trinco", 900, 1), 0.05), (rms1(z), 0.1, 0.14), dur=d), "corredor", 3, 0, 0.8)


@som("shopping_acorda")
def _():
    """as luzes de um lugar enorme acendem em fila, cada vez mais longe"""
    c = Cena(6.5, False)
    for i in range(9):
        t = 0.1 + i * 0.42
        c.poe(junta((bate("chapa", 130, 1, 1.2), 0), (bate("trinco", 1000, 0.8), 0.004)), t, -3, (-0.5, 0.5)[i % 2], "atrio", 5 + i * 6)
    return c.y + estereo(rms1(zumbido(6.5, 60, circ=False)) * pontos([(0, 0), (4, 1), (6.5, 0)], 6.5)) * 0.05


@som("grade_abre")
def _():
    y = junta((bate("cano", 260, 0.8), 0), (normal(atrito(0.9, pontos([(0, 25), (0.9, 90)], 0.9), modos("barra", 330, 10, 0.5), 0.3)), 0.06, 0.6), (bate("chapa", 100, 1), 0.98, 0.9), (bate("cano", 200, 0.6), 1.05, 0.5))
    return na_sala(y, "corredor", 3, 0, 0.7)


@som("casa_mexe", cauda=0.5)
def _():
    """uma casa inteira andando no elevador de palco: motor que pega, corrente, tijolo raspando em tijolo, encosta"""
    d = 3.7
    e = pontos([(0, 0), (0.25, 0.8), (0.7, 1), (3.0, 0.9), (3.35, 0.25), (d, 0)], d)
    y = rms1(motor(d, 21, 0, 0.7, vel=pontos([(0, 0.35), (0.6, 1), (3.0, 1), (3.5, 0.4), (d, 0.3)], d), circ=False)) * e * 0.5
    poe(y, rms1(atrito(d, 46, modos("bloco", 96, 26, 0.10), 0.5, e, 0.6, 0.35)) * e, 0, 0.75)
    poe(y, rms1(pf(estalos(d, 260, 300, 3200, (0.004, 0.03), env=e), 200, 5200)) * e, 0, 0.34)
    for k in range(26):
        poe(y, bate("latao", float(u(620, 980)), float(u(0.3, 0.7)), 0.14), 0.35 + k * 0.112 + float(u(-0.01, 0.01)), 0.16)
    poe(y, bate("pedra", 74, 1.0, 0.7, 2.4), 3.30, 1.7)
    poe(y, bate("tabua", 118, 0.8, 0.4), 3.31, 0.9)
    return na_sala(y, "galpao", 7)


@som("batida_casco", cauda=0.4)
def _():
    """três pancadas de punho no casco oco, vindas de dentro: a terceira demora"""
    c = Cena(3.2)
    for t, f in ((0.10, 0.8), (0.62, 0.9), (1.55, 1.0)):
        c.poe(junta((pb(bate("chapa", 92, f, 1.1), 1500), 0), (pb(bate("tabua", 140, f * 0.7, 0.3), 900), 0.004, 0.7)), t, 0, 0.0, "cabine", 1.2)
        c.poe(pb(bate("chapa", 70, f, 1.6), 700), t + 0.008, -6, 0.0, "loja", 4)
    return c.y


@som("asas_lente", pico=-4)
def _():
    """asa de borboleta batendo no vidro da lente, perto demais"""
    c = Cena(1.9)
    for i in range(15):
        t = 0.02 + i * (0.062 + 0.006 * i); f = float(u(0.5, 1.0)) * (1 - i / 22)
        c.poe(junta((pb(bate("papelao", float(u(300, 420)), f, 0.05), 2600), 0), (pf(ruido(0.05, 0) * arco(0.05, 1, 0.3), 900, 5200) * 0.35 * f, 0)), t, 0, float(u(-0.4, 0.4)))
    return c.y


@som("fita_acaba", cauda=0.3)
def _():
    """o videocassete chega ao fim da fita: a trava, o motor morrendo, o mecanismo soltando"""
    d = 2.6; vel = pontos([(0, 1), (0.10, 1), (1.1, 0.12), (1.3, 0.02), (d, 0.02)], d)
    m = rms1(motor(d, 34, 5, 0.5, vel=vel, circ=False)) * pontos([(0, 0.5), (0.1, 1), (1.2, 0.25), (1.35, 0), (d, 0)], d)
    y = junta((bate("trinco", 760, 1, 0.12), 0.0), (bate("plastico_oco", 170, 0.9), 0.012), (m, 0, 0.26), (bate("latao", 540, 0.5, 0.2), 1.32, 0.5), (bate("plastico_oco", 240, 0.8), 1.36, 0.8), (bate("trinco", 1150, 0.7, 0.08), 1.52, 0.7), dur=d)
    return na_sala(y, "quarto", 1.2, 0, 0.8)


@som("amb_tubo", lufs=-30, laco=True)
def _():
    """sala à noite com um tubo de TV ligado: o apito de 15 kHz quase fora do ouvido, o transformador e uma ventoinha"""
    d = 12.0; y = rms1(zumbido(d, 60, (1, 0.6, 0.25, 0.12), 0.02)) * 0.5 + rms1(pf(ruido(d, 0), 120, 900, circ=True)) * 0.22
    return y + seno(np.full(am(d), 11200.0), d) * 0.012


@som("portao_ferro")
def _():
    y = junta((bate("ferro_fundido", 150, 1), 0), (normal(atrito(2.2, pontos([(0, 14), (1, 34), (2.2, 9)], 2.2), modos("barra", 210, 12, 1.1), 0.25)), 0.1, 0.75), (bate("chapa", 64, 1, 2.4), 2.3, 0.9))
    return na_sala(y, "estufa", 5, 0, 0.8)


@som("tel_atende", pico=-4)
def _():
    return junta((bate("plastico_oco", 230, 0.9), 0), (bate("plastico", 600, 0.5), 0.05), (_fone(ruido(0.7, 0) * 0.05), 0.08, 0.10))


@som("tel_desliga", pico=-4)
def _():
    return junta((bate("plastico_oco", 190, 1), 0), (bate("latao", 1350, 0.35, 0.8), 0.012, 0.25), (bate("plastico", 520, 0.5), 0.06))


@som("tel_toca", lufs=-18, laco=True)
def _():
    """telefone de mesa tocando"""
    y = np.zeros(am(4.0))
    poe(y, _trim(1.05), 0.05, 1, True)
    poe(y, _trim(1.05), 1.5, 1, True)
    return y


@som("interfone", pico=-3)
def _():
    d = 0.9
    return alto_falante(np.sign(seno(420, d)) * (np.sin(2 * np.pi * 26 * tempo(d)) > -0.2) * pontos([(0, 0), (0.01, 1), (0.85, 1), (0.9, 0)], d), 300, 4200)


@som("catraca", pico=-3)
def _():
    return junta(*[(bate("ferro_fundido", 420, 0.9, 0.3), i * 0.085, 0.6) for i in range(4)], (bate("chapa", 160, 0.8), 0.36, 0.7))


@som("ficha", pico=-3)
def _():
    """ficha caindo dentro da máquina"""
    return junta((bate("moeda", 4300, 1), 0), (bate("moeda", 3900, 0.7), 0.09), (bate("chapa_fina", 380, 0.6), 0.2), (bate("moeda", 3500, 0.5), 0.27), (bate("plastico_oco", 260, 0.6), 0.36))


@som("bilhete", pico=-5)
def _():
    y = np.zeros(am(1.1))
    for i in range(26):
        poe(y, bate("trinco", float(u(1400, 1900)), 0.8, 0.04), i * 0.036, 0.6)
    return y + 0.15 * normal(motor(1.1, 55, 6, circ=False)) * pontos([(0, 1), (0.95, 1), (1.1, 0)], 1.1)


@som("leitora", pico=-4)
def _():
    """a leitora engole um cartão perfurado"""
    y = np.zeros(am(1.7))
    poe(y, normal(motor(1.2, 38, 11, 0.7, circ=False)) * arco(1.2, 0.5), 0.1, 0.4)
    for i in range(30):
        if u() < 0.7:
            poe(y, bate("trinco", float(u(900, 2200)), float(u(0.4, 1)), 0.05), 0.2 + i * 0.034, 0.5)
    poe(y, bate("mdf", 160, 1), 1.35, 0.9)
    return y


@som("boliche_bola", pico=-4)
def _():
    d = 2.6
    return na_sala(normal(rola(d, pontos([(0, 1), (d, 0.75)], d), modos("caixa", 100, 24, 0.13), 3.6, 0.3, 70, 700, 1)) + junta((bate("tabua", 70, 1, 0.8), 0), dur=d) * 0.8, "boliche", 5, 0, 0.7)


@som("boliche_pinos")
def _():
    y = np.zeros(am(2.2))
    for i in range(24):
        poe(y, bate("madeira", float(u(420, 980)), float(u(0.4, 1)), 0.35), abs(float(g(0.10))) + i * 0.022, 0.6)
    return na_sala(y, "boliche", 14, 0, 0.9)


@som("bate_bate", pico=-3)
def _():
    y = junta((normal(motor(1.4, 34, 0, 0.7, circ=False)) * arco(1.4, 0.4, 0.4), 0, 0.5), (bate("borracha", 62, 1, 0.5), 1.15, 1.0), (bate("chapa", 90, 0.8), 1.155, 0.5))
    return na_sala(y, "fliperama", 6, 0, 0.8)


@som("maquina_gira", pico=-4, laco=False)
def _():
    """o carrossel para: engrenagem grande perdendo força"""
    d = 5.0
    v = pontos([(0, 14), (3.2, 7), (d, 0.8)], d)
    return na_sala(normal(atrito(d, v, modos("barra", 120, 16, 0.7), 0.15)) * pontos([(0, 0), (0.3, 1), (4.2, 0.8), (d, 0)], d) + 0.0, "carrossel", 6, 0, 0.9)


@som("fogo_celofane", lufs=-25, laco=True)
def _():
    """fogueira de mentira: ventoinha e papel celofane"""
    d = 10.0
    return rms1(motor(d, 31, 5, 0.2)) * 0.5 + rms1(estalos(d, 210, 2200, 9500, (0.001, 0.006), env=lento(d, 2, 0.2), circ=True))


@som("placar_vira", pico=-4)
def _():
    return na_sala(junta(*[(bate("chapa_fina", 300 + 25 * i, 0.7, 0.2), i * 0.055, 0.6) for i in range(8)], (bate("chapa", 130, 0.9), 0.46, 0.6)), "ginasio", 6, 0, 0.6)


@som("arranca", pico=-4)
def _():
    """uma estaca de barraca sai da terra"""
    return junta((normal(atrito(0.5, pontos([(0, 40), (0.5, 160)], 0.5), modos("barra", 520, 8, 0.2))), 0, 0.5), (estalos(0.5, 300, 700, 4000) * ad(0.5, 0.02, 0.2), 0.38, 0.12), (bate("aco_barra", 1250, 0.7, 1.2), 0.48, 0.7))


@som("cava", pico=-4)
def _():
    return junta((bate("aco_barra", 900, 0.4, 0.3), 0, 0.35), (estalos(0.6, 420, 500, 4500) * pontos([(0, 1), (0.2, 0.7), (0.6, 0)], 0.6), 0.01, 0.16), (bate("corpo_mole", 80, 0.8), 0.02, 0.7), (estalos(0.5, 260, 800, 5000) * arco(0.5), 0.55, 0.10))


@som("flor_abre", pico=-6)
def _():
    y = np.zeros(am(3.0))
    for i, n in enumerate((77, 81, 84, 89, 93)):
        poe(y, caixinha(n, 0.4, 2.2), 0.12 * i, 0.5)
    return y + junta((estalos(1.4, 60, 1200, 5000) * arco(1.4), 0, 0.05), dur=3.0)


@som("rolo_gira", pico=-5)
def _():
    y = np.zeros(am(1.3))
    for i in range(16):
        poe(y, bate("trinco", 1300 + 40 * i, 0.7, 0.06), i * 0.06, 0.6)
    poe(y, bate("madeira_oca", 110, 0.8), 1.0, 0.8)
    return y


@som("esfrega", lufs=-22, laco=True)
def _():
    """fita de carbono esfregada na página"""
    d = 2.4
    e = np.abs(np.sin(2 * np.pi * 1.25 * tempo(d))) ** 0.7
    return pf(ruido(d, -1), 700, 5200) * e + 0.5 * pb(ruido(d, -2), 400) * e


@som("arquibancada", pico=-3)
def _():
    y = junta((normal(atrito(1.6, pontos([(0, 9), (0.8, 26), (1.6, 6)], 1.6), modos("barra", 150, 14, 0.9), 0.3)), 0, 0.8), (bate("tabua", 80, 0.9), 0.3, 0.6), (bate("cano", 180, 0.7), 1.3, 0.6))
    return na_sala(y, "ginasio", 8, 0, 0.9)


@som("forno", pico=-4)
def _():
    return junta((bate("chapa", 110, 0.9, 1.0), 0), (bate("latao", 1900, 0.8, 1.8), 0.9, 0.6), (bate("latao", 1900, 0.6, 1.8), 1.15, 0.5))


@som("vento_alcapao")
def _():
    """o alçapão abre: pela primeira vez entra ar de fora"""
    d = 5.0
    v = varre(ruido(d, -2), pontos([(0, 250), (1.4, 2400), (d, 700)], d), "low") * pontos([(0, 0), (0.9, 1), (3, 0.6), (d, 0)], d)
    return junta((bate("tabua", 62, 1, 1.0), 0), (normal(atrito(0.8, 22, modos("barra", 260, 10, 0.5))), 0.05, 0.4), (normal(v), 0.25, 0.8), dur=d)


@som("coracao", lufs=-20, laco=True)
def _():
    d = 1.7
    y = np.zeros(am(d))
    for k in (0.0, 0.85):
        poe(y, bate("corpo_mole", 48, 1, 0.4), k, 1, True)
        poe(y, bate("corpo_mole", 60, 0.7, 0.3), k + 0.27, 0.8, True)
    return y


@som("cris_abre")
def _():
    """as asas da Crisálida se descosturam"""
    d = 6.0
    y = np.zeros(am(d))
    poe(y, normal(atrito(4.6, pontos([(0, 5), (2, 24), (4.6, 60)], 4.6), modos("caixa", 170, 20, 0.25), 0.4)) * pontos([(0, 0), (0.3, 1), (4.6, 0)], 4.6), 0.2, 0.7)
    for i in range(16):
        poe(y, bate("corda" if False else "madeira", float(u(300, 900)), float(u(0.4, 1)), 0.2), 0.3 + i * 0.26 + float(u(0, 0.1)), 0.35)
    for n in (53, 60, 65, 69):
        x = cordas_amostra("cello", n, 4.5)
        if x is not None:
            poe(y, normal(x) * arco(len(x) / SR, 1, 0.8), 1.4, 0.22)
    return na_sala(y, "rua", 5, 0, 0.4)


# ================================================================ fliperama: onda quadrada saindo de alto-falante cansado
def _q(f, dur, duty=0.5, e=None, queda=6.0):
    f = np.broadcast_to(np.asarray(f, float), am(dur))
    p = np.cumsum(f) / SR % 1.0
    y = np.where(p < duty, 1.0, -1.0)
    return bordas(y * (np.exp(-tempo(dur) * queda) if e is None else e), 0.001, 0.004)


def _chip(notas, passo=0.075, duty=0.5, queda=7.0, cauda=0.12):
    y = np.zeros(am(passo * len(notas) + cauda + 0.05))
    for i, n in enumerate(notas):
        if n:
            poe(y, _q(hz(n), passo + (cauda if i == len(notas) - 1 else 0), duty, None, queda), i * passo, 0.8)
    return y


def _chiado8(dur, f=6000, queda=9.0):
    k = max(1, int(SR / f))
    x = np.sign(ruido(dur, 0))
    return np.repeat(x[::k], k)[:len(x)] * np.exp(-tempo(len(x) / SR) * queda)[:len(x)]


def _caixa8(x):
    return alto_falante(x, 170, 7200, ((420, 3, 3), (1900, 3, 3)), 1.3)


def jogo(nome, faz, pico=-4):
    @som(nome, pico=pico)
    def _v():
        return _caixa8(faz())


def desce(a, b, d, duty=0.5, q=4.0):
    return _q(np.geomspace(a, b, am(d)), d, duty, None, q)


jogo("pastilha", lambda: junta((desce(620, 330, 0.045, 0.5, 2), 0), (desce(330, 620, 0.045, 0.5, 2), 0.05)), -8)
jogo("pega", lambda: desce(320, 1500, 0.32, 0.25, 2))
jogo("perde", lambda: junta(*[(desce(900 * 0.84 ** i, 420 * 0.84 ** i, 0.13, 0.5, 3), i * 0.13) for i in range(8)]))
jogo("fase", lambda: _chip((60, 64, 67, 72, 67, 72, 76, 79), 0.085))
jogo("passo_ok", lambda: junta((_q(hz(84), 0.09, 0.25), 0), (_chiado8(0.05, 11000, 40), 0, 0.4)), -7)
jogo("passo_ruim", lambda: _q(92, 0.22, 0.5, None, 5) + 0.5 * _q(97, 0.22, 0.5, None, 5), -7)
jogo("passo_vazio", lambda: bate("borracha", 90, 1, 0.2), -9)
jogo("passo_fase", lambda: _chip((67, 72, 76, 79, 0, 76, 79, 84), 0.09, 0.25))
jogo("rota_batida", lambda: junta((_chiado8(0.7, 3200, 5), 0), (desce(220, 50, 0.5, 0.5, 3), 0, 0.6)))
jogo("rota_volta", lambda: _chip((79, 84, 88), 0.12, 0.5, 4, 0.3))
jogo("inv_tiro", lambda: desce(1900, 260, 0.16, 0.25, 5), -7)
jogo("inv_baque", lambda: junta((_chiado8(0.32, 5200, 10), 0), (desce(300, 70, 0.22, 0.5, 6), 0, 0.5)))
jogo("inv_chefe", lambda: junta(*[(desce(150, 190, 0.22, 0.5, 1), i * 0.27) for i in range(4)]))
jogo("inv_fuga", lambda: junta(*[(desce(700 + 160 * i, 1500 + 200 * i, 0.07, 0.25, 2), i * 0.075) for i in range(6)]))
jogo("inv_onda", lambda: _chip((57, 57, 64, 62), 0.11))
jogo("inv_penetra", lambda: desce(950, 95, 0.8, 0.5, 1.6))
jogo("enc_gira", lambda: _q(hz(76), 0.045, 0.25, None, 12), -10)
jogo("enc_linha", lambda: junta((_chip((72, 76, 79, 84), 0.045, 0.25), 0), (_chiado8(0.2, 9000, 14), 0, 0.3)))
jogo("enc_nivel", lambda: _chip((65, 69, 72, 77, 0, 77, 81), 0.08))
jogo("qce_bate", lambda: _q(hz(69), 0.05, 0.5, None, 10), -8)
jogo("qce_tijolo", lambda: _q(hz(81), 0.07, 0.25, None, 12), -7)
jogo("qce_racha", lambda: _chiado8(0.18, 7000, 16), -7)
jogo("qce_abre", lambda: junta((desce(300, 2400, 0.7, 0.12, 1.2), 0, 0.6), (_chiado8(0.8, 14000, 4), 0, 0.25)))
jogo("qce_bonus", lambda: _chip((76, 79, 83, 88), 0.06, 0.25))
jogo("qce_fase", lambda: _chip((69, 72, 76, 81, 76, 81), 0.09))
jogo("qce_fora", lambda: desce(420, 90, 0.5, 0.5, 3))
jogo("jogo_liga", lambda: junta((_chiado8(0.06, 9000, 30), 0, 0.6), (_chip((48, 60, 72), 0.07, 0.5), 0.08)))


# ================================================================ Hotel
@som("tique", pico=-6, lufs=-27, laco=True)
def _():
    """quarto 220: onze relógios de pé, cada um com a sua ideia de segundo"""
    d = 12.0
    x = np.zeros(am(d))
    for k, n in enumerate((12, 12, 12, 13, 11, 12, 14, 10, 12, 13, 11)):      # batidas em 12 s: a volta fecha certinha
        f0, corpo, fase0 = float(u(1300, 2400)), float(u(150, 260)), float(u(0, 0.9))
        for i in range(n):
            t = (fase0 + i * d / n) % d
            for f, q, g_ in ((f0 * (1.0 if i % 2 else 0.82), 0.06, 0.8), (corpo * (1.0 if i % 2 else 0.9), 0.14, 0.7)):
                x = poe(x, bate("trinco" if f > 900 else "madeira", f, g_ * float(u(0.85, 1.0)), 0.3, t60=q * 4), t, 0.35, laco=True)
    return na_sala(x, "quarto", 2.6, 0, 0.6, circ=True)


@som("porta_bate", pico=-2)
def _():
    """três batidas educadas na porta do quarto, ouvidas de dentro"""
    y = np.zeros(am(1.7))
    for i, t in enumerate((0.02, 0.36, 0.70)):
        f = 0.75 + 0.12 * i
        y = poe(y, bate("madeira", 118, f, 0.5, t60=1.1), t, 1.0)
        y = poe(y, bate("madeira", 310, f, 0.3, duro=1.4, t60=0.6), t, 0.55)
        y = poe(y, pb(ruido(0.012, 0), 2600), t, 0.10 * f)
    return na_sala(y, "quarto", 2.2, 0.2, 0.9)


# ================================================================ cenas: o corpo dela, o vidro, a câmera que ninguém segura
def _ar(dur, env, vogal, lo, hi, trato=1.18):
    """ar passando pela garganta: ruído com a boca numa vogal"""
    c = np.array(voz.VOGAL[vogal], float)[:, None] * trato * np.ones((1, am(dur)))
    return normal(pf(rms1(voz._trato(ruido(dur, -2), c, 1.8)) + 0.35 * rms1(ruido(dur, 0)), lo, hi)) * pontos(env, dur)


@som("suspiro", pico=-4)
def _():
    """puxa o ar em dois degraus, segura, solta"""
    return junta((_ar(1.5, [(0, 0), (0.25, 0.45), (0.52, 0.22), (0.66, 0.62), (1.15, 0.9), (1.4, 0.1), (1.5, 0)], "i", 1100, 7000), 0.0, 0.42), (_ar(2.0, [(0, 0), (0.10, 0.8), (0.5, 0.55), (1.2, 0.22), (2.0, 0)], "A", 380, 4200), 1.72, 0.60), dur=3.9)


@som("soluco", pico=-4)
def _():
    """o ar falha três vezes"""
    y = np.zeros(am(2.2))
    for i, (em, k) in enumerate(((0.0, 0.55), (0.30, 0.70), (0.52, 0.50))):
        poe(y, _ar(0.26, [(0, 0), (0.05, 1), (0.16, 0.45), (0.26, 0)], "i", 1200, 6500), em, 0.45 * k)
    poe(y, _ar(1.2, [(0, 0), (0.12, 0.7), (0.5, 0.35), (1.2, 0)], "A", 380, 3600), 0.90, 0.50)
    return y


@som("pano_mexe", pico=-4)
def _():
    """couro e tecido grosso: ela se mexe com a câmera na mão"""
    d = 1.15
    e = pontos([(0, 0), (0.08, 0.7), (0.30, 0.35), (0.52, 1.0), (0.85, 0.35), (d, 0)], d)
    y = normal(rms1(pf(ruido(d, -2), 420, 5200)) * (0.45 + 0.55 * lento(d, 14.0)) * e + 0.5 * estalos(d, 420, 900, 5200, (0.001, 0.006), env=e))
    poe(y, normal(atrito(0.34, pontos([(0, 30), (0.34, 62)], 0.34), modos("caixa", 380, 12, 0.08), 0.5)) * arco(0.34), 0.46, 0.16)
    return pb(y, 6500)


@som("bota_casca", pico=-2)
def _():
    """bota em casca seca: oca, com resina estalando"""
    return na_sala(junta((bate("madeira_oca", 86, 1.0, 0.45), 0), (bate("borracha", 74, 0.8, 0.25), 0.002), (estalos(0.5, 170, 900, 5200, (0.002, 0.012)) * ad(0.5, 0.01, 0.18), 0.02, 0.22),
                         (normal(atrito(0.6, pontos([(0, 44), (0.6, 16)], 0.6), modos("caixa", 190, 16, 0.12), 0.5)) * arco(0.6), 0.10, 0.20)), "rua", 2, 0, 0.3)


@som("casca_range", pico=-3)
def _():
    """as mãos puxam a beira da casca"""
    d = 2.0
    y = np.zeros(am(d + 0.4))
    poe(y, normal(atrito(d, pontos([(0, 9), (0.7, 34), (1.3, 22), (d, 48)], d), modos("caixa", 210, 20, 0.22), 0.45)) * pontos([(0, 0), (0.2, 0.8), (1.1, 1.0), (d, 0)], d), 0.05, 0.8)
    for i in range(7):
        poe(y, bate("madeira", float(u(420, 1100)), float(u(0.3, 0.9)), 0.12), 0.25 + i * 0.24 + float(u(0, 0.12)), 0.22)
    return na_sala(y, "rua", 3, 0, 0.35)


@som("vidro_surdo", pico=-1.5)
def _():
    """um corpo encontra um vidro grosso: baque, e a placa inteira geme baixinho"""
    y = junta((bate("corpo_mole", 56, 1.0, 0.7), 0), (bate("corpo_mole", 104, 0.7, 0.25), 0.004), (pb(bate("chapa", 58, 1.0, 2.4, 0.35, 1.8), 720), 0.0, 0.55), (pb(bate("vidro", 1150, 0.5, 1.2, 0.3), 2600), 0.002, 0.07),
              (bate("corpo_mole", 150, 0.7, 0.16), 0.23, 0.45), (bate("corpo_mole", 135, 0.7, 0.16), 0.29, 0.38), (pb(bate("chapa", 66, 0.6, 1.4, 0.3), 600), 0.24, 0.18))
    return na_sala(y, "saguao", 3, 0, 0.25)


@som("palma_vidro", pico=-5)
def _():
    """a palma encosta e arrasta um dedo"""
    a = normal(atrito(0.30, pontos([(0, 620), (0.3, 860)], 0.30), modos("taca", 1300, 6, 0.05), 0.25, sopro=0.4)) * arco(0.30, 1.0, 0.4)
    return junta((bate("corpo_mole", 170, 0.8, 0.15), 0.0), (pb(bate("chapa", 74, 0.5, 0.8, 0.3), 520), 0.0, 0.18), (pb(a, 4200), 0.16, 0.10))


@som("dedo_seco", pico=-8)
def _():
    """o indicador aperta um botão que não está lá"""
    return junta((bate("corpo_mole", 260, 0.6, 0.06), 0), (pf(ruido(0.05, 0), 1500, 6000) * ad(0.05, 0.001, 0.02), 0.0, 0.20))


@som("zoom_motor", pico=-6)
def _():
    """o servo do zoom: engrenagem de plástico, um pouco sem óleo"""
    d = 3.2
    v = pontos([(0, 0.55), (0.12, 1.0), (1.6, 1.03), (d - 0.12, 0.98), (d, 0.5)], d)
    e = pontos([(0, 0), (0.05, 1), (d - 0.08, 1), (d, 0)], d)
    f = 292.0 * v * (1 + 0.006 * np.sin(2 * np.pi * 7.3 * tempo(d)[:len(v)]))
    y = sum(seno(f * k, d) * a for k, a in ((1, 0.30), (2, 0.55), (3, 0.40), (4, 0.18), (6.02, 0.22), (9.03, 0.12), (12.1, 0.06)))
    y = normal(y * (0.72 + 0.28 * lento(d, 18.0)) * e) + 0.10 * rms1(pf(ruido(d, 0), 1800, 7500)) * e
    return pf(junta((bate("plastico", 820, 0.5, 0.06), 0.0, 0.5), (y, 0.04, 0.55), (bate("plastico", 640, 0.6, 0.07), d + 0.03, 0.55)), 240, 8000)


# ================================================================ manequins: gesso oco em piso de pedra. Só fazem barulho quando ninguém olha
def _pe_gesso(f, forca=1.0):
    """sapato de vitrine: a sola bate, a perna oca responde, a junta estala"""
    return junta((bate("ceramica", f * 2.3, 0.6 * forca, 0.09), 0.0, 0.75), (bate("madeira_oca", f, forca, 0.11), 0.001, 0.42), (bate("plastico", f * 4.6, 0.8 * forca, 0.05), 0.003, 0.60), (bate("madeira", float(u(900, 1500)), 0.4, 0.05), float(u(0.055, 0.09)), 0.16))


for _n, _f in ((1, 236), (2, 254), (3, 219)):
    som("maneq_passo_%d" % _n, pico=-3)((lambda f: lambda: na_sala(_pe_gesso(f), "saguao", 3, 0, 0.22))(_f))


@som("maneq_range", pico=-4)
def _():
    """ombro e pulso de encaixe girando devagar"""
    d = 1.3
    y = normal(atrito(d, pontos([(0, 11), (0.4, 26), (0.8, 15), (d, 34)], d), modos("caixa", 640, 16, 0.06), 0.5)) * pontos([(0, 0), (0.15, 0.9), (0.9, 0.7), (d, 0)], d)
    return na_sala(junta((y, 0.0, 0.6), (bate("plastico", 610, 0.7, 0.06), 0.86, 0.5), (bate("ceramica", 830, 0.4, 0.08), 0.88, 0.25)), "saguao", 3, 0, 0.18)


@som("maneq_trava", pico=-5)
def _():
    """o instante em que ela olha: a junta trava e cai um pó de gesso"""
    return na_sala(junta((bate("plastico", 720, 0.8, 0.05), 0.0, 0.8), (bate("ceramica", 1180, 0.35, 0.10), 0.003, 0.30), (pf(estalos(0.5, 60, 2200, 7800, (0.001, 0.003)), 1800, 9000) * ad(0.5, 0.01, 0.16), 0.03, 0.10)), "saguao", 3, 0, 0.2)


@som("maneq_conta", pico=-6)
def _():
    """um número da contagem: dedo de gesso batendo na testa de gesso"""
    return na_sala(junta((bate("ceramica", 520, 0.6, 0.12), 0.0, 0.7), (bate("madeira_oca", 262, 0.6, 0.10), 0.001, 0.6)), "saguao", 3, 0, 0.35)


@som("maneq_correm", pico=-2)
def _():
    """no escuro, muitos pés ao mesmo tempo, e param juntos"""
    y = np.zeros(am(2.6))
    g = np.random.default_rng(77)
    for q in range(9):
        t0, ritmo, vol = float(g.uniform(0, 0.25)), float(g.uniform(0.17, 0.25)), float(g.uniform(0.35, 1.0))
        while t0 < 1.55:
            poe(y, _pe_gesso(float(g.uniform(196, 272)), 0.9), t0, 0.34 * vol)
            t0 += ritmo * float(g.uniform(0.9, 1.1))
    for q in range(5):
        poe(y, bate("plastico", float(g.uniform(480, 820)), 0.7, 0.05), 1.62 + q * 0.012, 0.35)
    return na_sala(y, "saguao", 3, 0, 0.3)


@som("pao_parte", pico=-4)
def _():
    """casca de pão rasgando e o miolo soltando"""
    d = 0.75
    e = pontos([(0, 0.2), (0.05, 1), (0.22, 0.7), (0.5, 0.3), (d, 0)], d)
    return junta((estalos(d, 380, 1300, 7200, (0.001, 0.004), env=e), 0, 0.75), (pf(ruido(d, -2), 500, 3200) * e, 0.0, 0.28), (bate("corpo_mole", 210, 0.5, 0.10), 0.46, 0.25))


@som("prato_barro", pico=-4)
def _():
    """prato de ágata pousado no chão de quadra"""
    return na_sala(junta((bate("ceramica", 690, 0.7, 0.22), 0.0, 0.7), (bate("chapa", 910, 0.3, 0.30, 0.3), 0.001, 0.18), (bate("madeira", 170, 0.8, 0.10), 0.0, 0.5), (bate("ceramica", 740, 0.4, 0.12), 0.075, 0.28)), "saguao", 3, 0, 0.12)


# ================================================================ roda
def faz(nome):
    r = R[nome]
    semear(nome)
    x = r["fn"]()
    if r["laco"]:       # o Vorbis reconstrói mal as pontas: um fade curto nelas mata o degrau da volta
        q = 0.05 if nome.startswith("amb") or r["canais"] == 2 else 0.006
        x = bordas(x, q, q)
    m = gravar(nome, x, alvo=r["alvo"], pico=r["pico"], laco=r["laco"], canais=r["canais"], cauda=r["cauda"])
    return nome, m


def main():
    a = sys.argv[1:]
    if "--listar" in a:
        for n, r in R.items():
            print("%-20s %s ch=%d" % (n, "laço  " if r["laco"] else "evento", r["canais"]))
        return 0
    nomes = [x for x in a if not x.startswith("-")] or list(R)
    ruins = [n for n in nomes if n not in R]
    if ruins:
        print("receita desconhecida:", ", ".join(ruins))
        return 2
    cam = os.path.join(AQUI, "medidas_fita02.json")
    med = json.load(open(cam, encoding="utf-8")) if os.path.exists(cam) else {}
    falhas = 0
    with ProcessPoolExecutor(min(16, len(nomes))) as ex:
        fut = {n: ex.submit(faz, n) for n in nomes}
        for n, f in fut.items():
            try:
                _n, m = f.result()
                med[n] = m
                print("%-20s dur=%6.2f ch=%d lufs=%6.1f pico=%5.1f centro=%5d emenda=%s" % (n, m["dur"], m["canais"], m["lufs"], m["pico"], m["centro"], m.get("emenda", "-")), flush=True)
            except Exception as e:  # noqa: BLE001
                falhas += 1
                print("FALHOU %-20s %s: %s" % (n, type(e).__name__, e), flush=True)
    json.dump(med, open(cam, "w", encoding="utf-8", newline="\n"), ensure_ascii=False, indent=1, sort_keys=True)
    print("feitos %d, falhas %d" % (len(nomes) - falhas, falhas))
    return 1 if falhas else 0


if __name__ == "__main__":
    sys.exit(main())
