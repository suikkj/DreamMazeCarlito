# -*- coding: utf-8 -*-
"""Ginasio (andar 12), segunda leva: vestiario e deposito.   Saida: assets/fita02/mod/f02_*.glb
  blender -b --factory-startup --python tools/fita02/blender/modQ_ginasio.py -- [espaldar plinto bolas barreira armario banco trofeus tatico bebedouro corda]
Frente das pecas = -Y (vira +Z no Godot); origem no meio da base."""
import os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from modP_conjunto import *

MDC = "uvn|plywood|0.9|b88650|0.6|0"; ACO = "liso|a8aeb2|0.30|0.75|0"; AZV = "liso|3d6486|0.45|0.25|0"; COURO = "uvn|velour_velvet|0.3|6a3a22|0.4|0"; BORRA = "liso|18191b|0.8|0|0"; OUR = "liso|c79a3a|0.24|0.8|0"


def espaldar():
    novo(); W, H = 1.0, 2.6; ps = [(alm((s * (W / 2 - 0.02), -0.06, H / 2), (0.045, 0.13, H), 0.010, 0.008), MDC) for s in (-1, 1)] + [(tubo([(-W / 2 + 0.02, -0.075, 0.18 + i * 0.165), (W / 2 - 0.02, -0.075, 0.18 + i * 0.165)], 0.0185, 12, 0), MDC) for i in range(14)] + [(tubo([(-W / 2 + 0.02, -0.135, H - 0.10), (W / 2 - 0.02, -0.135, H - 0.10)], 0.0185, 12, 0), MDC)]
    ps += [(bx((s * (W / 2 - 0.02), -0.004, z), (0.10, 0.010, 0.06)), ACO) for s in (-1, 1) for z in (0.35, 1.3, 2.3)]; grava("f02_espaldar", lotes(ps))


def plinto():
    novo(); ps = []; n = 5
    for i in range(n):
        z = 0.06 + i * 0.185; t0, t1 = 1 - 0.055 * i, 1 - 0.055 * (i + 0.94); a = lambda t: [(sx * 0.72 * (0.55 + 0.45 * t), sy * 0.36 * t) for sx, sy in ((-1, -1), (1, -1), (1, 1), (-1, 1))]; ps.append((loft([[(x, y, zz) for x, y in a(t)] for zz, t in ((z, t0), (z + 0.172, t1))], True, (True, True)), MDC))
        ps += [(alm((0, s * (0.36 * (t0 + t1) / 2 + 0.002), z + 0.090), (0.22, 0.012, 0.055), 0.02, 0.004), BORRA) for s in (-1, 1)]
    ps += [(alm((0, 0, 0.06 + n * 0.185 + 0.035), (1.24, 0.56, 0.10), 0.05, 0.04, 6, 5), COURO)] + [(alm((sx * 0.62, sy * 0.28, 0.03), (0.10, 0.08, 0.06), 0.01, 0.01), BORRA) for sx in (-1, 1) for sy in (-1, 1)]; grava("f02_plinto", lotes(ps))


def bola(c, r, tipo, g):
    cor = {"b": "c4662c", "v": "ece6d6", "h": "b8382e", "f": "e8e8e4"}[tipo]; ps = [(esfera(c, r, 22, 14), "uvn|velour_velvet|0.12|%s|0.35|0" % cor)]; R_ = lambda pts: [np.array(c) + p for p in pts]; k = r * 1.004; ax = g.uniform(0, TAU, 2); M = lambda p: np.array([p[0] * math.cos(ax[0]) - p[1] * math.sin(ax[0]), (p[0] * math.sin(ax[0]) + p[1] * math.cos(ax[0])) * math.cos(ax[1]) - p[2] * math.sin(ax[1]), (p[0] * math.sin(ax[0]) + p[1] * math.cos(ax[0])) * math.sin(ax[1]) + p[2] * math.cos(ax[1])])
    a = np.arange(28) * TAU / 28
    for f in ((lambda t: (k * math.cos(t), k * math.sin(t), 0)), (lambda t: (k * math.cos(t), 0, k * math.sin(t))), (lambda t: (k * 0.72 * math.cos(t), k * 0.694, k * 0.72 * math.sin(t))), (lambda t: (k * 0.72 * math.cos(t), -k * 0.694, k * 0.72 * math.sin(t)))): ps.append((tubo([np.array(c) + M(f(t)) for t in a], r * 0.018, 4, 1, True), "liso|1a1210|0.8|0|0"))
    return ps


