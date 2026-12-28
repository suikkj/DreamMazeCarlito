# -*- coding: utf-8 -*-
"""Peças do parque do Fliperama: cavalo de carrossel (3), pino e bola de boliche, carrinho de bate-bate.   Saída: assets/fita02/mod/f02_*.glb
  blender -b --factory-startup --python tools/fita02/blender/cri4_parque.py -- [cavalo pino bola carrinho]"""
import os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from cri4_kit import *
import cri2_comum as C2


def grava(nome, partes, previa=True):
    """junta peças paradas num GLB (sem esqueleto). partes = [(vf, material)]"""
    V, F, U, M, d, ms = [], [], [], [], 0, []
    for (v, f), m in partes:
        v = np.asarray(v)
        if m not in ms: ms.append(m)
        V.append(v); F += [[i + d for i in x] for x in f]; M += [ms.index(m)] * len(f); U.append(tri_uv(v, f, 1.0)); d += len(v)
    o = objeto(nome, np.concatenate(V), F, np.concatenate(U))
    for x in ms: o.data.materials.append(mat(x))
    o.data.polygons.foreach_set("material_index", M); o.data.set_sharp_from_angle(angle=math.radians(42))
    if previa: C2.RASC = PREV + "/t_" + nome; C2.ver("%s/%s.jpg" % (PREV, nome), [o], ((25, 12), (110, 10)), 460, amostras=14)
    for x in bpy.context.scene.objects: x.select_set(x is o)
    bpy.context.view_layer.objects.active = o; bpy.ops.export_scene.gltf(filepath="%s/%s.glb" % (MOD, nome), export_format="GLB", use_selection=True, export_yup=True, export_apply=True, export_animations=False, export_cameras=False, export_lights=False); print("[cri4] %s tris=%d" % (nome, sum(len(q) - 2 for q in F)), flush=True)


def malha_de(c, tris):
    o = c.malha("m"); C2.dizima(o, tris) if C2.ntris(o) > tris else None; v, f = C1.ler_co(o.data), C1.lista_faces(*C1.ler_faces(o.data)); apagar(o)
    vol = sum(float(np.dot(v[q[0]], np.cross(v[q[i]], v[q[i + 1]]))) for q in f for i in range(1, len(q) - 1)); return (v, f) if vol > 0 else (v, [q[::-1] for q in f])      # o campo as vezes sai do avesso


