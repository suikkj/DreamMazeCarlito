# -*- coding: utf-8 -*-
"""Peças dos três últimos andares: padaria e praça (Conjunto), acampamento (Ginásio), jardim.   Saída: assets/fita02/mod/f02_*.glb
  blender -b --factory-startup --python tools/fita02/blender/modD_lugares.py -- [nomes]"""
import os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from cri4_kit import *
import cri2_comum as C2
from cri4_parque import grava, malha_de

CROMO, PRETO = "liso|c4c8cc|0.25|0.75|0", "liso|17181a|0.6|0|0"
INOX = "liso|b4b8bc|0.32|0.45|0"


def anel(c, n, r, e=0.006, lados=8, seg=28, achata=1.0):
    n = norma(np.array(n, float)); u = norma(np.cross(n, [0, 0, 1] if abs(n[2]) < 0.9 else [1, 0, 0])); w = np.cross(n, u); c = np.array(c, float)
    return tubo([c + r * (math.cos(a) * u + math.sin(a) * w) for a in np.arange(seg) * TAU / seg], e, lados, 0, True, achata)


def bicicleta():
    """aro 20, azul, de menina: comprimento em Y, frente em -Y"""
    C1.cena_nova(); ps = []; R = 0.25; r0, r1 = np.array([0, 0.46, R]), np.array([0, -0.46, R]); az = "liso|2f7fb8|0.25|0.2|0"
    for c in (r0, r1):
        ps.append((anel(c, (1, 0, 0), R - 0.018, 0.019, 9, 36), PRETO)); ps.append((anel(c, (1, 0, 0), R - 0.040, 0.007, 6, 36), CROMO)); ps.append((tubo([c - [0.045, 0, 0], c + [0.045, 0, 0]], 0.016, 8, 0), CROMO))
        for i in range(18): a = i * TAU / 18; ps.append((tubo([c + [0.018 * (-1) ** i, 0.014 * math.cos(a), 0.014 * math.sin(a)], c + [0, (R - 0.044) * math.cos(a + 0.12), (R - 0.044) * math.sin(a + 0.12)]], 0.0012, 3, 0), CROMO))
    mv, ca, se = np.array([0, 0.10, 0.27]), np.array([0, -0.30, 0.66]), np.array([0, 0.20, 0.60])
    for a, b, e in ((mv, ca - [0, -0.02, 0.06], 0.017), (mv, se, 0.016), (mv + [0, 0.02, 0.06], ca - [0, 0, 0.02], 0.014), (ca - [0, 0.01, 0.10], ca + [0, 0.012, 0.06], 0.019)): ps.append((tubo([a, b], e, 10, 0), az))
    for x in (-0.045, 0.045): ps.append((tubo([mv + [x * 0.4, 0, 0], r0 + [x, 0, 0]], 0.010, 7, 0), az)); ps.append((tubo([se + [x * 0.4, 0, -0.08], r0 + [x, 0, 0]], 0.008, 7, 0), az)); ps.append((tubo([ca + [x * 0.8, -0.01, -0.09], ca + [x, -0.06, -0.20], r1 + [x, 0, 0]], 0.010, 7, 3), az))
    ps.append((tubo([se, se + [0, 0.02, 0.10]], 0.012, 8, 0), CROMO)); s = C2.Campo((-0.14, 0.02, 0.62), (0.14, 0.42, 0.80), 0.007); s.une(C2.elip((0, 0.28, 0.715), (0.085, 0.085, 0.030))); s.une(C2.elip((0, 0.17, 0.712), (0.035, 0.12, 0.024)), 0.05); ps.append((malha_de(s, 1200), "liso|e8e0d0|0.5|0|0"))
    g = ca + [0, 0.012, 0.06]; ps.append((tubo([g, g + [0, -0.02, 0.08]], 0.011, 8, 0), CROMO)); t = g + [0, -0.02, 0.08]
    ps.append((tubo([t + [-0.27, 0.13, 0.06], t + [-0.24, 0.05, 0.075], t + [-0.12, -0.02, 0.04], t, t + [0.12, -0.02, 0.04], t + [0.24, 0.05, 0.075], t + [0.27, 0.13, 0.06]], 0.0095, 8, 6), CROMO))
    for x in (-1, 1): ps.append((tubo([t + [0.265 * x, 0.11, 0.063], t + [0.285 * x, 0.20, 0.050]], 0.015, 8, 0), "liso|d8406a|0.5|0|0")); [ps.append((tubo([t + [0.287 * x, 0.205, 0.05], t + [(0.29 + 0.01 * k) * x, 0.23 + 0.01 * k, -0.02 - 0.012 * k]], 0.0022, 3, 2), "liso|%s|0.4|0|0" % ("f0c03a", "d8406a", "e8e8e8")[k % 3])) for k in range(6)]
    ps.append((anel(mv, (1, 0, 0), 0.075, 0.006, 6, 24, 0.5), CROMO)); 
    for x, a in ((1, 0.6), (-1, 0.6 + PI)): p = mv + [0.05 * x, 0.14 * math.cos(a), 0.14 * math.sin(a)]; ps.append((tubo([mv + [0.04 * x, 0, 0], p], 0.007, 6, 0), CROMO)); ps.append((caixa(p + [0.045 * x, 0, 0], (0.075, 0.075, 0.020)), PRETO))
    for c, a0, a1 in ((r0, 0.2, 2.6), (r1, 0.55, 2.7)): b = [c + [0, (R + 0.022) * math.cos(a), (R + 0.022) * math.sin(a)] for a in np.linspace(a0, a1, 14)]; ps.append((tubo(b, 0.026, 8, 0, False, 0.35), az))
    ce = np.array([0, -0.42, 0.74]);     # cestinha de arame
    for z, k in ((0.0, 0.82), (0.06, 0.90), (0.12, 0.97), (0.18, 1.03)): q = [ce + [x * k * 0.13, y * k * 0.10, z] for x, y in ((-1, -1), (1, -1), (1, 1), (-1, 1))]; ps.append((tubo(q, 0.0032, 5, 4, True), "liso|e8e8e8|0.4|0.2|0"))
    for i in range(18): a = i * TAU / 18; k = max(abs(math.cos(a)), abs(math.sin(a))); d = np.array([math.cos(a) / k * 0.13, math.sin(a) / k * 0.10, 0]); ps.append((tubo([ce + d * 0.82, ce + d * 1.03 + [0, 0, 0.18]], 0.0022, 4, 0), "liso|e8e8e8|0.4|0.2|0"))
    ps.append((tubo([(-0.05, 0.13, 0.25), (-0.17, 0.16, 0.012)], 0.007, 6, 0), CROMO)); grava("f02_bicicleta", ps)


