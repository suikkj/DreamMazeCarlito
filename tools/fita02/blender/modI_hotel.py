# -*- coding: utf-8 -*-
"""Mobília e arquitetura do Hotel (andar 9).  Saída: assets/fita02/mod/f02_*.glb
  blender -b --factory-startup --python tools/fita02/blender/modI_hotel.py -- [nomes]
Frente das peças = -Y (vira +Z no Godot)."""
import os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from modH_loja import *

NOGUEIRA, NOG2, CREME, MARM = "uv|dark_wood|0.9|7a4e34|1|0", "uv|dark_wood|0.8|5a3826|1|0", "liso|eadfc4|0.45|0|0", "uvn|marble_01|1.4|e9dfca|0.35|0"
OURO, VINHO, VELUDO_V, LINHO = "liso|c9a048|0.28|0.82|0", "uvn|velour_velvet|0.5|7a2430|1|0", "uvn|velour_velvet|0.5|2f5a4a|1|0", "uvn|rough_linen|0.5|f3eee0|1|0"
VELA, CRISTAL, VIDRO_, COURO = "liso|ffe0a8|0.4|0|3.0", "liso|eef4f8|0.04|0.15|0.30", "liso|dfe9ea|0.04|0.10|0.05", "liso|5e2a22|0.42|0|0"


def giro(n, vf, eixo=Z, c=(0, 0, 0)): return [girar(vf, eixo, 360.0 * i / n, c) for i in range(n)]
def roda(R, z, n, a0=0.0): return [np.array([R * math.cos(a), R * math.sin(a), z]) for a in a0 + np.arange(n) * TAU / n]
def aro(R, z, r, m, n=40, k=8): return (tubo(roda(R, z, n), r, k, 1, True), m)
def conico(p, alt, ombro=0.0): return p


# ------------------------------------------------------------------ arquitetura
def balaustre():
    C1.cena_nova(); r = [(0.034, 0.0), (0.034, 0.05), (0.018, 0.075), (0.026, 0.10), (0.018, 0.12), (0.036, 0.20), (0.040, 0.27), (0.028, 0.37), (0.017, 0.50), (0.014, 0.60), (0.024, 0.64), (0.015, 0.67), (0.032, 0.74), (0.032, 0.86)]
    grava("f02_balaustre", [(torno(r, n=8), CREME)])


def pilarete():
    C1.cena_nova(); ps = [(alm((0, 0, 0.10), (0.19, 0.19, 0.20), 0.015, 0.01), NOGUEIRA), (alm((0, 0, 0.55), (0.145, 0.145, 0.74), 0.012, 0.008), NOGUEIRA), (alm((0, 0, 0.965), (0.20, 0.20, 0.09), 0.015, 0.014), NOGUEIRA), (torno([(0, 1.0), (0.05, 1.0), (0.032, 1.03), (0.066, 1.085), (0.070, 1.12), (0.050, 1.165), (0, 1.185)], n=20), OURO)]
    ps += [(bx((sx * 0.0735 if a else 0, 0 if a else sx * 0.0735, 0.55), (0.004 if a else 0.085, 0.085 if a else 0.004, 0.56)), NOG2) for sx in (-1, 1) for a in (0, 1)]; grava("f02_pilarete", lotes(ps))


def coluna(nome, H, R):
    """coluna canelada com capitel dourado; H = altura total"""
    C1.cena_nova(); k = 96; a = np.arange(k) * TAU / k; can = 1 - 0.055 * np.abs(np.sin(a * 10)) ** 0.6; z0, z1 = R * 1.45, H - R * 2.3
    an = [[[R * e * q * math.cos(t), R * e * q * math.sin(t), z] for t, q in zip(a, np.where(True, can if m else np.ones(k), 1))] for z, e, m in ((z0, 1.10, 0), (z0 + R * 0.12, 1.0, 0), (z0 + R * 0.30, 1.0, 1), (H * 0.45, 0.985, 1), (z1 - R * 0.25, 0.88, 1), (z1 - R * 0.08, 0.88, 0), (z1, 0.95, 0))]
    ps = [(loft(an, True), MARM), (alm((0, 0, R * 0.30), (R * 2.9, R * 2.9, R * 0.60), 0.02, 0.012), MARM), (torno([(0, R * 0.60), (R * 1.36, R * 0.60), (R * 1.44, R * 0.78), (R * 1.36, R * 0.96), (R * 1.16, R * 1.02), (R * 1.14, R * 1.12), (R * 1.26, R * 1.20), (R * 1.26, R * 1.36), (R * 1.08, R * 1.45), (0, R * 1.45)], n=48), MARM)]
    ps += [(torno([(R * 0.90, z1 - 0.01), (R * 1.0, z1 + R * 0.06), (R * 0.90, z1 + R * 0.14)], n=48), OURO), (torno([(R * 0.88, z1 + R * 0.12), (R * 0.92, z1 + R * 0.9), (R * 1.10, z1 + R * 1.45), (R * 1.34, z1 + R * 1.72)], n=48), OURO)]
    for j, (h, n, w, o) in enumerate(((0.75, 8, 0.36, 0.0), (1.25, 8, 0.36, 0.39))):      # duas coroas de folhas
        for i in range(n):
            t = TAU * (i + o) / n; e, l = np.array([math.cos(t), math.sin(t), 0]), np.array([-math.sin(t), math.cos(t), 0]); pf = [(0.92, 0.12, 0.5), (0.98, 0.45, 1.0), (1.06, 0.80, 0.85), (1.26, 1.02, 0.55), (1.34, 0.95, 0.10)]
            ps.append((par(loft([[e * R * r + l * R * w * q * s + np.array([0, 0, z1 + R * h * z + (0.03 * R if s == 0 else 0)]) + (e * R * 0.05 if s == 0 else 0) for s in (-1, -0.5, 0, 0.5, 1)] for r, z, q in pf], False)), OURO))
    for i in range(4):
        t = math.radians(45 + 90 * i); e = np.array([math.cos(t), math.sin(t), 0]); ps.append((girar(tubo([[0.10 * R * s * math.cos(s * 5) + R * 1.42, 0, z1 + R * 1.62 + 0.10 * R * s * math.sin(s * 5)] for s in np.linspace(0.3, 2.2, 16)], R * 0.06, 6, 0), Z, 45 + 90 * i), OURO))
    ps.append((alm((0, 0, H - R * 0.28), (R * 3.0, R * 3.0, R * 0.56), 0.03, 0.02), MARM)); grava(nome, lotes(ps))


def lustre_hotel():
    """três andares de velas e cristais; pendurado pela origem, 3,6 m de altura"""
    C1.cena_nova(); ps = [(torno([(0.0, 0.0), (0.20, 0.0), (0.20, -0.04), (0.06, -0.12), (0.02, -0.14), (0.02, -0.55), (0.10, -0.62), (0.14, -0.78), (0.05, -0.95), (0.04, -1.40), (0.16, -1.52), (0.22, -1.74), (0.08, -1.98), (0.06, -2.30), (0.24, -2.46), (0.30, -2.72), (0.12, -2.98), (0.05, -3.10), (0.09, -3.20), (0.0, -3.32)][::-1], n=20), OURO)]; cr = []
    def gota(p, l=0.034): return une(loft([[np.array(p) + [l * 0.36 * math.cos(a), l * 0.36 * math.sin(a), -l * 0.55] for a in np.arange(5) * TAU / 5], [np.array(p) + [0.001 * math.cos(a), 0.001 * math.sin(a), 0] for a in np.arange(5) * TAU / 5]], True, (True, False)), loft([[np.array(p) + [0.001 * math.cos(a), 0.001 * math.sin(a), -l * 1.5] for a in np.arange(5) * TAU / 5], [np.array(p) + [l * 0.36 * math.cos(a), l * 0.36 * math.sin(a), -l * 0.55] for a in np.arange(5) * TAU / 5]], True, (True, False)))
    for R, z, zc, n in ((0.66, -0.98, -0.72, 6), (1.16, -1.92, -1.60, 10), (1.72, -2.92, -2.55, 16)):
        ps.append(aro(R * 0.90, z - 0.02, 0.016, OURO, 64, 6))
        for i in range(n):
            t = 360.0 * i / n; b = tubo([(0.10, 0, zc), (R * 0.40, 0, z - 0.24), (R * 0.78, 0, z - 0.20), (R, 0, z + 0.02)], 0.013, 7, 5); ps.append((girar(b, Z, t), OURO)); q = girar(([(R, 0, z)], []), Z, t)[0][0]
            ps += [(torno([(0, 0.0), (0.05, 0.015), (0.055, 0.035), (0.02, 0.04), (0.02, 0.05)], q, 12), OURO), (torno([(0.017, 0.04), (0.017, 0.17), (0, 0.17)], q, 9), "liso|f6ecd4|0.6|0|0.5"), (torno([(0.004, 0.165), (0.017, 0.20), (0.013, 0.235), (0, 0.275)], q, 8), VELA)]
            for k in range(3): cr.append(gota(q + [0, 0, -0.02 - 0.075 * k], 0.040))
            u = girar(([(R, 0, z)], []), Z, t + 360.0 / n)[0][0]                       # guirlanda até o braço seguinte
            for k in range(1, 7): s = k / 7; cr.append(gota(q * (1 - s) + u * s + [0, 0, -0.03 - 0.52 * R * TAU / n * s * (1 - s)], 0.030))
    for R, z0, z1, n, m in ((0.22, -0.62, -1.50, 12, 9), (0.30, -1.52, -2.44, 16, 10), (0.36, -2.50, -3.40, 20, 10)):
        for i in range(n):
            a = TAU * i / n
            for k in range(m): s = k / (m - 1); r = R * (0.35 + 0.65 * math.sin(PI * (0.25 + 0.75 * s)) if m else 1); cr.append(gota((r * math.cos(a), r * math.sin(a), z0 + (z1 - z0) * s), 0.034))
    ps.append((une(*cr), CRISTAL)); grava("f02_lustre_hotel", lotes(ps))


def arandela():
    C1.cena_nova(); ps = [(girar(torno([(0, 0), (0.075, 0), (0.070, 0.018), (0.035, 0.030), (0, 0.034)], n=24), X, 90), OURO), (alm((0, -0.008, 0.02), (0.075, 0.016, 0.34), 0.03, 0.006), OURO), (esfera((0, -0.02, -0.17), 0.020, 12, 8), OURO)]
    for s in (-1, 1):
        ps.append((tubo([(0, -0.03, 0), (s * 0.06, -0.10, -0.05), (s * 0.14, -0.13, -0.03), (s * 0.15, -0.13, 0.05)], 0.008, 8, 5), OURO)); c = (s * 0.15, -0.13, 0.0); ps += [(torno([(0, 0.045), (0.028, 0.05), (0.030, 0.062), (0.010, 0.066)], c, 14), OURO)]
        ps.append((par(loft([[np.array([c[0] + q * math.cos(a), c[1] + q * math.sin(a), z]) for a in np.arange(20) * TAU / 20] for q, z in ((0.082, 0.085), (0.048, 0.215))])), "liso|ffdca0|0.8|0|1.6")); ps += [(tubo([(c[0] + 0.082 * math.cos(a), c[1] + 0.082 * math.sin(a), 0.085) for a in np.arange(20) * TAU / 20], 0.003, 5, 1, True), OURO)]
    grava("f02_arandela", lotes(ps))


def folha_porta():
    """0,95 x 2,10; origem no meio da base. Quatro almofadas, olho mágico, espelho e maçaneta dos dois lados"""
    C1.cena_nova(); ps = [(bx((0, 0, 1.05), (0.95, 0.040, 2.10)), NOGUEIRA)]
    for s in (-1, 1):
        for x, z, w, h in ((-0.215, 1.52, 0.31, 0.86), (0.215, 1.52, 0.31, 0.86), (-0.215, 0.58, 0.31, 0.62), (0.215, 0.58, 0.31, 0.62)):
            y = s * 0.020; ps += [(bx((x, y + s * 0.004, z), (w, 0.010, h)), NOG2), (alm((x, y + s * 0.007, z), (w - 0.075, 0.016, h - 0.075), 0.01, 0.007), NOGUEIRA)]
        ps += [(bx((0, s * 0.0215, 0.14), (0.86, 0.003, 0.20)), OURO), (alm((0.395, s * 0.023, 1.02), (0.055, 0.006, 0.22), 0.02, 0.002), OURO), (girar(torno([(0, 0), (0.012, 0), (0.011, 0.030), (0.028, 0.044), (0.031, 0.060), (0.020, 0.074), (0, 0.078)], n=16), X, 90 if s < 0 else -90), OURO)]
        v, f = ps[-1][0]; ps[-1] = ((v + [0.395, s * 0.024, 1.05], f), OURO); v, f = girar(torno([(0, 0), (0.012, 0), (0.010, 0.006), (0, 0.006)], n=12), X, 90 if s < 0 else -90); ps.append(((v + [0, s * 0.021, 1.56], f), OURO))
    grava("f02_folha_porta", lotes(ps))


