# -*- coding: utf-8 -*-
"""tira.py (Blender)  Calcula as poses de algumas animacoes sem exportar nada: bonecos/tira_<nome>.npz. Quem desenha e o tira_ver.py
  blender -b --factory-startup --python tira.py -- oribela andar:8 vira_180:8 ...      (nome:quantos quadros)"""
import bpy, os, sys
import numpy as np
A = os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0, os.path.join(os.path.dirname(A), "blender")); sys.path.insert(0, A)
from cri4_kit import *
from medidas import CORPOS, SAI, BASE
import poses
a = sys.argv[sys.argv.index("--") + 1:]; nome = a[0]; quais = [(x.split(":") + ["8"])[:2] for x in a[1:]]
mix, alt, comp, gross, om, qd = CORPOS[BASE.get(nome, nome)]; g = Gente("x", mix, alt, comp=comp, gross=gross, ombro=om, quadril=qd); z = np.load("%s/%s_malha.npz" % (SAI, nome)); g.pt = {str(q[0]): np.array([float(x) for x in q[1:4]]) for q in z["pontos"]}; fns, dur = {}, {}
g.anima = lambda n, d, f, *r, **k: (fns.__setitem__(n, f), dur.__setitem__(n, d)); poses.T[nome](g); ossos = [o[0] for o in g.ossos]; s = dict(ossos=np.array(ossos), J=np.array([g.J.get(o, (0, 0, 0)) for o in ossos], float), nomes=np.array(list(fns)), durs=np.array(list(dur.values())))
for n, q in quais:
    q = int(q); R, O, so = [], [], []
    for i in range(q):
        p = fns[n](i / (q - 1) if q > 1 else 0.0); T, o = g.fk(p); R.append([np.array(T[b].to_matrix()) for b in ossos]); O.append([tuple(o[b]) for b in ossos]); so.append([p.get("_solto", {}).get("lente", (0, 0, 0)), p.get("_solto", {}).get("mira", (0, 0, 0))])
    s["R_" + n], s["O_" + n], s["S_" + n] = np.array(R), np.array(O), np.array(so)
np.savez_compressed("%s/tira_%s.npz" % (SAI, nome), **s); print("[tira]", nome, len(quais), "animacoes de", len(fns), flush=True)
