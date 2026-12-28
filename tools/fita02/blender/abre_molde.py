# -*- coding: utf-8 -*-
"""Tira as costelas de dentro da Crisalida (f02_crisalida.glb) para o molde da pessoa aparecer inteiro (shaders/fita02/molde.gdshader).
Rodar uma vez depois de modC_crisalida.py.   C:/Python312/python.exe tools/fita02/blender/abre_molde.py
So encurta a lista de triangulos do no "corpo": o que fica por dentro do miolo, longe da beirada da abertura."""
import json, struct, os, numpy as np
from scipy.spatial import cKDTree
A = os.path.join(os.path.dirname(os.path.abspath(__file__)), "../../../assets/fita02/mod/f02_crisalida.glb"); TP = {5121: "<u1", 5123: "<u2", 5125: "<u4", 5126: "<f4"}; NC = {"SCALAR": 1, "VEC2": 2, "VEC3": 3, "VEC4": 4}
d = bytearray(open(A, "rb").read()); n = struct.unpack("<I", d[12:16])[0]; j = json.loads(bytes(d[20:20 + n])); ini = 20 + n + 8; bi = d[ini:]


def onde(i): a = j["accessors"][i]; v = j["bufferViews"][a["bufferView"]]; return a, v.get("byteOffset", 0) + a.get("byteOffset", 0)
def ler(i): a, k = onde(i); c = NC[a["type"]]; return np.frombuffer(bytes(bi), dtype=TP[a["componentType"]], count=a["count"] * c, offset=k).reshape(-1, c)


pr = {x["name"]: j["meshes"][x["mesh"]]["primitives"][0] for x in j["nodes"] if x.get("mesh") is not None}
v = ler(pr["corpo"]["attributes"]["POSITION"]); a, k = onde(pr["corpo"]["indices"]); f = ler(pr["corpo"]["indices"]).reshape(-1, 3); c = v[f.astype(int)].mean(1); m = ler(pr["miolo"]["attributes"]["POSITION"]); zc = -0.12
ang = np.arctan2(np.abs(c[:, 0]), c[:, 2] - zc); reg = (c[:, 1] > 0.42) & (c[:, 1] < 2.80) & (ang > 1.02) & (np.hypot(c[:, 0], c[:, 2] - zc) < 0.95)
q = cKDTree(m).query(c[reg])[1]; dentro = np.hypot(c[reg][:, 0], c[reg][:, 2] - zc) < np.hypot(m[q][:, 0], m[q][:, 2] - zc) + 0.035; tira = np.zeros(len(f), bool); tira[np.where(reg)[0][dentro]] = True
g = f[~tira].astype(TP[a["componentType"]]).tobytes(); bi[k:k + len(g)] = g; a["count"] = int((~tira).sum() * 3); a.pop("min", None); a.pop("max", None)
t = json.dumps(j, separators=(",", ":"), ensure_ascii=False).encode("utf-8"); t += b" " * (-len(t) % 4); bi = bytes(bi)
open(A, "wb").write(struct.pack("<III", 0x46546C67, 2, 12 + 8 + len(t) + 8 + len(bi)) + struct.pack("<II", len(t), 0x4E4F534A) + t + struct.pack("<II", len(bi), 0x004E4942) + bi); print("corpo: tirados", int(tira.sum()), "de", len(f))
