# -*- coding: utf-8 -*-
"""Vila de tijolo preto (andar 1): janelas, portas, lanternas, chaminés, poste do largo, coluna de cartazes, ateliê, varal.
Saída: assets/fita02/mod/f02_*.glb      blender -b --factory-startup --python tools/fita02/blender/modM_vila.py -- [nomes]
Frente das peças = -Y (vira +Z no Godot). Janela e porta: origem no meio da base do vão, face da parede em y = 0, vão para +Y."""
import os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from modK_praia import *

CREME = "uvn|painted_plaster_wall|0.7|c2b595|0.8|0"; PEDC = "uvn|concrete_wall_006|1.2|9c927e|1|0"; FE = "liso|15181b|0.42|0.55|0"; ZINCO = "liso|6d757a|0.42|0.55|0"; LUZ_ = lambda e: "liso|ffd59a|0.5|0|%s" % e; MAD = lambda h, m=0.9: "uv|dark_wood|%s|%s|0.9|0" % (m, h)
def grampo(p, q, r, m=FE, n=8, s=5): return (tubo(np.array(p, float) if False else p, r, n, s), m) if q is None else (tubo([p, q], r, n, 0), m)


# ------------------------------------------------------------------ janelas
def janela_v(nome, w, h, nx, nz, arco=False, floreira=False, veneziana=None):
    novo(); b = 0.055; y = 0.085; ps = []; m = CREME; topo = h - w / 2 if arco else h
    ps += [(bx((s * (w / 2 - b / 2), y, topo / 2), (b, 0.085, topo)), m) for s in (-1, 1)] + [(bx((0, y, b / 2), (w, 0.085, b)), m)]
    if arco:
        a = np.linspace(0, PI, 21); ps.append((loft([[(k * math.cos(t), yy, topo + k * math.sin(t)) for k, yy in ((w / 2, y - 0.0425), (w / 2 - b, y - 0.0425), (w / 2 - b, y + 0.0425), (w / 2, y + 0.0425))] for t in a], True, (True, True)), m))
        ps += [(tubo([(0, y, topo), (w / 2 * 0.94 * math.cos(t), y, topo + w / 2 * 0.94 * math.sin(t))], 0.013, 4, 0), m) for t in (PI / 4, PI / 2, 3 * PI / 4)] + [(bx((0, y, topo), (w, 0.07, 0.05)), m)]
        for i in range(15): t0, t1 = PI * i / 15 + 0.012, PI * (i + 1) / 15 - 0.012; e = 0.05 if i == 7 else 0.0; ps.append((loft([[(k * math.cos(t), yy, topo + k * math.sin(t)) for t in (t0, t1)] + [(k2 * math.cos(t), yy, topo + k2 * math.sin(t)) for t in (t1, t0)] for yy, k, k2 in ((-0.03 - e * 0.4, w / 2 + 0.01, w / 2 + 0.19 + e), (0.04, w / 2 + 0.01, w / 2 + 0.19 + e))], True, (True, True)), PEDC))
    else:
        ps += [(bx((0, y, h - b / 2), (w, 0.085, b)), m), (bx((0, y - 0.01, h * 0.52), (w, 0.075, 0.05)), m), (alm((0, -0.004, h + 0.095), (w + 0.34, 0.07, 0.19), 0.012, 0.010), PEDC), (alm((0, -0.022, h + 0.098), (0.15, 0.08, 0.215), 0.012, 0.012), PEDC)]
    ps += [(bx((-w / 2 + w * i / nx, y, topo / 2), (0.026, 0.050, topo)), m) for i in range(1, nx)] + [(bx((0, y, topo * j / nz), (w, 0.050, 0.026)), m) for j in range(1, nz)]
    ps += [(alm((0, -0.045, -0.050), (w + 0.26, 0.27, 0.10), 0.02, 0.016), PEDC)] + [(alm((s * (w / 2 + 0.03), -0.03, -0.135), (0.09, 0.15, 0.08), 0.02, 0.015), PEDC) for s in (-1, 1)]
    if veneziana:
        for s in (-1, 1):
            L = w / 2; x = s * (w / 2 + L / 2 + 0.035); vn = "uvn|painted_plaster_wall|0.6|%s|0.7|0" % veneziana; ps += [(bx((x + t * (L / 2 - 0.03), -0.03, h / 2), (0.06, 0.045, h)), vn) for t in (-1, 1)] + [(bx((x, -0.03, q), (L, 0.045, 0.07)), vn) for q in (0.035, h / 2, h - 0.035)]
            for k in range(int(h / 0.08)): zz = 0.09 + k * 0.08; (abs(zz - h / 2) > 0.05 and zz < h - 0.09) and ps.append((girar(bx((x, -0.03, zz), (L - 0.10, 0.010, 0.074)), X, 38, (x, -0.03, zz)), vn))
            ps.append((tubo([(x + s * L * 0.30, -0.055, 0.10), (x + s * L * 0.30, -0.085, 0.06)], 0.008, 6, 0), FE))
    if floreira:
        ps += [(alm((0, -0.20, 0.10), (w + 0.10, 0.20, 0.19), 0.02, 0.012), MAD("6a3a2a", 0.6)), (bx((0, -0.20, 0.185), (w + 0.04, 0.15, 0.02)), "liso|20160f|1|0|0")] + [(tubo([(s * w * 0.36, -0.02, 0.0), (s * w * 0.36, -0.20, -0.03), (s * w * 0.36, -0.30, 0.06)], 0.010, 6, 4), FE) for s in (-1, 1)]; g = np.random.default_rng(5)
        for i in range(int(w * 26)):
            x = g.uniform(-w / 2, w / 2); yy = -0.20 + g.uniform(-0.06, 0.06); H = g.uniform(0.12, 0.30); dx, dy = g.uniform(-0.09, 0.09), g.uniform(-0.12, 0.03); ps.append((tubo([(x, yy, 0.18), (x + dx * 0.4, yy + dy * 0.4, 0.18 + H * 0.6), (x + dx, yy + dy, 0.18 + H)], 0.0045, 4, 2), "liso|55603a|0.9|0|0")); ps.append((esfera((x + dx, yy + dy, 0.18 + H), (0.026, 0.026, 0.018), 7, 5), "liso|%s|0.8|0|0" % ("b8483a", "8a5a42", "c89a6a", "6a4a3a")[i % 4]))
    grava(nome, lotes(ps))


