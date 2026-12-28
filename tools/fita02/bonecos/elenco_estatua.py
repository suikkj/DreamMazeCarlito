# -*- coding: utf-8 -*-
"""elenco_estatua.py  Os manequins que andam quando ninguem olha: mesma roupa dos parados das vitrines (f02_maneq_1..3 e o terno), com esqueleto e sem pedestal.
Duas cabecas: a de gesso (o olho ve) e a de gente (so a camera da foto ve). O jogo separa pelas camadas: objetos cabeca_gesso e cabeca_foto."""
from vestir import *
import elenco_vitrine as V
import elenco_monstros as M

GESSO = rgb("d9cfbc")


def _separa(b):
    """tira o pedestal; a cabeca de gesso vira objeto a parte"""
    b.pecas = [p for p in b.pecas if p.nome != "base"]; b.lado = 2048
    for p in b.pecas:
        if p.nome == "cabeca": p.extra["objeto"] = "cabeca_gesso"; p.extra["some_na"] = "foto"
    return b


def _vira_foto(b, n0):
    for p in b.pecas[n0:]: p.extra["objeto"] = "cabeca_foto"; p.extra["so_na"] = "foto"; p.sombra = False


def _pescoco(c, cor, x, y, z, fr): return mist(cor, GESSO, passo(-z, 92, 128))      # o gesso sobe pelo pescoco


def _chora(t, C, sobr, iris, iris2, homem=False, labio="a0605a"):
    """quem ficou la dentro: olho cheio, testa franzida, a boca que nao fecha"""
    nariz(t, z=-36 * C, asa=9.6 if homem else 8.4, sombra="8a6252", linha="4a2820", rosa="c47466", forca=0.95)
    boca(t, z=-60 * C, meia=17.5 if homem else 16.0, sorri=-4.2, linha="3c1a18", labio=labio, cima=2.6 if homem else 3.2, baixo=3.8 if homem else 4.6, labio_a=0.75, sombra="8a6252", aberta=2.6, brilho=0.4, canto=1.4)
    o = dict(meia=17.0, cima=6.4, baixo=4.2, tomba=-1.8, cai=0.8, pena=1.0, r=7.0, rp=3.4, olhar=(0.0, 0.2), iris=iris, iris2=iris2, anel="1a120e", sombra="7a5046", sombra_a=0.5, dobra="4a2a22", dobra_h=4.4, asa=0.0 if homem else 1.6, fios=0 if homem else 2, fios_b=0, grosso=0.7, agua="b45a56", agua_a=1.0, olheira="8a5a5e", olheira_a=0.95, cilio="1c100c", umido=1.0)
    olhos(t, x=32, **o); sobrancelhas(t, sobr, 14, 51, 21, 2.0, -5.4, (3.0, 3.6, 2.4, 0.3) if homem else (1.8, 2.4, 1.6, 0.2), fios=50 if homem else 26); rugas(t, "7a5044", 0.6, testa=2, C=C)
    for sx in (1, -1): t.traco([(sx * 34, -9 * C), (sx * 37, -24 * C), (sx * 35, -46 * C), (sx * 27, -72 * C)], [1.8, 2.6, 2.2, 1.0], "f6eeee", 0.62, 0.35); t.mancha((sx * 32, -10), (18, 7), "c4585a", 0.32)