def batente():
    """guarnição de vão 1,0 x 2,15, uma face; encosta em y = 0"""
    C1.cena_nova(); ps = []
    for s in (-1, 1): ps += [(alm((s * 0.555, -0.020, 1.10), (0.11, 0.040, 2.20), 0.01, 0.008), NOGUEIRA), (bx((s * 0.555, -0.043, 1.18), (0.055, 0.008, 1.92)), NOG2), (alm((s * 0.555, -0.026, 0.11), (0.13, 0.052, 0.22), 0.008, 0.006), NOGUEIRA)]
    ps += [(alm((0, -0.022, 2.22), (1.24, 0.044, 0.14), 0.01, 0.008), NOGUEIRA), (alm((0, -0.040, 2.315), (1.32, 0.080, 0.045), 0.008, 0.012), NOGUEIRA), (alm((0, -0.030, 2.35), (1.28, 0.060, 0.03), 0.008, 0.008), NOG2), (alm((0, -0.048, 2.225), (0.26, 0.012, 0.11), 0.03, 0.003), OURO)]; grava("f02_batente", lotes(ps))


def cortina(nome, W, H, amarra, cor):
    """duas folhas com bandô e varão; topo em z = H"""
    C1.cena_nova(); ps = [(tubo([(-W / 2 - 0.12, -0.12, H - 0.05), (W / 2 + 0.12, -0.12, H - 0.05)], 0.022, 10, 0), OURO)] + [(esfera((s * (W / 2 + 0.14), -0.12, H - 0.05), 0.045, 14, 9), OURO) for s in (-1, 1)]; nu, nv = 44, 26; tec = "uvn|velour_velvet|0.7|%s|1|0" % cor
    for s in (-1, 1):
        V = []
        for v in np.linspace(0, 1, nv):
            if amarra: k = math.exp(-((v - 0.60) / 0.16) ** 2); dentro = (W / 2) * (0.02 + 0.55 * smooth_(v / 0.6)) if v < 0.6 else (W / 2) * (0.57 - 0.12 * smooth_((v - 0.6) / 0.4)); fo = W / 2 + 0.05 - 0.05 * k
            else: k = 0; dentro = W / 2 * 0.62; fo = W / 2 + 0.05
            for u in np.linspace(0, 1, nu): x = dentro + (fo - dentro) * u; V.append((s * x, -0.12 - (0.050 - 0.022 * k) * math.sin(u * TAU * 5.5 + 0.5 * math.sin(v * 3)) - 0.02 * math.sin(u * 9 + v * 4) + 0.05 * k, H - 0.06 - v * (H - 0.10)))
        F = [[i * nu + j, i * nu + j + 1, (i + 1) * nu + j + 1, (i + 1) * nu + j] for i in range(nv - 1) for j in range(nu - 1)]; ps.append((par((np.array(V), F)), tec))
        if amarra: z = H - 0.06 - 0.60 * (H - 0.10); xi = W / 2 * 0.57; ps.append((tubo([(s * (W / 2 + 0.07), -0.02, z + 0.10), (s * (W / 2 - 0.05), -0.19, z - 0.01), (s * xi, -0.17, z - 0.02), (s * (xi - 0.02), -0.05, z)], 0.017, 8, 5), OURO)); ps.append((torno([(0, 0), (0.028, -0.02), (0.020, -0.05), (0.034, -0.17), (0, -0.17)][::-1], (s * (xi + 0.03), -0.20, z - 0.02), 12), OURO))
    n = 90; V = [(x, -0.20 - 0.030 * math.sin(x * 26) - 0.012 * math.sin(x * 11), z) for z0 in (0, 1) for x in np.linspace(-W / 2 - 0.10, W / 2 + 0.10, n) for z in [H if z0 == 0 else H - 0.34 - 0.13 * abs(math.sin(x / W * PI * 4))]]; ps.append((par((np.array(V), [[j, j + 1, n + j + 1, n + j] for j in range(n - 1)])), tec)); ps.append((tubo([(V[n + j][0], V[n + j][1] - 0.004, V[n + j][2]) for j in range(0, n, 2)], 0.011, 6, 0), OURO)); grava(nome, lotes(ps))


def smooth_(t): t = min(1.0, max(0.0, t)); return t * t * (3 - 2 * t)


# ------------------------------------------------------------------ saguão e recepção
def balcao_hotel():
    C1.cena_nova(); W, D = 7.2, 0.90; ps = [(alm((0, 0, 0.07), (W - 0.12, D - 0.12, 0.14), 0.32, 0.01, 10), PRETO), (alm((0, 0, 0.59), (W, D, 0.92), 0.38, 0.012, 12), NOGUEIRA), (alm((0, 0, 1.055), (W + 0.05, D + 0.05, 0.035), 0.40, 0.012, 12), OURO), (alm((0, 0, 1.10), (W + 0.16, D + 0.16, 0.060), 0.45, 0.022, 12, 5), MARM)]
    for i in range(8):
        x = -W / 2 + 0.44 + (i + 0.5) * (W - 0.88) / 8; w = (W - 0.88) / 8 - 0.12; ps += [(alm((x, -D / 2 - 0.004, 0.59), (w, 0.022, 0.70), 0.012, 0.009), NOG2), (alm((x, -D / 2 - 0.016, 0.59), (w - 0.10, 0.020, 0.60), 0.012, 0.009), NOGUEIRA), (esfera((x, -D / 2 - 0.028, 0.59), (0.050, 0.010, 0.050), 18, 8), OURO)]
        ps += [(tubo([(x - w / 2 + 0.02, -D / 2 - 0.018, 0.26), (x + w / 2 - 0.02, -D / 2 - 0.018, 0.26), (x + w / 2 - 0.02, -D / 2 - 0.018, 0.92), (x - w / 2 + 0.02, -D / 2 - 0.018, 0.92)], 0.006, 6, 1, True), OURO)]
    ps.append((tubo([(-W / 2 + 0.3, -D / 2 - 0.16, 0.17), (W / 2 - 0.3, -D / 2 - 0.16, 0.17)], 0.022, 10, 0), OURO)); ps += [(tubo([(x, -D / 2 - 0.16, 0.17), (x, -D / 2 - 0.05, 0.10), (x, -D / 2 + 0.05, 0.09)], 0.012, 8, 3), OURO) for x in np.linspace(-W / 2 + 0.6, W / 2 - 0.6, 6)]; grava("f02_balcao_hotel", lotes(ps))


def chaveiro():
    """escaninho 3,0 x 2,1 com chaves e cartas"""
    C1.cena_nova(); g = np.random.default_rng(207); W, H, D, nc, nl = 3.0, 2.1, 0.26, 10, 6; cw, ch = (W - 0.06) / nc, (H - 0.16) / nl; ps = [(bx((0, D / 2 - 0.008, H / 2), (W, 0.016, H)), NOG2), (alm((0, -0.01, H - 0.02), (W + 0.10, D + 0.06, 0.09), 0.01, 0.02), NOGUEIRA), (alm((0, 0, 0.03), (W + 0.04, D + 0.02, 0.06), 0.01, 0.01), NOGUEIRA)]
    ps += [(bx((-W / 2 + 0.03 + i * cw, 0, H / 2), (0.018, D, H - 0.08)), NOGUEIRA) for i in range(nc + 1)] + [(bx((0, 0, 0.06 + j * ch), (W - 0.04, D, 0.016)), NOGUEIRA) for j in range(nl + 1)]
    for i in range(nc):
        for j in range(nl):
            x, z = -W / 2 + 0.03 + (i + 0.5) * cw, 0.068 + j * ch; ps.append((bx((x, -D / 2 - 0.002, z - 0.008), (0.070, 0.004, 0.022)), OURO))
            if g.random() < 0.74: y = -D / 2 + 0.05; ps += [(tubo([(x, D / 2 - 0.02, z + ch - 0.07), (x, y, z + ch - 0.07), (x, y - 0.006, z + ch - 0.055)], 0.003, 5, 2), OURO), (tubo([(x + 0.016 * math.cos(a), y, z + ch - 0.085 + 0.016 * math.sin(a)) for a in np.arange(12) * TAU / 12], 0.0024, 5, 1, True), OURO), (tubo([(x, y, z + ch - 0.100), (x + 0.004, y, z + ch - 0.165)], 0.0045, 6, 0), OURO), (alm((x - 0.014, y - 0.008, z + ch - 0.150), (0.036, 0.006, 0.062), 0.016, 0.002), "liso|8a1f28|0.35|0|0")]
            if g.random() < 0.34:
                for k in range(int(g.integers(1, 4))): ps.append((girar(bx((x + 0.01 * k, 0.03 - 0.02 * k, z + 0.066), (0.19, 0.003, 0.125)), Y, g.uniform(-9, 9), (x, 0, z)), "liso|%s|0.8|0|0" % ("f2ead4", "e6d6b0", "dfe4e6")[k]))
    grava("f02_chaveiro", lotes(ps))


def mala(c, m, cor, gr=0.0):
    x, y, z = c; w, d, h = m; ps = [(alm((x, y, z + h / 2), (w, d, h), 0.035, 0.030, 6, 5), "uvn|rough_linen|0.4|%s|1|0" % cor), (bx((x, y, z + h * 0.62), (w + 0.004, d + 0.004, 0.010)), PRETO)]
    ps += [(alm((x + s * w * 0.27, y, z + h / 2), (0.034, d + 0.010, h + 0.010), 0.008, 0.006), COURO) for s in (-1, 1)] + [(alm((x + sx * (w / 2 - 0.028), y + sy * (d / 2 - 0.028), z + sz), (0.062, 0.062, 0.062), 0.022, 0.018), COURO) for sx in (-1, 1) for sy in (-1, 1) for sz in (0.029, h - 0.029)]
    ps += [(tubo([(x - 0.07, y - d / 2 - 0.004, z + h * 0.5), (x - 0.06, y - d / 2 - 0.040, z + h * 0.5), (x + 0.06, y - d / 2 - 0.040, z + h * 0.5), (x + 0.07, y - d / 2 - 0.004, z + h * 0.5)], 0.009, 8, 4), COURO)] + [(bx((x + s * w * 0.40, y - d / 2 - 0.004, z + h * 0.60), (0.035, 0.010, 0.040)), OURO) for s in (-1, 1)]; return [(girar(vf, Z, gr, (x, y, 0)), t) for vf, t in ps]


def carrinho_mala():
    C1.cena_nova(); W, D = 1.16, 0.62; ps = [(alm((0, 0, 0.235), (W, D, 0.05), 0.06, 0.02), OURO), (alm((0, 0, 0.268), (W - 0.06, D - 0.06, 0.020), 0.05, 0.008), VINHO)]
    for sx in (-1, 1):
        for sy in (-1, 1): x, y = sx * (W / 2 - 0.05), sy * (D / 2 - 0.05); ps += [(tubo([(x, y, 0.25), (x, y, 1.0), (x, y, 1.38), (x * 0.82, y * 0.8, 1.66), (x * 0.32, y * 0.3, 1.84), (0, 0, 1.86)], 0.016, 10, 5), OURO), (girar(torno([(0, -0.020), (0.075, -0.020), (0.082, 0), (0.075, 0.020), (0, 0.020)], n=20), Y, 90), PRETO), (tubo([(x, y, 0.10), (x, y, 0.22)], 0.012, 8, 0), OURO)]; v, f = ps[-2][0]; ps[-2] = ((v + [x, y, 0.082], f), PRETO)
    ps += [(esfera((0, 0, 1.90), 0.045, 16, 10), OURO), (tubo([(-W / 2 + 0.05, D / 2 - 0.05, 0.95), (W / 2 - 0.05, D / 2 - 0.05, 0.95)], 0.012, 8, 0), OURO)]
    ps += mala((-0.10, 0, 0.278), (0.78, 0.44, 0.22), "6a4a30") + mala((-0.04, 0.02, 0.505), (0.66, 0.42, 0.19), "3f5a62", 4) + mala((-0.12, 0, 0.70), (0.50, 0.34, 0.15), "8a3a34", -7) + [(torno([(0, 0.278), (0.17, 0.278), (0.17, 0.46), (0.178, 0.46), (0.178, 0.50), (0, 0.505)], (0.42, 0, 0), 28), "uvn|rough_linen|0.4|d9c79c|1|0")]; grava("f02_carrinho_mala", lotes(ps))