def janelas():
    janela_v("f02_vj_75", 0.75, 1.30, 2, 4); janela_v("f02_vj_150", 1.50, 1.30, 4, 4); janela_v("f02_vj_60", 0.60, 1.00, 2, 3); janela_v("f02_vj_arco", 1.00, 1.60, 2, 3, arco=True)
    janela_v("f02_vj_75v", 0.75, 1.30, 2, 4, veneziana="5a7a6c"); janela_v("f02_vj_75f", 0.75, 1.30, 2, 4, floreira=True); janela_v("f02_vj_150f", 1.50, 1.30, 4, 4, floreira=True)


# ------------------------------------------------------------------ portas (vão 1,00 x 2,40 com bandeira)
def portas():
    for n, cor in enumerate(("3c5a48", "7a2a24", "2c4660", "a8742c"), 1):
        novo(); w, h, H = 1.0, 2.0, 2.40; y = 0.095; c = "uvn|painted_plaster_wall|0.8|%s|0.7|0" % cor; ps = [(bx((s * (w / 2 - 0.035), y - 0.01, H / 2), (0.07, 0.11, H)), CREME) for s in (-1, 1)] + [(bx((0, y - 0.01, H - 0.035), (w, 0.11, 0.07)), CREME), (bx((0, y - 0.01, h + 0.035), (w, 0.11, 0.07)), CREME)]
        ps += [(bx((0, y + 0.02, h / 2), (w - 0.14, 0.045, h)), c)]
        for zz, hh in ((0.40, 0.52), (1.02, 0.44), (1.60, 0.48)):
            for s in (-1, 1): x = s * 0.205; ps += [(alm((x, y - 0.006, zz), (0.30, 0.018, hh), 0.010, 0.008), c), (alm((x, y - 0.018, zz), (0.22, 0.016, hh - 0.09), 0.010, 0.010), c)]
        ps += [(bx((0, y + 0.012, (h + H) / 2), (w - 0.14, 0.008, H - h - 0.14)), LUZ_("0.9"))] + [(bx((x, y - 0.002, (h + H) / 2), (0.02, 0.03, H - h - 0.10)), CREME) for x in (-0.15, 0.15)]
        ps += [(esfera((0.36, y - 0.055, 1.02), 0.030, 14, 9), LATAO), (disco((0.36, y - 0.008, 1.02), 0.042, 0.012, LATAO)[0], LATAO), (alm((0, y - 0.022, 1.30), (0.24, 0.012, 0.055), 0.01, 0.005), LATAO), (alm((0, y - 0.030, 1.30), (0.19, 0.006, 0.022), 0.005, 0.002), "liso|0a0a0a|0.9|0|0")]
        ps += [(tubo([(0, y - 0.012, 1.56), (0, y - 0.055, 1.545), (0, y - 0.050, 1.47)], 0.010, 7, 4), LATAO), (esfera((0, y - 0.050, 1.455), 0.020, 10, 7), LATAO), (alm((0, y - 0.020, 0.13), (0.78, 0.010, 0.18), 0.01, 0.004), LATAO)]
        ps += [(alm((0, -0.004, H + 0.095), (w + 0.36, 0.08, 0.19), 0.012, 0.010), PEDC), (alm((0, -0.024, H + 0.10), (0.17, 0.09, 0.22), 0.012, 0.012), PEDC), (alm((0, -0.13, 0.055), (w + 0.32, 0.42, 0.11), 0.03, 0.018), PEDC)]
        if n in (1, 4): ps += [(loft([[(sx * 0.72, yy, H + zz) for sx in (-1, 1)] for yy, zz in ((0.0, 0.52), (-0.55, 0.30))], False), ZINCO), (par(loft([[(sx * 0.72, yy, H + zz - 0.012) for sx in (-1, 1)] for yy, zz in ((0.0, 0.52), (-0.55, 0.30))], False)), ZINCO), (bx((0, -0.55, H + 0.28), (1.46, 0.02, 0.06)), CREME)] + [(tubo([(s * 0.60, 0.0, H + 0.10), (s * 0.60, -0.26, H + 0.17), (s * 0.60, -0.50, H + 0.29)], 0.014, 7, 5), FE) for s in (-1, 1)] + [(tubo([(s * 0.60, 0.0, H + 0.10), (s * 0.60, 0.0, H + 0.50)], 0.014, 7, 0), FE) for s in (-1, 1)]
        grava("f02_vp_%d" % n, lotes(ps))
    # a porta da Casa 13: mesma família, mas lisa onde deveria ter maçaneta, caixa de correio e número
    novo(); w, H = 1.15, 2.12; c = "uvn|painted_plaster_wall|0.8|24221f|0.7|0"; ps = [(alm((s * (w / 2 + 0.07), -0.012, H / 2 + 0.03), (0.15, 0.06, H + 0.06), 0.01, 0.008), PEDC) for s in (-1, 1)] + [(alm((0, -0.016, H + 0.11), (w + 0.42, 0.07, 0.22), 0.012, 0.010), PEDC), (alm((0, -0.16, 0.045), (w + 0.34, 0.40, 0.09), 0.03, 0.018), PEDC)]; grava("f02_vp_13", lotes(ps))
    # vitrine de loja: vão 2,00 x 1,90 com base de madeira, testeira para letreiro e toldo recolhido
    for n, cor in enumerate(("6a2a22", "2a4a3e", "2e3c5a"), 1):
        novo(); w, h = 2.0, 1.90; y = 0.08; c = "uvn|painted_plaster_wall|0.8|%s|0.7|0" % cor; ps = [(bx((s * (w / 2 - 0.035), y, h / 2), (0.07, 0.10, h)), c) for s in (-1, 1)] + [(bx((0, y, q), (w, 0.10, 0.07)), c) for q in (0.035, h - 0.035)] + [(bx((x, y, h / 2), (0.045, 0.07, h)), c) for x in (-w / 6, w / 6)] + [(bx((0, y, h * 0.76), (w, 0.07, 0.04)), c)]
        ps += [(alm((0, -0.03, -0.24), (w + 0.24, 0.06, 0.42), 0.01, 0.01), c)] + [(alm((x, -0.066, -0.24), (0.56, 0.02, 0.28), 0.012, 0.010), c) for x in (-0.70, 0, 0.70)] + [(alm((0, -0.05, h + 0.21), (w + 0.36, 0.10, 0.36), 0.01, 0.01), c), (alm((0, -0.12, h + 0.43), (w + 0.48, 0.26, 0.09), 0.015, 0.012), c)] + [(alm((s * (w / 2 + 0.11), -0.035, h / 2 - 0.10), (0.15, 0.07, h + 0.62), 0.01, 0.01), c) for s in (-1, 1)] + [(alm((s * (w / 2 + 0.11), -0.09, h + 0.34), (0.17, 0.16, 0.24), 0.03, 0.02), c) for s in (-1, 1)]
        grava("f02_vl_%d" % n, lotes(ps))


