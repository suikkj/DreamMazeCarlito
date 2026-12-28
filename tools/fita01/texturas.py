#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""Imagens impressas do Andar 1 da Fita 01: freada, adesivo, etiqueta, placa, riscos, ordem de serviço e planta do túnel.
  C:/Python312/python.exe tools/fita01/texturas.py      -> assets/fita01/tex/"""
import os
import random

import numpy as np
from PIL import Image, ImageDraw, ImageFilter, ImageFont

R = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", ".."))
S = R + "/assets/fita01/tex/"
os.makedirs(S, exist_ok=True)
F = R + "/assets/fonts/"
fonte = lambda n, t: ImageFont.truetype(F + n + ".ttf", t)
rng = np.random.default_rng(40)
random.seed(40)


def ruido(w, h, esc, oit=4):
    """ruído suave 0..1"""
    a = np.zeros((h, w))
    p = 1.0
    for o in range(oit):
        n = max(2, int(w / esc * 2 ** o)), max(2, int(h / esc * 2 ** o))
        im = Image.fromarray((rng.random((n[1], n[0])) * 255).astype(np.uint8)).resize((w, h), Image.BICUBIC)
        a += np.asarray(im, float) / 255 * p
        p *= .5
    a -= a.min()
    return a / a.max()


def suja(im, forca=.25, esc=160):
    a = np.asarray(im.convert("RGB"), float) / 255
    n = ruido(im.width, im.height, esc)[..., None]
    b = ruido(im.width, im.height, 9, 2)[..., None]
    a = a * (1 - forca * n) * (1 - .06 * b)
    return Image.fromarray((np.clip(a, 0, 1) * 255).astype(np.uint8))


def centro(d, y, t, f, cor, w):
    d.text(((w - d.textlength(t, font=f)) / 2, y), t, font=f, fill=cor)


# ---------------------------------------------------------------- freada: 3 trechos lado a lado; o 0 é o começo (nasce do nada)
def freada():
    W, H = 128, 2048
    o = Image.new("RGBA", (W * 3, H))
    for i in range(3):
        x = np.linspace(-1, 1, W)[None, :]
        y = np.linspace(0, 1, H)[:, None]
        frisos = .62 + .38 * (np.sin(x * 15.0 + .4 * i) > -.25)                  # os sulcos do pneu
        borda = np.clip((1 - np.abs(x)) * 5, 0, 1)
        fios = np.repeat(ruido(W, 64, 6, 3)[:1], H, 0) * .5 + ruido(W, H, 40, 5) * .6
        salta = .80 + .20 * np.sin(y * 90 + i) * np.sin(y * 37)
        a = borda * frisos * np.clip(.42 + fios * 1.25, 0, 1) * salta
        if i == 0:                                                                # quem corre em -Z freia do fim (v alto) para o começo
            a = a * np.clip((1 - y) * 60, 0, 1)
        a = a * (.84 + .16 * (1 - y) + .10 * i)
        c = np.zeros((H, W, 4))
        c[..., :3] = .016
        c[..., 3] = np.clip(a, 0, .93)
        o.paste(Image.fromarray((c * 255).astype(np.uint8), "RGBA"), (W * i, 0))
    o.save(S + "freada.png")


# ---------------------------------------------------------------- adesivo do painel
def camaleao(d, x, y, e, cor):
    q = [(-1.0, .05), (-.82, -.22), (-.5, -.42), (-.1, -.52), (.28, -.46), (.52, -.62), (.74, -.50), (.98, -.20), (.86, -.06), (.58, -.02), (.40, .10),
         (.46, .34), (.36, .36), (.26, .16), (-.12, .18), (-.16, .38), (-.27, .38), (-.24, .14), (-.52, .10), (-.70, .26), (-.62, .44), (-.42, .42), (-.46, .30), (-.36, .34), (-.36, .52), (-.66, .58), (-.88, .38)]
    d.polygon([(x + a * e, y + b * e) for a, b in q], fill=cor)
    d.ellipse([x + .62 * e, y - .42 * e, x + .80 * e, y - .24 * e], fill="#f3ecd6")
    d.ellipse([x + .69 * e, y - .36 * e, x + .75 * e, y - .30 * e], fill="#1b1b1b")


def adesivo():
    W, H = 940, 500
    im = Image.new("RGB", (W, H), "#efe6cc")
    d = ImageDraw.Draw(im)
    d.rectangle([0, 0, W, 158], fill="#2f7a46")
    d.text((34, 34), "EXPEDIÇÃO CAMALEÃO", font=fonte("Oswald", 82), fill="#f3ecd6")
    camaleao(d, 812, 268, 92, "#2f7a46")
    d.text((38, 186), "3 PASSAGEIROS E 1 GUIA", font=fonte("Oswald", 58), fill="#2b2a25")
    d.text((38, 292), "DIRIJA OLHANDO", font=fonte("Oswald", 72), fill="#a42a1e")
    d.text((38, 374), "PARA A FRENTE.", font=fonte("Oswald", 72), fill="#a42a1e")
    im = suja(im, .32)
    a = np.asarray(im, float)
    n = ruido(W, H, 60, 4)
    q = np.minimum.reduce([np.indices((H, W))[0], np.indices((H, W))[1], H - 1 - np.indices((H, W))[0], W - 1 - np.indices((H, W))[1]])
    a[(q < 14) & (n > .56)] = (188, 178, 156)                                     # beirada descascada
    Image.fromarray(a.astype(np.uint8)).save(S + "adesivo.png")


def etiqueta():
    W, H = 720, 376
    im = Image.new("RGB", (W, H), "#ece6d4")
    d = ImageDraw.Draw(im)
    d.rectangle([0, 0, W, 46], fill="#b8412e")
    for y in (150, 236, 322):
        d.line([24, y, W - 24, y], fill="#a9b4bd", width=3)
    f = fonte("Caveat", 90)
    d.text((38, 58), "QUINTAL. 135 min.", font=f, fill="#1f2a55")
    d.text((38, 138), "Não gravar", font=f, fill="#1f2a55")
    d.text((38, 224), "por cima.", font=f, fill="#1f2a55")
    d.line([34, 330, 372, 322], fill="#1f2a55", width=6)
    d.line([38, 342, 366, 336], fill="#1f2a55", width=5)
    suja(im, .22).save(S + "etiqueta.png")


def placa():
    W, H = 1240, 700
    im = Image.new("RGB", (W, H), "#e9e4d2")
    d = ImageDraw.Draw(im)
    d.rounded_rectangle([14, 14, W - 14, H - 14], 34, outline="#a42a1e", width=16)
    d.rectangle([14, 58, W - 14, 178], fill="#a42a1e")
    centro(d, 66, "AVISO AO USUÁRIO", fonte("Oswald", 84), "#f3ecd6", W)
    f = fonte("Oswald", 74)
    for i, t in enumerate(["EM CASO DE EMERGÊNCIA,", "PERMANEÇA NO VEÍCULO.", "EM CASO DE PERMANÊNCIA,", "AGUARDE."]):
        centro(d, 206 + i * 104 + (22 if i > 1 else 0), t, f, "#2b2a25", W)
    im = suja(im, .38)
    a = np.asarray(im, float)
    n = ruido(W, H, 90, 5)
    fe = np.array([116, 66, 38.])
    k = np.clip((n - .70) * 8, 0, 1)[..., None]
    a = a * (1 - k) + fe * (.7 + .5 * ruido(W, H, 8, 2)[..., None]) * k
    d2 = Image.fromarray(np.clip(a, 0, 255).astype(np.uint8))
    d3 = ImageDraw.Draw(d2)
    for x, y in ((46, 46), (W - 46, 46), (46, H - 46), (W - 46, H - 46)):
        d3.ellipse([x - 13, y - 13, x + 13, y + 13], fill="#6b6760", outline="#3b3833", width=3)
    d2.save(S + "placa_tunel.png")


def riscos():
    """39 riscos na parede: sete grupos de cinco e mais quatro"""
    W, H = 1600, 750
    m = Image.new("L", (W, H), 0)
    d = ImageDraw.Draw(m)
    n = 0
    for g in range(8):
        x0 = 70 + (g % 4) * 380 + random.randint(-14, 14)
        y0 = 70 + (g // 4) * 340 + random.randint(-14, 14)
        for i in range(5 if g < 7 else 4):
            if i < 4:
                a, b = (x0 + i * 58 + random.randint(-7, 7), y0 + random.randint(-12, 12)), (x0 + i * 58 + random.randint(-9, 9), y0 + 236 + random.randint(-18, 18))
            else:
                a, b = (x0 - 34, y0 + 196 + random.randint(-10, 10)), (x0 + 214, y0 + 40 + random.randint(-10, 10))
            for k in range(3):
                d.line([a[0] + random.randint(-2, 2), a[1], b[0] + random.randint(-2, 2), b[1]], fill=random.randint(150, 235), width=random.choice((4, 6, 8)))
            n += 1
    assert n == 39, n
    m = np.asarray(m.filter(ImageFilter.GaussianBlur(1.1)), float) / 255
    m = m * np.clip(.35 + 1.1 * ruido(W, H, 14, 3), 0, 1)
    o = np.zeros((H, W, 4))
    o[..., :3] = (.86, .83, .76)
    o[..., 3] = m
    Image.fromarray((np.clip(o, 0, 1) * 255).astype(np.uint8), "RGBA").save(S + "riscos.png")


def ordem():
    W, H = 840, 1188
    im = Image.new("RGB", (W, H), "#e8e2cd")
    d = ImageDraw.Draw(im)
    d.rectangle([50, 50, W - 50, 160], outline="#33322d", width=4)
    centro(d, 70, "ORDEM DE SERVIÇO", fonte("Oswald", 62), "#2b2a25", W)
    f, p = fonte("Oswald", 44), fonte("Oswald", 36)
    y = 206
    for t, q in (("Serviço: religar o túnel", f), ("", p), ("1. Fusível de 200 A no quadro.", f), ("", p), ("2. Nos doze monitores, marcar", f), ("    a entrada que AINDA NÃO", f), ("    ACONTECEU.", f), ("", p),
                 ("Obs.: as que já aconteceram", f), ("não se corrigem.", f)):
        d.text((66, y), t, font=q, fill="#2b2a25")
        if "ACONTECEU" in t:
            x0 = 66 + d.textlength("    ", font=q)
            d.line([x0, y + 62, 66 + d.textlength(t, font=q) + 14, y + 57], fill="#a42a1e", width=7)
        y += 70 if t else 34
    d.line([66, 1040, 470, 1040], fill="#33322d", width=3)
    d.text((66, 1050), "Visto do operador", font=p, fill="#5b584e")
    im = suja(im, .24)
    a = Image.new("RGBA", im.size, (0, 0, 0, 0))
    ImageDraw.Draw(a).ellipse([540, 890, 740, 1090], outline=(110, 70, 30, 92), width=13)
    im.paste(a.filter(ImageFilter.GaussianBlur(2)), (0, 0), a.filter(ImageFilter.GaussianBlur(2)))
    im.save(S + "ordem_servico.png")


def planta():
    """o túnel é um anel sem boca"""
    W, H = 1700, 1050
    im = Image.new("RGB", (W, H), "#23486b")
    d = ImageDraw.Draw(im)
    br = "#dce7ee"
    for x in range(0, W, 50):
        d.line([x, 0, x, H], fill="#2c5479", width=1)
    for y in range(0, H, 50):
        d.line([0, y, W, y], fill="#2c5479", width=1)
    d.rectangle([26, 26, W - 26, H - 26], outline=br, width=4)
    c, r = (640, 560), 330
    for q in (r, r - 74):
        d.ellipse([c[0] - q, c[1] - q, c[0] + q, c[1] + q], outline=br, width=7)
    for i in range(48):
        a = i * np.pi / 24
        d.line([c[0] + (r - 44) * np.cos(a), c[1] + (r - 44) * np.sin(a), c[0] + (r - 30) * np.cos(a), c[1] + (r - 30) * np.sin(a)], fill="#e7c65a", width=4)
    f, g = fonte("Oswald", 40), fonte("Oswald", 70)
    d.text((64, 50), "TÚNEL VIÁRIO · PLANTA", font=g, fill=br)
    centro(d, 505, "320 m", fonte("Oswald", 96), br, 1280)
    for ang, t in ((-8, "CONTROLE"), (-62, "SOS / VENTILAÇÃO"), (150, "RETORNO"), (52, "REFÚGIO")):
        a = np.radians(ang)
        p0, p1 = (c[0] + (r + 4) * np.cos(a), c[1] + (r + 4) * np.sin(a)), (c[0] + (r + 64) * np.cos(a), c[1] + (r + 64) * np.sin(a))
        d.line([*p0, *p1], fill=br, width=5)
        larg = d.textlength(t, font=f)
        d.text((p1[0] + (14 if np.cos(a) > 0 else -larg - 14), p1[1] - 26), t, font=f, fill=br)
    for i, t in enumerate(("Entrada: não consta", "Saída: não consta", "Escala 1:1000")):
        d.text((1190, 760 + i * 62), t, font=f, fill=br)
    suja(im, .30).save(S + "planta_tunel.png")


if __name__ == "__main__":
    for fn in (freada, adesivo, etiqueta, placa, riscos, ordem, planta):
        fn()
    fs = ["adesivo", "etiqueta", "placa_tunel", "riscos", "ordem_servico", "planta_tunel", "freada"]
    o = Image.new("RGB", (1500, 1000), "#777068")
    x = y = lh = 0
    for n in fs:
        q = Image.open(S + n + ".png").convert("RGBA")
        q.thumbnail((490, 480))
        if x + q.width > 1500:
            x, y, lh = 0, y + lh + 10, 0
        o.paste(q, (x, y), q)
        x += q.width + 10
        lh = max(lh, q.height)
    o.save("C:/dm-work/f02/ref/f01_tex.jpg", quality=90)
    print("texturas:", len(fs))
