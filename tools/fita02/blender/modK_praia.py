# -*- coding: utf-8 -*-
"""Praia sem mar (andar 10): farol, lanterna e lente, barco, marcos dos onze corredores, orla, quiosque, cercas e máquinas do mar.
Saída: assets/fita02/mod/f02_*.glb      blender -b --factory-startup --python tools/fita02/blender/modK_praia.py -- [nomes]
Frente das peças = -Y (vira +Z no Godot)."""
import os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from modJ_escola import *

def PIN(h, m=1.3): return "uvn|weathered_planks|%s|%s|1|0" % (m, h)             # madeira pintada e descascando
def CHA(h, m=1.6): return "uvn|rusty_painted_metal|%s|%s|1|0" % (m, h)
BRUTA, CINZA, FERRO2, VIDRO2 = "uv|weathered_planks|1.5|c8b090|1|0", "uv|wood_planks_grey|1.5|c0b4a0|1|0", "liso|24292c|0.5|0.55|0", "liso|c8dcd8|0.10|0.05|0.02"
CORDA, SAPE, FIBRA = "liso|a8946a|0.9|0|0", "uv|withered_grass|0.9|e0c088|1|0", "uvn|bark_brown_02|0.8|8a6c4c|1|0"
def sm(a, b, x): t = np.clip((x - a) / (b - a), 0, 1); return t * t * (3 - 2 * t)
def em(vf, d): return np.asarray(vf[0]) + np.array(d, float), vf[1]
def novo(): C1.cena_nova()
def anel(perfil, c=(0, 0, 0), n=32, laco=True):
    """revolucao oca: torno() tampa as pontas com um disco; aqui o perfil fecha em laco ou fica aberto"""
    p = list(perfil) + ([perfil[0]] if laco else []); return loft([[np.array(c) + [r * math.cos(a), r * math.sin(a), z] for a in np.arange(n) * TAU / n] for r, z in p], True, (False, False))
def esc_(p): return p


# ------------------------------------------------------------------ farol
TH, LAN, SER = 17.4, 17.4, 14.9
def RF(z): return 4.30 - 1.05 * min(1.0, max(0.0, z / 16.4)) ** 0.85


def furada(zs, n, furos, esp, mats, dentro):
    """casca afunilada com furos de verdade. furos = [(gomo0, gomo1, z0, z1)]; gomo 0 = frente (-Y), crescendo para +X"""
    ps = []; c = lambda i, z, r: (r * math.sin(TAU * i / n), -r * math.cos(TAU * i / n), z); oco = lambda i, zm: any((i - a) % n < b - a and z0 < zm < z1 for a, b, z0, z1 in furos)
    for z0, z1, m, rr in mats + [(zs[0], zs[-1], dentro, -esp)]:
        q = [z for z in zs if z0 - 1e-6 <= z <= z1 + 1e-6]; V = [c(i, z, RF(z) + rr) for z in q for i in range(n)]; F = []
        for j in range(len(q) - 1):
            for i in range(n):
                if not oco(i, (q[j] + q[j + 1]) / 2): a, b = j * n + i, j * n + (i + 1) % n; F.append([a, b, b + n, a + n] if rr > -0.2 else [a, a + n, b + n, b])
        ps.append(((np.array(V), F), m))
    for a, b, z0, z1 in furos:
        for i0, zz, s in ((None, z0, 1), (None, z1, -1)):
            V = [c(i, zz, RF(zz) + r) for r in (0.0, -esp) for i in range(a, b + 1)]; k = b - a + 1; F = [[i, i + 1, i + 1 + k, i + k][::s] for i in range(k - 1)]; ps.append(((np.array(V), F), PEDRA))
        for i, s in ((a, -1), (b, 1)): V = [c(i, z0, RF(z0)), c(i, z1, RF(z1)), c(i, z1, RF(z1) - esp), c(i, z0, RF(z0) - esp)]; ps.append(((np.array(V), [[0, 1, 2, 3][::s]]), PEDRA))
    return ps


JAN = [(324.5, 3.0), (270.0, 6.1), (216.0, 9.2), (162.0, 12.3), (62.0, 15.6), (250.0, 15.6)]


def tabuas(R, z, corta, larg=0.17, m=None, esp=0.05):
    """assoalho redondo de tábua corrida (ao longo de Y), com corta(x, y) -> True onde não tem chão"""
    ps = []; m = m or BRUTA; x = -R + larg / 2
    while x < R - 0.02:
        L = math.sqrt(max(0, R * R - x * x)); ys = np.linspace(-L, L, 121); ini = None
        for k, y in enumerate(ys):
            c = corta(x, y)
            if not c and ini is None: ini = y
            if ini is not None and (c or k == 120):
                if y - ini > 0.08: ps.append((bx((x, (ini + y) / 2, z - esp / 2), (larg - 0.008, y - ini, esp)), m))
                ini = None
        x += larg
    return ps


def farol():
    novo(); n = 64; br, vm = "uvn|painted_plaster_wall|2.6|e4dfd0|1|0", "uvn|painted_plaster_wall|2.6|a5342a|1|0"; fu = [(-3, 3, 0.0, 2.35)]
    for g_, z in JAN: i = int(round(g_ / 360 * n)); fu.append((i - 1, i + 1, z, z + 1.05))
    zs = sorted({0.0, 0.9, 4.9, 8.2, 11.4, 14.4, TH} | {z for f in fu for z in f[2:]} | {round(k * 0.9, 2) for k in range(20) if k * 0.9 < TH})
    ps = furada(zs, n, fu, 0.50, [(0.0, 0.9, "uvn|stone_block_wall|1.8|6e6a62|1|0", 0.0), (0.9, 4.9, br, 0.0), (4.9, 8.2, vm, 0.0), (8.2, 11.4, br, 0.0), (11.4, 14.4, vm, 0.0), (14.4, TH, br, 0.0)], "uvn|whitewashed_brick|2.2|cfc8b6|1|0")
    ps += [(loft([[(q_ * math.sin(a), -q_ * math.cos(a), z_) for q_, z_ in ((RF(0.9) - 0.02, 0.86), (RF(0.9) + 0.10, 0.88), (RF(0.9) + 0.10, 0.98), (RF(0.9) - 0.02, 1.04))] for a in np.radians(np.linspace(17.5, 342.5, 61))], True, (True, True)), PEDRA)] + [(anel([(RF(z) - 0.02, z - 0.10), (RF(z) + 0.07, z - 0.07), (RF(z) + 0.07, z + 0.07), (RF(z) - 0.02, z + 0.10)], n=n), PEDRA) for z in (4.9, 8.2, 11.4, 14.4)]
    for g_, z in JAN:                                                                 # moldura, peitoril e caixilho
        r = RF(z); q = [(bx((0, -r - 0.04, z - 0.06), (0.98, 0.34, 0.12)), PEDRA), (bx((0, -r - 0.02, z + 1.12), (0.98, 0.20, 0.14)), PEDRA)] + [(bx((s * 0.43, -r - 0.01, z + 0.53), (0.12, 0.16, 1.06)), PEDRA) for s in (-1, 1)] + [(bx((0, -r + 0.22, z + 0.525), (0.035, 0.04, 1.05)), FERRO2), (bx((0, -r + 0.22, z + 0.55), (0.76, 0.04, 0.035)), FERRO2)]; ps += [(girar(vf, Z, g_), m) for vf, m in q]
    r = RF(0); ps += [(bx((s * 0.98, -r + 0.05, 1.20), (0.62, 0.70, 2.40)), PEDRA) for s in (-1, 1)] + [(bx((0, -r + 0.05, 2.56), (2.75, 0.80, 0.34)), PEDRA), (loft([[(-1.5, y, 2.73), (1.5, y, 2.73), (0, y, 3.45)] for y in (-r - 0.42, -r + 0.42)][::-1], True, (True, True)), PEDRA), (bx((0, -r - 0.30, -0.09), (3.0, 1.5, 0.18)), PEDRA), (bx((0, -r - 0.10, 0.015), (1.34, 0.9, 0.03)), PEDRA)]
    # mísulas e galeria
    for k in range(24): ps.append((girar(loft([[(x, -y, z) for y, z in ((RF(16.4) - 0.05, 15.9), (RF(16.4) + 0.18, 16.0), (4.30, 17.02), (4.30, 17.16), (RF(17) - 0.05, 17.16))] for x in (-0.09, 0.09)], True, (True, True)), Z, 7.5 + k * 15), PEDRA))
    ps += [(anel([(2.45, 17.12), (4.38, 17.12), (4.50, 17.18), (4.50, 17.34), (4.44, TH), (2.45, TH)], n=n), "uvn|concrete_wall_006|2.0|b4ac9c|1|0")]
    gr = "liso|22282a|0.45|0.55|0"; ps += [aro(4.32, TH + z, rr, gr, 72, 7) for z, rr in ((0.12, 0.012), (0.42, 0.012), (0.72, 0.012), (1.04, 0.026))] + [(tubo([(4.32 * math.sin(a), -4.32 * math.cos(a), TH), (4.32 * math.sin(a), -4.32 * math.cos(a), TH + 1.06)], 0.022, 7, 0), gr) for a in np.arange(28) * TAU / 28]
    # sala de serviço (chegada do caracol no norte, meia-lua de chão no oeste) e assoalho da lanterna com o alçapão da escada
    ri = RF(SER) - 0.48
    def furo(x, y): r_ = math.hypot(x, y); a = math.degrees(math.atan2(x, -y)) % 360; return r_ < 2.22 and (a < 185 and not 178 < a < 185)
    ps += tabuas(ri, SER, furo) + tabuas(2.60, LAN, lambda x, y: -2.02 < x < -1.08 and -1.45 < y < 1.14, m=CINZA) + [(anel([(2.52, LAN - 0.28), (3.2, LAN - 0.28), (3.2, LAN - 0.05), (2.52, LAN - 0.05)], n=48), PEDRA)]
    ps += [(bx((x, 0, SER - 0.14), (0.12, 2 * math.sqrt(ri * ri - x * x) - 0.1, 0.18)), "uv|dark_wood|1.2|a08468|1|0") for x in (-2.3, -1.4, -0.5)]
    grava("f02_farol", lotes(ps))


