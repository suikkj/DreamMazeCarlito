# -*- coding: utf-8 -*-
"""Escola noturna (andar 7): casas da rua, fachada, torre do relógio, salas, refeitório, viveiro e teatro.  Saída: assets/fita02/mod/f02_*.glb
  blender -b --factory-startup --python tools/fita02/blender/modJ_escola.py -- [nomes]
Frente das peças = -Y (vira +Z no Godot)."""
import os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from modI_hotel import *

def REB(h, m=2.6): return "uvn|painted_plaster_wall|%s|%s|1|0" % (m, h)
def TIJ(h, m=2.2): return "uvn|dark_brick_wall|%s|%s|1|0" % (m, h)
PEDRA, TELHA, FERRO, VID_N = "uvn|concrete_wall_006|2.0|c4bcaa|1|0", "uvn|roof_slates_02|1.4|7a5a50|1|0", "liso|1c2024|0.42|0.55|0", "liso|0c121b|0.06|0.30|0"
ACESA, TVAZ, MADB, GIZ = "liso|ffc878|0.6|0|1.5", "liso|7fa8e8|0.5|0|1.1", "uv|plywood|1.1|d9b98c|1|0", "liso|eceadf|0.9|0|0"


def muro(W, H, esp, vaos, y0=0.0, z0=0.0, x0=0.0):
    """parede de frente para -Y com buracos de verdade. vaos = [(cx, z, w, h)] a partir de (x0, z0)"""
    xs = sorted({-W / 2, W / 2} | {v[0] - v[2] / 2 for v in vaos} | {v[0] + v[2] / 2 for v in vaos}); zs = sorted({0.0, H} | {v[1] for v in vaos} | {v[1] + v[3] for v in vaos}); ps = []
    for a, b in zip(xs[:-1], xs[1:]):
        if b - a < 1e-4: continue
        cx, ini = (a + b) / 2, None
        for j in range(len(zs) - 1):
            cz = (zs[j] + zs[j + 1]) / 2; cheio = not any(abs(cx - v[0]) < v[2] / 2 and v[1] < cz < v[1] + v[3] for v in vaos)
            if cheio and ini is None: ini = zs[j]
            if ini is not None and (not cheio or j == len(zs) - 2): t = zs[j + 1] if cheio else zs[j]; ps.append(bx((x0 + cx, y0 + esp / 2, z0 + (ini + t) / 2), (b - a, esp, t - ini))); ini = None
    return une(*ps)


def janela(cx, z, w, h, y, esp, fr, vid=VID_N, nx=2, nz=2, cort=None, veneziana=None, peitoril=PEDRA):
    """janela num vão: caixilho recuado, vidro, cortina, peitoril e folhas de veneziana abertas"""
    yv = y + esp * 0.62; b = 0.055; ps = [(bx((cx + s * (w / 2 - b / 2), yv, z + h / 2), (b, 0.07, h)), fr) for s in (-1, 1)] + [(bx((cx, yv, z + q), (w, 0.07, b)), fr) for q in (b / 2, h - b / 2)]
    ps += [(bx((cx - w / 2 + w * i / nx, yv, z + h / 2), (0.030, 0.045, h)), fr) for i in range(1, nx)] + [(bx((cx, yv, z + h * j / nz), (w, 0.045, 0.030)), fr) for j in range(1, nz)] + [(bx((cx, yv + 0.012, z + h / 2), (w, 0.008, h)), vid)]
    if peitoril: ps.append((alm((cx, y - 0.03, z - 0.045), (w + 0.22, 0.24, 0.09), 0.02, 0.012), peitoril))
    if cort:
        for s in (-1, 1): n = 22; u = np.linspace(0, 1, n); xx = cx + s * (w / 2 - u * w * 0.30); yy = yv + 0.07 + 0.022 * np.sin(u * 34); ps.append((par(loft([np.column_stack([xx, yy, np.full(n, q)]) for q in (z, z + h)], False)), cort))
    if veneziana:
        for s in (-1, 1):
            x = cx + s * (w / 2 + w / 4 + 0.03); ps += [(bx((x + t * (w / 4 - 0.03), y - 0.025, z + h / 2), (0.06, 0.045, h)), veneziana) for t in (-1, 1)] + [(bx((x, y - 0.025, z + q), (w / 2, 0.045, 0.07)), veneziana) for q in (0.035, h / 2, h - 0.035)]
            for k in range(int(h / 0.075)): zz = z + 0.09 + k * 0.075; (abs(zz - z - h / 2) > 0.05 and zz < z + h - 0.09) and ps.append((girar(bx((x, y - 0.025, zz), (w / 2 - 0.10, 0.010, 0.070)), X, 38, (x, y - 0.025, zz)), veneziana))
    return ps


def porta_rua(cx, w, h, y, esp, cor, vidro=None, lamp=True):
    yv = y + esp * 0.55; ps = [(bx((cx, yv, h / 2), (w, 0.05, h)), cor)] + [(bx((cx + s * (w / 2 + 0.05), y - 0.012, h / 2 + 0.03), (0.12, 0.06, h + 0.06)), PEDRA) for s in (-1, 1)] + [(bx((cx, y - 0.02, h + 0.08), (w + 0.34, 0.09, 0.14)), PEDRA)]
    for zz, hh in ((0.42, 0.55), (1.05, 0.46), (1.66, 0.52)):
        for s in (-1, 1): v = vidro and zz > 1.5; ps.append((alm((cx + s * w * 0.23, yv - 0.028, zz), (w * 0.34, 0.022, hh), 0.012, 0.008), vidro if v else cor))
    ps += [(esfera((cx + w * 0.38, yv - 0.07, 1.02), 0.032, 14, 9), LATAO), (alm((cx, y - 0.24, 0.07), (w + 0.5, 0.50, 0.14), 0.02, 0.012), PEDRA)]
    if lamp: ps += [(tubo([(cx, y, h + 0.36), (cx, y - 0.16, h + 0.42), (cx, y - 0.20, h + 0.36)], 0.012, 8, 4), FERRO), (torno([(0.02, 0.10), (0.085, 0.02), (0.07, -0.10), (0, -0.12)][::-1], (cx, y - 0.20, h + 0.24), 10), "liso|ffdba0|0.5|0|0.0")]
    return ps


def telhado(W, prof, inc, y, z, m=TELHA, passo=0.21):
    """água da frente: sobe para +Y a partir do beiral em (y, z), com telha de capa e canal"""
    c, s = math.cos(math.radians(inc)), math.sin(math.radians(inc)); n = int(W / passo); ps = [(girar(bx((0, prof / 2, 0), (W, prof, 0.05)), X, inc), m)]
    for i in range(n):
        x = -W / 2 + (i + 0.5) * W / n; a = np.linspace(0, PI, 7); ps.append((loft([[(x + 0.075 * math.cos(t), q, 0.02 + 0.055 * math.sin(t)) for t in a] for q in (-0.03, prof)][::-1], False), m)); ps[-1] = (girar(ps[-1][0], X, inc), m)
        ps.append((girar(loft([[(x + 0.075 * k * math.cos(t), -0.03, 0.02 + 0.055 * k * math.sin(t)) for t in a] for k in (1.0, 0.72)], False), X, inc), m))
    ps = [((v + [0, y, z], f), q) for (v, f), q in ps]; ps += [(tubo([(-W / 2, y - 0.07, z - 0.02), (W / 2, y - 0.07, z - 0.03)], 0.055, 9, 0), "liso|5a6064|0.45|0.4|0"), (tubo([(W / 2 - 0.22, y - 0.05, z - 0.04), (W / 2 - 0.22, y + 0.30, z - 0.35), (W / 2 - 0.22, y + 0.30, 0.15), (W / 2 - 0.22, y + 0.16, 0.06)], 0.042, 9, 3), "liso|5a6064|0.45|0.4|0")]; return ps


# ------------------------------------------------------------------ casas da rua (origem: meio da fachada, no chão; corpo para +Y)
def casa_a():
    """sobrado de tijolo: porta à esquerda, janela embaixo, duas em cima (uma acesa)"""
    C1.cena_nova(); W, H, E = 9.6, 6.1, 0.34; J = [(1.0, 0.95, 1.9, 1.45), (3.2, 0.95, 1.1, 1.45), (-2.2, 3.75, 1.25, 1.5), (0.4, 3.75, 1.25, 1.5), (3.0, 3.75, 1.25, 1.5)]; fr = "liso|d8cdb4|0.55|0|0"
    ps = [(muro(W, H, E, J + [(-2.9, 0, 1.0, 2.15)]), TIJ("b08a72")), (bx((0, -0.03, 0.22), (W + 0.02, 0.08, 0.44)), PEDRA), (bx((0, -0.03, 3.22), (W + 0.02, 0.09, 0.16)), PEDRA)]
    for i, (x, z, w, h) in enumerate(J): ps += janela(x, z, w, h, 0, E, fr, ACESA if i == 3 else VID_N, 3 if w > 1.5 else 2, 2, "uvn|rough_linen|0.5|%s|1|0" % ("d8b080" if i == 3 else "8a8274"), "liso|3f5a4c|0.6|0|0" if z > 3 else None)
    ps += porta_rua(-2.9, 1.0, 2.15, 0, E, "liso|6a2a26|0.45|0|0", ACESA) + telhado(W + 0.7, 3.6, 30, -0.55, H - 0.04) + [(bx((3.2, 2.2, H + 1.6), (0.8, 0.6, 1.8)), TIJ("9a7664")), (bx((3.2, 2.2, H + 2.54), (0.96, 0.76, 0.12)), PEDRA), (bx((0, E + 0.9, 3.0), (W, 1.7, 5.9)), "liso|0a0b0d|1|0|0")]
    ps += [(alm((1.0, -0.17, 0.80), (1.9, 0.26, 0.22), 0.02, 0.012), MADB)] + [(esfera((0.2 + 0.2 * k, -0.18, 0.97 + 0.03 * math.sin(k * 2)), (0.12, 0.10, 0.10), 9, 6), "liso|35502e|0.8|0|0") for k in range(9)] + [(esfera((0.25 + 0.31 * k, -0.24, 1.05), 0.035, 7, 5), "liso|d8862e|0.7|0|0") for k in range(6)]; grava("f02_casa_a", lotes(ps))


def casa_b():
    """casa térrea de frontão, com alpendre e portão de garagem"""
    C1.cena_nova(); W, H, E = 10.4, 3.5, 0.32; J = [(-1.1, 0.9, 1.7, 1.4)]; fr = "liso|efe6d0|0.5|0|0"; rb = REB("c9b48c"); ps = [(muro(W, H, E, J + [(-3.6, 0, 1.0, 2.1), (3.1, 0, 2.9, 2.35)]), rb)]
    ps.append((loft([[(-W / 2, 0, H), (W / 2, 0, H), (0.0, 0, H + 2.7)], [(-W / 2, E, H), (W / 2, E, H), (0.0, E, H + 2.7)]], True, (True, True)), rb)); ps += janela(-1.1, 0.9, 1.7, 1.4, 0, E, fr, VID_N, 3, 2, "uvn|rough_linen|0.5|9a9080|1|0", "liso|6a4a34|0.6|0|0") + porta_rua(-3.6, 1.0, 2.1, 0, E, "liso|3a4a5a|0.45|0|0")
    ps += [(torno([(0, 0), (0.42, 0), (0.42, 0.05), (0, 0.05)], n=28), VID_N)]; ps[-1] = ((girar(ps[-1][0], X, 90)[0] + [0, -0.01, H + 1.15], ps[-1][0][1]), VID_N); ps += [(tubo([(0.45 * math.cos(a), -0.02, H + 1.15 + 0.45 * math.sin(a)) for a in np.arange(26) * TAU / 26], 0.045, 7, 1, True), PEDRA)]
    for s in (-1, 1): L = math.hypot(W / 2 + 0.5, 2.7 + 0.26); an = math.degrees(math.atan2(2.7, W / 2)); q = bx((s * L / 2, 0.55, 0.05), (L, 2.6, 0.09)); v, f = girar(q, Y, s * an); ps.append(((v + [0, 0, H + 2.72], f), TELHA)); q = bx((s * L / 2, -0.76, 0.0), (L, 0.05, 0.22)); v, f = girar(q, Y, s * an); ps.append(((v + [0, 0, H + 2.72], f), fr))
    for k in range(12): ps.append((bx((3.1, E * 0.6, 0.10 + k * 0.195), (2.9, 0.05, 0.185)), "liso|7a8288|0.5|0.3|0"))
    ps += [(bx((-2.5, -1.15, 2.72), (5.2, 2.5, 0.10)), TELHA), (bx((-2.5, -2.32, 2.62), (5.2, 0.12, 0.16)), fr)] + [(torno([(0.10, 0), (0.10, 0.1), (0.065, 0.16), (0.055, 2.4), (0.09, 2.48), (0.09, 2.56)], (x, -2.28, 0), 14), fr) for x in (-4.95, -2.5, -0.05)]
    ps += [(bx((x, -2.3, 0.40), (w, 0.14, 0.80)), rb) for x, w in ((-1.28, 2.35),)] + [(bx((-1.28, -2.3, 0.83), (2.45, 0.22, 0.07)), PEDRA), (bx((-2.5, -1.15, 0.05), (5.2, 2.5, 0.10)), "uvn|square_tiles|0.9|9a8a78|1|0"), (bx((0, E + 0.9, 1.7), (W, 1.7, 3.3)), "liso|0a0b0d|1|0|0")]; grava("f02_casa_b", lotes(ps))