# ------------------------------------------------------------------ piano-bar
def piano():
    """cauda; teclado em -Y. Origem no chão, sob o meio do teclado"""
    C1.cena_nova(); PT, PT2 = "liso|0d0c0f|0.07|0.10|0", "liso|151317|0.35|0|0"
    ctr = [(-0.745, -0.02), (0.745, -0.02), (0.745, 0.34)] + [tuple((1 - t) ** 3 * np.array((0.745, 0.34)) + 3 * (1 - t) ** 2 * t * np.array((0.745, 0.86)) + 3 * (1 - t) * t * t * np.array((0.18, 0.72)) + t ** 3 * np.array((0.10, 1.22))) for t in np.linspace(0.08, 1, 16)] + [(-0.32 + 0.42 * math.cos(a), 1.24 + 0.40 * math.sin(a)) for a in np.linspace(0.12, PI, 16)][:-1] + [(-0.745, 1.18)]
    ctr = np.array(ctr); cen = ctr.mean(0); ench = lambda k: cen + (ctr - cen) * k; pr = lambda c, z0, z1: loft([[(x, y, z0) for x, y in c], [(x, y, z1) for x, y in c]], True, (True, True))
    ps = [(pr(ctr, 0.665, 0.80), PT), (loft([[(x, y, 0.80) for x, y in ctr], [(x, y, 0.985) for x, y in ctr], [(x, y, 0.985) for x, y in ench(0.965)], [(x, y, 0.80) for x, y in ench(0.965)]], True), PT), (pr(ench(0.964), 0.86, 0.872), "liso|c08a34|0.32|0.6|0"), (loft([[(x, y, 0.80) for x, y in ench(0.964)], [(x, y, 0.86) for x, y in ench(0.964)]], True), PT2)]
    for i in range(34): x = -0.66 + i * 0.038; ym = 1.45 - max(0, (x + 0.30)) * 1.25; ps.append((tubo([(x, 0.10, 0.905), (x + 0.02, max(0.35, ym), 0.905)], 0.0016, 4, 0), "liso|d8c690|0.3|0.8|0"))
    ps += [(bx((0, 0.13, 0.905), (1.36, 0.035, 0.05)), PT2)] + [(torno([(0, 0.872), (0.055, 0.872), (0.055, 0.876), (0, 0.876)], (x, y, 0), 16), PT2) for x, y in ((-0.45, 0.7), (-0.2, 0.62), (0.15, 0.55), (-0.4, 1.1))]
    tp = pr(ctr, 0, 0.022); v = tp[0].copy(); v[:, 2] += 0.990; ps.append((girar((v, tp[1]), Y, -38, (-0.745, 0, 0.990)), PT)); ps.append((tubo([(0.62, 0.34, 0.96), (0.40, 0.34, 1.86)], 0.011, 8, 0), PT))      # tampa aberta e a haste
    ps += [(bx((0, -0.20, 0.690), (1.49, 0.40, 0.05)), PT), (alm((0, -0.395, 0.705), (1.49, 0.03, 0.08), 0.01, 0.008), PT)] + [(alm((s * 0.70, -0.20, 0.765), (0.09, 0.40, 0.11), 0.02, 0.012), PT) for s in (-1, 1)] + [(girar(bx((0, -0.012, 0.86), (1.31, 0.018, 0.16)), X, -8, (0, 0, 0.78)), PT), (bx((0, -0.052, 0.742), (1.31, 0.006, 0.010)), VINHO)]
    lw = 1.30 / 52; ps.append((une(*[bx((-0.65 + (i + 0.5) * lw, -0.215, 0.733), (lw - 0.0015, 0.31, 0.022)) for i in range(52)]), "liso|f4efe2|0.18|0|0")); ps.append((une(*[bx((-0.65 + (i + 1) * lw, -0.160, 0.750), (lw * 0.52, 0.195, 0.020)) for i in range(51) if (i + 5) % 7 not in (1, 4)]), PT))
    ps += [(girar(alm((0, 0.05, 1.12), (0.74, 0.014, 0.24), 0.02, 0.005), X, -20, (0, 0.05, 1.0)), PT), (bx((0, 0.02, 0.998), (0.74, 0.06, 0.012)), PT)] + [(girar(bx((x, 0.036, 1.13), (0.215, 0.002, 0.29)), X, -20, (0, 0.05, 1.0)), "liso|f1ead6|0.85|0|0") for x in (-0.115, 0.115)] + [(girar(une(*[bx((x, 0.0345, 1.02 + 0.048 * k + 0.0055 * j), (0.175, 0.0008, 0.0011)) for k in range(5) for j in range(5)]), X, -20, (0, 0.05, 1.0)), "liso|4a4640|0.9|0|0") for x in (-0.115, 0.115)]
    for x, y in ((-0.62, 0.02), (0.62, 0.02), (-0.34, 1.30)): ps += [(alm((x, y, 0.62), (0.17, 0.17, 0.10), 0.03, 0.015), PT), (torno([(0, 0.075), (0.032, 0.075), (0.045, 0.12), (0.042, 0.30), (0.070, 0.50), (0.075, 0.575), (0, 0.575)], (x, y, 0), 20), PT), (girar(torno([(0, -0.012), (0.034, -0.012), (0.034, 0.012), (0, 0.012)], n=16), Y, 90), OURO)]; v, f = ps[-1][0]; ps[-1] = ((v + [x, y, 0.036], f), OURO)
    ps += [(tubo([(s * 0.07, 0.10, 0.67), (s * 0.05, 0.10, 0.12)], 0.014, 8, 0), PT) for s in (-1, 1)] + [(alm((0, 0.10, 0.10), (0.26, 0.09, 0.05), 0.02, 0.01), PT)] + [(alm((x, 0.02, 0.075), (0.032, 0.13, 0.012), 0.012, 0.005), OURO) for x in (-0.065, 0, 0.065)]; grava("f02_piano", lotes(ps))
    C1.cena_nova(); ps = [(alm((0, 0, 0.50), (0.76, 0.36, 0.09), 0.04, 0.035, 6, 5), "liso|17151a|0.40|0|0"), (alm((0, 0, 0.435), (0.72, 0.33, 0.05), 0.02, 0.01), PT)] + [(esfera((x, y, 0.541), (0.012, 0.012, 0.005), 10, 6), "liso|2a272c|0.4|0|0") for x in (-0.24, -0.08, 0.08, 0.24) for y in (-0.08, 0.08)] + [(tubo([(sx * 0.31, sy * 0.12, 0.42), (sx * 0.33, sy * 0.135, 0.0)], [0.026, 0.016], 10, 0), PT) for sx in (-1, 1) for sy in (-1, 1)]; grava("f02_banco_piano", lotes(ps))


def luva(lado):
    """luva branca vazia, dedos para -Y, palma para baixo; punho na origem"""
    b = "uvn|cotton_jersey|0.2|f4f1ea|1|0"; ps = [(esfera((0, -0.052, 0.0), (0.042, 0.052, 0.017), 18, 11), b), (tubo([(0, 0.035, 0.004), (0, 0.0, 0.004), (0, -0.03, 0.002)], [0.034, 0.029, 0.032], 14, 4, achata=0.62), b), (tubo([(0.034 * math.cos(a), 0.034, 0.004 + 0.022 * math.sin(a)) for a in np.arange(18) * TAU / 18], 0.004, 6, 1, True), b)]
    for x, l, q in ((-0.030, 0.062, 0.006), (-0.011, 0.074, 0.0), (0.009, 0.072, 0.010), (0.028, 0.056, 0.003)): ps.append((tubo([(x * 0.9, -0.088, 0.002), (x, -0.088 - l * 0.45, 0.012 + q), (x * 1.05, -0.088 - l * 0.80, 0.002 + q), (x * 1.08, -0.088 - l * 0.97, -0.018 + q)], [0.0115, 0.0110, 0.0100, 0.0082], 9, 5), b))
    ps.append((tubo([(lado * 0.030, -0.030, 0.0), (lado * 0.056, -0.056, -0.002), (lado * 0.064, -0.088, -0.010)], [0.013, 0.0115, 0.009], 9, 5), b)); ps += [(tubo([(x, -0.03, 0.019), (x * 1.1, -0.080, 0.018)], 0.0013, 4, 0), "liso|c9c3b6|0.8|0|0") for x in (-0.014, 0.0, 0.014)]; return ps


def fraque():
    """fraque vazio, sentado ao piano, cabeça que não existe; a manga esquerda (+X do ponto de vista dele) vai ao teclado. Senta em z = 0,54, olha para -Y"""
    C1.cena_nova(); pa, br, ca = "uvn|cotton_jersey|0.35|16141a|0.8|0", "uvn|rough_linen|0.35|f0ebe0|1|0", "uvn|cotton_jersey|0.35|1c1a20|1|0"; an = []; n = 40
    for z, w, d, y in ((0.545, 0.185, 0.135, 0.03), (0.62, 0.188, 0.130, 0.02), (0.74, 0.180, 0.120, -0.005), (0.86, 0.198, 0.125, -0.04), (0.97, 0.215, 0.122, -0.075), (1.045, 0.205, 0.105, -0.095), (1.085, 0.150, 0.088, -0.105), (1.105, 0.085, 0.072, -0.110)): an.append([[w * abs(math.cos(a)) ** 0.85 * np.sign(math.cos(a)), y + d * abs(math.sin(a)) ** 0.9 * np.sign(math.sin(a)), z + 0.02 * math.cos(2 * a) * (z > 1.0)] for a in np.arange(n) * TAU / n])
    A = np.array(an); q = A.reshape(-1, 3); A = (q + (ruido(q * [7, 7, 11], 4) * 0.010)[:, None] * norma(q * [1, 1, 0] + 1e-6)).reshape(A.shape); ps = [(par(loft(A)), pa)]
    ps += [(par(loft([[[r * math.cos(a), -0.110 + r * 0.92 * math.sin(a), z - 0.018 * math.sin(a)] for a in np.arange(28) * TAU / 28] for r, z in ((0.090, 1.090), (0.078, 1.125), (0.080, 1.150))])), br)]                                     # colarinho em pé, vazio
    ps += [(loft([[(x * w, -0.110 - d, z) for x in np.linspace(-1, 1, 7)] for w, d, z in ((0.062, 0.078, 1.095), (0.080, 0.098, 1.03), (0.066, 0.092, 0.93), (0.030, 0.090, 0.80))], False), br)] + [(girar(alm((s * 0.036, -0.200, 1.098), (0.070, 0.016, 0.044), 0.012, 0.006), Y, s * 8, (0, 0, 1.098)), "liso|f4f0e6|0.5|0|0") for s in (-1, 1)] + [(esfera((0, -0.206, 1.098), (0.013, 0.010, 0.014), 10, 7), "liso|f4f0e6|0.5|0|0")] + [(esfera((0, -0.214 + 0.02 * k, 1.03 - 0.075 * k), 0.006, 8, 6), OURO) for k in range(3)]
    for s in (-1, 1): ps.append((par(loft([[(s * (0.066 + 0.0), -0.196, 1.09), (s * 0.128, -0.176, 1.085)], [(s * 0.082, -0.213, 1.02), (s * 0.150, -0.185, 1.00)], [(s * 0.066, -0.208, 0.92), (s * 0.110, -0.190, 0.90)], [(s * 0.028, -0.200, 0.79), (s * 0.034, -0.196, 0.78)]], False)), "liso|0c0b0e|0.22|0|0"))      # lapela de cetim
    ps += [(tubo([(0.20, -0.095, 1.03), (0.265, -0.13, 0.90), (0.285, -0.20, 0.79), (0.275, -0.34, 0.800), (0.262, -0.46, 0.815)], [0.070, 0.064, 0.060, 0.051, 0.044], 16, 6, achata=0.9), pa), (tubo([(0.262, -0.455, 0.815), (0.260, -0.485, 0.816)], 0.036, 14, 0), br)]
    ps += [(tubo([(-0.20, -0.095, 1.03), (-0.262, -0.09, 0.88), (-0.255, -0.11, 0.73), (-0.175, -0.22, 0.680), (-0.120, -0.285, 0.672)], [0.070, 0.064, 0.060, 0.051, 0.044], 16, 6, achata=0.9), pa), (tubo([(-0.124, -0.280, 0.672), (-0.105, -0.302, 0.671)], 0.036, 14, 0), br)]
    v = [(girar(vf, Z, -38), m) for vf, m in luva(1)]; ps += [((np.asarray(a[0]) + [-0.092, -0.318, 0.668], a[1]), m) for a, m in v]
    for s in (-1, 1): ps += [(tubo([(s * 0.095, 0.06, 0.60), (s * 0.110, -0.12, 0.605), (s * 0.120, -0.34, 0.600), (s * 0.122, -0.425, 0.545), (s * 0.120, -0.440, 0.34), (s * 0.118, -0.450, 0.10)], [0.092, 0.084, 0.072, 0.066, 0.055, 0.052], 16, 6), ca), (alm((s * 0.120, -0.515, 0.045), (0.088, 0.250, 0.075), 0.040, 0.032, 6, 5), "liso|0a090b|0.10|0.05|0"), (alm((s * 0.120, -0.510, 0.010), (0.092, 0.262, 0.020), 0.042, 0.006), PRETO)]
    for s in (-1, 1): ps.append((par(loft([[(s * x, 0.165 + 0.02 * math.sin(x * 40 + k) + 0.03 * k, 0.66 - 0.155 * k) for x in np.linspace(0.012, 0.150 - 0.016 * k, 8)] for k in range(5)], False)), pa))       # abas para trás do banco
    grava("f02_fraque", lotes(ps)); C1.cena_nova(); grava("f02_luva", lotes(luva(-1)))