# ------------------------------------------------------------------ rua
def lanterna_corpo(c, k=1.0, e="3.2"):
    """lanterna de quatro vidros pendurada em c (topo do gancho)"""
    c = np.array(c, float); q = lambda z, r: [c + [r * k * sx, r * k * sy, z * k] for sx, sy in ((-1, -1), (1, -1), (1, 1), (-1, 1))]; ps = [(loft([q(-0.10, 0.03), q(-0.13, 0.10), q(-0.20, 0.155), q(-0.215, 0.155)], True, (True, True)), FE), (loft([q(-0.215, 0.118), q(-0.52, 0.085)], True, (False, False)), LUZ_(e)), (loft([q(-0.52, 0.095), q(-0.55, 0.095), q(-0.585, 0.05), q(-0.61, 0.015)], True, (True, True)), FE)]
    ps += [(tubo([c + [sx * 0.120 * k, sy * 0.120 * k, -0.21 * k], c + [sx * 0.088 * k, sy * 0.088 * k, -0.53 * k]], 0.010 * k, 5, 0), FE) for sx in (-1, 1) for sy in (-1, 1)] + [(tubo([c + [0, 0, 0], c + [0, 0, -0.10 * k]], 0.009 * k, 6, 0), FE), (esfera(c + [0, 0, -0.085 * k], 0.022 * k, 10, 7), FE)]; return ps


