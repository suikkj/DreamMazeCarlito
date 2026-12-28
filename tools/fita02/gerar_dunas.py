# -*- coding: utf-8 -*-
"""Dunas da Praia (andar 10): terreno com corredores escavados, cercas pelo contorno, capim e trigo.
  C:/Python312/python.exe tools/fita02/gerar_dunas.py [--previa arquivo.png]
Sai: assets/fita02/mod/f02_dunas.glb (pedacos d_X_Z, cor do vertice R=pisado G=capim B=molhado) e data/fita02/praia.json
(alturas de 1 em 1 m para a colisao, cercas, tufos, trigo). Eixos do Godot: +Z sul (mar), +X leste."""
import base64, json, math, os, struct, sys
import numpy as np
from scipy import ndimage as nd

RAIZ = os.path.abspath(os.path.join(os.path.dirname(os.path.abspath(__file__)), "../.."))
X0, X1, Z0, Z1, C = -116.0, 116.0, -88.0, 50.0, 0.5
g = np.random.default_rng(1010)
NX, NZ = int((X1 - X0) / C) + 1, int((Z1 - Z0) / C) + 1
xx, zz = np.meshgrid(np.linspace(X0, X1, NX), np.linspace(Z0, Z1, NZ))

# ------------------------------------------------------------------ caminhos: [pontos (x, z, altura)], raio, nome
CAM = [
    ("trilha", 2.1, [(-12, 8, .28), (-12, 0, .35), (-19, -9, .5), (-9, -19, .7), (-17, -30, .9), (-12, -40, 1.2), (-12, -47, 3.2)]),
    ("farol", 8.2, [(-12, -54, 3.2), (-12, -54.01, 3.2)]),
    ("ramal", 1.8, [(-17, -30, .9), (-26, -27, .9), (-36, -20, .8)]),
    ("barraca", 5.0, [(-36, -20, .8), (-36, -20.01, .8)]),
    ("ramal2", 1.8, [(-36, -20, .8), (-44, -30, .9), (-54, -42, .9)]),
    ("marco", 9.0, [(-54, -42, .9), (-54, -42.01, .9)]),
    ("oeste", 1.8, [(-54, -42, .9), (-60, -26, .8), (-57, -10, .5), (-57, 8, .28)]),
    ("s", 1.9, [(-6, -54, 3.2), (4, -52, 2.4), (14, -50, 1.5)]),
    ("a", 2.7, [(14, -50, 1.5), (14, -50.01, 1.5)]),
    ("sino", 1.6, [(14, -50, 1.5), (15, -58, 1.6), (23, -64, 1.8), (31, -65, 1.8)]),
    ("sino_f", 2.7, [(31.5, -65, 1.8), (31.5, -65.01, 1.8)]),
    ("portas", 1.6, [(14, -50, 1.5), (17, -42, 1.4), (20, -37.5, 1.4)]),
    ("portas_f", 3.0, [(20, -37.5, 1.4), (20, -37.51, 1.4)]),
    ("trigo", 2.6, [(14, -50, 1.5), (22, -52, 1.4), (31, -50, 1.4), (40, -46, 1.4)]),
    ("b", 2.9, [(40, -46, 1.4), (40, -46.01, 1.4)]),
    ("agua", 1.7, [(40, -46, 1.4), (38, -37, 1.02), (31, -29, 1.0), (18, -28, 1.0), (9, -32, 1.05), (4, -40, 1.7), (3, -46, 2.1), (4, -52, 2.4)]),
    ("espelho", 1.6, [(40, -46, 1.4), (44, -55, 1.5), (51, -61, 1.6), (57.5, -63.5, 1.6)]),
    ("vozes", 1.7, [(40, -46, 1.4), (48, -45, 1.4), (56, -47, 1.5), (63, -42, 1.5), (64, -34, 1.4)]),
    ("c", 2.9, [(64, -34, 1.4), (64, -34.01, 1.4)]),
    ("poco", 1.6, [(64, -34, 1.4), (72, -37, 1.5), (78, -43, 1.6)]),
    ("poco_f", 2.9, [(78.5, -43.5, 1.6), (78.5, -43.51, 1.6)]),
    ("escada", 1.6, [(64, -34, 1.4), (57, -31, 1.4), (50, -32, 1.4)]),
    ("semceu", 1.7, [(64, -34, 1.4), (66, -25, 1.3), (61, -17, 1.2), (52, -15, 1.1)]),
    ("d", 2.6, [(52, -15, 1.1), (52, -15.01, 1.1)]),
    ("frio", 1.6, [(52, -15, 1.1), (42, -17, 1.1), (13, -17, 1.1)]),
    ("estreito", 0.34, [(52, -15, 1.1), (55, -8, 1.4), (62, -4, 1.95)]),
    ("poca", 8.4, [(71, -4, 2.0), (71, -4.01, 2.0)]),
    ("desce", 1.7, [(71, 0, 2.0), (71, 9, 2.0)]),
]


