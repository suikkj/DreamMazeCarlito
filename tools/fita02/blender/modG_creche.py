# -*- coding: utf-8 -*-
"""Peças da creche e do pátio (andar 11, bloco a).   Saída: assets/fita02/mod/f02_*.glb
  blender -b --factory-startup --python tools/fita02/blender/modG_creche.py -- [nomes]"""
import os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from cri4_kit import *
import cri2_comum as C2
from cri4_parque import grava, malha_de
from modD_lugares import anel

AM, AZ, CO, VD, BR, CR = "liso|e8b62e|0.38|0|0", "liso|3f7fb8|0.38|0|0", "liso|d8543e|0.38|0|0", "liso|5a9a5c|0.40|0|0", "liso|f2ede0|0.42|0|0", "liso|e8dcc0|0.45|0|0"
FERRO, CROMO, MAD = "liso|3a3f44|0.45|0.5|0", "liso|c4c8cc|0.25|0.75|0", "uv|plywood|1.2|e8d0a8|1|0"


def rr(w, d, r, k=5):
    r = min(r, w / 2 - 1e-4, d / 2 - 1e-4); return [np.array([sx * (w / 2 - r) + r * math.cos(a), sy * (d / 2 - r) + r * math.sin(a)]) for sx, sy, a0 in ((1, 1, 0), (-1, 1, 90), (-1, -1, 180), (1, -1, 270)) for a in np.radians(a0 + np.linspace(0, 90, k))]


def alm(c, m, r=0.03, ch=0.012, k=5, nz=4):
    """bloco de cantos redondos, centro c, medidas m; ch = raio das quinas de cima e de baixo"""
    w, d, h = m; ch = min(ch, h / 2 - 1e-4); zs = [(-h / 2 + ch * (1 - math.sin(t)), ch * (1 - math.cos(t))) for t in np.linspace(0, PI / 2, nz)]; zs = [(z, ch - ch * math.sin(t) if False else e) for (z, e), t in zip(zs, np.linspace(0, PI / 2, nz))]
    pf = [(-h / 2 + ch - ch * math.cos(t), ch - ch * math.sin(t)) for t in np.linspace(0, PI / 2, nz)]; pf += [(-z, e) for z, e in pf[::-1]]; c = np.array(c, float)
    return loft([[c + [p[0], p[1], z] for p in rr(w - 2 * e, d - 2 * e, max(0.002, r - e), k)] for z, e in pf], True, (True, True))


def recorte(cont, esp, m2=None):
    """contorno no plano XZ extrudado em Y, centrado; devolve (V, F)"""
    n = len(cont); V = ([(x, -esp / 2, z) for x, z in cont] + [(x, esp / 2, z) for x, z in cont]) * 2; F = [list(range(n)), list(range(2 * n - 1, n - 1, -1))] + [[2 * n + (i + 1) % n, 2 * n + i, 3 * n + i, 3 * n + (i + 1) % n] for i in range(n)]
    a = sum(cont[i][0] * cont[(i + 1) % n][1] - cont[(i + 1) % n][0] * cont[i][1] for i in range(n)); F = F if a > 0 else [f[::-1] for f in F]; return np.array(V, float), F


def nuvem2d(w, h, sem=0, n=72):
    q = ((-0.30, -0.02, 0.21), (-0.10, 0.12, 0.26), (0.14, 0.10, 0.24), (0.32, -0.04, 0.19), (0.0, -0.08, 0.24)) if sem % 2 == 0 else ((-0.32, -0.05, 0.18), (-0.14, 0.05, 0.22), (0.08, 0.16, 0.25), (0.30, 0.0, 0.21), (0.05, -0.08, 0.24)); out = []
    for a in np.linspace(0, TAU, n, endpoint=False):
        u = np.array([math.cos(a), math.sin(a)]); m = 0.05
        for x, y, r in q:
            d = np.array([x, y]); p = d @ u; s = r * r - (d @ d - p * p)
            if s > 0: m = max(m, p + math.sqrt(s))
        x, y = u * m; out.append((x * w, max(-0.22, y) * h * 1.7))
    return out


def colchonete(n, capa, coberta):
    """1,25 x 0,60, cabeceira em +X"""
    C1.cena_nova(); ps = [(alm((0, 0, 0.050), (1.26, 0.60, 0.10), 0.05, 0.030), "uvn|denim_fabric|0.5|%s|1|0" % capa), (alm((0.12, 0, 0.104), (1.00, 0.605, 0.020), 0.03, 0.009), "uvn|rough_linen|0.6|f0ece0|1|0")]
    v, f = alm((0.44, 0, 0.150), (0.28, 0.42, 0.090), 0.05, 0.042, 6, 6); ps.append(((v + np.column_stack([v[:, 0] * 0, v[:, 0] * 0, -0.018 * np.exp(-((v[:, 0] - 0.44) ** 2 / 0.006 + v[:, 1] ** 2 / 0.012))]), f), "uvn|rough_linen|0.4|fbf6ea|1|0"))
    for i in range(3): ps.append((alm((-0.44 + 0.008 * i, 0.004 * (-1) ** i, 0.126 + 0.026 * i), (0.34 - 0.012 * i, 0.52, 0.026), 0.03, 0.012), "uvn|terry_cloth|0.4|%s|1|0" % coberta))
    grava("f02_colchonete_%d" % n, ps)


