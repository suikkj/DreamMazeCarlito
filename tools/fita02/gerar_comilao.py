#!/usr/bin/env python3
"""Labirintos do Comilão (e, no nível 1, a planta da Casa dos espelhos): data/fita02/comilao.json.
19 x 21, simétricos, sem beco sem saída, com túnel lateral e enfermaria no meio.
Legenda: # parede · . pastilha · o pastilha grande · - porta da enfermaria · espaço = vazio.
Uso: python3.12 tools/fita02/gerar_comilao.py"""
import json, os, random
from collections import deque
W, H = 19, 21
FORA = {(3, 4), (4, 4), (5, 4)}
DIRS = ((1, 0), (-1, 0), (0, 1), (0, -1))


def gerar(seed):
    r = random.Random(seed)
    g = [["#"] * W for _ in range(H)]
    cel = [(x, y) for x in range(5) for y in range(10) if (x, y) not in FORA]
    def abre(a, b):
        for m in (False, True):
            (ax, ay), (bx, by) = [((8 - x) if m else x, y) for x, y in (a, b)]
            for x, y in ((ax * 2 + 1, ay * 2 + 1), (bx * 2 + 1, by * 2 + 1), (ax + bx + 1, ay + by + 1)): g[y][x] = "."
    def viz(c): return [(c[0] + dx, c[1] + dy) for dx, dy in DIRS if (c[0] + dx, c[1] + dy) in cel]
    def aberto(a, b): return g[a[1] + b[1] + 1][a[0] + b[0] + 1] != "#"
    pilha, vis = [(4, 9)], {(4, 9)}
    while pilha:
        v = [n for n in viz(pilha[-1]) if n not in vis]
        if not v: pilha.pop(); continue
        n = r.choice(v); abre(pilha[-1], n); vis.add(n); pilha.append(n)
    for y in (0, 9): abre((3, y), (4, y))
    g[9][0] = g[9][W - 1] = " "
    def graus(x, y): return sum(0 <= x + dx < W and g[y + dy][x + dx] != "#" for dx, dy in DIRS)
    for c in cel:
        while graus(c[0] * 2 + 1, c[1] * 2 + 1) < 2 or (r.random() < 0.28 and [n for n in viz(c) if not aberto(c, n)]):
            abre(c, r.choice([n for n in viz(c) if not aberto(c, n)]))
    for x in range(8, 11): g[9][x] = " "
    g[8][9] = "-"
    for x, y in ((1, 3), (17, 3), (1, 15), (17, 15)): g[y][x] = "o"
    g[15][9] = " "
    return ["".join(l) for l in g]


def conferir(m):
    livre = lambda x, y: m[y][x % W] not in "#-" and not (y == 9 and 8 <= x <= 10)
    ini, vis, f = (9, 15), {(9, 15)}, deque([(9, 15)])
    while f:
        x, y = f.popleft()
        for dx, dy in DIRS:
            n = ((x + dx) % W, y + dy)
            if n not in vis and livre(*n): vis.add(n); f.append(n)
    todas = {(x, y) for y in range(H) for x in range(W) if livre(x, y)}
    becos = [c for c in todas if sum(livre(c[0] + dx, c[1] + dy) for dx, dy in DIRS) < 2]
    return todas == vis and not becos and all(l == l[::-1] for l in m) and (9, 7) in todas and (9, 15) in todas


if __name__ == "__main__":
    fases, s = [], 0
    while len(fases) < 3:
        s += 1; m = gerar(s)
        if conferir(m): fases.append(m)
    raiz = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
    json.dump({"largura": W, "altura": H, "fases": fases}, open(os.path.join(raiz, "data/fita02/comilao.json"), "w", encoding="utf-8"), ensure_ascii=False, indent=1)
    for m in fases: print("\n".join(m), sum(l.count(".") + l.count("o") for l in m), "pastilhas\n")
