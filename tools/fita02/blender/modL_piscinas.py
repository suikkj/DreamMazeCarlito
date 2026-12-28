# -*- coding: utf-8 -*-
"""Piscinas (andar 4): vestiário, cadeira do salva-vidas, raias, torre de salto, casa da bomba, toboáguas, piscina infantil.
Saída: assets/fita02/mod/f02_*.glb      blender -b --factory-startup --python tools/fita02/blender/modL_piscinas.py -- [nomes]
Frente das peças = -Y (vira +Z no Godot)."""
import os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from modK_praia import *

CROMO = "liso|c4cace|0.16|0.92|0"; BRANCA = "uvn|painted_plaster_wall|0.9|f0ede2|0.7|0"; FIBRA_ = lambda h: "liso|%s|0.22|0|0" % h; BORR = "liso|1d1f22|0.8|0|0"; PEDRAC = "uvn|concrete_wall_006|1.4|d4d2c6|1|0"
def disco(c, r, e, m, eixo=Y, n=24): v, f = torno([(0, -e / 2), (r, -e / 2), (r, e / 2), (0, e / 2)], n=n); return ((lambda w: (w[0] + np.array(c, float), w[1]))(girar((v, f), X if eixo is Y else Y, 90) if eixo is not Z else (v, f)), m)
def volante(c, R, m, eixo=Y, n=30): a = np.arange(n) * TAU / n; p = lambda q, r: np.array(c, float) + (np.array([r * math.cos(q), 0, r * math.sin(q)]) if eixo is Y else np.array([r * math.cos(q), r * math.sin(q), 0]) if eixo is Z else np.array([0, r * math.cos(q), r * math.sin(q)])); return [(tubo([p(q, R) for q in a], R * 0.09, 8, 0, True), m)] + [(tubo([p(q, 0), p(q, R)], R * 0.055, 6, 0), m) for q in np.arange(5) * TAU / 5] + [(esfera(c, R * 0.17, 12, 8), m)]


# ------------------------------------------------------------------ vestiário
def vestiario():
    novo(); ps = [(tubo([(0, -0.05, 1.10), (0, -0.05, 2.20), (0, -0.10, 2.32), (0, -0.34, 2.34), (0, -0.40, 2.26)], 0.013, 10, 5), CROMO), (torno([(0.016, 0.10), (0.03, 0.03), (0.115, 0.0), (0.118, -0.018), (0, -0.018)], (0, -0.405, 2.17), 28), CROMO), (tubo([(-0.13, -0.05, 1.10), (0.13, -0.05, 1.10)], 0.018, 10, 0), CROMO)]
    ps += [(disco((0, -0.405, 2.150), 0.10, 0.004, "liso|3a4044|0.6|0.2|0", Z, 24)[0], "liso|3a4044|0.6|0.2|0")] + [(torno([(0.034, 0), (0.034, 0.012), (0, 0.012)], (0, 0, 0), 18), CROMO)][:0]
    for s, c in ((-1, "c03a30"), (1, "2f6fb0")): x = s * 0.13; ps += [(tubo([(x, -0.01, 1.10), (x, -0.10, 1.10)], 0.020, 10, 0), CROMO)] + [(tubo([(x - 0.036 * math.cos(a), -0.105, 1.10 - 0.036 * math.sin(a)), (x + 0.036 * math.cos(a), -0.105, 1.10 + 0.036 * math.sin(a))], 0.009, 7, 0), CROMO) for a in (0.5, 0.5 + PI / 2)] + [(esfera((x, -0.118, 1.10), 0.012, 10, 7), "liso|%s|0.4|0|0" % c)]
    ps += [(disco((0, -0.006, z), 0.036, 0.012, CROMO)[0], CROMO) for z in (2.06, 1.42)] + [(tubo([(0, -0.05, z), (0, 0, z)], 0.010, 7, 0), CROMO) for z in (2.06, 1.42)]
    ps += [(alm((0.34, -0.055, 1.18), (0.16, 0.11, 0.02), 0.03, 0.008), "liso|f2f0e8|0.18|0|0"), (alm((0.34, -0.060, 1.205), (0.075, 0.048, 0.026), 0.018, 0.01), "liso|d8a8b0|0.5|0|0")]; grava("f02_ducha", lotes(ps))
    novo(); L = 1.8; ps = [(alm((0, -0.165 + 0.083 * i, 0.455), (L, 0.066, 0.030), 0.010, 0.008), "uv|wood_planks_grey|1.1|e8c89a|0.8|0") for i in range(5)] + [(tubo([(x, -0.17, 0.0), (x, -0.17, 0.41), (x, -0.14, 0.436), (x, 0.14, 0.436), (x, 0.17, 0.41), (x, 0.17, 0.0)], 0.016, 9, 4), CROMO) for x in (-0.66, 0.66)] + [(tubo([(-0.66, 0, 0.16), (0.66, 0, 0.16)], 0.011, 8, 0), CROMO)] + [(torno([(0.026, 0), (0.026, 0.02), (0, 0.02)], (x, y, 0), 14), BORR) for x in (-0.66, 0.66) for y in (-0.17, 0.17)]; grava("f02_banco_ripa", lotes(ps))
    novo(); ps = [(alm((0, -0.012, 1.72), (1.5, 0.024, 0.11), 0.02, 0.008), "uv|dark_wood|1.0|caa57a|0.8|0")]                                                                             # cabideiro de parede
    for i in range(5): x = -0.6 + 0.3 * i; ps += [(tubo([(x, -0.02, 1.73), (x, -0.09, 1.72), (x, -0.105, 1.765)], 0.008, 8, 4), CROMO), (tubo([(x, -0.02, 1.69), (x, -0.055, 1.675), (x, -0.06, 1.70)], 0.007, 8, 4), CROMO)]
    grava("f02_cabide_pis", lotes(ps))
    novo(); W, H = 2.2, 1.05; ps = [(bx((0, -0.012, 1.55), (W, 0.018, H)), "liso|c8d8d8|0.10|0.95|0"), (bx((0, -0.004, 1.55), (W + 0.05, 0.016, H + 0.05)), CROMO)] + [(esfera((s * (W / 2 - 0.05), -0.024, 1.55 + t * (H / 2 - 0.05)), 0.012, 10, 7), CROMO) for s in (-1, 1) for t in (-1, 1)]; grava("f02_espelho_pis", lotes(ps))
    # escada retrátil de sótão: moldura no forro (4,0 m), tampa pendurada e três lances de madeira
    novo(); H = 4.0; md, al = "uv|plywood|1.1|d9b98c|1|0", "uv|dark_wood|1.1|c8a070|0.9|0"; ps = [(bx((s * 0.46, 0, H - 0.05), (0.09, 1.70, 0.16)), al) for s in (-1, 1)] + [(bx((0, s * 0.83, H - 0.05), (1.01, 0.09, 0.16)), al) for s in (-1, 1)] + [(bx((0, 0, H + 0.10), (0.84, 1.6, 0.02)), "liso|0a0b0c|0.95|0|0")]
    ps += [(girar(bx((0, -0.78, H - 0.03), (0.80, 1.50, 0.022)), X, 74, (0, 0.72, H - 0.03)), md)]; p0, p1 = np.array([0, -1.05, 0.0]), np.array([0, 0.42, H - 0.02]); d = (p1 - p0) / np.linalg.norm(p1 - p0)
    for s in (-1, 1):
        for a, b, o in ((0.0, 0.345, 0.0), (0.335, 0.68, 0.035), (0.67, 1.0, 0.0)): q0, q1 = p0 + (p1 - p0) * a, p0 + (p1 - p0) * b; x = s * (0.24 + o); ps.append((loft([[c + [x + u * 0.016, 0, 0] + np.array([0, v * 0.042 * d[2], -v * 0.042 * d[1]]) for u, v in ((-1, -1), (1, -1), (1, 1), (-1, 1))] for c in (q0, q1)], True, (True, True)), md))
        for t in (0.34, 0.675): c = p0 + (p1 - p0) * t; ps += [(bx(c + [s * 0.275, 0, 0], (0.012, 0.05, 0.16)), ACO), (esfera(c + [s * 0.285, -0.01, 0.04], 0.010, 8, 6), ACO), (esfera(c + [s * 0.285, -0.01, -0.04], 0.010, 8, 6), ACO)]
        ps.append((tubo([(s * 0.42, 0.66, H - 0.12), (s * 0.42, -0.10, H - 0.75)], 0.012, 7, 0), ACO))
    for k in range(13): c = p0 + (p1 - p0) * ((k + 0.6) / 13.2); ps.append((bx(c, (0.47, 0.088, 0.022)), md))
    grava("f02_escada_sotao", lotes(ps))


