#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""Revela as fotos do quintal: vídeo caseiro dos anos 90 (cor que escorre, linhas, branco estourado) e o estrago próprio de cada cena.
  C:/Python312/python.exe tools/fita01/quintal.py <pasta das vistas> <log>   -> assets/fita01/quintal/q_00..14.jpg (640 x 480)"""
import os
import re
import sys

import numpy as np
from PIL import Image, ImageDraw, ImageFilter

R = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", ".."))
S = R + "/assets/fita01/quintal/"
os.makedirs(S, exist_ok=True)
W, H = 640, 480
rng = np.random.default_rng(135)


def para(a):
    return Image.fromarray((np.clip(a, 0, 1) * 255).astype(np.uint8))


def de(im):
    return np.asarray(im.convert("RGB"), float) / 255


def borra(a, r):
    return de(para(a).filter(ImageFilter.GaussianBlur(r)))


def arrasta(a, dx, dy, n=24):
    """a mão mexeu com o obturador aberto"""
    s = np.zeros_like(a)
    for k in range(n):
        u = k / (n - 1) - .5
        s += np.roll(np.roll(a, int(round(dx * u)), 1), int(round(dy * u)), 0)
    return s / n


def mascara(fn, r):
    m = Image.new("L", (W, H), 0)
    fn(ImageDraw.Draw(m))
    return np.asarray(m.filter(ImageFilter.GaussianBlur(r)), float)[..., None] / 255


def rosto(a, x, y, r):
    """o rastreio falha bem em cima do rosto: as linhas escorrem para o lado"""
    x, y, r = x * W, y * H, max(9.0, r * W)
    o = a.copy()
    for l in range(max(0, int(y - r * 1.25)), min(H, int(y + r * 1.35))):
        k = int(rng.normal(0, r * .55)) + int(r * .5 * np.sin(l * .9))
        o[l] = np.roll(a[l], k, 0)
    o = borra(o, (1.2, 0) if False else 1.6)
    m = mascara(lambda d: d.ellipse([x - r * 1.05, y - r * 1.3, x + r * 1.05, y + r * 1.3], fill=255), 3.0)
    return a * (1 - m) + o * m


def gotas(a, n, tam, mancha=False):
    """água na lente: cada gota mostra a cena de ponta-cabeça"""
    base = borra(a, 2.6)
    vira = np.clip(borra(a[::-1, ::-1], 4.0) * .80 + borra(a, 26) * .34, 0, 1)
    o = base
    for _ in range(n):
        x, y = rng.uniform(0, W), rng.uniform(0, H)
        r = float(np.clip(rng.lognormal(np.log(tam), .62), 3, 58))
        alt = r * rng.uniform(.85, 1.35)
        ang = np.linspace(0, 2 * np.pi, 18)
        onda = 1 + .16 * np.sin(ang * 2 + rng.uniform(0, 6)) + .09 * np.sin(ang * 3 + rng.uniform(0, 6))
        pts = [(x + np.cos(q) * r * k, y + np.sin(q) * alt * k) for q, k in zip(ang, onda)]
        m = mascara(lambda d: d.polygon(pts, fill=255), max(1.4, r * .16)) * .82
        dentro = np.roll(np.roll(vira, int(x - W / 2) // 3, 1), int(y - H / 2) // 3, 0)
        yy, xx = np.mgrid[0:H, 0:W]
        luz = np.clip(1 - (((xx - x + r * .35) / r) ** 2 + ((yy - y + alt * .45) / alt) ** 2), 0, 1)[..., None]
        beira = np.clip((((xx - x) / r) ** 2 + ((yy - y) / alt) ** 2), 0, 1)[..., None]
        o = o * (1 - m) + np.clip(dentro * (1.04 - .30 * beira ** 3) + luz ** 8 * .22, 0, 1) * m
    return o


def tinta(a):
    """respingos laranja no vidro, fora de foco"""
    o = a
    cor = np.array([.93, .40, .09])
    for x, y, r, k in ((92, 372, 128, .93), (196, 446, 78, .90), (548, 96, 62, .82), (470, 60, 26, .7), (598, 180, 22, .7), (300, 420, 30, .75), (40, 230, 34, .72)):
        pts = [(x + np.cos(t) * r * rng.uniform(.80, 1.16), y + np.sin(t) * r * rng.uniform(.80, 1.16)) for t in np.linspace(0, 2 * np.pi, 22)]
        m = mascara(lambda d: d.polygon(pts, fill=255), 9) * k
        o = o * (1 - m) + (cor * (.72 + .45 * borra(a, 14))) * m
    return o


def dedo(a):
    m = mascara(lambda d: d.ellipse([430, -150, 860, 210], fill=255), 22)
    yy, xx = np.mgrid[0:H, 0:W]
    pele = np.array([.80, .47, .36]) * (.72 + .5 * np.clip((yy[..., None] + 40) / 260, 0, 1))
    return a * (1 - m) + pele * m


ESTRAGO = {
    0: lambda a: arrasta(a, 10, 46),
    2: lambda a: gotas(a, 120, 9),
    3: lambda a: arrasta(a, 9, 2),
    7: lambda a: a,
    12: lambda a: dedo(arrasta(a, 7, 5)),
    13: tinta,
    14: lambda a: a,
}


def video(a, i):
    """a fita: brilho nítido, cor mole e deslocada, realce de borda, linha e chuvisco"""
    y = a @ np.array([.299, .587, .114])
    c = a - y[..., None]
    c = np.stack([np.asarray(Image.fromarray((np.clip(c[..., k] * .5 + .5, 0, 1) * 255).astype(np.uint8)).resize((W // 9, H // 2), Image.BILINEAR).resize((W, H), Image.BILINEAR), float) / 255 for k in range(3)], -1) * 2 - 1
    c = np.roll(c, 5, 1)
    yb = np.asarray(Image.fromarray((np.clip(y, 0, 1) * 255).astype(np.uint8)).filter(ImageFilter.GaussianBlur(1.15)), float) / 255
    yy = yb + .45 * (yb - np.asarray(Image.fromarray((yb * 255).astype(np.uint8)).filter(ImageFilter.GaussianBlur(3.2)), float) / 255)
    yy = np.clip(yy, 0, None)
    yy = .055 + .93 * (yy ** .92)
    o = yy[..., None] + c * 1.12
    o = o * np.array([1.045, 1.0, .925]) + np.array([.012, .006, .018])
    alto = np.clip(o - .80, 0, 1)
    o = o + borra(np.clip(alto * 3, 0, 1), 9) * .22                               # o branco vaza
    lin = 1 - .055 * (np.arange(H) % 2)[:, None, None]
    o = o * lin + rng.normal(0, .017, (H, W, 1)) + np.repeat(rng.normal(0, .010, (H, 1, 1)), W, 1)
    for l in range(H - 12, H):                                                     # cabeçote
        o[l] = np.roll(o[l], int(rng.normal(14, 10)), 0) * .8 + rng.random((W, 1)) * .18
    if i % 4 == 1:
        l = int(rng.uniform(80, 360))
        o[l:l + 3] = o[l:l + 3] * .4 + rng.random((3, W, 1)) * .55
    xx, yv = np.meshgrid(np.linspace(-1, 1, W), np.linspace(-1, 1, H))
    return np.clip(o * (1 - .17 * (xx ** 2 + yv ** 2)[..., None]), 0, 1)


def main():
    pasta, log = sys.argv[1:3]
    rostos = {}
    for m in re.finditer(r"\[QUINTAL\] rosto (\d+) ([\d.-]+) ([\d.-]+) ([\d.-]+)", open(log, encoding="utf-8", errors="replace").read()):
        rostos.setdefault(int(m[1]), []).append(tuple(float(m[k]) for k in (2, 3, 4)))
    folha = Image.new("RGB", (5 * 320, 3 * 240))
    n = 0
    for i in range(15):
        f = "%s/q_%02d.jpg" % (pasta, i)
        if not os.path.exists(f):
            continue
        a = de(Image.open(f).convert("RGB").resize((W, H), Image.LANCZOS))
        for q in rostos.get(i, []):
            a = rosto(a, *q)
        a = ESTRAGO.get(i, lambda z: arrasta(z, 3, 2))(a)
        im = para(video(a, i))
        im.save(S + "q_%02d.jpg" % i, quality=90)
        folha.paste(im.resize((320, 240), Image.LANCZOS), ((i % 5) * 320, (i // 5) * 240))
        n += 1
    folha.save("C:/dm-work/f02/ref/quintal.jpg", quality=90)
    print("quintal:", n, "cenas; rostos", {k: len(v) for k, v in rostos.items()})


if __name__ == "__main__":
    main()
