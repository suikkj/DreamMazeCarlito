# -*- coding: utf-8 -*-
"""Fliperama (andar 3), segunda leva: a boca do Mascote (entrada da Casa dos Espelhos), o simulador, a leitora de cartoes, os
carros de bate-bate em sete cores e a moldura dos paineis do carrossel.   Saida: assets/fita02/mod/f02_*.glb
  blender -b --factory-startup --python tools/fita02/blender/modN_fliperama.py -- [boca simulador leitora bate moldura]
Frente das pecas = -Y (vira +Z no Godot)."""
import os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from modM_vila import *
import cri2_comum as C2
from cri4_parque import malha_de

OURO = "liso|c89a40|0.28|0.75|0"; CROMO_ = "liso|c8ccd0|0.16|0.85|0"; PRETO_ = "liso|0c0d10|0.55|0.1|0"; BORR = "liso|121316|0.85|0|0"


def parte(v, f, m):
    """so as faces marcadas, com os vertices renumerados"""
    fs = [list(q) for q, k in zip(f, m) if k]; us = np.unique(np.concatenate([np.array(q) for q in fs])); mp = -np.ones(len(v), int); mp[us] = np.arange(len(us)); return v[us], [[int(mp[i]) for i in q] for q in fs]


# ------------------------------------------------------------------ a boca do Mascote, de parque velho: fibra pintada na parede
def boca():
    novo(); c = C2.Campo((-2.34, -1.56, -0.05), (2.34, 0.10, 4.98), 0.026)
    c.une(C2.elip((0, 0.0, 2.55), (1.70, 1.00, 1.84)))
    for s in (1, -1): c.une(C2.elip((s * 1.08, -0.30, 1.50), (0.90, 0.82, 0.98)), 0.45)
    c.une(C2.caixa((0, -0.22, 0.55), (1.78, 0.70, 0.64), None, 0.30), 0.40)
    for s in (1, -1): c.une(C2.elip((s * 0.40, -0.98, 2.80), (0.50, 0.36, 0.32)), 0.20); c.une(C2.elip((s * 0.74, -0.74, 3.86), (0.52, 0.30, 0.18)), 0.22)
    c.une(C2.tubo([(-0.86, -0.12, 3.95), (-1.22, -0.16, 4.42), (-1.70, -0.18, 4.72)], [0.30, 0.31, 0.15]), 0.16)
    c.une(C2.tubo([(0.90, -0.12, 3.98), (1.30, -0.20, 4.48), (1.72, -0.30, 4.40), (1.90, -0.36, 3.86)], [0.28, 0.27, 0.28, 0.17]), 0.14)
    c.tira(C2.caixa((0, -0.70, 1.08), (0.92, 1.70, 1.46), None, 0.34), 0.05)
    EY = [np.array([s * 0.70, -1.02, 3.30]) for s in (1, -1)]
    for e in EY: c.tira(C2.elip(tuple(e), (0.40, 0.52, 0.50)), 0.05)
    c.corta(lambda X, Y, Z: Y - 0.03); c.corta(lambda X, Y, Z: -Z - 0.0)
    v, f = malha_de(c, 30000); v = np.asarray(v); cen = np.array([v[list(q)].mean(0) for q in f])
    olho = np.zeros(len(f), bool)
    for e in EY: olho |= (((cen - e) / np.array([0.415, 0.535, 0.515])) ** 2).sum(1) < 1.0
    goela = (np.abs(cen[:, 0]) < 0.932) & (cen[:, 2] < 2.552) & ~olho; blush = np.zeros(len(f), bool)
    for s in (1, -1): blush |= (np.hypot(cen[:, 0] - s * 1.32, cen[:, 2] - 1.86) < 0.30) & (cen[:, 1] < -0.45)
    pele = ~(olho | goela | blush); PEL = "uvn|painted_plaster_wall|0.9|cfa878|0.8|0"
    ps = [(parte(v, f, pele), PEL), (parte(v, f, olho), "liso|050405|0.35|0|0"), (parte(v, f, goela), "liso|4a1418|0.5|0|0"), (parte(v, f, blush), "uvn|painted_plaster_wall|0.9|b8685a|0.8|0")]
    fr = v[v[:, 1] < -0.05]
    def frente(x, z, r=0.09): d = np.hypot(fr[:, 0] - x, fr[:, 2] - z); k = d < r; return float(fr[k, 1].min()) if k.any() else -0.4
    def costura(pts, r=0.017, passo=0.12, L=0.20):
        pts = np.array(pts); ps.append((tubo(pts, r, 7, 1), "liso|2a1010|0.8|0|0")); d = np.concatenate([[0], np.cumsum(np.linalg.norm(np.diff(pts, axis=0), axis=1))])
        for q in np.arange(passo * 0.5, d[-1], passo):
            p = np.array([np.interp(q, d, pts[:, k]) for k in range(3)]); a = np.array([np.interp(min(q + 0.03, d[-1]), d, pts[:, k]) for k in range(3)]) - np.array([np.interp(max(q - 0.03, 0), d, pts[:, k]) for k in range(3)]); n = np.array([-a[2], 0, a[0]]); n = n / (np.linalg.norm(n) + 1e-9)
            a0, a1 = p + n * L / 2, p - n * L / 2; a0[1] = frente(a0[0], a0[2], 0.06) - 0.014; a1[1] = frente(a1[0], a1[2], 0.06) - 0.014; m = (a0 + a1) / 2; m[1] = min(m[1], p[1]) - 0.012; ps.append((tubo([a0, m, a1], 0.013, 6, 3), "liso|2a1010|0.8|0|0"))
    for s in (1, -1): costura([(x, frente(x, z, 0.06) - 0.010, z) for x, z in ((s * (1.03 + 0.70 * t), 2.34 + 0.66 * t ** 1.4) for t in np.linspace(0, 1, 16))])
    costura([(x, frente(x, z, 0.06) - 0.010, z) for x, z in ((0.20 + 0.10 * math.sin(t * 5), 3.40 + 0.92 * t) for t in np.linspace(0, 1, 14))], passo=0.14, L=0.17)
    # labio, lampadas em volta, dentes, nariz
    def arco(e): R = 0.34 + e; h = 2.20; xs = 0.92 + e; q = [(-xs, z) for z in np.linspace(0.03, h, 12)] + [(-xs + R - R * math.cos(a), h + R * math.sin(a)) for a in np.linspace(0, PI / 2, 9)[1:]]; return q + [(x, h + R) for x in np.linspace(-xs + R, xs - R, 9)[1:-1]] + [(-x, z) for x, z in q[::-1]]
    lb = np.array([(x, frente(x * 1.05, z * 1.015, 0.10) - 0.0, z) for x, z in arco(0.02)]); k = np.array([1, 2, 3, 2, 1.0]) / 9
    lb[2:-2, 1] = np.convolve(lb[:, 1], k, "valid"); ps.append((tubo(lb, 0.055, 12, 2), "liso|7a1f2c|0.35|0|0"))
    q = np.array(arco(0.19)); d = np.concatenate([[0], np.cumsum(np.linalg.norm(np.diff(q, axis=0), axis=1))])
    for t in np.arange(0.14, d[-1], 0.235): x, z = np.interp(t, d, q[:, 0]), np.interp(t, d, q[:, 1]); y = frente(x, z, 0.07); ps += [(esfera((x, y - 0.035, z), 0.042, 12, 8), LUZ_("3.2")), (torno([(0, -0.02), (0.035, -0.02), (0.035, 0.012), (0, 0.012)], (0, 0, 0), 10), PRETO_)]; vf = ps[-1][0]; ps[-1] = ((girar(vf, X, 90)[0] + np.array([x, y, z]), girar(vf, X, 90)[1]), PRETO_)
    for i in range(6): x = (i - 2.5) * 0.235; ps.append((girar(alm((x, frente(x, 2.66) + 0.13, 2.45), (0.205, 0.14, 0.26 + 0.03 * (i % 2)), 0.05, 0.045), Y, (i * 37 % 9) - 4, (x, 0, 2.55)), "liso|d8cca8|0.35|0|0"))
    ps += [(esfera((0, frente(0, 3.02) - 0.02, 3.04), (0.24, 0.15, 0.17), 26, 16), "liso|b8606a|0.30|0|0"), (tubo([(0, frente(0, 2.86) - 0.02, 2.90), (0, frente(0, 2.72) - 0.02, 2.72), (0, frente(0, 2.62, 0.06) - 0.02, 2.62)], 0.015, 6, 3), "liso|2a1010|0.8|0|0")]
    ps += [(alm((0, -2.55, 0.010), (1.46, 3.0, 0.020), 0.02, 0.008), "uvn|rough_linen|0.35|7a1c24|1|0")] + [(alm((s * 0.70, -2.55, 0.011), (0.05, 3.0, 0.022), 0.01, 0.006), "liso|b8903c|0.6|0.2|0") for s in (-1, 1)]
    grava("f02_boca", lotes(ps))
    # leitor de pulseira num pedestal
    novo(); ps = [(torno([(0, 0), (0.17, 0), (0.17, 0.02), (0.05, 0.05), (0.032, 0.09), (0.032, 1.02), (0, 1.02)], n=24), CROMO_), (girar(alm((0, 0, 1.12), (0.30, 0.08, 0.24), 0.03, 0.02), X, -28, (0, 0, 1.12)), "liso|23262a|0.4|0.2|0"), (girar(torno([(0.058, -0.052), (0.072, -0.052), (0.072, -0.040), (0.058, -0.040)], (0, 0, 0), 30), X, 90), "liso|ff3a30|0.4|0|3.0")]
    vf = ps[-1][0]; ps[-1] = (girar((vf[0] * np.array([1, 1, 1]) + np.array([0, -0.09, 1.13]), vf[1]), X, -28, (0, 0, 1.12)), ps[-1][1]); grava("f02_leitor_pulseira", lotes(ps))