def ruido(px, sem, ox=0.0, oz=0.0, ax=1.0):
    q = np.random.default_rng(sem).random((64, 64)); u, v = ((xx + ox) / px * ax) % 64, ((zz + oz) / px) % 64
    return nd.map_coordinates(q, [v, u], order=3, mode="grid-wrap") * 2 - 1


def fbm(px, sem, o=4): return sum(ruido(px / 2 ** k, sem + k) * 0.5 ** k for k in range(o)) / 1.9
def passo(a, b, x): t = np.clip((x - a) / (b - a), 0, 1); return t * t * (3 - 2 * t)


def ate_linha(pts):
    """distancia ao eixo e altura ali"""
    D, H = np.full(xx.shape, 1e9), np.zeros(xx.shape)
    for (ax, az, ah), (bx, bz, bh) in zip(pts[:-1], pts[1:]):
        vx, vz = bx - ax, bz - az; t = np.clip(((xx - ax) * vx + (zz - az) * vz) / max(vx * vx + vz * vz, 1e-9), 0, 1); d = np.hypot(xx - ax - t * vx, zz - az - t * vz); m = d < D; D[m] = d[m]; H[m] = (ah + (bh - ah) * t)[m]
    return D, H


d = np.full(xx.shape, 1e9); peso = np.zeros(xx.shape); piso = np.zeros(xx.shape); eixo = np.full(xx.shape, 1e9); por_nome = {}
for nome, r, pts in CAM:
    D, H = ate_linha(pts); por_nome[nome] = D; q = D - r; d = np.minimum(d, q); w = np.exp(-np.clip(q, -6, 60) / 0.7); piso += w * H; peso += w
    if r < 2.4: eixo = np.minimum(eixo, D)
piso /= peso
torto = 0.30 * ruido(3.1, 5) + 0.16 * ruido(1.3, 6); livre = (por_nome["estreito"] < 2.2) & (por_nome["d"] > 3.0) & (por_nome["poca"] > 9.0)
d = d + np.where(livre, 0, torto)