def _mulher(b, tons, sobr, iris, iris2, cab_, coque):
    n0 = len(b.pecas); real = b.cab; F = dict(esc=1.10, homem=0.0, larg=0.96, comp=0.98, pesc=0.82, topo=0.96, desce=6, cume=6.0, base_p=0.92, recuo=0.008, nariz=16, ponte=4.0, orbita=5.2, labio=3.0, maca=3.2, sobr=1.2, queixo=1.0, mand=-0.5, afina=0.05); cara(b, F, tons, lambda t, C, c: _chora(t, C, sobr, iris, iris2), ((39, -18, 18, 10, 0.55), (0, -34, 12, 8, 0.55)), "d06a62", 0.45, extra=_pescoco, orelhas=dict(comp=50, larg=13))
    pc = pinta_cabelo(*cab_); lin = [(0, 43), (28, 41), (52, 28), (74, 8), (95, -3), (120, -18), (150, -30), (180, -34), (210, -30), (240, -18), (265, -3), (286, 8), (308, 28), (332, 41)]; H = Cabelo(b, pc, None, 211 if coque else 212); calota(b, pc, lin, (9, 10, 10, 8, 2.5))
    if coque:      # preso, com fios que escaparam
        for a in np.linspace(20, 340, 15): e = (a + 180) % 360 - 180; H.m([("c", a, float(np.interp(a % 360, [q[0] for q in lin], [q[1] for q in lin])) + 2, 3), ("c", 180 + (e + (360 if e < 0 else 0) - 180) * 0.55, 52, 13), ("c", 180, 40, 16), (0, 96, 26)], 34, perfil=(0.5, 1, 0.9, 0.3), esp=0.14)
        H.m([(0, 88, 34), (22, 112, 40), (4, 128, 22), (-22, 114, 6), (-10, 96, 10), (16, 104, 26)], 36, perfil=(0.4, 1, 1, 1, 0.9, 0.2), esp=0.5)
        for s_, a in ((1, 40), (-1, 318), (1, 62)): H.m([("c", a, 34, 5), ("c", a + s_ * 6, 14, 10), ("c", a + s_ * 9, -14, 12), ("c", a + s_ * 7, -44, 11)], 10, perfil=G5)
    else:      # chanel com franja
        for cam, h in enumerate((9, 14)):
            for a in np.arange(46 + cam * 7, 318, 15): H.m([("c", a * 0.6 + 72, 82, h + 2), ("c", a, 52, h + 6), ("c", a, 14, h + 8), ("c", a, -22, h + 8), ("c", a, -50, h + 1)], 40, perfil=(0.5, 1, 1, 1, 0.55), esp=0.15)
        for a in (-34, -20, -7, 7, 20, 34): H.m([("c", a * 0.5, 82, 11), ("c", a, 56, 14), ("c", a, 30, 13), ("c", a * 1.04, 12, 9)], 24, perfil=(0.5, 1, 1, 0.5), esp=0.15)
    b.cab = real; _vira_foto(b, n0)


def _homem(b, tons, sobr, iris, iris2, cab_, barba):
    n0 = len(b.pecas); real = b.cab; F = dict(esc=1.10, homem=0.9, larg=0.97, comp=0.99, pesc=0.86, topo=0.96, desce=6, cume=6.0, base_p=0.90, recuo=0.008, nariz=21, ponte=6.0, orbita=6.2, labio=2.4, maca=3.0, sobr=3.0, queixo=2.0, mand=1.5, quadrado=0.2)
    def ex(c, cor, x, y, z, fr): return _pescoco(c, barba(c, cor, x, y, z, fr) if barba else cor, x, y, z, fr)
    cara(b, F, tons, lambda t, C, c: _chora(t, C, sobr, iris, iris2, True, "8e5a50"), ((39, -18, 18, 10, 0.40), (0, -34, 12, 8, 0.45)), "c0685c", 0.3, extra=ex, orelhas=dict(comp=56, larg=15)); pc = pinta_cabelo(*cab_); lin = [(0, 46), (26, 44), (48, 32), (66, 14), (80, 4), (100, -5), (130, -20), (160, -30), (180, -32), (200, -30), (230, -20), (260, -5), (280, 4), (294, 14), (312, 32), (334, 44)]; H = Cabelo(b, pc, None, 213); calota(b, pc, lin, (8, 9, 9, 7, 2))
    H.filas(dict(el=70, az=(0, 345), n=12, comp=50, h=12, lift=6, larg=30, jit=0.3), dict(el=46, az=(60, 300), n=14, comp=44, h=9, lift=5, larg=28, jit=0.3), dict(el=22, az=(84, 276), n=13, comp=36, h=7, lift=4, larg=26, jit=0.3)); b.cab = real; _vira_foto(b, n0)


def _de(n, novo):
    b = getattr(V, n)(); b.nome = novo; return _separa(b)


def estatua_1(): b = _de("f02_maneq_1", "estatua_1"); _mulher(b, ("c79a78", "7e5442", "e6c4a0"), "2a1a14", "4a2c18", "8c5a30", ("2c1e18", "5a443a", "120b08", "8e7466", "070403"), False); return b
def estatua_2(): b = _de("f02_maneq_2", "estatua_2"); _mulher(b, ("ecd0bc", "a87e6e", "fae8da"), "4a3020", "44604a", "8ab08e", ("6a4226", "a07048", "3a2010", "cc9c6c", "1c0e06"), True); return b
def estatua_3(): b = _de("f02_maneq_3", "estatua_3"); _homem(b, ("b98a6c", "70493a", "dcb490"), "1e1410", "3a2616", "7a5632", ("1e1613", "463831", "0c0807", "7c6a60", "050303"), barba_curta("1e1511", -40, 0.6)); return b


def estatua_4():
    """o terno da loja: na foto, o rosto riscado de caneta"""
    b = _de("f02_uni_rasurado", "estatua_4"); n0 = len(b.pecas); r = M.rasurado(); nomes = ("cabeca", "orelha", "calota", "mecha", "risco"); b.pecas += [p for p in r.pecas if p.nome.startswith(nomes)]; _vira_foto(b, n0); return b