# ------------------------------------------------------------------ simulador de viagem
def simulador():
    novo(); zc, p = 2.85, 0.80; XX = [-2.15, -2.08, -1.80, -1.1, 0, 1.0, 1.55, 1.90, 2.15, 2.28]; A = [0.88, 1.02, 1.20, 1.33, 1.36, 1.32, 1.16, 0.92, 0.60, 0.34]; B = [0.95, 1.10, 1.32, 1.46, 1.50, 1.44, 1.24, 0.96, 0.60, 0.33]; n = 56
    ab = lambda x: (np.interp(x, XX, A), np.interp(x, XX, B)); sg = lambda t: math.copysign(abs(t) ** p, t)
    def sec(x, e=0.0): a, b = ab(x); return [(x, (a + e) * sg(math.cos(t)), zc + (b + e) * sg(math.sin(t))) for t in np.arange(n) * TAU / n]
    def ys(x, z): a, b = ab(x); return -a * max(0.0, 1 - min(1, abs((z - zc) / b)) ** (1 / p)) ** p
    xs = np.concatenate([[-2.15, -2.12, -2.06], np.linspace(-1.95, 1.9, 24), [2.0, 2.1, 2.2, 2.28]]); v, f = loft([sec(x) for x in xs], True, (True, True)); v = np.asarray(v); cen = np.array([v[list(q)].mean(0) for q in f]); an = np.degrees(np.arctan2((cen[:, 2] - zc) / np.interp(cen[:, 0], XX, B), np.abs(cen[:, 1]) / np.interp(cen[:, 0], XX, A)))
    vid = (cen[:, 0] > 1.52) & (an > 2) & (an < 78); bar = (an < -34) & ~vid; fx = (an >= -34) & (an < -24) & ~vid; cas = ~(vid | bar | fx)
    ps = [(parte(v, f, cas), "liso|d6cdb6|0.30|0|0"), (parte(v, f, bar), "liso|a83c28|0.32|0|0"), (parte(v, f, fx), "liso|e0a83a|0.32|0|0"), (parte(v, f, vid), "liso|0a121c|0.05|0.2|0")]
    for x in (-1.80, -0.62, 0.62, 1.50): ps.append((tubo(sec(x, 0.002), 0.010, 5, 1, True), PRETO_)); ps += [(esfera(q, 0.013, 6, 4), CROMO_) for d in (-0.055, 0.055) for q in sec(x + d, 0.002)[::2]]
    for x in (0.0, 0.62 + 0.42, -0.02 - 0.0):                                                   # vigias
        if x == -0.02: continue
        y = ys(x, 3.08); c = np.array([x, y, 3.08]); ps += [(tubo([c + [0.30 * math.cos(t), -0.02, 0.30 * math.sin(t)] for t in np.arange(36) * TAU / 36], 0.042, 10, 1, True), CROMO_), (loft([[c + [0.28 * math.cos(t), -0.006, 0.28 * math.sin(t)] for t in np.arange(30) * TAU / 30], [c + [0.002 * math.cos(t), -0.03, 0.002 * math.sin(t)] for t in np.arange(30) * TAU / 30]], True, (False, True)), "liso|bfe0ff|0.2|0|1.1")] + [(esfera(c + [0.30 * math.cos(t), -0.066, 0.30 * math.sin(t)], 0.014, 6, 4), PRETO_) for t in np.arange(8) * TAU / 8]
    # escotilha com janela redonda, maçaneta de roda e degrau
    xh = -1.20; rr = [(sx, sz) for sx, sz in ((-0.40, 0.16), (-0.30, 0.0), (0.30, 0.0), (0.40, 0.16), (0.40, 1.62), (0.30, 1.76), (-0.30, 1.76), (-0.40, 1.62))]; ct = [(xh + a, ys(xh + a, 1.92 + b) - 0.012, 1.92 + b) for a, b in rr]; cd = []
    for i in range(len(ct)): a, b = np.array(ct[i]), np.array(ct[(i + 1) % len(ct)]); cd += [(q[0], ys(q[0], q[2]) - 0.012, q[2]) for q in (a + (b - a) * t for t in np.linspace(0, 1, 7)[:-1])]
    ps += [(tubo(cd, 0.026, 8, 1, True), BORR)]; c = np.array([xh, ys(xh, 3.16), 3.16]); ps += [(tubo([c + [0.19 * math.cos(t), -0.02, 0.19 * math.sin(t)] for t in np.arange(28) * TAU / 28], 0.030, 9, 1, True), CROMO_), (loft([[c + [0.18 * math.cos(t), -0.008, 0.18 * math.sin(t)] for t in np.arange(26) * TAU / 26]] * 2, True, (False, True)), "liso|ffd8a0|0.2|0|0.9")]
    c = np.array([xh + 0.18, ys(xh + 0.18, 2.55) - 0.07, 2.55]); ps += [(tubo([c + [0.12 * math.cos(t), 0, 0.12 * math.sin(t)] for t in np.arange(24) * TAU / 24], 0.013, 8, 1, True), CROMO_)] + [(tubo([c, c + [0.12 * math.cos(t), 0, 0.12 * math.sin(t)]], 0.009, 6, 0), CROMO_) for t in (0.5, 0.5 + TAU / 3, 0.5 + 2 * TAU / 3)]
    for z in (2.20, 3.42): ps += [(tubo([(xh - 0.43, ys(xh - 0.43, z) - 0.03, z - 0.07), (xh - 0.43, ys(xh - 0.43, z) - 0.03, z + 0.07)], 0.024, 9, 0), CROMO_)]
    for k in range(6): z = 1.70 - 0.29 * k; y = -1.36 - 0.21 * k; ps += [(bx((xh, y, z), (0.80, 0.24, 0.035)), "uvn|metal_plate|0.6|8a8e92|0.8|0.4")]
    for s in (-1, 1): x = xh + s * 0.42; ps += [(loft([[(x + a * 0.018, y + b * 0.05, z + b * 0.03) for a, b in ((-1, -1), (1, -1), (1, 1), (-1, 1))] for y, z in ((-1.26, 1.76), (-2.52, 0.03))], True, (True, True)), PRETO_), (tubo([(x, -1.34, 1.70), (x, -1.34, 2.55), (x, -2.44, 1.00), (x, -2.44, 0.10)], 0.018, 8, 3), "liso|e0a83a|0.4|0.1|0"), (tubo([(x, -1.36, 2.12), (x, -2.42, 0.62)], 0.012, 7, 0), "liso|e0a83a|0.4|0.1|0")]
    # mesa de seis pistoes
    hz = "liso|2a2c30|0.5|0.2|0"; ps += [(alm((0, 0, 0.07), (3.7, 2.5, 0.14), 0.06, 0.02), hz), (alm((0, 0, 1.36), (2.7, 1.5, 0.14), 0.05, 0.02), hz)] + [(loft([[(x, y * 0.66, 1.43), (x, y * 0.80, 1.60)] for y in ()], False), hz) for x in ()]
    for x in (-0.95, 0.95): ps.append((loft([[(x + s * 0.06, y, zc - ab(x)[1] * max(0.0, 1 - (abs(y) / ab(x)[0]) ** (1 / p)) ** p + 0.03) for y in np.linspace(-0.85, 0.85, 13)] + [(x + s * 0.06, 0.85, 1.40), (x + s * 0.06, -0.85, 1.40)] for s in (-1, 1)], True, (True, True)), hz))
    bs = [(-1.60, -0.95), (-1.60, 0.95), (0.20, 1.08), (1.50, 0.85), (1.50, -0.85), (0.20, -1.08)]; tp = [(-1.15, -0.25), (-1.15, 0.25), (-0.10, 0.58), (1.12, 0.25), (1.12, -0.25), (-0.10, -0.58)]
    for (x0, y0), (x1, y1) in zip(bs, tp): a, b = np.array([x0, y0, 0.24]), np.array([x1, y1, 1.24]); m = a + (b - a) * 0.56; ps += [(tubo([a, m], 0.085, 14, 0), "liso|c0b8a4|0.35|0.1|0"), (tubo([m - (b - a) * 0.02, m + (b - a) * 0.03], 0.098, 14, 0), hz), (tubo([m, b], 0.046, 12, 0), CROMO_), (esfera(a, 0.10, 14, 9), hz), (esfera(b, 0.075, 14, 9), hz), (tubo([a + [0, 0, 0.10], a + [0.10, 0.05, 0.30], m + [0.12, 0.05, -0.05], m], 0.016, 7, 5), BORR)]
    for i in range(26): s = i / 26.0; x = -1.85 + 3.7 * s; ps.append((loft([[(x, -1.252, 0.02), (x + 0.07, -1.252, 0.02)], [(x + 0.07, -1.252, 0.12), (x + 0.14, -1.252, 0.12)]], False), "liso|e0a83a|0.5|0|0")); ps[-1] = (par(ps[-1][0]), ps[-1][1])
    for k, y in enumerate((-0.35, 0.0, 0.35)): ps.append((tubo([(-2.12, y, 2.5), (-2.75, y * 1.4, 2.3), (-2.95, y * 1.8, 0.9), (-2.75, y * 2.2, 0.06), (-3.4, y * 2.6, 0.05)], 0.045, 9, 8), BORR))
    ps += [(torno([(0, 0), (0.13, 0), (0.13, 0.05), (0, 0.05)], (-0.9, 0, 4.29), 20), hz), (torno([(0.10, 0.05), (0.10, 0.17), (0.05, 0.23), (0, 0.24)], (-0.9, 0, 4.29), 20), "liso|ff9a30|0.2|0|2.2")] + [(alm((0.35 + 0.16 * i, 0, 4.35), (0.08, 0.80, 0.05), 0.02, 0.015), hz) for i in range(5)]; grava("f02_simulador", lotes(ps))