def bar():
    C1.cena_nova(); W = 2.0; ps = [(bx((0, 0.02, 0.05), (W, 0.50, 0.10)), PRETO), (bx((0, 0.02, 0.57), (W, 0.54, 0.96)), NOGUEIRA), (alm((0, -0.03, 1.085), (W, 0.74, 0.06), 0.004, 0.024, 3, 5), NOG2), (bx((0, -0.255, 1.030), (W, 0.02, 0.05)), OURO), (tubo([(-W / 2, -0.42, 0.20), (W / 2, -0.42, 0.20)], 0.024, 10, 0), OURO)] + [(tubo([(x, -0.42, 0.20), (x, -0.30, 0.14), (x, -0.22, 0.13)], 0.012, 8, 3), OURO) for x in (-0.6, 0.6)]
    ps += [(alm((-W / 2 + 0.2 + 0.4 * i, -0.262, 0.60), (0.385, 0.07, 0.76), 0.03, 0.032, 5, 5), VINHO) for i in range(5)] + [(esfera((-W / 2 + 0.4 * i, -0.285, z), 0.010, 8, 6), OURO) for i in range(1, 5) for z in np.linspace(0.27, 0.93, 6)]; grava("f02_balcao_bar", lotes(ps))
    C1.cena_nova(); g = np.random.default_rng(33); H = 2.6; ps = [(bx((0, 0.02, 0.46), (W, 0.40, 0.92)), NOGUEIRA), (alm((0, 0, 0.94), (W, 0.46, 0.04), 0.004, 0.012, 3), NOG2), (bx((0, 0.205, 1.72), (W, 0.02, 1.50)), "liso|77848a|0.05|0.92|0"), (alm((0, 0.04, H - 0.05), (W, 0.42, 0.16), 0.006, 0.03, 3, 5), NOGUEIRA), (bx((0, 0.02, H - 0.145), (W - 0.12, 0.16, 0.014)), "liso|ffd9a0|0.5|0|2.0")]
    ps += [(bx((s * (W / 2 - 0.03), 0.05, 1.74), (0.06, 0.32, 1.56)), NOGUEIRA) for s in (-1, 1)] + [(alm((-W / 4 + i * W / 2, -0.186, 0.47), (W / 2 - 0.10, 0.016, 0.74), 0.012, 0.007), NOG2) for i in (0, 1)]; pal = ["6a3a14", "2f5a34", "a86a1e", "d8d2c0", "7a1f1c", "3a4a5a", "c9a23c", "1e2a20"]
    for z in (0.96, 1.42, 1.86):
        if z > 1: ps.append((bx((0, 0.07, z - 0.010), (W - 0.12, 0.24, 0.016)), "liso|b8c8c8|0.06|0.1|0.05"))
        for y in (0.13, 0.02):
            x = -W / 2 + 0.13
            while x < W / 2 - 0.12:
                r = g.uniform(0.030, 0.046); h = g.uniform(0.24, 0.34); om = g.uniform(0.52, 0.70); c = pal[g.integers(0, 8)]; p = (x, y + g.uniform(-0.01, 0.01), z)
                if g.random() > 0.10: ps += [(torno([(0, 0), (r, 0.0), (r, h * om), (r * 0.40, h * (om + 0.16)), (r * 0.34, h * 0.94), (r * 0.42, h * 0.95), (r * 0.42, h), (0, h)], p, 10), "liso|%s|0.08|0.05|0" % c), (torno([(r + 0.001, h * 0.14), (r + 0.001, h * om * 0.80)], p, 10), "liso|%s|0.7|0|0" % ("efe6cc", "e8d8a8", "f4f1e6")[g.integers(0, 3)])]
                x += r * 2 + g.uniform(0.012, 0.035)
    grava("f02_estante_bar", lotes(ps))
    C1.cena_nova(); ps = [(alm((0, 0, 0.745), (0.37, 0.37, 0.085), 0.18, 0.036, 9, 5), VINHO), aro(0.186, 0.712, 0.010, OURO, 32), (tubo([(0, 0, 0.03), (0, 0, 0.70)], 0.024, 12, 0), OURO), (torno([(0, 0), (0.205, 0), (0.200, 0.014), (0.050, 0.040), (0, 0.042)], n=28), OURO), aro(0.165, 0.27, 0.010, OURO, 32)] + [(tubo([(0, 0, 0.27), (0.165 * math.cos(a), 0.165 * math.sin(a), 0.27)], 0.008, 6, 0), OURO) for a in np.arange(4) * TAU / 4]; grava("f02_banqueta", lotes(ps))
    C1.cena_nova(); ps = [(torno([(0, 0.715), (0.375, 0.715), (0.390, 0.728), (0.375, 0.745), (0, 0.745)], n=40), NOG2), aro(0.388, 0.728, 0.008, OURO, 40), (torno([(0, 0), (0.24, 0), (0.23, 0.02), (0.06, 0.06), (0.035, 0.10), (0.03, 0.60), (0.08, 0.70), (0.16, 0.715)], n=24), NOG2), (torno([(0, 0.745), (0.055, 0.745), (0.050, 0.758), (0.014, 0.775), (0.010, 0.90), (0, 0.90)], n=16), OURO), (par(loft([[np.array([r * math.cos(a), r * math.sin(a), z]) for a in np.arange(22) * TAU / 22] for r, z in ((0.090, 0.88), (0.052, 1.00))])), "liso|e8623a|0.8|0|1.5"), (torno([(0, 0.747), (0.045, 0.747), (0.050, 0.765), (0.044, 0.765), (0.038, 0.752), (0, 0.752)], (0.19, 0.12, 0), 18), "liso|2b2a2c|0.15|0|0")]
    for x, y in ((-0.20, -0.12), (0.16, -0.20)): ps += [(torno([(0, 0.746), (0.030, 0.746), (0.034, 0.835), (0.031, 0.835), (0.028, 0.755), (0, 0.755)], (x, y, 0), 16), VIDRO_), (torno([(0, 0.752), (0.0285, 0.752), (0.030, 0.785), (0, 0.785)], (x, y, 0), 14), "liso|a8641c|0.08|0|0.05")]
    grava("f02_mesa_bar", lotes(ps))
    C1.cena_nova(); an = [[[k * math.cos(a), k * math.sin(a) + 0.02, z - 0.10 * (1 - math.sin(max(0, min(PI, a)))) * (z > 0.5)] for a in np.linspace(math.radians(-14), math.radians(194), 24)] + [[(k - 0.085) * math.cos(a), (k - 0.085) * math.sin(a) + 0.02, z - 0.10 * (1 - math.sin(max(0, min(PI, a)))) * (z > 0.5)] for a in np.linspace(math.radians(194), math.radians(-14), 24)] for k, z in ((0.315, 0.16), (0.335, 0.30), (0.350, 0.52), (0.358, 0.70), (0.345, 0.765), (0.318, 0.785))]
    ps = [(loft(an, True, (True, True)), VELUDO_V), (alm((0, -0.03, 0.385), (0.52, 0.54, 0.15), 0.20, 0.05, 8, 5), VELUDO_V), (alm((0, -0.02, 0.24), (0.52, 0.54, 0.15), 0.18, 0.02, 8), VELUDO_V)] + [(tubo([(sx * 0.21, sy * 0.21, 0.18), (sx * 0.24, sy * 0.24, 0.0)], [0.022, 0.012], 8, 0), OURO) for sx in (-1, 1) for sy in (-1, 1)]; grava("f02_poltrona_bar", lotes(ps))


# ------------------------------------------------------------------ restaurante
def cenoura(p, a, l=0.17, tomba=0.0):
    c = tubo([(0, 0, 0), (l * 0.4, 0, 0.004), (l, 0, 0)], [0.017, 0.013, 0.003], 9, 4); fo = [tubo([(0, 0, 0), (-0.03, s * 0.010, 0.012), (-0.055, s * 0.020, 0.006)], 0.0025, 5, 3) for s in (-1, 0, 1)]
    return [((girar(c, Z, a)[0] + p, c[1]), "liso|e8a02a|0.25|0.65|0"), ((girar(une(*fo), Z, a)[0] + p, une(*fo)[1]), "liso|8a9a4a|0.5|0.3|0")]


def mesa_posta():
    C1.cena_nova(); R, H = 0.72, 0.76; n = 96; t = np.arange(n) * TAU / n; an = [[[r * math.cos(a), r * math.sin(a), H] for a in t] for r in (0.02, R - 0.02)]
    for k, z in ((0.0, H - 0.008), (0.12, H - 0.06), (0.45, H - 0.34), (1.0, 0.03)): an.append([[(R + 0.010 + k * (0.075 + 0.060 * math.sin(a * 11 + 0.6 * math.sin(a * 3)))) * math.cos(a), (R + 0.010 + k * (0.075 + 0.060 * math.sin(a * 11 + 0.6 * math.sin(a * 3)))) * math.sin(a), z] for a in t])
    ps = [(loft([x[::-1] for x in an]), LINHO)]; prata = "liso|c9ccd0|0.22|0.85|0"
    for i in range(4):
        q = []; c = np.array([0, -0.46, H]); q += [(torno([(0, 0.002), (0.070, 0.002), (0.128, 0.016), (0.130, 0.019), (0.070, 0.008), (0, 0.007)], c, 30), "liso|f6f2e8|0.12|0|0"), aro_em(c + [0, 0, 0.0185], 0.127, 0.0016, OURO)] + cenoura(c + [-0.055, 0.02, 0.022], -18)
        for x, w in ((-0.165, 0.016), (-0.190, 0.014), (0.165, 0.016)): q.append((alm((x, -0.46, H + 0.004), (w * 0.55, 0.19, 0.004), 0.003, 0.0015), prata)); q.append((alm((x, -0.40, H + 0.0045), (w, 0.055, 0.005), 0.006, 0.002), prata))
        q += [(torno([(0, 0), (0.030, 0.001), (0.004, 0.008), (0.004, 0.075), (0.026, 0.095), (0.036, 0.130), (0.031, 0.165), (0.029, 0.165), (0.032, 0.130), (0.020, 0.10), (0, 0.095)], (0.15, -0.30, H), 16), VIDRO_), (loft([[(-0.22 + 0.045 * r * math.cos(a), -0.27 + 0.045 * r * math.sin(a), H + z) for a in np.arange(10) * TAU / 10] for r, z in ((1, 0), (0.6, 0.07), (0.06, 0.145))], True, (False, True)), "uvn|rough_linen|0.3|8a2a34|1|0")]
        ps += [(girar(vf, Z, 90 * i), m) for vf, m in q]
    ps += [(torno([(0, H), (0.055, H), (0.050, H + 0.012), (0.014, H + 0.03), (0.012, H + 0.10), (0.028, H + 0.115), (0.012, H + 0.12)], n=18), OURO), (torno([(0.011, H + 0.115), (0.011, H + 0.27), (0, H + 0.27)], n=10), "liso|f6ecd4|0.6|0|0.3"), (torno([(0.003, H + 0.268), (0.0085, H + 0.290), (0.006, H + 0.312), (0, H + 0.335)], n=8), VELA)]; grava("f02_mesa_posta", lotes(ps))


def aro_em(c, R, r, m, n=30): c = np.array(c); return (tubo([c + [R * math.cos(a), R * math.sin(a), 0] for a in np.arange(n) * TAU / n], r, 5, 1, True), m)


def cadeira_rest():
    C1.cena_nova(); ps = [(alm((0, 0, 0.455), (0.44, 0.43, 0.07), 0.07, 0.03, 6, 5), VINHO), (alm((0, 0, 0.415), (0.455, 0.445, 0.035), 0.06, 0.01), OURO)]; el = lambda rx, rz: [(rx * math.cos(a), 0.215 + 0.03 * math.cos(a) ** 2 * -1, 0.80 + rz * math.sin(a)) for a in np.arange(30) * TAU / 30]
    ps += [(tubo(el(0.200, 0.225), 0.015, 8, 1, True), OURO), (loft([[(k * x, y - 0.018 * (1 - k * k) , 0.80 + (z - 0.80) * k) for x, y, z in el(0.186, 0.211)] for k in (1.0, 0.86, 0.5, 0.05)], True, (False, True)), VINHO), (loft([[(k * x, y + 0.010, 0.80 + (z - 0.80) * k) for x, y, z in el(0.186, 0.211)][::-1] for k in (1.0, 0.05)], True, (False, True)), VINHO), (esfera((0, 0.20, 1.035), (0.045, 0.018, 0.022), 12, 7), OURO)]
    ps += [(tubo([(s * 0.12, 0.20, 0.42), (s * 0.11, 0.212, 0.60)], 0.012, 8, 0), OURO) for s in (-1, 1)] + [(tubo([(sx * 0.18, sy * 0.175, 0.41), (sx * 0.19, sy * 0.185, 0.22), (sx * 0.185, sy * 0.21, 0.0)], [0.022, 0.016, 0.010], 8, 3), OURO) for sx in (-1, 1) for sy in (-1, 1)]; grava("f02_cadeira_rest", lotes(ps))


