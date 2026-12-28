# -*- coding: utf-8 -*-
"""Arestas vivas nos GLBs parados: recalcula as normais de canto (faces a menos de 42 graus suavizam juntas) e reescreve o arquivo.
  C:/Python312/python.exe tools/fita02/blender/normais.py [--ver] [nomes...]      sem nomes = todos os f02_*.glb de assets/fita02/mod
Existe porque os geradores antigos chamavam Mesh.shade_auto_smooth, que o Blender 5.0 nao tem, e tudo saia "inflado"."""
import glob, json, math, os, struct, sys
import numpy as np

AQUI = os.path.dirname(os.path.abspath(__file__)); MOD = os.path.abspath(os.path.join(AQUI, "../../../assets/fita02/mod"))
CT = {5120: np.int8, 5121: np.uint8, 5122: np.int16, 5123: np.uint16, 5125: np.uint32, 5126: np.float32}; NC = {"SCALAR": 1, "VEC2": 2, "VEC3": 3, "VEC4": 4}
COS = math.cos(math.radians(42))


def abre(p):
    b = open(p, "rb").read(); n = struct.unpack("<I", b[12:16])[0]; js = json.loads(b[20:20 + n]); o = 20 + n
    return js, b[o + 8:o + 8 + struct.unpack("<I", b[o:o + 4])[0]]


def le(js, bn, i):
    a = js["accessors"][i]; v = js["bufferViews"][a["bufferView"]]; o = v.get("byteOffset", 0) + a.get("byteOffset", 0); n = NC[a["type"]]; t = CT[a["componentType"]]; st = v.get("byteStride", 0)
    if st and st != n * np.dtype(t).itemsize: return np.stack([np.frombuffer(bn, t, n, o + k * st) for k in range(a["count"])])
    return np.frombuffer(bn, t, a["count"] * n, o).reshape(a["count"], n)


def desvio(P, N, I):
    a, b, c = P[I[:, 0]], P[I[:, 1]], P[I[:, 2]]; g = np.cross(b - a, c - a); l = np.linalg.norm(g, axis=1); g = g / np.maximum(l, 1e-14)[:, None]
    d = np.min(np.stack([(N[I[:, k]] * g).sum(1) for k in range(3)]), 0); m = (d < 0.87) & (l / 2 > 2e-3); return (l[m] / 2).sum(), l.sum() / 2


