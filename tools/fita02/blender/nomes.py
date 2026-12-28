# -*- coding: utf-8 -*-
"""Acusa dois geradores gravando o mesmo modelo (o segundo apaga o primeiro sem aviso: ja trocou quiosque de shopping por
um de praia e carrinho de bate-bate por carrinho de mercado).   python tools/fita02/blender/nomes.py   -> sai com 1 se houver"""
import re, glob, os, sys, collections
o = collections.defaultdict(set)
for f in glob.glob(os.path.join(os.path.dirname(os.path.abspath(__file__)), "*.py")):
    for m in re.finditer(r'grava\(\s*"((?:f02|cri)_[a-z0-9_]+)"', open(f, encoding="utf-8").read()): o[m.group(1)].add(os.path.basename(f))
r = {k: v for k, v in o.items() if len(v) > 1}
for k, v in sorted(r.items()): print("[nomes] REPETIDO", k, sorted(v))
print("[nomes] %d modelos, %d nomes repetidos" % (len(o), len(r))); sys.exit(1 if r else 0)