def casa_c():
    """sobrado de reboco com sacada de ferro e platibanda"""
    C1.cena_nova(); W, H, E = 9.8, 7.2, 0.36; J = [(-2.7, 0.95, 1.5, 1.5), (3.0, 0.95, 1.5, 1.5), (-3.2, 4.0, 1.2, 1.6), (3.2, 4.0, 1.2, 1.6)]; fr, rb = "liso|5a4030|0.5|0|0", REB("9fae9c"); ps = [(muro(W, H, E, J + [(0.3, 0, 1.1, 2.25), (0.0, 3.40, 2.0, 2.25)]), rb)]
    for i, (x, z, w, h) in enumerate(J): ps += janela(x, z, w, h, 0, E, fr, TVAZ if i == 3 else VID_N, 2, 3, "uvn|rough_linen|0.5|%s|1|0" % ("6a7a94" if i == 3 else "a89a88"))
    ps += porta_rua(0.3, 1.1, 2.25, 0, E, "liso|4a3424|0.45|0|0", VID_N) + janela(0, 3.40, 2.0, 2.25, 0, E, fr, VID_N, 4, 3, "uvn|rough_linen|0.5|b8a48a|1|0", None, None)
    a = np.linspace(PI, TAU, 26); arc = lambda R, z: [(R * math.cos(t), R * 0.62 * math.sin(t), z) for t in a]; ps += [(loft([arc(1.75, 3.22), arc(1.75, 3.36)], False), PEDRA), (loft([[(0, 0, 3.36)] * 26, arc(1.75, 3.36)], False), PEDRA), (loft([arc(1.75, 3.22), [(0, 0, 3.22)] * 26], False), PEDRA)]
    ps += [(tubo(arc(1.66, z), r, 7, 0), FERRO) for z, r in ((3.44, 0.016), (4.30, 0.024))] + [(tubo([(1.66 * math.cos(t), 1.03 * math.sin(t), 3.44), (1.66 * math.cos(t) * 1.04, 1.03 * math.sin(t) * 1.04, 3.80), (1.66 * math.cos(t), 1.03 * math.sin(t), 4.30)], 0.008, 5, 3), FERRO) for t in np.linspace(PI, TAU, 30)]
    ps += [(bx((0, -0.04, z), (W + 0.04, 0.12, h)), PEDRA) for z, h in ((0.25, 0.5), (3.14, 0.14), (6.35, 0.16), (H - 0.06, 0.20))] + [(bx((x, -0.03, 3.6), (0.30, 0.08, 6.9)), PEDRA) for x in (-W / 2 + 0.15, W / 2 - 0.15)]
    for x in np.linspace(-W / 2 + 0.6, W / 2 - 0.6, 9): ps.append((torno([(0, H), (0.12, H), (0.09, H + 0.06), (0.15, H + 0.20), (0.05, H + 0.36), (0.07, H + 0.40), (0, H + 0.48)], (x, 0.12, 0), 12), PEDRA))
    ps.append((bx((0, E + 0.9, 3.5), (W, 1.7, 6.9)), "liso|0a0b0d|1|0|0")); grava("f02_casa_c", lotes(ps))


def casa_d():
    """loja embaixo (porta de aço, toldo) e três janelas em cima"""
    C1.cena_nova(); W, H, E = 10.0, 6.5, 0.34; J = [(-3.0, 3.9, 1.2, 1.55), (0.0, 3.9, 1.2, 1.55), (3.0, 3.9, 1.2, 1.55)]; fr, rb = "liso|e4dac4|0.5|0|0", REB("b87a62"); ps = [(muro(W, H, E, J + [(-1.2, 0.0, 5.6, 2.7), (3.6, 0, 1.0, 2.15)]), rb)]
    for x, z, w, h in J: ps += janela(x, z, w, h, 0, E, fr, VID_N, 2, 2, "uvn|rough_linen|0.5|7a7466|1|0", "liso|4a5a6a|0.6|0|0")
    ps += porta_rua(3.6, 1.0, 2.15, 0, E, "liso|2f4a3c|0.45|0|0"); n = 27
    for k in range(n): z = 0.02 + k * 2.7 / n; ps.append((loft([[(-4.0, E * 0.55, z), (1.6, E * 0.55, z)], [(-4.0, E * 0.55 - 0.035, z + 0.05), (1.6, E * 0.55 - 0.035, z + 0.05)], [(-4.0, E * 0.55, z + 0.10), (1.6, E * 0.55, z + 0.10)]], False), "liso|6a6f74|0.45|0.45|0"))
    m = 14; ps += [(par(loft([[(-4.2 + 6.0 * (i + q) / m, y, z) for q in (0, 1)] for y, z in ((0.0, 3.15), (-1.35, 2.55), (-1.37, 2.32))], False)), "uvn|rough_linen|0.6|%s|1|0" % ("e8dcc0" if i % 2 else "7a3a34")) for i in range(m)]
    ps += [(bx((0, -0.04, z), (W + 0.04, 0.12, h)), PEDRA) for z, h in ((3.35, 0.14), (H - 0.08, 0.26))] + [(bx((0, E + 0.9, 3.2), (W, 1.7, 6.3)), "liso|0a0b0d|1|0|0")] + [(tubo([(-2.0, 0.6, H), (-2.0, 0.6, H + 1.9)], 0.018, 7, 0), FERRO)] + [(tubo([(-2.0 - l, 0.6, z), (-2.0 + l, 0.6, z)], 0.010, 6, 0), FERRO) for l, z in ((0.55, H + 1.85), (0.45, H + 1.65), (0.34, H + 1.45))]; grava("f02_casa_d", lotes(ps))


def papelaria():
    """15 m de frente: vitrine de verdade, porta de aço, letreiro e toldo listrado"""
    C1.cena_nova(); W, H, E = 15.0, 7.0, 0.36; J = [(x, 4.6, 1.3, 1.5) for x in (-5.4, -1.8, 1.8, 5.4)]; fr, rb = "liso|2f4f46|0.45|0|0", REB("d0c4a0"); ps = [(muro(W, H, E, J + [(4.0, 0.62, 5.6, 2.15), (-2.9, 0, 5.8, 2.77)]), rb)]
    for x, z, w, h in J: ps += janela(x, z, w, h, 0, E, fr, VID_N, 2, 2, "uvn|rough_linen|0.5|7a7466|1|0")
    n = 28
    for k in range(n): z = 0.02 + k * 2.75 / n; ps.append((loft([[(-5.8, E * 0.55, z), (0.0, E * 0.55, z)], [(-5.8, E * 0.55 - 0.035, z + 0.05), (0.0, E * 0.55 - 0.035, z + 0.05)], [(-5.8, E * 0.55, z + 0.10), (0.0, E * 0.55, z + 0.10)]], False), "liso|5c6c74|0.45|0.45|0"))
    ps += [(bx((4.0 + s * 2.76, E * 0.3, 1.70), (0.09, 0.12, 2.15)), fr) for s in (-1, 1)] + [(bx((4.0, E * 0.3, z), (5.6, 0.12, 0.09)), fr) for z in (0.66, 2.73)] + [(bx((4.0, E * 0.3, 1.70), (0.05, 0.08, 2.1)), fr), (bx((4.0, E * 0.3, 1.70), (5.5, 0.010, 2.06)), "vidro|c8dcdc1c")]
    ps += [(bx((4.0, E + 0.75, 0.60), (5.6, 1.5, 0.05)), MADB), (bx((4.0, E + 1.5, 1.70), (5.6, 0.05, 2.2)), "liso|b8a070|0.8|0|0"), (bx((4.0, E + 0.75, 2.80), (5.6, 1.5, 0.05)), "liso|d8ceb0|0.8|0|0")] + [(bx((4.0 + s * 2.80, E + 0.75, 1.70), (0.05, 1.5, 2.2)), "liso|b8a070|0.8|0|0") for s in (-1, 1)]
    m = 21; ps += [(par(loft([[(-7.1 + 14.2 * (i + q) / m, y, z) for q in (0, 1)] for y, z in ((0.0, 3.55), (-1.55, 2.92), (-1.57, 2.66))], False)), "uvn|rough_linen|0.6|%s|1|0" % ("efe4c8" if i % 2 else "2f5a4c")) for i in range(m)]
    ps += [(alm((0, -0.10, 3.92), (13.6, 0.16, 0.72), 0.03, 0.02), "liso|24443a|0.4|0|0"), (bx((0, -0.19, 4.24), (13.7, 0.05, 0.05)), LATAO), (bx((0, -0.19, 3.60), (13.7, 0.05, 0.05)), LATAO)] + [(bx((0, -0.04, z), (W + 0.04, 0.12, h)), PEDRA) for z, h in ((0.25, 0.5), (H - 0.08, 0.26))][1:] + [(bx((0, E + 2.4, 3.4), (W, 1.6, 6.8)), "liso|0a0b0d|1|0|0")]; grava("f02_papelaria", lotes(ps))


# ------------------------------------------------------------------ fachada da escola
def esc_janela():
    """janela alta da escola, com moldura de pedra: vão 1,5 x 2,3; encosta na parede pela origem (meio do peitoril)"""
    C1.cena_nova(); W, H = 1.5, 2.3; fr = "liso|e6dec8|0.5|0|0"; ps = [(bx((s * (W / 2 + 0.11), -0.07, H / 2), (0.22, 0.14, H + 0.02)), PEDRA) for s in (-1, 1)] + [(bx((0, -0.09, H + 0.14), (W + 0.62, 0.18, 0.28)), PEDRA), (bx((0, -0.13, H + 0.32), (W + 0.78, 0.26, 0.09)), PEDRA), (alm((0, -0.12, -0.07), (W + 0.60, 0.26, 0.14), 0.02, 0.012), PEDRA)]
    ps += [(loft([[(-0.13, -0.24, H + 0.02), (0.13, -0.24, H + 0.02), (0.13, 0, H + 0.02), (-0.13, 0, H + 0.02)], [(-0.19, -0.24, H + 0.34), (0.19, -0.24, H + 0.34), (0.19, 0, H + 0.34), (-0.19, 0, H + 0.34)]], True, (True, True)), PEDRA)] + [(alm((s * W * 0.40, -0.10, -0.20), (0.14, 0.16, 0.16), 0.02, 0.02), PEDRA) for s in (-1, 1)]
    ps += [(bx((s * (W / 2 - 0.035), -0.03, H / 2), (0.07, 0.05, H)), fr) for s in (-1, 1)] + [(bx((0, -0.03, z), (W, 0.05, 0.07)), fr) for z in (0.035, H * 0.52, H * 0.76, H - 0.035)] + [(bx((x, -0.026, H / 2), (0.035, 0.035, H)), fr) for x in (-W / 6, W / 6)] + [(bx((0, -0.026, z), (W, 0.030, 0.028)), fr) for z in (H * 0.18, H * 0.35)]
    ps.append((bx((0, -0.012, H / 2), (W, 0.006, H)), VID_N)); grava("f02_esc_janela", lotes(ps))


def esc_portal():
    """portal da escola: vão 5,0 x 3,4 com bandeira em arco, colunas, brasão (livro e olho) e duas lanternas"""
    C1.cena_nova(); ps = [(muro(7.6, 5.9, 0.55, [(0, 0, 5.0, 4.75)], -0.55), PEDRA), (bx((0, -0.36, 5.98), (8.1, 0.95, 0.18)), PEDRA), (bx((0, -0.42, 6.14), (8.4, 1.05, 0.14)), PEDRA), (bx((0, -0.40, 0.09), (8.2, 1.0, 0.18)), PEDRA)][:3]
    for s in (-1, 1):
        for x in (3.15,): ps += [(torno([(0.36, 0), (0.36, 0.22), (0.30, 0.30), (0.265, 0.36), (0.255, 2.4), (0.225, 4.4), (0.28, 4.46), (0.28, 4.54), (0.34, 4.66), (0.38, 4.80)], (s * x, -0.86, 0), 28), PEDRA), (bx((s * x, -0.86, 4.88), (0.84, 0.84, 0.16)), PEDRA), (bx((s * x, -0.74, 5.42), (0.80, 0.70, 0.94)), PEDRA)]
        ps += [(tubo([(s * 3.75, -0.55, 3.1), (s * 3.75, -0.90, 3.25), (s * 3.75, -0.95, 3.02)], 0.022, 8, 4), FERRO), (torno([(0.02, 0.20), (0.15, 0.10), (0.15, 0.06), (0.11, -0.24), (0.05, -0.28)][::-1], (s * 3.75, -0.95, 2.82), 6), "liso|ffd890|0.5|0|1.8"), (torno([(0, 0.32), (0.04, 0.24), (0.17, 0.10), (0.17, 0.08)][::-1], (s * 3.75, -0.95, 2.82), 6), FERRO)]
    a = np.linspace(0, PI, 40); ps += [(tubo([(2.44 * math.cos(t), -0.30, 3.46 + 1.22 * math.sin(t)) for t in a], 0.05, 8, 0), FERRO), (tubo([(0.75 * math.cos(t), -0.30, 3.46 + 0.42 * math.sin(t)) for t in a], 0.03, 8, 0), FERRO), (bx((0, -0.30, 3.44), (5.0, 0.10, 0.10)), FERRO)]
    ps += [(tubo([(0.75 * math.cos(t), -0.30, 3.46 + 0.42 * math.sin(t)), (2.44 * math.cos(t), -0.30, 3.46 + 1.22 * math.sin(t))], 0.016, 6, 0), FERRO) for t in np.linspace(0, PI, 15)[1:-1]]
    cant = [(2.52 * math.cos(t), 3.46 + 1.30 * math.sin(t)) for t in a]                                   # enche os cantos acima do arco
    ps.append((loft([[(x, -0.40, z) for x, z in cant], [(x, -0.40, 4.78) for x, z in cant]], False), PEDRA)); ps.append((loft([[(x, -0.40, z) for x, z in cant], [(x, -0.12, z) for x, z in cant]][::-1], False), PEDRA))
    bz = 5.55; esc = [(0.0, -0.62), (0.34, -0.42), (0.52, -0.05), (0.55, 0.42), (0.30, 0.50), (0.0, 0.62), (-0.30, 0.50), (-0.55, 0.42), (-0.52, -0.05), (-0.34, -0.42)]; ps += [(loft([[(x * k, y, bz + z * k) for x, z in esc] for y, k in ((-0.80, 1.35), (-1.04, 1.30), (-1.06, 1.18), (-1.02, 1.12))], True, (False, True)), "liso|c0a060|0.38|0.6|0")]
    for s in (-1, 1): ps.append((loft([[(s * 0.02, -1.12, bz - 0.30), (s * 0.44, -1.06, bz - 0.22)], [(s * 0.02, -1.10, bz + 0.12), (s * 0.44, -1.05, bz + 0.20)]][:: s], False), "liso|efe6d0|0.6|0|0"))
    ps += [(esfera((0, -1.09, bz + 0.34), (0.20, 0.05, 0.11), 20, 12), "liso|efe6d0|0.4|0|0"), (esfera((0, -1.13, bz + 0.34), (0.075, 0.03, 0.075), 16, 10), "liso|1a1410|0.2|0|0")]; grava("f02_esc_portal", lotes(ps))