def forno():
    """forno de lastro de padaria: 2,1 x 1,2 x 2,2; frente em -Y"""
    C1.cena_nova(); ps = [(caixa((0, 0.05, 1.10), (2.10, 1.10, 1.96)), INOX), (caixa((0, 0.05, 2.14), (2.00, 1.00, 0.12)), "liso|8a8e92|0.4|0.4|0"), (caixa((0, 0.05, 0.06), (1.96, 0.96, 0.12)), PRETO)]
    for z in (0.62, 1.12, 1.62):
        ps.append((caixa((-0.14, -0.505, z), (1.62, 0.03, 0.36)), "liso|2a2c2e|0.35|0.2|0")); ps.append((caixa((-0.14, -0.524, z + 0.01), (1.36, 0.012, 0.20)), "liso|f09a3c|0.4|0|1.7")); ps.append((tubo([(-0.80, -0.53, z + 0.155), (-0.80, -0.575, z + 0.155), (0.52, -0.575, z + 0.155), (0.52, -0.53, z + 0.155)], 0.012, 8, 0), CROMO))
        for k in range(2): v, f = torno([(0, 0), (0.030, 0), (0.030, 0.018), (0.018, 0.030), (0, 0.030)], n=16); v = girar((v, f), X, 90)[0]; ps.append(((v + [0.86, -0.505, z + 0.07 - 0.14 * k], f), "liso|b83a2c|0.35|0|0" if k else PRETO))
        for i in range(5): x = -0.60 + i * 0.24; e = esfera((x, -0.535, z - 0.045), (0.085, 0.010, 0.045), 12, 6); ps.append((e, "liso|c8843a|0.7|0|0.5"))
    ps.append((tubo([(0.7, 0.2, 2.18), (0.7, 0.2, 3.4)], 0.12, 14, 0), "liso|9a9ea2|0.4|0.4|0")); [ps.append((caixa((x, 0.05, 0.05), (0.09, 0.9, 0.10)), PRETO)) for x in (-0.95, 0.95)]; grava("f02_forno", ps)


