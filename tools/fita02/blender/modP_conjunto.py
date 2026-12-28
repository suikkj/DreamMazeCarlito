# -*- coding: utf-8 -*-
"""Conjunto habitacional (andar 13): fachada, corredor, a cozinha da mae, a padaria e o correio.   Saida: assets/fita02/mod/f02_*.glb
  blender -b --factory-startup --python tools/fita02/blender/modP_conjunto.py -- [cobogo janelas varandas porta cozinha costura luz pao doce padaria elevador gaiola triagem]
Frente das pecas = -Y (vira +Z no Godot); origem no meio da base, face da parede em y = 0."""
import os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from modM_vila import *

CAL = "uvn|painted_plaster_wall|0.6|e8dcc0|0.6|0"; CONC = "uvn|concrete_wall_006|1.2|cfc4ac|0.9|0"; AZ = "liso|5f93a2|0.42|0.2|0"; ALU = "liso|d9d6cc|0.38|0.25|0"; ESM = "liso|f1ece0|0.22|0|0"; CROMO = "liso|c8ccd0|0.18|0.85|0"
ESC = "liso|1b252a|0.07|0.35|0"; PT = "liso|141416|0.5|0|0"; LAT = "liso|c89a48|0.30|0.75|0"; BARRO = "uvn|terracotta_floor_tiles|0.9|c8754a|0.5|0"; PALHA = "uvn|rough_linen|0.22|c89a58|1|0"; MADC = "uvn|plywood|0.9|b07a48|0.6|0"
PANO_ = ("d86a5a", "f0e8d8", "4a7aa8", "e0b850", "6a9a6a", "c86a94", "f2f0ea")


def arco_n(cx, cz, a0, r, e, prof, n=8):
    """nervura em quarto de circulo, atravessando a espessura"""
    s = [[(cx + k * math.cos(t), y, cz + k * math.sin(t)) for k, y in ((r - e / 2, -prof / 2), (r + e / 2, -prof / 2), (r + e / 2, prof / 2), (r - e / 2, prof / 2))] for t in np.linspace(a0, a0 + PI / 2, n + 1)]
    return loft(s, True, (True, True))


def cobogo():
    """1,00 x 1,00 m: 5 x 5 blocos com flor de quatro petalas. Frente e fundo iguais."""
    novo(); ps = []; L = 0.2; p = 0.11
    for i in range(6): ps += [(bx((-0.5 + i * L, 0, 0.5), (0.020, p, 1.0)), CAL), (bx((0, 0, i * L), (1.0, p, 0.020)), CAL)]
    for i in range(5):
        for j in range(5):
            x, z = -0.5 + i * L, j * L
            for cx, cz, a in ((x, z, 0), (x + L, z, PI / 2), (x + L, z + L, PI), (x, z + L, PI * 1.5)): ps.append((arco_n(cx, cz, a, 0.092, 0.015, p * 0.86), CAL))
    grava("f02_cobogo", lotes(ps))


def cortina_(x0, x1, z0, z1, y, cor, g, k=0.012):
    n = max(6, int(abs(x1 - x0) / 0.035)); f = g.uniform(0, 6); a = [[(x0 + (x1 - x0) * i / n, y - k * math.sin(i * 1.55 + f) * (0.6 + 0.4 * (z1 - z) / (z1 - z0)), z) for i in range(n + 1)] for z in (z0, (z0 + z1) / 2, z1)]
    return par(loft(a, False)), "liso|%s|0.9|0|0" % cor


def folhas_(c, r, n, g, cor=("3d6a34", "5a8a3c", "2f5a34")):
    ps = []
    for i in range(n):
        a, e = g.uniform(0, TAU), g.uniform(0.1, 1.2); d = np.array([math.cos(a) * math.cos(e), math.sin(a) * math.cos(e), math.sin(e)]); p = np.array(c) + d * r * g.uniform(0.3, 1.0); s = np.cross(d, [0, 0, 1.0]); s = s / (np.linalg.norm(s) + 1e-6) * r * 0.20; t = d * r * 0.42
        ps.append((par((np.array([p - t * 0.5, p + s, p + t, p - s]), [[0, 1, 2, 3]])), "liso|%s|0.6|0|0" % cor[i % 3]))
    return ps


def janelas():
    """vao 1,60 x 1,25 colado na parede cheia"""
    for n in (1, 2, 3, 4):
        novo(); g = np.random.default_rng(20 + n); w, h = 1.6, 1.25; ps = [(bx((0, -0.006, h / 2), (w, 0.012, h)), ESC)]
        ps += [(alm((s * (w / 2 + 0.01), -0.045, h / 2), (0.07, 0.09, h + 0.08), 0.01, 0.008), ALU) for s in (-1, 1)] + [(alm((0, -0.045, q), (w + 0.09, 0.09, 0.07), 0.01, 0.008), ALU) for q in (0.0, h)] + [(bx((x, -0.045, h / 2), (0.042, 0.055, h)), ALU) for x in (-0.02, 0.022)] + [(bx((0.4, -0.05, h * 0.5), (0.8, 0.03, 0.035)), ALU)]
        ps += [(alm((0, -0.085, -0.055), (w + 0.26, 0.21, 0.065), 0.02, 0.012), CONC)]
        if n == 1:
            ps += [cortina_(-0.78, -0.40, 0.04, h - 0.04, -0.022, "e8d8b8", g), cortina_(0.46, 0.78, 0.04, h - 0.04, -0.022, "e8d8b8", g)]
            for x in (-0.45, 0.1, 0.5): ps += [(torno([(0, 0), (0.055, 0), (0.075, 0.12), (0.085, 0.12), (0.085, 0.14), (0, 0.14)], (x, -0.115, -0.022), 14), BARRO)] + folhas_((x, -0.115, 0.14), 0.16, 26, g)
        elif n == 2:                                                           # persiana de enrolar descida ate a metade
            ps += [(alm((0, -0.06, h + 0.11), (w + 0.10, 0.17, 0.20), 0.02, 0.012), CAL)] + [(bx((0, -0.076, h - 0.03 - i * 0.052), (w - 0.02, 0.016, 0.047)), "liso|a8c0b8|0.5|0.1|0") for i in range(12)] + [cortina_(-0.78, 0.78, 0.04, h * 0.5, -0.022, "f0e6d4", g)]
        elif n == 3:                                                           # ar-condicionado e cortina fechada
            ps += [cortina_(-0.78, 0.78, 0.04, h - 0.04, -0.022, "c8a8a0", g, 0.016), (alm((0.35, -0.24, -0.33), (0.78, 0.40, 0.44), 0.02, 0.015), ESM)] + [(bx((0.35, -0.445, -0.50 + i * 0.032), (0.62, 0.012, 0.014)), PT) for i in range(11)] + [(tubo([(0.35 + s * 0.3, -0.02, -0.62), (0.35 + s * 0.3, -0.42, -0.58)], 0.014, 6, 0), PT) for s in (-1, 1)] + [(tubo([(0.0, -0.1, -0.5), (-0.03, -0.05, -0.8), (-0.03, -0.03, -1.5)], 0.010, 5, 3), PT)]
        else:                                                                  # lencol pendurado para fora, janela aberta
            ps += [cortina_(-0.78, -0.2, 0.04, h - 0.04, -0.022, "d8c8a0", g)]; a = [[(-0.55 + i * 0.05, y - 0.010 * math.sin(i * 1.3), z) for i in range(17)] for y, z in ((-0.02, 0.05), (-0.13, 0.07), (-0.205, 0.0), (-0.215, -0.35), (-0.21, -0.72))]; ps.append((par(loft(a, False)), "uvn|gingham_check|0.5|e8b8b0|0.6|0"))
        grava("f02_cj_janela_%d" % n, lotes(ps))