def esc_portao():
    """folha de 2,46 x 3,3 com lanças; origem no meio da base"""
    C1.cena_nova(); W, H = 2.46, 3.2; ps = [(bx((s * (W / 2 - 0.035), 0, H / 2), (0.07, 0.07, H)), FERRO) for s in (-1, 1)] + [(bx((0, 0, z), (W, 0.05, 0.06)), FERRO) for z in (0.10, 1.25, 1.42, H - 0.42)]; n = 17
    for i in range(1, n): x = -W / 2 + W * i / n; ps += [(tubo([(x, 0, 0.10), (x, 0, H - 0.10 + 0.12 * math.sin(PI * i / n))], 0.0125, 7, 0), FERRO), (torno([(0.013, 0), (0.034, 0.05), (0.012, 0.10), (0, 0.20)], (x, 0, H - 0.12 + 0.12 * math.sin(PI * i / n)), 7), "liso|b89448|0.35|0.7|0")]
    for i in range(n): x = -W / 2 + W * (i + 0.5) / n; ps.append((tubo([(x + 0.052 * math.cos(a), 0, 1.335 + 0.066 * math.sin(a)) for a in np.arange(14) * TAU / 14], 0.008, 5, 1, True), FERRO)); ps.append((tubo([(x + 0.05 * math.cos(q) * (1 - q / 9), 0, 0.62 + 0.36 * math.sin(q) * (1 - q / 9)) for q in np.linspace(0, 7, 20)], 0.007, 5, 0), FERRO))
    grava("f02_esc_portao", lotes(ps))


# ------------------------------------------------------------------ torre do relógio
def engrenagem(R, n, esp, raios=5, eixo=0.04, dente=0.06):
    """roda dentada no plano XZ, centro na origem"""
    ps = []; m = n * 4; r = np.array([R + (dente if (i % 4) in (0, 1) else 0) for i in range(m)]); a = np.arange(m) * TAU / m; ex = [[(q * math.cos(t), y, q * math.sin(t)) for q, t in zip(r * k, a)] for y, k in ((-esp / 2, 1), (esp / 2, 1))]; it = [[(R * 0.80 * math.cos(t), y, R * 0.80 * math.sin(t)) for t in a] for y in (-esp / 2, esp / 2)]
    ps.append(loft([it[0], ex[0], ex[1], it[1], it[0]], True)); ps += [girar(bx((R * 0.42, 0, 0), (R * 0.84, esp * 0.7, R * 0.11)), Y, 360 * i / raios) for i in range(raios)]; v, f = torno([(0, -esp), (R * 0.17, -esp), (R * 0.17, esp), (0, esp)], n=18); ps.append(girar((v, f), X, 90)); return une(*ps)


def torre():
    """mostrador de 5 m (visto dos dois lados), ponteiros, mecanismo, pêndulo, peso e telhado"""
    R = 2.5; ouro, esc = "liso|b89040|0.35|0.75|0", "liso|1a1613|0.45|0.3|0"; C1.cena_nova(); a = np.arange(96) * TAU / 96; ps = [(loft([[(q * math.cos(t), y, q * math.sin(t)) for t in a] for q, y in ((R, -0.16), (R + 0.30, -0.16), (R + 0.30, 0.16), (R, 0.16), (R, -0.16))], True), "liso|3a332c|0.45|0.5|0")]
    ps += [(tubo([(q * math.cos(t), 0, q * math.sin(t)) for t in a], r, 7, 0, True), esc) for q, r in ((R * 0.97, 0.022), (R * 0.72, 0.018), (R * 0.36, 0.022))] + [(tubo([(R * 0.12 * math.cos(t), 0, R * 0.12 * math.sin(t)), (R * math.cos(t), 0, R * math.sin(t))], 0.016, 6, 0), esc) for t in np.arange(12) * TAU / 12 + TAU / 24]
    for i in range(60):
        t = i * TAU / 60; e = np.array([math.sin(t), 0, math.cos(t)]); q = i % 5 == 0; v, f = bx((0, 0, R * (0.925 if not q else 0.90)), (0.05 if not q else 0.12, 0.05, 0.10 if not q else 0.20)); ps.append((girar((v, f), Y, math.degrees(t)), esc))
    rom = ["XII", "I", "II", "III", "IIII", "V", "VI", "VII", "VIII", "IX", "X", "XI"]; gl = {"I": [(0, -1, 0, 1)], "V": [(-0.42, 1, 0, -1), (0.42, 1, 0, -1)], "X": [(-0.42, 1, 0.42, -1), (0.42, 1, -0.42, -1)]}; lar = {"I": 0.42, "V": 0.95, "X": 0.98}
    for i, tx in enumerate(rom):
        tot = sum(lar[c] for c in tx); x = -tot / 2; q = []
        for c in tx:
            for x0, z0, x1, z1 in gl[c]: q.append(tubo([((x + lar[c] / 2 + x0) * 0.20, 0, z0 * 0.20), ((x + lar[c] / 2 + x1) * 0.20, 0, z1 * 0.20)], 0.030, 6, 0))
            x += lar[c]
        v, f = une(*q); v = v + [0, 0, R * 0.80]; ps.append((girar((v, f), Y, 30 * i), esc))
    ps.append((loft([[(q * math.cos(t), 0.0, q * math.sin(t)) for t in a] for q in (0.05, R)], True), "liso|f4e6c0|0.6|0|0.55")); ps[-1] = (par(ps[-1][0]), ps[-1][1]); vidro = ps.pop(); grava("f02_relogio_aro", lotes(ps)); C1.cena_nova(); grava("f02_relogio_vidro", [vidro])
    for nome, L, w in (("f02_ponteiro_h", 1.42, 0.17), ("f02_ponteiro_m", 2.12, 0.12)):
        C1.cena_nova(); c = [(-w * 0.35, -0.42), (-w * 0.5, 0), (-w * 0.32, L * 0.55), (-w * 1.05, L * 0.72), (0, L), (w * 1.05, L * 0.72), (w * 0.32, L * 0.55), (w * 0.5, 0), (w * 0.35, -0.42)]; v, f = torno([(0, -0.05), (0.15, -0.05), (0.15, 0.05), (0, 0.05)], n=24); grava(nome, lotes([(loft([[(x, y, z) for x, z in c] for y in (0.022, -0.022)], True, (True, True)), esc), (girar((v, f), X, 90), ouro)]))
    C1.cena_nova(); fe = "liso|2c3034|0.42|0.6|0"; ps = []                                                    # mecanismo: cavalete de ferro com o trem de rodas
    for y in (-0.55, 0.55):
        ps += [(tubo([(s * 1.25, y, 0), (s * 0.95, y, 1.9)], 0.055, 10, 0), fe) for s in (-1, 1)] + [(tubo([(-1.2, y, z), (1.2, y, z)], 0.045, 10, 0), fe) for z in (0.35, 1.9)]
    ps += [(tubo([(s * 1.2, -0.55, z), (s * 1.2, 0.55, z)], 0.04, 9, 0), fe) for s in (-1, 1) for z in (0.35,)]
    for (x, z), r_, n, y, m in (((-0.55, 1.05), 0.52, 40, -0.30, ouro), ((0.16, 1.32), 0.24, 18, -0.30, fe), ((0.16, 1.32), 0.44, 34, -0.12, ouro), ((0.72, 1.62), 0.20, 16, -0.12, fe), ((0.72, 1.62), 0.36, 28, 0.08, ouro), ((-0.55, 1.05), 0.20, 14, 0.12, fe), ((-0.86, 1.55), 0.38, 30, 0.12, ouro), ((0.36, 0.72), 0.30, 24, 0.28, ouro)): v, f = engrenagem(r_, n, 0.07, 5 if r_ > 0.3 else 3, dente=0.045); ps.append(((v + [x, y, z], f), m))
    ps += [(tubo([(x, -0.62, z), (x, 0.62, z)], 0.030, 9, 0), fe) for x, z in ((-0.55, 1.05), (0.16, 1.32), (0.72, 1.62), (-0.86, 1.55), (0.36, 0.72))]; v, f = torno([(0, -0.30), (0.26, -0.30), (0.26, -0.27), (0.21, -0.26), (0.21, 0.26), (0.26, 0.27), (0.26, 0.30), (0, 0.30)], n=28); v, f = girar((v, f), X, 90); ps.append(((v + [-0.55, 0.42, 1.05], f), "uv|plywood|0.8|a87c50|1|0"))
    ps += [(tubo([(-0.55 + 0.222 * math.cos(q), 0.18 + q * 0.010, 1.05 + 0.222 * math.sin(q)) for q in np.linspace(0, 50, 260)], 0.012, 5, 0), "liso|8a7a5c|0.8|0|0"), (tubo([(0.72, 0.55, 1.62), (0.72, 0.80, 1.62), (0.98, 0.80, 1.50), (0.98, 1.0, 1.50)], 0.022, 8, 0), fe)]; grava("f02_relogio_mec", lotes(ps))
    C1.cena_nova(); v, f = torno([(0, -0.07), (0.20, -0.055), (0.34, 0), (0.20, 0.055), (0, 0.07)], n=36); v, f = girar((v, f), X, 90); grava("f02_relogio_pendulo", lotes([(tubo([(0, 0, 0), (0, 0, -4.2)], 0.022, 8, 0), "uv|dark_wood|0.9|8a6040|1|0"), ((v + [0, 0, -4.3], f), ouro)]))
    C1.cena_nova(); grava("f02_relogio_peso", lotes([(torno([(0, -0.95), (0.20, -0.95), (0.22, -0.90), (0.22, -0.12), (0.18, -0.05), (0.04, -0.02), (0.02, 0.06), (0, 0.06)], n=24), fe), (tubo([(0, 0, 0.05), (0, 0, 9.0)], 0.014, 5, 0), "liso|8a7a5c|0.8|0|0")] + [aro(0.222, z, 0.012, ouro, 24, 5) for z in (-0.80, -0.25)]))
    C1.cena_nova(); S = 9.7; ps = []; ard = "uvn|roof_slates_02|1.5|5a6470|1|0"                               # telhado piramidal, com lucarnas de veneziana e cata-vento
    q = lambda s, z: [(-s, -s, z), (s, -s, z), (s, s, z), (-s, s, z)]
    for (s0, z0), (s1, z1), m in (((S / 2, 0), (S / 2, 0.30), PEDRA), ((S / 2 + 0.35, 0.30), (S / 2 + 0.35, 0.55), PEDRA), ((S / 2 + 0.15, 0.55), (S / 2 - 1.3, 2.3), ard), ((S / 2 - 1.3, 2.3), (0.30, 7.6), ard)): ps.append((loft([q(s0, z0), q(s1, z1)], True, (True, True)), m))
    for k in range(4):
        cz = [(bx((0, -S / 2 + 0.55, 1.75), (1.7, 1.5, 1.5)), PEDRA), (loft([[(-1.05, y, 2.5), (1.05, y, 2.5), (0, y, 3.45)] for y in (-S / 2 - 0.32, -S / 2 + 2.6)][::-1], True, (True, True)), ard)] + [(girar(bx((0, -S / 2 - 0.22, 1.18 + 0.16 * j), (1.25, 0.03, 0.16)), X, 35, (0, -S / 2 - 0.22, 1.18 + 0.16 * j)), "liso|5a5046|0.7|0|0") for j in range(8)]; ps += [(girar(vf, Z, 90 * k), m) for vf, m in cz]
    ps += [(torno([(0.30, 7.55), (0.36, 7.7), (0.16, 7.9), (0.22, 8.05), (0.05, 8.3), (0.03, 10.2), (0, 10.25)], n=14), ouro), (tubo([(-0.8, 0, 9.4), (0.8, 0, 9.4)], 0.02, 6, 0), ouro), (par(loft([[(0.45, 0, 9.2), (0.45, 0, 9.6)], [(0.95, 0, 9.12), (0.95, 0, 9.68)]], False)), ouro), (torno([(0.09, 0), (0, 0.22)], (0, 0, 0), 8), ouro)][:3]; grava("f02_torre_topo", lotes(ps))


