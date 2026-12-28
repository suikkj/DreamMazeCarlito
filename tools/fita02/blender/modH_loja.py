# -*- coding: utf-8 -*-
"""Mobília do Shopping (andar 6); o Hotel e a Escola também usam parte dela.  Saída: assets/fita02/mod/f02_*.glb
  blender -b --factory-startup --python tools/fita02/blender/modH_loja.py -- [nomes]
Frente das peças = -Y (vira +Z no Godot)."""
import os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from modG_creche import *

ACO, FOSCO, PRETO, BRANCO, LATAO = "liso|a6abb0|0.30|0.7|0", "liso|5c6268|0.5|0.4|0", "liso|1b1d21|0.45|0.2|0", "liso|ebe9e2|0.42|0|0", "liso|c49a45|0.24|0.8|0"
CORES = ["c8483c", "d8a233", "3f78a8", "5a9457", "8a5c9c", "d87c3a", "4aa0a0", "b84a78"]


def bx(c, m, fundo=True):
    """caixa seca, centro c, medidas m"""
    x, y, z = c; w, d, h = np.array(m) / 2; v = np.array([(-w, -d, -h), (w, -d, -h), (w, d, -h), (-w, d, -h), (-w, -d, h), (w, -d, h), (w, d, h), (-w, d, h)]) + [x, y, z]
    f = [[0, 1, 5, 4], [1, 2, 6, 5], [2, 3, 7, 6], [3, 0, 4, 7], [4, 5, 6, 7]] + ([[3, 2, 1, 0]] if fundo else []); return v, f


def qd(c, w, h): x, y, z = c; return np.array([(x - w / 2, y, z - h / 2), (x + w / 2, y, z - h / 2), (x + w / 2, y, z + h / 2), (x - w / 2, y, z + h / 2)]), [[0, 1, 2, 3]]
def par(p): v, f = p; return une((v, f), (v, [q[::-1] for q in f]))      # os dois lados


def lotes(ps):
    """junta as peças de mesmo material (menos superfícies)"""
    g = {}
    for vf, m in ps: g.setdefault(m, []).append(vf)
    return [(une(*v), m) for m, v in g.items()]


def almofada(c, m, n=12, k=0.42, pinca=0.05):
    """almofada/travesseiro: centro c, medidas m"""
    U, V_ = np.meshgrid(np.linspace(-1, 1, n), np.linspace(-1, 1, n)); e = ((1 - np.abs(U) ** 2.6) * (1 - np.abs(V_) ** 2.6)).clip(0) ** k; x = U * (1 - pinca * (1 - V_ ** 2) * np.abs(U) ** 6) * m[0] / 2; y = V_ * (1 - pinca * (1 - U ** 2) * np.abs(V_) ** 6) * m[1] / 2
    a = np.stack([x, y, e * m[2] / 2], -1).reshape(-1, 3) + c; b = np.stack([x, y, -e * m[2] / 2], -1).reshape(-1, 3) + c; f = [[i * n + j, i * n + j + 1, (i + 1) * n + j + 1, (i + 1) * n + j] for i in range(n - 1) for j in range(n - 1)]; return une((a, f), (b, [q[::-1] for q in f]))


# ------------------------------------------------------------------ mercado, farmácia, brinquedos
def produto(tp, x, y, z, w, h, d, cor, g):
    """um produto sem rótulo: só a cor e a etiqueta em branco. base em z"""
    bc, co = "liso|f3f0e6|0.55|0|0", "liso|%s|0.45|0|0" % cor
    if tp == "lata": r = w / 2; return [(torno([(r, 0), (r, h)], (x, y, z), 10), co), (torno([(r + 0.0008, h * 0.22), (r + 0.0008, h * 0.80)], (x, y, z), 10), bc), (torno([(r * 0.94, h), (r * 0.94, h + 0.003)], (x, y, z), 10), ACO)]
    if tp == "garrafa": r = w / 2; return [(torno([(r, 0), (r, h * 0.62), (r * 0.42, h * 0.82), (r * 0.36, h * 0.93)], (x, y, z), 9), co), (torno([(r + 0.001, h * 0.18), (r + 0.001, h * 0.52)], (x, y, z), 9), bc), (torno([(r * 0.44, h * 0.92), (r * 0.44, h)], (x, y, z), 8), bc)]
    if tp == "saco": v, f = almofada((0, 0, 0), (w, h, d), 6, 0.5, 0.02); v = np.column_stack([v[:, 0], v[:, 2], v[:, 1] + h / 2]) + [x, y, z]; return [((v, [q[::-1] for q in f]), co), (qd((x, y - d / 2 - 0.001, z + h * 0.5), w * 0.56, h * 0.40), bc)]
    return [(bx((x, y, z + h / 2), (w, d, h)), co), (qd((x, y - d / 2 - 0.0008, z + h * 0.56), w * 0.80, h * 0.50), bc)]


def gondola(nome, tipo, sem):
    C1.cena_nova(); g = np.random.default_rng(sem); W, D, H = 1.25, 0.46, 1.86; fr = "liso|cdd0ce|0.42|0.25|0" if tipo != "f" else "liso|eef1ef|0.35|0.05|0"; tr = {"m": "liso|b23a30|0.45|0|0", "f": "liso|3f9a70|0.45|0|0", "b": "liso|e0a52e|0.45|0|0"}[tipo]
    ps = [(bx((0, D / 2 - 0.012, H / 2), (W, 0.022, H)), fr), (bx((0, 0.02, 0.07), (W, D - 0.06, 0.14)), "liso|4a4e52|0.6|0.2|0")] + [(bx((s * (W / 2 - 0.014), D / 2 - 0.034, H / 2), (0.028, 0.05, H)), FOSCO) for s in (-1, 1)]
    alt = [0.15, 0.50, 0.83, 1.15, 1.46] if tipo != "f" else [0.15, 0.44, 0.70, 0.95, 1.19, 1.42, 1.64]; pal = [CORES[i] for i in g.permutation(8)[:4]]
    for i, z in enumerate(alt):
        d = D - 0.03 if i == 0 else 0.36; y0 = D / 2 - 0.022 - d / 2; ps.append((bx((0, y0, z), (W - 0.03, d, 0.020)), fr)); yf = y0 - d / 2; ps.append((bx((0, yf - 0.006, z + 0.006), (W - 0.03, 0.012, 0.044)), tr))
        x, teto = -W / 2 + 0.045, (alt[i + 1] if i + 1 < len(alt) else H + 0.10) - z - 0.055
        while x < W / 2 - 0.10:
            if tipo == "m": tp = ("caixa", "lata", "garrafa", "saco", "caixa")[g.integers(0, 5)]; w = {"caixa": g.uniform(0.11, 0.20), "lata": 0.076, "garrafa": g.uniform(0.075, 0.095), "saco": g.uniform(0.15, 0.20)}[tp]; h = {"caixa": g.uniform(0.17, 0.29), "lata": 0.115, "garrafa": g.uniform(0.24, 0.30), "saco": g.uniform(0.18, 0.25)}[tp]; dd = {"caixa": 0.07, "lata": 0.076, "garrafa": 0.09, "saco": 0.07}[tp]
            elif tipo == "f": tp = ("caixa", "caixa", "caixa", "garrafa")[g.integers(0, 4)]; w = g.uniform(0.05, 0.13) if tp == "caixa" else 0.055; h = g.uniform(0.06, 0.13) if tp == "caixa" else 0.14; dd = 0.05
            else: tp = "caixa"; w = g.uniform(0.18, 0.32); h = g.uniform(0.20, 0.30); dd = 0.13
            h = min(h, teto); cor = pal[g.integers(0, 4)] if g.random() < 0.8 else "e4dfd2"; n = int(g.integers(2, 6)); pilha = 2 if tp in ("lata", "caixa") and h * 2 < teto and g.random() < 0.6 else 1
            for _ in range(n):
                if x + w > W / 2 - 0.03: x = W; break
                if g.random() > 0.09:
                    for k in range(pilha): ps += produto(tp, x + w / 2, yf + 0.03 + dd / 2 + g.uniform(0, 0.03), z + 0.011 + k * (h + 0.002), w * 0.96, h, dd, cor, g)
                x += w + 0.006
            x += 0.012
    grava(nome, lotes(ps))


