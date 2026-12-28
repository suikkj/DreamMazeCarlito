# -*- coding: utf-8 -*-
"""Peças do Ginásio (andar 12): tabela, fogueira de celofane, apito, tablet, lampião, prato, caneca, colchões.   Saída: assets/fita02/mod/f02_*.glb
  blender -b --factory-startup --python tools/fita02/blender/modE_ginasio.py -- [nomes]"""
import os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from cri4_kit import *
import cri2_comum as C2
from cri4_parque import grava, malha_de
from modD_lugares import anel

CROMO, PRETO = "liso|c4c8cc|0.25|0.75|0", "liso|17181a|0.6|0|0"


def tabela():
    """tabela de basquete com base móvel; aro a 3,05 m; frente (quadra) em -Y"""
    C1.cena_nova(); az, lj, br = "liso|2c5a8c|0.4|0.2|0", "liso|e0662a|0.4|0.2|0", "liso|f4f2ea|0.35|0|0"
    ps = [(caixa((0, 1.35, 0.20), (1.10, 1.70, 0.32)), az), (caixa((0, 1.75, 0.44), (0.90, 0.70, 0.18)), PRETO), (caixa((0, 0.50, 0.24), (1.06, 0.10, 0.40)), "uvn|leather_red_02|0.4|c0392b|1|0")]
    for x in (-0.34, 0.34): ps.append((tubo([(x, 1.90, 0.34), (x, 1.20, 1.70), (x * 0.8, 0.30, 3.05)], 0.050, 10, 4), az)); ps.append((tubo([(x, 0.80, 0.34), (x * 0.9, 0.62, 2.62)], 0.032, 8, 0), az)); ps.append((tubo([(x * 0.8, 0.30, 3.05), (x * 0.6, -0.42, 3.10)], 0.040, 8, 0), az)); ps.append((tubo([(x * 0.8, 0.30, 3.05), (x * 0.6, -0.42, 3.70)], 0.030, 8, 0), az))
    ps.append((caixa((0, -0.46, 3.43), (1.80, 0.045, 1.05)), br))
    def moldura(w, h, z, e, m): return [(caixa((0, -0.486, z + s * h / 2), (w + e, 0.006, e)), m) for s in (-1, 1)] + [(caixa((s * w / 2, -0.486, z), (e, 0.006, h + e)), m) for s in (-1, 1)]
    ps += moldura(1.72, 0.97, 3.43, 0.055, lj) + moldura(0.59, 0.45, 3.32, 0.050, lj); c = np.array([0, -0.86, 3.05]); ps.append((anel(c, (0, 0, 1), 0.228, 0.010, 8, 40), lj)); ps.append((caixa((0, -0.55, 3.045), (0.16, 0.16, 0.03)), lj)); ps.append((caixa((0, -0.488, 3.02), (0.20, 0.03, 0.14)), lj))
    n = 12
    for i in range(n):
        for s in (1, -1):
            q = [];
            for k in range(6): t = k / 5; a = TAU * (i + s * 0.5 * k) / n; r = 0.226 * (1 - 0.42 * t ** 0.8); q.append(c + [r * math.cos(a), r * math.sin(a), -0.44 * t])
            ps.append((tubo(q, 0.0042, 4, 2), "liso|efece2|0.9|0|0"))
    for x in (-0.45, 0.45):
        for y in (0.62, 2.05): ps.append((girar(torno([(0, -0.03), (0.055, -0.03), (0.055, 0.03), (0, 0.03)], n=16), Y, 90), PRETO)); ps[-1] = ((ps[-1][0][0] + [x, y, 0.055], ps[-1][0][1]), PRETO)
    grava("f02_tabela", ps)


