# -*- coding: utf-8 -*-
"""Etapa 0 dos bonecos (Blender): juntas, esqueleto e volume do corpo de cada personagem, para o kit.py medir roupa e membro.
  blender -b --factory-startup --python tools/fita02/bonecos/medidas.py -- [nome ...]        saida: C:/dm-work/f02/bonecos/<nome>_corpo.npz
A malha realista daqui nunca vai para o jogo: serve so de manequim de costura. O esqueleto e o mesmo das animacoes de sempre."""
import os, sys
import numpy as np
A = os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0, os.path.join(os.path.dirname(A), "blender")); sys.path.insert(0, A)
from cri4_kit import Gente
SAI = "C:/dm-work/f02/bonecos"; os.makedirs(SAI, exist_ok=True)

# quem usa o corpo de outro
BASE = dict(rasurado_nome="rasurado", estatua_1="civil_f", estatua_2="civil_f", estatua_3="civil_m", estatua_4="rasurado")
FINA = dict(coluna1=(0.88, 0.92), coluna2=(0.92, 0.94), peito=(0.95, 0.94), pescoco=0.82, braco=0.86, antebraco=0.84, antebraco2=0.86, mao=0.92, dedos=0.88, coxa=0.88, canela=0.86)
# nome: (mistura 0 mulher .. 1 homem, altura, comprimento por osso, grossura por osso, ombro, quadril)
CORPOS = {
    "oribela": (0.0, 1.68, dict(pescoco=1.10, coxa=1.05, canela=1.06), FINA, 0.97, 0.98),
    "aurora": (0.0, 1.66, dict(pescoco=1.02), dict(coluna1=(1.10, 1.10), coluna2=(1.05, 1.04), quadril=(1.08, 1.06), pescoco=0.90, braco=1.0, antebraco=0.94, coxa=1.06, mao=0.95, dedos=0.92), 0.98, 1.02),
    "eris": (0.06, 1.90, dict(pescoco=1.12, coxa=1.06, canela=1.06), dict(FINA, coluna1=(0.92, 0.94)), 1.0, 0.98),
    "jerico": (1.0, 1.82, dict(), dict(pescoco=1.0, mao=1.02), 1.02, 1.0),
    "sunny": (1.0, 1.74, dict(pescoco=1.02), dict(coluna1=(0.92, 0.94), coluna2=(0.94, 0.95), pescoco=0.88, braco=0.90, antebraco=0.88, coxa=0.92, canela=0.90), 0.97, 0.98),
    "exp3": (0.05, 1.66, dict(pescoco=1.06), dict(FINA, coxa=0.96), 0.98, 1.0),
    "exp4": (0.95, 1.90, dict(), dict(coluna1=(1.12, 1.12), coluna2=(1.12, 1.10), peito=(1.10, 1.08), braco=1.14, antebraco=1.10, pescoco=1.08, coxa=1.08, mao=1.08, dedos=1.06), 1.06, 1.02),
    "magrelo": (1.0, 2.35, dict(coluna1=1.12, coluna2=1.12, pescoco=1.55, braco=1.42, antebraco=1.55, mao=1.25, dedos=1.75, coxa=1.32, canela=1.42, cabeca=1.06),
                dict(quadril=(0.72, 0.70), coluna1=(0.60, 0.60), coluna2=(0.66, 0.66), peito=(0.74, 0.66), clavicula=0.78, pescoco=0.66, cabeca=(0.88, 0.96), braco=0.52, antebraco=0.50, antebraco2=0.52, mao=0.74, dedos=0.66, coxa=0.55, canela=0.52, pe=0.80), 0.86, 0.80),
    "professora": (0.12, 1.92, dict(pescoco=1.55, braco=1.12, antebraco=1.18, dedos=1.3, coxa=1.10, canela=1.12, coluna2=1.05),
                   dict(coluna1=(0.86, 0.9), coluna2=(0.84, 0.86), peito=(0.86, 0.84), pescoco=0.74, braco=0.72, antebraco=0.74, antebraco2=0.76, mao=0.86, dedos=0.78, coxa=0.78, canela=0.76), 0.92, 1.0),
    "salvavidas": (1.0, 1.98, dict(braco=1.06, antebraco=1.10, dedos=1.18), dict(coluna1=(1.10, 1.16), coluna2=(1.12, 1.12), quadril=(1.06, 1.06), peito=(1.08, 1.06), pescoco=1.06, antebraco=1.06, mao=1.10, dedos=1.12, coxa=1.06, canela=1.05), 1.04, 1.0),
    "rasurado": (1.0, 1.90, dict(pescoco=1.15, braco=1.05, antebraco=1.10, dedos=1.15, coxa=1.05, canela=1.06), dict(coluna1=(0.90, 0.92), coluna2=(0.93, 0.93), peito=(0.95, 0.92), pescoco=0.84, coxa=0.86, canela=0.84, braco=0.84, antebraco=0.82), 1.0, 1.0),
    "faroleiro": (1.0, 1.96, dict(pescoco=0.92), dict(coluna1=(1.10, 1.16), coluna2=(1.08, 1.10), mao=1.10, dedos=1.12), 1.03, 1.0),
    "atendente": (0.85, 1.90, dict(pescoco=1.30, braco=1.08, antebraco=1.12, dedos=1.25, coxa=1.05, canela=1.06), dict(coluna1=(0.84, 0.86), coluna2=(0.88, 0.88), peito=(0.90, 0.88), quadril=(0.90, 0.90), pescoco=0.78, coxa=0.80, canela=0.80, braco=0.78, antebraco=0.78), 0.97, 0.96),
    "bailarina": (0.0, 1.86, dict(pescoco=1.22, coxa=1.14, canela=1.16, braco=1.08, antebraco=1.08), dict(coluna1=(0.80, 0.84), coluna2=(0.86, 0.86), peito=(0.92, 0.86), pescoco=0.80, coxa=0.78, canela=0.78, braco=0.72, antebraco=0.74, mao=0.86, dedos=0.84, quadril=(0.90, 0.90)), 0.94, 1.0),
    "civil_f": (0.12, 1.76, dict(pescoco=1.12, coxa=1.06, canela=1.06), dict(coluna1=(0.88, 0.90), braco=0.86, antebraco=0.86, coxa=0.88, canela=0.88), 1.0, 1.0),
    "civil_m": (0.90, 1.86, dict(pescoco=1.08, coxa=1.06, canela=1.06), dict(coluna1=(0.90, 0.92), braco=0.90, antebraco=0.88, coxa=0.90, canela=0.88), 1.0, 1.0),
    "manequim": (0.4, 1.80, dict(pescoco=1.12, coxa=1.06, canela=1.06), dict(coluna1=(0.86, 0.88), braco=0.84, antebraco=0.84, coxa=0.86, canela=0.86, pescoco=0.86), 0.98, 0.98),
}
for _n, _mix, _alt in (("aluno_1", 0.75, 1.36), ("aluno_2", 0.0, 1.30), ("aluno_3", 0.0, 1.33), ("aluno_4", 0.8, 1.40), ("aluno_5", 0.7, 1.28)):
    CORPOS[_n] = (_mix, _alt, dict(pescoco=0.80, coxa=0.90, canela=0.88, braco=0.94, antebraco=0.92, coluna2=0.94),
                  dict(cabeca=(1.24, 1.20), peito=(0.86, 0.88), coluna1=(0.94, 0.96), coluna2=(0.88, 0.92), quadril=(0.92, 0.94), braco=0.80, antebraco=0.80, coxa=0.84, canela=0.84, mao=0.92, pescoco=0.84), 0.86, 1.0)