def caixa_mercado():
    C1.cena_nova(); cz, ve = "liso|d6d3c8|0.45|0|0", "liso|b23a30|0.42|0|0"; ps = [(alm((0, 0, 0.44), (0.72, 2.30, 0.80), 0.05, 0.02), cz), (alm((0, 0, 0.055), (0.62, 2.20, 0.11), 0.04, 0.01), PRETO), (bx((-0.362, 0, 0.62), (0.006, 2.18, 0.10)), ve), (bx((0.362, 0, 0.62), (0.006, 2.18, 0.10)), ve)]
    ps += [(alm((0, -0.42, 0.855), (0.52, 1.30, 0.03), 0.02, 0.008), "liso|17181a|0.7|0|0"), (alm((0, 0.72, 0.852), (0.60, 0.76, 0.024), 0.02, 0.008), ACO), (alm((-0.31, 0, 0.880), (0.07, 2.24, 0.045), 0.02, 0.012), cz), (alm((0.31, 0, 0.880), (0.07, 2.24, 0.045), 0.02, 0.012), cz), (alm((0, 0.27, 0.872), (0.26, 0.09, 0.012), 0.01, 0.004), "liso|0c1a1c|0.05|0.2|0")]
    ps += [(alm((0.20, 0.52, 1.02), (0.30, 0.26, 0.20), 0.03, 0.02), "liso|c9c4b4|0.4|0|0"), (girar(alm((0.20, 0.42, 1.10), (0.26, 0.14, 0.012), 0.01, 0.004), X, 28, (0.20, 0.42, 1.10)), PRETO), (alm((0.20, 0.60, 1.20), (0.22, 0.05, 0.14), 0.02, 0.012), PRETO), (bx((0.20, 0.572, 1.20), (0.17, 0.004, 0.09)), "liso|7ad08a|0.3|0|0.8")]
    ps += [(tubo([(-0.27, 0.95, 0.86), (-0.27, 0.95, 2.25)], 0.018, 10, 0), ACO), (alm((-0.27, 0.95, 2.36), (0.30, 0.10, 0.26), 0.04, 0.02), BRANCO)]; grava("f02_caixa_mercado", lotes(ps))


def carrinho():
    C1.cena_nova(); ps = []; fio = lambda a, b, r=0.0028: ps.append((tubo([a, b], r, 5, 0), ACO)); P = lambda t, u, h: np.array([(-0.20 - 0.06 * h) * (1 - 2 * t) * (1 - 0.14 * (1 - u)), -0.40 + 0.86 * u - 0.05 * h * (1 - u), 0.52 + 0.46 * h + 0.04 * u * h])
    for h in np.linspace(0, 1, 7):
        for t in (0, 1): fio(P(t, 0, h), P(t, 1, h), 0.0045 if h in (0, 1) else 0.0025)
        fio(P(0, 0, h), P(1, 0, h), 0.0045 if h in (0, 1) else 0.0025); fio(P(0, 1, h), P(1, 1, h), 0.0045 if h in (0, 1) else 0.0025)
    for u in np.linspace(0, 1, 14): fio(P(0, u, 0), P(0, u, 1)); fio(P(1, u, 0), P(1, u, 1)); fio(P(0, u, 0), P(1, u, 0))
    for t in np.linspace(0, 1, 9): fio(P(t, 0, 0), P(t, 0, 1)); fio(P(t, 1, 0), P(t, 1, 1)); fio(P(t, 0, 0), P(t, 1, 0))
    for s in (-1, 1): ps.append((tubo([(s * 0.24, 0.50, 1.02), (s * 0.24, 0.46, 0.60), (s * 0.23, 0.42, 0.24), (s * 0.23, 0.10, 0.17), (s * 0.19, -0.42, 0.17)], 0.011, 8, 4), ACO)); ps.append((tubo([(s * 0.19, -0.40, 0.17), (s * 0.17, -0.36, 0.52)], 0.010, 8, 0), ACO))
    ps.append((tubo([(-0.27, 0.52, 1.03), (0.27, 0.52, 1.03)], 0.016, 10, 0), "liso|b23a30|0.4|0|0")); ps.append((tubo([(-0.23, 0.10, 0.17), (0.23, 0.10, 0.17)], 0.009, 8, 0), ACO))
    for x, y in ((-0.23, 0.42), (0.23, 0.42), (-0.19, -0.42), (0.19, -0.42)): ps.append((girar(torno([(0, -0.014), (0.050, -0.014), (0.055, 0), (0.050, 0.014), (0, 0.014)], n=14), Y, 90), PRETO)); ps[-1] = ((ps[-1][0][0] + [x, y, 0.055], ps[-1][0][1]), PRETO); ps.append((bx((x, y, 0.13), (0.05, 0.05, 0.08)), FOSCO))
    grava("f02_carrinho", lotes(ps))


# ------------------------------------------------------------------ roupas
def roupa(x, y0, z0, cor, comp, g, giro=0.0, manga=True):
    """peça pendurada num cabide: o plano da roupa é o YZ, a espessura é X. z0 = ombro"""
    n = 14; an = []; fase = g.uniform(0, TAU)
    for i, t in enumerate(np.linspace(0, 1, 8)):
        larg = np.interp(t, [0, 0.05, 0.30, 1.0], [0.055, 0.205, 0.215, 0.235 + 0.05 * (comp > 0.8)]); esp = np.interp(t, [0, 0.06, 0.35, 1], [0.010, 0.020, 0.024, 0.030]); z = z0 - comp * t + 0.030 * (t < 0.01); a = np.arange(n) * TAU / n
        onda = 0.010 * t * np.sin(a * 3 + fase) + 0.006 * t * np.sin(a * 5 + fase * 2); an.append(np.column_stack([np.sin(a) * esp + onda, np.cos(a) * larg, np.full(n, z) - 0.035 * (np.abs(np.cos(a)) if i == 1 else 0)]))
    ps = [loft(an, True, (True, True))]
    if manga:
        for s in (-1, 1): L = comp * 0.52 if comp < 0.9 else comp * 0.30; ps.append(tubo([(0, s * 0.185, z0 - 0.035), (0.004, s * 0.225, z0 - 0.09), (0.010 * s, s * 0.238, z0 - L * 0.55), (0.012, s * 0.232, z0 - L)], [0.034, 0.036, 0.030, 0.027], 8, 3, achata=0.55))
    v, f = une(*ps); v, f = girar((v, f), Z, giro) if giro else (v, f); return v + [x, y0, 0], f


def cabide(x, y0, zb, giro=0.0):
    p = une(tubo([(0.0, 0.0, 0.035), (0, 0.018, 0.052), (0, 0.024, 0.030), (0, 0.0, 0.004), (0, 0, -0.045)], 0.0022, 5, 3), tubo([(0, 0, -0.045), (0, 0.205, -0.115)], 0.0055, 6, 0), tubo([(0, 0, -0.045), (0, -0.205, -0.115)], 0.0055, 6, 0)); v, f = girar(p, Z, giro) if giro else p; return np.asarray(v) + [x, y0, zb - 0.03], f


def arara(nome, sem, pal, comp):
    C1.cena_nova(); g = np.random.default_rng(sem); L, H = 1.55, 1.58; ps = [(tubo([(-L / 2, 0, H), (L / 2, 0, H)], 0.014, 12, 0), ACO)]
    for s in (-1, 1): ps += [(tubo([(s * L / 2, 0, 0.06), (s * L / 2, 0, H)], 0.015, 12, 0), ACO), (tubo([(s * L / 2, -0.26, 0.045), (s * L / 2, 0.26, 0.045)], 0.013, 10, 0), ACO), (esfera((s * L / 2, 0, H + 0.004), 0.021, 12, 8), ACO)]; ps += [(esfera((s * L / 2, y, 0.022), 0.022, 10, 6), PRETO) for y in (-0.25, 0.25)]
    ps.append((tubo([(-L / 2, 0, 0.13), (L / 2, 0, 0.13)], 0.010, 10, 0), ACO)); x = -L / 2 + 0.07
    while x < L / 2 - 0.06: c = pal[g.integers(0, len(pal))]; k = g.uniform(*comp); gi = g.uniform(-7, 7); ps.append((roupa(x, 0, H - 0.115, c, k, g, gi), "uvn|cotton_jersey|0.35|%s|1|0" % c)); ps.append((cabide(x, 0, H, gi), "liso|2a2622|0.4|0|0")); x += g.uniform(0.052, 0.085) if g.random() > 0.12 else 0.16
    grava(nome, lotes(ps))


