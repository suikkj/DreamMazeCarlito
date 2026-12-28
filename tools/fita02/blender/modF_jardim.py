# -*- coding: utf-8 -*-
"""Peças do Jardim (andar 11, bloco k): palco da caixa de música, manivela, coreto, tronco oco, uniforme, cenoura dourada.   Saída: assets/fita02/mod/f02_*.glb
  blender -b --factory-startup --python tools/fita02/blender/modF_jardim.py -- [nomes]"""
import os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from cri4_kit import *
import cri2_comum as C2
from cri4_parque import grava, malha_de
from modD_lugares import anel

OURO, MOGNO, VELUDO, ACO = "liso|cfa24c|0.28|0.6|0", "uv|dark_wood|1.4|b08a6a|1|0", "uvn|velour_velvet|0.8|7a1f2c|1|0", "liso|c4c8cc|0.25|0.75|0"


def filete(pts, r=0.022): return (tubo(pts, r, 7, 0, True), OURO)


def palco():
    """caixa de música do tamanho de um palco, aberta: corpo 6,0 x 3,4 x 1,0, tampa de pé atrás, pente de 15 dentes.
    O rolo (raio 0,72, comprimento 3,4) gira no jogo, com o eixo em X: centro (0, 0.55, 1.20). Pedestal em (0, -1.05)."""
    C1.cena_nova(); ps = []
    for c, m in (((0, -1.64, 0.55), (6.0, 0.12, 0.90)), ((0, 1.64, 0.55), (6.0, 0.12, 0.90)), ((-2.94, 0, 0.55), (0.12, 3.4, 0.90)), ((2.94, 0, 0.55), (0.12, 3.4, 0.90)), ((0, 0, 0.12), (6.16, 3.56, 0.12))): ps.append((caixa(c, m), MOGNO))
    for x in (-2.95, 2.95):
        for y in (-1.65, 1.65): ps.append((caixa((x, y, 0.55), (0.17, 0.17, 0.94)), MOGNO))
    for x in (-2.7, 2.7):
        for y in (-1.45, 1.45): ps.append((torno([(0, 0), (0.13, 0), (0.17, 0.03), (0.10, 0.07), (0, 0.07)], (x, y, 0), 20), OURO))
    ps.append((caixa((0, -1.02, 0.90), (5.76, 1.14, 0.06)), VELUDO)); ps.append((caixa((0, 0.55, 0.30), (5.76, 2.05, 0.06)), VELUDO)); ps.append((caixa((0, -0.44, 0.62), (5.76, 0.05, 0.60)), VELUDO))
    for z in (0.22, 1.00): ps.append(filete([(-3.02, -1.72, z), (3.02, -1.72, z), (3.02, 1.72, z), (-3.02, 1.72, z)]))
    # almofadas entalhadas na frente e nos lados
    for i in range(4):
        x = -2.13 + i * 1.42; q = [(x - 0.56, -1.705, 0.36), (x + 0.56, -1.705, 0.36), (x + 0.56, -1.705, 0.86), (x - 0.56, -1.705, 0.86)]; ps.append(filete(q, 0.014)); ps.append((anel((x, -1.705, 0.61), (0, 1, 0), 0.16, 0.012, 6, 28), OURO))
        for k in range(6): a = k * TAU / 6; ps.append((esfera((x + 0.085 * math.cos(a), -1.71, 0.61 + 0.085 * math.sin(a)), (0.040, 0.012, 0.040), 10, 6), OURO))
    for s in (-1, 1): ps.append(filete([(s * 3.005, -1.3, 0.36), (s * 3.005, 1.3, 0.36), (s * 3.005, 1.3, 0.86), (s * 3.005, -1.3, 0.86)], 0.014))
    # mancais do rolo e pente
    for s in (-1, 1):
        ps.append((caixa((s * 1.95, 0.55, 0.62), (0.16, 0.62, 0.62)), OURO)); ps.append((girar(torno([(0, -0.11), (0.20, -0.11), (0.22, -0.08), (0.22, 0.08), (0.20, 0.11), (0, 0.11)], n=28), Y, 90), OURO)); ps[-1] = ((ps[-1][0][0] + [s * 1.95, 0.55, 1.20], ps[-1][0][1]), OURO)
        ps.append((tubo([(s * 1.70, 0.55, 1.20), (s * 2.10, 0.55, 1.20)], 0.07, 14, 0), ACO))
    ps.append((caixa((0, -0.62, 1.10), (3.5, 0.24, 0.10)), OURO)); ps.append((caixa((0, -0.62, 1.00), (3.4, 0.16, 0.14)), OURO))
    for i in range(15):
        x = -1.55 + i * 3.10 / 14; e = 0.018 + 0.012 * (1 - i / 14); V = np.array([[x - 0.085, -0.60, 1.15], [x + 0.085, -0.60, 1.15], [x + 0.020, -0.185, 1.20], [x - 0.020, -0.185, 1.20]]); V = np.concatenate([V, V + [0, 0, e]]); ps.append(((V, [[3, 2, 1, 0], [4, 5, 6, 7], [0, 1, 5, 4], [1, 2, 6, 5], [2, 3, 7, 6], [3, 0, 4, 7]]), ACO)); ps.append((torno([(0.020, 0), (0.020, 0.014), (0, 0.020)], (x, -0.66, 1.15), 10), ACO))
    # pedestal da bailarina: disco giratório
    ps.append((torno([(0, 0.92), (0.62, 0.92), (0.64, 0.95), (0.60, 1.00), (0.56, 1.02), (0.56, 1.06), (0, 1.06)], (0, -1.05, 0), 44), OURO)); ps.append((torno([(0.50, 1.062), (0.50, 1.068), (0, 1.068)], (0, -1.05, 0), 40), "liso|f0ead8|0.12|0.1|0"))
    # três degraus na frente
    for i in range(3): ps.append((caixa((0, -1.76 - 0.28 * (2.5 - i), 0.15 + 0.30 * i), (1.5, 0.30, 0.30)), MOGNO)); ps.append((tubo([(-0.75, -1.90 - 0.28 * (2.5 - i), 0.30 + 0.30 * i), (0.75, -1.90 - 0.28 * (2.5 - i), 0.30 + 0.30 * i)], 0.014, 6, 0), OURO))
    # tampa em pé, inclinada para trás, com o céu de esmalte
    R_ = lambda p: girar(p, X, -10, (0, 1.70, 1.0)); L = [((0, 1.76, 2.85), (6.0, 0.12, 3.70), MOGNO), ((0, 1.685, 2.85), (5.5, 0.04, 3.20), "liso|1c2f5e|0.62|0|0")]
    for c, m, h in L: ps.append((R_(caixa(c, m)), h))
    ps.append((R_(tubo([(-2.76, 1.66, 1.24), (2.76, 1.66, 1.24), (2.76, 1.66, 4.46), (-2.76, 1.66, 4.46)], 0.030, 8, 0, True)), OURO)); ps.append((R_(tubo([(-3.0, 1.70, 1.0), (3.0, 1.70, 1.0), (3.0, 1.70, 4.70), (-3.0, 1.70, 4.70)], 0.026, 8, 0, True)), OURO))
    g = np.random.default_rng(24)
    def estrela(x, z, r, n=5):
        c = [(x + (r if k % 2 == 0 else r * 0.42) * math.sin(k * PI / n), z + (r if k % 2 == 0 else r * 0.42) * math.cos(k * PI / n)) for k in range(2 * n)]; V = [(a, 1.655, b) for a, b in c] + [(x, 1.632, z)]; return np.array(V, float), [[(k + 1) % (2 * n), k, 2 * n] for k in range(2 * n)]
    feitas = []
    while len(feitas) < 46:
        x, z, r = g.uniform(-2.5, 2.5), g.uniform(1.45, 4.25), g.uniform(0.035, 0.13)
        if math.hypot(x - 1.45, z - 3.45) < 0.85 or any(math.hypot(x - a, z - b) < r + c + 0.07 for a, b, c in feitas): continue
        feitas.append((x, z, r)); ps.append((R_(estrela(x, z, r)), OURO))
    lu = [(1.45 + 0.55 * math.cos(a), 3.45 + 0.55 * math.sin(a)) for a in np.linspace(math.radians(50), math.radians(310), 34)] + [(1.45 + 0.20 + 0.44 * math.cos(a), 3.45 + 0.44 * math.sin(a)) for a in np.linspace(math.radians(290), math.radians(70), 28)]; n = len(lu); V = [(a, 1.655, b) for a, b in lu] + [(a, 1.632, b) for a, b in lu]; m = 34; F = [[i, (i + 1) % n, n + (i + 1) % n, n + i] for i in range(n)]
    for i in range(m - 1): j0, j1 = n - 1 - round(i * 27 / 33), n - 1 - round((i + 1) * 27 / 33); F.append([n + i, n + i + 1, n + j1, n + j0] if j0 != j1 else [n + i, n + i + 1, n + j0])
    ps.append((R_((np.array(V, float), F)), OURO))
    for s in (-1, 1): ps.append((tubo([(s * 2.98, 0.4, 0.95), (s * 2.98, 1.95, 2.90)], 0.022, 7, 0), OURO))
    grava("f02_palco", ps)