def masseira():
    """masseira espiral"""
    C1.cena_nova(); ps = []; b = "liso|e4e0d4|0.35|0|0"; c = C2.Campo((-0.40, -0.62, 0.0), (0.40, 0.62, 1.50), 0.013); c.une(C2.caixa((0, 0.32, 0.55), (0.26, 0.20, 0.52), None, 0.08)); c.une(C2.caixa((0, 0.05, 1.24), (0.20, 0.44, 0.13), None, 0.09), 0.10); c.une(C2.caixa((0, 0.0, 0.17), (0.30, 0.50, 0.12), None, 0.08), 0.08); ps.append((malha_de(c, 5000), b))
    ps.append((torno([(0.0, 0.34), (0.20, 0.34), (0.30, 0.40), (0.335, 0.58), (0.340, 0.80), (0.350, 0.80), (0.345, 0.57), (0.31, 0.385), (0.21, 0.325), (0.0, 0.325)], n=40), INOX)); ps[-1] = ((ps[-1][0][0] + [0, -0.16, 0], ps[-1][0][1]), INOX)
    ps.append((esfera((0, -0.16, 0.53), (0.29, 0.29, 0.13), 26, 12), "liso|efe0c0|0.75|0|0")); ps.append((tubo([[0.10 * math.cos(t * 9), -0.16 + 0.10 * math.sin(t * 9), 0.46 + 0.42 * t] for t in np.linspace(0, 1, 26)] + [[0, -0.16, 0.98], [0, -0.16, 1.14]], 0.020, 9, 2), CROMO)); ps.append((caixa((0, -0.385, 1.25), (0.22, 0.012, 0.11)), "liso|2a2c2e|0.4|0|0")); ps.append((esfera((0.06, -0.395, 1.25), 0.022, 12, 8), "liso|c0342a|0.4|0|0")); ps.append((esfera((-0.06, -0.395, 1.25), 0.022, 12, 8), "liso|3a9a4a|0.4|0|0")); grava("f02_masseira", ps)