# ------------------------------------------------------------------ leitora de cartoes perfurados
def leitora():
    novo(); ch = "uvn|painted_plaster_wall|0.6|7d8d86|0.55|0"; ES = "liso|22282a|0.42|0.15|0"; ps = [(alm((0, 0.0, 0.50), (2.20, 0.84, 0.82), 0.03, 0.02), ch), (bx((0, 0.02, 0.05), (2.08, 0.74, 0.10)), BORR), (alm((0, 0.32, 1.60), (1.98, 0.34, 1.02), 0.04, 0.025), ch), (alm((0, 0.33, 2.36), (1.98, 0.32, 0.46), 0.05, 0.03), ch), (bx((0, 0.33, 2.115), (1.90, 0.28, 0.03)), BORR)]
    ps.append((loft([[(x, -0.50, 0.90), (x, -0.50, 0.985), (x, 0.16, 1.135), (x, 0.16, 0.90)] for x in (-1.10, 1.10)], True, (True, True)), ES)); inc = math.degrees(math.atan2(0.15, 0.66)); S = lambda x, t, h=0.0: (x, -0.50 + 0.66 * t, 0.985 + 0.15 * t + h)
    for s in (-1, 1):                                                                            # portas com veneziana e trinco
        x = s * 0.53; ps += [(alm((x, -0.426, 0.50), (0.98, 0.02, 0.72), 0.02, 0.008), ch), (alm((x + s * -0.40, -0.445, 0.56), (0.05, 0.03, 0.14), 0.01, 0.01), CROMO_)] + [(girar(bx((x, -0.441, 0.22 + 0.045 * k), (0.62, 0.030, 0.006)), X, -35, (x, -0.441, 0.22 + 0.045 * k)), BORR) for k in range(6)]
    for i in range(4):                                                                           # teclado e botoes
        for j in range(3): ps.append((girar(alm(S(0.42 + 0.115 * i, 0.26 + 0.21 * j, 0.022), (0.092, 0.092, 0.045), 0.018, 0.012), X, inc, S(0.42 + 0.115 * i, 0.26 + 0.21 * j)), "liso|%s|0.4|0|0" % ("d8cfb4" if (i + j) % 5 else "b8583a")))
    for i in range(7): ps.append((esfera(S(-0.92 + 0.13 * i, 0.72, 0.018), 0.026, 12, 8), "liso|%s|0.3|0|%s" % (("ff5a3a", "ffc46a", "7fe0a0")[i % 3], "2.4" if i in (1, 2, 5) else "0.15"))); ps.append((torno([(0.030, 0), (0.038, 0), (0.038, 0.012), (0.030, 0.012)], S(-0.92 + 0.13 * i, 0.72), 16), CROMO_))
    ps += [(girar(torno([(0, 0), (0.075, 0), (0.085, 0.03), (0.07, 0.055), (0, 0.065)], S(-0.80, 0.34), 26), X, inc, S(-0.80, 0.34)), "liso|a82a22|0.3|0|0"), (girar(torno([(0.09, 0), (0.105, 0), (0.105, 0.014), (0.09, 0.014)], S(-0.80, 0.34), 26), X, inc, S(-0.80, 0.34)), "liso|e0b03a|0.5|0|0")]
    for k in range(3): a = S(-0.44 + 0.17 * k, 0.36); ps += [(torno([(0, 0), (0.020, 0), (0.020, 0.02), (0, 0.02)], a, 14), CROMO_), (tubo([a, (a[0], a[1] - 0.02 * (1 if k % 2 else -1), a[2] + 0.075)], 0.008, 7, 0), CROMO_)]
    cx, cz = -0.28, 1.72; ps += [(loft([[(cx + sx * w, y, cz + sz * h) for sx, sz in ((-1, -1), (1, -1), (1, 1), (-1, 1))] for w, h, y in ((0.70, 0.32, 0.15), (0.70, 0.32, 0.085), (0.665, 0.285, 0.075), (0.575, 0.232, 0.14))], True, (False, False)), ES), (bx((cx, 0.150, cz), (1.17, 0.012, 0.48)), "liso|06140d|0.10|0|0.35")]
    xs = 0.66; ps += [(alm((xs, 0.135, 1.72), (0.50, 0.05, 0.52), 0.03, 0.015), "liso|b08a3c|0.32|0.7|0"), (loft([[(xs + sx * w, y, 1.66 + sz * h) for sx, sz in ((-1, -1), (1, -1), (1, 1), (-1, 1))] for w, h, y in ((0.20, 0.050, 0.108), (0.20, 0.050, 0.085), (0.175, 0.018, 0.112))], True, (False, True)), PRETO_)] + [(par(loft([[(xs - 0.035 + 0.0, 0.106, 1.90 - 0.055 * k), (xs + 0.035, 0.106, 1.90 - 0.055 * k)], [(xs - 0.001, 0.106, 1.865 - 0.055 * k), (xs + 0.001, 0.106, 1.865 - 0.055 * k)]], False)), "liso|7fe0a0|0.4|0|2.0") for k in range(3)]
    ps += [(loft([[(xs + sx * 0.19, y, z) for sx in (-1, 1)] for y, z in ((0.11, 1.34), (-0.04, 1.28), (-0.06, 1.33))], False), CROMO_)]; ps[-1] = (par(ps[-1][0]), CROMO_)
    ps.append((bx((0, 0.165, 2.36), (1.74, 0.012, 0.36)), "liso|10181a|0.12|0.1|0"))               # rolos de fita atras do vidro
    for x, r in ((-0.52, 0.150), (0.52, 0.118)): ps += [((lambda vf: (vf[0] + np.array([x, 0.158, 2.36]), vf[1]))(girar(torno([(0.0, 0.0), (0.168, 0.0), (0.168, 0.006), (0.0, 0.006)], n=34), X, 90)), "liso|a8acae|0.25|0.7|0"), ((lambda vf: (vf[0] + np.array([x, 0.153, 2.36]), vf[1]))(girar(torno([(0.055, 0.0), (r, 0.0), (r, 0.008), (0.055, 0.008)], n=34), X, 90)), "liso|2a1c14|0.4|0|0")] + [((lambda vf: (vf[0] + np.array([x + 0.105 * math.cos(t), 0.144, 2.36 + 0.105 * math.sin(t)]), vf[1]))(girar(torno([(0, 0), (0.030, 0), (0.030, 0.003), (0, 0.003)], n=14), X, 90)), PRETO_) for t in (0.4, 0.4 + TAU / 3, 0.4 + 2 * TAU / 3)]
    ps += [(tubo([(-0.40, 0.150, 2.30), (-0.16, 0.148, 2.22), (0.16, 0.148, 2.22), (0.42, 0.150, 2.32)], 0.004, 4, 2), "liso|2a1c14|0.4|0|0"), (alm((0, 0.146, 2.235), (0.22, 0.03, 0.07), 0.01, 0.01), CROMO_)] + [(tubo([(0.8 - 0.1 * k, 0.45, 0.5), (0.85 - 0.1 * k, 0.62, 0.2), (1.2 + 0.1 * k, 0.75, 0.04), (2.0, 0.8 + 0.12 * k, 0.03)], 0.028, 8, 6), BORR) for k in range(3)]; grava("f02_leitora", lotes(ps))