def passarela_esc():
    """módulo de 4 m de passarela coberta: piso de madeira, guarda-corpo, montantes, vidro e telha. corre em Y; origem no meio do piso"""
    C1.cena_nova(); L, W, H = 4.0, 3.0, 2.75; fe = "liso|3f5a50|0.5|0.35|0"; ps = [(bx((0, -L / 2 + (i + 0.5) * L / 20, -0.03), (W, L / 20 - 0.012, 0.06)), "uvn|weathered_planks|1.2|a88a68|1|0") for i in range(20)] + [(bx((x, 0, -0.18), (0.14, L, 0.26)), fe) for x in (-W / 2 + 0.07, 0, W / 2 - 0.07)]
    for s in (-1, 1):
        x = s * (W / 2 - 0.05); ps += [(bx((x, y, H / 2), (0.09, 0.09, H)), fe) for y in (-L / 2, 0)] + [(bx((x, 0, z), (0.07, L, 0.07)), fe) for z in (0.10, 1.02, 2.15, H)] + [(bx((x, -L / 2 + (k + 0.5) * L / 26, 0.56), (0.022, 0.022, 0.90)), fe) for k in range(26)] + [(bx((x, y, 1.58), (0.03, 0.03, 1.12)), fe) for y in (-1.0, 1.0)]
        ps.append((bx((x, 0, 1.58), (0.008, L, 1.10)), "liso|cfdcd8|0.05|0.05|0.05")); ps.append((tubo([(x, -L / 2, H - 0.55), (x - s * 0.55, -L / 2, H + 0.12)], 0.028, 7, 0), fe))
    n = 41; xs = np.linspace(-W / 2 - 0.25, W / 2 + 0.25, n); per = [(x, H + 0.08 + 0.42 * (1 - (x / (W / 2 + 0.25)) ** 2) + 0.018 * math.sin(i * PI)) for i, x in enumerate(xs)]; ps.append((par(loft([[(x, y, z + (0.02 if i % 2 else -0.02)) for i, (x, z) in enumerate(per)] for y in (-L / 2, L / 2)], False)), "uvn|corrugated_iron|1.6|7c8a88|1|0")); grava("f02_passarela_esc", lotes(ps))


# ------------------------------------------------------------------ corredores e salas
def armario():
    """três portas; a versão _b tem uma aberta, com casaco e livros"""
    for nome, ab in (("f02_armario_esc", -1), ("f02_armario_esc_b", 1)):
        C1.cena_nova(); w, h, d = 0.36, 1.85, 0.44; co, li = "liso|4f7a6c|0.42|0.25|0", "liso|24332e|0.7|0|0"; ps = [(bx((0, 0.01, 0.05), (3 * w, d - 0.05, 0.10)), "liso|22282a|0.6|0|0"), (bx((0, 0, 0.10 + (h - 0.10) / 2), (3 * w + 0.01, d - 0.012, h - 0.10)) if ab < 0 else une(bx((0, d / 2 - 0.012, 0.10 + (h - 0.10) / 2), (3 * w, 0.015, h - 0.10)), *[bx((x, 0, 0.10 + (h - 0.10) / 2), (0.012, d - 0.012, h - 0.10)) for x in (-1.5 * w, -0.5 * w, 0.5 * w, 1.5 * w)], *[bx((0, 0, z), (3 * w, d - 0.012, 0.014)) for z in (0.11, h - 0.30, h - 0.007)]), co)]
        for i in range(3):
            cx = (i - 1) * w; q = [(alm((cx, -d / 2, 0.10 + (h - 0.10) / 2), (w - 0.014, 0.018, h - 0.116), 0.006, 0.004), co)] + [(bx((cx, -d / 2 - 0.010, z), (w * 0.52, 0.004, 0.010)), li) for z in [h - 0.16 - 0.028 * k for k in range(5)] + [0.26 + 0.028 * k for k in range(5)]] + [(alm((cx + w * 0.34, -d / 2 - 0.018, 1.02), (0.030, 0.026, 0.12), 0.008, 0.006), ACO), (bx((cx, -d / 2 - 0.0105, h - 0.38), (0.10, 0.003, 0.042)), "liso|e8e0c8|0.6|0|0")]
            if i == ab: q = [(girar(vf, Z, -112, (cx - w / 2 + 0.007, -d / 2, 0)), m) for vf, m in q]; ps += [(roupa(cx, 0.02, h - 0.42, "8a3a34", 0.72, np.random.default_rng(3), 84), "uvn|cotton_jersey|0.35|8a3a34|1|0")] + [(alm((cx - 0.09 + 0.045 * k, -0.02, h - 0.19), (0.036, 0.22, 0.19), 0.004, 0.003), "liso|%s|0.6|0|0" % c) for k, c in enumerate(("3f6a8a", "c89a3a", "5a7a4a", "8a5c9c"))]
            ps += q
        grava(nome, lotes(ps))


def porta_sala():
    """0,95 x 2,10 com vidro fosco em cima e chapa embaixo; origem no meio da base"""
    C1.cena_nova(); md = "uv|dark_wood|0.9|9a7048|1|0"; ps = [(bx((s * 0.415, 0, 1.05), (0.12, 0.042, 2.10)), md) for s in (-1, 1)] + [(bx((0, 0, z), (0.72, 0.042, h)), md) for z, h in ((0.12, 0.24), (1.08, 0.16), (2.03, 0.14))] + [(bx((0, 0, 0.62), (0.72, 0.020, 0.78)), md), (bx((0, 0, 1.56), (0.72, 0.010, 0.82)), "liso|8b978e|0.38|0|0.02"), (bx((0, 0, 1.56), (0.026, 0.026, 0.82)), md)]
    for s in (-1, 1): ps += [(bx((0, s * 0.024, 0.15), (0.86, 0.004, 0.24)), LATAO), (alm((0.40, s * 0.026, 1.04), (0.050, 0.008, 0.22), 0.01, 0.003), LATAO), (esfera((0.40, s * 0.070, 1.04), 0.028, 14, 9), LATAO)]
    grava("f02_porta_sala", lotes(ps))


def quadro_negro():
    """moldura de 4,8 x 1,35 com calha, giz e apagador; a lousa (o desenho) é um plano do jogo na origem, encostado em y = -0,03"""
    C1.cena_nova(); W, H = 4.8, 1.35; md = "uv|dark_wood|0.9|8a6040|1|0"; g = np.random.default_rng(4); ps = [(bx((0, -0.012, 0), (W, 0.024, H)), "liso|1f3029|0.85|0|0")] + [(bx((s * (W / 2 + 0.035), -0.025, 0), (0.07, 0.05, H + 0.14)), md) for s in (-1, 1)] + [(bx((0, -0.025, s * (H / 2 + 0.035)), (W + 0.14, 0.05, 0.07)), md) for s in (-1, 1)] + [(bx((0, -0.075, -H / 2 - 0.075), (W, 0.12, 0.022)), md), (bx((0, -0.134, -H / 2 - 0.055), (W, 0.012, 0.045)), md)]
    ps += [(girar(tubo([(-0.035, 0, 0), (0.035, 0, 0)], 0.0055, 7, 0), Z, g.uniform(-40, 40)), c) for c in (GIZ, GIZ, "liso|d8c84a|0.9|0|0", "liso|d88a8a|0.9|0|0", GIZ)]
    for k in range(5): v, f = ps[-5 + k][0]; ps[-5 + k] = ((v + [-1.6 + 0.75 * k + g.uniform(-0.2, 0.2), -0.08, -H / 2 - 0.058], f), ps[-5 + k][1])
    ps += [(alm((1.75, -0.08, -H / 2 - 0.042), (0.15, 0.055, 0.022), 0.006, 0.004), "liso|2a2a2e|0.95|0|0"), (alm((1.75, -0.08, -H / 2 - 0.018), (0.15, 0.05, 0.028), 0.008, 0.006), md)]; grava("f02_quadro_negro", lotes(ps))


def cabideiro():
    """1,8 m de ganchos com mochilas e casaquinhos"""
    C1.cena_nova(); g = np.random.default_rng(15); md = "uv|dark_wood|0.9|8a6040|1|0"; ps = [(alm((0, -0.012, 1.42), (1.8, 0.024, 0.11), 0.012, 0.006), md), (alm((0, -0.13, 1.62), (1.8, 0.26, 0.024), 0.012, 0.006), md)] + [(bx((s * 0.8, -0.10, 1.56), (0.024, 0.20, 0.11)), md) for s in (-1, 1)]
    for i in range(6):
        x = -0.72 + i * 0.288; ps.append((tubo([(x, -0.02, 1.43), (x, -0.075, 1.40), (x, -0.095, 1.44)], 0.006, 7, 4), LATAO))
        if i in (0, 3, 4): c = ("c04a3c", "3f6a9a", "d8a233")[[0, 3, 4].index(i)]; m = "uvn|denim_fabric|0.4|%s|1|0" % c; ps += [(alm((x, -0.13, 1.14), (0.24, 0.14, 0.32), 0.05, 0.04), m), (alm((x, -0.21, 1.07), (0.18, 0.05, 0.15), 0.03, 0.02), m), (tubo([(x, -0.085, 1.42), (x - 0.035, -0.10, 1.34), (x - 0.03, -0.11, 1.29)], 0.008, 6, 3), m), (tubo([(x, -0.085, 1.42), (x + 0.035, -0.10, 1.34), (x + 0.03, -0.11, 1.29)], 0.008, 6, 3), m), (alm((x, -0.238, 1.12), (0.03, 0.006, 0.02), 0.004, 0.002), LATAO)]
        if i in (1, 5): ps.append((roupa(x, -0.12, 1.40, "4a5a48", 0.56, g, 90), "uvn|wool_boucle|0.4|%s|1|0" % ("6a7a5c" if i == 1 else "7a4a5c")))
    grava("f02_cabideiro", lotes(ps))


def cadeira_treino():
    """Sala de ruído: cadeira de madeira com correias, apoio de cabeça, fones e porta-folha"""
    C1.cena_nova(); md, co = "uv|dark_wood|0.9|8a6444|1|0", "liso|5a3424|0.5|0|0"; ps = [(alm((0, 0, 0.46), (0.52, 0.50, 0.06), 0.03, 0.014), md), (alm((0, 0.26, 0.98), (0.50, 0.05, 0.92), 0.03, 0.014), md)] + [(alm((sx * 0.22, sy * 0.21, 0.215), (0.06, 0.06, 0.43), 0.01, 0.006), md) for sx in (-1, 1) for sy in (-1, 1)] + [(alm((sx * 0.29, -0.02, 0.72), (0.09, 0.52, 0.045), 0.02, 0.012), md) for sx in (-1, 1)] + [(alm((sx * 0.29, -0.22, 0.58), (0.05, 0.05, 0.26), 0.01, 0.006), md) for sx in (-1, 1)]
    ps += [(almofada((0, 0.0, 0.51), (0.44, 0.42, 0.07), 10), co), (alm((0, 0.215, 1.56), (0.26, 0.05, 0.16), 0.03, 0.016), co)] + [(tubo([(s * 0.10, 0.25, 1.38), (s * 0.10, 0.25, 1.60)], 0.012, 8, 0), ACO) for s in (-1, 1)]
    for s in (-1, 1): ps += [(tubo([(s * 0.13, 0.21, 1.56), (s * 0.15, 0.10, 1.57), (s * 0.13, 0.04, 1.57)], 0.010, 8, 4), ACO), (alm((s * 0.118, 0.045, 1.57), (0.022, 0.07, 0.09), 0.02, 0.008), co), (tubo([(s * 0.29 - 0.055, -0.12, 0.745), (s * 0.29 - 0.05, -0.12, 0.80), (s * 0.29, -0.12, 0.83), (s * 0.29 + 0.05, -0.12, 0.80), (s * 0.29 + 0.055, -0.12, 0.745)], 0.020, 6, 3, achata=0.3), co)]
    fo = [(tubo([(0.105 * math.cos(a), 0, 0.115 * math.sin(a)) for a in np.linspace(0, PI, 18)], 0.010, 8, 0), "liso|22242a|0.5|0.2|0")]; [fo.append((girar(torno([(0, -0.02), (0.045, -0.02), (0.050, 0), (0.045, 0.024), (0, 0.024)], n=18), Y, 90), "liso|22242a|0.5|0.2|0")) for s in (-1, 1)]; fo[1] = ((fo[1][0][0] + [-0.108, 0, 0], fo[1][0][1]), fo[1][1]); fo[2] = ((fo[2][0][0] + [0.108, 0, 0], fo[2][0][1]), fo[2][1]); ps += [((v + [0.29, -0.06, 0.80], f), m) for (v, f), m in fo] + [(tubo([(0.40, -0.06, 0.78), (0.46, 0.0, 0.45), (0.44, 0.10, 0.03), (0.70, 0.40, 0.012)], 0.005, 5, 6), "liso|1a1a1e|0.6|0|0")]
    ps += [(tubo([(0, -0.62, 0.02), (0, -0.62, 1.12)], 0.013, 10, 0), ACO), (torno([(0, 0), (0.20, 0), (0.19, 0.02), (0.02, 0.05)], (0, -0.62, 0), 28), FOSCO), (girar(alm((0, -0.62, 1.26), (0.44, 0.016, 0.34), 0.015, 0.006), X, 18, (0, -0.62, 1.12)), FOSCO), (girar(bx((0, -0.655, 1.105), (0.44, 0.06, 0.012)), X, 18, (0, -0.62, 1.12)), FOSCO)]; grava("f02_cadeira_treino", lotes(ps))