def varandas():
    """modulo de 3,00 m: laje, guarda-corpo, porta de correr e a vida de cada um"""
    for n in (1, 2, 3, 4):
        novo(); g = np.random.default_rng(40 + n); ps = [(alm((0, -0.56, -0.07), (3.0, 1.16, 0.15), 0.03, 0.02), CONC), (bx((0, -0.006, 1.08), (1.72, 0.012, 2.12)), ESC)]
        ps += [(alm((s * 0.88, -0.045, 1.08), (0.07, 0.09, 2.18), 0.01, 0.008), ALU) for s in (-1, 1)] + [(alm((0, -0.045, 2.16), (1.84, 0.09, 0.07), 0.01, 0.008), ALU), (bx((0, -0.05, 1.08), (0.075, 0.06, 2.12)), ALU), (bx((0.44, -0.05, 1.05), (0.80, 0.03, 0.05)), ALU)]
        for a, b in (((-1.46, -0.03), (-1.46, -1.09)), ((-1.46, -1.09), (1.46, -1.09)), ((1.46, -1.09), (1.46, -0.03))):
            a, b = np.array(a), np.array(b); L = np.linalg.norm(b - a); ps += [(tubo([(a[0], a[1], z), (b[0], b[1], z)], r, 8, 0), AZ) for z, r in ((1.02, 0.024), (0.12, 0.014))]
            if n in (2, 4): u = (b - a) / L; m = (a + b) / 2; ps.append((bx((m[0], m[1], 0.54), (abs(u[0]) * L + 0.02, abs(u[1]) * L + 0.02, 0.72)), "liso|%s|0.5|0.1|0" % ("6fa2ac" if n == 2 else "d8b26a")))
            else: k = int(L / 0.115); ps += [(tubo([(*(a + (b - a) * i / k), 0.12), (*(a + (b - a) * i / k), 1.02)], 0.0095, 5, 0), AZ) for i in range(k + 1)]
        if n == 1: ps += [cortina_(-0.84, -0.42, 0.06, 2.08, -0.022, "e8d0a8", g), cortina_(0.5, 0.84, 0.06, 2.08, -0.022, "e8d0a8", g)] + sum([[(torno([(0, 0), (0.11, 0), (0.15, 0.24), (0.17, 0.24), (0.17, 0.28), (0, 0.28)], (x, y, 0.005), 16), BARRO)] + folhas_((x, y, 0.34), 0.34, 60, g) for x, y in ((-1.2, -0.80), (1.18, -0.30), (0.75, -0.88))], [])
        if n == 2:                                                              # varal
            ps += [cortina_(-0.84, 0.84, 0.06, 2.08, -0.022, "a8b8a8", g), (tubo([(-1.40, -0.72, 1.86), (0, -0.72, 1.82), (1.40, -0.72, 1.86)], 0.005, 4, 4), PT)] + [(tubo([(s * 1.42, -0.72, 0), (s * 1.42, -0.72, 1.9)], 0.014, 6, 0), ALU) for s in (-1, 1)]
            x = -1.25
            while x < 1.0: w, hh = g.uniform(0.30, 0.62), g.uniform(0.45, 0.85); f = g.uniform(0, 6); a = [[(x + w * i / 8, -0.72 - 0.020 * math.sin(i * 1.2 + f) * t, 1.835 - hh * t) for i in range(9)] for t in (0, 0.35, 0.7, 1.0)]; ps.append((par(loft(a, False)), "uvn|cotton_jersey|0.4|%s|0.8|0" % PANO_[int(g.integers(0, 7))])); x += w + g.uniform(0.03, 0.12)
        if n == 3:                                                              # cadeira de fio e samambaia pendurada
            ps += [cortina_(-0.84, -0.1, 0.06, 2.08, -0.022, "d8b0a0", g)] + [(tubo([(-0.95 + 0.25 * math.cos(t), -0.62 - 0.25 * math.sin(t), 0.42) for t in np.arange(24) * TAU / 24], 0.012, 6, 1, True), PT)] + [(tubo([(-0.95 + 0.24 * math.cos(t), -0.62 - 0.24 * math.sin(t), 0.42), (-0.95 + 0.28 * math.cos(t), -0.62 - 0.28 * math.sin(t), 0)], 0.010, 6, 0), PT) for t in (0.8, 2.3, 3.9, 5.5)]
            ps += [(par(loft([[(-0.95 + (0.24 + 0.05 * z) * math.cos(t), -0.62 - (0.24 + 0.05 * z) * math.sin(t), 0.42 + z) for t in np.linspace(-0.35, PI + 0.35, 20)] for z in (0, 0.2, 0.42)], False)), "uvn|rough_linen|0.12|d85a4a|1|0"), (torno([(0, 0), (0.24, 0), (0.24, 0.012), (0, 0.012)], (-0.95, -0.62, 0.415), 24), "uvn|rough_linen|0.12|d85a4a|1|0"), (tubo([(0.95, -0.7, 2.75), (0.95, -0.7, 2.18)], 0.004, 4, 0), PT), (torno([(0, 0), (0.09, 0), (0.13, 0.14), (0, 0.14)], (0.95, -0.7, 2.04), 14), BARRO)] + folhas_((0.95, -0.7, 2.14), 0.40, 90, g)
        if n == 4: ps += [cortina_(-0.84, 0.84, 0.06, 2.08, -0.022, "f0e4cc", g), (alm((-1.05, -0.55, 0.32), (0.55, 0.50, 0.62), 0.03, 0.02), ESM), (torno([(0.13, 0), (0.17, 0), (0.17, 0.02), (0.13, 0.02)], (0, 0, 0), 24), CROMO), (tubo([(1.2, -0.3, 0.0), (1.12, -0.12, 1.5)], 0.012, 6, 0), MADC), (alm((1.215, -0.33, 0.10), (0.30, 0.06, 0.16), 0.01, 0.01), PALHA)]
        if n == 4: vf = ps[-3][0]; ps[-3] = ((girar(vf, X, 90)[0] + np.array([-1.05, -0.80, 0.34]), vf[1]), CROMO)
        grava("f02_cj_varanda_%d" % n, lotes(ps))