def rua():
    novo(); ps = [(alm((0, -0.012, 0.05), (0.13, 0.024, 0.46), 0.02, 0.008), FE), (tubo([(0, -0.02, 0.20), (0, -0.20, 0.30), (0, -0.40, 0.29), (0, -0.46, 0.22), (0, -0.44, 0.17)], 0.014, 8, 6), FE), (tubo([(0, -0.02, -0.12), (0, -0.14, -0.02), (0, -0.24, 0.14), (0, -0.22, 0.24), (0, -0.16, 0.24), (0, -0.15, 0.18)], 0.010, 7, 6), FE)] + lanterna_corpo((0, -0.44, 0.18), 1.0); grava("f02_lanterna_beco", lotes(ps))
    # beiral de 4 m: calha de meia-cana, tábua de testa e cachorros de tijolo
    novo(); a = np.linspace(PI, TAU, 9); ps = [(par(loft([[(x, -0.115 + 0.065 * math.cos(t), 0.0 + 0.065 * math.sin(t)) for t in a] for x in (-2.0, 2.0)], False)), ZINCO), (tubo([(-2.0, -0.18, 0.0), (2.0, -0.18, 0.0)], 0.009, 6, 0), ZINCO), (bx((0, -0.03, -0.05), (4.0, 0.04, 0.16)), CREME), (bx((0, -0.045, -0.165), (4.0, 0.09, 0.07)), PEDC)] + [(alm((-1.8 + 0.4 * i, -0.06, -0.255), (0.10, 0.12, 0.11), 0.01, 0.012), PEDC) for i in range(10)] + [(tubo([(x, -0.18, 0.012), (x, -0.115, -0.075), (x, -0.045, 0.0)], 0.007, 5, 3), FE) for x in (-1.5, -0.5, 0.5, 1.5)]; grava("f02_beiral", lotes(ps))
    novo(); ps = [(tubo([(0, -0.115, 5.36), (0, -0.115, 5.24), (0, -0.075, 5.08), (0, -0.075, 0.28), (0, -0.10, 0.16), (0, -0.20, 0.10)], 0.042, 11, 3), ZINCO), (alm((0, -0.115, 5.32), (0.20, 0.15, 0.17), 0.03, 0.03), ZINCO)] + [(torno([(0.050, -0.03), (0.050, 0.03), (0.042, 0.03)], (0, -0.075, z), 12), ZINCO) for z in (1.1, 2.9, 4.6)] + [(bx((0, -0.035, z), (0.15, 0.07, 0.025)), ZINCO) for z in (1.1, 2.9, 4.6)]; grava("f02_condutor", lotes(ps))
    # chaminés: corpo de 1,0 x 0,55 m a partir da cumeeira, com 2 ou 3 canecos de barro
    for n, k in ((1, 2), (2, 3)): novo(); W = 0.62 + 0.30 * (k - 2); ps = [(bx((0, 0, 0.42), (W, 0.56, 1.6)), "uvn|dark_brick_wall|1.1|4c4642|1|0"), (bx((0, 0, 1.20), (W + 0.10, 0.66, 0.09)), PEDC), (bx((0, 0, 1.30), (W + 0.04, 0.60, 0.11)), "uvn|dark_brick_wall|1.1|4c4642|1|0")] + [(torno([(0.11, 1.34), (0.10, 1.40), (0.085, 1.72), (0.115, 1.76), (0.115, 1.80), (0.075, 1.80), (0.075, 1.45), (0, 1.45)], (-W / 2 + W * (i + 0.5) / k, 0, 0), 16), "liso|a8583a|0.85|0|0") for i in range(k)]; grava("f02_chamine_v%d" % n, lotes(ps))
    # poste do largo: três degraus oitavados, pedestal, fuste canelado, quatro braços e a lanterna grande no topo
    novo(); oc = lambda r, z: [(r * math.cos(a), r * math.sin(a), z) for a in (np.arange(8) + 0.5) * TAU / 8]; ps = [(loft([oc(r, z0), oc(r, z1 - 0.02), oc(r - 0.02, z1)], True, (False, True)), PEDC) for r, z0, z1 in ((2.35, 0.0, 0.17), (1.85, 0.17, 0.34), (1.35, 0.34, 0.51))]
    ps += [(loft([oc(0.62, 0.51), oc(0.62, 0.66), oc(0.50, 0.72), oc(0.46, 1.50), oc(0.56, 1.58), oc(0.56, 1.70), oc(0.34, 1.78)], True, (True, True)), PEDC)] + [(alm((0.485 * math.cos(a), 0.485 * math.sin(a), 1.12), (0.02, 0.02, 0.02), 0.004, 0.003), FE) for a in (0,)]
    f = [(0.20 + 0.012 * math.cos(12 * t), t) for t in np.linspace(0, TAU, 73)[:-1]]; sec = lambda z, k: [(r * k * math.cos(t), r * k * math.sin(t), z) for r, t in f]; ps += [(loft([sec(z, k) for z, k in ((1.76, 1.05), (1.90, 0.80), (5.30, 0.48))], True, (True, True)), FE), (torno([(0, 1.76), (0.30, 1.76), (0.30, 1.84), (0.22, 1.92), (0.17, 2.02), (0, 2.02)], n=28), FE), (torno([(0, 5.24), (0.13, 5.24), (0.20, 5.32), (0.20, 5.40), (0.11, 5.50), (0.09, 5.86), (0.16, 5.94), (0.05, 6.02), (0, 6.02)], n=26), FE)]
    for k in range(4):
        a = k * PI / 2 + PI / 4; d = np.array([math.cos(a), math.sin(a), 0]); P = lambda r, z: d * r + np.array([0, 0, z]); ps += [(tubo([P(0.10, 4.85), P(0.45, 5.15), P(0.85, 5.42), P(1.16, 5.36), P(1.22, 5.20), P(1.12, 5.14)], 0.030, 9, 6), FE), (tubo([P(0.10, 5.36), P(0.40, 5.20), P(0.52, 4.98), P(0.40, 4.86), P(0.32, 4.96)], 0.018, 8, 6), FE)] + lanterna_corpo(P(1.18, 5.24), 1.25, "4.2")
    ps += [(v if False else ((vf[0] * np.array([1, 1, -1]) + np.array([0, 0, 13.45]), [q[::-1] for q in vf[1]]), m)) for vf, m in []] + [((np.array(vf[0]) + np.array([0, 0, 7.02]), vf[1]), m) for vf, m in lanterna_corpo((0, 0, 0), 1.65, "4.8")]; grava("f02_poste_largo", lotes(ps))
    # poste da avenida: fuste de ferro, travessa da escada do acendedor e lanterna acesa em cima
    novo(); ps = [(torno([(0, 0), (0.20, 0), (0.20, 0.10), (0.15, 0.14), (0.15, 0.30), (0.17, 0.34), (0.11, 0.46), (0.105, 0.92), (0.125, 0.98), (0.07, 1.06), (0.048, 2.86), (0.075, 2.92), (0.05, 2.98), (0.045, 3.18), (0.085, 3.24), (0.09, 3.34), (0, 3.34)], n=24), FE), (tubo([(-0.34, 0, 2.98), (0.34, 0, 2.98)], 0.014, 8, 0), FE)] + [(esfera((s * 0.35, 0, 2.98), 0.026, 10, 8), FE) for s in (-1, 1)]
    ps += [((np.array(vf[0]) + np.array([0, 0, 4.03]), vf[1]), m) for vf, m in lanterna_corpo((0, 0, 0), 1.18, "3.6")]; grava("f02_poste_rua", lotes(ps))
    # refletor de chão: tripé com garfo (pivô a 1,30 m) e a cabeça solta (origem no pivô, boca para -Y)
    novo(); ps = [(tubo([(0, 0, 0.55), (0, 0, 1.02)], 0.020, 10, 0), FE), (tubo([(0, 0, 0.28), (0, 0, 0.62)], 0.030, 10, 0), FE), (tubo([(-0.24, 0, 1.30), (-0.24, 0, 1.07), (-0.20, 0, 1.02), (0.20, 0, 1.02), (0.24, 0, 1.07), (0.24, 0, 1.30)], 0.013, 8, 3), FE)] + [(tubo([(s * 0.20, 0, 1.30), (s * 0.29, 0, 1.30)], 0.028, 12, 0), FE) for s in (-1, 1)]
    for k in range(3): d = np.array([math.cos(k * TAU / 3 + PI / 2), math.sin(k * TAU / 3 + PI / 2), 0]); U = lambda r, z: tuple(d * r + np.array([0, 0, z])); ps += [(tubo([U(0.03, 0.58), U(0.46, 0.02)], 0.012, 8, 0), FE), (tubo([U(0.03, 0.30), U(0.25, 0.29)], 0.008, 6, 0), FE), (alm(U(0.46, 0.014), (0.07, 0.07, 0.028), 0.01, 0.01), "liso|070709|0.9|0|0")]
    ps += [(alm((0.10, 0.10, 0.09), (0.36, 0.24, 0.13), 0.06, 0.05), "uvn|rough_linen|0.4|8a7c5c|1|0")]; grava("f02_tripe", lotes(ps))
    novo(); gx = lambda vf: girar(vf, X, 90); ps = [(gx(torno([(0, -0.22), (0.09, -0.22), (0.15, -0.15), (0.175, -0.02), (0.175, 0.20), (0.195, 0.21), (0.195, 0.25), (0.168, 0.25), (0.168, 0.19), (0, 0.19)], n=30)), FE), (gx(torno([(0, 0.196), (0.160, 0.196), (0.160, 0.202), (0, 0.206)], n=30)), LUZ_("5.0"))] + [(gx(anel([(0.176, z), (0.190, z + 0.006), (0.176, z + 0.012)], n=30)), FE) for z in (-0.02, 0.03, 0.08, 0.13)]
    ps += [(girar(bx((0, -0.325, s * 0.178), (0.29, 0.15, 0.006)), X, -s * 32, (0, -0.25, s * 0.178)), FE) for s in (-1, 1)] + [(girar(bx((s * 0.178, -0.325, 0), (0.006, 0.15, 0.25)), Z, s * 32, (s * 0.178, -0.25, 0)), FE) for s in (-1, 1)]; grava("f02_refletor_cabeca", lotes(ps))
    # coluna de cartazes (os cartazes entram no jogo, em volta do cilindro de raio 0,72 entre z 0,62 e 2,75)
    novo(); vd = "uvn|painted_plaster_wall|0.9|2e4a40|0.7|0"; ps = [(torno([(0, 0), (0.98, 0), (0.98, 0.10), (0.92, 0.16), (0.90, 0.40), (0.80, 0.48), (0.80, 0.56), (0.725, 0.60), (0.715, 0.62), (0.715, 2.76), (0.80, 2.80), (0.90, 2.90), (0.98, 2.94), (0.98, 3.02), (0.86, 3.08), (0.80, 3.26), (0.62, 3.50), (0.34, 3.66), (0.12, 3.72), (0.08, 3.84), (0, 3.86)], n=48), vd), (esfera((0, 0, 3.93), 0.09, 16, 10), LATAO)] + [(alm((0.93 * math.cos(a), 0.93 * math.sin(a), 2.86), (0.09, 0.09, 0.13), 0.02, 0.02), vd) for a in np.arange(12) * TAU / 12] + [(torno([(0.905, 0.27), (0.915, 0.30), (0.905, 0.33)], n=48), LATAO)]; grava("f02_coluna_cartaz", lotes(ps))
    # bomba d'água manual com tina
    novo(); ps = [(torno([(0, 0), (0.17, 0), (0.17, 0.04), (0.10, 0.08), (0.075, 0.12), (0.075, 0.82), (0.11, 0.86), (0.11, 1.22), (0.13, 1.25), (0.06, 1.32), (0, 1.33)], n=20), "liso|34584a|0.45|0.35|0"), (tubo([(0, -0.06, 1.02), (0, -0.26, 1.06), (0, -0.34, 0.98), (0, -0.35, 0.90)], 0.035, 10, 5), "liso|34584a|0.45|0.35|0"), (tubo([(0, 0.02, 1.30), (0, 0.10, 1.44), (0, 0.42, 1.30), (0, 0.62, 0.92)], 0.017, 8, 5), FE), (tubo([(0, 0, 1.28), (0, 0, 1.44), (0, 0.10, 1.44)], 0.011, 7, 0), FE), (alm((0, 0, -0.02), (0.60, 0.60, 0.10), 0.02, 0.015), PEDC)]
    ps += [(loft([[((sx * (0.40 - e) + 0), -0.62 + sy * (0.30 - e), z) for sx, sy in ((-1, -1), (1, -1), (1, 1), (-1, 1))] for e, z in ((0.0, 0.0), (0.0, 0.42), (0.07, 0.42), (0.07, 0.10))], True, (True, True)), PEDC)]; grava("f02_bomba_mao", lotes(ps))
    # trilho no chão, em volta de cada casa que se mexe: cantoneira com parafusos e listra de aviso gasta
    novo(); ps = [(bx((0, s * 0.86, 0.006), (2.52, 0.10, 0.014)), "liso|4a4f52|0.38|0.7|0") for s in (-1, 1)] + [(bx((s * 1.21, 0, 0.006), (0.10, 1.62, 0.014)), "liso|4a4f52|0.38|0.7|0") for s in (-1, 1)] + [(esfera((x, s * 0.86, 0.012), (0.018, 0.018, 0.010), 8, 5), ACO) for s in (-1, 1) for x in np.linspace(-1.15, 1.15, 8)] + [(loft([[(x, s * 0.815, 0.0145), (x + 0.10, s * 0.815, 0.0145)], [(x + 0.07, s * 0.905, 0.0145), (x + 0.17, s * 0.905, 0.0145)]][::s], False), "liso|b8902c|0.7|0|0") for s in (-1, 1) for x in np.arange(-1.2, 1.05, 0.22)]; ps = [(par(v) if "b8902c" in m else v, m) for v, m in ps]; grava("f02_trilho_casa", lotes(ps))