# ------------------------------------------------------------------ salva-vidas e borda
def cadeira():
    """assento a 2,62 m; escada na frente (-Y), apoio de pés, encosto e guarda-sol"""
    novo(); t = BRANCA; pe = {}; ps = []; S = 2.55
    for sx in (-1, 1):
        for sy in (-1, 1): a = np.array([sx * 0.62, sy * 0.60 - 0.02, 0.0]); b = np.array([sx * 0.36, sy * 0.30, S if sy < 0 else S + 1.0]); pe[(sx, sy)] = (a, b); ps.append((loft([[c + [u * 0.045, v * 0.045, 0] for u, v in ((-1, -1), (1, -1), (1, 1), (-1, 1))] for c in (a, b)], True, (True, True)), t))
    em_ = lambda k, z: k[0] + (k[1] - k[0]) * (z / k[1][2])
    for i in range(6): z = 0.34 + 0.34 * i; a, b = em_(pe[(-1, -1)], z), em_(pe[(1, -1)], z); ps.append((bx(((a + b) / 2) + [0, -0.055, 0], (b[0] - a[0] + 0.10, 0.030, 0.085)), t))
    for z in (0.55, 1.45):
        for sx in (-1, 1): a, b = em_(pe[(sx, -1)], z), em_(pe[(sx, 1)], z + 0.7); ps.append((tubo([a, b], 0.026, 4, 0), t)); a, b = em_(pe[(sx, -1)], z + 0.7), em_(pe[(sx, 1)], z); ps.append((tubo([a, b], 0.024, 4, 0), t))
    a, b = em_(pe[(-1, 1)], 1.2), em_(pe[(1, 1)], 1.2); ps.append((bx((a + b) / 2, (b[0] - a[0], 0.03, 0.09)), t))
    ps += [(bx((0, -0.44 - 0.09 * i, 2.08), (0.86, 0.078, 0.026)), t) for i in range(4)] + [(bx((sx * 0.38, -0.40, 2.05), (0.05, 0.62, 0.05)), t) for sx in (-1, 1)]                          # apoio dos pés
    ps += [(alm((0, -0.30 + 0.10 * i, S + 0.05), (0.80, 0.088, 0.028), 0.01, 0.008), t) for i in range(7)] + [(alm((0, 0.335, S + 0.24 + 0.145 * i), (0.78, 0.026, 0.105), 0.01, 0.008), t) for i in range(5)]
    for sx in (-1, 1): ps += [(alm((sx * 0.41, -0.02, S + 0.31), (0.085, 0.72, 0.028), 0.02, 0.01), t), (bx((sx * 0.40, -0.31, S + 0.17), (0.05, 0.05, 0.27)), t)]
    ps += [(bx((sx * 0.62, sy * 0.60 - 0.02, 0.02), (0.16, 0.16, 0.04)), BORR) for sx in (-1, 1) for sy in (-1, 1)]
    ps += [(alm((0, -0.335, S - 0.10), (0.70, 0.020, 0.17), 0.02, 0.008), "liso|b8302a|0.4|0|0")]
    # guarda-sol: haste no canto de trás, oito gomos, saia recortada
    hx, hy, H, R_ = 0.40, 0.40, S + 2.35, 1.35; ps.append((tubo([(hx, hy, 1.7), (hx, hy, H + 0.12)], 0.022, 10, 0), "liso|d8d4c8|0.35|0.4|0")); pz = lambda r, a: H - 0.42 * (r / R_) ** 1.7 - 0.028 * (r / R_) * abs(math.sin(a * 4))
    for k in range(8):
        a0, a1 = k * TAU / 8, (k + 1) * TAU / 8; A = [[(hx + r * math.cos(a), hy + r * math.sin(a), pz(r, a)) for a in np.linspace(a0, a1, 7)] for r in np.linspace(0.02, R_, 8)]; A.append([(hx + R_ * 1.005 * math.cos(a), hy + R_ * 1.005 * math.sin(a), pz(R_, a) - 0.14 - 0.03 * abs(math.sin((a - a0) * 12))) for a in np.linspace(a0, a1, 7)])
        ps += [(par(loft(A, False)), "uvn|rough_linen|0.5|%s|1|0" % ("c23a30" if k % 2 else "f0ead8")), (tubo([(hx, hy, H - 0.02), (hx + R_ * 0.98 * math.cos(a0), hy + R_ * 0.98 * math.sin(a0), H - 0.44)], 0.006, 5, 0), ACO)]
    ps.append((esfera((hx, hy, H + 0.14), 0.036, 12, 8), "liso|c23a30|0.35|0|0")); grava("f02_cadeira_salva", lotes(ps))