def fogueira():
    """fogueira de teatro: pedras de papel, toras e a caixa do ventilador; a chama de celofane é feita no jogo"""
    C1.cena_nova(); g = np.random.default_rng(12); ps = []
    for i in range(11): a = i * TAU / 11 + g.uniform(-0.08, 0.08); v, f = esfera((0, 0, 0), (g.uniform(0.10, 0.14), g.uniform(0.08, 0.11), g.uniform(0.07, 0.10)), 12, 8); v = v * (1 + 0.10 * np.sin(v[:, :1] * 40 + i) + 0.08 * np.cos(v[:, 1:2] * 50)); c, s = math.cos(a), math.sin(a); v = np.column_stack([v[:, 0] * -s - v[:, 1] * c, v[:, 0] * c - v[:, 1] * s, v[:, 2]]); ps.append(((v + [0.52 * c, 0.52 * s, 0.06], f), "uvn|rock_boulder_dry|0.4|%s|1|0" % ("8a8680", "9a948a", "7a7874")[i % 3]))
    for i in range(6): a = i * TAU / 6 + 0.3; d = np.array([math.cos(a), math.sin(a), 0]); p0, p1 = d * 0.42 + [0, 0, 0.05], -d * 0.04 + [0, 0, 0.36 + 0.02 * i]; ps.append((tubo([p0, (p0 + p1) / 2 + [0, 0, 0.01], p1], [0.050, 0.046, 0.040], 9, 3), "uv|bark_brown_02|0.5|b09a84|1|0")); ps.append((esfera(p0, (0.045, 0.045, 0.045), 9, 6), "liso|c8a070|0.8|0|0"))
    ps.append((caixa((0, 0, 0.06), (0.30, 0.30, 0.12)), PRETO)); ps.append((anel((0, 0, 0.125), (0, 0, 1), 0.12, 0.006, 6, 24), CROMO)); [ps.append((tubo([(0.12 * math.cos(a), 0.12 * math.sin(a), 0.125), (-0.12 * math.cos(a), -0.12 * math.sin(a), 0.125)], 0.003, 4, 0), CROMO)) for a in np.arange(5) * PI / 5]; ps.append((tubo([(0.14, 0, 0.03), (0.5, 0.2, 0.008), (0.9, 0.1, 0.008), (1.5, 0.35, 0.008)], 0.006, 5, 6), PRETO)); grava("f02_fogueira", ps)


def apito():
    """apito de juiz com cordão, pendurado pela argola na origem"""
    C1.cena_nova(); v, f = girar(torno([(0, -0.011), (0.0150, -0.011), (0.0165, -0.009), (0.0165, 0.009), (0.0150, 0.011), (0, 0.011)], n=30), Y, 90); o = np.array([0, 0, -0.33]); ps = [((v + o, f), CROMO), (caixa(o + [0, -0.024, 0.0095], (0.018, 0.040, 0.013)), CROMO), (caixa(o + [0, -0.012, 0.0175], (0.012, 0.010, 0.003)), PRETO), (anel(o + [0, 0.020, 0.004], (1, 0, 0), 0.006, 0.0012, 5, 14), CROMO)]
    ps.append((tubo([o + [0, 0.026, 0.004], (0.035, 0.012, -0.20), (0.030, 0, -0.04), (0, 0, 0), (-0.030, 0, -0.04), (-0.035, 0.012, -0.20), o + [0, 0.026, 0.004]], 0.0028, 6, 6), "liso|c0342a|0.8|0|0")); grava("f02_apito", ps)


def tablet():
    """tablet da T.U.R., deitado; tela para cima (+Z), topo em +Y"""
    C1.cena_nova(); c = C2.Campo((-0.17, -0.12, -0.01), (0.17, 0.12, 0.04), 0.0032); c.une(C2.caixa((0, 0, 0.011), (0.138, 0.094, 0.010), None, 0.012)); [c.une(C2.elip((x, y, 0.011), (0.022, 0.022, 0.013)), 0.012) for x in (-0.136, 0.136) for y in (-0.092, 0.092)]; ps = [(malha_de(c, 1800), "liso|3a4038|0.7|0|0"), (caixa((0, 0, 0.0205), (0.250, 0.166, 0.004)), "liso|0a0c0e|0.15|0.1|0"), (caixa((0.133, 0, 0.0215), (0.008, 0.030, 0.003)), "liso|b8bcb8|0.4|0.3|0")]; ps.append((caixa((0.142, 0.05, 0.012), (0.006, 0.034, 0.008)), "liso|c0342a|0.5|0|0")); grava("f02_tablet", ps)