def balanca():
    C1.cena_nova(); v = "liso|3f7a6a|0.3|0.1|0"; c = C2.Campo((-0.20, -0.16, 0), (0.20, 0.16, 0.34), 0.006); c.une(C2.caixa((0, 0.02, 0.05), (0.15, 0.12, 0.045), None, 0.03)); c.une(C2.caixa((0, 0.02, 0.15), (0.09, 0.07, 0.11), None, 0.04), 0.05); ps = [(malha_de(c, 2400), v)]
    ps.append((torno([(0, 0.262), (0.05, 0.262), (0.15, 0.285), (0.165, 0.305), (0.170, 0.305), (0.155, 0.278), (0.05, 0.254), (0, 0.254)], n=36), CROMO)); m = girar(torno([(0, 0), (0.078, 0), (0.078, 0.012), (0.070, 0.016), (0, 0.016)], n=30), X, 90); ps.append(((m[0] + [0, -0.050, 0.155], m[1]), CROMO)); m = girar(torno([(0, 0), (0.068, 0), (0, 0.001)], n=30), X, 90); ps.append(((m[0] + [0, -0.0675, 0.155], m[1]), "liso|f2ead6|0.5|0|0"))
    for i in range(20): a = i * TAU / 20; e = np.array([math.sin(a), 0, math.cos(a)]); ps.append((tubo([np.array([0, -0.0685, 0.155]) + e * (0.052 if i % 5 else 0.046), np.array([0, -0.0685, 0.155]) + e * 0.062], 0.0010, 3, 0), PRETO))
    ps.append((tubo([(0, -0.071, 0.155), (0.034, -0.071, 0.192)], 0.0022, 4, 0), "liso|b83a2c|0.4|0|0")); grava("f02_balanca", ps)