def manivela():
    """roda da corda: eixo em X na origem; punho para +X"""
    C1.cena_nova(); ps = [(anel((0, 0, 0), (1, 0, 0), 0.40, 0.030, 9, 44), OURO), (tubo([(-0.18, 0, 0), (0.10, 0, 0)], 0.055, 14, 0), OURO), (esfera((0.10, 0, 0), (0.07, 0.07, 0.07), 14, 10), OURO)]
    for k in range(5): a = k * TAU / 5; ps.append((tubo([(0, 0, 0), (0, 0.40 * math.cos(a), 0.40 * math.sin(a))], [0.034, 0.022], 8, 0), OURO))
    ps.append((tubo([(0, 0, 0.36), (0.09, 0, 0.36)], 0.020, 9, 0), ACO)); ps.append((girar(torno([(0, 0), (0.030, 0), (0.040, 0.05), (0.034, 0.14), (0.042, 0.20), (0.026, 0.23), (0, 0.23)], n=18), Y, 90), "liso|7a2430|0.35|0|0")); ps[-1] = ((ps[-1][0][0] + [0.08, 0, 0.36], ps[-1][0][1]), "liso|7a2430|0.35|0|0"); grava("f02_manivela", ps)


def coreto():
    """coreto de oito lados: piso a 0,75 m, colunas em r=4,9, telhado de cobre verde. Degraus na frente (-Y)."""
    C1.cena_nova(); br, cob, ped, tab = "liso|e8e2d0|0.45|0|0", "liso|5f9480|0.42|0.25|0", "uv|whitewashed_brick|1.4|d8d0bc|1|0", "uv|wood_floor|1.6|c8a888|1|0"; n = 8; a0 = PI / 8; ps = []
    def oct_(r, z): return [np.array([r * math.cos(a0 + k * TAU / n), r * math.sin(a0 + k * TAU / n), z]) for k in range(n)]
    ps.append((loft([oct_(5.45, 0), oct_(5.45, 0.60), oct_(5.60, 0.62), oct_(5.60, 0.735)], True, (False, False)), ped)); ps.append(((np.array(oct_(5.60, 0.735) + oct_(5.2, 0.752)), [[i, (i + 1) % 8, 8 + (i + 1) % 8, 8 + i] for i in range(8)]), ped)); ps.append(((np.array(oct_(5.2, 0.752)), [list(range(8))]), tab))
    for i in range(4): ps.append((caixa((0, -5.20 - 0.32 * (3.2 - i), 0.094 + 0.188 * i), (2.6, 0.36, 0.188)), ped))
    C = [p * [1, 1, 0] for p in oct_(4.95, 0)]
    for p in C: ps.append((torno([(0, 0.75), (0.17, 0.75), (0.17, 0.92), (0.11, 0.98), (0.075, 1.10), (0.062, 2.2), (0.058, 3.45), (0.095, 3.52), (0.070, 3.58), (0.13, 3.72), (0.13, 3.82), (0, 3.82)], p, 20), br))
    for k in range(8):
        a, b = C[k], C[(k + 1) % 8]; d = b - a; L = np.linalg.norm(d); d = d / L; m = (a + b) / 2; frente = m[1] < -4.3 and abs(m[0]) < 0.5; Z_ = np.array([0, 0, 1.0])
        for z, r in ((3.86, 0.075), (3.60, 0.030)): ps.append((tubo([a + Z_ * z, b + Z_ * z], r, 8, 0), br))
        # renda: arcos e volutas penduradas
        for s, o in ((1, a), (-1, b)): ps.append((tubo([o + Z_ * 2.75 + d * s * 0.07, o + Z_ * 3.10 + d * s * 0.18, o + Z_ * 3.42 + d * s * 0.62, o + Z_ * 3.56 + d * s * 1.15], 0.022, 7, 5), br)); ps.append((tubo([o + Z_ * (3.24 + 0.13 * math.sin(t) * (1 - t / 9)) + d * s * (0.27 + 0.13 * math.cos(t) * (1 - t / 9)) for t in np.linspace(0, 7.5, 20)], 0.012, 5, 0), br))
        for i in range(9): c = a + d * (L * (i + 0.5) / 9) + Z_ * 3.73; ps.append((anel(c, np.cross(d, Z_), 0.085, 0.011, 5, 18), br))
        if not frente:
            for z, r in ((0.90, 0.026), (1.62, 0.036)): ps.append((tubo([a + Z_ * z, b + Z_ * z], r, 8, 0), br))
            q = int(L / 0.145)
            for i in range(1, q): c = a + d * L * i / q; ps.append((tubo([c + Z_ * 0.90, c + Z_ * 1.12, c + Z_ * 1.34, c + Z_ * 1.62], [0.010, 0.020, 0.011, 0.010], 6, 2), br))
    # telhado: côncavo, em oito águas, com calhas e forro
    pf = [(5.95, 3.80), (5.98, 3.92), (5.2, 4.12), (4.0, 4.55), (2.7, 5.20), (1.5, 6.00), (0.95, 6.42)]; ps.append((loft([oct_(r, z) for r, z in pf], True, (False, False)), cob)); ps.append((loft([oct_(5.95, 3.80), oct_(4.0, 3.98), oct_(0.3, 4.15)][::-1], True, (False, False)), tab))
    for k in range(8): a = a0 + k * TAU / 8; ps.append((tubo([(r * math.cos(a), r * math.sin(a), z + 0.02) for r, z in pf[1:]], 0.040, 7, 3), cob)); ps.append((esfera((6.0 * math.cos(a), 6.0 * math.sin(a), 3.86), (0.09, 0.09, 0.09), 12, 8), OURO))
    ps.append((torno([(0.92, 6.38), (0.92, 6.52), (0.78, 6.56), (0.78, 7.10), (0.98, 7.16), (0.98, 7.22), (0.80, 7.50), (0.48, 7.78), (0.12, 7.95), (0.06, 8.1), (0.05, 8.7), (0, 8.72)], n=24), cob)); [ps.append((caixa((0.79 * math.cos(a), 0.79 * math.sin(a), 6.83), (0.30, 0.02, 0.42), np.array(rot(Z, math.degrees(a) + 90).to_matrix())), "liso|ffe6b0|0.4|0|1.4")) for a in np.arange(8) * TAU / 8]
    ps.append((esfera((0, 0, 8.35), (0.11, 0.11, 0.11), 14, 10), OURO)); ps.append((tubo([(-0.55, 0, 8.62), (0.55, 0, 8.62)], 0.018, 6, 0), OURO)); ps.append(((np.array([[0.55, 0.01, 8.62], [0.34, 0.01, 8.74], [0.34, 0.01, 8.50], [0.55, -0.01, 8.62], [0.34, -0.01, 8.74], [0.34, -0.01, 8.50]]), [[0, 1, 2], [5, 4, 3]]), OURO)); grava("f02_coreto", ps)