# ------------------------------------------------------------------ porta do apartamento: folha solta e batente com bandeira acesa
def porta():
    novo(); w, h = 0.92, 2.08; c = "uv|dark_wood|1.1|a85a38|0.8|0"; ps = [(alm((0, 0, h / 2), (w, 0.042, h), 0.006, 0.005), c)]
    for s in (-1, 1):
        for z, hh in ((0.43, 0.56), (1.56, 0.66)):
            ps += [(alm((0, s * 0.024, z), (0.66, 0.012, hh), 0.012, 0.005), c), (alm((0, s * 0.031, z), (0.55, 0.012, hh - 0.11), 0.012, 0.006), c)]
        ps += [(alm((0, s * 0.026, 0.98), (0.30, 0.008, 0.052), 0.006, 0.004), LAT), (alm((0, s * 0.031, 0.98), (0.23, 0.005, 0.016), 0.004, 0.002), PT), (alm((0, s * 0.024, 0.075), (0.80, 0.006, 0.12), 0.006, 0.003), LAT)]
        ps += [(alm((0.385, s * 0.025, 1.03), (0.045, 0.010, 0.20), 0.012, 0.005), LAT), (tubo([(0.385, s * 0.028, 1.06), (0.385, s * 0.068, 1.06), (0.365, s * 0.072, 1.06), (0.265, s * 0.070, 1.055)], 0.010, 8, 5), LAT)]
    grava("f02_folha_ap", lotes(ps))
    novo(); W, H = 1.0, 2.12; T = 2.52; b = 0.085; m = "uvn|painted_plaster_wall|0.6|f0e8d4|0.5|0"; ps = [(alm((s * (W / 2 + b / 2 - 0.02), -0.014, T / 2 + 0.03), (b, 0.075, T + 0.06), 0.010, 0.010), m) for s in (-1, 1)] + [(alm((0, -0.018, z), (W + 0.06, 0.075, b * 0.9), 0.010, 0.010), m) for z in (H + 0.035, T + 0.045)]
    ps += [(alm((0, -0.030, T + 0.115), (W + 0.26, 0.12, 0.045), 0.012, 0.012), m), (bx((0, 0.002, (H + T) / 2 + 0.04), (W, 0.008, T - H - 0.04)), "liso|ffd9a0|0.35|0|1.15")] + [(bx((x, -0.012, (H + T) / 2 + 0.04), (0.018, 0.022, T - H - 0.04)), m) for x in (-0.17, 0.17)]
    ps += [(alm((0, -0.005, 0.006), (W, 0.12, 0.014), 0.01, 0.005), "uvn|marble_01|0.8|d8ccb8|0.4|0")]; grava("f02_batente_ap", lotes(ps))


# ------------------------------------------------------------------ a cozinha dela
def cozinha():
    # filtro de barro no banquinho
    novo(); z0 = 0.60; pf = [(0, 0), (0.125, 0), (0.150, 0.03), (0.155, 0.20), (0.150, 0.235), (0.160, 0.245), (0.160, 0.262), (0.150, 0.270), (0.156, 0.30), (0.156, 0.46), (0.150, 0.49), (0.162, 0.50), (0.162, 0.515), (0.150, 0.525), (0.10, 0.548), (0.03, 0.555), (0.026, 0.575), (0.034, 0.592), (0, 0.602)]
    ps = [(torno(pf, (0, 0, z0 + 0.04), 40), BARRO)] + [(tubo([((0.1572) * math.cos(t), (0.1572) * math.sin(t), z0 + 0.04 + z) for t in np.arange(40) * TAU / 40], 0.0032, 5, 1, True), "liso|7a3a22|0.8|0|0") for z in (0.10, 0.115, 0.36, 0.375)]
    ps += [(tubo([(0, -0.15, z0 + 0.10), (0, -0.205, z0 + 0.10)], 0.012, 8, 0), PT), (tubo([(0, -0.200, z0 + 0.115), (0, -0.205, z0 + 0.065)], 0.010, 8, 0), PT), (alm((0, -0.200, z0 + 0.128), (0.052, 0.012, 0.016), 0.006, 0.004), PT)]
    ps += [(torno([(0, 0), (0.030, 0), (0.036, 0.085), (0.038, 0.085), (0.034, 0.003), (0, 0.003)], (0.02, 0.01, z0 + 0.04 + 0.555 + 0.045), 18), "liso|c4c8ca|0.28|0.8|0")] if False else []
    ps += [(alm((0, 0, z0 + 0.012), (0.40, 0.40, 0.030), 0.02, 0.010), MADC)] + [(tubo([(sx * 0.14, sy * 0.14, z0), (sx * 0.175, sy * 0.175, 0)], 0.017, 8, 0), MADC) for sx in (-1, 1) for sy in (-1, 1)] + [(tubo([(sx * 0.16, -0.16, 0.24), (sx * 0.16, 0.16, 0.24)], 0.011, 6, 0), MADC) for sx in (-1, 1)] + [(tubo([(-0.16, sy * 0.16, 0.32), (0.16, sy * 0.16, 0.32)], 0.011, 6, 0), MADC) for sy in (-1, 1)]
    a = np.arange(48) * TAU / 48; ps.append(((np.array([[0, 0, z0 + 0.032]] + [[(0.205 + 0.018 * abs(math.sin(4 * t))) * math.cos(t), (0.205 + 0.018 * abs(math.sin(4 * t))) * math.sin(t), z0 + 0.030 - (0.030 if abs(math.sin(4 * t)) > 0.5 else 0.012)] for t in a]), [[0, i + 1, (i + 1) % 48 + 1] for i in range(48)]), "uvn|cotton_jersey|0.2|f4f0e6|1|0"))
    ps.append((torno([(0, 0), (0.031, 0), (0.037, 0.088), (0.039, 0.088), (0.033, 0.0), (0, 0.004)], (0.15, -0.15, z0 + 0.034), 18), "liso|c4c8ca|0.28|0.8|0")); grava("f02_filtro_barro", lotes(ps))
    # pinguim de geladeira
    novo(); LO = lambda h: "liso|%s|0.14|0|0" % h; ps = [(esfera((0, 0, 0.105), (0.062, 0.058, 0.100), 28, 18), LO("141518")), (esfera((0, -0.017, 0.098), (0.049, 0.050, 0.085), 24, 16), LO("f4f1ea")), (esfera((0, -0.002, 0.212), (0.040, 0.040, 0.040), 24, 16), LO("141518"))]
    ps += [(esfera((s * 0.017, -0.026, 0.215), (0.017, 0.018, 0.020), 14, 10), LO("f4f1ea")) for s in (-1, 1)] + [(esfera((s * 0.016, -0.0425, 0.219), 0.0048, 8, 6), LO("0a0a0c")) for s in (-1, 1)] + [(torno([(0, 0.036), (0.006, 0.020), (0.012, 0), (0, 0)], (0, 0, 0), 12), LO("e8a030"))]; vf = ps[-1][0]; ps[-1] = ((girar(vf, X, 96)[0] + np.array([0, -0.036, 0.203]), vf[1]), ps[-1][1])
    ps += [(girar(esfera((s * 0.066, 0.0, 0.115), (0.011, 0.028, 0.060), 14, 10), Y, -s * 14, (s * 0.05, 0, 0.16)), LO("141518")) for s in (-1, 1)] + [(esfera((s * 0.026, -0.036, 0.010), (0.022, 0.032, 0.010), 14, 8), LO("e8a030")) for s in (-1, 1)] + [(tubo([(0.041 * math.cos(t), 0.041 * math.sin(t), 0.180) for t in np.arange(24) * TAU / 24], 0.0075, 7, 1, True), LO("b8302a")), (esfera((0, -0.050, 0.170), (0.017, 0.008, 0.012), 10, 7), LO("b8302a"))]
    grava("f02_pinguim", lotes(ps))
    # geladeira redonda
    novo(); M = "liso|a8cdbf|0.20|0.05|0"; ps = [(alm((0, 0.03, 0.80), (0.70, 0.58, 1.46), 0.10, 0.05, 8, 6), M), (alm((0, -0.285, 0.62), (0.68, 0.085, 1.02), 0.09, 0.035, 8, 4), M), (alm((0, -0.285, 1.345), (0.68, 0.085, 0.36), 0.09, 0.035, 8, 4), M), (bx((0, -0.24, 1.150), (0.64, 0.05, 0.018)), PT)]
    ps += [(tubo([(0.255, -0.335, z0), (0.255, -0.375, z0 + 0.02), (0.255, -0.378, (z0 + z1) / 2), (0.255, -0.375, z1 - 0.02), (0.255, -0.335, z1)], 0.013, 9, 5), CROMO) for z0, z1 in ((0.86, 1.08), (1.24, 1.42))] + [(alm((-0.15, -0.334, 1.40), (0.22, 0.010, 0.035), 0.012, 0.005), CROMO), (alm((0, -0.334, 0.20), (0.44, 0.008, 0.012), 0.004, 0.003), CROMO)] + [(torno([(0, 0), (0.024, 0), (0.030, 0.07), (0, 0.07)], (sx * 0.27, sy * 0.22, 0), 12), PT) for sx in (-1, 1) for sy in (-1, 1)]
    grava("f02_geladeira_an", lotes(ps))
    # fogao de quatro bocas com a tampa aberta
    novo(); ps = [(alm((0, 0, 0.45), (0.76, 0.58, 0.82), 0.03, 0.02), ESM), (alm((0, -0.300, 0.40), (0.68, 0.035, 0.46), 0.03, 0.014), ESM), (alm((0, -0.3185, 0.40), (0.44, 0.008, 0.24), 0.03, 0.004), "liso|1c0f0a|0.08|0.2|0.0"), (tubo([(-0.28, -0.318, 0.60), (-0.28, -0.352, 0.60), (0.28, -0.352, 0.60), (0.28, -0.318, 0.60)], 0.011, 8, 4), CROMO), (alm((0, -0.296, 0.10), (0.68, 0.03, 0.12), 0.02, 0.01), ESM)]
    for x in (-0.28, -0.14, 0.0, 0.14, 0.28): vf = torno([(0, 0), (0.027, 0), (0.025, 0.018), (0.018, 0.022), (0, 0.022)], (0, 0, 0), 18); ps += [((girar(vf, X, 90)[0] + np.array([x, -0.292, 0.765]), vf[1]), PT), (bx((x, -0.317, 0.775), (0.004, 0.003, 0.018)), ESM)]
    ps += [(alm((0, 0, 0.868), (0.74, 0.56, 0.016), 0.02, 0.007), CROMO)]
    for sx in (-1, 1):
        for sy in (-1, 1): cx, cy = sx * 0.185, sy * 0.140; ps += [(torno([(0, 0), (0.048, 0), (0.052, 0.012), (0.034, 0.020), (0, 0.020)], (cx, cy, 0.874), 24), PT)] + [(bx((cx + 0.085 * math.cos(t), cy + 0.085 * math.sin(t), 0.902), (0.010 if abs(math.sin(t)) > 0.5 else 0.115, 0.115 if abs(math.sin(t)) > 0.5 else 0.010, 0.010)), PT) for t in (0, PI / 2, PI, PI * 1.5)] + [(tubo([(cx + 0.125 * math.cos(t), cy + 0.125 * math.sin(t), 0.900) for t in np.arange(20) * TAU / 20], 0.005, 5, 1, True), PT)]
    ps += [(girar(alm((0, 0.262, 1.14), (0.74, 0.014, 0.52), 0.02, 0.006), X, 7, (0, 0.27, 0.88)), "liso|b8c8c4|0.12|0.2|0")] + [(alm((s * 0.31, s2 * 0.22, 0.022), (0.05, 0.05, 0.044), 0.01, 0.01), PT) for s in (-1, 1) for s2 in (-1, 1)]; grava("f02_fogao", lotes(ps))
    # garrafa termica xadrez e coador
    novo(); ps = [(torno([(0, 0), (0.052, 0), (0.056, 0.01), (0.056, 0.205), (0.050, 0.225)], n=30), "uvn|gingham_check|0.16|d84a3a|0.4|0"), (torno([(0.050, 0.223), (0.052, 0.235), (0.030, 0.262), (0.030, 0.27), (0, 0.27)], n=30), "liso|e8e0cc|0.35|0|0"), (torno([(0.034, 0.262), (0.036, 0.262), (0.038, 0.315), (0.034, 0.322), (0, 0.322)], n=24), "liso|d84a3a|0.3|0|0"), (tubo([(0.054, 0, 0.19), (0.100, 0, 0.185), (0.104, 0, 0.11), (0.054, 0, 0.07)], 0.008, 8, 5), "liso|d84a3a|0.3|0|0")]; grava("f02_termica", lotes(ps))