# ------------------------------------------------------------------ refeitório, viveiro, troféus
def refeitorio():
    C1.cena_nova(); L = 3.6; md = "uvn|wood_table_001|1.4|c8a878|1|0"; ps = [(alm((0, 0, 0.74), (L, 0.74, 0.04), 0.03, 0.010), md)] + [(alm((0, s * 0.68, 0.44), (L, 0.28, 0.035), 0.03, 0.010), md) for s in (-1, 1)]
    for x in (-1.35, 1.35): ps += [(tubo([(x, -0.68, 0.42), (x, -0.62, 0.03), (x, 0.62, 0.03), (x, 0.68, 0.42)], 0.020, 9, 0), "liso|3f5a50|0.5|0.3|0"), (tubo([(x, -0.24, 0.03), (x, -0.24, 0.72)], 0.020, 9, 0), "liso|3f5a50|0.5|0.3|0"), (tubo([(x, 0.24, 0.03), (x, 0.24, 0.72)], 0.020, 9, 0), "liso|3f5a50|0.5|0.3|0")]
    grava("f02_mesa_esc", lotes(ps))
    for nome, ch in (("f02_bandeja_esc", False), ("f02_bandeja_quente", True)):
        C1.cena_nova(); al = "liso|b8bcc0|0.28|0.75|0"; ps = [(alm((0, 0, 0.006), (0.40, 0.29, 0.010), 0.03, 0.004), al), (tubo([(x, y, 0.014) for x, y in rr(0.40, 0.29, 0.03)], 0.006, 5, 0, True), al)]
        for cx, cy, w, d in ((-0.095, -0.035, 0.17, 0.17), (0.095, -0.035, 0.17, 0.17), (-0.12, 0.10, 0.12, 0.07), (0.03, 0.10, 0.14, 0.07), (0.155, 0.10, 0.06, 0.07)): ps.append((tubo([(cx + x, cy + y, 0.013) for x, y in rr(w, d, 0.02)], 0.004, 5, 0, True), al))
        ps += [(torno([(0.026, 0.012), (0.033, 0.10), (0.030, 0.10), (0.024, 0.016)], (0.155, 0.10, 0), 14), VIDRO_), (alm((0.03, 0.118, 0.017), (0.13, 0.014, 0.003), 0.004, 0.001), al), (alm((0.03, 0.090, 0.017), (0.13, 0.012, 0.003), 0.004, 0.001), al)]
        if ch: g = np.random.default_rng(7); ps += [(esfera((-0.095, -0.035, 0.016), (0.070, 0.066, 0.034), 18, 10), "liso|efe4c4|0.8|0|0"), (esfera((0.095, -0.035, 0.014), (0.072, 0.066, 0.020), 18, 9), "liso|7a3a1e|0.35|0|0"), (esfera((-0.12, 0.10, 0.014), (0.045, 0.026, 0.018), 12, 7), "liso|6a9a4a|0.6|0|0")] + [(esfera((0.095 + g.uniform(-0.05, 0.05), -0.035 + g.uniform(-0.05, 0.05), 0.030), 0.010, 8, 6), "liso|d8782e|0.4|0|0") for _ in range(9)]
        grava(nome, lotes(ps))
    C1.cena_nova(); W = 3.2; ps = [(alm((0, 0, 0.43), (W, 0.80, 0.86), 0.02, 0.01), "liso|9aa0a4|0.34|0.6|0"), (alm((0, -0.02, 0.885), (W + 0.06, 0.90, 0.05), 0.02, 0.012), ACO), (alm((0, -0.56, 0.82), (W, 0.26, 0.03), 0.02, 0.008), ACO)]
    for i in range(4): x = -1.2 + i * 0.8; ps += [(tubo([(x + a, 0.04 + b, 0.915) for a, b in rr(0.66, 0.50, 0.05)], 0.014, 7, 0, True), ACO), (bx((x, 0.04, 0.905), (0.62, 0.46, 0.01)), ("liso|2a2c2e|0.5|0.3|0", "liso|d8b878|0.8|0|0", "liso|7a3a1e|0.4|0|0", "liso|2a2c2e|0.5|0.3|0")[i])]
    ps += [(tubo([(x, 0.36, 0.90), (x, 0.36, 1.42), (x, -0.20, 1.52)], 0.012, 8, 3), ACO) for x in (-1.55, 0, 1.55)] + [(girar(bx((0, -0.06, 1.40), (3.1, 0.50, 0.008)), X, -24, (0, -0.06, 1.40)), "liso|dfe9ea|0.03|0.10|0.05")] + [(tubo([(-0.9, 0.05, 0.95), (-0.75, -0.30, 1.10)], 0.009, 7, 0), ACO)]; grava("f02_balcao_quente", lotes(ps))


def folha3(c, d, up, L, W, m="liso|4c8a3a|0.6|0|0"):
    """folha em coração: base c, direção d, normal up"""
    c, d, up = (np.array(q, float) for q in (c, d, up)); d /= np.linalg.norm(d); l = np.cross(d, up); l /= np.linalg.norm(l); n = np.cross(l, d); pf = [(0.0, 0.0), (0.06, 0.55), (0.22, 0.95), (0.42, 1.0), (0.65, 0.72), (0.85, 0.35), (1.0, 0.02)]
    return (par(loft([[c + d * L * u_ + l * W / 2 * w_ * s + n * (0.10 * W * abs(s) - 0.16 * L * u_ ** 2) for s in (-1, -0.5, 0, 0.5, 1)] for u_, w_ in pf], False)), m)


def viveiro():
    for nome, k in (("f02_copo_feijao_1", 0), ("f02_copo_feijao_2", 1), ("f02_copo_feijao_3", 2)):
        C1.cena_nova(); g = np.random.default_rng(k); ps = [(torno([(0.030, 0), (0.039, 0.085), (0.036, 0.085), (0.028, 0.004)], n=20), VIDRO_)] + [(esfera((g.uniform(-0.014, 0.014), g.uniform(-0.014, 0.014), 0.018 + 0.012 * j), 0.019, 9, 6), "liso|f4f2ea|0.95|0|0") for j in range(5)] + [(alm((0, -0.0395, 0.045), (0.036, 0.002, 0.020), 0.003, 0.0006), "liso|f6eccf|0.8|0|0")]
        h = (0.05, 0.13, 0.20)[k]; ps += [(tubo([(0, 0, 0.07), (0.008, 0.004, 0.07 + h * 0.5), (0.0, 0.010, 0.07 + h)], 0.0026, 6, 4), "liso|8ab85a|0.6|0|0")] + [folha3((0, 0.01, 0.07 + h), (math.cos(a), math.sin(a), 0.35), (0, 0, 1), 0.035 + 0.012 * k, 0.028 + 0.01 * k, "liso|6aa84a|0.6|0|0") for a in (0.3, 0.3 + PI)] + ([folha3((0.006, 0.006, 0.07 + h * 0.55), (0.2, -1, 0.3), (0, 0, 1), 0.04, 0.03, "liso|6aa84a|0.6|0|0")] if k else []); grava(nome, lotes(ps))
    C1.cena_nova(); g = np.random.default_rng(9); H = 9.0; ca = "uvn|bark_brown_02|0.9|7a9a50|1|0"; t = np.linspace(0, 1, 60); eixo = lambda q, f, r: np.array([0.30 * math.sin(q * 5.2) + r * math.cos(q * 15 + f), 0.26 * math.cos(q * 4.1) - 0.26 + r * math.sin(q * 15 + f), 0.25 + H * q]); ps = []
    for f, r, e in ((0, 0.13, 0.115), (TAU / 3, 0.13, 0.095), (2 * TAU / 3, 0.14, 0.080)): ps.append((tubo([eixo(q, f, r * (1 - 0.35 * q)) for q in t], [e * (1 - 0.45 * q) + 0.012 * math.sin(q * 60 + f) for q in t], 11, 0), ca))
    for i in range(74):
        q = 0.05 + 0.93 * i / 74 + g.uniform(-0.01, 0.01); a = i * 2.4 + g.uniform(-0.3, 0.3); p = eixo(q, a, 0.10); d = np.array([math.cos(a), math.sin(a), g.uniform(0.0, 0.5)]); L = g.uniform(0.30, 0.62) * (1.15 - 0.5 * q); b = p + d * 0.34 * L * 2; ps += [(tubo([p, p + d * 0.22 * L * 2 + [0, 0, 0.05], b], 0.010, 5, 3), "liso|6a9a48|0.6|0|0")] + [folha3(b, d + [0, 0, -0.35] if j == 0 else np.array([math.cos(a + j * 1.0), math.sin(a + j * 1.0), -0.25]), (0, 0, 1), L, L * 0.82, ("liso|4c8a3a|0.6|0|0", "liso|5a9a42|0.6|0|0", "liso|3f7a34|0.6|0|0")[i % 3]) for j in (0, -1, 1)]
        if i % 6 == 2: ps.append((tubo([b, b + [0.03, 0, -0.16], b + [0.07, 0.02, -0.34]], [0.012, 0.030, 0.010], 8, 4), "liso|8ab04a|0.5|0|0"))
    for i in range(9): f = i * 0.7; c0 = eixo(0.1 + 0.095 * i, f, 0.2); ps.append((tubo([c0 + [0.10 * k / 26 * math.cos(k * 0.75) + 0.10 * math.cos(f) * k / 9, 0.10 * k / 26 * math.sin(k * 0.75) + 0.10 * math.sin(f) * k / 9, 0.03 * k / 3] for k in range(27)], 0.0055, 5, 0), "liso|8ab85a|0.6|0|0"))
    ps += [(torno([(0, 0), (0.46, 0), (0.56, 0.42), (0.62, 0.42), (0.62, 0.52), (0.54, 0.52), (0.52, 0.44), (0, 0.44)], n=36), "liso|a8623e|0.85|0|0"), (torno([(0, 0.455), (0.53, 0.44)][::-1], n=30), "uvn|farm_soil|0.8|8a6a4c|1|0")]; grava("f02_pe_feijao", lotes(ps))


def trofeus():
    for k in range(3):
        C1.cena_nova(); o = ("liso|d0a040|0.24|0.85|0", "liso|b8bcc2|0.24|0.85|0", "liso|b07840|0.28|0.8|0")[k]; h = (0.42, 0.34, 0.28)[k]; e = h / 0.42; pf = [(0.055, 0.075), (0.060, 0.085), (0.020, 0.11), (0.014, 0.16), (0.026, 0.18), (0.016, 0.20), (0.055, 0.25), (0.088, 0.33), (0.092, 0.42), (0.086, 0.42), (0.080, 0.33), (0.0, 0.26)]
        ps = [(alm((0, 0, 0.0375 * e), (0.15 * e, 0.15 * e, 0.075 * e), 0.01, 0.006), "uvn|marble_01|0.4|3a3430|0.3|0"), (torno([(r * e, z * e) for r, z in pf], n=28), o), (alm((0, -0.0765 * e, 0.0375 * e), (0.09 * e, 0.003, 0.034 * e), 0.004, 0.001), LATAO)] + [(tubo([(s * 0.084 * e, 0, 0.385 * e), (s * 0.150 * e, 0, 0.375 * e), (s * 0.140 * e, 0, 0.29 * e), (s * 0.060 * e, 0, 0.255 * e)], 0.0085 * e, 8, 5), o) for s in (-1, 1)]; grava("f02_trofeu_%d" % (k + 1), lotes(ps))