def tronco():
    """tronco oco quebrado, com boca em arco na frente (-Y) por onde passa uma pessoa"""
    C1.cena_nova(); c = C2.Campo((-3.0, -3.0, -0.15), (3.0, 3.0, 5.4), 0.050); g = np.random.default_rng(14); c.une(C2.cone_r((0, 0, -0.2), (0.12, 0.05, 4.6), 1.72, 1.34))
    for i in range(9): a = i * TAU / 9 + g.uniform(-0.15, 0.15); L = g.uniform(2.1, 2.8); a = a if abs(((a + PI / 2 + PI) % TAU) - PI) > 0.45 else a + 0.5; o = np.array([math.cos(a), math.sin(a), 0]); c.une(C2.cone_r(tuple(o * 1.15 + [0, 0, 1.25]), tuple(o * L * 0.8 + [0, 0, 0.18]), 0.52, 0.26), 0.35); c.une(C2.cone_r(tuple(o * L * 0.8 + [0, 0, 0.18]), tuple(o * L + [0, 0, -0.05]), 0.26, 0.12), 0.2)
    c.tira(C2.cone_r((0, 0, -0.6), (0.10, 0.05, 6.0), 1.16, 1.02), 0.10); c.tira(C2.cone_r((0, -2.6, 0.1), (0, -0.6, 0.1), 0.70, 0.66), 0.08); c.tira(C2.cone_r((0, -2.6, 1.30), (0, -0.6, 1.30), 0.72, 0.64), 0.08); c.tira(C2.caixa((0, -1.7, 0.65), (0.66, 1.1, 0.72), None, 0.05), 0.08)
    X_, Y_, Z_ = c.eixos()[1:]; P = np.stack(np.broadcast_arrays(X_, Y_, Z_), -1); a = np.arctan2(P[..., 1], P[..., 0]); top = 4.15 + 0.42 * np.sin(a * 3 + 0.8) + 0.26 * np.sin(a * 7 + 2) + 0.16 * np.sin(a * 13); c.d = np.maximum(c.d, P[..., 2] - top); c.d += 0.030 * np.sin(a * 26 + 2.4 * np.sin(P[..., 2] * 1.7)) + 0.020 * np.sin(a * 61 + 3 * np.sin(P[..., 2] * 3.1)); c.d = np.maximum(c.d, -P[..., 2] - 0.05); o = malha_de(c, 15000)
    ps = [(o, "uv|bark_brown_02|1.1|a08c78|1|0")]
    for i in range(7): a, z = g.uniform(0.3, 2.9), g.uniform(0.5, 3.2); q = np.array([1.62 * math.cos(a), 1.62 * math.sin(a), z]); ps.append((girar(torno([(0, 0), (0.17, 0.01), (0.20, 0.035), (0.14, 0.06), (0, 0.07)], n=18), X, 0), "liso|c89058|0.7|0|0")); ps[-1] = ((ps[-1][0][0] * g.uniform(0.7, 1.3) + q, ps[-1][0][1]), ps[-1][1])
    grava("f02_tronco_oco", ps)


