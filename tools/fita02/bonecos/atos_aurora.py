# -*- coding: utf-8 -*-
"""atos_aurora.py (Blender)  A mae na cozinha: enxuga a mao no avental, vira pisando, oferece a mesa, desmonta, arruma a gola da filha."""
from atuacao import *


def atos(g):
    a = Ator(g, baixa=37, cotovelo=22, curva=5, dedos=20); T = a.toca; D0 = dict(a.base); k = g.J["peito"][2] / 1.30; e = lambda x, y, z: (x * k, y * k, z * k); solto = {q: D0[q] for q in ("mE", "mD", "cE", "cD", "hE", "hD", "lE", "lD", "dE", "dD", "w", "gr", "om")}
    pano = dict(mE=e(0.075, -0.300, -0.255), hE=(-0.80, -0.45, -0.30), lE=(0.15, 0.95, 0.05), cE=(0.9, 0.1, -0.8), mD=e(-0.060, -0.315, -0.245), hD=(0.82, -0.45, -0.22), lD=(-0.15, 0.95, 0.05), cD=(-0.9, 0.1, -0.8), dE=(34, 14), dD=(34, 14), gr=(1, 1), om=(1, 1, 6))
    peso = dict(q=(0.020, 0, -0.004), gq=(-3, 0, 2.0), tr=(2, 5, -2.4), ca=(-1, 3, 4), pE=(0, 0.0, 0, 4, 0), pD=(-0.02, -0.03, 0, -9, 0))
    def esfrega(t, f): s = math.sin(TAU * t / 0.8); f["mE"] = f["mE"] + np.array([0.012 * s, 0, 0.016 * s]) * k; f["mD"] = f["mD"] + np.array([0.014 * s, 0, -0.018 * s]) * k
    T("enxuga", 4.8, [(0, {**peso, **pano})], True, esfrega)
    T("para_mao", 1.6, [(0, {**peso, **pano}), (0.5, dict(ca=(0, 1, 3), dE=(24, 8), dD=(24, 8))), (1.6, dict(ca=(0, -2, 2), tr=(1, 6, -1.5)))])
    parou = {**peso, **pano, "ca": (0, -2, 2), "tr": (1, 6, -1.5), "dE": (24, 8), "dD": (24, 8)}
    aberta = dict(mD=e(-0.33, -0.27, -0.10), hD=(-0.55, -0.80, 0.10), lD=(0.25, -0.10, 0.95), cD=(-0.7, 0.4, -0.9), dD=(10, 4), mE=e(0.10, -0.290, -0.215))
    T("oferece", 3.2, [(0, parou), (0.7, {**aberta, "tr": (-9, 4, -1), "ca": (-13, 4, 3), "gq": (-6, 0, 2)}), (1.5, dict(ca=(-3, 5, 1))), (2.4, dict(ca=(0, 6, 1), mD=e(-0.30, -0.28, -0.11))), (3.2, dict(tr=(-6, 5, -1)))])
    fim = {**parou, **aberta, "mD": e(-0.30, -0.28, -0.11), "tr": (-6, 5, -1), "ca": (0, 6, 1), "gq": (-6, 0, 2)}
    T("escuta", 2.0, [(0, fim), (0.8, dict(ca=(0, 0, 0), tr=(-2, 3, 0))), (2.0, {**pano, "dE": (22, 8), "dD": (22, 8), "gq": (0, 0, 0.5), "tr": (0, 5, 0), "ca": (0, 0, 1)})])
    ouviu = {**fim, **pano, "dE": (22, 8), "dD": (22, 8), "gq": (0, 0, 0.5), "tr": (0, 5, 0), "ca": (0, 0, 1)}
    T("desmonta", 3.4, [(0, ouviu), (0.9, dict(om=(4, 4, 4), tr=(0, 3, 0), ca=(0, 0, -2))), (2.2, dict(om=(-1, -1, 13), tr=(0, 12, 0), ca=(0, 2, 20), q=(0.0, 0, -0.012))), (3.4, dict(ca=(0, 2, 17)))])
    # a gola da filha: as duas maos sobem, puxam as pontas, alisam um ombro, descem. O rosto dela esta a 0,62 m
    go = dict(mE=e(0.075, -0.400, 0.070), hE=(-0.30, -0.86, 0.40), lE=(-0.80, 0.25, -0.50), cE=(0.9, 0.3, -0.7), dE=(40, 26), mD=e(-0.075, -0.400, 0.070), hD=(0.30, -0.86, 0.40), lD=(0.80, 0.25, -0.50), cD=(-0.9, 0.3, -0.7), dD=(40, 26), gr=(1, 1), om=(3, 3, 11))
    T("gola", 5.2, [(0, {**ouviu, "om": (-1, -1, 13), "tr": (0, 12, 0), "ca": (0, 2, 17), "q": (0, 0, -0.012)}), (1.1, {**go, "tr": (0, 7, 0), "ca": (0, 4, 9), "q": (0, -0.03, -0.006)}), (1.45, dict(mE=e(0.088, -0.400, 0.052), mD=e(-0.088, -0.400, 0.052))), (1.8, dict(mE=e(0.075, -0.402, 0.074), mD=e(-0.075, -0.402, 0.074))), (2.6, dict(mD=e(-0.165, -0.395, 0.060), hD=(0.05, -0.80, 0.45), lD=(0.25, 0.05, -0.95), dD=(12, 4), ca=(3, 6, 6))), (3.5, dict(mD=e(-0.215, -0.375, 0.000), ca=(4, 6, 8))), (4.4, dict(mE=e(0.080, -0.385, 0.045), dE=(26, 12), ca=(0, 7, 3))), (5.2, dict(ca=(0, 7, 2)))])
    # gira no lugar pisando miudo
    def miudo(t, f):
        for l, d in (("E", 0.0), ("D", 0.5)): u = (t / 0.86 + d) % 1.0; h = max(0.0, math.sin(TAU * u)); f["p" + l] = np.array([0, 0, 0.035 * h, 0, 10 * h])
        s = math.sin(TAU * t / 0.86); f["q"] = f["q"] + np.array([-0.018 * s, 0, 0.004 * abs(s)]); f["gq"] = f["gq"] + np.array([0, 0, 2.0 * s])
    T("gira", 0.86, [(0, {**pano, "tr": (0, 5, 0), "ca": (0, 0, 3), "rs": 0.3, "vi": 0.2})], True, miudo, passo=1); return a