def lampiao():
    C1.cena_nova(); v = "liso|3f6a4a|0.35|0.3|0"; ps = [(torno([(0, 0), (0.082, 0), (0.086, 0.012), (0.086, 0.075), (0.050, 0.100), (0.034, 0.112), (0, 0.112)], n=30), v), (torno([(0.062, 0.120), (0.062, 0.128), (0, 0.128)], n=28), CROMO), (torno([(0.060, 0.128), (0.064, 0.18), (0.060, 0.232), (0.057, 0.232), (0.061, 0.18), (0.057, 0.128)], n=28), "liso|f6e8c8|0.15|0|0.9"), (torno([(0, 0.150), (0.016, 0.152), (0.020, 0.172), (0.014, 0.196), (0, 0.200)], n=16), "liso|ffe0a0|0.5|0|6"), (torno([(0.086, 0.232), (0.088, 0.240), (0.050, 0.266), (0.030, 0.290), (0, 0.292)], n=30), v)]; ps += [(tubo([(0.066 * math.cos(a), 0.066 * math.sin(a), 0.122), (0.066 * math.cos(a), 0.066 * math.sin(a), 0.236)], 0.0024, 5, 0), CROMO) for a in np.arange(4) * PI / 2 + 0.4]; ps.append((tubo([(0.088, 0, 0.238), (0.094, 0, 0.34), (0, 0, 0.42), (-0.094, 0, 0.34), (-0.088, 0, 0.238)], 0.0030, 6, 6), CROMO)); grava("f02_lampiao", ps)


def prato():
    C1.cena_nova(); grava("f02_prato", [(torno([(0, 0.004), (0.070, 0.004), (0.090, 0.014), (0.118, 0.022), (0.120, 0.026), (0.088, 0.019), (0.068, 0.009), (0, 0.009)], n=40), "liso|f2f0e8|0.2|0|0"), (anel((0, 0, 0.0245), (0, 0, 1), 0.119, 0.0026, 6, 44), "liso|2a4a80|0.25|0|0")])


def caneca():
    C1.cena_nova(); a = "liso|3a68a8|0.22|0|0"; ps = [(torno([(0, 0), (0.038, 0), (0.041, 0.004), (0.042, 0.078), (0.0385, 0.078), (0.0375, 0.006), (0, 0.006)], n=32), a), (anel((0, 0, 0.078), (0, 0, 1), 0.0405, 0.0022, 6, 34), "liso|16181c|0.3|0|0"), (tubo([(0, 0.041, 0.064), (0, 0.068, 0.060), (0, 0.070, 0.026), (0, 0.041, 0.018)], 0.0045, 7, 5), a), (torno([(0, 0.058), (0.0378, 0.058)], n=28), "liso|2a1810|0.15|0|0")]; grava("f02_caneca", ps)


