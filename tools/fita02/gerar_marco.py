# -*- coding: utf-8 -*-
"""Marco de pedra (RAM-508): cada lasca vira uma pedra 3D recortada pela fratura da imagem; a ordem sai do encaixe das bordas.
  C:/Python312/python.exe tools/fita02/gerar_marco.py      -> assets/fita02/mod/f02_marco.glb (nos l1..l8, face para +Z) e data/fita02/marco.json"""
import json, os, struct
import numpy as np
from PIL import Image
from scipy import ndimage as nd
R = os.path.abspath(os.path.join(os.path.dirname(os.path.abspath(__file__)), "../..")); S = 0.62 / 459; T = 0.17; K = 56; g = np.random.default_rng(508)
P = {}
for i in range(1, 9):
    a = np.asarray(Image.open(R + "/assets/fita02/setor05/508/RAM-508_lasca_%d.jpg" % i).convert("RGB")).max(-1) > 60; a = nd.binary_opening(nd.binary_closing(np.pad(a, 12), iterations=6)[12:-12, 12:-12], iterations=2); r, k = nd.label(a); a = r == 1 + np.argmax(nd.sum(a, r, range(1, k + 1))); h, w = a.shape; c = np.where(a.sum(0) > h * 0.4)[0]; xs = np.linspace(c[0] + 2, c[-1] - 2, K); xi = xs.astype(int)
    P[i] = dict(w=w, h=h, xs=xs, top=np.array([np.argmax(a[:, x]) for x in xi], float), bot=np.array([h - 1 - np.argmax(a[::-1, x]) for x in xi], float))
def borda(i, v, q):
    p = P[i]
    if not v: return p["top"] if q == "t" else p["bot"]
    return p["h"] - 1 - (p["bot"] if q == "t" else p["top"])[::-1]
def folga(a, va, b, vb): d = borda(a, va, "b") - borda(b, vb, "t"); return float(np.abs(d - np.median(d)).mean())
def plana(i, v, q): e = borda(i, v, q); return float(np.percentile(e, 90) - np.percentile(e, 10)) < 9.0
ini = [(i, v) for i in P for v in (0, 1) if plana(i, v, "t")]; melhor = None
for s in ini:
    fila, uso = [s], {s[0]}
    while len(fila) < 8: a, va = fila[-1]; c = min(((folga(a, va, b, vb), b, vb) for b in P if b not in uso for vb in (0, 1))); fila.append((c[1], c[2])); uso.add(c[1])
    t = sum(folga(*x, *y) for x, y in zip(fila[:-1], fila[1:]))
    if plana(*fila[-1], "b") and (melhor is None or fila[0][0] == 8): melhor = ((0, t), fila)      # as duas leituras (de pé e de ponta-cabeça) fecham; a do autor tem a 8 no topo
fila = melhor[1]; print("de cima para baixo:", [("%d%s" % (i, "v" if v else "")) for i, v in fila], "folga total %.1f px" % melhor[0][1])
js = {"asset": {"version": "2.0", "generator": "gerar_marco"}, "scene": 0, "scenes": [{"nodes": []}], "nodes": [], "meshes": [], "accessors": [], "bufferViews": [], "materials": [{"name": "frente"}, {"name": "uvn|seaside_rock|0.9|8d887c|1|0"}]}; bb = b""
def poe(a, tipo, comp, alvo, mm=False):
    global bb
    b = a.tobytes(); js["bufferViews"].append({"buffer": 0, "byteOffset": len(bb), "byteLength": len(b), "target": alvo}); bb += b + b"\0" * (-len(b) % 4); q = {"bufferView": len(js["bufferViews"]) - 1, "componentType": comp, "count": len(a), "type": tipo}
    if mm: q["min"], q["max"] = [float(x) for x in a.min(0)], [float(x) for x in a.max(0)]
    js["accessors"].append(q); return len(js["accessors"]) - 1