def costura():
    novo(); FE_ = "liso|17181a|0.38|0.45|0"; ps = [(alm((0, 0, 0.745), (0.92, 0.44, 0.032), 0.015, 0.010), MADC), (alm((-0.31, -0.02, 0.665), (0.24, 0.36, 0.12), 0.01, 0.008), MADC), (alm((0.31, -0.02, 0.665), (0.24, 0.36, 0.12), 0.01, 0.008), MADC)] + [(esfera((s * 0.31, -0.212, 0.665), 0.014, 10, 7), LAT) for s in (-1, 1)]
    for s in (-1, 1):                                                          # pes de ferro fundido
        x = s * 0.33; P = lambda pts, r=0.013: ps.append((tubo([(x, y, z) for y, z in pts], r, 7, 4), FE_)); P([(-0.17, 0.0), (-0.19, 0.03), (-0.13, 0.12), (-0.05, 0.34), (-0.12, 0.55), (-0.16, 0.73)]); P([(0.17, 0.0), (0.19, 0.03), (0.13, 0.12), (0.05, 0.34), (0.12, 0.55), (0.16, 0.73)]); P([(-0.05, 0.34), (0.0, 0.40), (0.05, 0.34), (0.0, 0.28), (-0.05, 0.34)], 0.009); P([(-0.13, 0.12), (0.0, 0.17), (0.13, 0.12)], 0.010); P([(-0.12, 0.55), (0.0, 0.50), (0.12, 0.55)], 0.010); P([(-0.075, 0.62), (0.0, 0.68), (0.075, 0.62), (0.0, 0.57), (-0.075, 0.62)], 0.007)
    ps += [(tubo([(-0.33, 0.0, 0.17), (0.33, 0.0, 0.17)], 0.011, 7, 0), FE_), (girar(alm((0, -0.02, 0.115), (0.34, 0.24, 0.014), 0.02, 0.006), X, 9, (0, 0, 0.115)), FE_)] + [(girar(bx((x, -0.02, 0.125), (0.012, 0.20, 0.006)), X, 9, (0, 0, 0.115)), FE_) for x in np.linspace(-0.13, 0.13, 7)]
    ps += [(tubo([(0.285, 0.15 * math.cos(t), 0.34 + 0.15 * math.sin(t)) for t in np.arange(32) * TAU / 32], 0.011, 7, 1, True), FE_)] + [(tubo([(0.285, 0, 0.34), (0.285, 0.15 * math.cos(t), 0.34 + 0.15 * math.sin(t))], 0.006, 5, 0), FE_) for t in np.arange(6) * TAU / 6]
    # cabecote
    ps += [(alm((0, 0.02, 0.775), (0.42, 0.18, 0.030), 0.02, 0.008), PT), (loft([rec for rec in [[(0.135 + dx, 0.02 + dy, z) for dx, dy in ((-k, -k), (k, -k), (k, k), (-k, k))] for z, k in ((0.79, 0.052), (0.84, 0.038), (0.95, 0.036), (1.02, 0.044))]], True, (True, True)), PT), (tubo([(0.135, 0.02, 1.00), (0.02, 0.02, 1.015), (-0.10, 0.02, 1.0), (-0.155, 0.02, 0.985)], [0.044, 0.036, 0.034, 0.040], 14, 4) if False else tubo([(0.15, 0.02, 1.00), (0.02, 0.02, 1.012), (-0.10, 0.02, 1.005), (-0.165, 0.02, 0.985)], 0.038, 14, 4), PT)]
    ps += [(alm((-0.155, 0.02, 0.935), (0.062, 0.070, 0.13), 0.015, 0.010), PT), (tubo([(-0.155, 0.02, 0.88), (-0.155, 0.02, 0.795)], 0.005, 7, 0), CROMO), (alm((-0.155, 0.02, 0.796), (0.022, 0.040, 0.006), 0.004, 0.003), CROMO), (tubo([(-0.155, 0.02, 0.99), (-0.155, 0.02, 1.055)], 0.005, 7, 0), CROMO), (alm((0, 0.02, 0.792), (0.36, 0.13, 0.004), 0.02, 0.002), LAT)]
    vf = torno([(0.018, -0.012), (0.066, -0.012), (0.074, 0), (0.066, 0.012), (0.018, 0.012), (0.018, -0.012)], (0, 0, 0), 30); ps += [((girar(vf, Y, 90)[0] + np.array([0.205, 0.02, 0.985]), vf[1]), CROMO), (torno([(0, 0), (0.016, 0), (0.016, 0.006), (0.009, 0.010), (0.009, 0.036), (0.016, 0.040), (0.016, 0.046), (0, 0.046)], (0.06, 0.02, 1.05), 16), "liso|b8302a|0.7|0|0")]
    a = [[(x, y, z + 0.006 * math.sin(x * 40 + y * 13)) for x in np.linspace(-0.44, 0.02, 16)] for y, z in ((0.14, 0.797), (0.02, 0.799), (-0.12, 0.797), (-0.205, 0.785), (-0.245, 0.70), (-0.25, 0.52))]; ps.append((par(loft(a, False)), "uvn|floral_jacquard|0.4|d8948a|1|0")); grava("f02_maquina_costura", lotes(ps))