def _colchao(nome, forma, cor):
    """colchonete de 1,9 x 0,8 x 0,16; forma = quem deitou (afundado)"""
    C1.cena_nova(); nx, ny = 44, 100; X_, Y_ = np.meshgrid(np.linspace(-0.40, 0.40, nx), np.linspace(-0.95, 0.95, ny)); P = np.stack([X_, Y_], -1).reshape(-1, 2)
    def cap(a, b, r): a, b = np.array(a), np.array(b); t = np.clip(((P - a) @ (b - a)) / max(1e-9, (b - a) @ (b - a)), 0, 1); return np.linalg.norm(P - a - t[:, None] * (b - a), axis=1) - r
    bd = np.minimum(0.40 - np.abs(P[:, 0]), 0.95 - np.abs(P[:, 1])); z = 0.16 - 0.05 * np.clip(1 - bd / 0.05, 0, 1) ** 2 + 0.004 * np.sin(P[:, 1] * 33) * np.clip(bd / 0.1, 0, 1)
    if forma: d = np.minimum.reduce([cap(a, b, r) for a, b, r in forma]); z -= 0.075 * np.clip(0.5 - d / 0.05, 0, 1) ** 1.5 * np.clip(bd / 0.05, 0, 1)
    V = np.column_stack([P, z]); F = [[j * nx + i, j * nx + i + 1, (j + 1) * nx + i + 1, (j + 1) * nx + i] for j in range(ny - 1) for i in range(nx - 1)]; pr = [i for i in range(nx)] + [(j + 1) * nx - 1 for j in range(1, ny)] + [(ny - 1) * nx + i for i in range(nx - 2, -1, -1)] + [j * nx for j in range(ny - 2, 0, -1)]; n = len(V); V = np.vstack([V, V[pr] * [1, 1, 0]]); k = len(pr); F += [[pr[(i + 1) % k], pr[i], n + i, n + (i + 1) % k] for i in range(k)]
    ps = [((V, F), "uvn|rough_linen|0.5|%s|1|0" % cor)]; ps += [(tubo([(x * 0.402, -0.95, zz), (x * 0.402, 0.95, zz)], 0.006, 5, 0), "liso|e8e4d8|0.8|0|0") for x in (-1, 1) for zz in (0.012, 0.108)]
    if not forma: ps.append((tubo([(-0.41, -0.35, 0.10), (-0.36, -0.35, 0.166), (0.36, -0.35, 0.166), (0.41, -0.35, 0.10)], 0.008, 5, 0), "liso|c8b060|0.7|0|0")); ps.append((tubo([(-0.41, 0.35, 0.10), (-0.36, 0.35, 0.166), (0.36, 0.35, 0.166), (0.41, 0.35, 0.10)], 0.008, 5, 0), "liso|c8b060|0.7|0|0"))
    grava(nome, ps)


def colchoes():
    a = [((0, 0.70), (0, 0.76), 0.095), ((0, 0.42), (0, 0.16), 0.165), ((-0.20, 0.44), (0.20, 0.44), 0.075)]
    _colchao("f02_colchao_1", a + [((-0.09, 0.02), (-0.12, -0.72), 0.075), ((0.09, 0.02), (0.13, -0.72), 0.075), ((-0.24, 0.42), (-0.29, -0.04), 0.05), ((0.24, 0.42), (0.29, -0.04), 0.05)], "3f6a9a")
    _colchao("f02_colchao_2", [((0.05, 0.66), (0.07, 0.72), 0.095), ((0.04, 0.40), (-0.02, 0.08), 0.15), ((-0.04, 0.0), (0.20, -0.28), 0.085), ((0.20, -0.28), (-0.04, -0.62), 0.07), ((-0.04, 0.0), (0.16, -0.36), 0.085), ((0.02, 0.44), (0.24, 0.52), 0.05), ((0.24, 0.52), (0.10, 0.66), 0.045)], "9a4a3a")
    _colchao("f02_colchao_3", a + [((-0.08, 0.02), (-0.22, -0.66), 0.075), ((0.08, 0.02), (0.22, -0.66), 0.075), ((-0.22, 0.44), (-0.32, 0.72), 0.05), ((0.22, 0.44), (0.32, 0.72), 0.05)], "4a7a52"); _colchao("f02_colchao_novo", None, "d8486a")


TODOS = dict(tabela=tabela, fogueira=fogueira, apito=apito, tablet=tablet, lampiao=lampiao, prato=prato, caneca=caneca, colchoes=colchoes)
if __name__ == "__main__":
    import traceback
    for n in ([x for x in sys.argv[sys.argv.index("--") + 1:]] if "--" in sys.argv else []) or list(TODOS):
        try: TODOS[n]()
        except Exception: traceback.print_exc(); print("[cri4] FALHOU", n, flush=True)
