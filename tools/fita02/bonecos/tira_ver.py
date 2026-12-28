# -*- coding: utf-8 -*-
"""tira_ver.py <nome> <saida.jpg> <anim[@giro]> ...   desenha as tiras calculadas pelo tira.py, uma animacao por linha. giro 0 = de frente, 90 = lado esquerdo dela"""
import os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__))); os.environ.setdefault("NUMBA_NUM_THREADS", "6")
from kit import *
from PIL import ImageDraw
nome, saida = sys.argv[1], sys.argv[2]; z = np.load("%s/%s_malha.npz" % (DIR, nome)); t = np.load("%s/tira_%s.npz" % (DIR, nome)); nomes = [str(x) for x in z["nomes"]]; ossos = [str(x) for x in t["ossos"]]; J = {o: t["J"][i] for i, o in enumerate(ossos)}; ALT = int(os.environ.get("ALT", 300)); L_ = int(os.environ.get("LARG", 190)); ZC = float(os.environ.get("ZC", 0.86)); AV = float(os.environ.get("AV", 1.95))


class B_: pass


b = B_(); FOTO = int(os.environ.get("FOTO", 0)); so_ = [str(x) for x in z["nomes_solta"]] if "nomes_solta" in z else []; mostra = [i + 1 for i, n_ in enumerate(so_) if n_ == ("cabeca_foto" if FOTO else "cabeca_gesso")]; b.tri = z["T"][np.isin(z["solta"], [0] + mostra)] if "solta" in z else z["T"]; b.U = z["U"].astype(float); b.tex = np.asarray(Image.open(TEX + "bon_%s.jpg" % nome).convert("RGB")).astype(np.float32) / 255; b.lado = b.tex.shape[0]; b.V, b.N = z["V"].astype(float), z["N"].astype(float); P = z["P"].astype(float); pai = {str(q[0]): str(q[1]) for q in z["extras"]} if "extras" in z else {}
def raiz(o):
    while o not in ossos and o in pai: o = pai[o]
    return o if o in ossos else "peito"
linhas = []
for q in sys.argv[3:]:
    n, giro = (q.split("@") + ["35"])[:2]; R, O = t["R_" + n], t["O_" + n]; qs = []
    for i in range(len(R)):
        V, N = np.zeros_like(b.V), np.zeros_like(b.N)
        for j, o in enumerate(nomes):
            w = P[:, j]; k = np.flatnonzero(w > 0)
            if not len(k): continue
            r = ossos.index(raiz(o)); V[k] += w[k, None] * ((b.V[k] - J[ossos[r]]) @ R[i][r].T + O[i][r]); N[k] += w[k, None] * (b.N[k] @ R[i][r].T)
        c = O[i][ossos.index("quadril")]; arq = DIR + "/_tira.jpg"; ver(b, arq, [(float(giro), 4, (c[0], c[1], ZC), AV)], (L_, ALT), V=V, N=N); im = Image.open(arq).convert("RGB"); ImageDraw.Draw(im).text((4, 3), "%s %d" % (n, i), fill=(255, 255, 0)); qs.append(im)
    F = Image.new("RGB", (L_ * len(qs), ALT)); [F.paste(im, (i * L_, 0)) for i, im in enumerate(qs)]; linhas.append(F)
W = max(f.size[0] for f in linhas); S = Image.new("RGB", (W, ALT * len(linhas)), (60, 60, 60)); [S.paste(f, (0, i * ALT)) for i, f in enumerate(linhas)]; S.save(saida, quality=92); print(saida, S.size)