def usado():
    """o colchonete dela: coberta jogada de lado, travesseiro amassado, ainda com a forma de alguém"""
    C1.cena_nova(); g = np.random.default_rng(3); L, W = 1.70, 0.86; ps = [(alm((0, 0, 0.055), (L, W, 0.11), 0.06, 0.034), "uvn|denim_fabric|0.5|a87a4a|1|0"), (alm((0.05, 0, 0.113), (L - 0.12, W + 0.004, 0.018), 0.04, 0.008), "uvn|rough_linen|0.6|f0ece0|1|0")]
    v, f = alm((0.62, 0.03, 0.165), (0.34, 0.52, 0.100), 0.06, 0.046, 7, 7); a = np.exp(-((v[:, 0] - 0.60) ** 2 / 0.009 + (v[:, 1] - 0.02) ** 2 / 0.018)); v = v.copy(); v[:, 2] -= 0.042 * a * (v[:, 2] > 0.15); v[:, 2] += 0.006 * np.sin(v[:, 1] * 34 + v[:, 0] * 20); ps.append(((v, f), "uvn|rough_linen|0.4|fbf6ea|1|0"))
    nx, ny = 84, 60; GX, GY = np.meshgrid(np.linspace(-0.92, 0.42, nx), np.linspace(-0.74, 0.50, ny)); P = np.stack([GX, GY, 0 * GX], -1).reshape(-1, 3); r1 = 1 - np.abs(ruido(P * [3.2, 5.0, 1], 4).reshape(ny, nx)); r2 = 1 - np.abs(ruido(P * [7.5, 6.0, 1], 9).reshape(ny, nx)); h = 0.060 * np.clip(r1, 0, 1) ** 3 + 0.026 * np.clip(r2, 0, 1) ** 3
    perna = 0.085 * np.exp(-((GY + 0.05 - 0.10 * np.sin(GX * 2.0)) / 0.12) ** 2) * np.clip((0.30 - GX) / 0.3, 0, 1); cama = np.clip((W / 2 + 0.02 - np.abs(GY)) / 0.05, 0, 1) * np.clip((L / 2 + 0.02 - np.abs(GX)) / 0.05, 0, 1); dobra = 0.06 * np.exp(-((GX - 0.34) / 0.05) ** 2)
    Z = 0.012 + cama * 0.118 + (h + perna + dobra) * (0.35 + 0.65 * cama) + 0.004; Xs = GX + 0.03 * np.sin(GY * 9); Ys = GY + 0.035 * np.sin(GX * 7 + 1); i = np.arange((nx - 1) * (ny - 1)).reshape(ny - 1, nx - 1); V = np.stack([Xs, Ys, Z], -1).reshape(-1, 3); F = [[a * nx + b, a * nx + b + 1, (a + 1) * nx + b + 1, (a + 1) * nx + b] for a in range(ny - 1) for b in range(nx - 1)]
    U = V - [0, 0, 0.010]; k = len(V); B = [(0, b) for b in range(nx)] + [(a, nx - 1) for a in range(1, ny)] + [(ny - 1, b) for b in range(nx - 2, -1, -1)] + [(a, 0) for a in range(ny - 2, 0, -1)]; bi = [a * nx + b for a, b in B]; F2 = F + [[q + k for q in f_[::-1]] for f_ in F] + [[bi[(q + 1) % len(bi)], bi[q], bi[q] + k, bi[(q + 1) % len(bi)] + k] for q in range(len(bi))]; ps.append(((np.concatenate([V, U]), F2), "uvn|wool_boucle|0.6|b04a3c|1|0")); grava("f02_colchonete_dela", ps)


def cadeirinha(n, cor):
    C1.cena_nova(); ps = [(alm((0, 0, 0.300), (0.31, 0.29, 0.022), 0.05, 0.010), cor)]
    ps.append((girar(recorte([(x * 0.36, z * 0.30 + 0.50) for x, z in nuvem2d(1, 1, 0, 60)], 0.018), X, -8, (0, 0.13, 0.32)), cor)); ps[-1] = ((ps[-1][0][0] + [0, 0.135, 0], ps[-1][0][1]), cor)
    for s in (-1, 1):
        ps.append((tubo([(s * 0.13, 0.125, 0.29), (s * 0.13, 0.150, 0.46), (s * 0.12, 0.165, 0.52)], 0.010, 8, 3), CROMO)); ps.append((tubo([(s * 0.155, -0.145, 0.012), (s * 0.135, -0.115, 0.292), (s * 0.135, 0.105, 0.292), (s * 0.155, 0.155, 0.012)], 0.010, 8, 3), CROMO))
        for y in (-0.146, 0.156): ps.append((torno([(0, 0), (0.016, 0), (0.016, 0.022), (0.011, 0.028), (0, 0.028)], (s * 0.155, y, 0), 12), "liso|2a2a2c|0.8|0|0"))
    grava("f02_cadeirinha_%d" % n, ps)


def mesinha():
    C1.cena_nova(); ps = [(alm((0, 0, 0.512), (1.16, 0.66, 0.020), 0.13, 0.004, 8), "uvn|laminate_floor_02|1.0|f0e6cc|0.6|0"), (alm((0, 0, 0.504), (1.18, 0.68, 0.022), 0.14, 0.009, 8), AM)]
    for sx in (-1, 1):
        for sy in (-1, 1): ps.append((tubo([(sx * 0.42, sy * 0.20, 0.49), (sx * 0.50, sy * 0.27, 0.02)], 0.016, 10, 0), CROMO)); ps.append((torno([(0, 0), (0.024, 0), (0.024, 0.03), (0.017, 0.04), (0, 0.04)], (sx * 0.505, sy * 0.274, 0), 14), "liso|2a2a2c|0.8|0|0"))
    grava("f02_mesinha", ps)