# ------------------------------------------------------------------ teatro
def teatro():
    for nome, baixo in (("f02_poltrona_t", False), ("f02_poltrona_t2", True)):
        C1.cena_nova(); ve, md = "uvn|velour_velvet|0.45|a83440|1|0", "uv|plywood|0.8|8a5230|1|0"; ps = [(girar(alm((0, 0.24, 0.78), (0.52, 0.07, 0.62), 0.06, 0.03, 6, 5), X, -9, (0, 0.24, 0.45)), ve), (girar(alm((0, 0.285, 0.78), (0.54, 0.03, 0.66), 0.05, 0.012), X, -9, (0, 0.24, 0.45)), md), (girar(alm((0, 0.245, 1.105), (0.54, 0.09, 0.05), 0.02, 0.014), X, -9, (0, 0.24, 0.45)), md)]
        as_ = alm((0, 0, 0.44), (0.48, 0.44, 0.10), 0.05, 0.035, 6, 5); ps.append((as_ if baixo else girar(as_, X, -78, (0, 0.18, 0.44)), ve))
        for s in (-1, 1): ps += [(alm((s * 0.29, 0.06, 0.63), (0.055, 0.36, 0.045), 0.02, 0.012), md), (loft([[(s * 0.29 - 0.018, y, z), (s * 0.29 + 0.018, y, z)] for y, z in ((-0.10, 0.02), (-0.10, 0.10), (0.02, 0.30), (-0.10, 0.60), (0.22, 0.60), (0.28, 0.30), (0.26, 0.02))], False), "liso|2c2622|0.45|0.5|0")]; ps[-1] = (alm((s * 0.29, 0.08, 0.31), (0.036, 0.30, 0.60), 0.01, 0.006), "liso|2c2622|0.45|0.5|0")
        ps.append((alm((0.0, 0.310, 1.02), (0.05, 0.006, 0.03), 0.004, 0.002), LATAO)); grava(nome, lotes(ps))
    C1.cena_nova(); W, H = 20.0, 9.0; g_, vm = "liso|c49a45|0.36|0.7|0", "uvn|velour_velvet|0.8|7a1c28|1|0"; ps = [(muro(26.0, 13.0, 0.8, [(0, 0, W, H)], -0.4), REB("7a4038", 3.0))]                    # boca de cena
    for off, y, r in ((0.25, -0.46, 0.13), (0.72, -0.50, 0.20), (1.15, -0.44, 0.09)): c = [(-W / 2 - off, y, 0), (-W / 2 - off, y, H + off), (W / 2 + off, y, H + off), (W / 2 + off, y, 0)]; ps += [(tubo([c[i], c[i + 1]], r, 14, 0), g_) for i in range(3)] + [(esfera(c[i], r * 1.25, 14, 10), g_) for i in (1, 2)]
    ros = lambda x, z, e=1.0: [(torno([(0, 0), (0.17 * e, 0), (0.13 * e, 0.05 * e), (0.06 * e, 0.03 * e), (0.05 * e, 0.08 * e), (0, 0.10 * e)], n=16), g_)]
    for x, z in [(-W / 2 - 0.72, 0.9 + 1.35 * i) for i in range(7)] + [(W / 2 + 0.72, 0.9 + 1.35 * i) for i in range(7)] + [(-9.0 + 1.5 * i, H + 0.72) for i in range(13)]: (v, f), m = ros(x, z)[0]; v, f = girar((v, f), X, 90); ps.append(((v + [x, -0.68, z], f), m))
    es = [(0.0, -0.95), (0.55, -0.62), (0.86, -0.05), (0.80, 0.55), (0.42, 0.72), (0.0, 0.98), (-0.42, 0.72), (-0.80, 0.55), (-0.86, -0.05), (-0.55, -0.62)]; ps += [(loft([[(x * k, y, H + 1.35 + z * k) for x, z in es] for y, k in ((-0.42, 1.25), (-0.86, 1.20), (-0.92, 1.05), (-0.84, 0.95))], True, (False, True)), g_)]
    for s, boca in ((-1, 1), (1, -1)):                                                                          # duas máscaras: ri e chora
        c = np.array([s * 0.33, -0.98, H + 1.40]); ps += [(esfera(c, (0.27, 0.10, 0.36), 20, 14), "liso|efe2c4|0.45|0|0")] + [(esfera(c + [t * 0.10, -0.085, 0.07], (0.055, 0.03, 0.035), 12, 8), "liso|140e0c|0.6|0|0") for t in (-1, 1)] + [(tubo([c + [0.13 * q, -0.088 + 0.03 * q * q, -0.14 + boca * 0.055 * (q * q - 0.5) * 2] for q in np.linspace(-1, 1, 9)], 0.020, 7, 0), "liso|140e0c|0.6|0|0")]
    n = 7
    for i in range(n):                                                                                        # lambrequim de veludo com franja
        x0, x1 = -W / 2 + W * i / n, -W / 2 + W * (i + 1) / n; u = np.linspace(0, 1, 26); cai = 0.75 + 0.85 * np.sin(u * PI) ** 0.8; an = []
        for q in np.linspace(0, 1, 9): an.append(np.column_stack([x0 + (x1 - x0) * u, -0.06 - 0.10 * np.sin(q * PI) * np.sin(u * PI) - 0.05 * np.sin(u * PI * 9) * (0.3 + q * 0.4), H + 0.05 - cai * q + 0.045 * np.sin(q * 22) * np.sin(u * PI)]))
        ps += [(par(loft(an[::-1], False)), vm), (tubo(an[-1], 0.045, 7, 0), g_)] + [(tubo([an[-1][k], an[-1][k] - [0, 0, 0.20]], 0.013, 4, 0), g_) for k in range(0, 26)] + [(torno([(0, 0), (0.09, -0.10), (0.05, -0.18), (0.10, -0.55), (0, -0.56)][::-1], (x0, -0.16, H - 0.45), 10), g_)]
    grava("f02_proscenio", lotes(ps))
    C1.cena_nova(); ps = []; n = 90; u = np.linspace(0, 1, n); an = []                                          # meia cortina recolhida: 4,6 m x 9 m; origem no canto de fora, em cima
    for q in np.linspace(0, 1, 26): ap = 1 - 0.52 * math.exp(-((q - 0.60) / 0.16) ** 2) + 0.10 * max(0, q - 0.75); an.append(np.column_stack([4.6 * u * ap, -0.16 * np.sin(u * PI * 15) * (0.55 + 0.45 * q) - 0.05 * np.sin(u * PI * 4 + q * 3), np.full(n, -9.0 * q)]))
    ps += [(par(loft(an[::-1], False)), vm), (tubo([(2.35 * t, -0.24 + 0.10 * math.cos(t * PI), -5.45 + 0.22 * t) for t in np.linspace(-0.02, 1.0, 14)], 0.055, 9, 0), g_), (torno([(0, 0), (0.11, -0.12), (0.06, -0.20), (0.13, -0.70), (0, -0.72)][::-1], (0.25, -0.34, -5.5), 12), g_)]; grava("f02_cortina_palco", lotes(ps))
    # cenário de compensado: pintado de um lado, escora do outro
    def chapa(nome, cont, cor, extra=(), escora=1.6):
        C1.cena_nova(); c = [(x, z) for x, z in cont]; q = [(loft([[(x, y, z) for x, z in c] for y in (0.012, -0.012)], True, (True, False)), MADB), (loft([[(x, -0.0135, z) for x, z in c], [(x * 0.999, -0.0136, z * 0.999 + 0.001) for x, z in c]], True, (False, True)), "liso|%s|0.75|0|0" % cor)]; q += [(tubo([(0, 0.03, escora), (0, 1.0, 0.03)], 0.022, 6, 0), MADB), (bx((0, 0.5, 0.03), (0.07, 1.0, 0.05)), MADB), (bx((0, 0.03, escora / 2), (0.07, 0.04, escora)), MADB), (alm((0, 0.85, 0.12), (0.34, 0.22, 0.14), 0.04, 0.03), "uvn|rough_linen|0.4|b8a888|1|0")] + list(extra); grava(nome, lotes(q))
    nuv = lambda w, h, s: [(x, z + 0.0) for x, z in nuvem2d(w, h, s)]
    chapa("f02_cen_nuvem_1", [(x, z + 1.3) for x, z in nuv(3.4, 1.7, 1)], "f4f2ea"); chapa("f02_cen_nuvem_2", [(x, z + 2.0) for x, z in nuv(2.6, 1.3, 4)], "e8eef4", (), 2.1); a = np.arange(48) * TAU / 48; chapa("f02_cen_sol", [((0.85 + (0.38 if i % 4 < 2 else 0)) * math.cos(t), 2.6 + (0.85 + (0.38 if i % 4 < 2 else 0)) * math.sin(t)) for i, t in enumerate(a)], "eab83c", [(torno([(0, 0), (0.62, 0)][::-1], n=40), "liso|f4d468|0.7|0|0")][:0], 2.2)
    chapa("f02_cen_casa", [(-1.5, 0), (1.5, 0), (1.5, 2.0), (1.85, 2.0), (0, 3.7), (-1.85, 2.0), (-1.5, 2.0)], "e08a4a", [(bx((0, -0.018, 0.75), (0.75, 0.006, 1.5)), "liso|7a3a2e|0.7|0|0"), (bx((-0.95, -0.018, 1.25), (0.6, 0.006, 0.6)), "liso|f4e08a|0.7|0|0.2"), (bx((0.95, -0.018, 1.25), (0.6, 0.006, 0.6)), "liso|f4e08a|0.7|0|0.2")])
    chapa("f02_cen_arvore", [(-0.22, 0), (0.22, 0), (0.18, 1.7)] + [(1.25 * math.cos(t) * (1 + 0.08 * math.sin(7 * t)), 2.75 + 1.25 * math.sin(t) * (1 + 0.08 * math.sin(7 * t))) for t in np.linspace(-1.35, PI + 1.35, 34)] + [(-0.18, 1.7)], "5a9a56")
    C1.cena_nova(); ps = [(loft([[(0.55 * math.cos(t), 0.05 + 0.50 * math.sin(t) * q, 0.62 * math.sin(t) * (1 - 0.0 * q) if q > 0 else 0.62 * math.sin(t)) for t in np.linspace(0, PI, 22)] for q in (0, 1)], False), "uv|dark_wood|0.8|7a4e34|1|0")]; ps = [(par(ps[0][0]), ps[0][1]), (bx((0, 0.05, 0.01), (1.2, 0.5, 0.04)), "uv|dark_wood|0.8|7a4e34|1|0"), (tubo([(0.55 * math.cos(t), 0.04, 0.62 * math.sin(t)) for t in np.linspace(0, PI, 22)], 0.022, 7, 0), g_)]; grava("f02_concha_ponto", lotes(ps))
    C1.cena_nova(); ps = [(girar(torno([(0.09, -0.24), (0.13, -0.10), (0.13, 0.16), (0.17, 0.20), (0.17, 0.24), (0.145, 0.24), (0.115, 0.18), (0, 0.10)], n=22), X, 90), "liso|202226|0.45|0.4|0"), (tubo([(-0.17, 0, 0), (-0.17, 0, 0.26), (0, 0, 0.34), (0.17, 0, 0.26), (0.17, 0, 0)], 0.012, 7, 0), FERRO), (tubo([(0, 0, 0.34), (0, 0, 0.50)], 0.016, 7, 0), FERRO)] + [(girar(torno([(0, 0.0), (0.13, 0.0)][::-1], n=20), X, 90), "liso|ffe8b8|0.4|0|2.4")]; v, f = ps[-1][0]; ps[-1] = ((v + [0, -0.20, 0], f), ps[-1][1]); grava("f02_refletor", lotes(ps))
    C1.cena_nova(); md = "uvn|weathered_planks|1.0|a8845c|1|0"; ps = [(bx((s * 0.62, 0, 0.42), (0.10, 0.70, 0.84)), md) for s in (-1, 1)] + [(bx((0, y, 0.10), (1.34, 0.10, 0.10)), md) for y in (-0.26, 0.26)]; v, f = torno([(0, -0.55), (0.17, -0.55), (0.17, 0.55), (0, 0.55)], n=22); v, f = girar((v, f), Y, 90); ps.append(((v + [0, 0, 0.62], f), md)); ps.append((tubo([(-0.48 + 0.0154 * q, 0.19 * math.cos(q), 0.62 + 0.19 * math.sin(q)) for q in np.linspace(0, 62, 380)], 0.020, 6, 0), "uvn|rough_linen|0.3|c8b088|1|0"))
    for s in (-1, 1): v, f = engrenagem(0.30, 22, 0.05, 4, dente=0.04); v, f = girar((v, f), Z, 90); ps.append(((v + [s * 0.72, 0, 0.62], f), FERRO)); ps += [(tubo([(s * 0.76, 0, 0.62), (s * 0.90, 0, 0.62), (s * 0.90, 0.0, 0.94), (s * 1.06, 0, 0.94)], 0.020, 8, 0), FERRO)]
    grava("f02_guincho", lotes(ps))


def bebedouro_esc():
    """cocho de cimento com cinco torneiras; encosta na parede (y = 0)"""
    C1.cena_nova(); W = 2.8; ci = "uvn|concrete_wall_006|1.4|c4c4ba|1|0"; ps = [(bx((0, -0.24, 0.62), (W, 0.46, 0.05)), ci), (bx((0, -0.46, 0.72), (W, 0.05, 0.22)), ci), (bx((0, -0.03, 0.95), (W, 0.06, 0.95)), "uvn|square_tiles|0.7|b8c8c0|1|0")] + [(bx((s * (W / 2 - 0.025), -0.24, 0.72), (0.05, 0.46, 0.22)), ci) for s in (-1, 1)] + [(bx((s * 0.95, -0.24, 0.30), (0.16, 0.40, 0.60)), ci) for s in (-1, 1)] + [(tubo([(-W / 2 + 0.1, -0.075, 1.22), (W / 2 - 0.1, -0.075, 1.22)], 0.016, 8, 0), ACO)]
    for i in range(5): x = -1.1 + 0.55 * i; ps += [(tubo([(x, -0.075, 1.22), (x, -0.075, 1.10), (x, -0.20, 1.09), (x, -0.22, 1.02)], 0.013, 8, 3), LATAO), (tubo([(x - 0.035, -0.11, 1.15), (x + 0.035, -0.11, 1.15)], 0.007, 6, 0), LATAO), (tubo([(x, -0.11, 1.10), (x, -0.11, 1.15)], 0.007, 6, 0), LATAO)]
    grava("f02_bebedouro_esc", lotes(ps))


