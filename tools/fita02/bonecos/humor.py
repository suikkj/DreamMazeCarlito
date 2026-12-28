# -*- coding: utf-8 -*-
"""humor.py  Expressoes do rosto. Cada estado e um conjunto de medidas; o meio-termo entre dois estados e a media delas, por isso a troca
no jogo parece movimento e nao substituicao. Cima = olhos e sobrancelhas; baixo = boca. Os dois trocam separados: ela pode piscar chorando.

  CAMADAS = [(nome de cima, nome de baixo)]   a ordem e a das fatias da folha rosto_<nome>.png"""
from rosto import *


def entre(a, b, k):
    """media das medidas de dois estados"""
    r = {}
    for n in {**a, **b}:
        x, y = a.get(n, b.get(n)), b.get(n, a.get(n))
        r[n] = tuple(p + (q - p) * k for p, q in zip(x, y)) if isinstance(x, tuple) else (x if x == y else (x + (y - x) * k if isinstance(x, (int, float)) and not isinstance(x, bool) else (x if k < 0.5 else y)))
    return r


def muda(base, **k): return {**base, **k}


CAMADAS = [("neutro", "neutro"), ("neutro_meio", "sorriso_1"), ("fechado", "sorriso"), ("triste_1", "triste_1"), ("triste", "triste"), ("triste_meio", "chora"), ("triste_fechado", "fala_a"), ("baixo", "fala_b"), ("susto", "triste_fala_a"), ("firme", "triste_fala_b"), ("riso", "sorriso_fala"), ("chora", "susto")]


def estados_de_cima(ol, so):
    """a partir dos olhos (ol) e sobrancelhas (so) em repouso. so: z, arco, tomba (negativo = ponta de dentro sobe)"""
    h, b = ol["cima"], ol["baixo"]; dz, ar, to = so["z"], so["arco"], so["tomba"]
    meio = lambda q: muda(q, cima=q["cima"] * 0.46, cai=q["cai"] + 0.6, dobra_h=q["dobra_h"] + 2.2)
    n = (ol, so); grossa = tuple(x * 1.35 for x in so["larg"])
    t = (muda(ol, cima=h * 0.96, baixo=b * 0.94, tomba=ol["tomba"] - 2.6, cai=ol["cai"] + 0.5, pena=1.0, r=ol["r"] * 1.05, rp=ol["rp"] * 1.18, olhar=(0.0, -0.4), dobra_h=ol["dobra_h"] + 0.3, agua_a=1.0, olheira_a=ol["olheira_a"] + 0.20, umido=0.75), muda(so, z=dz + 1.8, arco=ar * 0.45, tomba=to - 5.0, larg=grossa))
    ch = (muda(t[0], cima=h * 0.80, baixo=b * 0.70, cai=ol["cai"] + 0.9, pena=1.15, olhar=(0.0, -0.2), olheira_a=ol["olheira_a"] + 0.45, umido=1.0), muda(so, z=dz + 1.0, arco=ar * 0.25, tomba=to - 6.2, larg=grossa))
    return dict(neutro=n, neutro_meio=(meio(ol), so), fechado=(muda(ol, fechado=True), muda(so, z=dz - 0.8)), triste_1=(entre(ol, t[0], 0.5), entre(so, t[1], 0.5)), triste=t, triste_meio=(muda(meio(t[0]), pena=0.6), t[1]), triste_fechado=(muda(t[0], fechado=True, pena=0.5, tomba=ol["tomba"] - 2.4, umido=0.8), muda(t[1], z=dz + 0.8)),
                baixo=(muda(ol, cima=h * 0.62, cai=ol["cai"] + 0.8, pena=0.6, tomba=ol["tomba"] - 1.6, olhar=(0.0, -3.4), dobra_h=ol["dobra_h"] + 1.8, umido=0.4), muda(so, z=dz + 1.0, arco=ar * 0.5, tomba=to - 3.4, larg=grossa)), susto=(muda(ol, cima=h * 1.22, baixo=b * 1.14, cai=0.0, r=ol["r"] * 0.90, rp=ol["rp"] * 0.72, olhar=(0.0, 0.2), dobra_h=ol["dobra_h"] * 0.72, umido=0.45), muda(so, z=dz + 4.2, arco=ar * 1.15, tomba=to - 2.6, larg=grossa)),
                firme=(muda(ol, cima=h * 0.94, baixo=b * 0.90, tomba=ol["tomba"] + 0.5, olhar=(0.0, 0.3), dobra_h=ol["dobra_h"] * 0.86, umido=0.5), muda(so, z=dz - 1.6, arco=ar * 0.95, tomba=to + 1.6, larg=grossa)), riso=(muda(ol, cima=h * 0.94, baixo=b * 0.56, tomba=ol["tomba"] - 1.0, pena=0.35, rp=ol["rp"] * 1.12, umido=0.8), muda(so, z=dz + 2.6, arco=ar * 1.15, tomba=to - 1.6)), chora=ch)