def nichos():
    """estante de nichos 2,40 x 1,22 x 0,42, com caixas e brinquedos; costas em +Y"""
    C1.cena_nova(); g = np.random.default_rng(8); W, H, D, e = 2.40, 1.22, 0.42, 0.028; ps = [(caixa((0, D / 2 - 0.006, H / 2), (W, 0.012, H)), "uv|plywood|1.2|e8d0a8|1|0")]; cx = W / 4; cz = (H - 0.10) / 2
    for i in range(5): ps.append((alm((-W / 2 + e / 2 + i * (W - e) / 4, 0, H / 2 + 0.03), (e, D, H - 0.06), 0.006, 0.004), CR))
    for z in (0.075, 0.075 + cz + 0.0, H): ps.append((alm((0, 0, z), (W + 0.02, D + 0.02, e), 0.012, 0.008), (VD, CR, VD)[(0.075, 0.075 + cz, H).index(z)]))
    for x in (-W / 2 + 0.1, W / 2 - 0.1): ps.append((alm((x, 0, 0.032), (0.12, D - 0.06, 0.064), 0.02, 0.01), FERRO))
    cores = (AZ, AM, CO, VD); k = 0
    for i in range(4):
        for j in range(2):
            x, z = -W / 2 + cx * (i + 0.5), 0.092 + j * cz; t = (0, 1, 2, 0, 3, 0, 1, 2)[(i * 2 + j) % 8]
            if t == 0:                                                       # caixa organizadora com puxador
                c = cores[k % 4]; k += 1; ps += [(alm((x, -0.012, z + 0.17), (cx - 0.09, D - 0.07, 0.34), 0.03, 0.012), c), (alm((x, -0.012 - (D - 0.07) / 2, z + 0.27), (0.17, 0.012, 0.050), 0.02, 0.004), "liso|2c2c30|0.6|0|0"), (alm((x, -0.012 - (D - 0.07) / 2, z + 0.13), (0.24, 0.006, 0.10), 0.01, 0.002), BR)]
            elif t == 1:                                                     # livros
                a = x - cx / 2 + 0.05
                while a < x + cx / 2 - 0.09: w = g.uniform(0.012, 0.034); h = g.uniform(0.22, 0.34); c = ("c8483c", "e0b33a", "4f8fc0", "5aa469", "8a5ea8", "f0e8d8", "e08a3a")[int(g.integers(0, 7))]; v = girar(caixa((0, 0, h / 2), (w, 0.24, h)), Y, g.uniform(-3, 3)); ps.append(((v[0] + [a + w / 2, -0.02 + g.uniform(-0.03, 0.03), z], v[1]), "liso|%s|0.55|0|0" % c)); a += w + 0.003
            elif t == 2:                                                     # blocos e bola
                for q in range(7): s = g.uniform(0.055, 0.075); v = girar(alm((0, 0, 0), (s, s, s), 0.008, 0.006, 3, 3), Z, g.uniform(0, 90)); ps.append(((v[0] + [x + g.uniform(-0.19, 0.19), g.uniform(-0.12, 0.12), z + s / 2 + (0.066 if q > 4 else 0)], v[1]), cores[int(g.integers(0, 4))]))
                ps.append((esfera((x + 0.10, 0.06, z + 0.105), (0.105, 0.105, 0.105), 22, 14), CO))
            else:                                                            # argolas empilhadas
                ps.append((torno([(0, 0), (0.13, 0), (0.13, 0.02), (0.018, 0.025), (0.016, 0.30), (0, 0.31)], (x - 0.05, 0, z), 26), MAD)); [ps.append((anel((x - 0.05, 0, z + 0.048 + 0.046 * q), (0, 0, 1), 0.100 - 0.013 * q, 0.025, 10, 28), cores[q % 4])) for q in range(5)]
    grava("f02_nichos", ps)


def urso():
    """urso de pelúcia sentado, 0,44 m, frente em -Y"""
    C1.cena_nova(); c = C2.Campo((-0.24, -0.26, -0.02), (0.24, 0.20, 0.50), 0.0058); E = C2.elip
    c.une(E((0, 0.0, 0.135), (0.108, 0.095, 0.130))); c.une(E((0, -0.012, 0.325), (0.094, 0.086, 0.084)), 0.02); c.une(E((0, -0.088, 0.305), (0.042, 0.036, 0.034)), 0.014)
    for s in (-1, 1): c.une(E((s * 0.074, 0.010, 0.398), (0.034, 0.020, 0.034)), 0.012); c.tira(E((s * 0.076, -0.018, 0.398), (0.019, 0.014, 0.019)), 0.008); c.une(C2.cone_r((s * 0.088, -0.010, 0.215), (s * 0.165, -0.090, 0.110), 0.042, 0.038), 0.02); c.une(C2.cone_r((s * 0.062, -0.030, 0.060), (s * 0.098, -0.190, 0.052), 0.056, 0.050), 0.02); c.une(E((s * 0.100, -0.212, 0.062), (0.044, 0.026, 0.056)), 0.012)
    c.une(E((0, 0.098, 0.050), (0.026, 0.026, 0.026)), 0.01); ps = [(malha_de(c, 9000), "uvn|curly_teddy_natural|0.16|b98a56|1|0")]
    for s in (-1, 1): ps.append((esfera((s * 0.036, -0.088, 0.348), (0.0105, 0.007, 0.0105), 14, 9), "liso|0c0a0a|0.08|0|0")); ps.append((esfera((s * 0.100, -0.232, 0.064), (0.029, 0.014, 0.039), 16, 10), "uvn|rough_linen|0.2|e8cfa4|1|0"))
    ps += [(esfera((0, -0.124, 0.318), (0.016, 0.009, 0.011), 14, 9), "liso|1a100c|0.3|0|0"), (tubo([(0, -0.126, 0.308), (0, -0.124, 0.292), (-0.016, -0.115, 0.283)], 0.0018, 5, 3), "liso|1a100c|0.6|0|0"), (tubo([(0, -0.124, 0.292), (0.016, -0.115, 0.283)], 0.0018, 5, 2), "liso|1a100c|0.6|0|0")]
    for s in (-1, 1): ps.append((esfera((s * 0.030, -0.098, 0.238), (0.032, 0.013, 0.021), 14, 9), "uvn|velour_velvet|0.1|b8323a|1|0"))
    ps.append((esfera((0, -0.106, 0.238), (0.011, 0.010, 0.012), 12, 8), "uvn|velour_velvet|0.1|b8323a|1|0")); ps.append((anel((0, -0.004, 0.240), (0, 0, 1), 0.094, 0.011, 7, 30), "uvn|velour_velvet|0.1|b8323a|1|0")); grava("f02_urso", ps)


def projetor():
    """abajur que joga estrelas no teto"""
    C1.cena_nova(); ps = [(torno([(0, 0), (0.085, 0), (0.092, 0.010), (0.088, 0.045), (0.070, 0.058), (0, 0.058)], n=34), AZ)]; v, f = esfera((0, 0, 0.115), (0.085, 0.085, 0.085), 40, 24); m = v[:, 2] > 0.062; f = [q for q in f if all(m[i] for i in q)]; ps.append(((v, f), "liso|fff2d0|0.3|0|1.6")); g = np.random.default_rng(2)
    for i in range(34): a, z = g.uniform(0, TAU), g.uniform(-0.3, 0.95); r = math.sqrt(1 - z * z); d = np.array([r * math.cos(a), r * math.sin(a), z]); ps.append((esfera(d * 0.0855 + [0, 0, 0.115], (0.006, 0.006, 0.006), 8, 5), "liso|fffbe8|0.3|0|9"))
    grava("f02_projetor", ps)