def uniforme():
    """uniforme dobrado, com gola, botões e etiqueta de nome (a etiqueta fica em +Z, na frente)"""
    C1.cena_nova(); c = C2.Campo((-0.26, -0.22, -0.02), (0.26, 0.22, 0.16), 0.0042)
    for i, (w, d, z) in enumerate(((0.20, 0.155, 0.022), (0.195, 0.150, 0.052), (0.190, 0.148, 0.080))): c.une(C2.caixa((0.004 * (-1) ** i, 0.003 * i, z), (w, d, 0.017), None, 0.014), 0.004)
    for s in (-1, 1): c.une(C2.cone_r((s * 0.015, -0.085, 0.100), (s * 0.075, -0.010, 0.104), 0.013, 0.015), 0.008); c.une(C2.cone_r((s * 0.075, -0.010, 0.104), (s * 0.055, 0.075, 0.103), 0.015, 0.012), 0.008)
    ps = [(malha_de(c, 5200), "uvn|cotton_jersey|0.3|f0c8d4|1|0")]
    for k in range(3): ps.append((torno([(0.007, 0), (0.007, 0.003), (0, 0.004)], (0.0, -0.095 - 0.018 * k, 0.0965), 14), "liso|d8b060|0.35|0.4|0"))
    ps.append((caixa((0.085, -0.095, 0.0985), (0.095, 0.034, 0.003)), "liso|f4efe0|0.6|0|0")); ps.append((anel((0, 0, 0), (0, 0, 1), 0.0, 0.0001, 3, 3), "liso|f4efe0|0.6|0|0")); ps.pop()
    for i in range(2): ps.append((caixa((-0.09, 0.10 - 0.012 * i, 0.100 + 0.012 * i), (0.13, 0.045, 0.012)), "uvn|terry_cloth|0.2|e87a94|1|0"))
    grava("f02_uniforme", ps)