# ------------------------------------------------------------------ dentro das casas
def atelie():
    novo(); m = MAD("a07a50"); T = 14; ps = [(girar(alm((0, 0, 1.00), (1.50, 0.95, 0.035), 0.012, 0.008), X, T, (0, 0, 1.00)), "uvn|plywood|1.0|e2c79a|0.6|0"), (girar(bx((0, -0.455, 1.030), (1.46, 0.030, 0.026)), X, T, (0, 0, 1.00)), m)]                                                  # prancheta inclinada
    ps += [(loft([[(s * 0.60 + u * 0.028, y + v * 0.03, z) for u, v in ((-1, -1), (1, -1), (1, 1), (-1, 1))] for y, z in ((-0.40, 0.0), (0.02, 0.96))], True, (True, True)), m) for s in (-1, 1)] + [(loft([[(s * 0.60 + u * 0.028, y + v * 0.03, z) for u, v in ((-1, -1), (1, -1), (1, 1), (-1, 1))] for y, z in ((0.42, 0.0), (0.0, 0.96))], True, (True, True)), m) for s in (-1, 1)] + [(bx((0, 0.10, 0.70), (1.20, 0.04, 0.07)), m), (bx((0, -0.30, 0.22), (1.20, 0.04, 0.07)), m)]
    ps += [(girar(bx((0.10, 0.05, 1.022), (1.05, 0.032, 0.008)), X, T, (0, 0, 1.00)), "liso|d8b05a|0.5|0|0"), (girar(bx((-0.44, 0.05, 1.022), (0.03, 0.30, 0.010)), X, T, (0, 0, 1.00)), "liso|d8b05a|0.5|0|0")]; grava("f02_prancheta", lotes(ps))
    novo(); c = MAD("7a5636", 1.0); W, D, H = 1.35, 0.95, 0.98; ps = [(bx((0, 0, H / 2 + 0.05), (W, D, H - 0.06)), c), (alm((0, 0, H + 0.045), (W + 0.06, D + 0.06, 0.05), 0.01, 0.010), c), (bx((0, 0.02, 0.04), (W - 0.08, D - 0.08, 0.08)), "liso|1c1510|0.9|0|0")]                                                     # mapoteca: dez gavetas rasas
    for i in range(10): z = 0.135 + 0.089 * i; ps += [(alm((0, -D / 2 - 0.010, z), (W - 0.08, 0.022, 0.078), 0.006, 0.005), c)] + [(tubo([(x - 0.05, -D / 2 - 0.022, z + 0.008), (x - 0.05, -D / 2 - 0.045, z - 0.006), (x + 0.05, -D / 2 - 0.045, z - 0.006), (x + 0.05, -D / 2 - 0.022, z + 0.008)], 0.006, 6, 3), LATAO) for x in (-0.38, 0.38)] + [(bx((0, -D / 2 - 0.023, z), (0.11, 0.004, 0.034)), "liso|e8e0cc|0.8|0|0")]
    grava("f02_mapoteca", lotes(ps))
    novo(); v, f = torno([(0.034, -0.20), (0.034, 0.20)], n=18); keep = girar((v, f), Y, 90); ps = [(tubo([(0, 0.0, 0.0), (0, -0.10, 0.10), (0, -0.20, 0.12), (0, -0.24, 0.06)], 0.009, 8, 5), LATAO), (alm((0, -0.006, 0.0), (0.09, 0.012, 0.05), 0.01, 0.004), LATAO), (loft([[(x, -0.24 + 0.045 * math.cos(t), 0.03 + 0.045 * math.sin(t)) for t in np.linspace(-0.35, PI + 0.35, 13)] for x in (-0.23, 0.23)], False), LATAO), (tubo([(-0.20, -0.24, 0.028), (0.20, -0.24, 0.028)], 0.016, 10, 0), LUZ_("3.6"))]; ps[2] = (par(ps[2][0]), LATAO); grava("f02_luz_quadro", lotes(ps))
    novo(); ps = [(bx((s * 0.24, 0, 0.12), (0.05, 0.07, 0.24)), FE) for s in (-1, 1)] + [(bx((s * 0.24, 0, 0.0), (0.09, 0.16, 0.014)), FE) for s in (-1, 1)]; v, f = torno([(0, -0.215), (0.06, -0.215), (0.06, 0.215), (0, 0.215)], n=20); v, f = girar((v, f), Y, 90); ps += [((v + [0, 0, 0.20], f), "liso|8a6a44|0.6|0|0"), (tubo([(-0.27, 0, 0.20), (0.27, 0, 0.20)], 0.014, 8, 0), ACO)]; grava("f02_rolo_teto", lotes([((np.array(vf[0]) * [1, 1, -1], [q[::-1] for q in vf[1]]), m) for vf, m in ps]))          # pendurado: origem no teto
    novo(); am = "liso|c8a040|0.5|0.2|0"; ps = []; g = np.random.default_rng(8)                                                                                                                                                                 # monte de papel contínuo dobrado em sanfona
    for i in range(46): z = 0.006 + i * 0.0085; a, b = (g.normal(0, 0.016) for _ in range(2)); t = g.normal(0, 3.2); v, f = bx((a, b, z), (0.31, 0.40, 0.004)); ps.append((girar((v, f), Z, t), "liso|%s|0.95|0|0" % ("e6dec6" if i % 3 else "d8cfb4")))
    grava("f02_sanfona", lotes(ps))