def prim(quads, mat):
    """quads = [(4 pontos no sentido horario visto de fora... corrigido pela normal pedida, uv4, n)]"""
    V, N, U, I = [], [], [], []
    for p, uv, n in quads:
        p = np.array(p, float); m = np.cross(p[1] - p[0], p[2] - p[0]); o = [0, 1, 2, 0, 2, 3] if m @ n > 0 else [0, 2, 1, 0, 3, 2]; m = m / (np.linalg.norm(m) + 1e-12); m = m if m @ n > 0 else -m; b = len(V); V += list(p); N += [m] * 4; U += list(uv); I += [b + k for k in o]
    return {"attributes": {"POSITION": poe(np.array(V, np.float32), "VEC3", 5126, 34962, True), "NORMAL": poe(np.array(N, np.float32), "VEC3", 5126, 34962), "TEXCOORD_0": poe(np.array(U, np.float32), "VEC2", 5126, 34962)}, "indices": poe(np.array(I, np.uint16), "SCALAR", 5123, 34963), "material": mat}
alt = {}
for i, p in P.items():
    yc = (np.median(p["top"]) + np.median(p["bot"])) / 2; alt[i] = float((np.median(p["bot"]) - np.median(p["top"])) * S); xc = (p["xs"][0] + p["xs"][-1]) / 2; X = (p["xs"] - xc) * S; yt, yb = -(p["top"] - yc) * S, -(p["bot"] - yc) * S; ft, fb, sd = [], [], []; tz = T * (1 + 0.10 * nd.gaussian_filter(g.normal(size=K), 3) * 4)
    for k in range(K - 1):
        u0, u1 = p["xs"][k] / p["w"], p["xs"][k + 1] / p["w"]; ft.append(([(X[k], yt[k], T), (X[k + 1], yt[k + 1], T), (X[k + 1], yb[k + 1], T), (X[k], yb[k], T)], [(u0, p["top"][k] / p["h"]), (u1, p["top"][k + 1] / p["h"]), (u1, p["bot"][k + 1] / p["h"]), (u0, p["bot"][k] / p["h"])], np.array([0, 0, 1.0])))
        sd += [([(X[k], yt[k], -tz[k]), (X[k + 1], yt[k + 1], -tz[k + 1]), (X[k + 1], yb[k + 1], -tz[k + 1]), (X[k], yb[k], -tz[k])], [(X[k], yt[k]), (X[k + 1], yt[k + 1]), (X[k + 1], yb[k + 1]), (X[k], yb[k])], np.array([0, 0, -1.0]))]
        for y, s in ((yt, 1.0), (yb, -1.0)): sd.append(([(X[k], y[k], T), (X[k + 1], y[k + 1], T), (X[k + 1], y[k + 1], -tz[k + 1]), (X[k], y[k], -tz[k])], [(X[k], T), (X[k + 1], T), (X[k + 1], -tz[k + 1]), (X[k], -tz[k])], np.array([0, s, 0.0])))
    for k, s in ((0, -1.0), (K - 1, 1.0)): sd.append(([(X[k], yt[k], T), (X[k], yb[k], T), (X[k], yb[k], -tz[k]), (X[k], yt[k], -tz[k])], [(T, yt[k]), (T, yb[k]), (-tz[k], yb[k]), (-tz[k], yt[k])], np.array([s, 0, 0.0])))
    js["meshes"].append({"name": "l%d" % i, "primitives": [prim(ft, 0), prim(sd, 1)]}); js["nodes"].append({"name": "l%d" % i, "mesh": len(js["meshes"]) - 1}); js["scenes"][0]["nodes"].append(len(js["nodes"]) - 1)
js["buffers"] = [{"byteLength": len(bb)}]; q = json.dumps(js, separators=(",", ":")).encode(); q += b" " * (-len(q) % 4)
open(R + "/assets/fita02/mod/f02_marco.glb", "wb").write(struct.pack("<4sII", b"glTF", 2, 28 + len(q) + len(bb)) + struct.pack("<I4s", len(q), b"JSON") + q + struct.pack("<I4s", len(bb), b"BIN\0") + bb)
jan = []
for i in range(1, 9): p = P[i]; y0, y1 = p["top"].min(), p["bot"].max() + 1; jan.append([int(y1 - y0), 461, round(float(np.median(p["top"]) - y0), 1), round(float(np.median(p["bot"]) - y0), 1)])
json.dump({"janela": jan, "ordem": [i for i, _ in fila], "vira": [bool(v) for _, v in fila], "alt": [round(alt[i], 4) for i in range(1, 9)]}, open(R + "/data/fita02/marco.json", "w", encoding="utf-8", newline="\n"), indent=1); print("altura total %.2f m" % sum(alt.values()))