def luz():
    novo(); n = 72; r = lambda R, i: R * (1 + 0.035 * (1 if i % 2 else -1)); secs = [[(r(R, i) * math.cos(TAU * i / n), r(R, i) * math.sin(TAU * i / n), z) for i in range(n)] for R, z in ((0.265, 0.0), (0.235, 0.075), (0.180, 0.150), (0.100, 0.205))]
    ps = [(par(loft(secs, True)), "liso|f0c078|0.8|0|0.55")] + [(tubo([(R * math.cos(t), R * math.sin(t), z) for t in np.arange(40) * TAU / 40], 0.008, 6, 1, True), "liso|8a3a2a|0.8|0|0") for R, z in ((0.268, 0.0), (0.102, 0.206))]
    ps += [(esfera((0, 0, 0.085), 0.045, 16, 11), "liso|ffe2b0|0.4|0|5"), (tubo([(0, 0, 0.13), (0, 0, 0.23)], 0.020, 10, 0), LAT), (tubo([(0, 0, 0.23), (0, 0, 1.10)], 0.005, 6, 0), PT), (torno([(0, 0), (0.05, 0), (0.05, -0.02), (0.02, -0.05), (0, -0.05)], (0, 0, 1.12), 20), LAT)] + [(tubo([(0.262 * math.cos(t), 0.262 * math.sin(t), -0.005), (0.262 * math.cos(t), 0.262 * math.sin(t), -0.040)], 0.0025, 4, 0), "liso|8a3a2a|0.8|0|0") for t in np.arange(60) * TAU / 60]; grava("f02_pendente_prega", lotes(ps))
    # globo leitoso de corredor
    novo(); ps = [(torno([(0, 0), (0.115, 0), (0.120, -0.018), (0.108, -0.030), (0, -0.030)], n=32), LAT), (torno([(0.100, -0.028), (0.150, -0.060), (0.165, -0.105), (0.145, -0.155), (0.085, -0.188), (0, -0.198)], n=36), "liso|fff0d4|0.3|0|1.9"), (esfera((0, 0, -0.203), 0.012, 10, 7), LAT)]; grava("f02_globo_teto", lotes(ps))


# ------------------------------------------------------------------ padaria
CR = lambda h: "uvn|painted_plaster_wall|0.16|%s|0.35|0" % h
def pao_frances(p, a, k=1.0, t=0.0):
    v, f = esfera((0, 0, 0), (0.082 * k, 0.040 * k, 0.036 * k), 16, 9); c = "d08a42"; M = lambda vf: (girar(girar(vf, Y, t), Z, a)[0] + np.array(p) + [0, 0, 0.030 * k], vf[1]); q = tubo([(-0.052 * k, 0, 0.030 * k), (0, -0.004 * k, 0.0385 * k), (0.052 * k, 0, 0.030 * k)], 0.0085 * k, 5, 4); return [(M((v, f)), CR(c)), (M(q), CR("f0cf94"))]
def baguete(p, q, r=0.030):
    p, q = np.array(p, float), np.array(q, float); d = q - p; L = np.linalg.norm(d); d = d / L; s = np.cross(d, [0, 1, 0.2]); s = s / np.linalg.norm(s); u = np.cross(s, d); n = 12; secs = [[p + d * L * t + (s * math.cos(a) + u * math.sin(a)) * r * k for a in np.arange(n) * TAU / n] for t, k in ((0, 0.25), (0.03, 0.62), (0.10, 0.92), (0.5, 1.0), (0.90, 0.92), (0.97, 0.62), (1, 0.25))]
    return [(loft(secs, True, (True, True)), CR("c47c36"))] + [(tubo([p + d * L * (t - 0.045) + u * r * 0.80 - s * r * 0.35, p + d * L * t + u * r * 1.0, p + d * L * (t + 0.045) + u * r * 0.80 + s * r * 0.35], r * 0.22, 5, 3), CR("edc78a")) for t in np.linspace(0.16, 0.84, 6)]
def broa(p, a, k=1.0):
    ps = [((lambda vf: (girar(vf, Z, a)[0] + np.array(p) + [0, 0, 0.045 * k], vf[1]))(esfera((0, 0, 0), (0.105 * k, 0.105 * k, 0.052 * k), 22, 11)), CR("c9893e"))]
    for i in range(4): t = a / 57.3 + i * PI / 4; ps.append((tubo([np.array(p) + [math.cos(t) * x * k, math.sin(t) * x * k, (0.045 + 0.054 * math.sqrt(max(0, 1 - (x / 0.105) ** 2))) * k] for x in (-0.075, -0.04, 0, 0.04, 0.075)], 0.006 * k, 5, 2), CR("f0d8a4")))
    return ps
def forma(p, a, k=1.0): vf = alm((0, 0, 0.060 * k), (0.26 * k, 0.105 * k, 0.115 * k), 0.045 * k, 0.030 * k, 6, 5); return [((girar(vf, Z, a)[0] + np.array(p), vf[1]), CR("bf7a38"))]