def estados_de_baixo(bo):
    """a partir da boca em repouso (sorri ~ 0)"""
    m, c, b = bo["meia"], bo["cima"], bo["baixo"]; z = bo["z"]; n = bo; t = muda(bo, sorri=bo["sorri"] - 3.6, meia=m * 0.90, cima=c * 0.90, baixo=b * 1.08, z=z + 0.9, canto=1.25, arco=0.5)
    s = muda(bo, sorri=bo["sorri"] + 4.3, meia=m * 1.10, cima=c * 0.88, baixo=b * 0.92, canto=1.0); f = lambda q, a: muda(q, aberta=a, meia=q["meia"] * (0.94 - 0.012 * a), baixo=q["baixo"] * 0.96)
    return dict(neutro=n, sorriso_1=entre(n, s, 0.45), sorriso=s, triste_1=entre(n, t, 0.5), triste=t, chora=muda(t, sorri=bo["sorri"] - 4.6, meia=m * 0.84, cima=c * 0.62, baixo=b * 0.80, z=z + 1.6, canto=1.5, arco=0.3), fala_a=f(n, 2.2), fala_b=f(n, 4.8), triste_fala_a=f(entre(n, t, 0.75), 1.9), triste_fala_b=f(entre(n, t, 0.75), 4.0), sorriso_fala=f(entre(n, s, 0.6), 3.0), susto=muda(f(n, 3.4), meia=m * 0.78, sorri=bo["sorri"] - 1.2))


def lagrima(C, x0=33.0, caminho=((0.0, -6.5), (2.2, -15.0), (3.4, -27.0), (2.0, -41.0), (-2.6, -56.0), (-9.0, -70.0), (-13.5, -83.0))):
    """(hora, forma) de cada ponto do rosto: a gota sai do olho em 0 e chega ao queixo em 1. Um lado desce um pouco depois do outro"""
    q = spline(np.array([(x0 + a, b * C) for a, b in caminho]), 160); arv = cKDTree(q)
    def f(x, z):
        d, i = arv.query(np.stack([np.abs(x), z], -1).reshape(-1, 2)); d, t = d.reshape(x.shape), i.reshape(x.shape) / 159.0; larg = 1.75 + 0.7 * np.sin(t * 9.0) ** 2; return np.clip(t * 0.84 + np.where(x < 0, 0.16, 0.0), 0, 1), np.exp(-(d / larg) ** 2.6)
    return f


def camadas(tela, olhos_, sobr_, boca_, pinta):
    """tela(t): o que nao muda (nariz, brilhos). pinta(tinta) -> pintor da cabeca. Devolve a lista para Boneco.humores"""
    ci, ba = estados_de_cima(olhos_, sobr_), estados_de_baixo(boca_); L = []
    for a, b in CAMADAS:
        t = Tinta(); tela(t)
        if a in ("chora", "triste_fechado"): t.mancha((olhos_["x"], -9.0), (19.0, 8.0), "c4565e", 0.34, espelha=True)      # olho de quem chorou
        if b in ("chora",): t.mancha((0.0, -36.0), (11.0, 8.0), "cc5a60", 0.42)
        boca(t, **ba[b]); olhos(t, **ci[a][0]); sobrancelhas(t, **ci[a][1]); L.append((a, b, pinta(t)))
    return L