def quintal():
    novo(); ps = [(alm((0, 0, 1.25), (0.085, 0.085, 2.5), 0.01, 0.008), MAD("8a7458", 0.7)), (alm((0, 0, 2.42), (1.30, 0.07, 0.09), 0.01, 0.008), MAD("8a7458", 0.7)), (tubo([(-0.42, 0, 2.38), (0, 0, 1.98)], 0.022, 6, 0), MAD("8a7458", 0.7)), (tubo([(0.42, 0, 2.38), (0, 0, 1.98)], 0.022, 6, 0), MAD("8a7458", 0.7)), (alm((0, 0, 0.03), (0.42, 0.42, 0.10), 0.03, 0.02), PEDC)] + [(tubo([(x, -0.045, 2.47), (x, -0.045, 2.52), (x, 0.045, 2.52), (x, 0.045, 2.47)], 0.007, 6, 3), FE) for x in (-0.55, -0.2, 0.2, 0.55)]; grava("f02_varal_poste", lotes(ps))
    novo(); W = 1.45; ps = [(bx((0, 0.0, 0.80), (W, 0.62, 0.05)), PEDC)] + [(bx((s * (W / 2 - 0.05), 0, 0.40), (0.10, 0.58, 0.80)), PEDC) for s in (-1, 1)] + [(bx((0, 0.295, 1.02), (W, 0.035, 0.42)), "uvn|long_white_tiles|0.9|dfe4de|0.8|0")]                                                                 # tanque de lavar roupa: cuba e esfregador
    ps += [(bx((-0.36, s * 0.27, 0.93), (0.66, 0.06, 0.22)), PEDC) for s in (-1, 1)] + [(bx((-0.36 + s * 0.31, 0, 0.93), (0.05, 0.50, 0.22)), PEDC) for s in (-1, 1)] + [(bx((-0.36, 0, 0.90), (0.58, 0.48, 0.01)), "liso|5a7a82|0.08|0.1|0")]
    ps += [(girar(bx((0.36, 0, 0.93), (0.60, 0.54, 0.05)), X, 13, (0.36, 0, 0.93)), PEDC)] + [(girar(tubo([(0.08, y, 0.962), (0.64, y, 0.962)], 0.011, 6, 0), X, 13, (0.36, 0, 0.93)), PEDC) for y in np.arange(-0.22, 0.23, 0.044)] + [(tubo([(-0.36, 0.28, 1.14), (-0.36, 0.15, 1.17), (-0.36, 0.10, 1.10)], 0.016, 9, 4), LATAO), (tubo([(-0.40, 0.20, 1.20), (-0.32, 0.20, 1.20)], 0.009, 6, 0), LATAO), (alm((0.56, -0.12, 0.99), (0.11, 0.07, 0.035), 0.015, 0.010), "liso|c8b46a|0.6|0|0")]; grava("f02_tanque_roupa", lotes(ps))
    novo(); ps = [(tubo([(0, -0.012, 0.0), (0, 0.004, 0.045), (0, 0.010, 0.085)], 0.0065, 4, 3), "liso|c8a878|0.8|0|0"), (tubo([(0, 0.012, 0.0), (0, -0.004, 0.045), (0, -0.010, 0.085)], 0.0065, 4, 3), "liso|c8a878|0.8|0|0"), (tubo([(-0.010, 0, 0.045), (0.010, 0, 0.045)], 0.005, 6, 0), ACO)]; grava("f02_prendedor", lotes(ps))
    # escada de madeira que desce do teto de 6 m (sótão da casa das máquinas): caixilho, tampa e dois lances
    H = 6.0; md, al = "uv|plywood|1.1|c89c66|1|0", MAD("8a6038", 1.0); novo(); grava("f02_alcapao_vila", lotes([(bx((s * 0.80, 0, H - 0.04), (0.10, 2.90, 0.20)), al) for s in (-1, 1)] + [(bx((0, s * 1.40, H - 0.04), (1.70, 0.10, 0.20)), al) for s in (-1, 1)]))
    novo(); grava("f02_tampa_vila", lotes([(bx((0, -1.32, 0.0), (1.46, 2.64, 0.035)), md), (bx((0, -0.40, -0.035), (1.36, 0.10, 0.04)), al), (bx((0, -2.30, -0.035), (1.36, 0.10, 0.04)), al), (tubo([(0, -2.50, -0.02), (0, -2.50, -0.10)], 0.008, 6, 0), LATAO), (torno([(0.030, -0.012), (0.036, 0.0), (0.030, 0.012)], (0, -2.50, -0.11), 14), LATAO)]))
    novo(); p0, p1 = np.array([0, -2.10, 0.0]), np.array([0, 0.95, H]); d = (p1 - p0) / np.linalg.norm(p1 - p0); ps = []
    for s in (-1, 1): ps += [(loft([[c + [s * 0.42 + u * 0.022, 0, 0] + np.array([0, v * 0.07 * d[2], -v * 0.07 * d[1]]) for u, v in ((-1, -1), (1, -1), (1, 1), (-1, 1))] for c in (p0, p1)], True, (True, True)), md), (tubo([p0 + (p1 - p0) * 0.10 + [s * 0.42, -0.30, 0.55], p0 + (p1 - p0) * 0.86 + [s * 0.42, -0.30, 0.55]], 0.022, 8, 0), al)] + [(tubo([p0 + (p1 - p0) * t + [s * 0.42, 0, 0], p0 + (p1 - p0) * t + [s * 0.42, -0.30, 0.55]], 0.014, 7, 0), al) for t in (0.12, 0.48, 0.84)]
    for k in range(22): c = p0 + (p1 - p0) * ((k + 0.8) / 22.4); ps.append((bx(c, (0.82, 0.16, 0.030)), md))
    grava("f02_escada_vila", lotes(ps))