def lanterna():
    """parapeito, montantes, cúpula. 12 lados; vão da porta no lado de trás (+Y)"""
    novo(); fe, cb = CHA("3a4a48", 1.2), "uvn|metal_plate|1.6|4f8272|0.8|0.2"; r = 2.52; ap = r * math.cos(PI / 12); w = 2 * r * math.sin(PI / 12); ps = []
    for k in range(12):
        q = [(bx((w / 2, -ap, 1.60), (0.075, 0.10, 3.20)), fe)]
        if k != 6: q += [(bx((0, -ap, 0.42), (w, 0.07, 0.84)), fe), (bx((0, -ap - 0.02, 0.88), (w + 0.05, 0.14, 0.07)), fe), (bx((0, -ap - 0.045, 0.42), (w * 0.72, 0.02, 0.52)), fe)]
        else: q += [(girar(une(*[bx((x, -ap - 0.03, z), m) for x, z, m in ((-w / 2 + 0.05, 1.08, (0.09, 0.05, 2.08)), (w / 2 - 0.05, 1.08, (0.09, 0.05, 2.08)), (0, 0.45, (w, 0.05, 0.82)), (0, 2.08, (w, 0.05, 0.09)))]), Z, -203, (-w / 2, -ap - 0.03, 0)), fe), (bx((0, -ap, 2.18), (w, 0.08, 0.08)), fe)]
        q += [(bx((0, -ap, 3.18), (w + 0.05, 0.14, 0.12)), fe)]; ps += [(girar(vf, Z, 30 * k), m) for vf, m in q]
    ps += [(anel([(2.72, 3.22), (2.80, 3.30), (2.80, 3.42), (2.62, 3.50), (2.30, 3.98), (1.72, 4.44), (1.02, 4.76), (0.42, 4.92), (0.40, 5.10), (0.52, 5.24), (0.56, 5.42), (0.42, 5.62), (0.12, 5.74), (0.05, 5.80), (0.03, 7.4), (0, 7.45)], n=48, laco=False), cb), (anel([(2.45, 3.24), (2.2, 3.86), (1.0, 4.62), (0, 4.8)][::-1], n=48, laco=False), "liso|c8c0a8|0.7|0|0.04")] + [(tubo([(2.66 * math.cos(a), 2.66 * math.sin(a), 3.46), (2.30 * math.cos(a), 2.30 * math.sin(a), 4.00), (1.72 * math.cos(a), 1.72 * math.sin(a), 4.46), (0.45 * math.cos(a), 0.45 * math.sin(a), 4.94)], 0.028, 6, 3), cb) for a in np.arange(12) * TAU / 12]
    ps += [(tubo([(-0.55, 0, 6.6), (0.55, 0, 6.6)], 0.014, 6, 0), FERRO2), (par(loft([[(-0.62, 0, 6.72), (-0.20, 0, 6.70)], [(-0.80, 0, 7.02), (-0.16, 0, 6.98)]], False)), FERRO2), (torno([(0.07, 0), (0, 0.18)], (0.55, 0, 6.52), 8), FERRO2)]; grava("f02_farol_lanterna", lotes(ps))
    novo(); ps = [(girar(bx((0, -ap, 2.04), (w - 0.06, 0.012, 2.26)), Z, 30 * k), "vidro|b8d0cc24") for k in range(12) if k not in (0, 6)]; grava("f02_farol_vidro", lotes(ps))


def lente():
    """aparelho de Fresnel que gira: tambor, gaiola de latão, anéis de prisma e o olho-de-boi na frente (-Y)"""
    novo(); vd = "liso|d8f0e4|0.10|0.05|0.35"; ps = [(torno([(0.62, 0), (0.62, 0.10), (0.46, 0.16), (0.42, 0.62), (0.56, 0.72), (0.74, 0.76), (0.74, 0.86), (0, 0.86)], n=40), CHA("3f5a50", 0.8)), (torno([(0.76, 0.86), (0.80, 0.88), (0.80, 0.94), (0, 0.94)], n=40), LATAO)]
    pf = []
    for k in range(15): z = 1.00 + k * 0.105; r = 0.70 - 0.20 * abs((k - 7) / 7.5) ** 2.2; pf += [(r - 0.07, z), (r + 0.055, z + 0.052 - 0.045 * np.sign(k - 7) * min(1, abs(k - 7) / 3)), (r - 0.07, z + 0.100)]
    a = np.radians(np.linspace(-62, 242, 46)); v, f = loft([[(r * math.cos(t), r * math.sin(t), z) for t in a] for r, z in pf], False); ps.append((par((v, f)), vd))
    for t in np.radians([-62, -20, 25, 70, 115, 160, 200, 242]): ps.append((tubo([(0.735 * math.cos(t), 0.735 * math.sin(t), 0.92), (0.79 * math.cos(t), 0.79 * math.sin(t), 1.78), (0.60 * math.cos(t), 0.60 * math.sin(t), 2.62)], 0.018, 7, 5), LATAO))
    ps += [(torno([(0.62, 2.60), (0.62, 2.68), (0.30, 2.80), (0.12, 2.98), (0, 3.0)], n=36), LATAO)]
    ps += [(tubo([(0.42 * math.cos(a), y, 1.78 + 0.42 * math.sin(a)) for a in np.arange(40) * TAU / 40], 0.030, 8, 0, True), LATAO) for y in (-0.76, -0.70)]; ps += [(bx((s * 0.41, -0.70, 1.78), (0.05, 0.06, 1.66)), LATAO) for s in (-1, 1)]
    ps += [(torno([(0.05, 0.94), (0.05, 1.45), (0.09, 1.50), (0.09, 1.56), (0, 1.56)], n=14), LATAO), (esfera((0, 0, 1.74), (0.10, 0.10, 0.17), 16, 10), "liso|fff0c4|0.4|0|9")]; grava("f02_farol_lente", lotes(ps))