# dunas: cristas transversais ao vento, mais altas no fundo e nas pontas
v_ = (zz + 0.28 * xx) / 15.0 + 0.55 * fbm(38, 21, 2); cr = np.mod(v_, 1.0); crista = np.where(cr < 0.68, cr / 0.68, (1 - cr) / 0.32) ** 1.25
H = 3.0 + 1.25 * crista + 1.25 * fbm(26, 31, 3); borda = np.maximum(passo(84, 106, np.abs(xx)), passo(-68, -82, zz)); H += 4.4 * borda * (0.75 + 0.45 * fbm(17, 41, 2)); H += 1.5 * passo(18, 8, np.hypot(xx + 12, zz + 54))
perto = passo(7.4, -5.0, zz); H = 1.05 + (H - 1.05) * perto; H = np.maximum(H, (piso + 0.9) * passo(8, 3, zz) * passo(8.0, 3.0, d))
dh = d - 0.75 * np.exp(-(por_nome["estreito"] / 2.2) ** 4); S = 1 - np.exp(-(np.clip(dh - 0.15, 0, None) / 1.75) ** 1.25); h = piso + (H - piso) * S
h -= 0.09 * np.exp(-(eixo / 0.75) ** 2) * (d < 0.6); h += 0.035 * fbm(2.2, 51, 2) + 0.020 * ruido(0.9, 52)
# a poca: bacia oval funda no meio
pc = (73.0, -5.2); el = np.hypot((xx - pc[0]) / 5.6, (zz - pc[1]) / 4.6) + 0.10 * ruido(2.4, 61); h -= 1.05 * np.clip(1 - el ** 2, 0, 1) ** 0.8 * (el < 1)
# clareira do marco: lisa onde a areia vai escorrer
c8 = (-54.0, -41.0); q8 = np.hypot(xx - c8[0], zz - c8[1]); h = np.where(q8 < 6, 0.90 + (h - 0.90) * passo(3.4, 6.0, q8), h)
# do calcadao para o sul
sul = 0.34 - 0.62 * passo(23, 47, zz) - 0.35 * passo(46, 50, zz) + 0.075 * fbm(4.5, 71, 3) + 0.05 * ruido(1.6, 72); sul += 0.5 * np.exp(-(((xx - 48) / 5.0) ** 2 + ((zz - 38.5) / 2.2) ** 2)) + 1.6 * passo(92, 108, np.abs(xx)) * passo(22, 30, zz) * (0.8 + 0.5 * fbm(9, 73, 2))
h = np.where(zz > 7.30, -0.28, h); h = np.where(zz > 22.2, sul, h)

pis = np.clip(1 - np.clip(d + 0.4, 0, 1.2) / 1.2, 0, 1) * (zz < 7.3) + (zz > 22) * 0.45 * passo(0.1, 0.6, ruido(5, 81) * 0.5 + 0.5)
cap = passo(0.9, 2.2, d) * passo(-0.25, 0.35, fbm(8, 91, 3) + 0.45 * crista) * (zz < 6.5) * (1 - 0.4 * borda); mol = np.maximum(passo(40.5, 45.5, zz + 0.9 * ruido(6, 95)), passo(1.75, 1.0, el) * (zz < 7) * (np.abs(xx - pc[0]) < 11))

# ------------------------------------------------------------------ malha
def buraco(x, z): return -28 < x < -24 and 8 < z < 16


gz, gx = np.gradient(h, C); N = np.dstack([-gx, np.ones_like(h), -gz]); N /= np.linalg.norm(N, axis=2, keepdims=True); COR = (np.clip(np.dstack([pis, cap, mol, np.ones_like(h)]), 0, 1) * 255).astype(np.uint8)
js = {"asset": {"version": "2.0", "generator": "gerar_dunas"}, "scene": 0, "scenes": [{"nodes": []}], "nodes": [], "meshes": [], "accessors": [], "bufferViews": [], "materials": [{"name": "areia"}]}; bb = b""


def poe(a, tipo, comp, alvo, mm=False, nor=False):
    global bb
    b = a.tobytes(); js["bufferViews"].append({"buffer": 0, "byteOffset": len(bb), "byteLength": len(b), "target": alvo}); bb += b + b"\0" * (-len(b) % 4); q = {"bufferView": len(js["bufferViews"]) - 1, "componentType": comp, "count": len(a), "type": tipo}
    if mm: q["min"], q["max"] = [float(x) for x in a.min(0)], [float(x) for x in a.max(0)]
    if nor: q["normalized"] = True
    js["accessors"].append(q); return len(js["accessors"]) - 1