def mobile():
    """móbile de nuvem, lua e estrelas; preso na origem, desce 0,9 m"""
    C1.cena_nova(); ps = [(tubo([(0, 0, 0), (0, 0, -0.42)], 0.0025, 5, 0), BR)]; ps += [(girar(tubo([(-0.40, 0, -0.42), (0, 0, -0.395), (0.40, 0, -0.42)], 0.007, 8, 5), Z, g), MAD) for g in (0, 90)]; F_ = lambda h: "uvn|wool_boucle|0.3|%s|1|0" % h
    lua = [(0.10 * math.cos(a), 0.10 * math.sin(a)) for a in np.linspace(math.radians(60), math.radians(300), 26)] + [(0.045 + 0.078 * math.cos(a), 0.078 * math.sin(a)) for a in np.linspace(math.radians(282), math.radians(78), 22)]; est = [((0.085 if k % 2 == 0 else 0.038) * math.sin(k * PI / 5), (0.085 if k % 2 == 0 else 0.038) * math.cos(k * PI / 5)) for k in range(10)]
    for (x, y), z, c, h in (((0.40, 0), -0.66, lua, "e8c860"), ((-0.40, 0), -0.74, [(a * 0.30, b * 0.20) for a, b in nuvem2d(1, 1)], "f4f2ec"), ((0, 0.40), -0.70, est, "e88a9a"), ((0, -0.40), -0.80, est, "7ab0d8")): ps.append((tubo([(x, y, -0.42), (x, y, z + 0.08)], 0.0018, 4, 0), BR)); v, f = girar(recorte(c, 0.030), Z, math.degrees(math.atan2(y, x)) + 90); ps.append(((v + [x, y, z], f), F_(h)))
    grava("f02_mobile", ps)


def maleiro():
    """maleiro que correu o corredor inteiro e despencou: 4,86 (Y) x 1,10 (X) x 0,62; centro na origem; portas para -X"""
    C1.cena_nova(); L, D, H, e = 4.86, 1.06, 0.62, 0.025; ps = []
    for z in (-H / 2 + e / 2, H / 2 - e / 2): ps.append((alm((0, 0, z), (D, L, e), 0.01, 0.006), CR))
    ps.append((caixa((D / 2 - 0.008, 0, 0), (0.016, L, H - 0.02)), MAD))
    for i in range(7): ps.append((caixa((0, -L / 2 + e / 2 + i * (L - e) / 6, 0), (D - 0.02, e, H - 0.03)), CR))
    w = (L - e) / 6; g = np.random.default_rng(5)
    for i in range(6):
        y = -L / 2 + e / 2 + w * (i + 0.5); ab = (0, 104, 0, 72, 128, 0)[i]; p = alm((0, 0, -H / 2), (0.020, w - 0.02, H - 0.02), 0.012, 0.006); q = [(p, (VD, AM, AZ, CO, VD, AM)[i]), (alm((-0.022, 0, -H + 0.10), (0.024, 0.11, 0.020), 0.008, 0.006), CROMO)]
        for pc, m in q: v, f = girar(pc, Y, ab); ps.append(((v + [-D / 2 - 0.012, y, H / 2 - 0.005], f), m))        # porta basculante, dobradiça em cima
        if ab == 0: continue
        for k in range(5): s = g.uniform(0.07, 0.12); c = (AZ, AM, CO, VD)[int(g.integers(0, 4))]; b = np.array([g.uniform(-0.45, 0.1), y + g.uniform(-0.28, 0.28), -H / 2 + e + s * 0.9]); ps.append((esfera(b, (s * 0.9,) * 3, 16, 10) if k % 2 else ((alm((0, 0, 0), (s * 1.5, s * 1.5, s * 1.5), 0.012, 0.008, 3, 3)[0] + b), alm((0, 0, 0), (s * 1.5, s * 1.5, s * 1.5), 0.012, 0.008, 3, 3)[1]), c))
    for y in (-1.9, -0.6, 0.8, 2.0): ps.append((tubo([(0.30, y, H / 2), (0.31, y + 0.03, H / 2 + 0.26), (0.22, y + 0.10, H / 2 + 0.40), (0.26, y + 0.05, H / 2 + 0.52)], 0.011, 7, 5), FERRO)); ps.append((caixa((0.30, y, H / 2 + 0.006), (0.10, 0.07, 0.012)), FERRO))
    grava("f02_maleiro", ps)


def casaco(n, cor, forro):
    """casaquinho pendurado pelo capuz; gancho na origem"""
    C1.cena_nova(); c = C2.Campo((-0.24, -0.13, -0.62), (0.24, 0.09, 0.04), 0.0062); c.une(C2.cone_r((0, 0, -0.17), (0, -0.004, -0.50), 0.105, 0.150)); X_, Y_, Z_ = c.eixos()[1:]; c.une(C2.elip((0, 0.004, -0.095), (0.088, 0.062, 0.100)), 0.03); c.une(C2.cone_r((0, 0.012, -0.012), (0, 0.006, -0.07), 0.016, 0.045), 0.03)
    for s in (-1, 1): c.une(C2.cone_r((s * 0.092, 0, -0.185), (s * 0.165, -0.020, -0.440), 0.054, 0.042), 0.02)
    c.corta(lambda x, y, z: y - 0.052) if False else None; c.d = np.maximum(c.d, Y_ - 0.050); c.d = np.maximum(c.d, -(Z_ + 0.52)); c.d = c.d + 0.006 * np.sin(X_ * 46 + 3 * np.sin(Z_ * 9)) * np.clip((-Z_ - 0.16) / 0.2, 0, 1); c.tira(C2.elip((0, -0.052, -0.108), (0.056, 0.046, 0.070)), 0.012)
    v, f = malha_de(c, 5200); v = v * [1, 0.62, 1]; ps = [((v, f), "uvn|terry_cloth|0.35|%s|1|0" % cor), (esfera((0, -0.012, -0.112), (0.050, 0.020, 0.062), 18, 12), "uvn|curly_teddy_natural|0.15|%s|1|0" % forro)]
    for i in range(4): ps.append((torno([(0.013, 0), (0.013, 0.004), (0, 0.006)], (0, 0, 0), 14), "liso|f0e8d8|0.35|0|0")); q, k = girar(ps.pop()[0], X, 90); yb = -0.078 - 0.018 * i / 3; ps.append(((q + [0.004, yb, -0.235 - 0.072 * i], k), "liso|f0e8d8|0.35|0|0"))
    grava("f02_casaco_%d" % n, ps)


