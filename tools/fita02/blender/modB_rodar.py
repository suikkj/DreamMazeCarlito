# -*- coding: utf-8 -*-
"""modB_rodar.py — recria os modelos do modB (VILA, PISCINA, FLIPERAMA, ESCOLA, SHOPPING da Fita 02).
  blender -b --factory-startup --python tools/fita02/blender/modB_rodar.py -- nome1,nome2   (sem nomes = todos; vila/piscina/... = o grupo)
"""
import sys, os, importlib, traceback
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
sys.dont_write_bytecode = True
import modB_lib as L

GRUPOS = {}
for g in ("vila", "piscina", "fliperama", "cavalos", "escola", "shopping", "carro"):
    if not os.path.exists(os.path.join(L.AQUI, "modB_%s.py" % g)): continue
    antes = set(L.MODELOS); importlib.import_module("modB_" + g); GRUPOS[g] = [n for n in L.MODELOS if n not in antes]

arg = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
nomes = []
for a in (arg[0].split(",") if arg else list(GRUPOS)):
    nomes += GRUPOS.get(a, [a if a in L.MODELOS else "f02_" + a])
ruins = []
for n in nomes:
    try: L.rodar([n])
    except Exception: traceback.print_exc(); ruins.append(n)
print("MODB total", len(nomes), "erros", ruins)
