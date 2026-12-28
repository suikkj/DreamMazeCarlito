# -*- coding: utf-8 -*-
"""atos_eris.py (Blender)  Eris diante da tela, vista do peito para cima. Em pe no modelo; a mesa esconde o resto.
O espelho da tela troca os lados: a mao esquerda dela cai em cima da mao direita da Oribela."""
from atuacao import *


def atos(g):
    a = Ator(g, baixa=36, cotovelo=22, curva=8, dedos=24); T = a.toca; D0 = dict(a.base); J = g.J; o = np.array(J["cabeca"]); k = o[2] / 1.62; solto = {q: D0[q] for q in ("mE", "mD", "cE", "cD", "hE", "hD", "lE", "lD", "dE", "dD", "w", "gr", "om", "cu")}
    # assistindo: dois dedos na tempora, o cotovelo na mesa, a cabeca pesando na mao. A outra mao na mesa
    tempora = dict(nE=(0.195 * k, -0.170, o[2] - 0.070), hE=(-0.52, 0.42, 0.74), lE=(-0.45, -0.85, 0.10), cE=(0.55, -0.25, -0.95), dE=(7, 20), cu=(74, 0), nD=(-0.13, -0.33, o[2] - 0.41), hD=(0.72, -0.66, -0.10), lD=(0.05, 0.05, -1.0), cD=(-0.9, 0.2, -0.6), dD=(24, 10), w=(1, 1), om=(6, 1, 6))
    ve = {**tempora, "q": (0.0, 0.0, 0.0), "gq": (0, 4, 0), "tr": (2, 17, 1.5), "ca": (3, 9, 5)}
    T("parado", 6.2, [(0, ve)], True)
    # a tela apagou: a mao desce, ela se endireita e encontra o proprio rosto no vidro
    mesa = dict(nE=(0.16, -0.31, o[2] - 0.41), hE=(-0.70, -0.68, -0.10), lE=(-0.05, 0.05, -1.0), cE=(0.9, 0.2, -0.6), dE=(24, 10), cu=(8, 0), om=(1, 1, 5))
    olha = {**ve, **mesa, "gq": (0, 2, 0), "tr": (0, 9, 0), "ca": (0, 2, 1)}
    T("olha", 3.6, [(0, ve), (0.7, dict(ca=(1, 6, 2), cu=(40, 0), dE=(16, 14))), (1.9, {**mesa, "ca": (0, 3, 3), "tr": (0, 11, 0)}), (3.6, olha)])
    T("olha_fica", 5.0, [(0, olha)], True)
    # a mao vai ate onde a outra mao ficou. O pulso para em (0,183; -0,375; 1,655): e o lugar da palma da Oribela na tela
    vidro = dict(nE=(0.186, -0.372, 1.655), hE=(0.02, -0.05, 1.0), lE=(0.0, -1.0, 0.0), cE=(0.8, 0.1, -0.9), dE=(2, 0), cu=(0, 0), om=(4, 1, 9), gq=(0, 5, 0), tr=(-3, 13, 0), ca=(8, -4, 1))
    T("toca", 2.8, [(0, olha), (0.5, dict(ca=(10, 0, 2))), (1.35, dict(nE=(0.20, -0.26, 1.52), hE=(0.05, -0.55, 0.85), lE=(0.0, -0.85, -0.5), dE=(26, 10), cu=(8, 0), tr=(-2, 12, 0), gq=(0, 4, 0))), (2.1, {**vidro, "nE": (0.186, -0.345, 1.650), "hE": (0.02, -0.22, 1.0), "dE": (12, 4)}), (2.8, vidro)])
    T("toca_fica", 5.0, [(0, {**olha, **vidro})], True)
    return a
