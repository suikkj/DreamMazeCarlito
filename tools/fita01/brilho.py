#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""Brilho de verdade de cada material com textura da Fita 01: média da textura vezes o tom pedido, em luz linear.
Textura escura vezes tom escuro dá um buraco preto que ninguém percebe lendo o código.

  C:/Python312/python.exe tools/fita01/brilho.py            os escuros (abaixo de 0,030), em scripts e modelos
  C:/Python312/python.exe tools/fita01/brilho.py --tudo     todos, do mais escuro ao mais claro
  C:/Python312/python.exe tools/fita01/brilho.py --tex metal|rust   texturas do acervo cujo nome bate, com a média

Referência: asfalto novo 0,03 a 0,05; madeira média 0,12; concreto 0,25; parede branca 0,7. Só o que é preto de propósito fica abaixo.
Linha com "escuro: motivo" num comentário é aceita."""
import glob
import os
import re
import sys

import numpy as np
from PIL import Image

R = os.path.abspath(os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "..")).replace("\\", "/") + "/"
TEX = R + "assets/fita02/ph/tex/"
_m = {}


def lin(c):
    c = np.asarray(c, float)
    return np.where(c <= .04045, c / 12.92, ((c + .055) / 1.055) ** 2.4)


def media(nome):
    if nome not in _m:
        p = TEX + nome + "_diff.jpg"
        _m[nome] = lin(np.asarray(Image.open(p).convert("RGB").resize((96, 96), Image.BOX), float) / 255).reshape(-1, 3).mean(0) if os.path.exists(p) else None
    return _m[nome]


def hexa(h):
    return lin([int(h[i:i + 2], 16) / 255 for i in (0, 2, 4)])


def lum(v):
    return float(np.dot(v, [.2126, .7152, .0722]))


def usos():
    for f in sorted(glob.glob(R + "scripts/fita01/**/*.gd", recursive=True)):
        for n, l in enumerate(open(f, encoding="utf-8").read().splitlines(), 1):
            for m in re.finditer(r'pbr\("([a-z0-9_]+)",\s*[\d.]+(?:,\s*(?:Color\("([0-9a-fA-F]{6})"\)|(Color\([\d., ]+\))))?([^)]*)', l):
                cor = hexa(m[2]) if m[2] else (lin([float(x) for x in re.findall(r"[\d.]+", m[3])[:3]]) if m[3] else np.ones(3))
                yield f[len(R):], n, m[1], cor, "so_relevo" in l[m.start():m.start() + 200], l
    f = R + "tools/fita01/blender/f01_modelos.py"
    for n, l in enumerate(open(f, encoding="utf-8").read().splitlines(), 1):
        for m in re.finditer(r'(phn|ph|uvn|uv)\|([a-z0-9_]+)\|[\d.]+\|([0-9a-fA-F]{6})?', l):
            yield f[len(R):], n, m[2], hexa(m[3]) if m[3] else np.ones(3), m[1] in ("uvn", "phn"), l


def main():
    if "--tex" in sys.argv:
        pad = re.compile(sys.argv[sys.argv.index("--tex") + 1])
        L = [(lum(media(n)), n) for n in {os.path.basename(p)[:-9] for p in glob.glob(TEX + "*_diff.jpg")} if pad.search(n)]
        for v, n in sorted(L, reverse=True):
            print("%.3f  %s" % (v, n))
        return 0
    vistos, L = set(), []
    for f, n, tex, cor, relevo, linha in usos():
        m = media(tex)
        if m is None:
            print("SEM TEXTURA", f, n, tex)
            continue
        v = lum(cor if relevo else m * cor)
        k = (f, tex, tuple(np.round(cor, 4)), relevo)
        if k in vistos:
            continue
        vistos.add(k)
        L.append((v, f, n, tex, "escuro:" in linha))
    L.sort()
    ruins = 0
    for v, f, n, tex, aceito in L:
        if "--tudo" in sys.argv or (v < .030 and not aceito):
            print("%.3f  %-46s %-28s%s" % (v, "%s:%d" % (f, n), tex, "  (de propósito)" if aceito else ""))
        ruins += v < .030 and not aceito
    print("%d materiais com textura, %d escuros demais" % (len(L), ruins))
    return 1 if ruins else 0


if __name__ == "__main__":
    sys.exit(main())