def borda():
    novo(); ps = [(alm((0, 0, 0.19), (0.62, 0.62, 0.38), 0.03, 0.014), PEDRAC), (girar(alm((0, -0.02, 0.43), (0.60, 0.66, 0.05), 0.02, 0.012), X, 9), "uvn|rubber_tiles|0.5|2a5a72|1|0"), (tubo([(-0.24, -0.33, 0.36), (-0.24, -0.45, 0.30), (0.24, -0.45, 0.30), (0.24, -0.33, 0.36)], 0.014, 9, 4), CROMO), (alm((0, -0.314, 0.20), (0.30, 0.012, 0.24), 0.015, 0.006), "liso|f2efe4|0.3|0|0")]; grava("f02_bloco_partida", lotes(ps))
    novo(); ps = [(tubo([(s * 0.25, 0.42, 0.0), (s * 0.25, 0.42, 0.52), (s * 0.25, 0.34, 0.74), (s * 0.25, 0.14, 0.82), (s * 0.25, -0.06, 0.70), (s * 0.25, -0.12, 0.42), (s * 0.25, -0.12, -1.25), (s * 0.25, -0.03, -1.32)], 0.021, 11, 5), CROMO) for s in (-1, 1)] + [(alm((0, -0.12, z), (0.48, 0.085, 0.024), 0.01, 0.008), "liso|dfe3e2|0.35|0.3|0") for z in (-0.28, -0.58, -0.88, -1.16)] + [(torno([(0.05, 0), (0.045, 0.018), (0, 0.02)], (s * 0.25, 0.42, 0.05), 18), CROMO) for s in (-1, 1)]; grava("f02_escada_pisc", lotes(ps))
    for nome, c1, c2 in (("1", "d23c32", "f2eee2"), ("2", "2a6fb4", "f2eee2"), ("3", "e8b62e", "f2eee2")):                                                                                      # 2,5 m de raia
        novo(); ps = [(tubo([(-1.25, 0, 0), (1.25, 0, 0)], 0.004, 5, 0), ACO)]
        for i in range(24): v, f = torno([(0.006, -0.036), (0.040, -0.036), (0.056, -0.016), (0.056, 0.016), (0.040, 0.036), (0.006, 0.036)], n=11); v, f = girar((v, f), Y, 90); ps.append(((v + [-1.25 + 0.052 + i * 0.1042, 0, 0], f), "liso|%s|0.32|0|0" % (c1 if (i // 4) % 2 else c2)))
        grava("f02_raia_" + nome, lotes(ps))
    novo(); ps = [(alm((0, -0.115 + 0.23 * 0, 0.0), (1.0, 0.012, 0.03), 0.004, 0.003), "liso|e8e8e0|0.5|0|0"), (bx((0, 0.115, 0.0), (1.0, 0.012, 0.03)), "liso|e8e8e0|0.5|0|0")] + [(bx((-0.475 + 0.05 * i, 0, 0.004), (0.030, 0.23, 0.020)), "liso|eceae2|0.45|0|0") for i in range(20)]; grava("f02_grelha_pis", lotes(ps))
    novo(); R_ = 0.55; ps = [(anel([(R_, 0), (R_ + 0.09, 0), (R_ + 0.09, 0.02), (R_, 0.028)], n=44), "liso|8a9296|0.35|0.8|0"), (par(torno([(R_, 0.002), (0, 0.002)], n=36)), "liso|06080a|0.9|0|0")] + [(bx((x, 0, 0.018), (0.030, 2 * math.sqrt(R_ * R_ - x * x), 0.022)), "liso|8a9296|0.35|0.8|0") for x in np.arange(-0.48, 0.49, 0.08)] + [(bx((0, y, 0.012), (2 * math.sqrt(R_ * R_ - y * y), 0.026, 0.018)), "liso|7a8286|0.4|0.8|0") for y in (-0.28, 0, 0.28)]; grava("f02_ralo_pis", lotes(ps))
    novo(); ps = [(disco((0, -0.03, 0), 0.46, 0.06, "liso|20262c|0.4|0.2|0", Y, 48)[0], "liso|20262c|0.4|0.2|0"), (disco((0, -0.063, 0), 0.43, 0.008, "liso|f4f2ea|0.35|0|0", Y, 48)[0], "liso|f4f2ea|0.35|0|0")]                      # relógio de treino
    for i in range(60): a = i * TAU / 60; L = 0.05 if i % 5 == 0 else 0.022; ps.append((girar(bx((0, -0.069, 0.395 - L / 2), (0.011 if i % 5 == 0 else 0.005, 0.004, L)), Y, i * 6), "liso|1a1e22|0.5|0|0"))
    for k, c in enumerate(("d23c32", "2a6fb4", "1a1e22", "e8b62e")): ps.append((girar(bx((0, -0.074 - 0.001 * k, 0.15), (0.018, 0.004, 0.40)), Y, 90 * k + 22), "liso|%s|0.4|0|0" % c))
    ps.append((disco((0, -0.082, 0), 0.03, 0.012, CROMO, Y, 18)[0], CROMO)); grava("f02_relogio_pis", lotes(ps))
    # pedra das frases: laje lascada, 2,3 x 0,9 m, com a face limpa para o texto (frente -Y, de pé, centro na origem)
    novo(); g = np.random.default_rng(9); W, H, E = 2.36, 0.92, 0.13; b = [(-W / 2 + W * t, -H / 2) for t in np.linspace(0, 1, 22)] + [(W / 2, -H / 2 + H * t) for t in np.linspace(0.08, 1, 10)] + [(W / 2 - W * t, H / 2) for t in np.linspace(0.04, 1, 22)] + [(-W / 2, H / 2 - H * t) for t in np.linspace(0.08, 0.92, 10)]
    an = [[(x * k + g.normal(0, j), y, z * (k if k > 0.98 else k - 0.01) + g.normal(0, j)) for x, z in b] for y, k, j in ((-E / 2, 0.972, 0.004), (-E / 2 + 0.018, 1.0, 0.008), (0.0, 1.004, 0.010), (E / 2 - 0.02, 0.995, 0.010), (E / 2, 0.96, 0.006))]; ps = [(loft(an, True, (True, True)), "uvn|concrete_wall_006|0.8|ccbea0|1|0")]; grava("f02_pedra_frase", lotes(ps))


# ------------------------------------------------------------------ torre de salto (piscina seca): plataforma de 5 m e prancha de 3 m
def trampolim():
    novo(); co = "uvn|concrete_wall_006|1.8|e2e0d4|1|0"; ps = []
    ps.append((loft([[(x, y, z) for x, y in ((-0.42, y0), (0.42, y0), (0.42, y1), (-0.42, y1))] for z, y0, y1 in ((0, 0.30, 1.30), (1.6, 0.12, 1.02), (3.4, -0.30, 0.72), (4.72, -0.95, 0.70))], True, (True, True)), co))
    ps += [(alm((0, -1.35, 4.86), (1.90, 5.0, 0.28), 0.10, 0.04), co), (alm((0, -1.35, 5.012), (1.74, 4.85, 0.02), 0.08, 0.008), "uvn|rubber_tiles|0.6|2f7a94|1|0")]
    tr_ = [(-0.88, -3.35), (-0.88, 1.05), (0.88, 1.05), (0.88, -3.35)]
    for z in (5.45, 5.98): ps += [(tubo([(x, y, z) for x, y in tr_[:2]], 0.020, 9, 0), CROMO), (tubo([(x, y, z) for x, y in tr_[2:]], 0.020, 9, 0), CROMO)]
    ps += [(tubo([(s * 0.88, y, 5.0), (s * 0.88, y, 5.98)], 0.022, 9, 0), CROMO) for s in (-1, 1) for y in np.linspace(-3.35, 1.05, 6)]
    # prancha de 3 m ao lado
    ps += [(loft([[(1.9 + x, y, z) for x, y in ((-0.30, y0), (0.30, y0), (0.30, y1), (-0.30, y1))] for z, y0, y1 in ((0, 0.4, 1.2), (2.72, 0.1, 1.0))], True, (True, True)), co), (alm((1.9, -0.1, 2.84), (0.95, 2.6, 0.18), 0.06, 0.03), co), (alm((1.9, -1.55, 3.06), (0.50, 4.7, 0.045), 0.03, 0.012), "uvn|rubber_tiles|0.5|e6e2d4|0.8|0"), (tubo([(1.62, -0.55, 3.0), (2.18, -0.55, 3.0)], 0.07, 14, 0), "liso|2a6fb4|0.35|0|0"), (bx((1.9, 0.62, 3.0), (0.56, 0.12, 0.12)), ACO)]
    for s in (-1, 1): ps += [(tubo([(1.9 + s * 0.44, 1.05, 2.9), (1.9 + s * 0.44, 1.05, 3.85), (1.9 + s * 0.44, -0.7, 3.85), (1.9 + s * 0.44, -1.0, 3.55), (1.9 + s * 0.44, -1.0, 2.95)], 0.019, 9, 4), CROMO), (tubo([(1.9 + s * 0.44, 1.05, 3.4), (1.9 + s * 0.44, -1.0, 3.4)], 0.014, 8, 0), CROMO)]
    # escadas de trás
    for x0, z1, w in ((0.0, 5.0, 0.30), (1.9, 2.93, 0.26)):
        for s in (-1, 1): ps.append((tubo([(x0 + s * w, 1.75, 0), (x0 + s * w, 1.12, z1), (x0 + s * w, 1.08, z1 + 0.95)], 0.020, 9, 0), CROMO))
        for k in range(int(z1 / 0.27)): t = (k + 0.7) * 0.27 / z1; ps.append((tubo([(x0 - w, 1.75 - 0.63 * t, z1 * t), (x0 + w, 1.75 - 0.63 * t, z1 * t)], 0.014, 7, 0), CROMO))
    for x0 in (0.0, 1.9): ps.append((tubo([(x0 - 0.30, 1.80, 1.25), (x0, 1.80, 1.02), (x0 + 0.30, 1.80, 1.25)], 0.010, 6, 6), "liso|c03a30|0.5|0.3|0"))
    grava("f02_trampolim", lotes(ps))


# ------------------------------------------------------------------ casa da bomba
def bomba():
    novo(); az, fe = CHA("4a7a8c", 0.9), "liso|2e363a|0.5|0.5|0"; ps = [(alm((0, 0, 0.09), (2.0, 0.86, 0.18), 0.03, 0.02), "uvn|concrete_wall_006|1.0|a8a89c|1|0")]
    v, f = torno([(0.0, -0.44), (0.20, -0.44), (0.235, -0.40), (0.235, 0.36), (0.21, 0.40), (0.0, 0.40)], n=30); v, f = girar((v, f), Y, 90); ps.append(((v + [0.42, 0, 0.56], f), az))
    for k in range(22): a = k * TAU / 22; ps.append((girar(bx((0.42, 0, 0.56 + 0.248), (0.68, 0.010, 0.042)), X, math.degrees(a), (0.42, 0, 0.56)), az))
    v, f = torno([(0, 0), (0.22, 0), (0.24, 0.04), (0.24, 0.17), (0.16, 0.20), (0, 0.20)], n=28); v, f = girar((v, f), Y, 90); ps += [((v + [0.80, 0, 0.56], f), "liso|c8a02c|0.45|0.2|0"), (alm((0.40, 0, 0.86), (0.26, 0.20, 0.12), 0.02, 0.012), fe), (bx((0.42, 0, 0.25), (0.60, 0.42, 0.14)), fe)]
    esp_ = [(-0.55 + (0.24 + 0.075 * t / TAU) * math.cos(t), 0, 0.56 + (0.24 + 0.075 * t / TAU) * math.sin(t)) for t in np.linspace(0, TAU * 0.98, 30)]; ps += [(tubo(esp_, [0.105, 0.15], 14, 0), az), (disco((-0.55, 0, 0.56), 0.27, 0.22, az, Y, 30)[0], az), (tubo([(-0.10, 0, 0.56), (-0.40, 0, 0.56)], 0.06, 12, 0), ACO)]
    ps += [(tubo([(-0.24, 0, 0.62), (-0.24, 0, 1.30)], 0.095, 18, 0), "liso|3f7f9a|0.4|0.2|0"), (tubo([(-0.55, -0.12, 0.56), (-0.55, -0.62, 0.56)], 0.105, 18, 0), "liso|3f7f9a|0.4|0.2|0")] + [(torno([(0.17, -0.018), (0.17, 0.018), (0, 0.018)], (-0.24, 0, z), 22), fe) for z in (0.98, 1.02, 1.30)] + [(disco((-0.55, y, 0.56), 0.18, 0.032, fe, Y, 22)[0], fe) for y in (-0.30, -0.34, -0.62)]
    ps += [(esfera((-0.24 + 0.14 * math.cos(a), 0.14 * math.sin(a), 1.0), 0.017, 7, 5), ACO) for a in np.arange(8) * TAU / 8] + [(tubo([(-0.55, 0.14, 0.72), (-0.55, 0.16, 0.95)], 0.012, 7, 0), LATAO), (disco((-0.55, 0.16, 1.03), 0.075, 0.045, LATAO, Y, 24)[0], LATAO), (disco((-0.55, 0.135, 1.03), 0.066, 0.006, "liso|f4f2ea|0.3|0|0.1", Y, 24)[0], "liso|f4f2ea|0.3|0|0.1")]; grava("f02_bomba_pis", lotes(ps))
    # filtro de areia deitado: 1,5 m de diâmetro, 3 m de comprimento
    novo(); cr = CHA("d8d2ba", 1.4); R_ = 0.76; pr = [(0.0, -1.62), (0.34, -1.58), (0.60, -1.46), (R_, -1.22), (R_, 1.22), (0.60, 1.46), (0.34, 1.58), (0.0, 1.62)]; v, f = torno(pr, n=44); v, f = girar((v, f), Y, 90); ps = [((v + [0, 0, 1.12], f), cr)]
    for x in (-1.22, 0.0, 1.22): v, f = anel([(R_ - 0.01, -0.03), (R_ + 0.018, -0.03), (R_ + 0.018, 0.03), (R_ - 0.01, 0.03)], n=44); v, f = girar((v, f), Y, 90); ps.append(((v + [x, 0, 1.12], f), cr))
    ps += [(loft([[(x + e, y, z) for y, z in ((-0.55, 0), (0.55, 0), (0.62, 0.62), (0.40, 0.50), (0.0, 0.40), (-0.40, 0.50), (-0.62, 0.62))] for e in (-0.09, 0.09)], True, (True, True)), fe) for x in (-0.95, 0.95)]
    ps += [(disco((0, -R_ - 0.02, 1.12), 0.27, 0.10, cr, Y, 30)[0], cr), (disco((0, -R_ - 0.085, 1.12), 0.24, 0.03, fe, Y, 30)[0], fe)] + [(esfera((0.21 * math.cos(a), -R_ - 0.10, 1.12 + 0.21 * math.sin(a)), 0.020, 8, 6), ACO) for a in np.arange(10) * TAU / 10] + [(tubo([(-0.16, -R_ - 0.10, 1.12), (-0.16, -R_ - 0.18, 1.12), (0.16, -R_ - 0.18, 1.12), (0.16, -R_ - 0.10, 1.12)], 0.014, 8, 4), ACO)]
    ps += [(tubo([(x, 0, 1.12 + R_ - 0.04), (x, 0, 2.30), (x, 0.28, 2.52), (x, 1.05, 2.52)], 0.085, 16, 6), "liso|%s|0.4|0.15|0" % c) for x, c in ((-0.7, "3f7f9a"), (0.7, "4c9a62"))] + [(torno([(0.15, -0.02), (0.15, 0.02), (0, 0.02)], (x, 0, z), 20), fe) for x in (-0.7, 0.7) for z in (1.96, 2.01)] + [(torno([(0.02, 0), (0.07, 0.0), (0.07, 0.03), (0, 0.03)], (0, 0, 1.12 + R_), 16), LATAO)]
    v, f = torno([(0, 0), (0.085, 0), (0.085, 0.05), (0, 0.05)], n=26); v, f = girar((v, f), X, 90); ps += [((v + [0, 0, 1.12 + R_ + 0.18], f), LATAO), (tubo([(0, 0, 1.12 + R_), (0, 0, 1.12 + R_ + 0.12)], 0.012, 7, 0), LATAO)]; grava("f02_filtro_pis", lotes(ps))
    # válvula de gaveta para cano deitado (eixo X), volante para cima
    novo(); ve = "liso|b8322a|0.38|0.15|0"; ps = [(tubo([(-0.24, 0, 0), (0.24, 0, 0)], 0.115, 18, 0), "liso|3f7f9a|0.4|0.2|0"), (esfera((0, 0, 0.02), (0.15, 0.13, 0.17), 20, 12), "liso|3f7f9a|0.4|0.2|0"), (torno([(0.10, 0.12), (0.12, 0.17), (0.07, 0.24), (0.045, 0.34), (0.045, 0.40), (0, 0.40)], n=20), "liso|3f7f9a|0.4|0.2|0"), (tubo([(0, 0, 0.38), (0, 0, 0.56)], 0.016, 8, 0), ACO)] + volante((0, 0, 0.55), 0.17, ve, Z)
    for x in (-0.24, 0.24): v, f = torno([(0, -0.02), (0.18, -0.02), (0.18, 0.02), (0, 0.02)], n=22); v, f = girar((v, f), Y, 90); ps.append(((v + [x, 0, 0], f), fe))
    grava("f02_valvula", lotes(ps))
    # quadro de comando
    novo(); ps = [(alm((0, -0.11, 1.35), (0.86, 0.22, 1.10), 0.02, 0.01), CHA("8a9a94", 0.8)), (bx((0, -0.226, 1.35), (0.80, 0.012, 1.04)), CHA("9aaaa2", 0.8)), (tubo([(0.34, -0.236, 1.30), (0.34, -0.27, 1.30), (0.34, -0.27, 1.42), (0.34, -0.236, 1.42)], 0.010, 7, 4), ACO), (alm((-0.18, -0.25, 1.16), (0.16, 0.05, 0.24), 0.02, 0.01), "liso|22282c|0.5|0|0"), (tubo([(-0.18, -0.27, 1.16), (-0.18, -0.36, 1.26)], 0.018, 9, 0), "liso|b8322a|0.4|0|0")]
    for k, c in enumerate(("4c9a62|0.4|0|2.4", "d8a030|0.4|0|0.0", "c03a30|0.4|0|0.0")): ps += [(disco((-0.26 + 0.17 * k, -0.24, 1.68), 0.034, 0.03, CROMO, Y, 18)[0], CROMO), (esfera((-0.26 + 0.17 * k, -0.257, 1.68), (0.026, 0.014, 0.026), 14, 8), "liso|" + c)]
    for k in range(2): ps += [(disco((-0.16 + 0.34 * k, -0.24, 1.48), 0.080, 0.024, "liso|22282c|0.5|0|0", Y, 26)[0], "liso|22282c|0.5|0|0"), (disco((-0.16 + 0.34 * k, -0.254, 1.48), 0.070, 0.006, "liso|f4f2ea|0.3|0|0.2", Y, 26)[0], "liso|f4f2ea|0.3|0|0.2"), (girar(bx((-0.16 + 0.34 * k, -0.260, 1.505), (0.006, 0.004, 0.055)), Y, 38 - 60 * k, (-0.16 + 0.34 * k, 0, 1.48)), "liso|c03a30|0.4|0|0")]
    ps += [(tubo([(x, -0.10, 1.90), (x, -0.10, 3.2)], 0.022, 9, 0), ACO) for x in (-0.25, 0.0, 0.25)]; grava("f02_quadro_pis", lotes(ps))


# ------------------------------------------------------------------ toboáguas.  origem = (0, 0, 40) do jogo: x igual, y = -(z - 40), z = altura
def _c(p): return np.array([p[0], -(p[2] - 40.0), p[1]], float)
CAM = {
    1: [(-3.3, 15.95, 36.6), (-3.3, 15.9, 38.4), (-6.0, 15.3, 39.6), (-11.5, 14.3, 37.4), (-17.5, 13.1, 38.6), (-20.8, 11.9, 43.2), (-19.2, 10.8, 48.0), (-15.2, 9.9, 47.2), (-14.2, 9.0, 42.2), (-12.0, 8.2, 37.2), (-8.8, 7.3, 35.0), (-6.6, 5.4, 35.2), (-6.3, 3.1, 36.6), (-6.3, 1.75, 39.0), (-6.3, 1.42, 40.6), (-6.3, 1.40, 41.7)],
    2: [(-1.1, 15.95, 36.6), (-1.1, 15.8, 39.0), (-1.5, 15.2, 42.6), (-3.8, 14.2, 47.8), (-8.0, 13.2, 51.4), (-12.4, 12.2, 49.6), (-11.8, 11.3, 45.2), (-7.4, 10.4, 43.6), (-3.4, 9.6, 42.8), (-2.1, 8.4, 39.6), (-2.1, 6.6, 36.8), (-2.1, 4.4, 36.0), (-2.1, 2.6, 37.2), (-2.1, 1.62, 39.2), (-2.1, 1.42, 40.6), (-2.1, 1.40, 41.7)],
    3: [(1.1, 15.95, 36.6), (1.1, 15.8, 39.0), (1.8, 15.0, 43.4), (4.6, 13.8, 48.6), (9.4, 12.7, 51.8), (13.0, 11.8, 48.8), (11.2, 10.9, 44.8), (7.0, 10.1, 44.0), (3.3, 9.2, 42.4), (2.1, 8.0, 39.4), (2.1, 6.3, 36.8), (2.1, 4.2, 36.0), (2.1, 2.5, 37.2), (2.1, 1.60, 39.2), (2.1, 1.42, 40.6), (2.1, 1.40, 41.7)],
    4: [(3.3, 15.95, 36.6), (3.3, 15.9, 38.4), (6.2, 15.4, 39.4), (12.0, 14.6, 36.6), (18.2, 13.5, 37.6), (21.0, 12.2, 42.6), (18.8, 11.0, 47.0), (16.0, 10.0, 44.6), (15.2, 8.9, 39.8), (12.4, 7.9, 36.0), (8.8, 7.0, 34.8), (6.6, 5.2, 35.2), (6.3, 3.0, 36.6), (6.3, 1.72, 39.0), (6.3, 1.42, 40.6), (6.3, 1.40, 41.7)]}
APOIO = {1: [(-17.5, 38.6), (-20.8, 43.2), (-19.2, 48.0), (-14.2, 42.2), (-12.0, 37.2)], 2: [(-3.8, 47.8), (-12.4, 49.6), (-11.8, 45.2)], 3: [(4.6, 48.6), (13.0, 48.8), (11.2, 44.8)], 4: [(18.2, 37.6), (21.0, 42.6), (18.8, 47.0), (15.2, 39.8), (12.4, 36.0)]}


def suave_(P, n=9):
    P = np.array(P, float); Q = np.vstack([2 * P[0] - P[1], P, 2 * P[-1] - P[-2]]); out = []
    for i in range(1, len(Q) - 2):
        for t in np.linspace(0, 1, n, endpoint=False): a, b, c, d = Q[i - 1:i + 3]; out.append(0.5 * ((2 * b) + (c - a) * t + (2 * a - 5 * b + 4 * c - d) * t * t + (3 * b - a - 3 * c + d) * t ** 3))
    return np.array(out + [P[-1]])


def tobo():
    for k, cor in ((1, "c8402f"), (2, "eab52c"), (3, "2f78c0"), (4, "3f9a5c")):
        novo(); C = suave_([_c(p) for p in CAM[k]]); ps = []; m = FIBRA_(cor); dn = "liso|%s|0.30|0|0" % "".join("%02x" % int(int(cor[i:i + 2], 16) * 0.62) for i in (0, 2, 4)); ps.append((tubo(C, 1.0, 22, 0), m)); ps = []
        d = np.gradient(C, axis=0); d /= np.linalg.norm(d, axis=1, keepdims=True); u = np.cross(d, [0, 0, 1.0]); L = np.linalg.norm(u, axis=1, keepdims=True); ref = None; U = []
        for i in range(len(C)): w = u[i] / L[i] if L[i] > 0.25 else None; w = w if w is not None else (ref - d[i] * np.dot(ref, d[i]) if ref is not None else np.array([1.0, 0, 0])); w = w / np.linalg.norm(w); w = -w if ref is not None and np.dot(w, ref) < 0 else w; ref = w; U.append(w)
        U = np.array(U); W = np.cross(U, d); an = lambda i, r: [C[i] + U[i] * r * math.cos(a) + W[i] * r * math.sin(a) for a in np.arange(24) * TAU / 24]
        ps.append((loft([an(i, 1.0) for i in range(len(C))], True, (False, False)), m)); v, f = loft([an(i, 0.95) for i in range(len(C))], True, (False, False)); ps.append(((v, [q[::-1] for q in f]), dn))
        v, f = loft([an(len(C) - 1, 1.0), an(len(C) - 1, 0.95)], True, (False, False)); ps.append((par((v, f)), m)); v, f = loft([an(0, 1.0), an(0, 0.95)], True, (False, False)); ps.append((par((v, f)), m))
        s = np.concatenate([[0], np.cumsum(np.linalg.norm(np.diff(C, axis=0), axis=1))])                                                                                                                  # flanges a cada 2,3 m
        for q in np.arange(2.3, s[-1] - 1.2, 2.3):
            i = int(np.searchsorted(s, q)); i = min(max(i, 1), len(C) - 2); A = [[C[i] + d[i] * z + U[i] * r * math.cos(a) + W[i] * r * math.sin(a) for a in np.arange(24) * TAU / 24] for z, r in ((-0.05, 1.0), (-0.05, 1.085), (0.05, 1.085), (0.05, 1.0))]; ps.append((loft(A, True, (False, False)), m))
            ps += [(esfera(C[i] + d[i] * 0.055 + U[i] * 1.045 * math.cos(a) + W[i] * 1.045 * math.sin(a), 0.020, 6, 4), ACO) for a in np.arange(12) * TAU / 12]
        for x, z in APOIO[k]:                                                                                                                                                                                   # coluna, berço e chapa de base
            j = int(np.argmin((C[:, 0] - x) ** 2 + (C[:, 1] + (z - 40)) ** 2)); h = C[j][2]; b = C[j]; ps += [(tubo([(b[0], b[1], 0), (b[0], b[1], h - 1.28)], 0.12, 14, 0), CHA("dfe4de", 1.4)), (alm((b[0], b[1], 0.02), (0.46, 0.46, 0.04), 0.02, 0.008), FERRO2)]; ps.append((tubo([C[j] + U[j] * 1.10 * math.cos(a) + np.array([0, 0, 1.10 * math.sin(a)]) for a in np.linspace(PI * 1.08, PI * 1.92, 13)], 0.055, 8, 0), CHA("dfe4de", 1.4)))
            ps.append((tubo([(b[0], b[1], h - 1.30), (b[0], b[1], h - 1.08)], 0.09, 10, 0), CHA("dfe4de", 1.4)))
        grava("f02_tobo_%d" % k, lotes(ps))
    novo(); ps = [(anel([(1.0, 0.0), (1.0, 0.34), (1.10, 0.44), (1.34, 0.44), (1.42, 0.36), (1.42, 0.0)], n=48), "liso|ffffff|0.24|0|0")]; v, f = ps[0][0]; v, f = girar((v, f), X, 90); ps = [((v, f), "liso|ffffff|0.24|0|0")]; ps += [(esfera((1.22 * math.cos(a), -0.445, 1.22 * math.sin(a)), (0.030, 0.014, 0.030), 9, 6), CROMO) for a in np.arange(16) * TAU / 16]; grava("f02_tobo_boca", lotes(ps))
    # torre: quatro pés, travas nos lados e atrás (a frente fica livre para os tubos), plataforma a 15 m, cobertura e escada de marinheiro
    novo(); az, cl = CHA("6d97a6", 1.3), CHA("d8dcd4", 1.3); ps = []; ys = (5.9, 2.7); H = 15.0
    ps += [(bx((sx * 4.7, y, H / 2), (0.34, 0.34, H)), az) for sx in (-1, 1) for y in ys] + [(alm((sx * 4.7, y, 0.05), (0.80, 0.80, 0.10), 0.04, 0.02), "uvn|concrete_wall_006|1.0|b8b6aa|1|0") for sx in (-1, 1) for y in ys]
    for k in range(5):
        z = 0.6 + 2.85 * k; ps += [(bx((sx * 4.7, sum(ys) / 2, z + 2.6), (0.16, ys[0] - ys[1], 0.16)), az) for sx in (-1, 1)] + [(bx((0, ys[0], z + 2.6), (9.4, 0.16, 0.16)), az), (tubo([(-4.7, ys[0], z), (4.7, ys[0], z + 2.6)], 0.055, 8, 0), az), (tubo([(4.7, ys[0], z), (-4.7, ys[0], z + 2.6)], 0.055, 8, 0), az)] + [(tubo([(sx * 4.7, ys[k % 2], z), (sx * 4.7, ys[1 - k % 2], z + 2.6)], 0.05, 8, 0), az) for sx in (-1, 1)]
    ps += [(alm((0, 4.2, H), (10.6, 4.9, 0.26), 0.06, 0.03), cl), (bx((0, 4.2, H + 0.14), (10.4, 4.7, 0.02)), "uvn|rubber_tiles|0.8|3f8aa0|1|0")]
    for z in (0.55, 1.05): ps += [(tubo([(-5.2, 1.9, H + z), (-5.2, 6.5, H + z), (5.2, 6.5, H + z), (5.2, 1.9, H + z)], 0.026, 9, 0), CROMO)]
    ps += [(tubo([(x, 6.5, H + 0.1), (x, 6.5, H + 1.05)], 0.026, 9, 0), CROMO) for x in np.linspace(-5.2, 5.2, 9)] + [(tubo([(s * 5.2, y, H + 0.1), (s * 5.2, y, H + 1.05)], 0.026, 9, 0), CROMO) for s in (-1, 1) for y in (1.9, 3.4, 5.0)]
    ps += [(tubo([(sx * 4.8, y, H), (sx * 4.8, y, H + 3.7)], 0.06, 10, 0), az) for sx in (-1, 1) for y in (2.2, 6.2)]
    for k in range(12): x0, x1 = -5.7 + 11.4 * k / 12, -5.7 + 11.4 * (k + 1) / 12; zf = lambda x: H + 3.75 + 1.25 * (1 - (x / 5.7) ** 2); ps.append((par(loft([[(x0, 1.4, zf(x0)), (x1, 1.4, zf(x1))], [(x0, 7.0, zf(x0)), (x1, 7.0, zf(x1))]], False)), "uvn|rough_linen|0.7|%s|1|0" % ("c8402f" if k % 2 else "f0ead8")))
    grava("f02_tobo_torre", lotes(ps))


# ------------------------------------------------------------------ piscina infantil e tralha
def infantil():
    novo(); vm = FIBRA_("d8382e"); ps = [(torno([(0.34, 0), (0.30, 0.10), (0.20, 0.5), (0.17, 1.2), (0.21, 1.62), (0.40, 1.74)], n=26), FIBRA_("f2ecd8")), (torno([(0.0, 1.68), (0.60, 1.66), (1.10, 1.58), (1.30, 1.56), (1.34, 1.62), (1.26, 1.84), (1.0, 2.12), (0.62, 2.32), (0.25, 2.41), (0, 2.42)], n=44), vm)]; ga = np.random.default_rng(3)                      # cogumelo que chove
    for r0, z0, n_, rr in ((0.42, 2.345, 4, 0.15), (0.88, 2.16, 7, 0.13), (1.19, 1.90, 10, 0.095)):
        for k in range(n_): a = k * TAU / n_ + r0 * 3; t = math.atan2(r0, 1.25); v, f = esfera((0, 0, 0), (rr, rr, 0.028), 16, 8); v, f = girar((v, f), Y, math.degrees(t) * 1.12); v, f = girar((v, f), Z, math.degrees(a)); ps.append(((v + [r0 * math.cos(a), r0 * math.sin(a), z0], f), FIBRA_("f6f2e6")))
    grava("f02_cogumelo", lotes(ps))
    # elefante escorregador: sobe-se por trás (+Y), desce-se pela tromba (-Y)
    novo(); c = FIBRA_("7fb6cc"); ps = [(esfera((0, 0.35, 1.18), (0.78, 1.05, 0.72), 36, 24), c), (esfera((0, -0.72, 1.62), (0.58, 0.56, 0.56), 32, 22), c)] + [(torno([(0.27, 0), (0.25, 0.05), (0.22, 0.5), (0.27, 1.0), (0, 1.1)], (sx * 0.46, y, 0), 22), c) for sx in (-1, 1) for y in (-0.28, 0.98)] + [(torno([(0.275, 0.0), (0.285, 0.05), (0.255, 0.10), (0, 0.10)], (sx * 0.46, y, 0), 22), FIBRA_("f2ecd8")) for sx in (-1, 1) for y in (-0.28, 0.98)]
    for s in (-1, 1): v, f = esfera((0, 0, 0), (0.52, 0.075, 0.60), 26, 16); v, f = girar((v, f), Z, s * 24); ps.append(((v + [s * 0.86, -0.52, 1.66], f), c)); v, f = esfera((0, 0, 0), (0.38, 0.05, 0.45), 22, 14); v, f = girar((v, f), Z, s * 24); ps.append(((v + [s * 0.85, -0.575, 1.65], f), FIBRA_("f0a8b0"))); ps += [(esfera((s * 0.24, -1.20, 1.78), (0.085, 0.05, 0.10), 16, 10), FIBRA_("f8f6ee")), (esfera((s * 0.235, -1.245, 1.77), (0.045, 0.022, 0.055), 14, 8), "liso|14161a|0.15|0|0"), (tubo([(s * 0.30, -1.10, 1.36), (s * 0.36, -1.36, 1.22), (s * 0.34, -1.52, 1.32)], [0.060, 0.012], 10, 6), FIBRA_("f6f2e6"))]
    pt = suave_([(0, -0.95, 1.86), (0, -1.45, 1.62), (0, -2.05, 1.02), (0, -2.65, 0.48), (0, -3.25, 0.22), (0, -3.65, 0.20)], 7); per = [(-0.40, 0.26), (-0.36, 0.28), (-0.31, 0.08), (-0.20, -0.02), (0, -0.05), (0.20, -0.02), (0.31, 0.08), (0.36, 0.28), (0.40, 0.26), (0.36, 0.0), (0.22, -0.14), (0, -0.17), (-0.22, -0.14), (-0.36, 0.0)]; dd = np.gradient(pt, axis=0); dd /= np.linalg.norm(dd, axis=1, keepdims=True); nn = np.cross([1.0, 0, 0], dd); nn = np.where(nn[:, 2:3] < 0, -nn, nn); ps.append((loft([[p + np.array([a, 0, 0]) + q * b for a, b in per] for p, q in zip(pt, nn)], True, (True, True)), c))
    ps += [(tubo([(s * 0.30, 1.95, 0), (s * 0.30, 1.52, 1.10), (s * 0.30, 1.22, 1.85), (s * 0.30, 0.6, 2.35), (s * 0.30, 0.1, 2.28), (s * 0.30, -0.35, 2.06)], 0.022, 9, 5), CROMO) for s in (-1, 1)] + [(alm((0, 1.90 - 0.115 * k, 0.24 + 0.27 * k), (0.58, 0.16, 0.035), 0.02, 0.01), FIBRA_("eab52c")) for k in range(6)] + [(alm((0, 0.25, 1.89), (0.66, 1.9, 0.05), 0.08, 0.02), FIBRA_("eab52c"))]; grava("f02_elefante", lotes(ps))
    # boia de braço dado: anel de gomos vermelhos e brancos
    novo(); ps = [(tubo([(0.34 * math.cos(a), 0.34 * math.sin(a), 0.11) for a in np.linspace(k * TAU / 8, (k + 1) * TAU / 8, 6)], 0.115, 16, 0), "liso|%s|0.28|0|0" % ("d8382e" if k % 2 else "f4f0e4")) for k in range(8)]; grava("f02_boia_anel", lotes(ps))
    for q, (c1, c2) in enumerate((("e8b62e", "d8382e"), ("4fa8c4", "f4f0e4"), ("f0ead8", "2a6fb4"))):                                                                                              # pranchas
        novo(); L, W = 2.15, 0.29; ts = np.linspace(-1, 1, 25); la = lambda t: W * max(0.02, (1 - abs(t) ** 2.6)) ** 0.62 * (1 - 0.10 * t); an = [[(la(t) * math.cos(a), t * L / 2, 0.034 * max(0.12, 1 - abs(t) ** 6) * math.sin(a) + 0.09 * max(0, -t - 0.35) ** 2 * 1.6) for a in np.arange(18) * TAU / 18] for t in ts]; ps = [(loft(an, True, (True, True)), FIBRA_(c1))]
        ps += [(loft([[(la(t) * k * s_, t * L / 2, 0.0345 * max(0.12, 1 - abs(t) ** 6) + 0.09 * max(0, -t - 0.35) ** 2 * 1.6 + 0.002) for t in ts[2:-2]] for s_ in ((-1, 1) if k < 0.4 else (0.99, 1.0))], False), FIBRA_(c2)) for k in (0.16,)]; ps = [ps[0], (par(ps[1][0]), ps[1][1]), (par(loft([[(0, 0.70, -0.03), (0, 0.98, -0.03)], [(0, 0.86, -0.20), (0, 1.02, -0.20)]], False)), "liso|22262a|0.4|0|0")]; grava("f02_prancha_%d" % (q + 1), lotes(ps))
    for q, cc in enumerate(("e8743a", "3f9a5c", "eab52c", "2f78c0")): novo(); b = [(x * 0.145, y) for x, y in ((-1, 0.20), (1, 0.20), (1, -0.05), (0.86, -0.15), (0.5, -0.21), (0, -0.23), (-0.5, -0.21), (-0.86, -0.15), (-1, -0.05))]; ps = [(loft([[(x * k, y * k, z) for x, y in b] for z, k in ((0, 0.95), (0.008, 1.0), (0.030, 1.0), (0.038, 0.95))], True, (True, True)), "uvn|rough_linen|0.3|%s|0.9|0" % cc)]; grava("f02_pranchinha_%d" % (q + 1), lotes(ps))
    novo(); am = "liso|8a9aa0|0.4|0.5|0"; ps = [(tubo([(s * 0.75, -0.45, 0.05), (s * 0.75, 0, 0.95), (s * 0.75, 0.45, 0.05)], 0.026, 9, 0), am) for s in (-1, 1)] + [(tubo([(-0.75, y, 0.12), (0.75, y, 0.12)], 0.02, 8, 0), am) for y in (-0.42, 0.42)] + [(tubo([(-0.85, 0, 0.95), (0.85, 0, 0.95)], 0.022, 9, 0), am)] + [(disco((s * 0.62, 0, 0.95), 0.52, 0.02, am, X, 34)[0], am) for s in (-1, 1)] + [(torno([(0.06, 0), (0.06, 0.05), (0, 0.05)], (s * 0.75, y, 0), 14), BORR) for s in (-1, 1) for y in (-0.45, 0.45)]
    n_ = 430                                                                                                                                                                                                 # raia enrolada no carretel
    for i in range(n_): a = i * 0.262; r = 0.22 + 0.10 * (i // 160); x = -0.52 + 1.04 * abs(((i / 80.0) % 2) - 1); v, f = torno([(0.0, -0.034), (0.042, -0.030), (0.052, 0.0), (0.042, 0.030), (0, 0.034)], n=8); v, f = girar((v, f), X, math.degrees(a)); ps.append(((v + [x, r * math.cos(a) * 1.0, 0.95 + r * math.sin(a)], f), "liso|%s|0.35|0|0" % ("d23c32" if (i // 5) % 2 else "f2eee2")))
    ps += [(tubo([(0.85, 0, 0.95), (0.92, 0, 0.95), (0.92, 0.22, 0.95)], 0.016, 8, 0), am), (tubo([(0.92, 0.22, 0.95), (1.04, 0.22, 0.95)], 0.022, 9, 0), BORR)]; grava("f02_carretel", lotes(ps))


PIS = dict(vestiario=vestiario, cadeira=cadeira, borda=borda, trampolim=trampolim, bomba=bomba, tobo=tobo, infantil=infantil)
if __name__ == "__main__":
    import traceback
    for n in ([x for x in sys.argv[sys.argv.index("--") + 1:]] if "--" in sys.argv else []) or list(PIS):
        try: PIS[n]()
        except Exception: traceback.print_exc(); print("[cri4] FALHOU", n, flush=True)
