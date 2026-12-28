# -*- coding: utf-8 -*-
"""gente.py  Gera os bonecos pintados da Fita 02 (Python comum). Fluxo completo: C:/dm-work/f02/bon.sh <nome...>
  python gente.py oribela [--ver]      grava <nome>_malha.npz e assets/fita02/tex/bon_<nome>.jpg; --ver tambem grava ref/bon_<nome>_1.jpg e _2.jpg"""
import sys, os, time, importlib, traceback
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
try: import ctypes; ctypes.windll.kernel32.SetPriorityClass(ctypes.windll.kernel32.GetCurrentProcess(), 0x4000)      # prioridade baixa: a maquina e de quem esta usando
except Exception: pass
os.environ.setdefault("NUMBA_NUM_THREADS", "6")
from kit import *
ONDE = {**{n: "elenco_gente" for n in ("eris", "aurora", "jerico", "sunny", "exp3", "exp4")}, "oribela": "oribela", "mascote": "elenco_mascote", **{"estatua_%d" % i: "elenco_estatua" for i in range(1, 5)}, **{n: "elenco_monstros" for n in ("magrelo", "professora", "salvavidas", "rasurado", "rasurado_nome", "faroleiro", "atendente", "bailarina", "manequim")}, **{"aluno_%d" % i: "elenco_turma" for i in range(1, 6)}, **{n: "elenco_vitrine" for n in ["f02_uni_" + x for x in ("rasurado", "professora", "faroleiro", "atendente", "bailarina", "salvavidas")] + ["f02_maneq_%d" % i for i in range(1, 5)]}}
REF = "C:/dm-work/f02/ref/"


def olha(b, n):
    h = b.c.alt; o = b.cab.O if hasattr(b, "cab") else np.array([0, 0, h * 0.9]); e = b.cab.e / 0.001 if hasattr(b, "cab") else 1.0
    ver(b, REF + "bon_%s_1.jpg" % n, [(0, 2, None, None), (35, 4, None, None), (90, 2, None, None), (180, 4, None, None)], (460, 900)); ver(b, REF + "bon_%s_2.jpg" % n, [(0, 2, (0, o[1], o[2] - 0.13 * e), 0.60 * e), (-32, 6, (0, o[1], o[2] - 0.13 * e), 0.60 * e)], (700, 760))


if __name__ == "__main__":
    a = sys.argv[1:]
    for n in [x for x in a if not x.startswith("-")] or list(ONDE):
        t = time.time()
        try:
            m = importlib.import_module(ONDE[n]); b = getattr(m, n)(); b.assa().salva(); b.humor() if hasattr(b, "humor") else None; print("[boneco] %s pronto %.0fs" % (n, time.time() - t), flush=True)
            if "--ver" in a: olha(b, n)
        except Exception: traceback.print_exc(); print("[boneco] FALHOU " + n, flush=True)