# ------------------------------------------------------------------ barco (direito; no jogo vai virado)
def barco():
    novo(); L, n = 7.6, 25; ts = np.linspace(0, 1, n); y = -L / 2 + L * ts; mw = 1.18 * (np.sin(PI * np.clip(0.16 + 0.84 * ts, 0, 1)) ** 0.62) * (1 - 0.0 * ts); mw[-1] = 0.02; mw[-2] *= 0.86; bor = 0.92 + 0.34 * (np.abs(ts - 0.45) * 1.7) ** 2.2; qui = 0.03 + 0.55 * np.clip((ts - 0.80) / 0.20, 0, 1) ** 2.0; ps = []; K = 8; cor = [PIN("7a2e26")] * 3 + [PIN("34607e")] * 3 + [PIN("d8d0b8")] * 2
    def pt(i, u, f=0.0): c = math.sin(u * PI / 2); w = mw[i] * (c ** 0.78); z = qui[i] + (bor[i] - qui[i]) * (1 - math.cos(u * PI / 2)) ** 0.92; nz = -math.cos(u * PI / 2); return np.array([w + f * c, y[i], z + f * nz])
    for s in (1, -1):
        S = np.array([s, 1, 1])
        for j in range(K):
            u0, u1 = j / K, (j + 1.18) / K; an = [[pt(i, u0, 0.020) * S, pt(i, min(u1, 1), 0.004) * S, pt(i, min(u1, 1), -0.018) * S, pt(i, u0, 0.0) * S] for i in range(n)]; an = an if s > 0 else [q[::-1] for q in an]; ps.append((loft(an, True, (True, True)), cor[j]))
        ps.append((tubo([pt(i, 1.0, 0.02) * S + [0, 0, 0.02] for i in range(n)], 0.040, 7, 1), PIN("8a5a34")))
        for i in range(2, n - 2, 2): ps.append((tubo([pt(i, u, -0.035) * S for u in (0.02, 0.22, 0.45, 0.7, 0.98)], 0.026, 6, 3), BRUTA))
    ps += [(tubo([(0, y[i], qui[i] - 0.05) for i in range(0, n)] + [(0, L / 2 + 0.05, bor[-1] + 0.12)], 0.055, 6, 1), PIN("5a3a26")), (loft([[pt(0, u, d) * np.array([s, 1, 1]) + [0, e, 0] for s, us in ((1, np.linspace(0, 1, 7)), (-1, np.linspace(1, 0, 7))) for u in us] for d, e in ((0.0, 0.0), (0.0, 0.05))], True, (True, True)), PIN("34607e"))]
    ps += [(bx((0, q, 0.62), (2 * w, 0.26, 0.04)), BRUTA) for q, w in ((-2.3, 0.98), (-0.3, 1.10), (1.7, 0.86))]; grava("f02_barco", lotes(ps))


# ------------------------------------------------------------------ os marcos dos onze corredores
def marcos():
    novo(); ps = [(tubo([(s * 0.95, 0, -0.3), (s * 0.90, 0, 2.75)], [0.10, 0.075], 9, 0), CINZA) for s in (-1, 1)] + [(tubo([(-1.15, 0, 2.62), (1.15, 0, 2.66)], 0.085, 9, 0), CINZA), (torno([(0.0, 2.52), (0.05, 2.50), (0.10, 2.42), (0.20, 2.36), (0.24, 2.20), (0.27, 1.92), (0.36, 1.72), (0.42, 1.66), (0.40, 1.63), (0.32, 1.70), (0.24, 1.92), (0, 2.30)], n=36), "liso|8a6a34|0.38|0.8|0"), (tubo([(0, 0, 2.3), (0.02, 0, 1.56)], 0.02, 7, 0), FERRO2), (esfera((0.02, 0, 1.52), 0.06, 12, 8), FERRO2), (tubo([(0.02, 0, 1.50), (0.05, -0.04, 1.1), (0.0, 0.02, 0.62)], 0.012, 6, 4), CORDA), (esfera((0, 0.02, 0.60), (0.03, 0.03, 0.05), 9, 6), CORDA)] + [(tubo([(s * 0.92, 0, 2.05), (s * 0.45, 0, 2.62)], 0.05, 7, 0), CINZA) for s in (-1, 1)]; grava("f02_sino", lotes(ps))
    for k, (c1, c2) in enumerate((("b8403a", "e8e0cc"), ("2f6888", "e8e0cc"), ("d0a03c", "e8e0cc"))):              # cabine de banho listrada
        novo(); W, D, H = 1.25, 1.2, 2.15; ps = [(bx((0, D / 2 - 0.02, H / 2 + 0.12), (W, 0.04, H)), PIN(c1))] + [(bx((-W / 2 + (i + 0.5) * W / 10, -D / 2, H / 2 + 0.12), (W / 10 - 0.004, 0.035, H)), PIN(c1 if i % 2 else c2, 0.9)) for i in (0, 1, 8, 9)] + [(bx((s * W / 2, -D / 2 + (i + 0.5) * D / 9, H / 2 + 0.12), (0.035, D / 9 - 0.004, H)), PIN(c1 if i % 2 else c2, 0.9)) for s in (-1, 1) for i in range(9)] + [(bx((0, 0, 0.06), (W + 0.1, D + 0.1, 0.12)), CINZA)]
        ps += [(bx((-0.375 + i * 0.15, -D / 2 - 0.01, 1.14), (0.146, 0.035, 1.98)), PIN(c2, 0.9)) for i in range(6)] + [(bx((0, -D / 2 - 0.035, z), (0.86, 0.02, 0.09)), PIN(c1, 0.9)) for z in (0.42, 1.74)] + [(esfera((0.33, -D / 2 - 0.05, 1.12), 0.025, 10, 7), LATAO), (bx((0, -D / 2 - 0.03, 2.22), (0.95, 0.05, 0.12)), PIN(c1, 0.9))]
        ps += [(loft([[(-W / 2, y, H + 0.12), (W / 2, y, H + 0.12), (0, y, H + 0.62)] for y in (-D / 2 - 0.017, -D / 2 + 0.017)][::-1], True, (True, True)), PIN(c1))] + [(girar(bx((s * 0.35, 0, H + 0.42), (0.86, D + 0.30, 0.04)), Y, s * 38, (s * 0.35, 0, H + 0.42)), PIN("54483c")) for s in (-1, 1)] + [(torno([(0, -0.012), (0.10, -0.012), (0.10, 0.012), (0, 0.012)], n=20), PIN(c2))]; v, f = girar(ps[-1][0], X, 90); ps[-1] = ((v + [0, -D / 2 - 0.03, H + 0.32], f), PIN(c2)); grava("f02_cabine_%d" % (k + 1), lotes(ps))
    novo(); g = np.random.default_rng(4); ps = [(anel([(0.80, 0.86), (0.80, 0.50)], n=30, laco=False), "uvn|rock_wall_08|1.1|34322e|1|0"), (anel([(0.80, 0.50), (0.78, 0.04), (0, 0.04)], n=30, laco=False), "liso|050506|0.95|0|0")]       # poço de pedra
    for j in range(5):
        k = 13
        for i in range(k): a = (i + 0.5 * (j % 2)) * TAU / k; s = g.uniform(0.92, 1.05); v, f = alm((0, 0, 0), (0.44 * s, 0.30 * g.uniform(0.9, 1.08), 0.182), 0.05, 0.03); v = v + 0.012 * g.normal(size=v.shape); v, f = girar((v + [0, -0.95, 0.09 + j * 0.180], f), Z, math.degrees(a)); ps.append(((v, f), "uvn|rock_wall_08|1.1|%s|1|0" % ("8a8474", "7a7466", "968e7c")[int(g.integers(3))]))
    ps += [(tubo([(s * 1.02, 0, 0.3), (s * 1.02, 0, 2.35)], 0.07, 8, 0), CINZA) for s in (-1, 1)] + [(tubo([(-1.15, 0, 1.55), (1.15, 0, 1.55)], 0.055, 9, 0), BRUTA), (tubo([(1.15, 0, 1.55), (1.32, 0, 1.55), (1.32, 0, 1.25), (1.50, 0, 1.25)], 0.02, 7, 0), FERRO2)] + [(tubo([(x + 0.02 * k, 0.062 * math.cos(q), 1.55 + 0.062 * math.sin(q)) for k, q in enumerate(np.linspace(0, 20, 60) / 1.0)][:1] + [(-0.12 + 0.004 * k, 0.066 * math.cos(k * 0.5), 1.55 + 0.066 * math.sin(k * 0.5)) for k in range(62)], 0.012, 5, 0), CORDA) for x in (-0.12,)] + [(tubo([(0.1, -0.07, 1.55), (0.1, -0.08, -0.5)], 0.012, 5, 0), CORDA)]
    ps += [(girar(bx((0, s * 0.48, 2.52), (2.7, 1.12, 0.05)), X, s * -34, (0, s * 0.48, 2.52)), "uv|roof_slates_02|1.0|a08a78|1|0") for s in (-1, 1)] + [(tubo([(-1.35, 0, 2.86), (1.35, 0, 2.86)], 0.05, 7, 0), CINZA)]; grava("f02_poco", lotes(ps))
    novo(); g = np.random.default_rng(6); ps = []; n = 15; inc = 0.24                                                # escada partida: sobe a duna e acaba no ar
    for s in (-1, 1): e = n * inc * (0.86 if s > 0 else 0.98); ps.append((loft([[(s * 0.62 + d, -(t * n * 0.27), t * n * inc + h) for d, h in ((-0.035, -0.22), (0.035, -0.22), (0.035, 0.05), (-0.035, 0.05))] for t in (0, 0.86 if s > 0 else 0.97)], True, (True, True)), CINZA))
    for i in range(n):
        if i in (8, 13): continue
        q = 0 if i not in (11, 12, 14) else (18, -22, 31)[(11, 12, 14).index(i)]; ps.append((girar(bx((0.0 if i < 12 else -0.2, -i * 0.27 - 0.10, i * inc + 0.05), (1.36 if i < 12 else 0.8, 0.25, 0.045)), Y, q, (-0.6, -i * 0.27, i * inc)), BRUTA))
    ps += [(tubo([(0.66, -i * 0.27, i * inc), (0.66, -i * 0.27, i * inc + 1.0)], 0.03, 7, 0), CINZA) for i in (0, 4, 8)] + [(tubo([(0.66, 0, 1.0), (0.66, -8 * 0.27, 8 * inc + 1.0), (0.80, -9.6 * 0.27, 9 * inc + 0.7)], 0.03, 7, 0), CINZA)] + [(girar(bx((g.uniform(-0.5, 0.5), -3.9 + 0.3 * k, 0.05 + 0.06 * k), (1.1, 0.2, 0.04)), Z, g.uniform(-60, 60), (0, -3.6, 0)), BRUTA) for k in range(4)]; grava("f02_escada_partida", lotes(ps))
    novo(); W, H = 1.25, 2.15; ou = "liso|a8884a|0.45|0.6|0"; ps = [(alm((0, 0.03, H / 2), (W + 0.30, 0.05, H + 0.30), 0.10, 0.02), "uv|dark_wood|1.0|7a5a40|1|0")]; pe = [(-W / 2, 0), (W / 2, 0), (W / 2, H), (-W / 2, H)]      # moldura de espelho de salão, cravada na areia
    for q, rr in ((0.02, 0.045), (0.10, 0.028)): p = [(x + math.copysign(q, x), -0.02, z + (q if z > 0 else -q)) for x, z in pe]; ps += [(tubo([p[i], p[(i + 1) % 4]], rr, 9, 0), ou) for i in range(4)] + [(esfera(x, rr * 1.7, 12, 8), ou) for x in p]
    for s in (-1, 1): ps += [(tubo([(0, -0.03, H + 0.15), (s * 0.18, -0.05, H + 0.34), (s * 0.42, -0.04, H + 0.22), (s * 0.55, -0.03, H + 0.32), (s * 0.60, -0.03, H + 0.16)], [0.05, 0.02], 8, 6), ou), (tubo([(s * W / 2, 0.25, -0.2), (s * W / 2, 0.06, 1.7)], 0.03, 7, 0), CINZA)]
    ps.append((esfera((0, -0.05, H + 0.30), (0.12, 0.05, 0.15), 16, 10), ou)); grava("f02_moldura", lotes(ps))
    novo(); ps = [(tubo([(0, 0, -0.3), (0, 0, 3.4)], 0.055, 9, 0), CINZA), (bx((0, 0.02, 3.35), (0.10, 0.34, 0.08)), FERRO2)]                                                                        # cornetas de poste
    for a, z in ((-38, 3.28), (42, 3.02)): v, f = torno([(0.055, 0), (0.06, 0.10), (0.035, 0.14), (0.05, 0.22), (0.10, 0.34), (0.19, 0.42), (0.205, 0.44), (0.19, 0.435), (0.09, 0.33), (0, 0.20)], n=24); v, f = girar(girar((v, f), X, 90 + 8), Z, a); ps.append(((v + [0, 0, z], f), "liso|9a9c90|0.5|0.35|0"))
    ps += [(alm((0, -0.075, 1.55), (0.20, 0.10, 0.28), 0.02, 0.01), "liso|565c5a|0.5|0.3|0"), (tubo([(0, -0.07, 1.70), (0.05, -0.06, 2.4), (0.0, -0.05, 3.0)], 0.010, 5, 4), PRETO), (tubo([(0, -0.07, 1.42), (0.03, -0.09, 0.7), (0.02, -0.12, 0.02), (0.25, -0.5, 0.01)], 0.010, 5, 4), PRETO)]; grava("f02_corneta", lotes(ps))


