# -*- coding: utf-8 -*-
"""Becos da Vila: tres plantas do mesmo labirinto (S0 = folha 03 do RAM-502). Saida: data/fita02/vila.json e tex/vila/planta_dia_{0,1,2}.jpg
  C:/Python312/python.exe tools/fita02/gerar_vila.py [semente]"""
import json, os, sys, random
from collections import deque
R = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
W0 = [[int(v) for v in l] for l in json.load(open(R + "/data/fita02/plantas_502.json", encoding="utf-8"))["folha_03"]["walls"]]; L, C = len(W0), len(W0[0])
ALVO = {"plantas": (5, 0), "primeiro": (11, 0), "varal": (8, C - 1), "maquinas": (0, 12)}          # celula encostada em cada casa
# parede interna: ("N", l, c) = entre (l-1,c) e (l,c);  ("O", l, c) = entre (l,c-1) e (l,c)
base = {("N", l, c): bool(W0[l][c] & 1) for l in range(1, L) for c in range(C)} | {("O", l, c): bool(W0[l][c] & 8) for l in range(L) for c in range(1, C)}
for (t, l, c), v in base.items(): assert v == bool((W0[l - 1][c] & 4) if t == "N" else (W0[l][c - 1] & 2)), (t, l, c)
SAIDA = [c for c in range(C) if not W0[L - 1][c] & 4]


def dist(w):
    """passos da avenida (por qualquer saida) ate cada celula"""
    d = {(L - 1, c): 1 for c in SAIDA}; f = deque(d)
    while f:
        l, c = f.popleft()
        for k, q in ((("N", l, c), (l - 1, c)), (("N", l + 1, c), (l + 1, c)), (("O", l, c), (l, c - 1)), (("O", l, c + 1), (l, c + 1))):
            if k in w and not w[k] and q not in d: d[q] = d[(l, c)] + 1; f.append(q)
    return d


def perto(a, b): ax, bx = [(k[2] + (0.5 if k[0] == "N" else 0), k[1] + (0 if k[0] == "N" else 0.5)) for k in (a, b)]; return abs(ax[0] - bx[0]) + abs(ax[1] - bx[1])


def tenta(rng, usadas, quer):
    """troca 8 pares (casa que afunda, casa que sobe ali perto) mantendo tudo ligado; quer = {alvo: -1 encurta, +1 alonga}"""
    w = dict(base); tr = []; d0 = dist(base); ks = list(base)
    for _ in range(4000):
        if len(tr) == 8: break
        a = rng.choice(ks)
        if a in usadas or not w[a] or any(a in p for p in tr) or any(perto(a, q) < 3 for p in tr for q in p): continue
        bs = [b for b in ks if not w[b] and b not in usadas and 1 <= perto(a, b) <= 2.6 and not any(b in p for p in tr)]
        if not bs: continue
        b = rng.choice(bs); w[a], w[b] = False, True
        if len(dist(w)) == L * C: tr.append((a, b))
        else: w[a], w[b] = True, False
    d = dist(w); nota = sum(max(-14, min(14, s * (d[ALVO[k]] - d0[ALVO[k]]))) for k, s in quer.items()); return nota, w, tr, d


