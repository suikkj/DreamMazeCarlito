# -*- coding: utf-8 -*-
"""Campo do final: o alcapao aberto no gramado e a placa fincada.   Saida: assets/fita02/mod/f02_*.glb
  blender -b --factory-startup --python tools/fita02/blender/modO_campo.py -- [alcapao placa]
Frente = -Y (vira +Z no Godot)."""
import os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from modM_vila import *
MADE = "uvn|weathered_planks|0.9|c2a888|1|0"; AZUL = "uvn|painted_plaster_wall|0.8|5aa8e2|0.5|0"; NUV = "liso|f2f6fa|0.8|0|0"; VERM = "liso|b8382a|0.4|0.1|0"; FERR = "liso|3a3a3c|0.45|0.4|0"


def alcapao():
    """buraco redondo de 1,38 m (o mesmo do ceu do Patio): aro, poco com a espessura da tinta azul, escadinha e a tampa virada na grama"""
    novo(); an = lambda pts, n=56, em=(0, 0, 0): (lambda vf: (vf[0] + np.array(em), vf[1]))(anel(pts, n=n))
    ps = [(an([(0.69, -0.20), (0.69, 0.050), (0.71, 0.062), (0.80, 0.055), (0.83, 0.030), (0.84, -0.20)]), MADE), (an([(0.690, -1.55), (0.690, -0.18)]), "uvn|weathered_planks|0.7|8a7458|1|0"), (an([(0.690, -1.95), (0.690, -1.55)]), AZUL)]; ps[1] = ((ps[1][0][0], [q[::-1] for q in ps[1][0][1]]), ps[1][1]); ps[2] = ((ps[2][0][0], [q[::-1] for q in ps[2][0][1]]), ps[2][1])
    for s in (-1, 1): ps.append((tubo([(s * 0.20, 0.60, -2.6), (s * 0.20, 0.54, 0.80), (s * 0.20, 0.60, 0.98), (s * 0.20, 0.78, 1.00), (s * 0.20, 0.86, 0.90), (s * 0.20, 0.90, 0.02)], 0.019, 12, 6), VERM))
    ps += [(tubo([(-0.20, 0.594 - 0.0175 * (z + 2.6), z), (0.20, 0.594 - 0.0175 * (z + 2.6), z)], 0.015, 10, 0), VERM) for z in np.arange(-2.3, 0.75, 0.30)]
    # tampa: por cima (virada para baixo) torrao de grama; por baixo (virada para o ceu) o ceu pintado, com a pincelada gasta na beirada
    g = np.random.default_rng(4); q = [(torno([(0, 0.0), (0.68, 0.0), (0.69, 0.010), (0.69, 0.045), (0.68, 0.055), (0, 0.055)], n=56), MADE), (torno([(0, 0.056), (0.655, 0.056), (0.655, 0.058), (0, 0.058)], n=56), AZUL), (torno([(0, -0.045), (0.60, -0.045), (0.66, -0.020), (0.67, 0.0), (0, 0.0)], n=40), "uvn|leafy_grass|0.6|6a5a3a|1|0")]
    for cx, cy, k in ((-0.26, 0.20, 1.1), (0.24, 0.30, 0.8), (0.12, -0.22, 1.25), (-0.36, -0.24, 0.6)): q += [(esfera((cx + g.normal(0, 0.07) * k, cy + g.normal(0, 0.016), 0.0585), (0.085 * k * g.uniform(0.6, 1.2), 0.040 * k * g.uniform(0.7, 1.2), 0.002), 18, 8), NUV) for _ in range(7)]
    q += [(tubo([(0.50, -0.06, 0.058), (0.50, -0.06, 0.10), (0.50, 0.06, 0.10), (0.50, 0.06, 0.058)], 0.010, 8, 4), FERR)]
    ps += [((girar(girar(vf, X, -7), Y, 5)[0] + np.array([1.72, -0.30, 0.085]), vf[1]), m) for vf, m in q]; grava("f02_alcapao_campo", lotes(ps))


def placa():
    novo(); ps = [(alm((0, 0.018, 0.335), (0.075, 0.045, 1.19), 0.012, 0.008), MADE)]; q = [(alm((0, 0, 0), (0.50, 0.012, 0.235), 0.018, 0.004), "liso|2a2c30|0.45|0.35|0")] + [(esfera((x, -0.008, z), (0.010, 0.005, 0.010), 12, 7), "liso|a8a49a|0.3|0.7|0") for x in (-0.232, 0.232) for z in (-0.100, 0.100)]
    ps += [((girar(vf, X, -14)[0] + np.array([0, -0.042, 0.86]), vf[1]), m) for vf, m in q] + [(tubo([(0, -0.02, 0.86 + z), (0, 0.05, 0.86 + z)], 0.008, 8, 0), FERR) for z in (-0.05, 0.05)]; grava("f02_placa_morro", lotes(ps))


CAM = dict(alcapao=alcapao, placa=placa)
if __name__ == "__main__":
    import traceback
    for n in ([x for x in sys.argv[sys.argv.index("--") + 1:]] if "--" in sys.argv else []) or list(CAM):
        try: CAM[n]()
        except Exception: traceback.print_exc(); print("[cri4] FALHOU", n, flush=True)
