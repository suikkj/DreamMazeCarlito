# -*- coding: utf-8 -*-
"""Expositores das vitrines, estante de livros e o chafariz do Shopping (andar 6).  Saída: assets/fita02/mod/f02_*.glb
  blender -b --factory-startup --python tools/fita02/blender/modH_expo.py -- [nomes]"""
import os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from modH_loja import *


def smooth(t): t = min(1, max(0, t)); return t * t * (3 - 2 * t)


def estante_livro():
    C1.cena_nova(); g = np.random.default_rng(21); W, D, H = 1.20, 0.34, 2.10; ma = "uv|dark_wood|0.9|8a6444|1|0"; zs = [0.09, 0.46, 0.83, 1.20, 1.57, 2.08]
    ps = [(bx((0, D / 2 - 0.008, H / 2), (W, 0.016, H)), ma)] + [(bx((s * (W / 2 - 0.013), 0, H / 2), (0.026, D, H)), ma) for s in (-1, 1)] + [(bx((0, 0, z), (W - 0.03, D, 0.024)), ma) for z in zs] + [(bx((0, 0.02, 0.04), (W - 0.04, D - 0.05, 0.08)), ma)]
    pal = ["7a2c2c", "2f4a6a", "4a6a4a", "b08a3c", "5a3a5a", "d8cdb4", "23262c", "a85a34"]
    for z in zs[:5]:
        x = -W / 2 + 0.035
        while x < W / 2 - 0.05:
            if g.random() < 0.07: x += g.uniform(0.05, 0.13); continue
            w = g.uniform(0.018, 0.046); h = g.uniform(0.20, 0.31); d = g.uniform(0.15, 0.21); t = g.uniform(5, 13) if g.random() < 0.08 else 0; c = "liso|%s|0.55|0|0" % pal[g.integers(0, 8)]; b = (x, 0, z + 0.012)
            ps.append((girar(bx((x + w / 2, -D / 2 + 0.05 + d / 2, z + 0.012 + h / 2), (w * 0.94, d, h)), Y, t, b), c))
            if g.random() < 0.7: ps.append((girar(bx((x + w / 2, -D / 2 + 0.0495, z + 0.012 + h * 0.80), (w * 0.95, 0.002, 0.010)), Y, t, b), "liso|c9b070|0.35|0.5|0"))
            x += w + (h * math.sin(math.radians(t)) if t else 0)
    grava("f02_estante_livro", lotes(ps))