def planta(i, w, nome):
    from PIL import Image, ImageDraw, ImageFont, ImageFilter
    import numpy as np
    W, H = 1400, 1500; g = np.random.default_rng(40 + i); a = np.full((H, W, 3), (228, 219, 196), float) + g.normal(0, 5, (H, W, 1)); im = Image.fromarray(a.clip(0, 255).astype("uint8")).filter(ImageFilter.GaussianBlur(0.7)); d = ImageDraw.Draw(im); fo = lambda n, t: ImageFont.truetype(R + "/assets/fonts/" + n, t); az = (34, 58, 104); x0, y0, k = 196, 330, 56
    d.rectangle([40, 40, W - 40, H - 40], outline=az, width=6); d.rectangle([56, 56, W - 56, H - 56], outline=az, width=2); d.text((W / 2, 130), "PLANTA DO DIA", font=fo("Oswald.ttf", 116), fill=az, anchor="mm"); d.text((W / 2, 226), "vale até a próxima badalada", font=fo("SpecialElite-Regular.ttf", 46), fill=(120, 40, 34), anchor="mm")
    ln = lambda p, q: d.line([p, q], fill=az, width=13)
    for (t, l, c), v in w.items():
        if v: x, y = x0 + c * k, y0 + l * k; ln((x, y), (x + k, y) if t == "N" else (x, y + k))
    for c in range(C):
        if c != ALVO["maquinas"][1]: ln((x0 + c * k, y0), (x0 + (c + 1) * k, y0))
        if c not in SAIDA: ln((x0 + c * k, y0 + L * k), (x0 + (c + 1) * k, y0 + L * k))
    for l in range(L):
        if l not in (ALVO["plantas"][0], ALVO["primeiro"][0]): ln((x0, y0 + l * k), (x0, y0 + (l + 1) * k))
        if l != ALVO["varal"][0]: ln((x0 + C * k, y0 + l * k), (x0 + C * k, y0 + (l + 1) * k))
    f = fo("SpecialElite-Regular.ttf", 34); casa = lambda x, y, t, an: (d.rectangle([x - 26, y - 26, x + 26, y + 26], fill=(172, 58, 44)), d.text((x + (0 if an[0] == "m" else 0), y + 44), t, font=f, fill=(60, 44, 40), anchor="ma"))
    casa(x0 - 70, y0 + 5.5 * k, "plantas", "m"); casa(x0 - 70, y0 + 11.5 * k, "1ª casa", "m"); casa(x0 + C * k + 70, y0 + 8.5 * k, "varal", "m"); d.rectangle([x0 + 12.5 * k - 26, y0 - 62, x0 + 12.5 * k + 26, y0 - 10], fill=(172, 58, 44)); d.text((x0 + 13.2 * k, y0 - 36), "máquinas", font=f, fill=(60, 44, 40), anchor="lm")
    y = y0 + L * k; d.rectangle([x0, y + 60, x0 + C * k, y + 150], fill=None, outline=az, width=3); d.text((W / 2, y + 105), "A V E N I D A", font=fo("Oswald.ttf", 44), fill=az, anchor="mm"); d.polygon([(W / 2 - 34, y + 224), (W / 2 + 34, y + 224), (W / 2, y + 176)], fill=az); d.text((W / 2, y + 256), "largo do poste", font=f, fill=(60, 44, 40), anchor="mm")
    d.multiline_text((90, H - 176), "NÃO MUDE DE CASA DURANTE A BADALADA.\nA ADMINISTRAÇÃO NÃO DEVOLVE MORADORES.", font=fo("SpecialElite-Regular.ttf", 38), fill=(120, 40, 34), spacing=14); d.text((W - 90, H - 78), "folha " + "ABC"[i], font=f, fill=(90, 80, 76), anchor="rm"); os.makedirs(R + "/assets/fita02/tex/vila", exist_ok=True); im.save(R + "/assets/fita02/tex/vila/planta_dia_%d.jpg" % i, quality=92)


if __name__ == "__main__":
    rng = random.Random(int(sys.argv[1]) if len(sys.argv) > 1 else 503); d0 = dist(base); assert len(d0) == L * C
    m1 = max((tenta(rng, set(), {"plantas": -1, "maquinas": 1, "varal": -1}) for _ in range(700)), key=lambda x: x[0] if len(x[2]) == 8 else -99); us = {k for p in m1[2] for k in p}
    m2 = max((tenta(rng, us, {"maquinas": -1, "varal": 1, "plantas": 1}) for _ in range(700)), key=lambda x: x[0] if len(x[2]) == 8 else -99); est = [base, m1[1], m2[1]]; mov = []
    for k in base:
        s = [int(w[k]) for w in est]
        if len(set(s)) > 1: mov.append({"t": k[0], "l": k[1], "c": k[2], "sobe": s})
    for i, w in enumerate(est): d = dist(w); assert len(d) == L * C; print("S%d" % i, {n: d[c] for n, c in ALVO.items()}, "paredes", sum(w.values())); planta(i, w, "S%d" % i)
    fixas = [[k[0], k[1], k[2]] for k in base if all(w[k] for w in est)]; print("fixas", len(fixas), "moveis", len(mov), "saidas", SAIDA)
    json.dump({"lin": L, "col": C, "saidas": SAIDA, "alvo": ALVO, "fixas": fixas, "moveis": mov}, open(R + "/data/fita02/vila.json", "w", encoding="utf-8"), ensure_ascii=False)