def gancho():
    """prancha recortada em nuvem com dois ganchos; costas em +Y, centro na origem"""
    C1.cena_nova(); ps = [(recorte([(x * 0.62, z * 0.34) for x, z in nuvem2d(1, 1, 1)], 0.022), MAD), (alm((0, -0.0125, 0.052), (0.20, 0.004, 0.066), 0.008, 0.001), BR)]
    for s in (-1, 1): ps.append((torno([(0, 0), (0.017, 0), (0.017, 0.005), (0, 0.006)], (0, 0, 0), 14), CROMO)); q, k = girar(ps.pop()[0], X, 90); ps.append(((q + [s * 0.11, -0.011, -0.022], k), CROMO)); ps.append((tubo([(s * 0.11, -0.012, -0.022), (s * 0.11, -0.046, -0.036), (s * 0.11, -0.058, -0.012), (s * 0.11, -0.058, 0.004)], 0.0055, 8, 4), CROMO)); ps.append((esfera((s * 0.11, -0.058, 0.006), (0.009, 0.009, 0.009), 10, 7), CROMO))
    grava("f02_gancho", ps)


def lamp_nuvem():
    """luminária de teto em forma de nuvem; presa na origem"""
    C1.cena_nova(); c = C2.Campo((-0.52, -0.26, -0.56), (0.52, 0.26, -0.10), 0.013); [c.une(C2.elip((x, y, z - 0.30), (r, r * 0.8, r * 0.82)), 0.03) for x, y, z, r in ((-0.29, 0, -0.03, 0.15), (-0.08, 0.02, 0.05, 0.19), (0.14, -0.02, 0.03, 0.17), (0.31, 0, -0.04, 0.13), (0.02, 0, -0.07, 0.17))]; X_, Y_, Z_ = c.eixos()[1:]; c.d = np.maximum(c.d, -(Z_ + 0.43)); ps = [(malha_de(c, 3600), "liso|fff4dc|0.5|0|1.5"), (tubo([(0, 0, 0), (0, 0, -0.10)], 0.006, 7, 0), BR), (torno([(0, -0.03), (0.055, -0.03), (0.055, -0.004), (0, 0)], n=22), BR)]; grava("f02_lamp_nuvem", ps)


def nuvem3d(n, sem):
    """nuvem de isopor, 3 m, pendurada pela origem"""
    C1.cena_nova(); g = np.random.default_rng(sem); c = C2.Campo((-1.9, -1.0, -1.5), (1.9, 1.0, 0.1), 0.048); B = [(0, 0, -0.62, 0.62), (-0.62, 0.05, -0.76, 0.50), (0.66, -0.05, -0.74, 0.52), (-1.12, 0, -0.92, 0.34), (1.18, 0.04, -0.92, 0.36), (0.26, 0.1, -0.44, 0.40), (-0.30, -0.12, -0.50, 0.40)]
    for x, y, z, r in B: c.une(C2.elip((x * g.uniform(0.9, 1.1), y + g.uniform(-0.12, 0.12), z), (r, r * 0.82, r * g.uniform(0.80, 0.95))), 0.05)
    X_, Y_, Z_ = c.eixos()[1:]; c.d = np.maximum(c.d, -(Z_ + 1.16)); P = np.stack(np.broadcast_arrays(X_, Y_, Z_), -1); c.d = c.d + 0.035 * ruido(P.reshape(-1, 3) * 3.4, sem).reshape(c.d.shape) + 0.012 * ruido(P.reshape(-1, 3) * 11, sem + 5).reshape(c.d.shape); ps = [(malha_de(c, 5200), "uvn|white_plaster_rough_01|0.5|f8f6f0|1|0")]; ps += [(tubo([(x, 0, 0), (x, 0, -0.5)], 0.006, 5, 0), "liso|d8d8d4|0.6|0|0") for x in (-0.5, 0.5)]; grava("f02_nuvem_%d" % n, ps)


def casinha():
    """casinha de brincar 1,7 x 1,4 x 1,85; porta em -Y"""
    C1.cena_nova(); W, D, H, e = 1.70, 1.40, 1.16, 0.045; ps = []
    def muro(L, vaos, giro, off, cor, alto=None):
        g_ = 0.0; seg = []; xs = sorted({-L / 2, L / 2, *[a for v in vaos for a in v[:2]]})
        for a, b in zip(xs, xs[1:]):
            m = (a + b) / 2; v = [q for q in vaos if q[0] <= m <= q[1]]
            for z0, z1 in ([(0, v[0][2]), (v[0][3], H)] if v else [(0, H)]):
                if z1 - z0 > 0.01: seg.append(caixa((m, 0, (z0 + z1) / 2), (b - a, e, z1 - z0)))
        for v in vaos: ps.extend((((girar(caixa(((v[0] + v[1]) / 2 + sx * ((v[1] - v[0]) / 2 + 0.02), 0, (v[2] + v[3]) / 2), (0.05, e + 0.03, v[3] - v[2] + 0.08)), Z, giro)[0] + off), caixa((0, 0, 0), (1, 1, 1))[1]), BR) for sx in (-1, 1)); ps.append(((girar(caixa(((v[0] + v[1]) / 2, 0, v[3] + 0.02), (v[1] - v[0] + 0.09, e + 0.03, 0.05)), Z, giro)[0] + off, caixa((0, 0, 0), (1, 1, 1))[1]), BR))
        for s in seg: q = girar(s, Z, giro); ps.append(((q[0] + off, q[1]), cor))
    muro(W, [(-0.62, -0.10, 0.0, 0.98), (0.24, 0.66, 0.50, 0.92)], 0, np.array([0, -D / 2, 0]), AM); muro(W, [(-0.3, 0.3, 0.50, 0.92)], 180, np.array([0, D / 2, 0]), AM)
    for s in (-1, 1): muro(D, [(-0.28, 0.28, 0.48, 0.90)], 90 * s, np.array([s * W / 2, 0, 0]), AM); ps.append(((np.array([[s * W / 2 - 0.022, -D / 2, H], [s * W / 2 - 0.022, D / 2, H], [s * W / 2 - 0.022, 0, H + 0.60], [s * W / 2 + 0.022, -D / 2, H], [s * W / 2 + 0.022, D / 2, H], [s * W / 2 + 0.022, 0, H + 0.60]]), [[0, 2, 1], [3, 4, 5], [0, 1, 4, 3], [1, 2, 5, 4], [2, 0, 3, 5]]), AM))
    for s in (-1, 1): q = girar(alm((0, 0, 0), (W + 0.30, 1.04, 0.05), 0.03, 0.018), X, -s * 40.6); ps.append(((q[0] + [0, s * 0.40, H + 0.275], q[1]), CO)); [ps.append((tubo([(-W / 2 - 0.14, s * y, H + 0.60 - y * 0.857 + 0.055), (W / 2 + 0.14, s * y, H + 0.60 - y * 0.857 + 0.055)], 0.012, 6, 0), "liso|b8442f|0.4|0|0")) for y in (0.16, 0.34, 0.52, 0.70)]
    ps.append((alm((0.52, 0.20, H + 0.66), (0.20, 0.20, 0.44), 0.02, 0.01), BR)); q = girar(alm((0, 0, 0.47), (0.50, 0.032, 0.94), 0.02, 0.012), Z, -62, (0, 0, 0)); ps.append(((q[0] + [-0.62 + 0.12, -D / 2 - 0.24, 0.02], q[1]), VD)); ps.append((esfera((-0.36, -D / 2 - 0.44, 0.50), (0.022,) * 3, 12, 8), AM)); grava("f02_casinha", ps)