# ------------------------------------------------------------------ cercas, tabuado, pedras
def pedra_(R, sem, n=26, m=18, amp=0.24, achata=(1, 1, 1), facetas=0.0):
    v, f = esfera((0, 0, 0), 1.0, n, m); v = np.array(v); d = v / np.linalg.norm(v, axis=1, keepdims=True); k = 1 + amp * fbm(d * 1.5 + sem, sem, 4)
    if facetas: g = np.random.default_rng(sem); N_ = g.normal(size=(9, 3)); N_ /= np.linalg.norm(N_, axis=1, keepdims=True); k = np.minimum(k, np.min(np.where(d @ N_.T > 0.05, facetas * g.uniform(0.85, 1.15, 9) / np.maximum(d @ N_.T, 0.05), 9), 1))
    return d * k[:, None] * R * np.array(achata), f


def cercas():
    for q in (1, 2, 3):
        novo(); g = np.random.default_rng(20 + q); L = 1.25; ps = []; bam = ("uvn|bamboo_wall|0.6|b89a68|1|0", "uvn|bamboo_wall|0.6|9c8258|1|0", "uvn|bamboo_wall|0.6|c8ac78|1|0"); k = 17
        for i in range(k):
            if q == 2 and g.random() < 0.28: continue
            x = -L / 2 + (i + 0.5) * L / k; h = g.uniform(1.10, 1.36) * (0.62 if q == 2 and g.random() < 0.25 else 1); t = g.normal(0, 0.03 if q < 3 else 0.16); ps.append((tubo([(x, g.normal(0, 0.012), -0.35), (x + t * h, g.normal(0, 0.02), h)], g.uniform(0.019, 0.026), 6, 0), bam[int(g.integers(3))]))
        for z in (0.32, 0.92): ps.append((tubo([(x, 0.028 * math.sin(i * PI) - 0.0, z + 0.02 * math.sin(i)) for i, x in enumerate(np.linspace(-L / 2, L / 2, k + 1))], 0.006, 4, 0), "liso|6a5a48|0.7|0.3|0"))
        ps.append((tubo([(-L / 2, 0.05, -0.4), (-L / 2, 0.05, 1.42)], 0.042, 8, 0), CINZA)); grava("f02_cerca_%d" % q, lotes(ps))
    for q in (1, 2):
        novo(); g = np.random.default_rng(40 + q); L = 1.27; ps = []
        for i in range(6): x = -L / 2 + (i + 0.5) * L / 6; h = g.uniform(2.3, 3.0); ps.append((girar(bx((x, g.normal(0, 0.014), h / 2 - 0.2), (L / 6 - 0.006, 0.05, h + 0.4)), Y, g.normal(0, 0.8), (x, 0, 0)), CINZA if g.random() < 0.6 else BRUTA))
        ps += [(bx((0, 0.06, z), (L, 0.07, 0.13)), CINZA) for z in (0.5, 1.7)]; grava("f02_tabuado_%d" % q, lotes(ps))
    novo(); g = np.random.default_rng(3); ps = []                                                                     # mureta do farol: pilarete caiado e corrente
    ps += [(torno([(0.14, -0.3), (0.14, 0.62), (0.17, 0.66), (0.17, 0.74), (0.09, 0.84), (0, 0.86)], (-0.62, 0, 0), 16), "uvn|painted_plaster_wall|1.2|dcd6c4|1|0")] + [(tubo([(-0.62 + 1.24 * t, 0, z0 - 0.16 * math.sin(PI * t)) for t in np.linspace(0, 1, 11)], 0.016, 6, 0), FERRO2) for z0 in (0.56, 0.32)]; grava("f02_mureta", lotes(ps))
    rc = ["uvn|seaside_rock|1.2|7e786c|1|0", "uvn|seaside_rock|1.2|68665e|1|0", "uvn|seaside_rock|1.2|8c8270|1|0"]
    for q in range(3): novo(); v, f = pedra_(0.75, 11 + q * 7, 30, 20, 0.34, (1.15, 0.9, 0.78), 0.86); grava("f02_rocha_%d" % (q + 1), [((v + [0, 0, 0.25], f), rc[q])])
    novo(); v, f = pedra_(0.17, 5, 18, 12, 0.12, (1.0, 0.8, 0.42)); grava("f02_seixo", [((v + [0, 0, 0.065], f), "uvn|seaside_rock|0.5|cfc8b8|1|0")])
    novo(); v, f = pedra_(0.40, 9, 26, 18, 0.10, (1.15, 0.9, 0.72)); grava("f02_pedra_branca", [((v + [0, 0, 0.20], f), "uvn|rock_boulder_dry|0.8|ece8dc|1|0")])
    # a pedra onde o facho escreve: menir com uma face alisada (-Y)
    novo(); n, m = 40, 34; an = []
    for j, t in enumerate(np.linspace(0, 1, m)):
        z = -0.4 + 2.75 * t; w = 0.56 * (1 - 0.30 * t ** 2.4) * (1 - max(0, (t - 0.86) / 0.14) ** 2.2 * 0.80); d_ = 0.36 * (1 - 0.35 * t ** 2) * (1 - max(0, (t - 0.86) / 0.14) ** 2 * 0.7); r = []
        for i in range(n): a = TAU * i / n; c, s = math.cos(a), math.sin(a); p = np.array([w * math.copysign(abs(c) ** 0.7, c), d_ * math.copysign(abs(s) ** 0.7, s), z]); k = 1 + 0.13 * float(fbm(np.array([p * 1.9 + 3]), 3, 4)[0]); p[:2] *= k; p[1] = max(p[1], -0.27 + 0.012 * float(ruido(np.array([p * 5.0]), 8)[0])); r.append(p)
        an.append(r)
    grava("f02_menir", [(loft(an, True, (False, True)), "uvn|rock_boulder_dry|1.4|a49c8c|1|0")])