def cenoura():
    """cenoura dourada: o topo na origem, para nascer da terra"""
    C1.cena_nova(); g = np.random.default_rng(3); an = [(0.004, -0.17), (0.012, -0.14), (0.020, -0.09), (0.027, -0.04), (0.030, -0.008), (0.024, 0.006), (0.008, 0.010), (0, 0.010)]; v, f = torno(an, n=22); v = v * (1 + 0.03 * np.sin(v[:, 2:3] * 260)); ps = [((v, f), "liso|d8a024|0.22|0.75|0.15")]
    for i in range(7):
        a = i * TAU / 7; o = np.array([math.cos(a), math.sin(a), 0]); b = np.array([-math.sin(a), math.cos(a), 0]); L = g.uniform(0.10, 0.16); P = [o * 0.006 + [0, 0, 0.006], o * 0.02 + [0, 0, L * 0.6], o * 0.055 + [0, 0, L]]; ps.append((tubo(P, 0.0016, 4, 4), "liso|5a8a34|0.6|0|0")); V, F = [], []
        for t in np.linspace(0.35, 1.0, 7):
            c = np.array(P[0]) * (1 - t) ** 2 + 2 * t * (1 - t) * np.array(P[1]) + t * t * np.array(P[2])
            for s in (-1, 1): k = len(V); w = 0.024 * (1.15 - t); V += [c, c + b * s * w + o * 0.006, c + b * s * w * 0.7 + [0, 0, 0.014]]; F += [[k, k + 1, k + 2], [k + 2, k + 1, k]]
        ps.append(((np.array(V), F), "liso|6d9a44|0.6|0|0"))
    grava("f02_cenoura", ps)


TODOS = dict(palco=palco, manivela=manivela, coreto=coreto, tronco=tronco, uniforme=uniforme, cenoura=cenoura)
if __name__ == "__main__":
    import traceback
    for n in ([x for x in sys.argv[sys.argv.index("--") + 1:]] if "--" in sys.argv else []) or list(TODOS):
        try: TODOS[n]()
        except Exception: traceback.print_exc(); print("[cri4] FALHOU", n, flush=True)