def balanco():
    """dois balanços, 2,45 m de altura, vão em X; os assentos são f02_assento, animados no jogo"""
    C1.cena_nova(); ps = [(tubo([(-1.75, 0, 2.42), (1.75, 0, 2.42)], 0.050, 14, 0), CO)]
    for s in (-1, 1):
        for t in (-1, 1): ps.append((tubo([(s * 1.70, 0, 2.42), (s * 1.95, t * 0.98, 0.02)], 0.042, 12, 0), AZ)); ps.append((torno([(0, 0), (0.10, 0), (0.10, 0.015), (0.05, 0.03), (0, 0.03)], (s * 1.955, t * 0.985, 0), 16), FERRO))
        ps.append((tubo([(s * 1.83, -0.50, 1.19), (s * 1.83, 0.50, 1.19)], 0.026, 9, 0), AM)); ps.append((esfera((s * 1.76, 0, 2.42), (0.066,) * 3, 14, 9), AM))
    for x in (-0.95, -0.47, 0.47, 0.95): ps.append((anel((x, 0, 2.352), (0, 1, 0), 0.022, 0.006, 6, 14), CROMO))
    grava("f02_balanco", ps); C1.cena_nova(); ps = []
    for s in (-1, 1):
        for k in range(44): ps.append((anel((s * 0.24, 0, -0.02 - k * 0.0445), (1, 0, 0) if k % 2 else (0, 1, 0), 0.0135, 0.0032, 4, 8, 0.7), CROMO))
    v, f = alm((0, 0, -2.0), (0.50, 0.20, 0.030), 0.05, 0.012, 6); v = v.copy(); v[:, 2] -= 0.035 * (1 - (v[:, 0] / 0.25) ** 2); ps.append(((v, f), "liso|1f2124|0.7|0|0")); grava("f02_assento", ps)


def gangorra():
    C1.cena_nova(); ps = [(girar(torno([(0, -0.20), (0.30, -0.20), (0.30, 0.20), (0, 0.20)], n=30), Y, 90), VD)]; v, f = ps.pop()[0]; ps.append(((v * [1, 1, 1.0] + [0, 0, 0.18], f), VD)); T = lambda p: girar(p, Y, 9, (0, 0, 0.52)); ps.append((T(alm((0, 0, 0.53), (3.10, 0.24, 0.055), 0.06, 0.016, 6)), AM))
    for s in (-1, 1): ps.append((T(alm((s * 1.28, 0, 0.575), (0.42, 0.30, 0.04), 0.08, 0.016, 6)), CO)); ps.append((T(tubo([(s * 0.94, -0.10, 0.55), (s * 0.94, -0.10, 0.80), (s * 0.94, 0.10, 0.80), (s * 0.94, 0.10, 0.55)], 0.015, 8, 4), ), CROMO)); ps.append((T(torno([(0, 0), (0.09, 0), (0.09, 0.10), (0, 0.10)], (s * 1.42, 0, 0.40), 18)), "liso|1f2124|0.8|0|0"))
    ps.append((caixa((0, 0, 0.02), (0.72, 0.50, 0.04)), FERRO)); grava("f02_gangorra", ps)


def gira():
    C1.cena_nova(); ps = [(torno([(0, 0), (0.16, 0), (0.14, 0.12), (0, 0.12)], n=24), FERRO), (torno([(0, 0.12), (1.16, 0.12), (1.20, 0.135), (1.20, 0.165), (1.16, 0.18), (0, 0.18)], n=56), AZ), (torno([(0.60, 0.181), (1.02, 0.181), (1.02, 0.186), (0.60, 0.186)], n=56), AM), (torno([(0, 0.18), (0.055, 0.18), (0.050, 0.86), (0.18, 0.88), (0.20, 0.90), (0.18, 0.92), (0, 0.93)], n=26), CO)]
    for k in range(6): a = k * TAU / 6; c, s = math.cos(a), math.sin(a); ps.append((tubo([(1.08 * c, 1.08 * s, 0.17), (1.10 * c, 1.10 * s, 0.70), (0.98 * c, 0.98 * s, 0.88), (0.18 * c, 0.18 * s, 0.90)], 0.019, 9, 5), AM if k % 2 else CROMO))
    grava("f02_gira", ps)


def trepa():
    """trepa-trepa em cúpula, raio 1,75"""
    C1.cena_nova(); R = 1.75; an = [(0, 10), (0.55, 10), (1.02, 10), (1.42, 5), (1.72, 1)]; P = []; ps = []; cor = (CO, AM, AZ, VD)
    for j, (z, n) in enumerate(an): r = math.sqrt(max(0, R * R - z * z)); P.append([np.array([r * math.cos((i + 0.5 * (j % 2)) * TAU / n), r * math.sin((i + 0.5 * (j % 2)) * TAU / n), z + 0.02]) for i in range(n)] if n > 1 else [np.array([0, 0, R + 0.02])])
    L = set()
    for j, A in enumerate(P):
        n = len(A)
        if j and n > 1: [L.add((j, i, j, (i + 1) % n)) for i in range(n)]
        if j + 1 < len(P):
            for i, a in enumerate(A):
                d = sorted(range(len(P[j + 1])), key=lambda q: np.linalg.norm(P[j + 1][q] - a)); [L.add((j, i, j + 1, q)) for q in d[:2 if len(P[j + 1]) >= n else 1]]
            for q, b in enumerate(P[j + 1]): d = sorted(range(n), key=lambda i: np.linalg.norm(A[i] - b)); [L.add((j, i, j + 1, q)) for i in (d[:2] if len(P[j + 1]) > 1 else d)]
    for j, i, k, q in sorted(L): ps.append((tubo([P[j][i], P[k][q]], 0.021, 8, 0), cor[(j + (0 if j != k else 1)) % 4]))
    for A in P: [ps.append((esfera(a, (0.040,) * 3, 10, 7), CROMO)) for a in A]
    grava("f02_trepa", ps)


