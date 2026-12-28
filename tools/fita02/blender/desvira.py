# -*- coding: utf-8 -*-
"""Desvira peças fechadas que saíram ao avesso nos .glb (volume com sinal negativo): troca o sentido dos triângulos e, se a
normal acompanhava o sentido errado, inverte a normal também. Mexe só nesses bytes: esqueleto, animação e material ficam iguais.
  C:/Python312/python.exe tools/fita02/blender/desvira.py [--ver] [modelos...]        --ver = só lista"""
import sys, os, glob, json, struct
import numpy as np
from scipy.sparse import coo_matrix
from scipy.sparse.csgraph import connected_components
R = os.path.dirname(os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))); M = R + "/assets/fita02/mod/"
TIPO = {5120: "i1", 5121: "u1", 5122: "i2", 5123: "u2", 5125: "u4", 5126: "f4"}; NC = {"SCALAR": 1, "VEC2": 2, "VEC3": 3, "VEC4": 4}


def vista(g, buf, i):
    """acessor como matriz que escreve direto no buffer"""
    a = g["accessors"][i]; v = g["bufferViews"][a["bufferView"]]; t = np.dtype("<" + TIPO[a["componentType"]]); n = NC[a["type"]]; ini = v.get("byteOffset", 0) + a.get("byteOffset", 0); passo = v.get("byteStride", t.itemsize * n)
    return np.ndarray((a["count"], n), t, buf, ini, (passo, t.itemsize))


def arruma(f, ver=False):
    d = bytearray(open(f, "rb").read()); assert d[:4] == b"glTF"; nj = struct.unpack("<I", d[12:16])[0]; g = json.loads(d[20:20 + nj]); ini = 20 + nj + 8; buf = memoryview(d)[ini:]; virou = []
    feito = set()
    for m in g.get("meshes", []):
        for p in m["primitives"]:
            if p.get("mode", 4) != 4 or "indices" not in p or p["indices"] in feito: continue
            feito.add(p["indices"]); V = vista(g, buf, p["attributes"]["POSITION"]).astype(float); I = vista(g, buf, p["indices"]); T = I.reshape(-1, 3).astype(np.int64); _, q = np.unique(np.round(V / 2e-5).astype(np.int64), axis=0, return_inverse=True); q = q.ravel(); K = q[T]
            bom = (K[:, 0] != K[:, 1]) & (K[:, 1] != K[:, 2]) & (K[:, 0] != K[:, 2]); idx = np.where(bom)[0]; k = K[idx]
            if len(k) < 4: continue
            E = np.sort(np.concatenate([k[:, [0, 1]], k[:, [1, 2]], k[:, [2, 0]]]), axis=1); _, e, cont = np.unique(E, axis=0, return_inverse=True, return_counts=True); e = e.ravel(); nf, ne = len(k), len(cont); face = np.tile(np.arange(nf), 3)
            _, rot = connected_components(coo_matrix((np.ones(len(e)), (face, nf + e)), shape=(nf + ne, nf + ne)), directed=False); rot = rot[:nf]
            aberta = np.zeros(rot.max() + 1, bool); aberta[rot[face[cont[e] != 2]]] = True; A, B, C = (V[T[idx, j]] for j in range(3)); vol = np.bincount(rot, np.einsum("ij,ij->i", A, np.cross(B, C)) / 6.0, rot.max() + 1); ruim = (~aberta) & (vol < -1e-7) & (np.bincount(rot, minlength=rot.max() + 1) >= 4)
            if not ruim.any(): continue
            mat = g["materials"][p["material"]]["name"][:44] if "material" in p else ""; N = vista(g, buf, p["attributes"]["NORMAL"]) if "NORMAL" in p["attributes"] else None; TG = vista(g, buf, p["attributes"]["TANGENT"]) if "TANGENT" in p["attributes"] else None; I3 = I.reshape(-1, 3) if I.flags["C_CONTIGUOUS"] else None
            for c in np.where(ruim)[0]:
                t = idx[rot == c]; virou.append((round(float(vol[c]), 6), len(t), mat))
                if ver: continue
                vs = np.unique(T[t]); fn = np.cross(V[T[t, 1]] - V[T[t, 0]], V[T[t, 2]] - V[T[t, 0]])
                junto = N is not None and float(np.einsum("ij,ij->i", fn, N[T[t]].astype(float).mean(1)).sum()) > 0
                a, b = T[t, 1].copy(), T[t, 2].copy(); I[t * 3 + 1, 0] = b; I[t * 3 + 2, 0] = a
                if junto: N[vs] = -N[vs]
                if junto and TG is not None: TG[vs, 3] = -TG[vs, 3]
    if virou and not ver: del buf; open(f, "wb").write(d)
    return virou


if __name__ == "__main__":
    ver = "--ver" in sys.argv; ns = [x for x in sys.argv[1:] if not x.startswith("--")]; fs = [x if "/" in x else M + x + ".glb" for x in ns] or sorted(glob.glob(M + "*.glb")); n = 0
    for f in fs:
        v = arruma(f, ver)
        if v: n += 1; print("[desvira]", os.path.basename(f)[:-4], len(v), sorted(v)[:2])
    print("[desvira] %d de %d modelos com peca ao avesso%s" % (n, len(fs), "" if not ver else " (so listei)"))
