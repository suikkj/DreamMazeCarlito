"""Modelos do Hotel (andar 9) da Fita 02. Veja modC_lib.py."""
import os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from modC_lib import *

T = {}
def modelo(f): T["f02_" + f.__name__] = f; return f


@modelo
def campainha():
    m = Modelo("f02_campainha")
    m.add(torno([(0, 0), (0.040, 0), (0.0425, 0.002), (0.0425, 0.006), (0.040, 0.0085), (0.034, 0.010), (0.030, 0.014), (0, 0.014)], 40), liso("17171a", 0.35))
    m.add(torno([(0.0325, 0.0155), (0.0385, 0.0150), (0.0392, 0.0165), (0.0386, 0.0185), (0.0374, 0.0200), (0.0368, 0.0260), (0.0335, 0.0360), (0.0270, 0.0440), (0.0180, 0.0490), (0.0085, 0.0510), (0.0075, 0.0525), (0.0075, 0.0535), (0, 0.0535)], 48, sub=0), liso("cfa553", 0.2, 0.85))
    m.add(anel(0.0372, 0.0009, 48, 6).mv(z=0.0235), LATAO_V)
    m.add(cil(0.0036, 0.012, 16, b=0.0008, em=(0, 0, 0.052)), CROMO)
    m.add(torno([(0, 0.0615), (0.0062, 0.0615), (0.0078, 0.0628), (0.0078, 0.0648), (0.0060, 0.0668), (0.0030, 0.0676), (0, 0.0678)], 24), liso("cfa553", 0.2, 0.85))
    for i in range(3): m.add(cil(0.006, 0.002, 12, b=0, em=(0.031 * math.cos(TAU * i / 3), 0.031 * math.sin(TAU * i / 3), -0.0015)), BORRACHA)
    m.salvar()


if __name__ == "__main__": rodar(T)