def mola(n):
    """bicho de mola: 1 = pato, 2 = foguete; frente em -Y"""
    C1.cena_nova(); ps = [(caixa((0, 0, 0.012), (0.36, 0.36, 0.024)), FERRO), (tubo([(0.085 * math.cos(t), 0.085 * math.sin(t), 0.03 + 0.30 * t / (TAU * 5)) for t in np.linspace(0, TAU * 5, 90)], 0.014, 8, 0), "liso|2a2c30|0.4|0.6|0"), (alm((0, 0.02, 0.345), (0.24, 0.44, 0.03), 0.04, 0.01), FERRO)]
    if n == 1: pt = [(-0.42, 0.10), (-0.30, -0.10), (0.10, -0.16), (0.36, -0.06), (0.52, 0.16), (0.34, 0.14), (0.20, 0.18), (0.02, 0.22), (-0.10, 0.36), (-0.12, 0.52), (-0.22, 0.62), (-0.34, 0.60), (-0.42, 0.50), (-0.56, 0.44), (-0.44, 0.40), (-0.36, 0.34), (-0.34, 0.22)]; cor, det = AM, CO
    else: pt = [(-0.62, 0.20), (-0.46, 0.32), (-0.20, 0.38), (0.22, 0.38), (0.34, 0.56), (0.52, 0.56), (0.44, 0.34), (0.50, 0.20), (0.44, 0.06), (0.52, -0.16), (0.34, -0.16), (0.22, 0.02), (-0.20, 0.02), (-0.46, 0.08)]; cor, det = CO, BR
    q = np.array(pt + pt[:1], float); m = len(pt); cv = [0.5 * ((2 * q[i]) + (-q[i - 1 if i else m - 1] + q[(i + 1) % m]) * t + (2 * q[i - 1 if i else m - 1] - 5 * q[i] + 4 * q[(i + 1) % m] - q[(i + 2) % m]) * t * t + (-q[i - 1 if i else m - 1] + 3 * q[i] - 3 * q[(i + 1) % m] + q[(i + 2) % m]) * t ** 3) for i in range(m) for t in np.linspace(0, 1, 5, endpoint=False)]
    for s in (-1, 1): v, f = girar(recorte([(a, b) for a, b in cv], 0.028), Z, 90); ps.append(((v + [s * 0.105, 0, 0.48], f), cor))
    ps.append((alm((0, 0.10, 0.70 if n == 1 else 0.86), (0.24, 0.26, 0.04), 0.05, 0.016), det)); zc = 0.96 if n == 1 else 0.80; yc = -0.18 if n == 1 else -0.30; ps.append((tubo([(-0.24, yc, zc), (0.24, yc, zc)], 0.017, 9, 0), CROMO)); [ps.append((tubo([(s * 0.24, yc, zc), (s * 0.16, yc, zc)], 0.026, 9, 0), "liso|1f2124|0.8|0|0")) for s in (-1, 1)]; ps.append((tubo([(-0.22, 0.02, 0.42), (0.22, 0.02, 0.42)], 0.020, 9, 0), CROMO))
    if n == 1: ps += [(esfera((s * 0.121, -0.30, 1.03), (0.008, 0.030, 0.030), 12, 8), "liso|141414|0.2|0|0") for s in (-1, 1)]
    else: ps += [(girar(torno([(0, 0), (0.075, 0), (0.075, 0.010), (0, 0.012)], n=22), Y, 90 * s), BR) for s in (-1, 1)]; ps[-2:] = [((ps[-2 + k][0][0] + [(-1, 1)[k] * 0.119, -0.18, 0.68], ps[-2 + k][0][1]), "liso|a8d8f0|0.15|0|0") for k in range(2)]
    grava("f02_mola_%d" % n, ps)


def areia():
    """caixa de areia de quina arredondada 3 x 3, com balde, pá e guarda-sol"""
    C1.cena_nova(); n = 60; GX, GY = np.meshgrid(np.linspace(-1.38, 1.38, n), np.linspace(-1.38, 1.38, n)); P = np.stack([GX, GY, 0 * GX], -1); Zs = 0.12 + 0.05 * ruido(P.reshape(-1, 3) * 1.6, 3).reshape(n, n) + 0.022 * ruido(P.reshape(-1, 3) * 6, 8).reshape(n, n) + 0.24 * np.exp(-((GX - 0.5) ** 2 + (GY + 0.4) ** 2) / 0.07); ps = [((np.stack([GX, GY, Zs], -1).reshape(-1, 3), [[a * n + b, a * n + b + 1, (a + 1) * n + b + 1, (a + 1) * n + b] for a in range(n - 1) for b in range(n - 1)]), "uv|playground_sand|1.2|f0dcb0|1|0")]
    for s in (-1, 1): ps.append((alm((s * 1.46, 0, 0.13), (0.20, 3.12, 0.26), 0.06, 0.03), AZ)); ps.append((alm((0, s * 1.46, 0.13), (3.12, 0.20, 0.26), 0.06, 0.03), VD))
    ps += [(torno([(0, 0), (0.075, 0), (0.105, 0.17), (0.112, 0.17), (0.112, 0.182), (0.096, 0.182), (0.070, 0.02), (0, 0.02)], (-0.5, -0.3, 0.12), 26), CO), (tubo([(-0.605, -0.3, 0.30), (-0.5, -0.36, 0.42), (-0.395, -0.3, 0.30)], 0.005, 6, 6), BR), (girar(alm((0, 0, 0), (0.085, 0.13, 0.010), 0.03, 0.004), X, -30), AM)]; ps[-1] = ((ps[-1][0][0] + [0.02, 0.30, 0.19], ps[-1][0][1]), AM); ps.append((tubo([(0.02, 0.36, 0.17), (0.02, 0.56, 0.30)], 0.010, 8, 0), AM)); ps.append((tubo([(0.95, 0.95, 0.05), (0.80, 0.80, 2.25)], 0.020, 9, 0), BR)); k = 8; top = np.array([0.79, 0.79, 2.36])
    for i in range(k):
        q = []
        for a in (i * TAU / k, (i + 1) * TAU / k): q += [top + [1.25 * math.cos(a) * t, 1.25 * math.sin(a) * t, -0.42 * t ** 1.7] for t in np.linspace(0, 1, 6)]
        F = [[j, 6 + j, 7 + j, j + 1] for j in range(5)]; ps.append(((np.array(q), F + [f[::-1] for f in F]), (CO, BR)[i % 2]))
    grava("f02_areia", ps)