def cavalo(nome, pelo, crina, sela, manta, sem):
    C1.cena_nova(); g = np.random.default_rng(sem); c = C2.Campo((-0.32, -0.86, 0.10), (0.32, 0.86, 1.70), 0.009)
    c.une(C2.elip((0, 0.02, 0.93), (0.170, 0.40, 0.180))); c.une(C2.elip((0, -0.28, 0.97), (0.155, 0.18, 0.200)), 0.10); c.une(C2.elip((0, 0.31, 0.97), (0.168, 0.18, 0.190)), 0.10)
    c.une(C2.tubo([(0, -0.34, 1.05), (0, -0.46, 1.23), (0, -0.50, 1.38)], [0.125, 0.092, 0.075], 0.05), 0.10); c.une(C2.tubo([(0, -0.48, 1.42), (0, -0.59, 1.36), (0, -0.72, 1.25)], [0.082, 0.066, 0.047], 0.04), 0.05); c.une(C2.elip((0, -0.55, 1.33), (0.060, 0.080, 0.080)), 0.05); c.une(C2.elip((0, -0.745, 1.235), (0.044, 0.038, 0.042)), 0.03)
    for s in (1, -1): c.une(C2.cone_r((0.038 * s, -0.47, 1.47), (0.052 * s, -0.455, 1.57), 0.026, 0.007), 0.02); c.une(C2.elip((0.050 * s, -0.575, 1.41), (0.020, 0.028, 0.018)), 0.02); c.tira(C2.elip((0.036 * s, -0.768, 1.245), (0.010, 0.012, 0.012)), 0.01)
    pernas = ([(0.095, -0.30, 0.90), (0.100, -0.52, 0.72), (0.100, -0.44, 0.47)], [(-0.095, -0.30, 0.90), (-0.100, -0.47, 0.66), (-0.100, -0.64, 0.46)], [(0.100, 0.36, 0.90), (0.105, 0.44, 0.63), (0.105, 0.66, 0.46)], [(-0.100, 0.36, 0.90), (-0.105, 0.40, 0.60), (-0.105, 0.56, 0.36)])
    for p in pernas: c.une(C2.tubo(p, [0.082, 0.045, 0.034], 0.03), 0.07); c.une(C2.elip(p[1], (0.048, 0.052, 0.052)), 0.03)
    v, f = malha_de(c, 6000); ps = [((v, f), "liso|%s|0.22|0|0" % pelo)]; T = Tela(v, f); n = T.normais(v); ou = "liso|d0a24a|0.25|0.7|0"; cr = "liso|%s|0.35|0|0" % crina
    for p in pernas:
        a, b = np.array(p[1]), np.array(p[2]); d = norma(b - a); u = norma(np.cross(d, [1, 0, 0])); w_ = np.cross(d, u); ps.append((loft([[b + d * t + r * (math.cos(q) * u + math.sin(q) * w_) for q in np.arange(16) * TAU / 16] for t, r in ((-0.012, 0.034), (0.0, 0.041), (0.050, 0.055), (0.056, 0.050))], True, (True, True)), ou))
    for i in range(26):      # crina
        t = i / 25; b = np.array([0, np.interp(t, [0, 0.3, 1], [-0.52, -0.42, -0.22]), np.interp(t, [0, 0.3, 1], [1.50, 1.38, 1.13])]); s = 1 if i % 3 else -1; L = 0.13 + 0.05 * math.sin(t * PI); ps.append((tubo([b, b + [s * 0.05, 0.05, 0.015], b + [s * 0.10, 0.10, -L * 0.5], b + [s * (0.115 + g.uniform(-0.02, 0.02)), 0.15, -L]], [0.020, 0.024, 0.018, 0.004], 5, 3, achata=0.55), cr))
    for i in range(3): ps.append((tubo([(0.0, -0.53, 1.50), (0.02 * (i - 1), -0.60, 1.49), (0.030 * (i - 1), -0.655, 1.41)], [0.018, 0.018, 0.004], 5, 3, achata=0.6), cr))
    for i in range(9): x = (i - 4) * 0.014; ps.append((tubo([(x * 0.3, 0.47, 1.04), (x, 0.60, 1.05), (x * 1.8, 0.71, 0.88), (x * 1.4, 0.74, 0.66 + 0.03 * (i % 3)), (x, 0.80, 0.55)], [0.020, 0.030, 0.034, 0.024, 0.005], 5, 3, achata=0.6), cr))
    def casca(pred, off, m):
        k = pred(v); fs = [q for q in f if all(k[i] for i in q)]; us = np.unique(np.concatenate(fs)); mp = -np.ones(len(v), int); mp[us] = np.arange(len(us)); a, b = v[us] + n[us] * off, [[int(mp[i]) for i in q] for q in fs]; t = Tela(a, b)
        for l in t.bordas():
            l = np.array(l); q = a[l]
            for _ in range(14): q = q * 0.5 + (np.roll(q, 1, 0) + np.roll(q, -1, 0)) * 0.25
            a[l] = q; ps.append((tubo(q[:: max(1, len(q) // 36)], 0.0075, 5, 0, True), ou))
        ps.append(((a, b), m))
    casca(lambda v: (np.abs(v[:, 1] + 0.01) < 0.24 + 0.05 * np.cos(v[:, 2] * 40)) & (v[:, 2] > 0.86), 0.010, "liso|%s|0.4|0|0" % manta); casca(lambda v: (np.abs(v[:, 1] + 0.35) < 0.055) & (v[:, 2] > 0.60) & (v[:, 2] < 1.20), 0.009, "liso|%s|0.35|0|0" % sela)
    s = C2.Campo((-0.22, -0.30, 1.00), (0.22, 0.32, 1.36), 0.008); s.une(C2.elip((0, 0.0, 1.115), (0.140, 0.190, 0.045))); s.une(C2.elip((0, 0.165, 1.165), (0.125, 0.045, 0.085)), 0.05); s.une(C2.elip((0, -0.150, 1.150), (0.060, 0.035, 0.065)), 0.04); ps.append((malha_de(s, 1800), "liso|%s|0.28|0|0" % sela))
    for a, r in (((0, -0.655, 1.300), 0.062), ((0, -0.555, 1.375), 0.086)):      # cabeçada
        d = norma(np.array([0, -0.72, 1.25]) - np.array([0, -0.48, 1.42])); u = np.array([1.0, 0, 0]); w_ = np.cross(d, u); ps.append((tubo([np.array(a) + r * (0.92 * math.cos(q) * u + 1.02 * math.sin(q) * w_) for q in np.arange(20) * TAU / 20], 0.0075, 6, 1, True, 0.5), "liso|%s|0.35|0|0" % sela))
    for s_ in (1, -1): ps.append((tubo([(0.052 * s_, -0.655, 1.292), (0.11 * s_, -0.42, 1.16), (0.07 * s_, -0.16, 1.17)], 0.0065, 6, 6, achata=0.4), "liso|%s|0.35|0|0" % sela)); ps.append((esfera((0.066 * s_, -0.578, 1.408), (0.010, 0.016, 0.015), 12, 8), "liso|0a0808|0.05|0|0")); ps.append((esfera((0.130 * s_, -0.40, 1.07), 0.030, 12, 8), ou)); ps.append((esfera((0.165 * s_, -0.35, 0.95), 0.022, 10, 7), "liso|b02a34|0.3|0|0"))
    grava(nome, ps)      # o varão entra no jogo: ele gira com o cavalo


def pino():
    C1.cena_nova(); pf = [(0.0, 0.0), (0.0258, 0.0), (0.0290, 0.006), (0.0360, 0.030), (0.0520, 0.080), (0.0604, 0.114), (0.0580, 0.145), (0.0460, 0.188), (0.0300, 0.228), (0.0232, 0.254), (0.0250, 0.280), (0.0310, 0.318), (0.0322, 0.343), (0.0280, 0.366), (0.0170, 0.380), (0.0, 0.384)]
    q = np.array(pf); t = np.linspace(0, len(q) - 1, 60); r = np.stack([np.interp(t, np.arange(len(q)), q[:, k]) for k in (0, 1)], 1); r[1:-1] = (r[:-2] + 2 * r[1:-1] + r[2:]) / 4; an = [(max(a, 0.0), z) for a, z in r]; ps = [(torno(an, n=28), "liso|efe9da|0.18|0|0")]
    for z in (0.246, 0.266): rr = np.interp(z, r[8:, 1], r[8:, 0]); ps.append((torno([(rr + 0.0002, z - 0.006), (rr + 0.0012, z), (rr + 0.0002, z + 0.006)], n=28), "liso|b3262c|0.2|0|0"))
    grava("f02_pino", ps)


def bola():
    C1.cena_nova(); R = 0.108; ps = [(esfera((0, 0, R), R, 36, 22), "liso|e8e8e8|0.07|0|0")]
    for x, y, r in ((-0.013, 0.012, 0.0125), (0.013, 0.012, 0.0125), (0.0, -0.036, 0.0145)): z = math.sqrt(R * R - x * x - y * y); d = np.array([x, y, z]) / R; u = norma(np.cross(d, [0, 1, 0])); w_ = np.cross(d, u); ps.append((loft([[np.array([0, 0, R]) + d * (R + h) + rr * (math.cos(a) * u + math.sin(a) * w_) for a in np.arange(16) * TAU / 16] for h, rr in ((-0.0020, r), (0.0006, r * 0.97), (0.0006, r * 0.5))], True, (False, True)), "liso|0a0a0a|0.9|0|0"))
    grava("f02_bola_boliche", ps)


def carrinho():
    C1.cena_nova(); c = C2.Campo((-0.72, -1.05, 0.05), (0.72, 1.05, 1.15), 0.014); c.une(C2.caixa((0, 0.02, 0.33), (0.43, 0.78, 0.17), None, 0.15)); c.une(C2.elip((0, -0.52, 0.47), (0.38, 0.36, 0.20)), 0.14); c.une(C2.caixa((0, 0.66, 0.62), (0.40, 0.11, 0.31), None, 0.09), 0.12); c.tira(C2.caixa((0, 0.14, 0.72), (0.30, 0.38, 0.33), None, 0.09), 0.05); v = malha_de(c, 9000); ps = [(v, "liso|ffffff|0.16|0|0")]
    w_, l_ = 0.55, 0.92; q = []
    for i in range(72): a = i * TAU / 72; ca, sa = math.cos(a), math.sin(a); e = 0.42; q.append([w_ * abs(ca) ** e * np.sign(ca), 0.02 + l_ * abs(sa) ** e * np.sign(sa), 0.235])
    ps.append((tubo(q, 0.092, 14, 0, True), "liso|17181a|0.62|0|0"))
    for z in (0.200, 0.270): ps.append((tubo([[x * 1.165, 0.02 + (y - 0.02) * 1.098, z] for x, y, _ in q], 0.006, 5, 0, True), "liso|c8c8c0|0.3|0.6|0"))
    s = C2.Campo((-0.36, 0.10, 0.20), (0.36, 0.72, 0.98), 0.012); s.une(C2.caixa((0, 0.30, 0.38), (0.27, 0.21, 0.08), None, 0.06)); s.une(C2.caixa((0, 0.52, 0.62), (0.27, 0.065, 0.26), None, 0.05), 0.05); ps.append((malha_de(s, 1800), "liso|2a1c1a|0.45|0|0"))
    ps.append((tubo([(0, -0.30, 0.52), (0, -0.10, 0.70)], 0.017, 10, 0), "liso|b8b8b0|0.3|0.7|0")); d = norma(np.array([0, 0.20, 0.18])); u = np.array([1.0, 0, 0]); n = np.cross(d, u); ct = np.array([0, -0.09, 0.71]); ps.append((tubo([ct + 0.150 * (math.cos(a) * u + math.sin(a) * n) for a in np.arange(24) * TAU / 24], 0.014, 8, 1, True), "liso|1c1c1e|0.4|0|0")); ps += [(tubo([ct, ct + 0.150 * (math.cos(a) * u + math.sin(a) * n)], 0.009, 7, 0), "liso|b8b8b0|0.3|0.7|0") for a in (0.5, 2.6, 4.7)]
    for x in (-0.24, 0.24): e = esfera((x, -0.800, 0.47), (0.070, 0.045, 0.070), 18, 10); ps.append((e, "liso|fff2cc|0.2|0|2.5")); ps.append((tubo([[x + 0.074 * math.cos(a), -0.800, 0.47 + 0.074 * math.sin(a)] for a in np.arange(20) * TAU / 20], 0.011, 7, 1, True), "liso|c8c8c0|0.25|0.7|0"))
    ps.append((tubo([(0, 0.80, 0.30), (0, 0.80, 2.96)], 0.019, 10, 0), "liso|9a9a94|0.35|0.7|0")); ps.append((tubo([(0, 0.80, 2.92), (0, 0.74, 3.04), (0, 0.92, 3.10)], [0.012, 0.010, 0.006], 7, 4), "liso|b08a3c|0.3|0.7|0")); ps.append((loft([[(sx * 0.10 + 0.10 * math.cos(a) * 0.0 + x, -0.905 + 0.0, 0.40 + z) for x, z in ((0.0, -0.05), (0.09, -0.05), (0.09, 0.05), (0.0, 0.05))] for sx, a in ((-0.9, 0), (0.0, 0))], True, (True, True)), "liso|efe8d6|0.4|0|0")) if False else None
    grava("f02_batebate", ps)


if __name__ == "__main__":
    a = [x for x in (sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else [])] or ["cavalo", "pino", "bola", "carrinho"]
    if "cavalo" in a: cavalo("f02_cavalo_1", "f0eadf", "d8b45a", "a02430", "2f5f8a", 1); cavalo("f02_cavalo_2", "3a2c26", "e8dcc4", "2f6a5a", "c08a2c", 2); cavalo("f02_cavalo_3", "c9a58a", "4a2a1c", "30406a", "a83a4a", 3)
    if "pino" in a: pino()
    if "bola" in a: bola()
    if "carrinho" in a: carrinho()