def bolas():
    novo(); g = np.random.default_rng(4); W, D = 1.10, 0.52; ps = [(tubo([(sx * W / 2, sy * D / 2, 0.09), (sx * W / 2, sy * D / 2, 1.02)], 0.014, 8, 0), ACO) for sx in (-1, 1) for sy in (-1, 1)]
    for z in (0.22, 0.60, 1.0): ps += [(tubo([(-W / 2, s * D / 2, z), (W / 2, s * D / 2, z)], 0.011, 7, 0), ACO) for s in (-1, 1)] + [(tubo([(s * W / 2, -D / 2, z), (s * W / 2, D / 2, z)], 0.011, 7, 0), ACO) for s in (-1, 1)]
    for z in (0.20, 0.58): ps += [(tubo([(-W / 2, s * 0.085, z - 0.03), (W / 2, s * 0.085, z - 0.03)], 0.008, 6, 0), ACO) for s in (-1, 1)]
    for sx in (-1, 1):
        for sy in (-1, 1): vf = torno([(0, -0.012), (0.045, -0.012), (0.045, 0.012), (0, 0.012)], (0, 0, 0), 16); ps.append(((girar(vf, Y, 90)[0] + np.array([sx * W / 2, sy * D / 2, 0.045]), vf[1]), BORRA))
    for l, z in enumerate((0.19, 0.57)):
        for i in range(4): ps += bola((-0.40 + i * 0.262, g.normal(0, 0.015), z + 0.118), 0.120, "bvhb"[(i + l) % 4], g)
    for i in range(3): ps += bola((-0.27 + i * 0.262, 0.02, 0.81), 0.120, "vbh"[i], g)
    grava("f02_carrinho_bolas", lotes(ps))


def barreira():
    novo(); ps = [(tubo([(s * 0.50, 0.34, 0.02), (s * 0.50, -0.30, 0.02)], 0.015, 8, 0), ACO) for s in (-1, 1)] + [(tubo([(s * 0.50, 0.30, 0.02), (s * 0.50, 0.30, 0.88)], 0.013, 8, 0), ACO) for s in (-1, 1)]
    for i in range(8): ps.append((bx((-0.525 + i * 0.15, 0.285, 0.90), (0.15, 0.022, 0.08)), "liso|%s|0.5|0|0" % ("f2ece0" if i % 2 else "c23a2e")))
    grava("f02_barreira", lotes(ps))