def aparador():
    C1.cena_nova(); W, D, H = 2.4, 0.86, 0.92; n = 130; u = np.linspace(0, 1, n, endpoint=False); per = []
    for p in u: s = p * 2 * (W + D); per.append((-W / 2 + s, -D / 2, 0, -1) if s < W else (W / 2, -D / 2 + s - W, 1, 0) if s < W + D else (W / 2 - (s - W - D), D / 2, 0, 1) if s < 2 * W + D else (-W / 2, D / 2 - (s - 2 * W - D), -1, 0))
    an = [[(x, y, H) for x, y, a, b in per]] + [[(x + a * k * (0.03 + 0.022 * math.sin(i * 0.95)), y + b * k * (0.03 + 0.022 * math.sin(i * 0.95)), z) for i, (x, y, a, b) in enumerate(per)] for k, z in ((0.3, H - 0.03), (1, 0.02))]; ps = [(loft(an), LINHO), (bx((0, 0, H - 0.002), (W, D, 0.006)), LINHO)]; pr = "liso|c9ccd0|0.18|0.88|0"; g = np.random.default_rng(3)
    for i in range(3):
        c = np.array([-0.78 + 0.78 * i, 0, H + 0.003]); ps.append((torno([(0, 0), (0.23, 0.0), (0.31, 0.020), (0.325, 0.022), (0.32, 0.028), (0.23, 0.008), (0, 0.008)], c, 40), pr))
        if i == 1: ps += [(torno([(0.27, 0.022), (0.272, 0.05), (0.25, 0.14), (0.16, 0.225), (0.04, 0.262), (0, 0.265)], c, 36), pr), (torno([(0.012, 0.26), (0.010, 0.285), (0.026, 0.305), (0, 0.325)], c, 14), OURO)]
        else:
            for k in range(22): a = g.uniform(0, 360); r = 0.17 * math.sqrt(g.random()) * (1 - 0.028 * k); ps += cenoura(c + [r * math.cos(k * 2.4), r * math.sin(k * 2.4), 0.026 + 0.0065 * k], a, 0.16)
    grava("f02_aparador", lotes(ps))


# ------------------------------------------------------------------ quartos, corredor e rouparia
def miudos():
    cama("f02_cama_hotel", 1.70, "6e2630", "efe6d2", "f8f4ea")
    C1.cena_nova(); ps = [(alm((0, 0, 0.62), (0.98, 0.50, 0.05), 0.03, 0.015), "liso|8a8f94|0.4|0.3|0"), (alm((0, 0, 1.06), (0.98, 0.50, 0.03), 0.03, 0.010), "liso|8a8f94|0.4|0.3|0"), (alm((0, 0, 0.20), (0.98, 0.50, 0.04), 0.03, 0.012), "liso|8a8f94|0.4|0.3|0")] + [(tubo([(sx * 0.47, sy * 0.23, 0.10), (sx * 0.47, sy * 0.23, 1.10)], 0.013, 8, 0), ACO) for sx in (-1, 1) for sy in (-1, 1)] + [(tubo([(0.50, -0.20, 0.98), (0.62, -0.20, 1.02), (0.62, 0.20, 1.02), (0.50, 0.20, 0.98)], 0.013, 8, 4), ACO)]
    ps += [(girar(torno([(0, -0.015), (0.085, -0.015), (0.090, 0), (0.085, 0.015), (0, 0.015)], n=18), X, 90), PRETO) for _ in range(4)]
    for k, (sx, sy) in enumerate(((-1, -1), (-1, 1), (1, -1), (1, 1))): v, f = ps[-4 + k][0]; ps[-4 + k] = ((v + [sx * 0.42, sy * 0.24, 0.09], f), PRETO)
    for x, z, n, c in ((-0.32, 0.645, 6, "f4f0e6"), (-0.02, 0.645, 5, "f4f0e6"), (0.29, 0.645, 6, "e2c9c4"), (-0.24, 0.22, 5, "f4f0e6"), (0.22, 0.22, 6, "efe6d2")): ps += [(alm((x, 0.0, z + 0.027 + 0.055 * i), (0.27 if z > 0.5 else 0.40, 0.40, 0.052), 0.024, 0.024, 5, 5), "uvn|terry_cloth|0.35|%s|1|0" % c) for i in range(n)]
    ps += [(torno([(0, 1.075), (0.033, 1.075), (0.033, 1.20), (0.012, 1.235), (0.012, 1.26), (0, 1.26)], (-0.38 + 0.10 * i, 0.10, 0), 12), "liso|%s|0.3|0|0" % c) for i, c in enumerate(("3f78a8", "d8a233", "f2efe6", "5a9457"))] + [(alm((0.16 + 0.10 * i, 0.02, 1.10), (0.075, 0.055, 0.035), 0.01, 0.01), "liso|f3e6cf|0.5|0|0") for i in range(3)] + [(tubo([(-0.52, 0, 1.0), (-0.70, 0, 0.92), (-0.71, 0, 0.42), (-0.52, 0, 0.36)], [0.17, 0.20, 0.19, 0.12], 16, 5, achata=0.55), "uvn|rough_linen|0.5|c9b88e|1|0")]; grava("f02_carrinho_limpeza", lotes(ps))
    C1.cena_nova(); pr = "liso|c9ccd0|0.2|0.85|0"; ps = [(alm((0, 0, 0.012), (0.52, 0.36, 0.014), 0.05, 0.004), pr), (tubo([(0.26 * a, 0.18 * b, 0.020) for a, b in ((-0.9, -1), (0.9, -1), (1, -0.9), (1, 0.9), (0.9, 1), (-0.9, 1), (-1, 0.9), (-1, -0.9))], 0.006, 6, 2, True), pr), (torno([(0.125, 0.020), (0.126, 0.035), (0.11, 0.09), (0.06, 0.125), (0, 0.135)], (-0.10, 0, 0), 28), pr), (torno([(0.008, 0.132), (0.007, 0.148), (0.016, 0.160), (0, 0.172)], (-0.10, 0, 0), 12), OURO), (torno([(0, 0.020), (0.026, 0.020), (0.030, 0.10), (0.027, 0.10), (0.023, 0.026), (0, 0.026)], (0.14, 0.08, 0), 16), VIDRO_), (girar(alm((0.15, -0.09, 0.030), (0.15, 0.10, 0.020), 0.01, 0.009), Z, 14, (0.15, -0.09, 0)), "uvn|rough_linen|0.3|f6f1e4|1|0")]; grava("f02_bandeja_servico", lotes(ps))
    C1.cena_nova(); ps = [(alm((0, 0, 0.735), (0.86, 0.36, 0.035), 0.12, 0.012), NOGUEIRA), (alm((0, 0.02, 0.665), (0.76, 0.30, 0.105), 0.08, 0.008), NOGUEIRA), (alm((0, -0.133, 0.665), (0.34, 0.010, 0.075), 0.008, 0.004), NOG2), (esfera((0, -0.146, 0.665), 0.012, 10, 7), OURO)] + [(tubo([(sx * 0.33, sy * 0.10 + 0.02, 0.64), (sx * 0.37, sy * 0.12 + 0.02, 0.38), (sx * 0.33, sy * 0.10 + 0.02, 0.14), (sx * 0.37, sy * 0.13 + 0.02, 0.0)], [0.026, 0.018, 0.013, 0.016], 8, 5), NOGUEIRA) for sx in (-1, 1) for sy in (-1, 1)]; grava("f02_console", lotes(ps))      # aparador de corredor
    C1.cena_nova(); c = "liso|7a1c24|0.16|0|0"; ps = [(loft([[(sx * w, sy * d - 0.012, z) for sx, sy in ((-1, -1), (-0.6, -1.08), (0.6, -1.08), (1, -1), (1, 1), (0.6, 1.05), (-0.6, 1.05), (-1, 1))] for w, d, z in ((0.110, 0.095, 0.0), (0.112, 0.096, 0.02), (0.098, 0.080, 0.05), (0.070, 0.052, 0.085))], True, (True, True)), c), (girar(torno([(0, 0), (0.050, 0), (0.050, 0.006), (0, 0.008)], (0, 0, 0), 24), X, 32), "liso|efe6d0|0.35|0|0")]; v, f = ps[-1][0]; ps[-1] = ((v + [0, -0.062, 0.052], f), "liso|efe6d0|0.35|0|0")
    for i in range(10): a = math.radians(40 + 30 * i); v, f = girar(torno([(0, 0.0075), (0.0065, 0.0075), (0.0065, 0.0088), (0, 0.0088)], (0.037 * math.cos(a), 0.037 * math.sin(a), 0), 8), X, 32); ps.append(((v + [0, -0.062, 0.052], f), PRETO))
    ps += [(bx((s * 0.045, 0.0, 0.100), (0.016, 0.040, 0.030)), c) for s in (-1, 1)] + [(tubo([(-0.105, 0.0, 0.128), (-0.05, 0, 0.142), (0.05, 0, 0.142), (0.105, 0.0, 0.128)], 0.013, 10, 5), c)] + [(torno([(0, 0), (0.030, 0.004), (0.030, 0.020), (0.012, 0.040), (0, 0.040)], (s * 0.108, 0, 0.098), 16), c) for s in (-1, 1)] + [(tubo([(-0.11, 0.0, 0.105)] + [(-0.13 - 0.012 * math.cos(k * 1.6), 0.02 + 0.004 * k, 0.05 + 0.012 * math.sin(k * 1.6) - 0.001 * k) for k in range(18)] + [(-0.10, 0.09, 0.012)], 0.0032, 5, 3), PRETO)]; grava("f02_telefone", lotes(ps))
    C1.cena_nova(); ps = []; g = np.random.default_rng(5); z = 0.0
    for k in range(6): pts = [(0.03 * math.sin(k * 2 + t * 3), 0.03 * math.cos(k * 1.7 + t * 2), z - 0.78 * t) for t in np.linspace(0, 1, 6)]; ps.append((tubo(pts, [0.045, 0.060, 0.072, 0.066, 0.058, 0.045], 14, 5), "uvn|rough_linen|0.5|%s|1|0" % ("f4f0e6", "efe6d2", "e6d3cd")[k % 3])); z -= 0.78; ps += [(esfera((pts[-1][0], pts[-1][1], z), (0.090, 0.075, 0.075), 16, 10), "uvn|rough_linen|0.5|f4f0e6|1|0")] + [(tubo([(pts[-1][0], pts[-1][1], z), (0.10 * s, 0.05, z - 0.05), (0.15 * s, 0.06, z - 0.17)], [0.040, 0.034, 0.012], 10, 4, achata=0.5), "uvn|rough_linen|0.5|f4f0e6|1|0") for s in (-1, 1)]
    grava("f02_corda_lencol", lotes(ps))
    C1.cena_nova(); W, H, D = 1.6, 2.15, 0.52; g = np.random.default_rng(8); ps = [(bx((s * (W / 2 - 0.02), 0, H / 2), (0.04, D, H)), "uv|plywood|1.1|dcc7a0|1|0") for s in (-1, 1)] + [(bx((0, D / 2 - 0.01, H / 2), (W, 0.02, H)), "uv|plywood|1.1|cdb58a|1|0")] + [(bx((0, 0, z), (W - 0.06, D, 0.032)), "uv|plywood|1.1|dcc7a0|1|0") for z in (0.08, 0.50, 0.92, 1.34, 1.76, 2.13)]
    for z in (0.10, 0.52, 0.94, 1.36, 1.78):
        for i in range(4):
            n = int(g.integers(2, 6)); c = ("f4f0e6", "f4f0e6", "efe6d2", "e2c9c4", "c9d6cf")[g.integers(0, 5)]
            for k in range(n): ps.append((alm((-W / 2 + 0.215 + 0.39 * i + g.uniform(-0.008, 0.008), -0.01, z + 0.030 + 0.056 * k), (0.345, 0.44, 0.054), 0.026, 0.025, 4, 4), "uvn|terry_cloth|0.35|%s|1|0" % c))
    grava("f02_prat_toalha", lotes(ps))
    C1.cena_nova(); W, D, H = 1.05, 0.66, 0.78; ps = [(tubo([(sx * W / 2, sy * D / 2, H) for sx, sy in ((-1, -1), (1, -1), (1, 1), (-1, 1))], 0.016, 8, 1, True), ACO), (par(loft([[(x * k, y * k, z) for x, y in rr(W - 0.03, D - 0.03, 0.06)] for k, z in ((0.88, 0.17), (0.96, 0.40), (1.0, H))], True, (True, False))), "uvn|rough_linen|0.5|b8a888|1|0")]; q = np.linspace(-1, 1, 26); GX, GY = np.meshgrid(q, q); P = np.stack([GX * 2.2, GY * 2.0, 0 * GX], -1).reshape(-1, 3); zz = 0.60 + 0.26 * (1 - np.abs(GX) ** 2.5) * (1 - np.abs(GY) ** 2.5) + 0.09 * fbm(P, 4).reshape(26, 26); ps.append(((np.stack([GX * 0.48, GY * 0.29, zz], -1).reshape(-1, 3), [[i * 26 + j, i * 26 + j + 1, (i + 1) * 26 + j + 1, (i + 1) * 26 + j] for i in range(25) for j in range(25)]), LINHO))
    ps += [(tubo([(sx * W * 0.46, sy * D * 0.46, H), (sx * W * 0.44, sy * D * 0.44, 0.13)], 0.014, 8, 0), ACO) for sx in (-1, 1) for sy in (-1, 1)] + [(esfera((sx * W * 0.44, sy * D * 0.44, 0.055), (0.052, 0.024, 0.055), 14, 9), PRETO) for sx in (-1, 1) for sy in (-1, 1)]; grava("f02_cesto_roupa", lotes(ps))