# ------------------------------------------------------------------ segunda leva: rua, torre por dentro, laboratório
def onibus():
    """Linha 13: 9,4 m, frente para -Y? não: corre em X (frente = +X), porta do lado -Y (calçada)"""
    C1.cena_nova(); L, W, H = 9.4, 2.5, 2.05; cr, ve, bo, vi = "liso|ddd2b4|0.42|0.10|0", "liso|2f5a4c|0.42|0.10|0", "liso|141416|0.75|0|0", "liso|0b1016|0.05|0.35|0"; perf = lambda k: [(y * k, z) for y, z in ((-W / 2, 0.42), (-W / 2, 1.30), (-W / 2 * 0.985, 2.25), (-W / 2 * 0.94, 2.62), (-W / 2 * 0.80, 2.84), (-W / 2 * 0.45, 2.94), (0, 2.96), (W / 2 * 0.45, 2.94), (W / 2 * 0.80, 2.84), (W / 2 * 0.94, 2.62), (W / 2 * 0.985, 2.25), (W / 2, 1.30), (W / 2, 0.42))]
    est = [(-L / 2, 0.90, 0.02), (-L / 2 + 0.10, 0.97, 0.0), (-L / 2 + 0.35, 1.0, 0), (L / 2 - 0.45, 1.0, 0), (L / 2 - 0.14, 0.97, 0.0), (L / 2, 0.88, 0.03)]; ps = [(loft([[(x, y, z - d * (z > 2.2)) for y, z in perf(k)] for x, k, d in est][::-1], True, (True, True)), cr)]
    ps += [(bx((0, s * (W / 2 + 0.004), 0.86), (L - 0.72, 0.012, 0.84)), ve) for s in (-1, 1)] + [(bx((0, s * (W / 2 + 0.010), 1.32), (L - 0.70, 0.014, 0.05)), ACO) for s in (-1, 1)] + [(bx((L / 2 + 0.002, 0, 0.88), (0.03, W * 0.84, 0.72)), ve), (bx((-L / 2 - 0.002, 0, 0.88), (0.03, W * 0.84, 0.72)), ve)]
    for s in (-1, 1):
        for i in range(7):
            x = -3.75 + i * 1.12
            if s == -1 and i == 6: continue
            ps += [(alm((x, s * (W / 2 - 0.002), 1.84), (0.98, 0.024, 0.80), 0.09, 0.004), vi), (bx((x, s * (W / 2 + 0.010), 1.98), (0.96, 0.010, 0.022)), ACO)]
        for x in (-2.75, 2.65):
            v, f = torno([(0, -0.13), (0.24, -0.13), (0.30, -0.10), (0.47, -0.12), (0.49, -0.06), (0.49, 0.06), (0.47, 0.12), (0, 0.12)], n=30); v, f = girar((v, f), X, 90); ps.append(((v + [x, s * (W / 2 - 0.15), 0.49], f), bo)); v, f = torno([(0, 0), (0.22, 0.01), (0.23, 0.04), (0.10, 0.05), (0.09, 0.09), (0, 0.10)], n=22); v, f = girar((v, f), X, 90 * s * -1 + (0 if s < 0 else 0)); ps.append(((v * [1, 1, 1] + [x, s * (W / 2 - 0.03), 0.49], f), ACO)); ps.append((loft([[(x + 0.62 * math.cos(t), s * (W / 2 + 0.012), 0.42 + 0.62 * math.sin(t)) for t in np.linspace(0, PI, 22)], [(x, s * (W / 2 + 0.012), 0.42)] * 22][:: -s], False), bo))
    ps += [(alm((3.05, -W / 2 - 0.004, 1.42), (0.86, 0.03, 1.94), 0.05, 0.005), ACO), (bx((2.84, -W / 2 - 0.022, 1.55), (0.33, 0.012, 1.50)), vi), (bx((3.26, -W / 2 - 0.022, 1.55), (0.33, 0.012, 1.50)), vi)]
    ps += [(alm((L / 2 - 0.02, s * 0.56, 1.92), (0.07, 1.04, 0.98), 0.02, 0.01), vi) for s in (-1, 1)] + [(alm((L / 2 - 0.03, 0, 2.60), (0.10, 1.10, 0.24), 0.02, 0.01), "liso|17140c|0.5|0|0"), (alm((-L / 2 + 0.02, 0, 1.98), (0.07, 1.70, 0.66), 0.02, 0.01), vi)]
    for s in (-1, 1): v, f = torno([(0.13, 0), (0.15, 0.02), (0.13, 0.05), (0, 0.06)], n=22); v, f = girar((v, f), Y, 90); ps += [((v + [L / 2 - 0.0, s * 0.86, 0.92], f), ACO), (esfera((L / 2 + 0.035, s * 0.86, 0.92), (0.03, 0.105, 0.105), 14, 9), "liso|e8e4d0|0.15|0|0"), (alm((-L / 2 - 0.02, s * 0.98, 0.92), (0.03, 0.16, 0.22), 0.01, 0.005), "liso|8a1a14|0.3|0|0"), (tubo([(L / 2 - 0.10, s * 1.18, 2.40), (L / 2 + 0.22, s * 1.42, 2.36), (L / 2 + 0.24, s * 1.44, 2.05)], 0.014, 7, 3), FERRO), (alm((L / 2 + 0.24, s * 1.44, 1.90), (0.05, 0.16, 0.34), 0.02, 0.01), bo)]
    ps += [(alm((s * (L / 2 + 0.05), 0, 0.50), (0.16, W * 0.97, 0.20), 0.05, 0.02), ACO) for s in (-1, 1)] + [(bx((L / 2 + 0.025, 0, 0.92), (0.02, 1.10, 0.06)), ACO)] + [(bx((L / 2 + 0.022, 0, 0.72 + 0.075 * k), (0.02, 1.0, 0.03)), bo) for k in range(5)] + [(alm((x, 0, 2.99), (0.9, 0.8, 0.10), 0.04, 0.03), cr) for x in (-2.4, 0.8)]; grava("f02_onibus", lotes(ps))


def poste_fio():
    """poste de madeira com cruzeta, isoladores e transformador; 8,2 m"""
    C1.cena_nova(); md = "uvn|bark_brown_02|1.3|7a6a5a|1|0"; v, f = torno([(0.15, 0), (0.14, 2.5), (0.105, 8.2), (0, 8.24)], n=14); ps = [((v, f), md)] + [(alm((0, -0.10, z), (2.2, 0.10, 0.12), 0.01, 0.006), md) for z in (7.7, 7.0)]
    for z in (7.76, 7.06): ps += [(torno([(0.012, 0), (0.012, 0.06), (0.045, 0.07), (0.05, 0.11), (0.03, 0.13), (0.042, 0.16), (0.02, 0.19), (0, 0.20)], (x, -0.10, z), 12), "liso|5a3a2a|0.2|0|0") for x in (-0.98, -0.55, 0.55, 0.98)]
    ps += [(torno([(0, 0), (0.27, 0), (0.29, 0.04), (0.29, 0.72), (0.27, 0.76), (0, 0.80)], (0, -0.44, 5.7), 22), "liso|5a6066|0.5|0.4|0"), (bx((0, -0.15, 6.1), (0.12, 0.22, 0.5)), FERRO)] + [(torno([(0.02, 0), (0.045, 0.05), (0.03, 0.10), (0.045, 0.15), (0.01, 0.20), (0, 0.20)], (x, -0.44, 6.48), 10), "liso|5a3a2a|0.2|0|0") for x in (-0.13, 0.13)] + [(tubo([(0.13, -0.44, 6.68), (0.45, -0.25, 6.95), (0.55, -0.10, 7.2)], 0.010, 5, 5), PRETO), (tubo([(-0.13, -0.44, 6.68), (-0.45, -0.25, 6.95), (-0.55, -0.10, 7.2)], 0.010, 5, 5), PRETO)]
    ps += [(tubo([(s * 0.13, 0, z), (s * 0.30, 0, z)], 0.010, 6, 0), FERRO) for k, z in enumerate(np.arange(2.6, 6.8, 0.42)) for s in ((-1,) if k % 2 else (1,))]; grava("f02_poste_fio", lotes(ps))


def banco_praca():
    C1.cena_nova(); md = "uv|weathered_planks|1.2|a8845c|1|0"; ps = [(alm((0, -0.16 + 0.115 * i, 0.44 + 0.006 * i), (1.7, 0.095, 0.035), 0.01, 0.006), md) for i in range(4)] + [(girar(alm((0, 0.27, 0.62 + 0.13 * i), (1.7, 0.030, 0.10), 0.01, 0.006), X, -12, (0, 0.24, 0.45)), md) for i in range(3)]
    for s in (-1, 1): x = s * 0.72; ps += [(tubo([(x, -0.24, 0), (x, -0.20, 0.20), (x, -0.23, 0.41), (x, 0.0, 0.425), (x, 0.20, 0.43), (x, 0.27, 0.60), (x, 0.36, 1.0)], 0.020, 8, 4), FERRO), (tubo([(x, 0.30, 0), (x, 0.20, 0.18), (x, 0.20, 0.43)], 0.020, 8, 4), FERRO), (tubo([(x, -0.20, 0.42), (x, -0.27, 0.58), (x, -0.16, 0.68), (x, 0.10, 0.67), (x, 0.28, 0.70)], 0.015, 8, 4), FERRO), (tubo([(x, -0.20 + 0.10 * math.cos(q), 0.22 + 0.10 * math.sin(q)) for q in np.linspace(0, TAU, 18)[:-1]], 0.010, 6, 0, True), FERRO)]
    grava("f02_banco_praca", lotes(ps))


def torre_mostrador(W=9.0, H=7.0, R=2.55, cz=3.3, E=0.40):
    """parede da torre com o furo redondo do mostrador; origem no meio da base, face de fora em y = 0"""
    C1.cena_nova(); m = 128; a = np.arange(m) * TAU / m + PI / 4; c = lambda r, y: [(r * math.cos(t), y, cz + r * math.sin(t)) for t in a]; bd = []
    for t in a: dx, dz = math.cos(t), math.sin(t); k = min((W / 2) / max(abs(dx), 1e-9), ((H - cz) if dz > 0 else cz) / max(abs(dz), 1e-9)); bd.append((dx * k, dz * k + cz))
    f_ = [(x, 0.0, z) for x, z in bd]; b_ = [(x, E, z) for x, z in bd]; br = TIJ("a08a78", 2.4); ps = [(loft([f_, c(R, 0.0)], True), br), (loft([c(R, E), b_], True), br), (loft([c(R, 0.0), c(R, E)], True), PEDRA)]
    n = 24
    for i in range(n): t0, t1 = TAU * (i + 0.03) / n, TAU * (i + 0.97) / n; q = np.linspace(t0, t1, 7); r1 = 3.10 if i % 6 else 3.28; ps.append((loft([[(r * math.cos(t), y, cz + r * math.sin(t)) for r, y in ((R + 0.20, -0.02), (R + 0.24, -0.13), (r1 - 0.05, -0.13), (r1, -0.02))] for t in q], True, (True, True)), PEDRA)); ps[-1] = ((ps[-1][0][0], [k[::-1] for k in ps[-1][0][1]]), PEDRA)
    ps += [(bx((s * (W / 2 - 0.35), -0.06, H / 2), (0.70, 0.14, H)), PEDRA) for s in (-1, 1)] + [(bx((0, -0.12, z), (W + 0.30, 0.30, h)), PEDRA) for z, h in ((0.11, 0.22), (H - 0.14, 0.28))]; grava("f02_torre_mostrador", lotes(ps))


def engrenagens():
    ouro, fe = "liso|b89040|0.35|0.75|0", "liso|2c3034|0.42|0.6|0"
    for i, (r_, n, m, k) in enumerate(((0.62, 44, ouro, 6), (0.44, 32, ouro, 5), (0.26, 20, fe, 4))): C1.cena_nova(); grava("f02_engrenagem_%d" % (i + 1), [(engrenagem(r_, n, 0.07, k, dente=0.050), m)])
    C1.cena_nova(); ps = []                                                                                   # cavalete vazio: as rodas giram no jogo
    for y in (-0.55, 0.55): ps += [(tubo([(s * 1.25, y, 0), (s * 0.95, y, 1.9)], 0.055, 10, 0), fe) for s in (-1, 1)] + [(tubo([(-1.2, y, z), (1.2, y, z)], 0.045, 10, 0), fe) for z in (0.35, 1.9)] + [(tubo([(-0.70, y, 0.35), (-0.70, y, 1.9)], 0.030, 9, 0), fe), (tubo([(0.35, y, 0.35), (0.35, y, 1.9)], 0.030, 9, 0), fe)]
    ps += [(tubo([(s * 1.2, -0.55, z), (s * 1.2, 0.55, z)], 0.04, 9, 0), fe) for s in (-1, 1) for z in (0.35,)] + [(tubo([(s * 0.97, -0.55, 1.9), (s * 0.97, 0.55, 1.9)], 0.04, 9, 0), fe) for s in (-1, 1)] + [(tubo([(x, -0.62, z), (x, 0.62, z)], 0.030, 9, 0), fe) for x, z in ((-0.55, 1.05), (0.30, 1.42), (0.80, 1.00))]
    v, f = torno([(0, -0.24), (0.26, -0.24), (0.26, -0.21), (0.21, -0.20), (0.21, 0.20), (0.26, 0.21), (0.26, 0.24), (0, 0.24)], n=28); v, f = girar((v, f), X, 90); ps += [((v + [-0.55, 0.30, 1.05], f), "uv|plywood|0.8|a87c50|1|0"), (tubo([(-0.55 + 0.222 * math.cos(q), 0.12 + q * 0.0085, 1.05 + 0.222 * math.sin(q)) for q in np.linspace(0, 42, 220)], 0.012, 5, 0), "liso|8a7a5c|0.8|0|0"), (tubo([(0, 0, 1.9), (0, 0, 2.86)], 0.032, 10, 0), fe), (esfera((0, 0, 2.80), 0.11, 16, 10), ouro)]; grava("f02_relogio_cavalete", lotes(ps))
    C1.cena_nova(); ps = [(alm((0, 0, 0.05), (0.42, 0.30, 0.10), 0.03, 0.015), fe), (bx((0, 0, 0.42), (0.10, 0.12, 0.70)), fe), (torno([(0, -0.07), (0.09, -0.07), (0.09, 0.07), (0, 0.07)], n=18), ouro)]; v, f = girar(ps[-1][0], X, 90); ps[-1] = ((v + [0, 0, 0.74], f), ouro); grava("f02_alavanca_base", lotes(ps)); C1.cena_nova(); grava("f02_alavanca_haste", [(tubo([(0, 0, 0), (0, 0, 0.92)], 0.022, 10, 0), ACO), (esfera((0, 0, 0.98), 0.055, 16, 10), "liso|a8281e|0.3|0|0")])


def vidro_derretido():
    """janela 2,0 x 1,7 com o vidro escorrido para dentro (-Y) e a poça no chão a 1,45 m abaixo; origem no meio do peitoril"""
    C1.cena_nova(); g = np.random.default_rng(12); W, H = 2.0, 1.7; vd, fr = "liso|9fb8b8|0.06|0.25|0.03", "liso|4a5652|0.6|0.2|0"; ps = [(bx((s * (W / 2 + 0.05), -0.05, H / 2), (0.10, 0.14, H + 0.2)), fr) for s in (-1, 1)] + [(bx((0, -0.05, z), (W + 0.2, 0.14, 0.10)), fr) for z in (-0.05, H + 0.05)] + [(bx((0, -0.02, H / 2), (0.06, 0.08, H)), fr)]
    n, k = 60, 36; u = np.linspace(-1, 1, n); A = np.zeros((k, n, 3)); ond = lambda x: 0.55 * np.sin(x * 9 + 1) + 0.3 * np.sin(x * 23) + 0.25 * np.sin(x * 5.3 + 2)
    for i, t in enumerate(np.linspace(0, 1, k)):
        topo = H * (0.96 - 0.34 * np.exp(-((u - 0.35) / 0.28) ** 2) - 0.24 * np.exp(-((u + 0.55) / 0.22) ** 2)); z = topo * (1 - t) - 0.16 * t * (1 + 0.8 * ond(u)); barr = 0.05 + 0.24 * np.sin(PI * min(1, t * 0.93)) ** 1.5 * (1 + 0.4 * ond(u * 1.3)) + 0.16 * t ** 3; A[i] = np.column_stack([u * W / 2 * (1 - 0.03 * t), -barr, z])
    v, f = loft(A, False); ps.append((par((v, f)), vd))
    for _ in range(15): x = g.uniform(-0.92, 0.92); z0 = g.uniform(0.0, 0.7); L = g.uniform(0.3, 1.35); y0 = -0.24; pt = [(x, y0 + 0.05, z0 + 0.10), (x, y0 - 0.02, z0), (x + g.normal(0, 0.01), y0 - 0.03, z0 - L * 0.5), (x + g.normal(0, 0.015), y0 - 0.03, z0 - L)]; e = g.uniform(0.014, 0.036); ps += [(tubo(pt, [e * 1.7, e, e * 0.55, e * 0.62], 9, 4), vd), (esfera((pt[-1][0], pt[-1][1], pt[-1][2] - e * 0.6), (e * 1.15, e * 1.15, e * 1.7), 12, 8), vd)]
    a = np.arange(48) * TAU / 48; r = 0.62 * (1 + 0.22 * np.sin(a * 3 + 1) + 0.13 * np.sin(a * 7)); pr = [[(0.1 + 1.35 * r[i] * q * math.cos(t), -0.55 + 0.75 * r[i] * q * math.sin(t), -1.45 + z) for i, t in enumerate(a)] for q, z in ((1.0, 0.002), (0.97, 0.018), (0.80, 0.026), (0.02, 0.028))]; ps.append((loft(pr, True, (False, True)), vd)); grava("f02_vidro_derretido", lotes(ps))