def expo_vidro(nome, tipo):
    """vitrine de vidro 1,4 x 0,45 x 1,95 com prateleiras: perfume, oculos ou sapato"""
    C1.cena_nova(); g = np.random.default_rng(len(nome)); W, D, H = 1.40, 0.45, 1.95
    ps = [(alm((0, 0, 0.21), (W, D, 0.42), 0.02, 0.01), "liso|22262b|0.3|0.1|0"), (alm((0, 0, H), (W, D, 0.07), 0.02, 0.012), "liso|22262b|0.3|0.1|0"), (bx((0, D / 2 - 0.006, 1.18), (W - 0.02, 0.010, 1.48)), "liso|efe9dc|0.5|0|0.25"), (bx((0, -0.02, H - 0.040), (W - 0.10, D - 0.12, 0.010)), "liso|fff2d8|0.5|0|1.4")]
    ps += [(tubo([(sx * (W / 2 - 0.012), sy * (D / 2 - 0.012), 0.42), (sx * (W / 2 - 0.012), sy * (D / 2 - 0.012), H - 0.03)], 0.010, 8, 0), LATAO) for sx in (-1, 1) for sy in (-1, 1)]
    zs = [0.425, 0.80, 1.17, 1.54]; ps += [(bx((0, -0.01, z), (W - 0.03, D - 0.05, 0.008)), "vidro|cfe6ea3a") for z in zs[1:]] + [(bx((0, -D / 2 + 0.004, 1.18), (W - 0.03, 0.004, 1.48)), "vidro|cfe0e418")]
    for z in zs:
        if tipo == "perfume":
            x = -W / 2 + 0.09
            while x < W / 2 - 0.07:
                r = g.uniform(0.024, 0.040); h = g.uniform(0.07, 0.15); c = ["e8b8c0", "c8d8e8", "e8d8a0", "b8d8c0", "d8a870", "9a7ab8"][g.integers(0, 6)]; y = g.uniform(-0.10, 0.08)
                ps += [(alm((x, y, z + 0.005 + h / 2), (2 * r, 1.4 * r, h), 0.35 * r, 0.006, 4, 3), "liso|%s|0.06|0.1|0" % c), (torno([(r * 0.30, 0), (r * 0.30, 0.012), (r * 0.52, 0.014), (r * 0.52, 0.045), (0, 0.047)], (x, y, z + 0.005 + h), 12), LATAO if g.random() < 0.6 else PRETO)]; x += 2 * r + g.uniform(0.03, 0.09)
        elif tipo == "oculos":
            for i in range(7):
                x = -W / 2 + 0.16 + i * 0.18; c = ["1b1d21", "7a3a22", "c49a45", "3f6f74", "8a2c2c"][g.integers(0, 5)]; m = "liso|%s|0.22|%s|0" % (c, "0.7" if c == "c49a45" else "0"); y, zz, R = -0.02 + 0.04 * (i % 2), z + 0.075, 0.029
                for s in (-1, 1): ps += [(tubo([(x + s * 0.035 + R * math.cos(a), y, zz + R * 0.86 * math.sin(a)) for a in np.arange(12) * TAU / 12], 0.0034, 5, 1, True), m), (tubo([(x + s * 0.066, y, zz + 0.006), (x + s * 0.070, y + 0.07, zz + 0.004), (x + s * 0.066, y + 0.13, zz - 0.016)], 0.0028, 5, 3), m)]
                ps += [(tubo([(x - 0.007, y - 0.002, zz + 0.006), (x, y - 0.004, zz + 0.011), (x + 0.007, y - 0.002, zz + 0.006)], 0.003, 5, 2), m), (tubo([(x, y + 0.02, z + 0.005), (x, y + 0.01, zz - 0.012)], 0.008, 6, 0), "vidro|dff0f060")]
        else:
            for i in range(4):
                c = ["7a2c22", "23211f", "c8a878", "a83a3a", "35506a"][g.integers(0, 5)]; salto = g.random() < 0.5
                for s in (-1, 1):
                    x0 = -W / 2 + 0.20 + i * 0.335 + s * 0.052; an = []
                    for t in np.linspace(0, 1, 11):      # do calcanhar (y+) ao bico (y-)
                        y = 0.115 - 0.255 * t; lg = np.interp(t, [0, 0.12, 0.45, 0.75, 0.93, 1], [0.020, 0.030, 0.028, 0.040, 0.030, 0.008]); base = 0.050 * (1 - smooth(t / 0.62)) if salto else 0.0; al = np.interp(t, [0, 0.10, 0.35, 0.60, 0.9, 1], [0.060, 0.066, 0.040, 0.044, 0.026, 0.010])
                        an.append([[x0 + lg * math.cos(a), y, z + 0.010 + base + al * 0.5 * (1 + math.sin(a))] for a in np.arange(12) * TAU / 12])
                    v, f = loft(an, True, (True, True)); ps.append(((v, [q[::-1] for q in f]), "liso|%s|0.20|0|0" % c)); ps.append((bx((x0, -0.075 if salto else -0.010, z + 0.008), (0.062, 0.115 if salto else 0.24, 0.010)), PRETO))
                    if salto: ps.append((bx((x0, 0.098, z + 0.030), (0.020, 0.020, 0.052)), PRETO))
    grava(nome, lotes(ps))