def camisa_cab(x, y, z, cor, num, g, k=1.0):
    """camisa de time num cabide: frente achatada com dobras; o numero vai por placa no jogo"""
    c = "uvn|cotton_jersey|0.4|%s|0.9|0" % cor; f = g.uniform(0, 6); ps = []; prof = 0.045
    def lin(z0, w, d): return [(x + w * math.cos(t), y + d * math.sin(t) + 0.010 * math.sin(6 * t + f + z0 * 14), z + z0) for t in np.arange(26) * TAU / 26]
    ps.append((par(loft([lin(q, w * k, d) for q, w, d in ((0.0, 0.055, 0.05), (-0.03, 0.15, 0.055), (-0.07, 0.205, 0.055), (-0.20, 0.20, 0.050), (-0.42, 0.205, 0.045), (-0.62, 0.215, 0.050))], True)), c))
    for s in (-1, 1): p0, p1 = np.array([x + s * 0.175 * k, y, z - 0.055]), np.array([x + s * 0.285 * k, y - 0.01, z - 0.235]); d = p1 - p0; n = np.cross(d, [0, 1, 0]); n = n / np.linalg.norm(n); ps.append((par(loft([[p0 + d * t + n * 0.075 * w * math.cos(a) + np.array([0, 0.040 * math.sin(a), 0]) for a in np.arange(14) * TAU / 14] for t, w in ((0, 1.0), (0.5, 0.95), (1, 1.0))], True)), c))
    ps += [(tubo([(x - 0.17 * k, y, z - 0.045), (x, y, z + 0.015), (x + 0.17 * k, y, z - 0.045)], 0.007, 6, 0), MDC), (tubo([(x, y, z + 0.015), (x, y, z + 0.07), (x + 0.025, y, z + 0.085), (x + 0.03, y, z + 0.065)], 0.0028, 5, 3), ACO)]; return ps


def armario():
    """modulo de 4 vaos abertos: camisas penduradas, prateleira, tenis; o quinto vao (n=2) esta vazio e limpo"""
    CORES = ("7c8f52", "caa23c", "8fb0cf", "8a5a34")
    for n in (1, 2):
        novo(); g = np.random.default_rng(70 + n); k = 4 if n == 1 else 1; L = 0.62; W = L * k; H, D = 2.05, 0.52; ps = [(bx((0, D / 2 - 0.01, H / 2), (W, 0.015, H)), AZV), (alm((0, 0, H + 0.02), (W + 0.04, D + 0.04, 0.045), 0.012, 0.010), AZV), (alm((0, 0, 0.05), (W, D, 0.10), 0.01, 0.006), AZV), (alm((0, -0.10, 0.46), (W, D + 0.20, 0.045), 0.012, 0.010), MDC)] + [(bx((-W / 2 + L * i, 0, H / 2), (0.022, D, H)), AZV) for i in range(k + 1)]
        for i in range(k):
            x = -W / 2 + L * (i + 0.5); ps += [(bx((x, 0, 1.74), (L - 0.02, D - 0.03, 0.018)), AZV), (tubo([(x - L / 2 + 0.02, 0, 1.68), (x + L / 2 - 0.02, 0, 1.68)], 0.010, 7, 0), ACO)]
            if n == 1:
                ps += camisa_cab(x + g.uniform(-0.03, 0.03), 0.0, 1.60, CORES[i], 0, g, 0.94) + [(alm((x - 0.08, -0.06, 1.80), (0.26, 0.24, 0.08), 0.03, 0.03), "uvn|terry_cloth|0.4|%s|1|0" % ("e8e0d0", "d8c0a8", "c8d0d8", "e0d0b0")[i])]
                for s in (-1, 1): ps += [(esfera((x + s * 0.075, -0.12, 0.525), (0.043, 0.125, 0.042), 14, 8), "liso|%s|0.5|0|0" % ("3a3026", "b08a34", "2a3440", "4a2a1c")[i]), (alm((x + s * 0.075, -0.12, 0.490), (0.090, 0.260, 0.020), 0.03, 0.006), "liso|d8d0c0|0.7|0|0")]
        grava("f02_armario_vest_%d" % n, lotes(ps))


def banco():
    novo(); W = 2.4; ps = [(alm((0, -0.10 + i * 0.10, 0.45), (W, 0.082, 0.030), 0.010, 0.010), MDC) for i in range(3)] + [(tubo([(x, -0.15, 0.0), (x, -0.13, 0.43), (x, 0.13, 0.43), (x, 0.15, 0.0)], 0.018, 8, 0), ACO) for x in (-1.0, 0.0, 1.0)]
    ps += [(alm((0.70, 0.0, 0.485), (0.42, 0.26, 0.04), 0.03, 0.018), "uvn|terry_cloth|0.4|e8dccb|1|0"), (torno([(0, 0), (0.034, 0), (0.036, 0.02), (0.036, 0.15), (0.018, 0.185), (0.018, 0.205), (0, 0.205)], (-0.55, 0.02, 0.465), 18), "liso|5a9ac0|0.2|0|0"), (torno([(0.0, 0), (0.021, 0), (0.021, 0.028), (0, 0.030)], (-0.55, 0.02, 0.668), 14), "liso|d8402e|0.4|0|0")]; grava("f02_banco_vest", lotes(ps))