# ------------------------------------------------------------------ orla
def orla():
    novo(); ci = "uvn|concrete_wall_006|1.4|c8c2b2|1|0"; ps = [(torno([(0.24, 0), (0.24, 0.30), (0.19, 0.40), (0.13, 0.9), (0.075, 6.2), (0.06, 6.9), (0.10, 6.95), (0.10, 7.05), (0, 7.12)], n=18), ci)] + [(tubo([(0, 0, 6.6), (s * 0.5, 0, 7.1), (s * 1.15, 0, 7.18), (s * 1.45, 0, 7.02)], [0.045, 0.032], 9, 6), ci) for s in (-1, 1)] + [(torno([(0.05, 7.02), (0.13, 6.98), (0.17, 6.90), (0.15, 6.88), (0, 6.88)], (s * 1.45, 0, 0), 18), FERRO2) for s in (-1, 1)] + [(alm((0, -0.15, 0.9), (0.16, 0.04, 0.34), 0.02, 0.01), FERRO2)]; grava("f02_poste_orla", lotes(ps))
    novo(); grava("f02_poste_globo", [(esfera((s * 1.45, 0, 6.76), (0.20, 0.20, 0.18), 20, 12), "liso|ffdca4|0.4|0|3.6") for s in (-1, 1)])
    for q, (h, tor, sem) in enumerate(((6.2, 0.9, 1), (7.4, -1.3, 2))):                                              # coqueiro de mentira: gomos de fibra, flange com parafuso, folha de pano
        novo(); g = np.random.default_rng(sem); ps = [(torno([(0.42, 0), (0.42, 0.03), (0.22, 0.05), (0.22, 0.12)], n=20), CHA("6a5a48", 0.8))] + [(torno([(0.022, 0.03), (0.022, 0.07), (0, 0.07)], (0.34 * math.cos(a), 0.34 * math.sin(a), 0), 6), ACO) for a in np.arange(8) * TAU / 8]; cx = lambda z: np.array([tor * (z / h) ** 2.1, 0, z]); G = 5
        for k in range(G):
            zz = np.linspace(h * k / G, h * (k + 1) / G - 0.02, 9); an = [cx(z)[None] + np.array([[r * math.cos(a), r * math.sin(a), 0] for a in np.arange(16) * TAU / 16]) for z in zz for r in [(0.21 - 0.10 * z / h) * (1.10 if int(round((z - zz[0]) * 100)) % 2 else 1.0)]]; ps.append((loft(an, True, (True, True)), FIBRA))
            if k: z = h * k / G; c = cx(z); r = 0.24 - 0.10 * z / h; ps += [(torno([(r, -0.03), (r + 0.03, -0.03), (r + 0.03, 0.02), (r, 0.02)], c, 18), "liso|7a7468|0.5|0.4|0")] + [(esfera(c + [(r + 0.03) * math.cos(a), (r + 0.03) * math.sin(a), 0], 0.013, 6, 5), ACO) for a in np.arange(6) * TAU / 6]
        topo = cx(h); vd = ("uvn|rough_linen|0.4|4a6a38|1|0", "uvn|rough_linen|0.4|5a7a40|1|0", "uvn|rough_linen|0.4|7a7a48|1|0"); nf = 13
        for i in range(nf):
            a = i * TAU / nf + g.uniform(-0.15, 0.15); up = g.uniform(0.15, 0.85); C_ = g.uniform(2.3, 2.9); dr = np.array([math.cos(a), math.sin(a), 0]); la = np.array([-dr[1], dr[0], 0]); eixo = [topo + dr * C_ * t * (1 - 0.10 * t) + np.array([0, 0, up * 1.5 * t - (1.15 + 1.1 * up) * t ** 2.1]) for t in np.linspace(0, 1, 12)]; ps.append((tubo(eixo, [0.030, 0.008], 5, 0), "liso|6a5a38|0.7|0|0")); V, F_ = [], []
            for j in range(1, 34):
                t = j / 34 * 11; k = int(t); c = eixo[k] * (1 - t + k) + eixo[min(k + 1, 11)] * (t - k); L = 0.62 * math.sin(PI * min(1, 0.12 + 0.90 * j / 34)) ** 0.7
                for s in (-1, 1): b = len(V); d = la * s * 0.86 + dr * 0.50 + np.array([0, 0, -0.42 - 0.2 * g.random()]); d /= np.linalg.norm(d); w = dr * 0.024; V += [c - w, c + w, c + d * L * 0.6 + w * 0.9 + [0, 0, 0.02], c + d * L + [0, 0, -0.05], c + d * L * 0.6 - w * 0.9 + [0, 0, 0.02]]; F_.append([b, b + 1, b + 2, b + 3, b + 4])
            ps.append((par((np.array(V), F_)), vd[i % 3]))
        ps += [(esfera(topo + [0.20 * math.cos(a), 0.20 * math.sin(a), -0.16 - 0.10 * (k % 2)], (0.12, 0.12, 0.14), 14, 9), "liso|5a7a3a|0.45|0|0") for k, a in enumerate(np.arange(6) * TAU / 6)]; grava("f02_coqueiro_%d" % (q + 1), lotes(ps))
    for nome, c1, c2 in (("1", "b8382e", "ece4cc"), ("2", "2f6a8a", "ece4cc"), ("3", "c89a34", "3a6a5a")):              # guarda-sol aberto
        novo(); R, H = 1.25, 2.05; ps = [(tubo([(0, 0, -0.5), (0, 0, H + 0.10)], 0.019, 9, 0), "liso|d8d4c8|0.4|0.3|0")]; pz = lambda r, a: H - 0.44 * (r / R) ** 1.7 - 0.030 * (r / R) * abs(math.sin(a * 4))
        for k in range(8):
            a0, a1 = k * TAU / 8, (k + 1) * TAU / 8; A = [[(r * math.cos(a), r * math.sin(a), pz(r, a)) for a in np.linspace(a0, a1, 6)] for r in np.linspace(0.02, R, 7)]; A.append([(R * 1.005 * math.cos(a), R * 1.005 * math.sin(a), pz(R, a) - 0.13 - 0.03 * math.sin((a - a0) * 24)) for a in np.linspace(a0, a1, 6)]); ps += [(par(loft(A, False)), "uvn|rough_linen|0.5|%s|1|0" % (c1 if k % 2 else c2)), (tubo([(0, 0, H - 0.02), (R * 0.98 * math.cos(a0), R * 0.98 * math.sin(a0), H - 0.46)], 0.006, 5, 0), ACO)]
        ps.append((esfera((0, 0, H + 0.12), 0.035, 10, 7), "liso|d8d4c8|0.4|0.3|0")); grava("f02_guardasol_" + nome, lotes(ps))
    novo(); ps = [(tubo([(0, 0, -0.5), (0, 0, 2.2)], 0.019, 9, 0), "liso|d8d4c8|0.4|0.3|0")]; an = [[((0.03 + rr * (0.72 + 0.28 * math.cos(a * 8))) * math.cos(a), (0.03 + rr * (0.72 + 0.28 * math.cos(a * 8))) * math.sin(a), z) for a in np.arange(48) * TAU / 48] for z, rr in ((0.72, 0.10), (0.86, 0.135), (1.25, 0.10), (1.42, 0.065), (1.60, 0.085), (2.05, 0.03), (2.14, 0.012))]; ps += [(loft(an, True, (True, True)), "uvn|rough_linen|0.5|b8382e|1|0"), (tubo([(0.105 * math.cos(a), 0.105 * math.sin(a), 1.42) for a in np.arange(14) * TAU / 14], 0.010, 5, 0, True), "liso|ece4cc|0.8|0|0")]; grava("f02_guardasol_f", lotes(ps))
    for q, cor in enumerate(("2f6a8a", "b8382e", "3a7a54")):                                                         # cadeira de praia
        novo(); al = "liso|b8bcba|0.35|0.7|0"; W = 0.56; ps = []
        for s in (-1, 1): x = s * W / 2; ps += [(tubo([(x, -0.42, 0.02), (x, -0.40, 0.30), (x, 0.10, 0.20), (x, 0.52, 0.86)], 0.013, 7, 0), al), (tubo([(x, 0.38, 0.02), (x, -0.02, 0.48), (x, -0.36, 0.50)], 0.013, 7, 0), al), (alm((x, -0.16, 0.51), (0.05, 0.42, 0.022), 0.02, 0.008), "liso|e8e4d8|0.5|0|0")]
        ps += [(tubo([(-W / 2, y, z), (W / 2, y, z)], 0.012, 7, 0), al) for y, z in ((-0.42, 0.02), (0.38, 0.02), (0.52, 0.86), (-0.40, 0.30))]; per = [(-0.40, 0.31), (-0.18, 0.215), (0.08, 0.19), (0.16, 0.27), (0.34, 0.565), (0.51, 0.85)]
        for i in range(7): x0, x1 = -W / 2 + 0.02 + i * (W - 0.04) / 7, -W / 2 + 0.02 + (i + 1) * (W - 0.04) / 7; ps.append((par(loft([[(x, y, z - 0.02 * math.sin(PI * (x + W / 2) / W)) for x in (x0, x1)] for y, z in per], False)), "uvn|rough_linen|0.35|%s|1|0" % (cor if i % 2 else "ece4cc")))
        grava("f02_cadeira_praia_%d" % (q + 1), lotes(ps))
    novo(); W, L = 0.68, 1.95; ps = [(bx((s * W / 2, -0.25, 0.30), (0.05, 1.5, 0.08)), BRUTA) for s in (-1, 1)] + [(bx((s * W / 2, y, 0.14), (0.05, 0.06, 0.28)), BRUTA) for s in (-1, 1) for y in (-0.9, 0.35)] + [(bx((0, -0.95 + i * 0.105, 0.335), (W + 0.04, 0.085, 0.022)), BRUTA) for i in range(12)] + [(girar(bx((0, 0.34 + i * 0.105, 0.335), (W + 0.04, 0.085, 0.022)), X, 40, (0, 0.30, 0.335)), BRUTA) for i in range(7)] + [(girar(bx((s * W / 2, 0.66, 0.30), (0.045, 0.74, 0.05)), X, 40, (0, 0.30, 0.335)), BRUTA) for s in (-1, 1)]; grava("f02_espreguicadeira", lotes(ps))
    novo(); az = "uvn|square_tiles|0.6|6aa0b0|1|0"; ps = [(bx((0, 0.12, 1.2), (0.42, 0.24, 2.4)), az), (bx((0, 0.12, 2.44), (0.50, 0.32, 0.08)), ci), (bx((0, -0.55, 0.05), (1.5, 1.5, 0.10)), ci), (tubo([(0, 0.0, 2.15), (0, -0.40, 2.22), (0, -0.55, 2.10)], 0.018, 8, 5), ACO), (torno([(0.02, 0.05), (0.09, 0.0), (0.09, -0.02), (0, -0.02)], (0, -0.56, 2.06), 18), ACO), (torno([(0, -0.02), (0.045, -0.02), (0.045, 0.02), (0, 0.02)], n=14), LATAO)]; v, f = girar(ps[-1][0], X, 90); ps[-1] = ((v + [0, -0.03, 1.15], f), LATAO); grava("f02_chuveirao", lotes(ps))
    novo(); ps = [(torno([(0.20, 0), (0.20, 0.05), (0.08, 0.10), (0.06, 1.05), (0.09, 1.10), (0, 1.12)], n=18), CHA("4a6a74", 0.7)), (tubo([(0, 0, 1.08), (0, 0, 1.24)], 0.03, 8, 0), ACO)]; v, f = torno([(0.05, -0.30), (0.06, -0.26), (0.065, 0.05), (0.095, 0.10), (0.10, 0.34), (0.085, 0.34), (0.085, 0.30), (0, 0.30)], n=20); v, f = girar((v, f), X, 90); ps += [((v + [0, 0, 1.34], f), CHA("4a6a74", 0.7)), (alm((0, 0.02, 1.12), (0.16, 0.14, 0.14), 0.02, 0.01), "liso|b8b4a4|0.4|0.5|0"), (bx((0, -0.055, 1.14), (0.03, 0.01, 0.05)), PRETO)]; grava("f02_luneta", lotes(ps))
    novo(); la = "liso|d8701c|0.45|0|0"; ps = [(tubo([(0, 0.14, 0), (0, 0.14, 1.15)], 0.03, 9, 0), FERRO2), (alm((0, -0.06, 0.78), (0.40, 0.32, 0.62), 0.05, 0.02), la), (alm((0, -0.06, 1.10), (0.44, 0.36, 0.07), 0.05, 0.02), la), (bx((0, -0.225, 0.96), (0.28, 0.012, 0.10)), PRETO)]; grava("f02_lixeira_orla", lotes(ps))
    novo(); pl = "liso|e4e0d4|0.42|0|0"; ps = [(alm((0, 0, 0.44), (0.46, 0.44, 0.03), 0.06, 0.012), pl)] + [(tubo([(s * 0.20, y, 0.44), (s * 0.25, y * 1.18, 0.0)], [0.028, 0.020], 8, 0), pl) for s in (-1, 1) for y in (-0.19, 0.19)] + [(tubo([(s * 0.23, -0.18, 0.44), (s * 0.27, -0.17, 0.66), (s * 0.27, 0.16, 0.67), (s * 0.22, 0.23, 0.84)], 0.018, 8, 5), pl) for s in (-1, 1)] + [(tubo([(-0.22, 0.23, 0.84), (0, 0.26, 0.90), (0.22, 0.23, 0.84)], 0.018, 8, 5), pl)] + [(tubo([(x, 0.20, 0.45), (x * 1.05, 0.255 - abs(x) * 0.1, 0.87)], 0.016, 6, 0), pl) for x in np.linspace(-0.16, 0.16, 5)]; grava("f02_cadeira_plast", lotes(ps))
    novo(); ps = [(torno([(0, 0.70), (0.44, 0.70), (0.46, 0.715), (0.46, 0.735), (0.44, 0.74), (0, 0.74)], n=36), pl)] + [(tubo([(0.10 * math.cos(a), 0.10 * math.sin(a), 0.70), (0.13 * math.cos(a), 0.13 * math.sin(a), 0.35), (0.36 * math.cos(a), 0.36 * math.sin(a), 0.0)], 0.026, 8, 5), pl) for a in np.arange(4) * TAU / 4 + 0.78]; grava("f02_mesa_plast", lotes(ps))
    novo(); ps = [(alm((0, 0, 0.72), (0.92, 0.58, 0.56), 0.04, 0.02), "liso|e8e4d4|0.35|0|0"), (alm((0, 0, 1.02), (0.96, 0.62, 0.05), 0.04, 0.02), "liso|b8382e|0.4|0|0"), (torno([(0.13, 1.04), (0.13, 1.08), (0, 1.10)], (-0.2, 0, 0), 20), ACO), (torno([(0.13, 1.04), (0.13, 1.08), (0, 1.10)], (0.2, 0, 0), 20), ACO), (bx((0, -0.295, 0.74), (0.70, 0.01, 0.30)), "liso|2f6a8a|0.5|0|0"), (tubo([(-0.40, 0.30, 0.9), (-0.40, 0.62, 1.05), (0.40, 0.62, 1.05), (0.40, 0.30, 0.9)], 0.018, 8, 0), ACO)]       # carrinho de picolé
    for s in (-1, 1): v, f = anel([(0.235, -0.02), (0.26, -0.02), (0.26, 0.02), (0.235, 0.02)], n=26); v, f = girar((v, f), Y, 90); ps += [((v + [s * 0.50, 0.12, 0.26], f), PRETO)] + [(tubo([(s * 0.50, 0.12, 0.26), (s * 0.50, 0.12 + 0.24 * math.cos(a), 0.26 + 0.24 * math.sin(a))], 0.007, 5, 0), ACO) for a in np.arange(8) * TAU / 8]
    ps += [(tubo([(0, -0.22, 0.44), (0, -0.22, 0.02)], 0.022, 7, 0), ACO)]; grava("f02_picole", lotes(ps))