def painel(n, cor):
    """painel da torre 2,2 x 1,05 com recorte de nuvem (furo), 3 cm; centro na origem"""
    C1.cena_nova(); W, H, e = 2.2, 1.05, 0.032; f_ = [(x * 1.15, z * 0.62) for x, z in nuvem2d(1, 1, n, 64)]; m = len(f_); fora = []
    for x, z in f_: a = math.atan2(z / H, x / W); c, s = math.cos(a), math.sin(a); t = min(W / 2 / max(1e-6, abs(c * W)), H / 2 / max(1e-6, abs(s * H))); fora.append((c * W * t, s * H * t))
    V = [(x, y, z) for y in (-e / 2, e / 2) for cc in (f_, fora) for x, z in cc] * 2; F = []; k = 4 * m
    for i in range(m): j = (i + 1) % m; F += [[i, m + i, m + j, j], [2 * m + i, 2 * m + j, 3 * m + j, 3 * m + i], [k + i, k + j, k + 2 * m + j, k + 2 * m + i], [k + m + i, k + 3 * m + i, k + 3 * m + j, k + m + j]]
    V = np.array(V, float); a = np.array(f_); inv = sum(a[i][0] * a[(i + 1) % m][1] - a[(i + 1) % m][0] * a[i][1] for i in range(m)) > 0; ps = [((V, F if not inv else [q[::-1] for q in F][::1]), cor)]; ps = [((V, F), cor)] if not inv else ps
    for s in (-1, 1): ps.append((tubo([(-W / 2, 0, s * H / 2), (W / 2, 0, s * H / 2)], 0.026, 9, 0), AM))
    grava("f02_painel_%d" % n, ps)


def alcapao():
    """aro de madeira do alçapão (visto de baixo): dez molduras ovais em r=1,5; e a tampa, em arquivo separado"""
    C1.cena_nova(); ouro, az = "liso|c8a04a|0.32|0.55|0", "uvn|plywood|1.0|6fa8d0|1|0"; ps = [(torno([(0.70, 0.0), (0.70, -0.09), (0.76, -0.11), (0.82, -0.09), (0.82, -0.05), (1.86, -0.05), (1.88, -0.09), (1.94, -0.11), (2.0, -0.09), (2.0, 0.0)], n=72), MAD)]
    for i in range(10):
        a = i * TAU / 10; c, s = math.cos(a), math.sin(a); b = np.array([[-s, c, 0], [c, s, 0], [0, 0, 1.0]]); M = [np.array([1.5 * c, 1.5 * s, -0.062]) + b.T @ np.array([0.215 * math.cos(t), 0.185 * math.sin(t), 0]) for t in np.linspace(0, TAU, 40, endpoint=False)]; ps.append((tubo(M, 0.024, 8, 0, True), ouro)); q = np.array([1.17 * c, 1.17 * s, -0.062]); ps.append((esfera(q, (0.026, 0.026, 0.018), 12, 8), ouro)); a2 = a + TAU / 20; ps.append((tubo([(0.90 * math.cos(a2), 0.90 * math.sin(a2), -0.055), (1.36 * math.cos(a2 + 0.03), 1.36 * math.sin(a2 + 0.03), -0.062), (1.80 * math.cos(a2), 1.80 * math.sin(a2), -0.055)], 0.011, 6, 4), ouro))
    grava("f02_alcapao_aro", ps); C1.cena_nova(); ps = [(torno([(0, 0.0), (0.70, 0.0), (0.70, -0.045), (0.66, -0.055), (0, -0.055)], n=52), az)]
    for k in range(5): x = -0.52 + 0.26 * k; L = math.sqrt(0.66 ** 2 - x * x); ps.append((caixa((x, 0, -0.058), (0.012, 2 * L, 0.006)), "liso|3a5a74|0.8|0|0"))
    for y in (-0.36, 0.36): ps.append((alm((0, y, -0.066), (1.02, 0.11, 0.022), 0.02, 0.006), MAD)); [ps.append((esfera((x, y, -0.079), (0.016, 0.016, 0.008), 10, 6), FERRO)) for x in (-0.44, -0.15, 0.15, 0.44)]
    ps.append((torno([(0, -0.055), (0.085, -0.055), (0.085, -0.075), (0.05, -0.085), (0, -0.085)], n=24), ouro)); ps.append((anel((0, 0, -0.165), (1, 0, 0), 0.085, 0.013, 9, 30), ouro)); [ps.append((caixa((x, 0.62, -0.05), (0.13, 0.16, 0.05)), FERRO)) for x in (-0.25, 0.25)]; grava("f02_alcapao_tampa", ps)


TODOS = dict(colchonete_1=lambda: colchonete(1, "4a7aa8", "e8b8c0"), colchonete_2=lambda: colchonete(2, "d8a63a", "8ab8d8"), colchonete_3=lambda: colchonete(3, "c8604e", "e8dca8"), usado=usado, cadeirinha_1=lambda: cadeirinha(1, AM), cadeirinha_2=lambda: cadeirinha(2, AZ), cadeirinha_3=lambda: cadeirinha(3, CO), mesinha=mesinha, nichos=nichos, urso=urso, projetor=projetor, mobile=mobile, maleiro=maleiro,
    casaco_1=lambda: casaco(1, "c8483c", "f0e4cc"), casaco_2=lambda: casaco(2, "3f6f9c", "e8dcc0"), casaco_3=lambda: casaco(3, "d8a838", "f4ead4"), gancho=gancho, lamp=lamp_nuvem, nuvem_1=lambda: nuvem3d(1, 4), nuvem_2=lambda: nuvem3d(2, 9), nuvem_3=lambda: nuvem3d(3, 17), casinha=casinha, balanco=balanco, gangorra=gangorra, gira=gira, trepa=trepa, mola_1=lambda: mola(1), mola_2=lambda: mola(2), areia=areia,
    painel_1=lambda: painel(1, AZ), painel_2=lambda: painel(2, CO), painel_3=lambda: painel(3, VD), alcapao=alcapao)
if __name__ == "__main__":
    import traceback
    for n in ([x for x in sys.argv[sys.argv.index("--") + 1:]] if "--" in sys.argv else []) or list(TODOS):
        try: TODOS[n]()
        except Exception: traceback.print_exc(); print("[cri4] FALHOU", n, flush=True)