def bancada_lab():
    """bancada de laboratório de escola: azulejo branco em cima, madeira embaixo, cuba, torneira de pescoço e dois bicos de gás; 2,4 m"""
    C1.cena_nova(); W = 2.4; md, az = "uv|dark_wood|0.9|8a6444|1|0", "uvn|square_tiles|0.9|e8ece6|1|0"; ps = [(alm((0, 0, 0.90), (W, 0.86, 0.06), 0.02, 0.010), az), (bx((0, 0.02, 0.46), (W - 0.10, 0.74, 0.80)), md), (bx((0, 0.02, 0.04), (W - 0.16, 0.66, 0.08)), PRETO)]
    for i in range(4): x = -0.86 + i * 0.573; ps += [(alm((x, -0.362, 0.43), (0.53, 0.024, 0.60), 0.01, 0.006), md), (alm((x, -0.362, 0.80), (0.53, 0.024, 0.11), 0.01, 0.006), md), (esfera((x, -0.39, 0.80), 0.016, 10, 7), LATAO), (esfera((x + (0.20 if i % 2 else -0.20), -0.39, 0.58), 0.016, 10, 7), LATAO)]
    ps += [(alm((0.72, 0.05, 0.925), (0.52, 0.42, 0.018), 0.05, 0.006), "liso|c8ccca|0.25|0.2|0"), (alm((0.72, 0.05, 0.930), (0.44, 0.34, 0.016), 0.04, 0.004), "liso|3a3e40|0.35|0.2|0"), (tubo([(0.72, 0.32, 0.92), (0.72, 0.32, 1.28), (0.72, 0.22, 1.40), (0.72, 0.08, 1.36), (0.72, 0.05, 1.22)], 0.015, 9, 5), ACO)]
    for x in (-0.75, -0.05): ps += [(torno([(0.035, 0), (0.030, 0.02), (0.014, 0.03), (0.014, 0.13), (0, 0.14)], (x, 0.30, 0.93), 12), LATAO), (tubo([(x, 0.30, 1.03), (x, 0.18, 1.04)], 0.009, 7, 0), LATAO), (alm((x, 0.30, 1.085), (0.07, 0.012, 0.016), 0.004, 0.003), "liso|c8a020|0.4|0|0")]
    grava("f02_bancada_lab", lotes(ps))


def moveis2():
    C1.cena_nova(); md = "uv|dark_wood|0.9|6a4430|1|0"; W, D, H = 2.0, 0.46, 2.1; ps = [(alm((0, 0, 0.30), (W, D, 0.60), 0.02, 0.010), md), (alm((0, 0, H - 0.06), (W + 0.10, D + 0.08, 0.12), 0.02, 0.012), md), (bx((0, D / 2 - 0.012, 1.30), (W - 0.04, 0.02, 1.42)), "liso|2f4a3e|0.9|0|0")] + [(bx((sx * (W / 2 - 0.03), sy * (D / 2 - 0.03), 1.30), (0.06, 0.06, 1.42)), md) for sx in (-1, 1) for sy in (-1, 1)]     # vitrine: prateleiras em z = 0,62 / 1,10 / 1,56
    ps += [(bx((0, 0, z), (W - 0.12, D - 0.10, 0.012)), VIDRO_) for z in (1.10, 1.56)] + [(bx((0, -D / 2 + 0.02, 1.30), (W - 0.12, 0.006, 1.40)), "liso|dfe9ea|0.03|0.10|0.05"), (bx((0, -D / 2 + 0.018, 1.30), (0.035, 0.020, 1.40)), md)] + [(bx((s * (W / 2 - 0.03), 0, 1.30), (0.006, D - 0.12, 1.40)), "liso|dfe9ea|0.03|0.10|0.05") for s in (-1, 1)] + [(alm((s * W / 4, -D / 2 - 0.004, 0.31), (W / 2 - 0.12, 0.016, 0.44), 0.02, 0.008), md) for s in (-1, 1)] + [(bx((0, -D / 2 + 0.07, H - 0.14), (W - 0.2, 0.05, 0.03)), "liso|fff0d0|0.5|0|2.0")]; grava("f02_vitrine", lotes(ps))
    C1.cena_nova(); br = "liso|e4e0d2|0.45|0.1|0"; ps = [(tubo([(-1.5, 0, 0), (-1.5, 0, 2.0), (1.5, 0, 2.0), (1.5, 0, 0)], 0.045, 12, 0), br)] + [(tubo([(s * 1.5, 0, 2.0), (s * 1.5, 0.45, 1.98), (s * 1.5, 0.95, 0.03), (s * 1.5, 0, 0.03)], 0.022, 9, 0), br) for s in (-1, 1)] + [(tubo([(-1.5, 0.95, 0.03), (1.5, 0.95, 0.03)], 0.022, 9, 0), br)]; rede = "liso|c8c8c0|0.9|0|0"      # trave de futsal com rede
    P = lambda u, t: np.array([-1.5 + 3.0 * u, *((0.45 * (t / 0.2), 2.0 - 0.02 * t / 0.2) if t < 0.2 else (0.45 + 0.50 * (t - 0.2) / 0.8 + 0.12 * math.sin(PI * (t - 0.2) / 0.8), 1.98 - 1.95 * (t - 0.2) / 0.8))]); ps += [(tubo([P(u, t) for t in np.linspace(0, 1, 12)], 0.0035, 4, 0), rede) for u in np.linspace(0, 1, 23)] + [(tubo([P(u, t) for u in np.linspace(0, 1, 12)], 0.0035, 4, 0), rede) for t in np.linspace(0, 1, 19)]
    for s in (-1, 1):
        for k in range(1, 13): z = 2.0 * k / 13; ps.append((tubo([(s * 1.5, 0, z), (s * 1.5, 0.95 - 0.5 * z / 2.0 + 0.08, z)], 0.0035, 4, 0), rede))
        for k in range(1, 6): y = 0.95 * k / 6; ps.append((tubo([(s * 1.5, y, 0.03), (s * 1.5, y * 0.62, 1.99)], 0.0035, 4, 0), rede))
    grava("f02_trave", lotes(ps))
    C1.cena_nova(); lu = "liso|eef6e6|0.4|0|3.0"; ps = [(alm((0, 0, -0.42), (1.30, 0.24, 0.07), 0.03, 0.015), "liso|d8dad2|0.45|0.2|0"), (loft([[(x, y, z) for y, z in ((-0.05, -0.44), (-0.17, -0.52), (-0.165, -0.525), (-0.04, -0.455))] for x in (-0.64, 0.64)], True, (True, True)), "liso|d8dad2|0.45|0.2|0"), (loft([[(x, y, z) for y, z in ((0.05, -0.44), (0.17, -0.52), (0.165, -0.525), (0.04, -0.455))] for x in (0.64, -0.64)], True, (True, True)), "liso|d8dad2|0.45|0.2|0")] + [(tubo([(-0.60, s * 0.062, -0.485), (0.60, s * 0.062, -0.485)], 0.017, 10, 0), lu) for s in (-1, 1)] + [(tubo([(s * 0.5, 0, -0.39), (s * 0.5, 0, 0)], 0.006, 6, 0), FOSCO) for s in (-1, 1)]; grava("f02_calha", lotes(ps))
    C1.cena_nova(); ps = [(torno([(0, 0), (0.09, 0), (0.08, -0.04), (0.012, -0.06), (0.012, -1.30), (0.075, -1.32), (0.085, -1.40), (0.0, -1.40)][::-1], n=20), LATAO), (esfera((0, 0, -1.62), 0.25, 24, 16), "liso|fff0cc|0.5|0|1.9"), (tubo([(0.085 * math.cos(a), 0.085 * math.sin(a), -1.40) for a in np.arange(20) * TAU / 20], 0.010, 6, 1, True), LATAO)]; grava("f02_globo_luz", lotes(ps))
    C1.cena_nova(); esc = "liso|17171a|0.5|0|0"; cx = lambda p: girar(p, X, 90); ps = [(cx(torno([(0, -0.05), (0.19, -0.05), (0.20, -0.03), (0.20, 0.02), (0.185, 0.04), (0.18, 0.02), (0, 0.02)], n=36)), "liso|2a2622|0.4|0.2|0"), (cx(torno([(k, 0.0215) for k in (0, 0.03, 0.06, 0.09, 0.12, 0.135, 0.140, 0.178)], n=72)), "liso|efe8d4|0.6|0|0.05")]                # relógio de parede parado em 07h13
    for i in range(60): t = i * TAU / 60; q = i % 5 == 0; v, f = girar(bx((0, -0.024, 0.160 if q else 0.166), (0.010 if q else 0.003, 0.002, 0.024 if q else 0.012)), Y, math.degrees(t)); ps.append(((v, f), esc))
    ps += [(girar(bx((0, -0.028, 0.040), (0.012, 0.003, 0.105)), Y, 216.5), esc), (girar(bx((0, -0.032, 0.058), (0.007, 0.003, 0.150)), Y, 78), esc), (esfera((0, -0.032, 0), (0.010, 0.006, 0.010), 10, 7), esc)]; grava("f02_relogio_parede", lotes(ps))
    C1.cena_nova(); al = "liso|b8bcc0|0.28|0.75|0"; ps = [(bx((0, 0, 0.007), (0.40, 0.29, 0.012)), al)] + [(bx((x, y, 0.014), (w, d, 0.004)), "liso|8a8e92|0.35|0.7|0") for x, y, w, d in ((-0.095, -0.035, 0.17, 0.17), (0.095, -0.035, 0.17, 0.17), (-0.12, 0.10, 0.12, 0.07), (0.03, 0.10, 0.14, 0.07))] + [(torno([(0.026, 0.012), (0.033, 0.10)], (0.155, 0.10, 0), 8), VIDRO_)]; grava("f02_bandeja_longe", lotes(ps))
    C1.cena_nova(); ps = [(bx((0, -0.012, 0), (1.8, 0.024, 1.1)), "uvn|rough_linen|0.5|b8925c|1|0")] + [(bx((s * 0.92, -0.018, 0), (0.05, 0.036, 1.20)), "uv|dark_wood|0.9|8a6040|1|0") for s in (-1, 1)] + [(bx((0, -0.018, s * 0.575), (1.89, 0.036, 0.05)), "uv|dark_wood|0.9|8a6040|1|0") for s in (-1, 1)]; grava("f02_mural_cortica", lotes(ps))


def bola():
    """bola de futebol de gomos, 22 cm, centro na origem"""
    C1.cena_nova(); fi = (1 + 5 ** 0.5) / 2; ic = np.array([(0, a, b * fi) for a in (-1, 1) for b in (-1, 1)] + [(a, b * fi, 0) for a in (-1, 1) for b in (-1, 1)] + [(b * fi, 0, a) for a in (-1, 1) for b in (-1, 1)], float); ic /= np.linalg.norm(ic[0]); v, f = esfera((0, 0, 0), 0.11, 56, 36); n = v / np.linalg.norm(v, axis=1)[:, None]; ce = np.array([n[list(q)].mean(0) for q in f]); ce /= np.linalg.norm(ce, axis=1)[:, None]; pr = (ce @ ic.T).max(1) > math.cos(0.36); grava("f02_bola", [((v, [q for q, p in zip(f, pr) if p]), "liso|1a1a1c|0.45|0|0"), ((v, [q for q, p in zip(f, pr) if not p]), "liso|d8d2c2|0.55|0|0")])


ESC = dict(bola=bola, onibus=onibus, poste=poste_fio, banco=banco_praca, mostrador=torre_mostrador, engrenagens=engrenagens, derretido=vidro_derretido, bancada=bancada_lab, moveis2=moveis2, casa_a=casa_a, casa_b=casa_b, casa_c=casa_c, casa_d=casa_d, papelaria=papelaria, janela=esc_janela, portal=esc_portal, portao=esc_portao, torre=torre, passarela=passarela_esc, armario=armario, porta=porta_sala, quadro=quadro_negro, cabideiro=cabideiro, treino=cadeira_treino, refeitorio=refeitorio, viveiro=viveiro, trofeus=trofeus, teatro=teatro, bebedouro=bebedouro_esc)
if __name__ == "__main__":
    import traceback
    for n in ([x for x in sys.argv[sys.argv.index("--") + 1:]] if "--" in sys.argv else []) or list(ESC):
        try: ESC[n]()
        except Exception: traceback.print_exc(); print("[cri4] FALHOU", n, flush=True)
