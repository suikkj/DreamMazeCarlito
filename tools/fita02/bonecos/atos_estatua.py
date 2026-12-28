# -*- coding: utf-8 -*-
"""atos_estatua.py (Blender)  Os manequins que andam. O jogador nunca ve um movimento: cada animacao aqui e uma pose parada, escolhida para ser
encontrada quando ela vira a camera. Longe, passadas; perto, maos. Ninguem respira."""
from atuacao import *


def atos(g):
    a = Ator(g, baixa=37, cotovelo=8, curva=1, dedos=9); k = g.J["peito"][2] / 1.30; D0 = dict(a.base); base = dict(rs=0.0, vi=0.0, gr=(1, 1)); e = lambda v: tuple(np.array(v, float) * k); pz = np.array(D0["mE"]); mz = np.array(D0["mD"])
    def P(nome, **f): a.toca(nome, 0.5, [(0, {**base, **f})], False, None, None, 15)
    largo = lambda s=1: dict(pE=(0, -0.34 * s, 0, 0, -13 if s > 0 else 30), pD=(0, 0.34 * s, 0, 0, 30 if s > 0 else -13), q=(0, 0.02, 0)); curto = lambda s=1: dict(pE=(0, -0.20 * s, 0, 0, -6 if s > 0 else 16), pD=(0, 0.20 * s, 0, 0, 16 if s > 0 else -6))
    MF = dict(hE=(-0.10, -0.96, 0.25), lE=(-0.55, 0.0, -0.83), cE=(0.85, 0.35, -0.75), hD=(0.10, -0.96, 0.25), lD=(0.55, 0.0, -0.83), cD=(-0.85, 0.35, -0.75), dE=(5, 0), dD=(5, 0))
    P("parado", tr=(3, 0, 1), gq=(-4, 0, -1.5), ca=(6, 2, -2), pE=(0.02, -0.06, 0, 8, 0))
    # passadas: a primeira ainda e de vitrine, as outras ja querem alguma coisa
    P("passo_1", **largo(1), gq=(-7, 2, 0), tr=(12, 2, 0), ca=(-4, 0, 0), mE=tuple(pz + [0, 0.17 * k, 0.03]), mD=tuple(mz + [0.02, -0.20 * k, 0.06 * k]))
    P("passo_2", **largo(-1), gq=(7, 4, 0), tr=(-13, 5, 0), ca=(6, 7, 0), mE=e((0.12, -0.40, -0.16)), hE=(-0.2, -0.95, 0.05), lE=(-0.6, 0.2, -0.75), cE=(0.8, 0.5, -0.8), mD=tuple(mz + [0, 0.16 * k, 0.02]), dE=(12, 2))
    P("passo_3", **largo(1), gq=(-6, 6, 1), tr=(8, 9, 2), ca=(-2, -11, -8), mE=tuple(pz + [0.03, 0.10 * k, 0.0]), mD=e((-0.10, -0.52, 0.06)), **{q: MF[q] for q in ("hD", "lD", "cD", "dD")})
    # quase la: as duas maos
    P("alcanca_1", **curto(1), gq=(-3, 6, 0), tr=(3, 9, 0), ca=(0, 13, -8), om=(5, 5, 14), mE=e((0.13, -0.545, 0.04)), mD=e((-0.13, -0.545, 0.00)), **MF)
    P("alcanca_2", **largo(-1), gq=(5, 10, 0), tr=(-8, 14, -3), ca=(4, -9, -18), om=(4, 9, 16), mD=e((-0.05, -0.60, 0.16)), hD=(0.05, -0.90, 0.42), lD=(0.3, -0.35, -0.88), cD=(-0.8, 0.4, -0.8), dD=(3, 0), mE=e((0.22, -0.30, -0.16)), hE=(-0.1, -0.95, -0.1), lE=(-0.7, 0.2, -0.65), cE=(0.9, 0.5, -0.5), dE=(10, 0))
    # em cima dela: arrumam a gola, encostam no rosto. Como quem veste
    P("gola", **curto(-1), gq=(2, 3, 0), tr=(-2, 5, 0), ca=(0, 15, 9), om=(3, 3, 10), mE=e((0.085, -0.43, 0.10)), hE=(-0.45, -0.70, 0.55), lE=(-0.85, 0.35, -0.35), cE=(0.95, 0.2, -0.6), dE=(34, 22), mD=e((-0.085, -0.43, 0.08)), hD=(0.45, -0.70, 0.55), lD=(0.85, 0.35, -0.35), cD=(-0.95, 0.2, -0.6), dD=(34, 22))
    P("rosto", **curto(1), gq=(-5, 5, 0), tr=(-9, 7, 2), ca=(6, -14, 3), om=(1, 7, 13), mD=e((-0.03, -0.50, 0.24)), hD=(0.05, -0.55, 0.83), lD=(0.35, -0.90, -0.10), cD=(-0.8, 0.2, -0.9), dD=(12, 4), mE=tuple(pz + [-0.02, -0.06 * k, 0.02]))
    # contando, de cara tampada
    P("conta", pE=(0.0, -0.02, 0, 4, 0), pD=(0, 0.02, 0, -4, 0), tr=(0, 10, 0), gq=(0, 3, 0), ca=(0, 0, 15), om=(3, 3, 15), mE=e((0.052, -0.215, 0.165)), hE=(-0.32, 0.18, 0.93), lE=(-0.18, 0.95, -0.12), cE=(0.55, -0.55, -0.95), dE=(8, 6), mD=e((-0.052, -0.222, 0.160)), hD=(0.32, 0.18, 0.93), lD=(0.18, 0.95, -0.12), cD=(-0.55, -0.55, -0.95), dD=(8, 6))
    # encostado no vidro, e na grade olhando para baixo
    P("vidro", pE=(0.0, -0.05, 0, 3, 0), pD=(0, 0.04, 0, -4, 0), gq=(0, 3, 0), tr=(0, 5, 0), ca=(0, -6, 4), om=(8, 5, 12), mE=e((0.17, -0.36, 0.26)), hE=(0.06, -0.05, 1.0), lE=(0, -1.0, 0), cE=(0.9, 0.1, -0.8), dE=(2, 0), mD=e((-0.16, -0.36, 0.10)), hD=(-0.06, -0.05, 1.0), lD=(0, -1.0, 0), cD=(-0.9, 0.1, -0.8), dD=(2, 0))
    P("grade", pE=(0.01, 0.0, 0, 5, 0), pD=(-0.01, 0.0, 0, -5, 0), gq=(0, 6, 0), tr=(0, 12, 0), ca=(0, 4, 24), om=(2, 2, 10), w=(1, 1), nE=(0.27, -0.42, 1.10), hE=(-0.10, -0.95, -0.28), lE=(0, 0.25, -1.0), cE=(0.8, 0.5, -0.5), dE=(40, 20), nD=(-0.27, -0.42, 1.10), hD=(0.10, -0.95, -0.28), lD=(0, 0.25, -1.0), cD=(-0.8, 0.5, -0.5), dD=(40, 20))
    return a