# ------------------------------------------------------------------ biblioteca
def biblioteca():
    C1.cena_nova(); g = np.random.default_rng(100); W, D, H = 1.2, 0.36, 2.95; zs = [0.14, 0.56, 0.95, 1.34, 1.73, 2.12, 2.51]; br = ["f4efe2", "ece5d3", "f8f5ec", "e6ddc8"]      # todos os livros em branco
    ps = [(bx((0, D / 2 - 0.010, H / 2), (W, 0.02, H)), NOG2), (bx((0, 0.01, 0.07), (W, D - 0.04, 0.14)), NOGUEIRA), (alm((0, -0.02, H - 0.05), (W, D + 0.06, 0.12), 0.004, 0.03, 3, 5), NOGUEIRA), (bx((0, 0, H - 0.15), (W, D, 0.10)), NOGUEIRA)] + [(bx((s * (W / 2 - 0.025), 0, H / 2), (0.05, D, H)), NOGUEIRA) for s in (-1, 1)] + [(bx((s * (W / 2 - 0.025), -D / 2 - 0.006, 1.45), (0.034, 0.012, 2.5)), NOG2) for s in (-1, 1)] + [(bx((0, 0, z), (W - 0.08, D, 0.026)), NOGUEIRA) for z in zs]
    for z in zs[:6]:
        x = -W / 2 + 0.06
        while x < W / 2 - 0.09:
            if g.random() < 0.05: x += g.uniform(0.04, 0.10); continue
            w = g.uniform(0.026, 0.058); h = g.uniform(0.25, 0.335); d = g.uniform(0.18, 0.23); t = g.uniform(5, 12) if g.random() < 0.06 else 0; b = (x, 0, z + 0.013); c = "liso|%s|0.7|0|0" % br[g.integers(0, 4)]; ps.append((girar(alm((x + w / 2, -D / 2 + 0.045 + d / 2, z + 0.013 + h / 2), (w * 0.94, d, h), 0.006, 0.003, 2, 2), Y, t, b), c)); x += w + (h * math.sin(math.radians(t)) if t else 0)
    grava("f02_estante_alta", lotes(ps))
    C1.cena_nova(); L, D = 3.4, 1.25; ps = [(alm((0, 0, 0.755), (L, D, 0.055), 0.02, 0.015), NOGUEIRA), (alm((0, 0, 0.784), (L - 0.36, D - 0.36, 0.006), 0.02, 0.002), "liso|2f4a3a|0.55|0|0"), (bx((0, 0, 0.67), (L - 0.30, D - 0.26, 0.11)), NOG2)] + [(torno([(0, 0), (0.055, 0.0), (0.060, 0.05), (0.030, 0.10), (0.058, 0.24), (0.066, 0.36), (0.036, 0.52), (0.060, 0.60), (0.060, 0.73), (0, 0.73)], (sx * (L / 2 - 0.22), sy * (D / 2 - 0.18), 0), 18), NOGUEIRA) for sx in (-1, 1) for sy in (-1, 1)] + [(tubo([(-L / 2 + 0.22, 0, 0.16), (L / 2 - 0.22, 0, 0.16)], 0.026, 10, 0), NOGUEIRA)] + [(tubo([(s * (L / 2 - 0.22), -D / 2 + 0.18, 0.16), (s * (L / 2 - 0.22), D / 2 - 0.18, 0.16)], 0.026, 10, 0), NOGUEIRA) for s in (-1, 1)]; grava("f02_mesa_leitura", lotes(ps))
    C1.cena_nova(); an = [[(x, -0.055 + r * math.cos(a), 0.335 + r * 0.75 * math.sin(a)) for a in np.linspace(math.radians(-12), math.radians(192), 16)] for x, r in ((-0.150, 0.066), (-0.135, 0.080), (0.135, 0.080), (0.150, 0.066))]; ps = [(torno([(0, 0), (0.085, 0), (0.090, 0.012), (0.060, 0.030), (0.016, 0.045), (0.012, 0.18), (0.022, 0.20), (0.011, 0.22), (0.010, 0.33), (0, 0.33)], n=24), OURO), (par(loft(an, False)), "liso|2f8a5a|0.12|0|1.1"), (tubo([(0, 0, 0.32), (0, -0.02, 0.385), (0, -0.055, 0.398)], 0.008, 8, 4), OURO), (alm((0, -0.055, 0.345), (0.20, 0.035, 0.018), 0.01, 0.006), "liso|fff0cc|0.5|0|2.6"), (tubo([(0.06, -0.055, 0.32), (0.06, -0.055, 0.24)], 0.0015, 4, 0), OURO), (esfera((0.06, -0.055, 0.236), 0.006, 8, 6), OURO)]; grava("f02_lampada_banco", lotes(ps))
    C1.cena_nova(); ps = [(tubo([(s * 0.23, -0.62, 0.06), (s * 0.21, 0.0, 2.80)], 0.022, 8, 0), NOGUEIRA) for s in (-1, 1)] + [(girar(alm((0, -0.62 + 0.62 * (z - 0.06) / 2.74, z), (0.44, 0.10, 0.026), 0.008, 0.006), X, 0), NOGUEIRA) for z in np.arange(0.30, 2.75, 0.272)] + [(tubo([(s * 0.21, 0.0, 2.72), (s * 0.21, 0.07, 2.78), (s * 0.21, 0.09, 2.70)], 0.010, 8, 4), OURO) for s in (-1, 1)] + [(girar(torno([(0, -0.012), (0.050, -0.012), (0.050, 0.012), (0, 0.012)], n=16), Y, 90), OURO) for s in (-1, 1)]
    for k, s in enumerate((-1, 1)): v, f = ps[-2 + k][0]; ps[-2 + k] = ((v + [s * 0.23, -0.62, 0.05], f), OURO)
    grava("f02_escada_bib", lotes(ps))
    C1.cena_nova(); ps = [(esfera((0, 0, 0.98), 0.30, 40, 24), "liso|f2ecdc|0.45|0|0"), (girar(tubo([(0.325 * math.cos(a), 0, 0.98 + 0.325 * math.sin(a)) for a in np.linspace(-PI / 2, PI / 2, 26)], 0.010, 8, 0), Y, -23, (0, 0, 0.98)), OURO), (tubo(roda(0.36, 0.98, 44), 0.020, 8, 1, True), NOGUEIRA), (torno([(0, 0), (0.24, 0), (0.24, 0.03), (0.07, 0.07), (0.035, 0.14), (0.050, 0.34), (0.030, 0.54), (0.05, 0.62), (0, 0.63)], n=24), NOGUEIRA)] + [(tubo([(0, 0, 0.60), (0.22 * math.cos(a), 0.22 * math.sin(a), 0.70), (0.355 * math.cos(a), 0.355 * math.sin(a), 0.96)], 0.014, 8, 4), NOGUEIRA) for a in np.arange(4) * TAU / 4]; grava("f02_globo", lotes(ps))
    C1.cena_nova(); ps = []; z = 0
    for k in range(6): h = 0.030 + 0.008 * (k % 3); m = (0.17 + 0.01 * (k % 2), 0.24, h); a = (-1) ** k * (4 + 5 * k % 13); ps += [(girar(alm((0, 0, z + h / 2), m, 0.006, 0.003, 2, 2), Z, a), "liso|%s|0.7|0|0" % br[k % 4]), (girar(bx((0.006, 0, z + h / 2), (m[0] + 0.002, m[1] - 0.012, h - 0.010)), Z, a), "liso|fbf8f0|0.9|0|0")]; z += h
    grava("f02_pilha_livro", lotes(ps))