def pao():
    for n in (1, 2):
        novo(); g = np.random.default_rng(60 + n); W, D, Hh = 2.2, 0.55, 2.15; ps = [(alm((s * (W / 2 - 0.03), 0, Hh / 2), (0.06, D, Hh), 0.01, 0.008), MADC) for s in (-1, 1)] + [(bx((0, D / 2 - 0.012, Hh / 2), (W - 0.1, 0.018, Hh - 0.08)), MADC), (alm((0, -0.01, Hh + 0.02), (W + 0.10, D + 0.06, 0.05), 0.012, 0.010), MADC), (alm((0, 0.0, 0.08), (W - 0.1, D - 0.06, 0.16), 0.01, 0.006), MADC)]
        for l, z in enumerate((0.42, 0.86, 1.30, 1.74)):
            an = 17; R_ = lambda vf: girar(vf, X, an, (0, 0.0, z)); ps += [(R_(bx((0, 0, z - 0.012), (W - 0.12, D - 0.08, 0.020))), MADC), (R_(alm((0, -(D - 0.08) / 2, z + 0.028), (W - 0.12, 0.022, 0.085), 0.008, 0.006), ) if False else R_(alm((0, -(D - 0.08) / 2, z + 0.028), (W - 0.12, 0.022, 0.085), 0.008, 0.006)), MADC), (R_(bx((0, 0, z + 0.001), (W - 0.16, D - 0.12, 0.004))), "uvn|rough_linen|0.3|f0e6d0|1|0")]
            tp = (l + n) % 4; q = []
            if tp == 0:
                for i in range(12):
                    for j in range(4): g.random() < 0.93 and q.extend(pao_frances((-0.92 + i * 0.167 + g.normal(0, 0.012), -0.155 + j * 0.105, z), g.normal(90, 14), g.uniform(0.92, 1.1)))
            elif tp == 1:
                for i in range(13): x = -0.95 + i * 0.158; q.extend(baguete((x, -0.20, z + 0.030), (x + g.normal(0, 0.02), 0.20, z + 0.030), 0.031))
                for i in range(9): x = -0.80 + i * 0.20; q.extend(baguete((x, -0.19, z + 0.085), (x + g.normal(0, 0.05), 0.19, z + 0.085), 0.030))
            elif tp == 2:
                for i in range(8):
                    for j in range(2): g.random() < 0.95 and q.extend(broa((-0.87 + i * 0.248 + g.normal(0, 0.01), -0.105 + j * 0.215, z), g.uniform(0, 360), g.uniform(0.92, 1.06)))
            else:
                for i in range(13): q.extend(forma((-0.93 + i * 0.156, 0.0 + g.normal(0, 0.012), z), 90 + g.normal(0, 4), g.uniform(0.95, 1.05)))
            ps += [(R_(vf), m) for vf, m in q]
        grava("f02_estante_pao_%d" % n, lotes(ps))
    # cesto de baguetes
    novo(); g = np.random.default_rng(8); ps = [(torno([(0, 0), (0.17, 0), (0.205, 0.44), (0.222, 0.46), (0.205, 0.475), (0.192, 0.46), (0.160, 0.02), (0, 0.02)], n=30), PALHA)] + [(tubo([((0.174 + 0.070 * z) * math.cos(t) + 0.006 * math.cos(t) * (1 if int(t * 9.55) % 2 else -1), (0.174 + 0.070 * z) * math.sin(t), z) for t in np.arange(60) * TAU / 60], 0.0075, 4, 1, True), PALHA) for z in np.arange(0.03, 0.44, 0.034)]
    for i in range(13): a, r0 = i * 2.4, 0.045 * math.sqrt(i); b = np.array([r0 * math.cos(a), r0 * math.sin(a), 0.03]); ps += baguete(b, b + np.array([math.cos(a) * 0.05 * (0.5 + 0.2 * i), math.sin(a) * 0.05 * (0.5 + 0.2 * i), 0.66 + g.uniform(-0.05, 0.05)]), 0.030)
    grava("f02_cesto_baguete", lotes(ps))


def doce():
    novo(); W, D = 2.0, 0.72; g = np.random.default_rng(3); INOX = "liso|c0c4c4|0.26|0.8|0"; ps = [(alm((0, 0.0, 0.26), (W, D, 0.46), 0.02, 0.012), "uvn|long_white_tiles|0.7|f0c8b0|0.7|0"), (alm((0, 0, 0.50), (W + 0.04, D + 0.03, 0.035), 0.012, 0.010), INOX), (alm((0, 0.06, 1.265), (W + 0.02, D - 0.10, 0.030), 0.012, 0.010), INOX), (bx((0, -D / 2 + 0.02, 0.05), (W, 0.02, 0.09)), INOX)] + [(alm((s * (W / 2 - 0.012), 0.33, 0.88), (0.024, 0.024, 0.76), 0.004, 0.004), INOX) for s in (-1, 1)]
    a = np.linspace(0, PI / 2, 9); fr = [(-D / 2 + 0.015, 0.52), (-D / 2 + 0.015, 0.95)] + [(-D / 2 + 0.015 + 0.24 * (1 - math.cos(t)), 0.95 + 0.30 * math.sin(t)) for t in a[1:]]; ps.append((loft([[(s * (W / 2 - 0.006), y, z) for s in (-1, 1)] for y, z in fr], False), "vidro|dcecea18")); lat = [(y, z) for y, z in fr] + [(0.34, 1.25), (0.34, 0.52)]; ps += [((np.array([(s * (W / 2 - 0.004), y, z) for y, z in lat]), [list(range(len(lat)))]), "vidro|dcecea14") for s in (-1, 1)]
    ps += [(bx((0, 0.10, 0.885), (W - 0.03, 0.42, 0.008)), "vidro|dcecea30"), (tubo([(-W / 2 + 0.05, -0.02, 1.236), (W / 2 - 0.05, -0.02, 1.236)], 0.011, 8, 0), "liso|fff0d0|0.4|0|3.2")]
    def band(x, y, z, w, d): return [(alm((x, y, z + 0.006), (w, d, 0.012), 0.015, 0.005), INOX), (bx((x, y, z + 0.0135), (w - 0.03, d - 0.03, 0.002)), "liso|f8f4ea|0.8|0|0")]
    def sonho(x, y, z): return [(esfera((x, y, z + 0.030), (0.046, 0.046, 0.032), 16, 10), CR("cf8b45")), (tubo([(x + 0.044 * math.cos(t), y + 0.044 * math.sin(t), z + 0.031) for t in np.linspace(-2.6, 0.2, 12)], 0.0095, 6, 1), "liso|f6e29a|0.4|0|0"), (esfera((x, y, z + 0.050), (0.030, 0.030, 0.0135), 12, 6), "liso|fbf8f2|0.95|0|0")]
    def anelb(x, y, z, cor, cob, R=0.095, n=14):                              # bolo de forma com furo, gomos em volta
        s = []; r = 0.052
        for i in range(84): t = TAU * i / 84; k = 1 + 0.10 * abs(math.sin(t * n / 2)); s.append([(x + (R + r * k * math.cos(q)) * math.cos(t), y + (R + r * k * math.cos(q)) * math.sin(t), z + 0.004 + max(0.0, 0.050 + r * 1.05 * math.sin(q))) for q in np.arange(12) * TAU / 12])
        o = [(loft(s + [s[0]], True), CR(cor))]
        if cob: o.append((loft([[(x + (R + r * 1.09 * math.cos(q)) * math.cos(t), y + (R + r * 1.09 * math.cos(q)) * math.sin(t), z + 0.056 + r * 1.10 * math.sin(q)) for q in np.linspace(0.25 + 0.45 * math.sin(t * 7), 2.9 - 0.45 * math.sin(t * 6 + 1), 8)] for t in np.arange(73) * TAU / 72], False), cob))
        return o
    def bolo(x, y, z, cor, cob, fat=0): R = 0.105; o = [(torno([(0, 0), (R, 0), (R, 0.085), (0, 0.085)], (x, y, z), 34), CR(cor)), (torno([(0, 0.084), (R + 0.004, 0.080), (R + 0.004, 0.092), (R - 0.01, 0.098), (0, 0.098)], (x, y, z), 34), cob)]; return o + [(esfera((x + 0.078 * math.cos(t), y + 0.078 * math.sin(t), z + 0.108), (0.014, 0.014, 0.016), 9, 7), "liso|b8202a|0.25|0|0") for t in np.arange(9) * TAU / 9]
    z1, z2 = 0.519, 0.889
    ps += band(-0.70, 0.0, z1, 0.50, 0.52) + sum([sonho(-0.86 + i * 0.105, -0.18 + j * 0.118, z1 + 0.014) for i in range(4) for j in range(4) if (i, j) != (3, 0)], []) + band(-0.12, 0.0, z1, 0.54, 0.52) + anelb(-0.24, -0.06, z1 + 0.014, "e0a848", None) + anelb(0.03, 0.06, z1 + 0.014, "6a3a20", "liso|3a1a0c|0.12|0|0") + band(0.58, 0.0, z1, 0.70, 0.52) + bolo(0.38, -0.02, z1 + 0.014, "e8c88a", "liso|fbf4ea|0.5|0|0") + bolo(0.66, 0.05, z1 + 0.014, "d8843a", "liso|5a2a14|0.14|0|0")
    ps += band(0.84, -0.12, z1, 0.10, 0.20) if False else []
    ps += band(-0.62, 0.10, z2, 0.62, 0.34) + sum([[(torno([(0, 0), (0.034, 0), (0.028, 0.040), (0, 0.046)], (-0.86 + i * 0.080, -0.02 + j * 0.080, z2 + 0.014), 16), "liso|f0b020|0.10|0|0")] for i in range(7) for j in range(4)], []) + band(0.10, 0.10, z2, 0.54, 0.34) + sum([[(esfera((-0.10 + i * 0.058, -0.02 + j * 0.060, z2 + 0.034), 0.0195, 10, 7), "liso|2a140c|0.75|0|0"), (torno([(0, 0), (0.017, 0), (0.024, 0.016), (0.022, 0.016), (0.015, 0.002), (0, 0.002)], (-0.10 + i * 0.058, -0.02 + j * 0.060, z2 + 0.014), 12), "liso|e8c0c8|0.8|0|0")] for i in range(8) for j in range(5)], [])
    ps += band(0.70, 0.10, z2, 0.46, 0.34); 
    for i in range(3): x = 0.56 + i * 0.14; ps += [(torno([(0, 0), (0.058, 0), (0.050, 0.055), (0.020, 0.060), (0.018, 0.010), (0, 0.010)], (x, 0.10, z2 + 0.014), 24), "liso|e8b868|0.18|0|0"), (torno([(0.019, 0.061), (0.049, 0.057), (0.056, 0.030), (0.053, 0.030), (0.047, 0.052), (0.021, 0.058)], (x, 0.10, z2 + 0.014), 24), "liso|7a3410|0.06|0|0")]
    grava("f02_vitrine_doce", lotes(ps))