def chafariz():
    """chafariz seco, com um narciso de bronze no alto"""
    C1.cena_nova(); pd, br = "uvn|marble_01|1.6|c9beab|0.6|0", "liso|7a5a34|0.34|0.75|0"; n = 64
    ps = [(torno([(0, 0), (3.62, 0), (3.62, 0.10), (3.46, 0.14), (3.42, 0.40), (3.58, 0.46), (3.62, 0.54), (3.58, 0.60), (3.20, 0.60), (3.14, 0.54), (3.10, 0.16), (0.9, 0.12), (0, 0.12)], n=n), pd), (torno([(3.09, 0.165), (0.60, 0.170)], n=n), "uvn|square_tiles|0.35|6f8f92|0.5|0")]
    ps += [(torno([(0.62, 0.12), (0.62, 0.30), (0.50, 0.36), (0.34, 0.50), (0.28, 0.90), (0.34, 1.20), (0.50, 1.36), (0.52, 1.44)], n=32), pd), (torno([(0.40, 1.42), (1.10, 1.50), (1.66, 1.66), (1.78, 1.76), (1.80, 1.84), (1.74, 1.86), (1.60, 1.80), (1.0, 1.66), (0.25, 1.62)], n=n), pd)]
    ps += [(torno([(0.25, 1.62), (0.30, 1.74), (0.20, 1.86), (0.17, 2.20), (0.22, 2.40), (0.32, 2.48)], n=28), pd), (torno([(0.24, 2.46), (0.66, 2.54), (0.98, 2.66), (1.02, 2.74), (0.98, 2.76), (0.60, 2.66), (0.10, 2.64)], n=48), pd), (torno([(0.10, 2.64), (0.16, 2.72), (0.10, 2.80), (0.08, 2.86)], n=20), pd)]
    for i in range(12): a = TAU * i / 12; p = np.array([math.cos(a), math.sin(a), 0]); ps.append((tubo([p * 3.36 + [0, 0, 0.58], p * 3.36 + [0, 0, 0.70], p * 3.24 + [0, 0, 0.76], p * 3.12 + [0, 0, 0.74]], 0.020, 8, 4), br))
    topo = np.array([0.0, 0, 3.72]); fl = []; ps.append((tubo([(0, 0, 2.80), (0.03, 0.02, 3.20), (0.01, 0.0, 3.55), topo], [0.045, 0.036, 0.034, 0.045], 10, 5), br))
    for i in range(6):      # pétalas
        a = TAU * i / 6; d, t = np.array([math.cos(a), math.sin(a), 0]), np.array([-math.sin(a), math.cos(a), 0]); an = []
        for q in np.linspace(0, 1, 9): w_ = 0.150 * math.sin(PI * min(1, 0.10 + q * 0.90)) ** 0.8 + 0.004; c = d * (0.05 + 0.40 * q) + np.array([0, 0, 0.05 * math.sin(q * PI) - 0.05 * q]); an.append([c - t * w_ + [0, 0, 0.022], c + [0, 0, -0.012], c + t * w_ + [0, 0, 0.022], c + [0, 0, 0.016]])
        fl.append(loft(an, True, (True, True)))
    m = 30; cor = []
    for z, R in ((0.0, 0.080), (0.10, 0.095), (0.20, 0.118), (0.26, 0.150), (0.275, 0.172), (0.262, 0.160), (0.19, 0.105), (0.02, 0.070)): o = 0.014 if z > 0.25 else 0; cor.append([[(R + o * math.sin(a * 9)) * math.cos(a), (R + o * math.sin(a * 9)) * math.sin(a), z] for a in np.arange(m) * TAU / m])
    fl.append(loft(cor, True, (True, True))); f_ = girar(une(*fl), X, 34); ps.append(((f_[0] + topo, f_[1]), br))
    for i in range(5):      # folhas
        a = TAU * i / 5 + 0.4; d, t = np.array([math.cos(a), math.sin(a), 0]), np.array([-math.sin(a), math.cos(a), 0]); an = []
        for q in np.linspace(0, 1, 9): w_ = 0.052 * (1 - q ** 3) + 0.002; c = np.array([0, 0, 2.80]) + d * (0.06 + 0.30 * q ** 1.5) + np.array([0, 0, 0.78 * q - 0.16 * q ** 3]); an.append([c - t * w_, c + d * 0.010, c + t * w_, c - d * 0.010])
        ps.append((loft(an, True, (True, True)), br))
    g = np.random.default_rng(3)
    for i in range(46): a, r_ = g.uniform(0, TAU), 3.0 * math.sqrt(g.uniform(0.08, 1)); ps.append((torno([(0, 0), (0.014, 0), (0.014, 0.003), (0, 0.003)], (r_ * math.cos(a), r_ * math.sin(a), 0.172), 10), "liso|%s|0.3|0.8|0" % ("c8a646", "b8874a", "c9ccd0")[i % 3]))
    grava("f02_chafariz", lotes(ps))