# ------------------------------------------------------------------ carros de bate-bate: sete cores, faixa, farol, cinto no 009
def bate():
    c = C2.Campo((-0.72, -1.05, 0.05), (0.72, 1.05, 1.15), 0.013); c.une(C2.caixa((0, 0.02, 0.33), (0.43, 0.78, 0.17), None, 0.15)); c.une(C2.elip((0, -0.52, 0.47), (0.38, 0.36, 0.20)), 0.14); c.une(C2.caixa((0, 0.66, 0.62), (0.40, 0.11, 0.31), None, 0.09), 0.12)
    for s in (1, -1): c.une(C2.elip((s * 0.24, -0.70, 0.49), (0.115, 0.16, 0.115)), 0.06); c.une(C2.elip((s * 0.30, 0.76, 0.62), (0.07, 0.13, 0.26)), 0.08)
    c.tira(C2.caixa((0, 0.14, 0.74), (0.30, 0.38, 0.34), None, 0.09), 0.05); v, f = malha_de(c, 10000); v = np.asarray(v); fl = [list(q) for q in f]; cen = np.array([v[q].mean(0) for q in fl]); nor = np.array([np.cross(v[q[1]] - v[q[0]], v[q[2]] - v[q[0]]) for q in fl]); nor /= np.linalg.norm(nor, axis=1)[:, None] + 1e-12
    dentro = (np.abs(cen[:, 0]) < 0.31) & (cen[:, 1] > -0.25) & (cen[:, 1] < 0.54) & (cen[:, 2] > 0.36); faixa = (np.abs(np.abs(cen[:, 0]) - 0.115) < 0.036) & (cen[:, 2] > 0.30) & ~dentro & (np.abs(nor[:, 0]) < 0.75); baixo = (cen[:, 2] < 0.235) & ~faixa
    st = C2.Campo((-0.36, 0.10, 0.20), (0.36, 0.72, 1.02), 0.012); st.une(C2.caixa((0, 0.30, 0.40), (0.27, 0.21, 0.08), None, 0.06)); st.une(C2.caixa((0, 0.52, 0.66), (0.27, 0.065, 0.28), None, 0.05), 0.05)
    for k in range(4): st.tira(C2.caixa(((k - 1.5) * 0.135, 0.452, 0.66), (0.006, 0.014, 0.26), None, 0.004), 0.012)
    banco = malha_de(st, 2600); w_, l_ = 0.55, 0.92; q = []
    for i in range(72): a = i * TAU / 72; ca, sa = math.cos(a), math.sin(a); e = 0.42; q.append([w_ * abs(ca) ** e * np.sign(ca), 0.02 + l_ * abs(sa) ** e * np.sign(sa), 0.235])
    for nome, cor, fx, bc in (("1", "b8322c", "efe3c8", "2a1c1a"), ("2", "2a5ca8", "efe3c8", "2a1c1a"), ("3", "d89a28", "1c1a1e", "5a1c20"), ("4", "2f8a4c", "efe3c8", "2a1c1a"), ("5", "7a40a4", "46d8e8", "1a1822"), ("6", "d06a30", "1c1a1e", "2a1c1a"), ("9", "e8dfc8", "b8322c", "6a1c22")):
        novo(); ps = [(parte(v, f, ~(faixa | baixo | dentro)), "liso|%s|0.14|0.05|0" % cor), (parte(v, f, faixa), "liso|%s|0.16|0|0" % fx), (parte(v, f, baixo), BORR), (parte(v, f, dentro), "liso|17181c|0.6|0|0"), (banco, "liso|%s|0.42|0|0" % bc), (tubo(q, 0.092, 14, 0, True), "liso|17181a|0.62|0|0")]
        ps += [(tubo([[x * 1.165, 0.02 + (y - 0.02) * 1.098, z] for x, y, _ in q], 0.0075, 6, 0, True), CROMO_) for z in (0.195, 0.235, 0.275)] + [(tubo([(0, -0.30, 0.52), (0, -0.10, 0.72)], 0.017, 10, 0), CROMO_)]
        d = np.array([0, 0.20, 0.18]); d = d / np.linalg.norm(d); u = np.array([1.0, 0, 0]); n = np.cross(d, u); ct = np.array([0, -0.09, 0.73]); ps += [(tubo([ct + 0.150 * (math.cos(a) * u + math.sin(a) * n) for a in np.arange(28) * TAU / 28], 0.015, 9, 1, True), PRETO_), (esfera(ct, (0.045, 0.045, 0.045), 14, 9), CROMO_)] + [(tubo([ct, ct + 0.150 * (math.cos(a) * u + math.sin(a) * n)], 0.010, 7, 0), CROMO_) for a in (0.2, PI - 0.2, -PI / 2)]
        for x in (-0.24, 0.24): ps += [(esfera((x, -0.848, 0.49), (0.072, 0.030, 0.072), 20, 10), "liso|fff2cc|0.2|0|2.2"), (tubo([[x + 0.076 * math.cos(a), -0.846, 0.49 + 0.076 * math.sin(a)] for a in np.arange(24) * TAU / 24], 0.013, 8, 1, True), CROMO_)]
        for x in (-0.24, 0.24): ps.append((esfera((x * 1.25, 0.885, 0.66), (0.035, 0.018, 0.045), 12, 8), "liso|d8281e|0.3|0|1.4"))
        ps += [(torno([(0, 0), (0.115, 0), (0.115, 0.010), (0, 0.012)], (0, -0.50, 0.664), 30), "liso|efe8d4|0.3|0|0"), (torno([(0.115, 0), (0.127, 0), (0.127, 0.012), (0.115, 0.012)], (0, -0.50, 0.664), 30), CROMO_), (tubo([(0, 0.80, 0.30), (0, 0.80, 2.96)], 0.019, 10, 0), "liso|9a9a94|0.35|0.7|0"), (tubo([(0, 0.80, 2.92), (0, 0.74, 3.04), (0, 0.92, 3.10)], [0.012, 0.010, 0.006], 7, 4), "liso|b08a3c|0.3|0.7|0"), (torno([(0, 0), (0.05, 0), (0.05, 0.10), (0.03, 0.14), (0, 0.14)], (0, 0.80, 0.88), 16), PRETO_)]
        ct2 = [(-0.25, 0.44, 0.95), (-0.10, 0.36, 0.78), (0.10, 0.30, 0.60), (0.24, 0.34, 0.50)] if nome == "9" else [(-0.25, 0.44, 0.92), (-0.26, 0.40, 0.70), (-0.27, 0.30, 0.52), (-0.22, 0.10, 0.50)]
        ps += [(tubo(ct2, 0.026, 8, 5, False, 0.22), "liso|1a1a1e|0.7|0|0"), (alm(ct2[-1], (0.07, 0.05, 0.05), 0.01, 0.01), CROMO_)]; grava("f02_batebate_" + nome, lotes(ps))