def padaria():
    novo(); INOX = "liso|b4b8b8|0.30|0.8|0"; g = np.random.default_rng(5); ps = [(tubo([(sx * 0.30, sy * 0.24, 0.10), (sx * 0.30, sy * 0.24, 1.76)], 0.014, 8, 0), INOX) for sx in (-1, 1) for sy in (-1, 1)] + [(tubo([(sx * 0.30, -0.24, 1.76), (sx * 0.30, 0.24, 1.76)], 0.014, 8, 0), INOX) for sx in (-1, 1)] + [(tubo([(-0.30, sy * 0.24, z), (0.30, sy * 0.24, z)], 0.011, 8, 0), INOX) for sy in (-1, 1) for z in (0.10, 1.76)]
    ps += [((lambda vf: (girar(vf, Y, 90)[0] + np.array([sx * 0.30, sy * 0.24, 0.045]), vf[1]))(torno([(0, -0.012), (0.045, -0.012), (0.045, 0.012), (0, 0.012)], (0, 0, 0), 16)), PT) for sx in (-1, 1) for sy in (-1, 1)]
    for i in range(9):
        z = 0.20 + i * 0.172; ps += [(bx((sx * 0.285, 0, z - 0.008), (0.018, 0.48, 0.006)), INOX) for sx in (-1, 1)]
        if i in (3,): continue
        ps += [(alm((0, 0, z), (0.55, 0.46, 0.010), 0.012, 0.004), "liso|5a5450|0.45|0.5|0")]
        for x in range(4):
            for y in range(3): g.random() < 0.94 and ps.extend(pao_frances((-0.195 + x * 0.13, -0.14 + y * 0.14, z + 0.004), g.normal(90, 8), 0.86))
    grava("f02_carrinho_pao", lotes(ps))
    for n in (1, 2):                                                             # saco de farinha: fechado e aberto com a pa
        novo(); SC = "uvn|rough_linen|0.35|e8dcc0|1|0"; H = 0.62; N = 40; s = []
        for z, a, b, k in ((0, 0.19, 0.12, 0.8), (0.03, 0.225, 0.15, 0.9), (0.18, 0.235, 0.165, 1), (0.36, 0.225, 0.155, 1), (0.50, 0.21, 0.13, 1)) + (((0.57, 0.20, 0.07, 1.4), (0.62, 0.20, 0.012, 1.0)) if n == 1 else ((0.54, 0.225, 0.145, 1.2), (0.52, 0.250, 0.170, 1.4), (0.47, 0.255, 0.175, 1.4))): s.append([(math.copysign(abs(math.cos(t)) ** 0.62, math.cos(t)) * a * (1 + 0.02 * k * math.sin(t * 7 + z * 20)), math.copysign(abs(math.sin(t)) ** 0.62, math.sin(t)) * b * (1 + 0.03 * k * math.sin(t * 9 + z * 11)), z + 0.006 * k * math.sin(t * 5)) for t in np.arange(N) * TAU / N])
        ps = [(par(loft(s, True, (True, n == 1))), SC)]
        if n == 1: ps += [(tubo([(x, -0.004 + 0.012 * (1 if i % 2 else -1), 0.595) for i, x in enumerate(np.linspace(-0.19, 0.19, 30))], 0.0035, 4, 1), "liso|a83a2a|0.8|0|0")]
        else: ps += [(esfera((0, 0, 0.43), (0.205, 0.128, 0.085), 24, 12), "liso|f6f0e2|1|0|0"), (girar(loft([[(0.05 * math.cos(t), y, 0.52 + 0.05 * math.sin(t) * 0.8) for t in np.linspace(PI, TAU, 10)] for y in (-0.10, 0.02)], False), X, -24, (0, 0, 0.52)), INOX), (girar(tubo([(0, 0.02, 0.515), (0, 0.14, 0.515)], 0.013, 8, 0), X, -24, (0, 0, 0.52)), MADC)]
        a = [[(math.copysign(abs(math.cos(t)) ** 0.62, math.cos(t)) * k * 1.045, math.copysign(abs(math.sin(t)) ** 0.62, math.sin(t)) * b * 1.055, z) for t in np.linspace(PI * 1.12, PI * 1.88, 18)] for z, k, b in ((0.16, 0.234, 0.165), (0.22, 0.233, 0.164), (0.36, 0.226, 0.156), (0.40, 0.223, 0.152))]; ps.append((loft(a[:2], False), "liso|a83a2a|0.85|0|0")); ps.append((loft(a[2:], False), "liso|a83a2a|0.85|0|0")); grava("f02_saco_farinha_%d" % n, lotes(ps))