def cantos(P, I):
    """normal de cada canto (3 por triangulo)"""
    a, b, c = P[I[:, 0]], P[I[:, 1]], P[I[:, 2]]; g = np.cross(b - a, c - a); ar = np.linalg.norm(g, axis=1); g = g / np.maximum(ar, 1e-14)[:, None]
    _, w = np.unique(np.round(P / 5e-5).astype(np.int64), axis=0, return_inverse=True); w = w.reshape(-1)[I].reshape(-1); f = np.repeat(np.arange(len(I)), 3)
    ordem = np.argsort(w, kind="stable"); ws = w[ordem]; ini = np.flatnonzero(np.r_[True, ws[1:] != ws[:-1]]); tam = np.diff(np.r_[ini, len(ws)]); out = np.zeros((len(w), 3))
    for k in np.unique(tam):
        s = ini[tam == k]
        for lote in range(0, len(s), max(1, 400000 // (k * k))):
            q = ordem[s[lote:lote + max(1, 400000 // (k * k)), None] + np.arange(k)[None]]; n = g[f[q]]; p = ar[f[q]]; m = (np.einsum("aic,ajc->aij", n, n) > COS) * p[:, None, :]
            r = np.einsum("aij,ajc->aic", m, n); l = np.linalg.norm(r, axis=2, keepdims=True); out[q] = np.where(l > 1e-12, r / np.maximum(l, 1e-12), n)
    return out


def conserta(p, ver=False):
    js, bn = abre(p)
    if js.get("skins") or js.get("animations"): return None
    ruim = tot = 0.0; novo = []; vistas = []; acc = []
    def poe(arr, alvo=None, minmax=False, tipo="VEC3"):
        b = arr.tobytes(); o = sum(len(x) for x in novo); novo.append(b + b"\0" * (-len(b) % 4)); v = {"buffer": 0, "byteOffset": o, "byteLength": len(b)}
        if alvo: v["target"] = alvo
        vistas.append(v)
        if tipo is None: return len(vistas) - 1
        a = {"bufferView": len(vistas) - 1, "componentType": {np.dtype(k).str: c for c, k in CT.items()}[arr.dtype.str], "count": len(arr), "type": tipo}
        if minmax: a["min"], a["max"] = [float(x) for x in arr.min(0)], [float(x) for x in arr.max(0)]
        acc.append(a); return len(acc) - 1
    prs = [pr for m in js.get("meshes", []) for pr in m["primitives"]]; dados = []
    for pr in prs:
        if "indices" not in pr or pr.get("mode", 4) != 4: return None
        at = {k: le(js, bn, i) for k, i in pr["attributes"].items()}; I = le(js, bn, pr["indices"]).reshape(-1, 3).astype(np.int64); dados.append((pr, at, I)); r = desvio(at["POSITION"].astype(float), at["NORMAL"].astype(float), I); ruim += r[0]; tot += r[1]
    fr = ruim / max(tot, 1e-9)
    if ver or fr < 0.012: return fr, 0
    # as normais olham o modelo inteiro: a quina entre dois materiais tambem conta
    base = 0; PP, II = [], []
    for pr, at, I in dados: PP.append(at["POSITION"].astype(float)); II.append(I + base); base += len(PP[-1])
    N = cantos(np.concatenate(PP), np.concatenate(II)); o = 0
    for pr, at, I in dados:
        n = N[o:o + I.size]; o += I.size; v = I.reshape(-1); chave = np.column_stack([v, np.round(n * 2000).astype(np.int64)]); _, pri, inv = np.unique(chave, axis=0, return_index=True, return_inverse=True); inv = inv.reshape(-1); at2 = {}
        for k, arr in at.items():
            if k == "TANGENT": continue
            x = n[pri].astype(np.float32) if k == "NORMAL" else arr[v[pri]]; at2[k] = poe(np.ascontiguousarray(x), 34962, k == "POSITION", js["accessors"][pr["attributes"][k]]["type"])
            if js["accessors"][pr["attributes"][k]].get("normalized"): acc[-1]["normalized"] = True
        pr["attributes"] = at2; t = np.uint16 if len(pri) < 65535 else np.uint32; pr["indices"] = poe(inv.astype(t), 34963, False, "SCALAR")
    for im in js.get("images", []):
        if "bufferView" in im: v = js["bufferViews"][im["bufferView"]]; im["bufferView"] = poe(np.frombuffer(bn, np.uint8, v["byteLength"], v.get("byteOffset", 0)), tipo=None)
    js["accessors"], js["bufferViews"] = acc, vistas; bb = b"".join(novo); js["buffers"] = [{"byteLength": len(bb)}]; j = json.dumps(js, separators=(",", ":"), ensure_ascii=False).encode(); j += b" " * (-len(j) % 4)
    open(p, "wb").write(struct.pack("<4sII", b"glTF", 2, 28 + len(j) + len(bb)) + struct.pack("<I4s", len(j), b"JSON") + j + struct.pack("<I4s", len(bb), b"BIN\0") + bb)
    return fr, conserta(p, True)[0]


if __name__ == "__main__":
    a = [x for x in sys.argv[1:] if x != "--ver"]; ver = "--ver" in sys.argv; ps = ["%s/%s.glb" % (MOD, x if x.startswith(("f02_", "cri_")) else "f02_" + x) for x in a] or sorted(glob.glob(MOD + "/f02_*.glb")); n = 0
    for p in ps:
        r = conserta(p, ver)
        if r and r[0] >= 0.012: n += 1; print("%-26s %5.1f%% -> %4.1f%%" % (os.path.basename(p)[:-4], r[0] * 100, r[1] * 100))
    print("[normais] %d arquivos, %d %s" % (len(ps), n, "com normais misturadas" if ver else "refeitos"))