# ------------------------------------------------------------------ telefonia
def telefonia():
    C1.cena_nova(); g = np.random.default_rng(100); te, cz, bg = "uvn|rough_linen|0.5|5f7a70|1|0", "liso|b9b6a8|0.5|0.1|0", "liso|d8d0ba|0.42|0|0"; W, D = 1.50, 0.90; ps = [(bx((0, D / 2 - 0.02, 0.70), (W, 0.04, 1.32)), te), (alm((0, D / 2 - 0.02, 1.375), (W + 0.02, 0.055, 0.03), 0.006, 0.006), cz)]
    for s in (-1, 1): ps += [(bx((s * (W / 2 - 0.02), 0.0, 0.70), (0.04, D, 1.32)), te), (alm((s * (W / 2 - 0.02), 0, 1.375), (0.055, D + 0.02, 0.03), 0.006, 0.006), cz)]
    ps += [(alm((0, 0.06, 0.735), (W - 0.08, D - 0.16, 0.030), 0.01, 0.010), "uv|laminate_floor_02|1.2|cdb68c|0.8|0"), (alm((0.40, 0.10, 0.36), (0.40, 0.60, 0.70), 0.012, 0.008), cz)] + [(bx((0.40, -0.205, z), (0.36, 0.012, 0.20)), bg) for z in (0.16, 0.38, 0.60)] + [(tubo([(0.34, -0.216, z), (0.46, -0.216, z)], 0.007, 6, 0), ACO) for z in (0.16, 0.38, 0.60)]
    ps += [(loft([[(-0.40 + sx * w, 0.10 + y, 0.752 + z) for sx, y, z in ((-1, -0.12, z0), (1, -0.12, z0), (1, 0.12, z0 + dz), (-1, 0.12, z0 + dz))] for w, z0, dz in ((0.125, 0.0, 0.0), (0.12, 0.030, 0.050))], True, (True, True)), bg)] + [(bx((-0.43 + 0.032 * (k % 3), 0.05 + 0.030 * (k // 3), 0.800 + 0.0065 * (k // 3)), (0.022, 0.020, 0.010)), "liso|efece0|0.5|0|0") for k in range(12)] + [(alm((-0.505, 0.10, 0.815), (0.050, 0.215, 0.034), 0.02, 0.014), bg), (esfera((-0.315, 0.17, 0.832), 0.009, 10, 7), "liso|ff5a34|0.3|0|3.0"), (tubo([(-0.505, -0.01, 0.80)] + [(-0.56 + 0.012 * math.cos(k * 1.7), -0.03 + 0.008 * k, 0.765 + 0.010 * math.sin(k * 1.7)) for k in range(16)] + [(-0.50, 0.17, 0.765)], 0.003, 5, 3), PRETO)]
    ps += [(tubo([(0.02 + 0.085 * math.cos(a), 0.20, 0.80 + 0.095 * math.sin(a)) for a in np.linspace(0.1, PI - 0.1, 12)], 0.006, 6, 0), PRETO)] + [(esfera((0.02 + s * 0.086, 0.20, 0.79), (0.018, 0.034, 0.034), 14, 9), PRETO) for s in (-1, 1)] + [(tubo([(-0.066, 0.19, 0.775), (-0.05, 0.12, 0.760), (0.0, 0.09, 0.765)], 0.004, 5, 4), PRETO), (esfera((0.0, 0.09, 0.765), 0.010, 8, 6), PRETO)]
    ps += [(girar(bx((0.12 + 0.012 * k, -0.08, 0.752 + 0.0025 * k), (0.21, 0.297, 0.002)), Z, -6 + 5 * k, (0.12, -0.08, 0)), "liso|f3eedd|0.9|0|0") for k in range(4)] + [(girar(bx((x, D / 2 - 0.043, z), (0.13, 0.003, 0.13)), Y, a, (x, 0, z)), "liso|%s|0.9|0|0" % c) for x, z, a, c in ((-0.52, 1.18, 4, "f2dc7a"), (-0.34, 1.21, -5, "f2dc7a"), (0.10, 1.12, 2, "f3eedd"), (0.28, 1.17, -3, "e8a0a0"))] + [(bx((0.55, 0.395, 1.12), (0.24, 0.006, 0.30)), "liso|f6f2e6|0.8|0|0"), (bx((0.55, 0.391, 1.235), (0.24, 0.004, 0.055)), "liso|a8322e|0.6|0|0")]
    ps += [(alm((0, D / 2 - 0.075, 1.31), (0.62, 0.07, 0.04), 0.01, 0.008), cz), (bx((0, D / 2 - 0.075, 1.288), (0.56, 0.045, 0.006)), "liso|f2ffe8|0.5|0|1.8")]      # luminária da baia
    cd = np.array([-0.05, -0.62, 0]); ps += [(alm(cd + [0, 0, 0.47], (0.46, 0.44, 0.07), 0.08, 0.03, 6, 5), "uvn|rough_linen|0.5|4a5a56|1|0"), (girar(alm(cd + [0, -0.22, 0.78], (0.42, 0.055, 0.36), 0.05, 0.025, 6, 5), X, 7, tuple(cd + [0, -0.22, 0.6])), "uvn|rough_linen|0.5|4a5a56|1|0"), (tubo([cd + [0, -0.10, 0.44], cd + [0, -0.27, 0.46], cd + [0, -0.26, 0.72]], 0.013, 8, 4), PRETO), (tubo([cd + [0, 0, 0.10], cd + [0, 0, 0.44]], 0.022, 10, 0), PRETO)] + [(tubo([cd + [0, 0, 0.10], cd + [0.25 * math.cos(a), 0.25 * math.sin(a), 0.065]], [0.020, 0.013], 6, 0), PRETO) for a in np.arange(5) * TAU / 5 + 0.3] + [(esfera(cd + [0.25 * math.cos(a), 0.25 * math.sin(a), 0.030], 0.030, 10, 6), PRETO) for a in np.arange(5) * TAU / 5 + 0.3]; grava("f02_baia", lotes(ps))
    C1.cena_nova(); W, H = 2.0, 1.95; g = np.random.default_rng(12); ps = [(bx((0, 0.22, H / 2), (W, 0.36, H)), NOGUEIRA), (alm((0, 0.20, H + 0.02), (W, 0.44, 0.07), 0.004, 0.02, 3, 4), NOG2), (bx((0, 0.036, 1.40), (W - 0.14, 0.012, 0.94)), "liso|15161a|0.4|0.1|0"), (alm((0, -0.16, 0.80), (W, 0.46, 0.055), 0.004, 0.015, 3), NOG2), (bx((0, -0.13, 0.70), (W - 0.06, 0.34, 0.14)), NOGUEIRA), (bx((0, 0.0, 0.32), (W - 0.12, 0.05, 0.62)), NOG2)]; jk, lz = [], []
    for j in range(9):
        for i in range(24): p = (-W / 2 + 0.13 + i * (W - 0.26) / 23, 0.029, 1.00 + j * 0.096); jk.append((torno([(0.010, 0), (0.0145, 0.003), (0.0145, 0.007), (0.007, 0.007), (0.007, 0.001)], (0, 0, 0), 7))); v, f = girar(jk[-1], X, 90); jk[-1] = (v + p, f); lz.append(bx((p[0], 0.029, p[2] + 0.036), (0.012, 0.006, 0.012))) if g.random() < 0.16 else None
    ps += [(une(*jk), OURO), (une(*lz), "liso|ffb03a|0.3|0|2.6")] + [(bx((0, 0.026, 1.055 + 0.288 * k), (W - 0.18, 0.004, 0.012)), "liso|e9e2cc|0.7|0|0") for k in range(3)]; cr = ["a8322e", "3a7a48", "c9a23c", "2f4a7a", "d8d0ba"]
    for i in range(16):
        x = -W / 2 + 0.16 + i * (W - 0.32) / 15; c = "liso|%s|0.55|0|0" % cr[i % 5]; ps += [(torno([(0, 0.825), (0.011, 0.825), (0.011, 0.875), (0.005, 0.880), (0.005, 0.905), (0, 0.908)], (x, -0.10, 0), 9), OURO)]
        if g.random() < 0.62: xj, zj = -W / 2 + 0.13 + g.integers(0, 24) * (W - 0.26) / 23, 1.00 + g.integers(0, 9) * 0.096; m = (x + xj) / 2; ps += [(tubo([(x, -0.10, 0.82), (x, -0.13, 0.90), (m, -0.20, 0.86 + 0.02 * (i % 4)), (xj, -0.12, zj - 0.10), (xj, 0.0, zj)], 0.0055, 6, 6), c), (girar(torno([(0, 0), (0.008, 0), (0.008, 0.045), (0, 0.045)], n=8), X, 90), c)]; v, f = ps[-1][0]; ps[-1] = ((v + [xj, 0.025, zj], f), c)
        ps.append((torno([(0, 0.827), (0.009, 0.827), (0.008, 0.834), (0, 0.836)], (x, -0.20, 0), 9), "liso|%s|0.3|0|%s" % (("ffd070", "2.4") if g.random() < 0.3 else ("8a8474", "0"))))
    ps += [(torno([(0, 0.0), (0.17, 0), (0.16, 0.02), (0.03, 0.05), (0.025, 0.46), (0.17, 0.50), (0.175, 0.53), (0, 0.545)], (x, -0.72, 0), 22), NOG2) for x in (-0.5, 0.5)]; grava("f02_central", lotes(ps))
    C1.cena_nova(); ps = [(alm((0, 0, 0.008), (0.235, 0.330, 0.010), 0.012, 0.003), "uv|dark_wood|0.4|8a6240|1|0"), (alm((0, 0.150, 0.020), (0.105, 0.030, 0.016), 0.006, 0.005), ACO), (tubo([(-0.03, 0.160, 0.026), (0, 0.176, 0.034), (0.03, 0.160, 0.026)], 0.004, 6, 4), ACO), (bx((0, -0.012, 0.0145), (0.210, 0.290, 0.003)), "liso|f3ecd6|0.9|0|0")] + [(bx((-0.078 if k % 3 == 0 else -0.02 if k % 3 == 1 else 0.055, 0.095 - 0.021 * (k // 3), 0.0163), (0.034 if k % 3 == 0 else 0.055 if k % 3 == 1 else 0.075, 0.0055, 0.0004)), "liso|3a3a40|0.9|0|0") for k in range(27)] + [(bx((0, 0.112, 0.0163), (0.13, 0.009, 0.0004)), "liso|a8322e|0.9|0|0"), (bx((0, -0.115, 0.0163), (0.185, 0.012, 0.0004)), "liso|e8c23a|0.8|0|0")]; grava("f02_ramal", lotes(ps))


# ------------------------------------------------------------------ cobertura
def cobertura():
    C1.cena_nova(); fe = "uv|rusty_metal_02|1.2|8a8078|0.8|0.4"; W, H = 2.6, 4.9; ps = [(bx((s * W / 2, 0, H / 2), (0.09, 0.09, H)), fe) for s in (-1, 1)] + [(bx((s * W / 2, 0.95, 1.25), (0.09, 0.09, 2.5)), fe) for s in (-1, 1)] + [(bx((0, 0, z), (W, 0.07, 0.07)), fe) for z in (0.55, 1.65, 2.75, 3.85, 4.86)]
    for k in range(4): z0, z1 = 0.55 + 1.1 * k, 1.65 + 1.1 * k; ps += [(tubo([(-W / 2, 0, z0), (W / 2, 0, z1)], 0.020, 6, 0), fe), (tubo([(W / 2, 0.02, z0), (-W / 2, 0.02, z1)], 0.020, 6, 0), fe)]
    for s in (-1, 1): ps += [(tubo([(s * W / 2, 0.95, 2.48), (s * W / 2, 0.02, 4.2)], 0.030, 6, 0), fe), (tubo([(s * W / 2, 0.95, 0.10), (s * W / 2, 0.0, 1.65)], 0.022, 6, 0), fe), (tubo([(s * W / 2, 0.0, 0.10), (s * W / 2, 0.95, 2.45)], 0.022, 6, 0), fe), (alm((s * W / 2, 0, 0.03), (0.30, 0.30, 0.06), 0.02, 0.008), fe), (alm((s * W / 2, 0.95, 0.03), (0.30, 0.30, 0.06), 0.02, 0.008), fe)]
    ps += [(bx((0, 0.48, 2.50), (W, 0.86, 0.025)), "uv|rusty_metal_02|0.6|6a625c|0.9|0.4")] + [(tubo([(-W / 2, 0.92, z), (W / 2, 0.92, z)], 0.016, 6, 0), fe) for z in (3.05, 3.55)] + [(tubo([(s * W / 2, 0.92, 2.5), (s * W / 2, 0.92, 3.56)], 0.018, 6, 0), fe) for s in (-1, 1)]; grava("f02_trelica", lotes(ps))
    C1.cena_nova(); R, H0, H1 = 1.45, 2.1, 4.7; n = 26; ps = [(girar(bx((0, -R + 0.03, (H0 + H1) / 2), (2 * PI * R / n * 0.96, 0.055, H1 - H0)), Z, 360 * i / n), "uv|weathered_planks|1.2|%s|1|0" % ("8a6a50", "7a5c44", "947456")[i % 3]) for i in range(n)] + [(tubo(roda(R + 0.012, z, 44), 0.016, 6, 1, True), PRETO) for z in np.linspace(H0 + 0.2, H1 - 0.2, 6)] + [(torno([(R + 0.16, H1 - 0.02), (R * 0.5, H1 + 0.55), (0.06, H1 + 0.98), (0, H1 + 1.0)], n=26), "uv|rusty_metal_02|1.2|6a6058|0.9|0.3"), (torno([(0, H0 - 0.02), (R - 0.03, H0 - 0.02)], n=30), PRETO)]
    ps += [(bx((sx * 0.95, sy * 0.95, H0 / 2), (0.13, 0.13, H0)), PRETO) for sx in (-1, 1) for sy in (-1, 1)] + [(bx((0, s * 0.95, H0 - 0.08), (2.3, 0.14, 0.14)), PRETO) for s in (-1, 1)] + [(bx((s * 0.95, 0, H0 - 0.22), (0.14, 2.3, 0.14)), PRETO) for s in (-1, 1)] + [(tubo([(-0.95, s * 0.95, 0.1), (0.95, s * 0.95, H0 - 0.2)], 0.022, 6, 0), PRETO) for s in (-1, 1)] + [(tubo([(0.25, 0, H0), (0.25, 0, 0.0)], 0.055, 10, 0), PRETO)] + [(tubo([(s * 0.2 , -R - 0.10, 0.0), (s * 0.2, -R - 0.10, H1 + 0.1)], 0.016, 6, 0), PRETO) for s in (-1, 1)] + [(tubo([(-0.2, -R - 0.10, z), (0.2, -R - 0.10, z)], 0.011, 6, 0), PRETO) for z in np.arange(0.3, H1, 0.32)]; grava("f02_caixa_dagua", lotes(ps))
    C1.cena_nova(); fe = "liso|2f3438|0.5|0.55|0"; L, D = 4.4, 1.5; ps = [(une(*[bx((0, -D / 2 + 0.03 + i * (D - 0.06) / 18, 0.0), (L, 0.012, 0.035)) for i in range(19)]), fe), (une(*[bx((-L / 2 + 0.05 + i * (L - 0.10) / 22, 0, -0.012), (0.010, D, 0.018)) for i in range(23)]), fe)] + [(bx((0, s * D / 2, -0.04), (L, 0.05, 0.14)), fe) for s in (-1, 1)]
    for s in (-1, 1): ps += [(tubo([(-L / 2, s * D / 2, z), (L / 2, s * D / 2, z)], 0.019 if z > 1 else 0.012, 8, 0), fe) for z in (0.36, 0.72, 1.06)] + [(tubo([(x, s * D / 2, 0), (x, s * D / 2, 1.06)], 0.015, 6, 0), fe) for x in np.linspace(-L / 2, L / 2, 6)]
    grava("f02_passarela", lotes(ps))                                       # comprimento em X
    C1.cena_nova(); L, A, D = 3.0, 2.8, 0.95; n = 14; ps = [(bx((-L / 2 + (i + 0.5) * L / n, 0, -A * (i + 1) / n), (L / n + 0.03, D, 0.030)), fe) for i in range(n)] + [(tubo([(-L / 2, s * D / 2, -0.05), (L / 2, s * D / 2, -A - 0.05)], 0.035, 6, 0), fe) for s in (-1, 1)] + [(tubo([(-L / 2, s * D / 2, 1.0), (L / 2, s * D / 2, 1.0 - A)], 0.018, 8, 0), fe) for s in (-1, 1)] + [(tubo([(x, s * D / 2, -A * (x + L / 2) / L), (x, s * D / 2, 1.0 - A * (x + L / 2) / L)], 0.012, 6, 0), fe) for s in (-1, 1) for x in np.linspace(-L / 2, L / 2, 6)]; grava("f02_lance_ferro", lotes(ps))
    C1.cena_nova(); cz = "liso|4a4e50|0.42|0.35|0"; ps = [(alm((0, 0.02, 0.16), (0.40, 0.50, 0.26), 0.03, 0.022), cz), (alm((0, 0.02, 0.305), (0.34, 0.42, 0.04), 0.03, 0.015), "liso|33363a|0.45|0.3|0"), (tubo([(-0.10, 0.02, 0.32), (-0.09, 0.02, 0.37), (0.09, 0.02, 0.37), (0.10, 0.02, 0.32)], 0.010, 8, 4), PRETO)] + [(bx((s * 0.202, 0.06 + 0.035 * k, 0.17), (0.006, 0.016, 0.13)), PRETO) for s in (-1, 1) for k in range(6)] + [(esfera((sx * 0.15, 0.02 + sy * 0.20, 0.018), 0.022, 10, 7), PRETO) for sx in (-1, 1) for sy in (-1, 1)]
    q = [(torno([(0.050, 0), (0.078, 0.0), (0.078, 0.055), (0.066, 0.060), (0.066, 0.005)], n=30), "liso|1c1e20|0.3|0.5|0"), (torno([(0, 0.004), (0.066, 0.004)], n=26), "liso|070708|0.2|0|0")]; ps += [((girar(vf, X, 90)[0] + [0.07, -0.23, 0.18], vf[1]), m) for vf, m in q]
    for k, c in enumerate(("c23a30", "3f9a55", "3f66b8")): x = -0.155 + 0.0 * k; z = 0.235 - 0.062 * k; q = [(torno([(0.012, 0), (0.021, 0.0), (0.021, 0.012), (0.012, 0.014)], n=20), "liso|%s|0.3|0|0.6" % c), (torno([(0, 0.002), (0.0125, 0.002)], n=14), PRETO)]; ps += [((girar(vf, X, 90)[0] + [x + 0.02, -0.232, z], vf[1]), m) for vf, m in q]
    ps += [(esfera((0.16, -0.235, 0.075), 0.007, 8, 6), "liso|ff5a34|0.3|0|1.5")]; grava("f02_projetor_xyz", lotes(ps))


# ------------------------------------------------------------------ maquete do hotel (1:40, fachada sul aberta)
def maquete():
    C1.cena_nova(); E = 1 / 40.0; g = np.random.default_rng(9); ps = []; P = lambda x, y, z: np.array([x * E, -z * E, y * E]); cr, md, vm, lz = "liso|e6dcc2|0.7|0|0", "liso|7a5236|0.6|0|0", "liso|8a2430|0.8|0|0", "liso|ffdc9a|0.5|0|1.9"
    def cx(x0, x1, y0, y1, z0, z1, m): ps.append((bx(P((x0 + x1) / 2, (y0 + y1) / 2, (z0 + z1) / 2), (abs(x1 - x0) * E, abs(z1 - z0) * E, abs(y1 - y0) * E)), m))
    Y = [0, 11.0, 14.7, 19.2, 21.7, 26.0]; cx(-42, 42, -1.2, -0.3, -25, 26, md)
    for y in Y: cx(-40, 40, y - 0.35, y, -23, 23, cr)
    cx(-40, 40, 0, 26, -23.4, -23, cr); [cx(s * 40, s * 40.4, 0, 26, -23, 23, cr) for s in (-1, 1)]; cx(-0.2, 0.2, 0, 10.7, -23, 23, cr)
    for i in range(12):                                                        # janelas do fundo, acesas ou não
        for y in (5, 12.8, 16.6, 23.6): cx(-37 + i * 6.7, -35 + i * 6.7, y - 1, y + 1, -22.98, -22.9, lz if g.random() < 0.5 else "liso|2a3038|0.2|0.1|0")
    cx(18, 22, 0.02, 0.1, -4, 22, vm); [cx(21.6 + 0.0, 34, k * 0.65, k * 0.65 + 0.65, 3.4 - k * 0.95, 3.4 - (k + 1) * 0.95, vm if k % 1 == 0 else cr) for k in range(8)]; cx(0.4, 39.6, 5.0, 5.3, -9, -4.4, cr); [cx(x - 0.4, x + 0.4, 0, 10.7, -4.9, -4.1, cr) for x in (4, 11, 18, 36)]; ps.append((esfera(P(20, 8, 6), (0.05, 0.05, 0.035), 14, 8), lz))
    for i in range(6):
        for j in range(3): ps.append((torno([(0, 0), (0.022, 0), (0.020, 0.020), (0, 0.021)], P(-36 + i * 6.4, 0, -18 + j * 7), 12), "liso|f4efe2|0.8|0|0"))
    ps.append((bx(P(-33, 0.7, 12), (0.05, 0.05, 0.03)), PRETO)); cx(-39.6, 39.6, 11.0, 11.06, -23, 23, vm)
    for i in range(10): cx(-38 + i * 8, -37.8 + i * 8, 11, 14.3, -23, 8, cr); cx(-36 + i * 8, -32.4 + i * 8, 11.05, 11.9, 0, 4, "liso|f2ede0|0.8|0|0")
    for i in range(10):
        for j in range(5): cx(-36 + i * 8 - 0.3, -36 + i * 8 + 0.3, 14.7, 18.9, -18 + j * 9 - 0.3, -18 + j * 9 + 0.3, "liso|b0aca2|0.9|0|0")
    [cx(-30 + i * 12, -24 + i * 12, 15, 18.6, 2 + 3 * (i % 3), 2.1 + 3 * (i % 3), "liso|dfe6e6|0.3|0|0.15") for i in range(5)]
    for i in range(12): cx(-0.0 + 4 + (i % 6) * 3.2, 5.6 + (i % 6) * 3.2, 19.2, 19.8, 2 + 6 * (i // 6), 5 + 6 * (i // 6), "liso|9ab8b0|0.8|0|0")
    cx(-40, 0, 19.2, 25.6, -14, -13.4, "liso|f4f0e4|0.8|0|0"); [cx(-39 + i * 4.4, -36 + i * 4.4, 19.2, 25.4, -13.4, -12.2, "liso|f4f0e4|0.8|0|0") for i in range(9)]; cx(-0.3, 0.1, 19.2, 25.7, -14, 14, cr)
    for i in range(8):
        for j in range(3): cx(4 + i * 4.4, 6.6 + i * 4.4, 21.7, 23.0, 2 + j * 6, 3.4 + j * 6, "liso|5f7a70|0.8|0|0")
    cx(-38, -14, 26, 31, -23, -5, cr); cx(-14, 20, 26, 29, -12.4, -9.1, cr); cx(20, 34, 26, 29.6, -23, -9.1, cr); cx(-27.4, -24.6, 27.2, 29.4, -4.99, -4.9, lz); ps.append((torno([(0, 0), (0.036, 0), (0.036, 0.075), (0, 0.10)], P(29, 26, 14), 14), md))
    for x in range(-3, 28, 5): cx(x, x + 0.4, 26, 31, 17, 17.4, PRETO)
    import modA_lib as MA
    t = MA.texto("HOTEL ORIBELA", os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "..", "..", "assets", "fonts", "Limelight.ttf"), 0.062, 0.006, "x"); v = np.asarray(t.v, float); ps.append((girar((v, [list(map(int, q)) for q in t.f]), X, 90), "liso|ffd98a|0.4|0|2.2")); v2, f2 = ps[-1][0]; ps[-1] = ((v2 + P(12, 29.0, 17.8), f2), "liso|ffd98a|0.4|0|2.2")
    grava("f02_maquete_hotel", lotes(ps))
    C1.cena_nova(); la, W, D, H = "liso|dc7228|0.75|0|0", 0.32, 0.26, 0.19; ps = [(bx((0, 0, 0.004), (0.62, 0.52, 0.008)), "liso|6fa24e|0.95|0|0"), (bx((0, 0.02, H / 2 + 0.008), (W, D, H)), la)]; q = lambda y: [(-W / 2 - 0.03, y, H + 0.008), (W / 2 + 0.03, y, H + 0.008), (0, y, H + 0.12)]
    ps += [(loft([q(-D / 2), q(D / 2 + 0.04)], True, (True, True)), "liso|8a3f24|0.8|0|0"), (bx((0.08, 0.07, H + 0.10), (0.045, 0.045, 0.12)), "liso|b8a08a|0.9|0|0"), (bx((-0.075, -D / 2 + 0.018, 0.115), (0.085, 0.006, 0.075)), "liso|ffdc9a|0.5|0|2.4"), (bx((0.065, -D / 2 + 0.018, 0.075), (0.065, 0.008, 0.130)), "liso|5a3020|0.7|0|0"), (esfera((0.088, -D / 2 + 0.012, 0.075), 0.004, 8, 6), OURO), (bx((0.065, -0.17, 0.010), (0.06, 0.12, 0.004)), "liso|cfc4a8|0.9|0|0")] + [(bx((-0.29 + 0.036 * i, -0.24, 0.035), (0.012, 0.006, 0.055)), "liso|f4efe2|0.8|0|0") for i in range(17) if not 9 < i < 13] + [(bx((s * 0.12 - 0.05, -0.24, 0.045), (0.30 if s < 0 else 0.0, 0.004, 0.006)), "liso|f4efe2|0.8|0|0") for s in (-1,)] + [(tubo([(0.27, y, 0), (0.27, y, 0.13)], 0.004, 6, 0), "liso|f4efe2|0.8|0|0") for y in (-0.10, 0.18)] + [(tubo([(0.27, -0.10, 0.125), (0.27, 0.04, 0.112), (0.27, 0.18, 0.125)], 0.0012, 4, 4), PRETO)] + [(bx((0.27, -0.05 + 0.05 * i, 0.092), (0.002, 0.036, 0.045)), "liso|%s|0.9|0|0" % c) for i, c in enumerate(("f4efe2", "c8483c", "23262c", "e8b62e"))]; grava("f02_casa_mini", lotes(ps))


def grade():
    """portão do arco da escadaria (vão 3,4 x 3,6): folha 1,3 x 2,5, laterais 1,05 e bandeira em leque"""
    fe = "liso|1c1e20|0.42|0.55|0"
    def painel(nome, W, H, macaneta=False):
        C1.cena_nova(); ps = [(bx((s * (W / 2 - 0.02), 0, H / 2), (0.04, 0.04, H)), fe) for s in (-1, 1)] + [(bx((0, 0, z), (W, 0.036, 0.04)), fe) for z in (0.06, 0.52, 1.08, H - 0.02)]; n = max(4, int(W / 0.125))
        for i in range(1, n): x = -W / 2 + W * i / n; ps += [(tubo([(x, 0, 0.06), (x, 0, H - 0.02)], 0.009, 7, 0), fe), (esfera((x, 0, 1.72), (0.017, 0.017, 0.030), 9, 7), OURO)]
        for i in range(n): x = -W / 2 + W * (i + 0.5) / n; ps += [(tubo([(x + 0.042 * math.cos(a), 0, 0.80 + 0.17 * math.sin(a)) for a in np.arange(18) * TAU / 18], 0.006, 6, 1, True), fe), (tubo([(x + 0.030 * math.cos(q * 1.0) * (1 - q / 9), 0, 0.29 + 0.17 * math.sin(q) * (1 - q / 9)) for q in np.linspace(0, 7.2, 26)], 0.0055, 6, 0), fe)]
        if macaneta: ps += [(alm((W / 2 - 0.10, 0, 1.08), (0.10, 0.060, 0.22), 0.02, 0.008), OURO)] + [(esfera((W / 2 - 0.10, s * 0.065, 1.10), 0.028, 14, 9), OURO) for s in (-1, 1)]
        grava(nome, lotes(ps))
    painel("f02_grade_folha", 1.30, 2.50, True); painel("f02_grade_lado", 1.05, 2.50); C1.cena_nova(); W, H = 3.4, 1.10; ps = [(bx((0, 0, 0.02), (W, 0.05, 0.05)), fe), (tubo([(1.05 * math.cos(a), 0, 0.04 + 1.0 * math.sin(a)) for a in np.linspace(0, PI, 40)], 0.016, 8, 0), fe), (tubo([(0.34 * math.cos(a), 0, 0.04 + 0.34 * math.sin(a)) for a in np.linspace(0, PI, 24)], 0.013, 8, 0), OURO)]
    ps += [(tubo([(0.34 * math.cos(a), 0, 0.04 + 0.34 * math.sin(a)), (1.05 * math.cos(a), 0, 0.04 + 1.0 * math.sin(a))], 0.009, 7, 0), fe) for a in np.linspace(0, PI, 14)] + [(esfera((1.05 * math.cos(a), 0, 0.04 + 1.0 * math.sin(a)), 0.024, 10, 7), OURO) for a in np.linspace(0, PI, 14)[1:-1]] + [(tubo([(s * x, 0, 0.04), (s * x, 0, H)], 0.009, 7, 0), fe) for s in (-1, 1) for x in np.arange(1.17, 1.70, 0.125)] + [(bx((0, 0, H - 0.01), (W, 0.04, 0.03)), fe)]; grava("f02_grade_topo", lotes(ps))


HOTEL = dict(grade=grade, balaustre=balaustre, pilarete=pilarete, coluna=lambda: (coluna("f02_coluna_alta", 10.45, 0.36), coluna("f02_coluna_media", 4.90, 0.24)), lustre=lustre_hotel, arandela=arandela, porta=folha_porta, batente=batente, cortinas=lambda: (cortina("f02_cortina_alta", 3.5, 4.9, True, "7a2430"), cortina("f02_cortina_q", 2.6, 2.7, True, "6a4a3a")),
             balcao=balcao_hotel, chaveiro=chaveiro, carrinho=carrinho_mala, piano=piano, fraque=fraque, bar=bar, mesa=mesa_posta, cadeira=cadeira_rest, aparador=aparador, miudos=miudos, biblioteca=biblioteca, telefonia=telefonia, cobertura=cobertura, maquete=maquete)
if __name__ == "__main__":
    import traceback
    for n in ([x for x in sys.argv[sys.argv.index("--") + 1:]] if "--" in sys.argv else []) or list(HOTEL):
        try: HOTEL[n]()
        except Exception: traceback.print_exc(); print("[cri4] FALHOU", n, flush=True)