PED = 58; tris = 0
for j0 in range(0, NZ - 1, PED):
    for i0 in range(0, NX - 1, PED):
        j1, i1 = min(NZ - 1, j0 + PED), min(NX - 1, i0 + PED); s = np.s_[j0:j1 + 1, i0:i1 + 1]; w = i1 - i0 + 1
        P = np.stack([xx[s], h[s], zz[s]], -1).reshape(-1, 3).astype(np.float32); I = []
        for j in range(j1 - j0):
            for i in range(i1 - i0):
                a = j * w + i; x, z = X0 + (i0 + i + 0.5) * C, Z0 + (j0 + j + 0.5) * C
                if buraco(x, z): continue
                I += [a, a + w, a + 1, a + 1, a + w, a + w + 1] if abs(h[j0 + j, i0 + i] - h[j0 + j + 1, i0 + i + 1]) > abs(h[j0 + j + 1, i0 + i] - h[j0 + j, i0 + i + 1]) else [a, a + w, a + w + 1, a, a + w + 1, a + 1]
        I = np.array(I, np.uint16); tris += len(I) // 3
        js["meshes"].append({"name": "d_%d_%d" % (i0 // PED, j0 // PED), "primitives": [{"attributes": {"POSITION": poe(P, "VEC3", 5126, 34962, True), "NORMAL": poe(N[s].reshape(-1, 3).astype(np.float32), "VEC3", 5126, 34962), "COLOR_0": poe(COR[s].reshape(-1, 4), "VEC4", 5121, 34962, nor=True)}, "indices": poe(I, "SCALAR", 5123, 34963), "material": 0}]})
        js["nodes"].append({"name": js["meshes"][-1]["name"], "mesh": len(js["meshes"]) - 1}); js["scenes"][0]["nodes"].append(len(js["nodes"]) - 1)
js["buffers"] = [{"byteLength": len(bb)}]; q = json.dumps(js, separators=(",", ":")).encode(); q += b" " * (-len(q) % 4)
open(RAIZ + "/assets/fita02/mod/f02_dunas.glb", "wb").write(struct.pack("<4sII", b"glTF", 2, 28 + len(q) + len(bb)) + struct.pack("<I4s", len(q), b"JSON") + q + struct.pack("<I4s", len(bb), b"BIN\0") + bb)

# ------------------------------------------------------------------ cercas: contorno d = 0.32 (quadrados marchantes)
def em(x, z): return float(nd.map_coordinates(h, [[(z - Z0) / C], [(x - X0) / C]], order=1)[0])


f = d - 0.32; viz = {}
def liga(p, q):
    p, q = tuple(np.round(p, 4)), tuple(np.round(q, 4))
    if p != q: viz.setdefault(p, []).append(q); viz.setdefault(q, []).append(p)


for j in range(NZ - 1):
    if Z0 + j * C > 6.6: break
    for i in range(NX - 1):
        v = [f[j, i], f[j, i + 1], f[j + 1, i + 1], f[j + 1, i]]
        if min(v) > 0 or max(v) <= 0: continue
        c = [(X0 + i * C, Z0 + j * C), (X0 + (i + 1) * C, Z0 + j * C), (X0 + (i + 1) * C, Z0 + (j + 1) * C), (X0 + i * C, Z0 + (j + 1) * C)]; pt = []
        for k in range(4):
            a, b = v[k], v[(k + 1) % 4]
            if (a > 0) != (b > 0): t = a / (a - b); pt.append((c[k][0] + t * (c[(k + 1) % 4][0] - c[k][0]), c[k][1] + t * (c[(k + 1) % 4][1] - c[k][1])))
        for k in range(0, len(pt) - 1, 2): liga(pt[k], pt[k + 1])
linhas, vistos = [], set()
for ini in sorted(viz, key=lambda p: len(viz[p])):
    if ini in vistos: continue
    l = [ini]; vistos.add(ini)
    while True:
        prox = [q for q in viz[l[-1]] if q not in vistos]
        if not prox: break
        l.append(prox[0]); vistos.add(prox[0])
    if math.dist(l[0], l[-1]) < 0.9 and len(l) > 12: l.append(l[0])
    linhas.append(np.array(l))
def longe(nome, x, z, r): i, j = int(round((x - X0) / C)), int(round((z - Z0) / C)); return por_nome[nome][j, i] > r


cer = []
for l in linhas:
    seg = np.hypot(*np.diff(l, axis=0).T); s = np.r_[0, np.cumsum(seg)]
    if s[-1] < 2.5: continue
    n = max(2, int(round(s[-1] / 1.2))); u = np.linspace(0, s[-1], n + 1); px, pz = np.interp(u, s, l[:, 0]), np.interp(u, s, l[:, 1])
    for k in range(n):
        x, z = (px[k] + px[k + 1]) / 2, (pz[k] + pz[k + 1]) / 2; t = 0
        if not longe("farol", x, z, 9.4): t = 3                                        # em volta do farol: mureta de pedra
        elif not longe("poca", x, z, 9.6): t = 4                                       # em volta da poca: rochas
        elif not longe("estreito", x, z, 1.7) and longe("d", x, z, 2.9): t = 5         # tabuado do corredor estreito
        elif g.random() < 0.10: t = 1 + int(g.random() < 0.35)                         # torta / caida
        cer.append([round(float(a), 3) for a in (px[k], em(px[k], pz[k]), pz[k], px[k + 1], em(px[k + 1], pz[k + 1]), pz[k + 1])] + [t])

# ------------------------------------------------------------------ capim e trigo
def amostra(n, dens, sep):
    x, z = g.uniform(X0 + 3, X1 - 3, n), g.uniform(Z0 + 5, 6.0, n); p = nd.map_coordinates(dens, [(z - Z0) / C, (x - X0) / C], order=1); m = g.random(n) < p; x, z = x[m], z[m]; oc = {}; out = []
    for a, b in zip(x, z):
        k = (int(a / sep), int(b / sep))
        if k in oc: continue
        oc[k] = 1; out.append((a, b))
    return out


tuf = [[round(a, 2), round(em(a, b) - 0.03, 2), round(b, 2), round(float(g.uniform(0, 6.28)), 2), round(float(g.uniform(0.7, 1.35)), 2)] for a, b in amostra(30000, cap * 0.62, 0.62)]
tri = []
D, _ = ate_linha([p for n_, r_, p in CAM if n_ == "trigo"][0])
for _ in range(9000):
    x, z = g.uniform(17.0, 37.5), g.uniform(-55.5, -43); j, i = int(round((z - Z0) / C)), int(round((x - X0) / C)); q = D[j, i]
    if q < 2.75 and (q > 0.42 + 0.25 * math.sin(x * 0.9) or g.random() < 0.10): tri.append([round(x, 2), round(em(x, z) - 0.02, 2), round(z, 2), round(float(g.uniform(0, 6.28)), 2), round(float(g.uniform(0.82, 1.18)), 2)])
H1 = h[::2, ::2].astype("<f4"); json.dump({"x0": X0, "z0": Z0, "nx": H1.shape[1], "nz": H1.shape[0], "alturas": base64.b64encode(H1.tobytes()).decode(), "cerca": cer, "tufos": tuf, "trigo": tri[:2600]}, open(RAIZ + "/data/fita02/praia.json", "w", encoding="utf-8", newline="\n"), separators=(",", ":"))
print("tris", tris, "pedacos", len(js["meshes"]), "cercas", len(cer), {k: sum(c[6] == k for c in cer) for k in range(6)}, "tufos", len(tuf), "trigo", len(tri), "h", round(float(h.min()), 2), round(float(h.max()), 2))

if "--previa" in sys.argv:
    from PIL import Image, ImageDraw
    k = 6; s = np.clip(0.55 + 0.9 * (N[..., 0] * 0.35 - N[..., 2] * 0.55), 0, 1); im = np.dstack([s * 235, s * 210, s * 165]); im = im * (1 - 0.35 * mol[..., None]) + np.array([20, 60, 10]) * cap[..., None] * 0.5; im = Image.fromarray(np.clip(im, 0, 255).astype(np.uint8)).resize((NX * k // 2, NZ * k // 2), 1); dr = ImageDraw.Draw(im); T = lambda x, z: ((x - X0) * k, (z - Z0) * k)
    for c in cer: dr.line([T(c[0], c[2]), T(c[3], c[5])], fill=[(90, 40, 10), (200, 60, 10), (240, 20, 20), (60, 60, 60), (20, 40, 120), (120, 0, 120)][c[6]], width=3)
    for t in tri: q = T(t[0], t[2]); dr.point(q, fill=(200, 150, 0))
    im.save(sys.argv[sys.argv.index("--previa") + 1])