def escritorio():
    # mesa de datilografia de carvalho: dois pés com três gavetas, tampo com filete e poço das pernas
    novo(); c = "uv|plywood|1.0|a8743e|0.75|0"; W, D, H = 1.36, 0.72, 0.74; ps = [(alm((0, 0, H), (W + 0.06, D + 0.06, 0.045), 0.012, 0.012), c), (bx((0, D / 2 - 0.03, 0.46), (W - 0.70, 0.02, 0.50)), c)]
    for s in (-1, 1):
        x = s * (W / 2 - 0.20); ps += [(bx((x, 0, 0.40), (0.38, D - 0.06, 0.62)), c), (bx((x, 0, 0.045), (0.36, D - 0.10, 0.09)), "liso|1c1510|0.9|0|0")]
        for i, zz in enumerate((0.62, 0.43, 0.22)): h = 0.15 if i < 2 else 0.22; ps += [(alm((x, -D / 2 + 0.022, zz), (0.34, 0.022, h), 0.008, 0.006), c), (tubo([(x - 0.045, -D / 2 + 0.008, zz + 0.01), (x - 0.045, -D / 2 - 0.016, zz - 0.004), (x + 0.045, -D / 2 - 0.016, zz - 0.004), (x + 0.045, -D / 2 + 0.008, zz + 0.01)], 0.006, 6, 3), LATAO), (bx((x, -D / 2 + 0.008, zz + 0.045), (0.08, 0.003, 0.026)), "liso|e8e0cc|0.8|0|0")]
    ps.append((alm((0, -D / 2 + 0.03, 0.655), (W - 0.80, 0.022, 0.09), 0.008, 0.006), c)); grava("f02_mesa_datilo", lotes(ps))
    # prensa de carimbo: base de madeira, C de ferro, êmbolo e bola de latão
    novo(); vd = "liso|1f3a30|0.38|0.35|0"; ps = [(alm((0, 0, 0.022), (0.24, 0.32, 0.044), 0.01, 0.008), MAD("7a5636", 0.6)), (alm((0, 0.02, 0.055), (0.16, 0.22, 0.024), 0.01, 0.006), vd)]
    ps += [(loft([[(sx * 0.024, y + sy * 0.026, z) for sx, sy in ((-1, -1), (1, -1), (1, 1), (-1, 1))] for y, z in ((0.10, 0.06), (0.115, 0.18), (0.10, 0.30), (0.05, 0.36))], True, (True, True)), vd), (alm((0, 0.0, 0.365), (0.055, 0.15, 0.050), 0.012, 0.01), vd), (tubo([(0, -0.045, 0.16), (0, -0.045, 0.47)], 0.013, 10, 0), CROMO), (esfera((0, -0.045, 0.50), 0.034, 16, 10), LATAO), (torno([(0.045, 0.125), (0.045, 0.155), (0.02, 0.17), (0, 0.17)], (0, -0.045, 0), 22), CROMO), (torno([(0, 0.112), (0.040, 0.112), (0.040, 0.128), (0, 0.128)], (0, -0.045, 0), 22), "liso|7a1c18|0.7|0|0")]
    ps += [(alm((0.20, -0.03, 0.012), (0.13, 0.09, 0.024), 0.008, 0.005), "liso|20262c|0.4|0.4|0"), (bx((0.20, -0.03, 0.026), (0.11, 0.07, 0.006)), "liso|6a1410|0.55|0|0")]; grava("f02_carimbo", lotes(ps))
    # sino da torre: pendurado pelo eixo (origem = eixo), com badalo e jugo de madeira
    novo(); br = "liso|9a7430|0.32|0.85|0"; pf_ = [(0.0, -0.24), (0.14, -0.245), (0.26, -0.28), (0.33, -0.36), (0.37, -0.50), (0.42, -0.78), (0.50, -1.04), (0.60, -1.24), (0.66, -1.36), (0.665, -1.40), (0.60, -1.40), (0.54, -1.30), (0.44, -1.06), (0.36, -0.80), (0.31, -0.50), (0.26, -0.38), (0.0, -0.33)]
    ps = [(torno(pf_[::-1], n=56), br)] + [(anel([(r_, z), (r_ + 0.016, z + 0.012), (r_, z + 0.024)], n=56), br) for r_, z in ((0.376, -0.54), (0.488, -1.02), (0.598, -1.25))] + [(tubo([(0, 0, -0.33), (0, 0, -1.20)], 0.020, 8, 0), FE), (esfera((0, 0, -1.26), (0.095, 0.095, 0.115), 18, 12), FE)]
    ps += [(alm((0, 0, 0.0), (1.30, 0.20, 0.20), 0.03, 0.02), MAD("7a5636", 0.9))] + [(tubo([(s * 0.12, 0.06 * t, -0.27), (s * 0.13, 0.06 * t, -0.08)], 0.020, 7, 0), FE) for s in (-1, 1) for t in (-1, 1)] + [(tubo([(s * 0.65, 0, 0), (s * 0.86, 0, 0)], 0.035, 12, 0), ACO) for s in (-1, 1)] + [(bx((s * 0.36, 0, 0), (0.05, 0.215, 0.215)), FE) for s in (-1, 1)]; grava("f02_sino_torre", lotes(ps))
    # escora de cenário: triângulo de sarrafo com dois sacos de areia (vai atrás de cada casa)
    novo(); t = "uv|plywood|0.9|c8a270|1|0"; ps = [(bx((0, 0.03, 1.55), (0.05, 0.06, 3.10)), t), (bx((0, 0.72, 0.03), (0.05, 1.42, 0.06)), t), (loft([[(u * 0.025, y + v * 0.03, z) for u, v in ((-1, -1), (1, -1), (1, 1), (-1, 1))] for y, z in ((0.05, 2.75), (1.34, 0.05))], True, (True, True)), t), (loft([[(u * 0.022, y + v * 0.022, z) for u, v in ((-1, -1), (1, -1), (1, 1), (-1, 1))] for y, z in ((0.05, 1.30), (0.68, 1.36))], True, (True, True)), t)]
    ps += [(alm((0.02 * k, 1.02 + 0.03 * k, 0.12 + 0.15 * k), (0.52 - 0.05 * k, 0.30, 0.16), 0.07, 0.06), "uvn|rough_linen|0.4|8a7c5c|1|0") for k in range(2)]; grava("f02_escora", lotes(ps))
    # contrapeso e roldana das casas (casa de máquinas à vista, no avesso da vila)
    novo(); fe = "liso|3c4246|0.5|0.6|0"; ps = [(bx((s * 0.42, 0, 1.7), (0.10, 0.12, 3.4)), fe) for s in (-1, 1)] + [(bx((0, 0, 3.42), (1.0, 0.16, 0.14)), fe), (bx((0, 0, 0.05), (1.1, 0.5, 0.10)), "uvn|concrete_wall_006|1.0|a8a89c|1|0")] + [(alm((0, 0, 0.62 + 0.17 * k), (0.66, 0.22, 0.155), 0.01, 0.01), "uvn|concrete_wall_006|0.7|%s|1|0" % ("8c8a80" if k % 2 else "9a988c")) for k in range(6)] + [(tubo([(x, 0, 1.6), (x, 0, 3.34)], 0.012, 6, 0), ACO) for x in (-0.16, 0.16)]
    v, f = torno([(0.05, -0.035), (0.20, -0.035), (0.17, 0.0), (0.20, 0.035), (0.05, 0.035)], n=26); v, f = girar((v, f), X, 90); ps += [((v + [0, 0, 3.66], f), "liso|b8902c|0.5|0.3|0"), (tubo([(0, -0.10, 3.66), (0, 0.10, 3.66)], 0.03, 10, 0), ACO)]; grava("f02_contrapeso", lotes(ps))


VILA = dict(janelas=janelas, portas=portas, rua=rua, atelie=atelie, quintal=quintal, escritorio=escritorio)
if __name__ == "__main__":
    import traceback
    from modL_piscinas import disco
    globals()["disco"] = disco
    for n in ([x for x in sys.argv[sys.argv.index("--") + 1:]] if "--" in sys.argv else []) or list(VILA):
        try: VILA[n]()
        except Exception: traceback.print_exc(); print("[cri4] FALHOU", n, flush=True)