if __name__ == "__main__":
    quais = [a for a in (sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []) if not a.startswith("-")] or list(CORPOS)
    for n in quais:
        mix, alt, comp, gross, om, qd = CORPOS[n]; g = Gente("cri_" + n, mix, alt, comp=comp, gross=gross, ombro=om, quadril=qd)
        tri = np.array([[q[0], q[i], q[i + 1]] for q in g.f for i in range(1, len(q) - 1)], np.int32); nj = list(g.J)
        cab = np.zeros(len(g.v), bool); cab[g.cj("cabeca", "queixo", "orelha_E", "orelha_D", "boca_cima", "boca_baixo", "orbita_E", "orbita_D")] = True
        np.savez_compressed("%s/%s_corpo.npz" % (SAI, n), v=g.v.astype(np.float32), f=tri, P=g.P.astype(np.float32), nomes=np.array(g.nomes), ossos=np.array([[a, b or "", c or ""] for a, b, c in g.ossos]), jn=np.array(nj), jv=np.array([g.J[k] for k in nj]), alt=alt, k=g.k, cab=cab,
                            olho=np.array([[*g.olho[l][0], g.olho[l][1]] for l in "ED"]))
        print("[medidas] %s alt=%.2f k=%.3f cabeca z=%.3f..%.3f pescoco=%.3f" % (n, alt, g.k, g.J["cabeca"][2], g.v[:, 2].max(), g.J["pescoco"][2]), flush=True)