def trofeus():
    novo(); W, D, H = 1.9, 0.44, 2.0; ps = [(alm((0, 0, 0.22), (W, D, 0.44), 0.015, 0.012), MDC), (alm((0, 0, H + 0.02), (W + 0.06, D + 0.05, 0.06), 0.015, 0.012), MDC), (bx((0, D / 2 - 0.01, 1.22), (W - 0.04, 0.012, 1.56)), "liso|3a2418|0.7|0|0")] + [(alm((s * (W / 2 - 0.02), 0, 1.22), (0.04, D, 1.56), 0.006, 0.005), MDC) for s in (-1, 1)] + [(bx((0, 0, z), (W - 0.08, D - 0.06, 0.010)), "vidro|cfe4e030") for z in (0.94, 1.46)] + [(bx((0, -D / 2 + 0.008, 1.22), (W - 0.06, 0.006, 1.54)), "vidro|dcecea14"), (tubo([(-W / 2 + 0.05, -0.12, 1.965), (W / 2 - 0.05, -0.12, 1.965)], 0.010, 8, 0), "liso|ffe8c0|0.4|0|3.0")]
    def taca(x, z, k, alca=True, m=OUR):
        o = [(alm((x, 0.02, z + 0.030 * k), (0.12 * k, 0.12 * k, 0.06 * k), 0.008, 0.006), "liso|1a1512|0.3|0|0"), (torno([(0, 0.06), (0.042, 0.06), (0.036, 0.075), (0.012, 0.095), (0.010, 0.15), (0.020, 0.165), (0.012, 0.18), (0.045, 0.215), (0.066, 0.27), (0.070, 0.345), (0.064, 0.345), (0.060, 0.27), (0.036, 0.222), (0, 0.215)], (0, 0, 0), 26), m)]; vf = o[-1][0]; o[-1] = ((vf[0] * k + np.array([x, 0.02, z]), vf[1]), m)
        if alca: o += [(tubo([(x + s * 0.066 * k, 0.02, z + 0.325 * k), (x + s * 0.112 * k, 0.02, z + 0.315 * k), (x + s * 0.105 * k, 0.02, z + 0.255 * k), (x + s * 0.050 * k, 0.02, z + 0.232 * k)], 0.006 * k, 6, 4), m) for s in (-1, 1)]
        return o
    PRA = "liso|c4c8cc|0.22|0.8|0"; BRO = "liso|a8642c|0.3|0.7|0"
    for x, z, k, a, m in ((-0.70, 0.445, 1.15, True, OUR), (-0.28, 0.445, 0.95, False, PRA), (0.12, 0.445, 1.2, True, OUR), (0.62, 0.445, 0.9, True, BRO), (-0.60, 0.945, 1.0, True, PRA), (-0.05, 0.945, 1.25, True, OUR), (0.55, 0.945, 1.0, False, OUR), (-0.35, 1.465, 0.9, True, BRO), (0.30, 1.465, 1.05, True, OUR)): ps += taca(x, z, k, a, m)
    grava("f02_trofeus", lotes(ps))