# ------------------------------------------------------------------ moldura dos paineis do carrossel (vao 0,92 x 1,50 m; origem no centro, costas em y = 0)
def moldura():
    novo(); W, H = 0.46, 0.75; pf = [(0.0, 0.0), (0.0, -0.045), (0.018, -0.050), (0.030, -0.075), (0.060, -0.080), (0.078, -0.052), (0.098, -0.060), (0.112, -0.040), (0.112, 0.0)]; cs = [(-1, -1), (1, -1), (1, 1), (-1, 1)]; ps = [(loft([[(sx * (W + o), y, sz * (H + o)) for o, y in pf] for sx, sz in cs + cs[:1]], True, (False, False)), OURO)]
    esp = lambda c, r, s, g0, voltas=1.35: [(c[0] + s * r * (1 - 0.80 * t) * math.cos(g0 + voltas * TAU * t), -0.070, c[1] + r * (1 - 0.80 * t) * math.sin(g0 + voltas * TAU * t)) for t in np.linspace(0, 1, 22)]
    for sx, sz in cs: ps += [(tubo(esp((sx * (W + 0.07), sz * (H + 0.07)), 0.105, sx, sz * 0.8), [0.020 - 0.012 * t for t in np.linspace(0, 1, 22)], 8, 1), OURO), (tubo([(sx * (W + 0.02), -0.07, sz * (H + 0.10)), (sx * (W - 0.16), -0.085, sz * (H + 0.135)), (sx * (W - 0.30), -0.07, sz * (H + 0.085))], [0.020, 0.024, 0.006], 8, 5), OURO), (tubo([(sx * (W + 0.10), -0.07, sz * (H + 0.02)), (sx * (W + 0.135), -0.085, sz * (H - 0.18)), (sx * (W + 0.085), -0.07, sz * (H - 0.36))], [0.020, 0.024, 0.006], 8, 5), OURO)]
    for i in range(9): a = PI * (0.10 + 0.80 * i / 8); L = 0.20 + 0.06 * math.sin(PI * i / 8); ps.append((tubo([(0, -0.055, H + 0.07), (L * 0.55 * math.cos(a), -0.095, H + 0.07 + L * 0.55 * math.sin(a)), (L * math.cos(a), -0.065, H + 0.07 + L * math.sin(a))], [0.012, 0.026, 0.020], 8, 4), OURO))
    ps += [(esfera((0, -0.10, H + 0.09), (0.055, 0.035, 0.05), 16, 10), "liso|a82a3c|0.15|0|0.2"), (tubo([(-0.16, -0.07, -H - 0.09), (0, -0.095, -H - 0.14), (0.16, -0.07, -H - 0.09)], [0.008, 0.026, 0.008], 8, 6), OURO)]
    for k in range(9): ps += [(esfera((sx * (W + 0.069), -0.088, -H + 0.17 + k * (2 * H - 0.34) / 8), 0.019, 10, 7), LUZ_("2.6")) for sx in (-1, 1)]
    grava("f02_moldura_carr", lotes(ps))


FLI = dict(boca=boca, simulador=simulador, leitora=leitora, bate=bate, moldura=moldura)
if __name__ == "__main__":
    import traceback
    for n in ([x for x in sys.argv[sys.argv.index("--") + 1:]] if "--" in sys.argv else []) or list(FLI):
        try: FLI[n]()
        except Exception: traceback.print_exc(); print("[cri4] FALHOU", n, flush=True)