def mao_crianca():
    """antebraço e mão de criança digitando; a ponta dos dedos fica na origem e o braço sai por -Y"""
    C1.cena_nova(); pele = "liso|d8ae94|0.55|0|0"; ps = [(tubo([(0, -0.085, 0.040), (0, -0.115, 0.046), (0.002, -0.19, 0.046), (0.004, -0.27, 0.036)], [0.020, 0.0165, 0.021, 0.026], 14, 5, achata=0.85), pele), (esfera((0, -0.066, 0.036), (0.030, 0.034, 0.0125), 18, 10), pele)]
    for x, l, q in ((-0.0225, 0.040, 0.004), (-0.0075, 0.047, -0.006), (0.0075, 0.045, 0.006), (0.0215, 0.036, 0.008)): ps.append((tubo([(x * 0.86, -0.046, 0.038), (x, -0.046 + l * 0.42, 0.044), (x * 1.06, -0.046 + l * 0.80, 0.030 + q), (x * 1.08, -0.046 + l, 0.010 + q)], [0.0078, 0.0076, 0.0068, 0.0056], 10, 5), pele)); ps.append((esfera((x * 1.08, -0.046 + l, 0.0096 + q), 0.0057, 10, 6), pele))
    ps.append((tubo([(-0.024, -0.080, 0.034), (-0.038, -0.060, 0.030), (-0.040, -0.036, 0.018)], [0.0092, 0.0082, 0.0062], 10, 5), pele)); ps.append((esfera((-0.040, -0.036, 0.018), 0.0063, 10, 6), pele))
    ps += [(tubo([(0.003, -0.215, 0.044), (0.004, -0.28, 0.036), (0.006, -0.37, -0.010), (0.010, -0.44, -0.12)], [0.034, 0.037, 0.043, 0.050], 16, 6, achata=0.9), "uvn|cotton_jersey|0.35|c8483c|1|0"), (tubo([(0.030 * math.cos(a) + 0.003, -0.216, 0.044 + 0.030 * math.sin(a)) for a in np.arange(16) * TAU / 16], 0.006, 6, 1, True), "liso|a83a30|0.8|0|0")]; grava("f02_mao_crianca", ps)


EXPO = dict(mao=mao_crianca, livros=estante_livro, perfume=lambda: expo_vidro("f02_expo_perfume", "perfume"), oculos=lambda: expo_vidro("f02_expo_oculos", "oculos"), sapato=lambda: expo_vidro("f02_expo_sapato", "sapato"), chafariz=chafariz)
if __name__ == "__main__":
    import traceback
    for n in ([x for x in sys.argv[sys.argv.index("--") + 1:]] if "--" in sys.argv else []) or list(EXPO):
        try: EXPO[n]()
        except Exception: traceback.print_exc(); print("[cri4] FALHOU", n, flush=True)