def quiosque():
    """5,2 x 3,8 m: balcão em U, prateleira de fundo, telhado de sapê em saias desfiadas"""
    novo(); g = np.random.default_rng(12); W, D = 5.2, 3.8; ps = [(tubo([(sx * W / 2, sy * D / 2, -0.2), (sx * W / 2, sy * D / 2, 2.75)], 0.095, 10, 0), FIBRA) for sx in (-1, 0, 1) for sy in (-1, 1)] + [(tubo([(-W / 2 - 0.2, sy * D / 2, 2.72), (W / 2 + 0.2, sy * D / 2, 2.72)], 0.08, 9, 0), FIBRA) for sy in (-1, 1)] + [(tubo([(sx * W / 2, -D / 2 - 0.2, 2.66), (sx * W / 2, D / 2 + 0.2, 2.66)], 0.08, 9, 0), FIBRA) for sx in (-1, 1)]
    ps += [(bx((0, 0, 0.04), (W + 0.5, D + 0.5, 0.08)), BRUTA), (bx((0, -D / 2 + 0.25, 1.06), (W - 0.1, 0.62, 0.06)), "uv|dark_wood|1.1|b08a62|1|0")] + [(bx((s * (W / 2 - 0.25), 0.15, 1.06), (0.62, D - 1.0, 0.06)), "uv|dark_wood|1.1|b08a62|1|0") for s in (-1,)]
    for i in range(34): x = -W / 2 + 0.12 + i * (W - 0.24) / 33; ps.append((tubo([(x, -D / 2 + 0.10, 0.06), (x, -D / 2 + 0.10, 1.03)], 0.060, 7, 0), "uvn|bamboo_wall|0.6|%s|1|0" % ("b89a62", "a88a54", "c8aa72")[i % 3]))
    for i in range(18): y = -D / 2 + 0.5 + i * (D - 1.3) / 17; ps.append((tubo([(-W / 2 + 0.10, y, 0.06), (-W / 2 + 0.10, y, 1.03)], 0.060, 7, 0), "uvn|bamboo_wall|0.6|%s|1|0" % ("b89a62", "a88a54", "c8aa72")[i % 3]))
    ps += [(bx((0, D / 2 - 0.12, 1.30), (W - 0.2, 0.05, 2.50)), PIN("3a6a74"))] + [(bx((0, D / 2 - 0.30, z), (W - 0.4, 0.34, 0.035)), BRUTA) for z in (1.0, 1.45, 1.9)] + [(bx((0, D / 2 - 0.35, 0.90), (W - 0.3, 0.55, 0.05)), BRUTA), (bx((0, D / 2 - 0.35, 0.46), (W - 0.35, 0.50, 0.82)), PIN("d8ccb0"))]
    cor = ("3a8a5a", "c84a34", "d8a030", "7a5aa0", "4a90a8", "e0d8c0", "8a3a5a"); x = -W / 2 + 0.4                 # garrafas
    for z in (1.02, 1.47, 1.92):
        x = -W / 2 + 0.35
        while x < W / 2 - 0.35:
            if g.random() < 0.80: h = g.uniform(0.18, 0.30); r = g.uniform(0.028, 0.042); ps.append((torno([(r, 0), (r, h * 0.62), (r * 0.42, h * 0.78), (r * 0.42, h), (0, h)], (x, D / 2 - 0.30 + g.uniform(-0.07, 0.07), z), 10), "liso|%s|0.22|0.05|0" % cor[int(g.integers(7))]))
            x += g.uniform(0.09, 0.20)
    for k in range(6):                                                                                               # saias de sapê
        t0, t1 = k / 6, (k + 1.55) / 6; zf = lambda t: 4.55 - 2.05 * t; e = lambda t: (0.10 + (W / 2 + 0.75) * t, 0.10 + (D / 2 + 0.75) * t); an = []; N_ = 132
        for t, dz in ((t0, 0.0), ((t0 + t1) / 2, 0.05), (t1, 0.02)):
            a, b = e(t); q = []
            for i in range(N_): u = i / N_ * 4; s_ = int(u); f = u - s_; p = [(-a + 2 * a * f, -b), (a, -b + 2 * b * f), (a - 2 * a * f, b), (-a, b - 2 * b * f)][s_]; j = g.uniform(-0.11, 0.05) if t == t1 else g.uniform(-0.015, 0.015); q.append((p[0], p[1], zf(t) + dz + j))
            an.append(q)
        ps.append((par(loft(an, True)), SAPE))
    ps += [(tubo([(-0.35, 0, 4.60), (0.35, 0, 4.60)], 0.13, 9, 0), SAPE)]; grava("f02_quiosque", lotes(ps))
    novo(); ps = []; g = np.random.default_rng(2)
    for (x, y, z) in [(-0.24, 0, 0.12), (0, 0.03, 0.12), (0.24, 0, 0.12), (-0.12, -0.18, 0.12), (0.13, -0.19, 0.12), (-0.12, 0.20, 0.12), (0.12, 0.21, 0.12), (-0.11, 0.0, 0.31), (0.12, 0.02, 0.31), (0.0, -0.15, 0.31), (0.01, 0.16, 0.30), (0.0, 0.01, 0.49)]: v, f = esfera((0, 0, 0), (0.115, 0.115, 0.13), 14, 10); v, f = girar((v, f), X, g.uniform(0, 80)); ps.append(((v + [x, y, z], f), "liso|%s|0.5|0|0" % ("5a8a3a", "6a9440", "4a7a34")[int(g.integers(3))]))
    grava("f02_cocos", lotes(ps))