def bandeja():
    """assadeira com doze pães"""
    C1.cena_nova(); g = np.random.default_rng(3); ps = [(caixa((0, 0, 0.008), (0.60, 0.42, 0.010)), "liso|3a3c3e|0.45|0.5|0"), (tubo([(-0.30, -0.21, 0.020), (0.30, -0.21, 0.020), (0.30, 0.21, 0.020), (-0.30, 0.21, 0.020)], 0.009, 6, 0, True), "liso|3a3c3e|0.45|0.5|0")]
    for i in range(12):
        x, y = -0.225 + (i % 4) * 0.15 + g.uniform(-0.006, 0.006), -0.135 + (i // 4) * 0.135 + g.uniform(-0.006, 0.006); a = g.uniform(-0.2, 0.2); v, f = esfera((0, 0, 0), (0.058, 0.044, 0.036), 18, 10); v = v.copy(); v[:, 2] = np.maximum(v[:, 2], -0.016); c, s = math.cos(a), math.sin(a); v = np.column_stack([v[:, 0] * c - v[:, 1] * s, v[:, 0] * s + v[:, 1] * c, v[:, 2]]); ps.append(((v + [x, y, 0.030], f), "liso|%s|0.6|0|0" % ("c98a42", "bf7c36", "d29a54")[i % 3])); ps.append((tubo([(x - 0.036 * c, y - 0.036 * s, 0.060), (x, y, 0.067), (x + 0.036 * c, y + 0.036 * s, 0.060)], 0.007, 5, 4, False, 0.4), "liso|ecd0a0|0.8|0|0"))
    grava("f02_bandeja_forno", ps)


def caixa_musica():
    """caixa de música do tamanho de uma mesa: cilindro de latão com pinos, pente, corda. 1,5 x 0,95 x 1,0; frente em -Y"""
    C1.cena_nova(); g = np.random.default_rng(512); md = "uv|dark_wood|0.9|b08a6a|1|0"; ou = "liso|cfa24c|0.28|0.6|0"; ps = [(caixa((0, 0, 0.72), (1.50, 0.95, 0.06)), md), (caixa((0, -0.46, 0.86), (1.50, 0.04, 0.24)), md), (caixa((0, 0.46, 0.86), (1.50, 0.04, 0.24)), md), (caixa((-0.735, 0, 0.86), (0.04, 0.90, 0.24)), md), (caixa((0.735, 0, 0.86), (0.04, 0.90, 0.24)), md)]
    ps.append((tubo([(-0.76, -0.485, 0.985), (0.76, -0.485, 0.985), (0.76, 0.485, 0.985), (-0.76, 0.485, 0.985)], 0.014, 6, 0, True), ou)); ps.append((tubo([(-0.76, -0.485, 0.74), (0.76, -0.485, 0.74), (0.76, 0.485, 0.74), (-0.76, 0.485, 0.74)], 0.012, 6, 0, True), ou))
    for x in (-0.64, 0.64):
        for y in (-0.36, 0.36): ps.append((torno([(0, 0), (0.030, 0), (0.045, 0.03), (0.026, 0.08), (0.040, 0.30), (0.050, 0.52), (0.036, 0.60), (0.058, 0.66), (0.058, 0.70), (0, 0.70)], n=18), md)); ps[-1] = ((ps[-1][0][0] + [x, y, 0], ps[-1][0][1]), md)
    v, f = girar(torno([(0, -0.52), (0.125, -0.52), (0.130, -0.50), (0.130, 0.50), (0.125, 0.52), (0, 0.52)], n=48), Y, 90); ps.append(((v + [0, 0.08, 0.900], f), ou)); pin = []
    for i in range(420): a, x = g.uniform(0, TAU), round(g.uniform(-0.47, 0.47) / 0.0135) * 0.0135; e = np.array([0, math.cos(a), math.sin(a)]); pin.append(tubo([np.array([x, 0.08, 0.900]) + e * 0.128, np.array([x, 0.08, 0.900]) + e * 0.141], 0.0022, 4, 0))
    ps.append((une(*pin), CROMO)); [ps.append((caixa((x, -0.130, 0.905), (0.0095, 0.160 + 0.05 * (x + 0.5), 0.005)), CROMO)) for x in np.arange(-0.47, 0.48, 0.0135)]; ps.append((caixa((0, -0.235, 0.890), (1.0, 0.07, 0.03)), ou)); [ps.append((caixa((x, 0.08, 0.83), (0.03, 0.12, 0.20)), ou)) for x in (-0.56, 0.56)]
    ps.append((anel((0.62, 0.08, 0.90), (1, 0, 0), 0.115, 0.012, 6, 36), ou)); [ps.append((caixa((0.62, 0.08 + 0.128 * math.cos(a), 0.90 + 0.128 * math.sin(a)), (0.022, 0.012, 0.012), np.array(rot(X, math.degrees(a)).to_matrix())), ou)) for a in np.arange(28) * TAU / 28]
    ps.append((tubo([(0.74, 0.08, 0.90), (0.90, 0.08, 0.90), (0.90, 0.08, 0.72)], 0.014, 9, 0), ou)); ps.append((esfera((0.90, 0.08, 0.70), (0.030, 0.030, 0.045), 14, 10), "liso|7a2430|0.35|0|0")); grava("f02_caixa_musica", ps)


def enxada():
    """a estaca do Jericó amarrada num cabo de vassoura"""
    C1.cena_nova(); ps = [(tubo([(0, 0, 0.02), (0.006, 0, 0.6), (0, 0, 1.30)], 0.014, 9, 4), "uv|wood_planks_grey|0.4|c8a884|1|0"), (tubo([(0.0, 0.03, 0.03), (0.0, -0.10, 0.0), (0.0, -0.24, -0.04)], [0.013, 0.012, 0.004], 8, 3, False, 0.6), "liso|b8a03a|0.4|0.3|0")]
    for i in range(7): ps.append((anel((0, 0.0, 0.004 + i * 0.008), (0.1 * (-1) ** i, 0.15, 1), 0.020, 0.0035, 5, 14), "liso|d8c8a0|0.9|0|0"))
    grava("f02_enxada", ps)


def regador():
    C1.cena_nova(); v = "liso|4a8a72|0.35|0.2|0"; ps = [(torno([(0, 0.0), (0.095, 0.0), (0.100, 0.01), (0.090, 0.19), (0.075, 0.205), (0.072, 0.205), (0.086, 0.185), (0.092, 0.015), (0, 0.015)], n=30), v), (tubo([(0, -0.085, 0.05), (0, -0.17, 0.12), (0, -0.27, 0.235)], [0.022, 0.015, 0.012], 10, 5), v), (tubo([(0, 0.085, 0.04), (0, 0.17, 0.08), (0, 0.16, 0.18), (0, 0.08, 0.19)], 0.009, 8, 5), v), (tubo([(0, -0.06, 0.20), (0, -0.03, 0.28), (0, 0.05, 0.28), (0, 0.07, 0.20)], 0.008, 8, 5), v)]; m = girar(torno([(0, 0), (0.012, 0), (0.042, 0.035), (0.040, 0.042), (0, 0.046)], n=22), X, 48); ps.append(((m[0] + [0, -0.268, 0.232], m[1]), v)); grava("f02_regador", ps)


def ninfeia():
    C1.cena_nova(); g = np.random.default_rng(7); ps = []
    for i in range(7):
        a = i * 2.4; d = 0.10 + 0.13 * i ** 0.62; r = g.uniform(0.15, 0.24); c = np.array([d * math.cos(a), d * math.sin(a), 0.004 + 0.0015 * i]); t0 = g.uniform(0, TAU); n = 26; an = [c + r * np.array([math.cos(t0 + 0.12 + k / (n - 1) * (TAU - 0.24)), math.sin(t0 + 0.12 + k / (n - 1) * (TAU - 0.24)), 0.03]) for k in range(n)]; V = [c] + [c + (q - c) * [0.6, 0.6, 0.15] for q in an] + an; F = [[0, 1 + k, 2 + k] for k in range(n - 1)] + [[1 + k, 1 + n + k, 2 + n + k, 2 + k] for k in range(n - 1)]; ps.append(((np.array(V), F), "liso|%s|0.3|0|0" % ("4f7a3a", "3f6a34", "6a8a3e")[i % 3])); ps.append(((np.array(V) - [0, 0, 0.002], [q[::-1] for q in F]), "liso|7a4a44|0.5|0|0"))
    pt = []
    for an_, nq, L, ab in ((0, 8, 0.105, 20), (0.39, 8, 0.095, 42), (0.1, 7, 0.080, 62), (0.5, 5, 0.060, 78)):
        for k in range(nq):
            a = an_ + k * TAU / nq; o = np.array([math.cos(a), math.sin(a), 0]); el = math.radians(ab); e = o * math.cos(el) + np.array([0, 0, math.sin(el)]); s = np.array([-math.sin(a), math.cos(a), 0]); nn = np.cross(s, e); V, F = [], []
            for u in np.linspace(0, 1, 6):
                w_ = 0.024 * math.sin(PI * min(1, 0.12 + u * 0.88)) ** 0.7; m = np.array([0, 0, 0.022]) + e * L * u + nn * (-0.016 * math.sin(u * PI))
                for q in (-1, 0, 1): V.append(m + s * q * w_ + nn * (0.006 * abs(q)))
            for i in range(5):
                for q in range(2): b = i * 3 + q; F += [[b, b + 1, b + 4, b + 3], [b + 3, b + 4, b + 1, b]]
            pt.append((np.array(V), F))
    ps.append((une(*pt), "liso|f0c8dc|0.45|0|0")); ps.append((esfera((0, 0, 0.040), (0.016, 0.016, 0.020), 12, 8), "liso|f0b83a|0.6|0|0.2")); grava("f02_ninfeia", ps)


def samambaia():
    """samambaia de varanda, em vaso pendurado por corda"""
    C1.cena_nova(); g = np.random.default_rng(13); ps = [(torno([(0, 0), (0.095, 0), (0.135, 0.17), (0.142, 0.17), (0.142, 0.195), (0.128, 0.195), (0.122, 0.17), (0, 0.17)], n=26), "liso|b8643c|0.75|0|0")]; V, F = [], []
    for k in range(46):
        a = g.uniform(0, TAU); L = g.uniform(0.38, 0.72); el = g.uniform(0.35, 1.25); o = np.array([math.cos(a), math.sin(a), 0]); s = np.array([-math.sin(a), math.cos(a), 0]); p = np.array([0, 0, 0.17]) + o * 0.05; v = o * math.cos(el) + np.array([0, 0, math.sin(el)]); n = 17; an = None
        for i in range(n):
            t = i / (n - 1); w_ = 0.055 * math.sin(PI * min(1, 0.15 + t * 0.85)) ** 0.8 + 0.002; q = p.copy(); v = norma(v + np.array([0, 0, -0.17])); p = p + v * L / n
            for sg in (1, -1): b = len(V); up = np.cross(s, v); V += [q, q + v * 0.017, q + s * sg * w_ + v * 0.020 - up * 0.012, q + s * sg * w_ * 0.9 + v * 0.008 - up * 0.012]; F += [[b, b + 1, b + 2, b + 3], [b + 3, b + 2, b + 1, b]]
    ps.append(((np.array(V), F), "liso|5c8a3a|0.6|0|0"))
    for i in range(3): a = i * TAU / 3; ps.append((tubo([(0.14 * math.cos(a), 0.14 * math.sin(a), 0.18), (0.03 * math.cos(a), 0.03 * math.sin(a), 0.72), (0, 0, 0.95)], 0.0045, 5, 2), "liso|d8c8a0|0.9|0|0"))
    grava("f02_samambaia", ps)


def sapato():
    """um par, biqueira em -Y; branco para receber tinta no jogo"""
    C1.cena_nova(); ps = []
    for x, g_ in ((-0.058, 3), (0.058, -3)):
        c = C2.Campo((-0.06, -0.16, -0.01), (0.06, 0.13, 0.12), 0.0045); c.une(C2.elip((0, -0.085, 0.034), (0.040, 0.062, 0.030))); c.une(C2.elip((0, -0.005, 0.045), (0.034, 0.070, 0.042)), 0.03); c.une(C2.elip((0, 0.068, 0.050), (0.033, 0.042, 0.050)), 0.03); c.tira(C2.elip((0, 0.045, 0.100), (0.024, 0.050, 0.055)), 0.012); c.tira(C2.caixa((0, 0, -0.020), (0.08, 0.2, 0.032)), 0.002); v, f = malha_de(c, 900); R = np.array(rot(Z, g_).to_matrix()); T_ = lambda q: np.asarray(q) @ R.T + [x, 0, 0]; ps.append(((T_(v), f), "liso|f4f4f4|0.42|0|0"))
        so = [(0.041 * math.cos(a) * (1 - 0.10 * math.sin(a)), (0.132 if math.sin(a) < 0 else 0.108) * math.sin(a) - 0.012, 0) for a in np.arange(26) * TAU / 26]; so = np.array(so); ps.append(((lambda h: (T_(h[0]), h[1]))(loft([so, so * [1.03, 1.02, 1] + [0, 0, 0.004], so * [1.03, 1.02, 1] + [0, 0, 0.014], so * [0.97, 0.98, 1] + [0, 0, 0.018]], True, (True, True))), "liso|3a2a20|0.7|0|0")); 
        for i in range(4): y = -0.066 + i * 0.020; z = 0.066 + i * 0.0065; ps.append(((lambda h: (T_(h[0]), h[1]))(tubo([(-0.017, y, z), (0, y - 0.004, z + 0.007), (0.017, y, z)], 0.0022, 4, 3)), "liso|2a2420|0.8|0|0"))
    grava("f02_sapato", ps)


TODOS = dict(sapato=sapato, bicicleta=bicicleta, forno=forno, masseira=masseira, balanca=balanca, bandeja=bandeja, caixa_musica=caixa_musica, enxada=enxada, regador=regador, ninfeia=ninfeia, samambaia=samambaia)
if __name__ == "__main__":
    import traceback
    for n in ([x for x in sys.argv[sys.argv.index("--") + 1:]] if "--" in sys.argv else []) or list(TODOS):
        try: TODOS[n]()
        except Exception: traceback.print_exc(); print("[cri4] FALHOU", n, flush=True)