def arara_redonda():
    C1.cena_nova(); g = np.random.default_rng(8); pal = ["d9d2c0", "7a2c2c", "33506e", "c8963a"]; H, R = 1.34, 0.44; ps = [(tubo([(R * math.cos(a), R * math.sin(a), H) for a in np.arange(28) * TAU / 28], 0.013, 10, 1, True), ACO), (tubo([(0, 0, 0.03), (0, 0, H + 0.14)], 0.020, 12, 0), ACO), (torno([(0, 0), (0.27, 0), (0.27, 0.012), (0.05, 0.035), (0, 0.035)], n=28), ACO), (alm((0, 0, H + 0.24), (0.34, 0.03, 0.22), 0.02, 0.008), BRANCO)] + [(tubo([(0, 0, H), (R * math.cos(a), R * math.sin(a), H)], 0.009, 8, 0), ACO) for a in (0, TAU / 3, 2 * TAU / 3)]
    for i in range(30):
        a = TAU * i / 30 + g.uniform(-0.03, 0.03); gi = math.degrees(a) + 90; c = pal[(i // 8) % 4]; ps.append((roupa(0, 0, H - 0.115, c, g.uniform(0.60, 0.68), g, gi - 90 + 90), "uvn|cotton_jersey|0.35|%s|1|0" % c)); v, f = ps[-1][0]; ps[-1] = ((v + [R * math.cos(a), R * math.sin(a), 0], f), ps[-1][1]); ps.append((cabide(R * math.cos(a), R * math.sin(a), H, gi), "liso|2a2622|0.4|0|0"))
    grava("f02_arara_redonda", lotes(ps))


def mesa_roupa():
    C1.cena_nova(); g = np.random.default_rng(12); ma = "uv|plywood|1.1|c9a26c|1|0"; ps = [(alm((0, 0, 0.74), (1.50, 0.95, 0.045), 0.03, 0.010), ma), (alm((0, 0, 0.26), (1.30, 0.80, 0.03), 0.02, 0.008), ma)] + [(alm((sx * 0.66, sy * 0.40, 0.36), (0.055, 0.055, 0.72), 0.008, 0.004), ma) for sx in (-1, 1) for sy in (-1, 1)]
    pal = ["33506e", "c8963a", "a8322e", "d9d2c0", "5a7a5e", "8a5c9c"]
    for z0, n in ((0.763, 5), (0.275, 5)):
        for i in range(n):
            for j in range(2):
                c = pal[g.integers(0, 6)]; k = int(g.integers(3, 7))
                for q in range(k): ps.append((alm((-0.56 + i * 0.28 + g.uniform(-0.008, 0.008), -0.21 + j * 0.42 + g.uniform(-0.008, 0.008), z0 + 0.017 + q * 0.033), (0.235, 0.32, 0.033), 0.02, 0.014, 3, 3), "uvn|cotton_jersey|0.35|%s|1|0" % c))
    grava("f02_mesa_roupa", lotes(ps))


def cabide_vazio():
    C1.cena_nova(); ma = "liso|a8804e|0.4|0|0"; ps = [(tubo([(0, 0.0, 0.10), (0.022, 0, 0.125), (0.034, 0, 0.100), (0.0, 0, 0.055), (0, 0, 0.0)], 0.0028, 8, 6), ACO), (tubo([(-0.215, 0, -0.085), (-0.12, 0, -0.035), (0, 0, 0.0), (0.12, 0, -0.035), (0.215, 0, -0.085)], [0.010, 0.013, 0.015, 0.013, 0.010], 12, 5, achata=0.7), ma), (tubo([(-0.20, 0, -0.095), (0.20, 0, -0.095)], 0.006, 8, 0), ma)]
    ps += [(tubo([(0.10, 0, -0.095), (0.105, -0.006, -0.15), (0.10, -0.008, -0.20)], 0.0012, 5, 4), BRANCO), (alm((0.10, -0.010, -0.235), (0.075, 0.004, 0.075), 0.008, 0.001), "liso|efe8d4|0.8|0|0")]; grava("f02_cabide", ps)


# ------------------------------------------------------------------ quartos
def cama(nome, W, cab, colcha, lencol, pe="uv|dark_wood|0.9|8a6a4c|1|0"):
    C1.cena_nova(); L = 2.0; g = np.random.default_rng(len(nome)); z0 = 0.56; ps = [(alm((0, 0, 0.20), (W, L, 0.24), 0.03, 0.02), "uvn|rough_linen|0.5|%s|1|0" % cab), (alm((0, 0, 0.43), (W + 0.01, L + 0.01, 0.24), 0.06, 0.045, 6, 5), "uvn|rough_linen|0.5|f2ede0|1|0")] + [(bx((sx * (W / 2 - 0.10), sy * (L / 2 - 0.12), 0.04), (0.07, 0.07, 0.08)), PRETO) for sx in (-1, 1) for sy in (-1, 1)]
    n = 4 if W > 1.2 else 3; ps.append((alm((0, L / 2 + 0.05, 0.62), (W + 0.10, 0.06, 1.16), 0.03, 0.02), pe)); ps += [(alm((-W / 2 + (i + 0.5) * W / n, L / 2 - 0.005, 0.86), (W / n - 0.012, 0.075, 0.62), 0.04, 0.034, 5, 5), "uvn|velour_velvet|0.5|%s|1|0" % cab) for i in range(n)]
    nx, ny = 46, 44; u = np.linspace(-W / 2 - 0.30, W / 2 + 0.30, nx); t = np.linspace(-L / 2 - 0.30, L / 2 - 0.62, ny); GX, GY = np.meshgrid(u, t); sx = np.maximum(np.abs(GX) - W / 2, 0); sy = np.maximum(-L / 2 - GY, 0); cai = np.maximum(sx, sy); r = 0.05      # colcha: plana em cima, arredonda na beira e pende
    f1 = np.where(cai > 0, np.minimum(cai, r * 1.57), 0); X_ = np.where(np.abs(GX) > W / 2, np.sign(GX) * (W / 2 + r * np.sin(np.minimum(sx / r, 1.57))), GX); Y_ = np.where(GY < -L / 2, -L / 2 - r * np.sin(np.minimum(sy / r, 1.57)), GY); Zc = z0 - np.where(cai < r * 1.57, r * (1 - np.cos(np.minimum(cai / r, 1.57))), r + (cai - r * 1.57))
    pend = np.clip((cai - 0.05) / 0.25, 0, 1); X_ += np.sign(GX) * (sx > 0) * pend * (0.018 + 0.018 * np.sin(GY * 21)); Y_ -= (sy > 0) * pend * (0.018 + 0.018 * np.sin(GX * 19)); P = np.stack([GX * 3, GY * 3, 0 * GX], -1).reshape(-1, 3); Zc = Zc + (0.030 + 0.016 * ruido(P, 3).reshape(ny, nx)) * (1 - pend) + 0.010 * (1 - np.abs(ruido(P * [2.2, 1.2, 1], 7)).reshape(ny, nx)) * (1 - pend)
    V = np.stack([X_, Y_, Zc], -1).reshape(-1, 3); F = [[i * nx + j, i * nx + j + 1, (i + 1) * nx + j + 1, (i + 1) * nx + j] for i in range(ny - 1) for j in range(nx - 1)]; ps.append((par((V, F)), "uvn|terry_cloth|0.5|%s|1|0" % colcha))
    vd = np.linspace(-W / 2 - 0.03, W / 2 + 0.03, 30); dob = [np.column_stack([vd, np.full(30, L / 2 - 0.62 + dy) + 0.008 * np.sin(vd * 9), np.full(30, z0 + dz) + 0.006 * np.sin(vd * 13)]) for dy, dz in ((0.0, 0.016), (0.012, 0.052), (-0.05, 0.066), (-0.20, 0.058), (-0.235, 0.040))]; ps.append((par(loft(dob, False)), "uvn|rough_linen|0.5|%s|1|0" % lencol))
    for i in range(2 if W > 1.2 else 1): x = (-1) ** i * W / 4 if W > 1.2 else 0; v, f = almofada((0, 0, 0), (min(0.66, W * 0.46), 0.44, 0.17)); v, f = girar((v, f), X, 24 + 3 * i); ps.append((girar((v + [x, L / 2 - 0.27, z0 + 0.14], f), Z, 3 - 7 * i, (x, L / 2, 0)), "uvn|rough_linen|0.5|%s|1|0" % lencol))
    grava(nome, lotes(ps))


def movel(nome, W, D, H, portas, gavetas, cor="uv|dark_wood|0.9|a07a54|1|0", topo=None):
    """guarda-roupa, cômoda, criado: portas em cima, gavetas embaixo"""
    C1.cena_nova(); ps = [(alm((0, 0.01, H / 2 + 0.03), (W, D - 0.02, H - 0.06), 0.008, 0.005), cor), (alm((0, 0, H - 0.012), (W + 0.03, D + 0.02, 0.028), 0.008, 0.008), topo or cor), (bx((0, 0.03, 0.03), (W - 0.06, D - 0.08, 0.06)), PRETO)]; hg = 0.20; zg = 0.075
    for i in range(gavetas): z = zg + hg * (i + 0.5); ps += [(alm((0, -D / 2 + 0.004, z), (W - 0.03, 0.022, hg - 0.012), 0.006, 0.006), cor), (tubo([(-0.07, -D / 2 - 0.008, z), (-0.06, -D / 2 - 0.030, z), (0.06, -D / 2 - 0.030, z), (0.07, -D / 2 - 0.008, z)], 0.0055, 8, 3), LATAO)]
    z0 = zg + hg * gavetas; hp = H - 0.03 - z0
    for i in range(portas):
        w = (W - 0.03) / portas; x = -(W - 0.03) / 2 + w * (i + 0.5); ps.append((alm((x, -D / 2 + 0.004, z0 + hp / 2), (w - 0.008, 0.022, hp - 0.012), 0.006, 0.006), cor))
        for a, b in (((0, hp / 2 - 0.09), (w - 0.10, 0.022)), ((0, -hp / 2 + 0.09), (w - 0.10, 0.022)), ((-w / 2 + 0.06, 0), (0.022, hp - 0.16)), ((w / 2 - 0.06, 0), (0.022, hp - 0.16))): ps.append((alm((x + a[0], -D / 2 - 0.010, z0 + hp / 2 + a[1]), (b[0], 0.014, b[1]), 0.004, 0.005), cor))
        s = 1 if i % 2 == 0 else -1; ps.append((tubo([(x + s * (w / 2 - 0.03), -D / 2 - 0.008, z0 + hp / 2 - 0.10), (x + s * (w / 2 - 0.03), -D / 2 - 0.032, z0 + hp / 2 - 0.08), (x + s * (w / 2 - 0.03), -D / 2 - 0.032, z0 + hp / 2 + 0.08), (x + s * (w / 2 - 0.03), -D / 2 - 0.008, z0 + hp / 2 + 0.10)], 0.006, 8, 3), LATAO))
    grava(nome, lotes(ps))


def abajur():
    C1.cena_nova(); cu = [(0.125, 0.30), (0.082, 0.47)]; ps = [(torno([(0, 0), (0.075, 0), (0.075, 0.012), (0.030, 0.024), (0.055, 0.075), (0.070, 0.120), (0.052, 0.175), (0.018, 0.205), (0.010, 0.30), (0, 0.30)], n=24), "liso|3f6f74|0.18|0|0"), (par(torno(cu, n=28) if False else loft([[np.array([q[0] * math.cos(a), q[0] * math.sin(a), q[1]]) for a in np.arange(28) * TAU / 28] for q in cu])), "liso|ffe2ac|0.8|0|1.5"), (tubo([(0.125 * math.cos(a), 0.125 * math.sin(a), 0.30) for a in np.arange(28) * TAU / 28], 0.003, 6, 1, True), LATAO), (tubo([(0.082 * math.cos(a), 0.082 * math.sin(a), 0.47) for a in np.arange(28) * TAU / 28], 0.003, 6, 1, True), LATAO)]; grava("f02_abajur", ps)


def provador():
    C1.cena_nova(); W, D, H = 1.20, 1.25, 2.25; ma = "uv|plywood|1.2|d9bd92|1|0"; ps = [(bx((s * W / 2, 0, H / 2 + 0.05), (0.035, D, H - 0.10)), ma) for s in (-1, 1)] + [(bx((0, D / 2 - 0.018, H / 2 + 0.05), (W, 0.035, H - 0.10)), ma), (bx((0, D / 2 - 0.040, 1.12), (0.62, 0.008, 1.72)), "liso|b9c6cc|0.03|0.95|0"), (alm((0, D / 2 - 0.044, 1.12), (0.68, 0.006, 1.78), 0.01, 0.002), LATAO), (alm((-0.36, 0.42, 0.44), (0.42, 0.34, 0.05), 0.02, 0.012), "uvn|velour_velvet|0.5|7a2c34|1|0"), (tubo([(-W / 2, -D / 2, H - 0.04), (W / 2, -D / 2, H - 0.04)], 0.012, 10, 0), LATAO)]
    ps += [(tubo([(W / 2 - 0.03, 0.10 + 0.16 * i, 1.62), (W / 2 - 0.10, 0.10 + 0.16 * i, 1.62), (W / 2 - 0.115, 0.10 + 0.16 * i, 1.67)], 0.006, 8, 3), LATAO) for i in range(2)]; grava("f02_provador", lotes(ps))


# ------------------------------------------------------------------ praça e cinema
def mesa_praca():
    C1.cena_nova(); ps = [(alm((0, 0, 0.745), (0.80, 0.80, 0.030), 0.09, 0.010), "liso|e6dcc4|0.32|0|0"), (alm((0, 0, 0.736), (0.812, 0.812, 0.020), 0.095, 0.006), "liso|7a4a30|0.4|0|0"), (tubo([(0, 0, 0.06), (0, 0, 0.73)], 0.040, 14, 0), FOSCO), (torno([(0, 0.70), (0.20, 0.715), (0.20, 0.725), (0, 0.725)], n=20), FOSCO), (torno([(0, 0), (0.16, 0), (0.15, 0.02), (0.05, 0.06), (0, 0.06)], n=20), FOSCO)]
    for i, a in enumerate((0, 90, 180, 270)):
        co = "liso|%s|0.35|0|0" % ("d0682e" if i % 2 else "2f7f86"); c, s = round(math.cos(math.radians(a))), round(math.sin(math.radians(a))); p = np.array([c, s, 0.0]); ps.append((tubo([p * 0.03 + [0, 0, 0.12], p * 0.42 + [0, 0, 0.13], p * 0.60 + [0, 0, 0.20], p * 0.64 + [0, 0, 0.42]], 0.022, 10, 5), FOSCO))
        sg = torno([(0, 0.415), (0.165, 0.415), (0.180, 0.435), (0.172, 0.452), (0.120, 0.446), (0, 0.440)], n=22); ps.append(((sg[0] + p * 0.64, sg[1]), co)); n = p; t = np.array([-s, c, 0.0]); an = []      # encosto baixo, curvo
        for z, k in ((0.45, 0.165), (0.52, 0.178), (0.60, 0.186), (0.68, 0.182), (0.70, 0.172)): an.append([p * 0.64 + (n * math.cos(q) + t * math.sin(q)) * k + [0, 0, z - 0.02 * abs(q)] for q in np.linspace(-0.85, 0.85, 9)] + [p * 0.64 + (n * math.cos(q) + t * math.sin(q)) * (k + 0.016) + [0, 0, z - 0.02 * abs(q)] for q in np.linspace(0.85, -0.85, 9)])
        ps.append((loft(an, True, (True, True)), co))
    grava("f02_mesa_praca", lotes(ps))


def bandeja():
    C1.cena_nova(); ps = [(alm((0, 0, 0.008), (0.42, 0.31, 0.014), 0.03, 0.005), "liso|a8402e|0.4|0|0"), (tubo([(x, y, 0.016) for x, y in rr(0.415, 0.305, 0.03, 4)], 0.006, 6, 1, True), "liso|a8402e|0.4|0|0"), (bx((0.01, -0.005, 0.0165), (0.36, 0.26, 0.002)), "liso|f3efe4|0.9|0|0"), (torno([(0.034, 0), (0.044, 0.13), (0.046, 0.132), (0.046, 0.140), (0, 0.141)], (0.13, 0.07, 0.018), 16), "liso|f3efe4|0.5|0|0"), (tubo([(0.13, 0.07, 0.15), (0.135, 0.07, 0.23), (0.165, 0.065, 0.255)], 0.0035, 6, 4), "liso|c8483c|0.4|0|0")]
    ps += [(torno([(0.052, 0), (0.060, 0.014), (0.056, 0.022)], (-0.07, -0.03, 0.018), 18), "liso|c98f4a|0.7|0|0"), (torno([(0.060, 0), (0.063, 0.010), (0.058, 0.016)], (-0.07, -0.03, 0.040), 18), "liso|5a3220|0.8|0|0"), (torno([(0.058, 0), (0.060, 0.010), (0.046, 0.032), (0.020, 0.042), (0, 0.043)], (-0.07, -0.03, 0.055), 18), "liso|d49a50|0.6|0|0")]
    ps += [(tubo([(0.06 + 0.012 * (i % 5) + 0.002 * i, -0.085 + 0.010 * (i // 5), 0.022 + 0.008 * (i % 3)), (0.07 + 0.010 * (i % 5), -0.03 + 0.01 * (i // 5), 0.026 + 0.010 * ((i * 7) % 3))], 0.004, 4, 0), "liso|e8c050|0.6|0|0") for i in range(14)]; grava("f02_bandeja", lotes(ps))


def balcao_lanche():
    C1.cena_nova(); W = 2.9; ps = [(alm((0, 0, 0.50), (W, 0.62, 0.92), 0.02, 0.01), "uvn|square_tiles|0.6|e9e2d0|0.6|0"), (bx((0, -0.02, 0.045), (W - 0.04, 0.56, 0.09)), PRETO), (alm((0, -0.03, 0.985), (W + 0.04, 0.74, 0.045), 0.02, 0.012), ACO), (bx((0, -0.316, 0.86), (W, 0.012, 0.10)), "liso|b8432e|0.4|0|0")]
    ps += [(alm((-0.75, 0.0, 1.03), (1.20, 0.52, 0.05), 0.02, 0.01), ACO)] + [(tubo([(x, y, 1.05), (x, y, 1.46)], 0.009, 8, 0), ACO) for x in (-1.33, -0.17) for y in (-0.24, 0.24)] + [(bx((-0.75, -0.245, 1.255), (1.16, 0.006, 0.40)), "vidro|cfe0e424"), (bx((-0.75, 0, 1.465), (1.20, 0.52, 0.010)), "vidro|cfe0e424"), (bx((-0.75, 0, 1.25), (1.14, 0.44, 0.008)), "vidro|cfe0e430")]
    for z in (1.056, 1.256): ps += [(alm((-1.12 + 0.37 * i, 0, z + 0.012), (0.33, 0.40, 0.020), 0.02, 0.006), ACO) for i in range(3)]
    g = np.random.default_rng(4)
    for z in (1.080, 1.280):
        for i in range(3):
            if (i + (z > 1.2)) % 3 == 0: continue
            for q in range(6): x, y = -1.22 + 0.37 * i + 0.095 * (q % 3), -0.09 + 0.17 * (q // 3); ps.append((esfera((x, y, z + 0.022), (0.040, 0.050, 0.026), 10, 6), "liso|%s|0.55|0|0" % ("c98f4a", "b8743a", "d9a860")[(i + q) % 3]))
    ps += [(alm((0.55, 0.05, 1.09), (0.36, 0.32, 0.16), 0.03, 0.02), "liso|c9c4b4|0.4|0|0"), (girar(alm((0.55, -0.07, 1.18), (0.32, 0.16, 0.012), 0.01, 0.004), X, 30, (0.55, -0.07, 1.18)), PRETO), (alm((0.55, 0.14, 1.27), (0.26, 0.05, 0.16), 0.02, 0.012), PRETO)] + [(alm((1.15, 0.02, 1.022 + 0.017 * i), (0.42, 0.31, 0.014), 0.03, 0.005), "liso|a8402e|0.4|0|0") for i in range(7)]; grava("f02_balcao_lanche", lotes(ps))


def fundo_lanche():
    C1.cena_nova(); W = 2.9; ps = [(alm((0, 0.02, 0.45), (W, 0.56, 0.82), 0.01, 0.006), ACO), (alm((0, 0, 0.885), (W, 0.62, 0.04), 0.01, 0.008), ACO), (bx((0, 0.04, 0.03), (W - 0.06, 0.5, 0.06)), PRETO)] + [(bx((-W / 2 + (i + 0.5) * W / 4, -0.268, 0.47), (W / 4 - 0.02, 0.012, 0.72)), "liso|b9bdc0|0.3|0.6|0") for i in range(4)]
    ps += [(alm((-0.95, 0.04, 1.27), (0.72, 0.46, 0.72), 0.03, 0.02), "liso|c23a30|0.35|0|0"), (bx((-0.95, -0.195, 1.42), (0.60, 0.008, 0.26)), "liso|f7e7c0|0.4|0|1.4"), (bx((-0.95, -0.17, 1.02), (0.60, 0.05, 0.14)), PRETO)] + [(tubo([(-1.17 + 0.145 * i, -0.21, 1.24), (-1.17 + 0.145 * i, -0.245, 1.20), (-1.17 + 0.145 * i, -0.245, 1.14)], 0.012, 8, 3), ACO) for i in range(4)]
    ps += [(alm((0.05, 0.04, 1.08), (0.52, 0.40, 0.32), 0.02, 0.012), "liso|2a2c30|0.3|0.2|0"), (bx((-0.03, -0.165, 1.08), (0.32, 0.006, 0.22)), "liso|0b0d10|0.05|0.3|0"), (alm((0.80, 0.04, 1.16), (0.46, 0.42, 0.50), 0.03, 0.02), ACO), (bx((0.80, -0.172, 1.30), (0.30, 0.006, 0.12)), "liso|9ad8e8|0.3|0|0.8"), (alm((0, 0.14, 1.72), (W, 0.28, 0.025), 0.01, 0.005), ACO)]
    ps += [(torno([(0.030, 0), (0.040, 0.10), (0, 0.10)], (-1.30 + 0.095 * i, 0.10, 1.734), 10), "liso|f3efe4|0.6|0|0") for i in range(28) if i % 9 != 5]; grava("f02_fundo_lanche", lotes(ps))


def poltrona():
    C1.cena_nova(); ve = "uvn|velour_velvet|0.5|7e2430|1|0"; bk = girar(alm((0, 0.17, 0.74), (0.50, 0.11, 0.66), 0.05, 0.05, 6, 5), X, -10, (0, 0.17, 0.45)); st = girar(alm((0, -0.06, 0.45), (0.48, 0.44, 0.11), 0.05, 0.05, 6, 5), X, 62, (0, 0.13, 0.45))
    ps = [(bk, ve), (st, ve), (girar(alm((0, 0.235, 0.72), (0.51, 0.02, 0.68), 0.05, 0.008), X, -10, (0, 0.17, 0.45)), PRETO)]
    for s in (-1, 1): ps += [(alm((s * 0.285, 0.05, 0.33), (0.045, 0.34, 0.62), 0.02, 0.012), PRETO), (alm((s * 0.285, 0.00, 0.655), (0.065, 0.42, 0.035), 0.03, 0.014), "uv|dark_wood|0.8|6a4a34|1|0"), (alm((s * 0.285, 0.05, 0.012), (0.07, 0.38, 0.024), 0.01, 0.006), PRETO)]
    grava("f02_poltrona", lotes(ps))


# ------------------------------------------------------------------ átrio
def palmeira(nome, H, n, sem):
    C1.cena_nova(); g = np.random.default_rng(sem); k = 34; pts = [np.array([0.16 * math.sin(t * 1.7) * t, 0.10 * t * t, H * t]) for t in np.linspace(0, 1, k)]; R = [0.150 * (1 - 0.45 * t) + 0.050 * math.exp(-t * 14) + (0.012 if i % 2 else 0) for i, t in enumerate(np.linspace(0, 1, k))]; ps = [(tubo(pts, R, 12, 0), "uvn|bark_brown_02|0.8|8a7258|1|0")]; top = pts[-1]; fo = []
    for i in range(n):
        a = i * 2.399963 + g.uniform(-0.1, 0.1); e = 1.15 - 1.55 * (i / n) + g.uniform(-0.08, 0.08); L = g.uniform(1.75, 2.15) * H / 5.0; d = np.array([math.cos(a), math.sin(a), 0]); lado = np.array([-math.sin(a), math.cos(a), 0]); q = []; m = 14
        for t in np.linspace(0, 1, m): q.append(top + [0, 0, 0.05] + d * L * (t * math.cos(e) + 0.12 * t * t) + np.array([0, 0, L * (t * math.sin(e) - 0.85 * t ** 2.1)]))
        q = np.array(q); fo.append((tubo(q, [0.016, 0.004], 5, 0), 0)); T = np.gradient(q, axis=0)
        for j in range(1, 44):
            t = j / 44; x = t * (m - 1); i0 = min(int(x), m - 2); b = q[i0] + (q[i0 + 1] - q[i0]) * (x - i0); tg = norma(T[i0]); cl = L * 0.27 * math.sin(PI * min(1, 0.12 + t * 0.90)) ** 0.6; up = norma(np.cross(tg, lado)) * (1 if np.cross(tg, lado)[2] > 0 else -1)
            for s in (-1, 1): dr = norma(lado * s * 0.80 + tg * 0.62 - up * 0.30 + np.array([0, 0, -0.10])); w_ = tg * 0.013 * H / 5; p = [b - w_, b + w_, b + dr * cl * 0.55 + w_ * 0.8 + [0, 0, -0.02 * cl], b + dr * cl + [0, 0, -0.16 * cl], b + dr * cl * 0.55 - w_ * 0.8 + [0, 0, -0.02 * cl]]; fo.append((par((np.array(p), [[0, 1, 2, 4], [4, 2, 3]])), 1))
    ps.append((une(*[x for x, _ in fo]), "liso|4d7a38|0.42|0|0")); grava(nome, ps)


def vaso_banco():
    """floreira redonda com banco de ripas em volta, do átrio"""
    C1.cena_nova(); ps = [(torno([(0, 0), (1.18, 0), (1.18, 0.10), (1.26, 0.14), (1.26, 0.62), (1.22, 0.66), (1.10, 0.66), (1.10, 0.56), (0, 0.56)], n=56), "uvn|terrazzo_tiles|1.2|d8cbb2|0.7|0"), (torno([(0, 0.565), (1.10, 0.565)], n=40), "uv|farm_soil|1.0|8a6a4c|1|0"), (torno([(1.262, 0.50), (1.275, 0.50), (1.275, 0.54), (1.262, 0.54)], n=56), LATAO)]
    for j, R in enumerate((1.36, 1.46, 1.56, 1.66)):
        for i in range(6): a0, a1 = TAU * i / 6 + 0.03, TAU * (i + 1) / 6 - 0.03; an = [[[(R + dx) * math.cos(a), (R + dx) * math.sin(a), 0.445 + dz] for dx, dz in ((-0.040, -0.014), (0.040, -0.014), (0.040, 0.010), (0.034, 0.014), (-0.034, 0.014), (-0.040, 0.010))] for a in np.linspace(a0, a1, 12)]; ps.append((loft(an, True, (True, True)), "uv|plywood|1.0|b98a56|1|0"))
    for i in range(12): a = TAU * (i + 0.5) / 12; p = np.array([math.cos(a), math.sin(a), 0]); ps.append((tubo([p * 1.24 + [0, 0, 0.36], p * 1.50 + [0, 0, 0.40], p * 1.68 + [0, 0, 0.415]], 0.016, 8, 3), PRETO)); ps.append((tubo([p * 1.55 + [0, 0, 0.0], p * 1.55 + [0, 0, 0.41]], 0.016, 8, 0), PRETO))
    grava("f02_vaso_banco", lotes(ps))


def lustre():
    """três aros de latão com globos; pendurado pela origem"""
    C1.cena_nova(); ps = [(tubo([(0, 0, 0), (0, 0, -4.3)], 0.022, 10, 0), LATAO), (torno([(0, 0), (0.22, 0), (0.22, -0.03), (0.08, -0.10), (0, -0.10)][::-1], n=24), LATAO)]
    for R, z, n in ((1.55, -2.4, 14), (1.10, -3.2, 10), (0.62, -3.9, 6)):
        ps.append((tubo([(R * math.cos(a), R * math.sin(a), z) for a in np.arange(48) * TAU / 48], 0.022, 10, 1, True), LATAO)); ps += [(tubo([(0, 0, z + 0.55), (R * math.cos(a) * 0.6, R * math.sin(a) * 0.6, z + 0.30), (R * math.cos(a), R * math.sin(a), z)], 0.011, 8, 4), LATAO) for a in np.arange(4) * TAU / 4]
        for i in range(n): a = TAU * i / n; p = np.array([R * math.cos(a), R * math.sin(a), z]); ps.append((torno([(0, 0.0), (0.035, 0.0), (0.045, -0.05), (0, -0.05)][::-1], p, 12), LATAO)); ps.append((esfera(p - [0, 0, 0.155], 0.115, 18, 11), "liso|fff0d2|0.25|0|2.2"))
    grava("f02_lustre", lotes(ps))


def relogio():
    """relógio de quatro faces, sem ponteiros"""
    C1.cena_nova(); ps = [(tubo([(0, 0, 0), (0, 0, -3.0)], 0.028, 12, 0), LATAO), (alm((0, 0, -3.62), (1.16, 1.16, 1.20), 0.08, 0.05), "liso|23272c|0.35|0.3|0"), (alm((0, 0, -3.02), (1.26, 1.26, 0.09), 0.09, 0.03), LATAO), (alm((0, 0, -4.23), (1.26, 1.26, 0.09), 0.09, 0.03), LATAO)]
    for a in (0, 90, 180, 270):
        d = girar(torno([(0, 0), (0.46, 0), (0.46, 0.012), (0, 0.012)], n=40), X, 90); d = (d[0] + [0, -0.585, -3.62], d[1]); ps.append((girar(d, Z, a), "liso|fbf3dc|0.5|0|1.3")); r_ = girar(tubo([(0.47 * math.cos(q), -0.600, -3.62 + 0.47 * math.sin(q)) for q in np.arange(40) * TAU / 40], 0.016, 8, 1, True), Z, a); ps.append((r_, LATAO))
        for i in range(12): q = TAU * i / 12; l = 0.055 if i % 3 else 0.10; c = np.array([0.40 * math.sin(q), -0.602, -3.62 + 0.40 * math.cos(q)]); u = np.array([math.sin(q), 0, math.cos(q)]); ps.append((girar(tubo([c - u * l / 2, c + u * l / 2], 0.008, 6, 0), Z, a), PRETO))
        ps.append((girar(esfera((0, -0.604, -3.62), (0.028, 0.012, 0.028), 14, 8), Z, a), PRETO))
    grava("f02_relogio", lotes(ps))


def quiosque():
    """ilha de atendimento 3,4 x 2,6: crachás na hora"""
    C1.cena_nova(); W, D = 3.4, 2.6; co, ma = "liso|2f7f86|0.35|0|0", "uv|plywood|1.1|c9a26c|1|0"; ps = []
    for c, m in (((0, -D / 2 + 0.24, 0.50), (W, 0.48, 0.90)), ((-W / 2 + 0.24, 0.10, 0.50), (0.48, D - 0.70, 0.90)), ((W / 2 - 0.24, 0.10, 0.50), (0.48, D - 0.70, 0.90)), ((-0.72, D / 2 - 0.24, 0.50), (W - 1.44, 0.48, 0.90))): ps += [(alm(c, m, 0.05, 0.012), co), (alm((c[0], c[1], 0.965), (m[0] + 0.05, m[1] + 0.05, 0.035), 0.06, 0.010), ma), (bx((c[0], c[1], 0.035), (m[0] - 0.05, m[1] - 0.05, 0.07)), PRETO)]
    ps += [(tubo([(sx * (W / 2 - 0.14), sy * (D / 2 - 0.14), 0.95), (sx * (W / 2 - 0.14), sy * (D / 2 - 0.14), 2.62)], 0.032, 12, 0), LATAO) for sx in (-1, 1) for sy in (-1, 1)] + [(alm((0, 0, 2.86), (W + 0.30, D + 0.30, 0.52), 0.30, 0.03, 8), co), (alm((0, 0, 2.61), (W + 0.34, D + 0.34, 0.03), 0.31, 0.01, 8), LATAO), (alm((0, 0, 3.11), (W + 0.34, D + 0.34, 0.03), 0.31, 0.01, 8), LATAO), (alm((0, 0, 2.594), (W - 0.7, D - 0.7, 0.012), 0.10, 0.004, 6), "liso|fff2d8|0.5|0|1.6")]
    g = np.random.default_rng(6)
    for i in range(9):
        x = -1.36 + 0.34 * i; ps.append((bx((x, -D / 2 + 0.16, 1.16), (0.30, 0.012, 0.34)), "liso|e9e2d0|0.6|0|0"))
        for j in range(12): ps.append((bx((x - 0.095 + 0.095 * (j % 3), -D / 2 + 0.150, 1.27 - 0.075 * (j // 3)), (0.078, 0.008, 0.050)), "liso|%s|0.4|0.2|0" % ("c9b886", "d8dade", "f3efe4")[(i + j) % 3])) if g.random() > 0.12 else None
    ps += [(alm((1.30, 0.15, 1.13), (0.34, 0.42, 0.30), 0.03, 0.02), "liso|c9c4b4|0.4|0|0"), (alm((-1.32, 0.2, 1.05), (0.26, 0.34, 0.14), 0.03, 0.02), PRETO)]; grava("f02_quiosque_loja", lotes([p for p in ps if p]))


def totem():
    C1.cena_nova(); ps = [(alm((0, 0, 1.12), (1.02, 0.16, 2.06), 0.05, 0.03), "liso|23272c|0.35|0.3|0"), (alm((0, 0, 0.045), (1.22, 0.42, 0.09), 0.06, 0.02), LATAO), (alm((0, 0, 2.17), (1.06, 0.20, 0.05), 0.05, 0.016), LATAO), (bx((0, -0.082, 1.30), (0.90, 0.006, 1.38)), "liso|efe6cf|0.4|0|0.5"), (bx((0, 0.082, 1.30), (0.90, 0.006, 1.38)), "liso|efe6cf|0.4|0|0.5")]; grava("f02_totem", ps)


def lixeira():
    C1.cena_nova(); ps = []
    for s, c in ((-1, "3f78a8"), (1, "5a9457")): x = s * 0.24; ps += [(alm((x, 0, 0.46), (0.45, 0.42, 0.84), 0.04, 0.015), "liso|8d9296|0.35|0.5|0"), (alm((x, 0, 0.93), (0.45, 0.42, 0.12), 0.05, 0.04), "liso|%s|0.4|0|0" % c), (alm((x, -0.206, 0.76), (0.28, 0.02, 0.15), 0.03, 0.006), "liso|0b0c0e|0.9|0|0"), (bx((x, 0, 0.02), (0.40, 0.36, 0.04)), PRETO)]
    grava("f02_lixeira", lotes(ps))


# ------------------------------------------------------------------ técnica
def armario_disj():
    C1.cena_nova(); cz = "liso|6f7a7c|0.42|0.35|0"; ps = [(alm((0, 0.02, 1.12), (1.02, 0.42, 2.14), 0.015, 0.012), cz), (bx((0, 0.02, 0.03), (0.98, 0.38, 0.06)), PRETO), (alm((0, -0.196, 1.62), (0.90, 0.018, 0.96), 0.015, 0.007), "liso|7f8b8d|0.40|0.35|0"), (alm((0, -0.196, 0.60), (0.90, 0.018, 0.94), 0.015, 0.007), "liso|7f8b8d|0.40|0.35|0"), (alm((0.02, -0.208, 1.44), (0.22, 0.014, 0.46), 0.02, 0.005), PRETO)]
    ps += [(bx((0, -0.207, 0.30 + 0.045 * i), (0.60, 0.010, 0.016)), PRETO) for i in range(8)] + [(alm((-0.24, -0.210, 1.92), (0.24, 0.030, 0.24), 0.02, 0.010), PRETO), (qd((-0.24, -0.2262, 1.92), 0.20, 0.20), "liso|efe8d4|0.4|0|0.3"), (tubo([(-0.24, -0.230, 1.86), (-0.29, -0.230, 1.95)], 0.0035, 5, 0), "liso|c8301e|0.4|0|0"), (torno([(0, 0), (0.022, 0), (0.022, 0.03), (0, 0.03)], n=12), FOSCO)]
    ps[-1] = ((girar(ps[-1][0], X, 90)[0] + [0.36, -0.205, 1.20], ps[-1][0][1]), FOSCO); ps += [(bx((-0.20 + 0.0, -0.207, 0.98), (0.30, 0.006, 0.16)), "liso|e0b030|0.5|0|0")]; grava("f02_armario_disj", lotes(ps))


def alavanca():
    """gira em X pela origem"""
    C1.cena_nova(); ve = "liso|c8301e|0.32|0|0"; ps = [(girar(torno([(0, -0.05), (0.040, -0.05), (0.040, 0.05), (0, 0.05)], n=20), Y, 90), ACO), (alm((-0.04, -0.13, 0), (0.016, 0.28, 0.034), 0.004, 0.003), ACO), (alm((0.04, -0.13, 0), (0.016, 0.28, 0.034), 0.004, 0.003), ACO), (tubo([(-0.085, -0.27, 0), (0.085, -0.27, 0)], [0.018, 0.024, 0.024, 0.018], 14, 4), ve), (esfera((-0.087, -0.27, 0), 0.020, 12, 8), ve), (esfera((0.087, -0.27, 0), 0.020, 12, 8), ve)]; grava("f02_alavanca", ps)


def corneta():
    C1.cena_nova(); ps = [(girar(loft([[np.array([r_ * 1.45 * math.cos(a), r_ * math.sin(a), z]) for a in np.arange(28) * TAU / 28] for r_, z in ((0.045, 0.0), (0.050, 0.10), (0.085, 0.22), (0.150, 0.33), (0.205, 0.38), (0.212, 0.385), (0.200, 0.376), (0.145, 0.32), (0.078, 0.20), (0.030, 0.08))], True, (True, True)), X, 90), "liso|c9c8bf|0.4|0.2|0"), (girar(torno([(0, -0.16), (0.075, -0.16), (0.085, -0.13), (0.085, -0.02), (0.05, 0.02), (0, 0.02)], n=24), X, 90), FOSCO), (tubo([(0, 0.09, -0.02), (0, 0.10, -0.16), (0, 0.24, -0.20)], 0.014, 8, 4), FOSCO)]; grava("f02_corneta_parede", ps)


def crt():
    """monitor/TV de tubo 0,62 x 0,52 x 0,48; a imagem entra num quad de 0,50 x 0,375 em y = -0,232"""
    C1.cena_nova(); cz = "liso|2b2d31|0.38|0.1|0"; an = [[[x, y, z + 0.26] for x, z in rr(w, h, 0.035, 4)] for y, w, h in ((0.24, 0.30, 0.26), (0.20, 0.34, 0.30), (0.02, 0.50, 0.42), (-0.10, 0.60, 0.50), (-0.13, 0.62, 0.52), (-0.225, 0.62, 0.52), (-0.24, 0.60, 0.50), (-0.24, 0.53, 0.405), (-0.226, 0.50, 0.375))]; an = [[[p[0], p[1], p[2] + (0.012 if i >= 7 else 0)] for p in a] for i, a in enumerate(an)]
    v, f = loft(an, True, (True, False)); ps = [((v, [q[::-1] for q in f]), cz), (qd((0, -0.2245, 0.272), 0.506, 0.381), "liso|06080a|0.06|0.1|0"), (bx((0.20, -0.243, 0.035), (0.06, 0.008, 0.016)), ACO)] + [(bx((-0.22 + 0.035 * i, -0.243, 0.035), (0.020, 0.008, 0.012)), ACO) for i in range(4)]; grava("f02_crt", ps)


def caixa_tur():
    C1.cena_nova(); pa = "uvn|rough_linen|0.9|b98f5c|0.4|0"; ps = [(alm((0, 0, 0.22), (0.60, 0.46, 0.44), 0.008, 0.005, 2, 2), pa), (bx((0, 0, 0.4405), (0.602, 0.055, 0.003)), "liso|d9b98a|0.25|0|0"), (bx((0.3005, 0, 0.36), (0.002, 0.055, 0.16)), "liso|d9b98a|0.25|0|0"), (bx((-0.3005, 0, 0.36), (0.002, 0.055, 0.16)), "liso|d9b98a|0.25|0|0"), (qd((0.12, -0.2312, 0.16), 0.20, 0.12), "liso|efe8d8|0.8|0|0"), (qd((-0.16, -0.2312, 0.30), 0.18, 0.10), "liso|a83a2e|0.7|0|0")]; grava("f02_caixa_tur", ps)


def brinquedos():
    """prateleira de brinquedo solto: robôs, blocos, bolas, carrinhos"""
    C1.cena_nova(); g = np.random.default_rng(31); W, D, H = 1.6, 0.42, 1.90; ma = "uv|plywood|1.1|e6c492|1|0"; ps = [(bx((0, D / 2 - 0.01, H / 2), (W, 0.018, H)), "liso|f0d9a0|0.6|0|0")] + [(bx((s * W / 2, 0, H / 2), (0.03, D, H)), ma) for s in (-1, 1)]; zs = [0.10, 0.52, 0.94, 1.36, 1.88]; ps += [(alm((0, 0, z), (W, D, 0.028), 0.006, 0.005), ma) for z in zs]
    for z in zs[:4]:
        x = -W / 2 + 0.14
        while x < W / 2 - 0.12:
            k = int(g.integers(0, 5)); c = "liso|%s|0.35|0|0" % CORES[g.integers(0, 8)]; c2 = "liso|%s|0.35|0|0" % CORES[g.integers(0, 8)]; b = z + 0.014
            if k == 0: ps += [(bx((x, -0.02, b + 0.12), (0.12, 0.08, 0.12)), c), (bx((x, -0.02, b + 0.225), (0.08, 0.07, 0.07)), c2), (bx((x - 0.03, -0.02, b + 0.03), (0.04, 0.07, 0.06)), c2), (bx((x + 0.03, -0.02, b + 0.03), (0.04, 0.07, 0.06)), c2), (bx((x - 0.078, -0.02, b + 0.12), (0.03, 0.05, 0.10)), c2), (bx((x + 0.078, -0.02, b + 0.12), (0.03, 0.05, 0.10)), c2), (bx((x, -0.056, b + 0.232), (0.05, 0.004, 0.014)), "liso|f6f0dc|0.3|0|0.4"), (tubo([(x, -0.02, b + 0.26), (x, -0.02, b + 0.30)], 0.004, 5, 0), ACO)]; x += 0.24
            elif k == 1: r = g.uniform(0.07, 0.11); ps += [(esfera((x, 0, b + r), r, 16, 10), c), (torno([(r * 1.003, -0.012), (r * 1.003, 0.012)], (x, 0, b + r), 20), BRANCO)]; x += 2 * r + 0.06
            elif k == 2:
                for q in range(5): ps.append((bx((x + g.uniform(-0.05, 0.05), g.uniform(-0.05, 0.05), b + 0.032 + 0.064 * (q // 2)), (0.062, 0.062, 0.062)), "liso|%s|0.4|0|0" % CORES[g.integers(0, 8)]))
                x += 0.24
            elif k == 3: ps += [(alm((x, 0, b + 0.055), (0.20, 0.09, 0.05), 0.03, 0.015), c), (alm((x - 0.01, 0, b + 0.095), (0.11, 0.078, 0.045), 0.03, 0.016), c2)] + [((girar(torno([(0, -0.012), (0.026, -0.012), (0.026, 0.012), (0, 0.012)], n=12), X, 90)[0] + [x + sx * 0.062, sy * 0.046, b + 0.026], torno([(0, -0.012), (0.026, -0.012), (0.026, 0.012), (0, 0.012)], n=12)[1]), PRETO) for sx in (-1, 1) for sy in (-1, 1)]; x += 0.27
            else:
                for q in range(5): ps.append((torno([(0.075 - 0.012 * q, 0), (0.075 - 0.012 * q, 0.026), (0, 0.026)], (x, 0, b + 0.028 * q), 18), "liso|%s|0.35|0|0" % CORES[(q + int(x * 9)) % 8]))
                ps.append((esfera((x, 0, b + 0.158), 0.022, 12, 8), c2)); x += 0.20
    grava("f02_prat_brinquedo", lotes(ps))


TODOS2 = dict(gond_m1=lambda: gondola("f02_gondola_m1", "m", 1), gond_m2=lambda: gondola("f02_gondola_m2", "m", 2), gond_m3=lambda: gondola("f02_gondola_m3", "m", 5), gond_f=lambda: gondola("f02_gondola_f1", "f", 3), gond_f2=lambda: gondola("f02_gondola_f2", "f", 9), gond_b=lambda: gondola("f02_gondola_b", "b", 4), caixa=caixa_mercado, carrinho=carrinho,
    arara_1=lambda: arara("f02_arara_1", 2, ["d9d2c0", "33506e", "7a2c2c", "c8963a"], (0.60, 0.72)), arara_2=lambda: arara("f02_arara_2", 5, ["5a7a5e", "23262c", "e4ddcc", "a8322e"], (0.85, 1.12)), arara_3=lambda: arara("f02_arara_3", 9, ["8a5c9c", "d9a0a8", "4a6f92", "e6dfd0"], (0.62, 1.05)), arara_r=arara_redonda, mesa_roupa=mesa_roupa, cabide=cabide_vazio,
    cama_1=lambda: cama("f02_cama_casal", 1.58, "5c6f7a", "7f94a0", "f3eee2"), cama_2=lambda: cama("f02_cama_loja_2", 1.58, "7a4a3a", "b9835a", "f3eee2"), cama_3=lambda: cama("f02_cama_loja_3", 1.38, "5f7a5e", "a9b88e", "f3eee2"), cama_s=lambda: cama("f02_cama_solteiro", 0.92, "8a6a78", "c79aa4", "f3eee2"), cama_casa=lambda: cama("f02_cama_oribela", 1.38, "b9683a", "d98a4a", "f6edda", "uv|plywood|0.9|c08a54|1|0"),
    roupeiro=lambda: movel("f02_roupeiro", 2.20, 0.58, 2.15, 4, 0), roupeiro_2=lambda: movel("f02_roupeiro_2", 1.60, 0.56, 2.05, 3, 2, "uv|plywood|1.0|e0c8a0|1|0"), comoda=lambda: movel("f02_comoda", 1.15, 0.46, 0.88, 0, 4), criado=lambda: movel("f02_criado", 0.46, 0.40, 0.55, 0, 2), abajur=abajur, provador=provador,
    mesa_praca=mesa_praca, bandeja=bandeja, balcao=balcao_lanche, fundo=fundo_lanche, poltrona=poltrona, palmeira_1=lambda: palmeira("f02_palmeira_1", 5.2, 17, 3), palmeira_2=lambda: palmeira("f02_palmeira_2", 3.8, 14, 8), vaso=vaso_banco, lustre=lustre, relogio=relogio, quiosque=quiosque, totem=totem, lixeira=lixeira,
    armario=armario_disj, alavanca=alavanca, corneta=corneta, crt=crt, caixa_tur=caixa_tur, brinquedos=brinquedos)
if __name__ == "__main__":
    import traceback
    for n in ([x for x in sys.argv[sys.argv.index("--") + 1:]] if "--" in sys.argv else []) or list(TODOS2):
        try: TODOS2[n]()
        except Exception: traceback.print_exc(); print("[cri4] FALHOU", n, flush=True)