# ------------------------------------------------------------------ máquinas e cenário
def maquinas():
    novo(); ve, fe = CHA("3a6250", 1.0), FERRO2; ps = [(bx((0, 0, 0.10), (2.2, 1.0, 0.20)), fe), (alm((-0.62, 0, 0.58), (0.70, 0.52, 0.56), 0.08, 0.03), ve)] + [(bx((-0.62, -0.02, 0.42 + 0.05 * k), (0.74, 0.56, 0.014)), fe) for k in range(8)]          # motor das ondas: volante e biela
    v, f = engrenagem(0.62, 20, 0.10, 6, dente=0.0); ps.append(((v + [0.55, -0.30, 0.95], f), "liso|a03a2c|0.5|0.3|0")); ps += [(tubo([(0.55, -0.5, 0.95), (0.55, 0.5, 0.95)], 0.05, 10, 0), ACO), (bx((0.55, 0.32, 0.52), (0.30, 0.20, 0.86)), fe), (bx((0.55, -0.05, 0.52), (0.30, 0.20, 0.86)), fe), (tubo([(-0.30, -0.16, 0.62), (0.20, -0.24, 1.35)], 0.012, 5, 0), PRETO), (tubo([(-0.30, -0.16, 0.50), (0.30, -0.24, 0.42)], 0.012, 5, 0), PRETO), (alm((-0.62, -0.30, 0.95), (0.26, 0.10, 0.20), 0.02, 0.01), "liso|b8b4a4|0.4|0.4|0")]; grava("f02_motor_mar", lotes(ps))
    novo(); R = 4.5; ps = [(torno([(R * 0.92, 0.0), (R * 0.92, 0.55), (R * 0.70, 0.90), (R * 0.70, 0.94), (0, 0.94)], n=48), "uvn|plywood|1.5|b89a70|1|0")]                                   # avesso da lua: caixa de luz de compensado, travessas e cabos (disco em XZ, frente -Y)
    v, f = ps[0][0]; ps = [(girar((v, f), X, -90), "uvn|plywood|1.5|b89a70|1|0")] + [(bx((x, 0.98, 0), (0.14, 0.09, 2 * math.sqrt((R * 0.72) ** 2 - x * x))), BRUTA) for x in (-2.0, -0.7, 0.7, 2.0)] + [(bx((0, 1.06, z), (5.6, 0.09, 0.16)), BRUTA) for z in (-1.3, 1.3)] + [(tubo([(s * 2.2, 0.6, 3.6), (s * 2.0, 0.6, 26.0)], 0.030, 6, 0), PRETO) for s in (-1, 1)] + [(tubo([(0.6, 1.1, -1.0), (1.4, 1.3, 1.5), (1.9, 0.7, 4.5), (1.8, 0.62, 26)], 0.035, 6, 6), PRETO), (alm((0.4, 1.16, -1.1), (0.8, 0.16, 0.5), 0.03, 0.02), "liso|5a6260|0.5|0.3|0")]; ps += [(esfera((R * 0.96 * math.cos(a), 0.05, R * 0.96 * math.sin(a)), 0.085, 10, 7), "liso|ffe8b0|0.4|0|5") for a in np.arange(40) * TAU / 40]; grava("f02_lua_avesso", lotes(ps))
    novo(); fe = CHA("6a6e6c", 0.9); ps = [(tubo([(s * 0.26, 0, 0), (s * 0.26, 0, 3.0)], 0.024, 8, 0), fe) for s in (-1, 1)] + [(tubo([(-0.26, 0, 0.15 + i * 0.30), (0.26, 0, 0.15 + i * 0.30)], 0.014, 7, 0), fe) for i in range(10)]                             # escada de marinheiro, módulo de 3 m com gaiola
    for z in (0.75, 1.75, 2.75): ps.append((tubo([(0.36 * math.sin(a) if abs(a) > 0.1 else 0, -0.36 + 0.36 * math.cos(a) - 0.0, z) for a in np.linspace(-PI * 0.98, PI * 0.98, 19)] and [(0.27 * math.cos(t) * 1.35, -0.36 - 0.40 * math.sin(t), z) for t in np.linspace(-0.72, PI + 0.72, 17)], 0.012, 6, 0), fe))
    ps += [(tubo([(0.365 * math.cos(t), -0.36 - 0.40 * math.sin(t), 0), (0.365 * math.cos(t), -0.36 - 0.40 * math.sin(t), 3.0)], 0.010, 5, 0), fe) for t in (0.25, 1.0, PI / 2, PI - 1.0, PI - 0.25)]; grava("f02_escada_ceu", lotes(ps))
    novo(); ps = [(bx((s * 0.62, 0, 0), (0.12, 1.36, 0.30)), BRUTA) for s in (-1, 1)] + [(bx((0, s * 0.62, 0), (1.36, 0.12, 0.30)), BRUTA) for s in (-1, 1)] + [(girar(bx((0, 0, -0.1), (1.12, 1.12, 0.05)), X, 82, (0, 0.56, -0.1)), PIN("16304e")), (bx((0, 0, 0.16), (1.2, 1.2, 0.02)), "liso|ffdca0|0.6|0|4.5")]; grava("f02_alcapao_ceu", lotes(ps))
    novo(); am = "liso|c8a030|0.5|0.35|0"; ps = [(tubo([(sx * 1.0, sy * 0.55, 0), (sx * 1.0, sy * 0.55, 4.6)], 0.024, 8, 0), am) for sx in (-1, 1) for sy in (-1, 1)] + [(tubo([(-1, sy * 0.55, z), (1, sy * 0.55, z)], 0.020, 7, 0), am) for sy in (-1, 1) for z in (0.3, 1.9, 3.6, 4.5)] + [(tubo([(sx, -0.55, z), (sx, 0.55, z)], 0.020, 7, 0), am) for sx in (-1, 1) for z in np.arange(0.3, 4.6, 0.42)] + [(tubo([(-1, sy * 0.55, 0.3), (1, sy * 0.55, 1.9)], 0.016, 6, 0), am) for sy in (-1, 1)] + [(bx((0, -0.33 + 0.33 * k, 3.66), (2.3, 0.30, 0.045)), BRUTA) for k in range(3)]                                    # andaime do pintor
    for x, c in ((-0.6, "0c1b38"), (-0.3, "264a62"), (0.55, "e2e0c8")): ps += [(torno([(0.11, 3.69), (0.115, 3.92), (0.10, 3.92), (0.10, 3.88), (0, 3.88)], (x, 0.05, 0), 18), "liso|b8bcb8|0.35|0.6|0"), (torno([(0.10, 3.885), (0, 3.886)], (x, 0.05, 0), 18), "liso|%s|0.25|0|0.05" % c), (tubo([(x + 0.03, 0.0, 3.80), (x + 0.10, -0.08, 4.12)], 0.012, 6, 0), BRUTA)]
    grava("f02_andaime", lotes(ps))
    # castelo de areia: o prédio inteiro, treze andares, com o décimo aceso
    novo(); g = np.random.default_rng(8); ar = "uvn|sand_01|0.5|c8b48c|1|0"; ps = []; w, d, h = 0.62, 0.46, 0.105
    for k in range(13): s = 1 - 0.018 * k; ps.append((alm((g.normal(0, 0.003), 0, h * (k + 0.5) + 0.10), (w * s, d * s, h * 0.93), 0.02, 0.012), ar))
    for k in range(13):
        for i in range(6): ps.append((bx((-0.235 + 0.094 * i, -d * (1 - 0.018 * k) / 2 - 0.002, h * (k + 0.5) + 0.10), (0.045, 0.012, 0.050)), "liso|ffb860|0.6|0|2.6" if k == 9 else "liso|4a3c28|0.95|0|0"))
    for x, y, r, z in ((-0.62, -0.30, 0.14, 0.34), (0.62, -0.32, 0.13, 0.30), (-0.60, 0.34, 0.12, 0.26), (0.60, 0.30, 0.14, 0.36)): ps += [(torno([(r * 1.25, 0), (r * 1.05, z * 0.9), (r * 1.12, z * 0.92), (r * 1.12, z), (r * 0.8, z), (0, z)], (x, y, 0), 18), ar)]
    ps += [(bx((x, y, 0.09), m), ar) for x, y, m in ((0, -0.31, (1.2, 0.08, 0.20)), (0, 0.32, (1.2, 0.08, 0.18)), (-0.61, 0, (0.08, 0.6, 0.18)), (0.61, 0, (0.08, 0.6, 0.2)))] + [(torno([(1.05, -0.06), (0.95, 0.03), (0.6, 0.06), (0, 0.07)], n=30), ar), (tubo([(0.02, 0, 1.40), (0.04, 0, 1.78)], 0.007, 5, 0), BRUTA), (par(loft([[(0.035, 0, 1.76), (0.20, 0.02, 1.71)], [(0.032, 0, 1.63), (0.19, -0.02, 1.62)]], False)), "liso|b8382e|0.8|0|0")]; grava("f02_castelo", lotes(ps))
    # boca da escada rolante: arcos de aço e vidro, 3,4 x 7,6 m, aberta para -Y
    novo(); az = "liso|2c4650|0.4|0.45|0"; W, L, H = 3.4, 7.6, 2.9; ps = []
    for k in range(6): y = -L / 2 + k * L / 5; hh = H - 0.12 * k; ps.append((tubo([(-W / 2, y, 0), (-W / 2, y, hh - 0.8), (-W / 2 + 0.5, y, hh - 0.18), (0, y, hh), (W / 2 - 0.5, y, hh - 0.18), (W / 2, y, hh - 0.8), (W / 2, y, 0)], 0.045, 9, 4), az))
    for s in (-1, 1): ps += [(bx((s * W / 2, 0, 0.30), (0.16, L, 0.60)), "uvn|concrete_wall_006|1.6|b8b2a2|1|0"), (tubo([(s * W / 2, -L / 2, 1.05), (s * W / 2, L / 2, 1.05)], 0.03, 7, 0), az), (tubo([(s * (W / 2 - 0.5), -L / 2, H - 0.18), (s * (W / 2 - 0.5), L / 2, H - 0.78)], 0.03, 7, 0), az), (bx((s * W / 2, 0, 1.36), (0.012, L - 0.1, 1.40)), "vidro|a8c4c430")]
    ps += [(par(loft([[(x, -L / 2 + 0.02, z) for x, z in ((-W / 2, H - 0.76), (-W / 2 + 0.5, H - 0.14), (0, H + 0.04), (W / 2 - 0.5, H - 0.14), (W / 2, H - 0.76))], [(x, L / 2 - 0.02, z - 0.6) for x, z in ((-W / 2, H - 0.76), (-W / 2 + 0.5, H - 0.14), (0, H + 0.04), (W / 2 - 0.5, H - 0.14), (W / 2, H - 0.76))]], False)), "vidro|a8c4c430"), (bx((0, L / 2, 0.55), (W, 0.16, 1.10)), "uvn|concrete_wall_006|1.6|b8b2a2|1|0"), (alm((0, -L / 2 - 0.02, H - 0.30), (2.2, 0.12, 0.42), 0.03, 0.02), "liso|b8382e|0.4|0.1|0")]; grava("f02_boca_e7", lotes(ps))


PRA = dict(farol=farol, lanterna=lanterna, lente=lente, barco=barco, marcos=marcos, cercas=cercas, orla=orla, quiosque=quiosque, maquinas=maquinas)
if __name__ == "__main__":
    import traceback
    for n in ([x for x in sys.argv[sys.argv.index("--") + 1:]] if "--" in sys.argv else []) or list(PRA):
        try: PRA[n]()
        except Exception: traceback.print_exc(); print("[cri4] FALHOU", n, flush=True)