def tatico():
    novo(); W, H = 1.8, 1.15; ps = [(bx((0, 0, 1.30), (W, 0.022, H)), "liso|22382f|0.85|0|0")] + [(alm((s * W / 2, 0, 1.30), (0.05, 0.045, H + 0.05), 0.008, 0.006), MDC) for s in (-1, 1)] + [(alm((0, 0, 1.30 + s * H / 2), (W + 0.05, 0.045, 0.05), 0.008, 0.006), MDC) for s in (-1, 1)] + [(alm((0, -0.05, 0.705), (W * 0.8, 0.09, 0.018), 0.008, 0.005), MDC)]
    for s in (-1, 1): ps += [(tubo([(s * (W / 2 + 0.03), 0, 0.10), (s * (W / 2 + 0.03), 0, 1.90)], 0.016, 8, 0), ACO), (tubo([(s * (W / 2 + 0.03), -0.32, 0.07), (s * (W / 2 + 0.03), 0, 0.12), (s * (W / 2 + 0.03), 0.32, 0.07)], 0.016, 8, 0), ACO)] + [(esfera((s * (W / 2 + 0.03), y, 0.035), 0.035, 12, 8), BORRA) for y in (-0.32, 0.32)]
    ps += [(tubo([(-0.5 + i * 0.11, -0.055, 0.722), (-0.43 + i * 0.11, -0.05, 0.722)], 0.006, 6, 0), "liso|%s|0.95|0|0" % c) for i, c in enumerate(("f4f0e4", "e8b0a8", "f0e0a0"))] + [(alm((0.45, -0.055, 0.735), (0.13, 0.045, 0.035), 0.006, 0.005), "liso|5a4030|0.9|0|0")]; grava("f02_quadro_tatico", lotes(ps))


def bebedouro():
    novo(); ps = [(alm((0, 0, 0.48), (1.10, 0.42, 0.80), 0.02, 0.014), ACO), (alm((0, 0, 0.90), (1.16, 0.46, 0.05), 0.02, 0.016), ACO), (alm((0, -0.02, 0.918), (1.02, 0.32, 0.03), 0.04, 0.010), "liso|6a7074|0.35|0.7|0"), (alm((0, 0.20, 1.02), (1.16, 0.06, 0.22), 0.015, 0.012), ACO), (alm((0, 0, 0.04), (1.0, 0.34, 0.08), 0.01, 0.006), BORRA)]
    for x in (-0.33, 0.0, 0.33): ps += [(tubo([(x, 0.17, 1.03), (x, 0.06, 1.05), (x, -0.01, 1.035), (x, -0.03, 1.00)], 0.0095, 8, 5), CROMO), (torno([(0, 0), (0.020, 0), (0.020, 0.010), (0, 0.012)], (x, 0.06, 1.062), 14), CROMO)]
    ps += [(tubo([(0.0, -0.03, 0.99), (0.0, -0.032, 0.935)], 0.0035, 5, 0), "liso|a8d4e8|0.05|0|0.2")]; grava("f02_bebedouro", lotes(ps))


def corda():
    novo(); n = 60; ps = []
    for k in range(3): ps.append((tubo([(0.014 * math.cos(i * 0.55 + k * TAU / 3) * (1.6 if abs(i - 4) < 3 else 1), 0.014 * math.sin(i * 0.55 + k * TAU / 3) * (1.6 if abs(i - 4) < 3 else 1), i * 0.105) for i in range(n)], 0.0125, 6, 2), "liso|b89a68|0.95|0|0"))
    ps += [(torno([(0, 0), (0.05, 0), (0.06, 0.03), (0.05, 0.10), (0, 0.12)], (0, 0, -0.06), 16), COURO)]; grava("f02_corda_subir", lotes(ps))


GQ = dict(espaldar=espaldar, plinto=plinto, bolas=bolas, barreira=barreira, armario=armario, banco=banco, trofeus=trofeus, tatico=tatico, bebedouro=bebedouro, corda=corda)
if __name__ == "__main__":
    import traceback
    for n in ([x for x in sys.argv[sys.argv.index("--") + 1:]] if "--" in sys.argv else []) or list(GQ):
        try: GQ[n]()
        except Exception: traceback.print_exc(); print("[cri4] FALHOU", n, flush=True)