# ------------------------------------------------------------------ portaria: elevador de grade
def elevador():
    novo(); W, H = 1.20, 2.25; MAR = "uvn|marble_01|1.0|cfc0a8|0.5|0"; ps = [(alm((s * (W / 2 + 0.11), -0.035, H / 2 + 0.05), (0.22, 0.11, H + 0.10), 0.012, 0.010), MAR) for s in (-1, 1)] + [(alm((0, -0.035, H + 0.20), (W + 0.44, 0.11, 0.40), 0.012, 0.010), MAR), (alm((0, -0.05, H + 0.42), (W + 0.54, 0.16, 0.06), 0.012, 0.012), MAR), (bx((0, 0.02, H / 2), (W, 0.01, H)), "liso|0b0a09|0.9|0|0"), (alm((0, -0.03, 0.012), (W, 0.12, 0.024), 0.01, 0.006), LAT)]
    n = 13; L = W - 0.03                                                          # grade pantografica quase fechada
    for i in range(n): ps.append((bx((-L / 2 + L * i / (n - 1), -0.022, H / 2 + 0.01), (0.014, 0.012, H - 0.06)), LAT))
    for j in range(5):
        z0 = 0.10 + j * 0.42
        for i in range(n - 1):
            x0, x1 = -L / 2 + L * i / (n - 1), -L / 2 + L * (i + 1) / (n - 1); ps += [(tubo([(x0, -0.034, z0), (x1, -0.034, z0 + 0.20)], 0.0042, 5, 0), LAT), (tubo([(x0, -0.038, z0 + 0.20), (x1, -0.038, z0)], 0.0042, 5, 0), LAT)]
    a = np.linspace(PI, 0, 25); ps += [((np.array([(0, -0.094, H + 0.10)] + [(0.27 * math.cos(t), -0.094, H + 0.10 + 0.27 * math.sin(t)) for t in a]), [[0, i + 2, i + 1] for i in range(24)]), "liso|f0e6cc|0.5|0|0.25"), (tubo([(-0.27, -0.094, H + 0.10)] + [(0.275 * math.cos(t), -0.094, H + 0.10 + 0.275 * math.sin(t)) for t in a] + [(-0.27, -0.094, H + 0.10)], 0.011, 7, 1), LAT)]
    ps += [(bx((0.225 * math.cos(t), -0.098, H + 0.10 + 0.225 * math.sin(t)), (0.010, 0.004, 0.030)), PT) for t in np.linspace(PI * 0.94, PI * 0.06, 8)] + [(tubo([(0, -0.103, H + 0.10), (-0.158, -0.103, H + 0.10 + 0.125)], 0.005, 6, 0), "liso|a8302a|0.4|0|0"), (esfera((0, -0.103, H + 0.10), (0.018, 0.008, 0.018), 12, 7), LAT)]
    ps += [(alm((W / 2 + 0.11, -0.096, 1.15), (0.085, 0.012, 0.17), 0.012, 0.005), LAT)] + [((lambda vf: (girar(vf, X, 90)[0] + np.array([W / 2 + 0.11, -0.102, z]), vf[1]))(torno([(0, 0), (0.021, 0), (0.019, 0.008), (0, 0.010)], (0, 0, 0), 18)), "liso|f0e6d0|0.3|0|%s" % e) for z, e in ((1.185, "0"), (1.115, "0"))]; grava("f02_elevador", lotes(ps))


def gaiola():
    novo(); ps = [(torno([(0, 0), (0.165, 0), (0.165, 0.035), (0.150, 0.045), (0, 0.045)], n=30), MADC)]; n = 26
    for i in range(n):
        t = TAU * i / n; aberta = i in (18, 19, 20); c, s = math.cos(t), math.sin(t); zz = [(0.150, 0.26 if aberta else 0.04), (0.150, 0.34), (0.135, 0.42), (0.085, 0.485), (0.012, 0.505)]; ps.append((tubo([(r * c, r * s, z) for r, z in zz], 0.0026, 5, 3), LAT))
    ps += [(tubo([(0.151 * math.cos(t), 0.151 * math.sin(t), z) for t in np.arange(36) * TAU / 36], 0.0036, 5, 1, True), LAT) for z in (0.15, 0.26, 0.34)]; t0, t1 = TAU * 17.5 / n, TAU * 20.5 / n
    ps += [(tubo([(0.150 * math.cos(t1), 0.150 * math.sin(t1), z), (0.150 * math.cos(t1) + 0.10 * math.cos(t1 - 0.5), 0.150 * math.sin(t1) + 0.10 * math.sin(t1 - 0.5), z)], 0.003, 5, 0), LAT) for z in (0.055, 0.15, 0.25)] + [(tubo([(0.150 * math.cos(t1) + k * math.cos(t1 - 0.5), 0.150 * math.sin(t1) + k * math.sin(t1 - 0.5), 0.055), (0.150 * math.cos(t1) + k * math.cos(t1 - 0.5), 0.150 * math.sin(t1) + k * math.sin(t1 - 0.5), 0.25)], 0.0026, 5, 0), LAT) for k in (0.0, 0.033, 0.066, 0.10)]
    ps += [(tubo([(-0.148, 0, 0.17), (0.148, 0, 0.17)], 0.006, 7, 0), MADC), (tubo([(-0.05, 0, 0.40), (-0.05, 0, 0.29), (0.05, 0, 0.29), (0.05, 0, 0.40)], 0.0035, 5, 1), LAT), (alm((0.10, 0.06, 0.075), (0.05, 0.035, 0.05), 0.008, 0.006), ESM), (tubo([(0.018 * math.cos(t), 0, 0.522 + 0.018 * math.sin(t)) for t in np.arange(16) * TAU / 16], 0.003, 5, 1, True), LAT), (tubo([(0, 0, 0.54), (0, 0, 0.95)], 0.0025, 4, 0), PT)]; grava("f02_gaiola", lotes(ps))


def triagem():
    """escaninho de separar carta: 9 x 6 vaos, quase todos cheios"""
    novo(); g = np.random.default_rng(12); W, D, H = 2.52, 0.34, 1.42; nx, nz = 9, 6; m = MADC; ps = [(alm((0, 0.02, 0.76), (W + 0.16, 0.74, 0.045), 0.012, 0.010), m)] + [(alm((sx * (W / 2 - 0.02), sy * 0.27 + 0.02, 0.37), (0.07, 0.07, 0.74), 0.008, 0.006), m) for sx in (-1, 1) for sy in (-1, 1)] + [(bx((0, 0.36, 0.785 + H / 2), (W, 0.014, H)), m)]
    ps += [(bx((-W / 2 + W * i / nx, 0.19, 0.785 + H / 2), (0.016, D, H)), m) for i in range(nx + 1)] + [(bx((0, 0.19, 0.785 + H * j / nz), (W, D, 0.016)), m) for j in range(nz + 1)]
    for i in range(nx):
        for j in range(nz):
            x0 = -W / 2 + W * i / nx + 0.018; z0 = 0.785 + H * j / nz + 0.009; k = int(g.integers(0, 22)); x = x0
            for _ in range(k):
                e = g.uniform(0.003, 0.011)
                if x + e > x0 + W / nx - 0.036: break
                h = g.uniform(0.11, 0.175); ps.append((girar(bx((x + e / 2, 0.17 + g.uniform(-0.03, 0.03), z0 + h / 2), (e, 0.24, h)), Y, g.uniform(-3, 5), (x, 0, z0)), "liso|%s|0.95|0|0" % ("f0ead8", "e6dcc2", "f4f0e6", "d8c49a", "c8d4e0")[int(g.integers(0, 5))])); x += e + 0.0015
    grava("f02_triagem", lotes(ps))


CJ = dict(cobogo=cobogo, janelas=janelas, varandas=varandas, porta=porta, cozinha=cozinha, costura=costura, luz=luz, pao=pao, doce=doce, padaria=padaria, elevador=elevador, gaiola=gaiola, triagem=triagem)
if __name__ == "__main__":
    import traceback
    for n in ([x for x in sys.argv[sys.argv.index("--") + 1:]] if "--" in sys.argv else []) or list(CJ):
        try: CJ[n]()
        except Exception: traceback.print_exc(); print("[cri4] FALHOU", n, flush=True)
