#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""modB_tex.py — imagens próprias dos modelos do modB (rótulos, estampas, telas, madeira descascada). Chamado pela modB_lib.
  C:/Python312/python.exe tools/fita02/blender/modB_tex.py <pasta de saida> [arquivo ...]   (sem arquivo = todas)"""
import os, sys, math, random
import numpy as np
from scipy import ndimage as ndi
from PIL import Image, ImageDraw, ImageFont, ImageFilter

PROJ = os.path.abspath(os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "..", ".."))
FT, PH = PROJ + "/assets/fonts/", PROJ + "/assets/fita02/ph/tex/"
TEX = {}


def tex(nome):
    def d(f): TEX[nome] = f; return f
    return d


def fonte(n, t): return ImageFont.truetype(FT + n + ".ttf" if not n.endswith(".ttf") else "C:/Windows/Fonts/" + n, t)
def cor(h): h = h.lstrip("#"); return tuple(int(h[i:i + 2], 16) for i in (0, 2, 4))


def fbm(n, beta=1.6, ax=1.0, ay=1.0, sem=0, m=None):
    """ruído periódico (repete sem emenda), histograma uniforme 0..1. ax/ay grandes = manchas compridas naquele eixo"""
    m = m or n; r = np.random.default_rng(sem); w = np.fft.fft2(r.standard_normal((m, n)))
    ky = np.fft.fftfreq(m)[:, None] * m * ay; kx = np.fft.fftfreq(n)[None, :] * n * ax
    k = np.sqrt(kx * kx + ky * ky); k[0, 0] = 1e9
    a = np.real(np.fft.ifft2(w / k ** beta)); o = a.ravel().argsort().argsort().reshape(a.shape)
    return o / (o.size - 1.0)


def suave(a, b, x): t = np.clip((x - a) / (b - a), 0, 1); return t * t * (3 - 2 * t)
def mix(a, b, t): t = t[..., None] if np.ndim(t) == 2 else t; return a * (1 - t) + b * t
def img(a): return Image.fromarray(np.clip(a, 0, 255).astype(np.uint8))


def normal(h, forca=4.0):
    """mapa normal OpenGL a partir de altura (0..1), periódico"""
    dx = (np.roll(h, -1, 1) - np.roll(h, 1, 1)) * forca * h.shape[1] / 512; dy = (np.roll(h, -1, 0) - np.roll(h, 1, 0)) * forca * h.shape[0] / 512
    n = np.stack([-dx, dy, np.ones_like(h)], -1); n /= np.linalg.norm(n, axis=-1, keepdims=True); return img((n * 0.5 + 0.5) * 255)


def ph(nome, n=1024): return np.asarray(Image.open(PH + nome + "_diff.jpg").convert("RGB").resize((n, n), Image.LANCZOS)).astype(float)


def escreve(d, xy, t, f, c, anchor="mm", larg=None):
    if larg:
        while f.size > 8 and d.textlength(t, font=f) > larg: f = f.font_variant(size=f.size - 1)
    d.text(xy, t, font=f, fill=c, anchor=anchor); return f


def sujar(im, sem=1, forca=0.18, tom=(70, 58, 40)):
    a = np.asarray(im.convert("RGB")).astype(float); h, w = a.shape[:2]
    m = suave(0.45, 1.0, fbm(w, 1.5, 1, 1, sem, h)) * forca; return img(mix(a, np.array(tom, float), m))


# ------------------------------------------------------------------ madeira pintada descascada (fibra na vertical)
def _madeira_pintada(tinta, cobre, sem, base="kitchen_wood"):
    n = 1024; md = ph(base, n); g = fbm(n, 1.1, 9, 1, sem); lento = fbm(n, 1.9, 2.5, 1, sem + 1); fino = fbm(n, 0.7, 5, 1, sem + 2)
    v = 0.50 * lento + 0.36 * g + 0.14 * fino; lim = np.quantile(v, cobre)
    mask = 1 - suave(lim - 0.012, lim + 0.012, v)                        # 1 = tinta
    borda = np.clip(ndi.gaussian_filter(mask, 3.0, mode="wrap") * (1 - ndi.gaussian_filter(mask, 3.0, mode="wrap")) * 4, 0, 1)
    t = np.array(cor(tinta), float) * (0.93 + 0.10 * fbm(n, 1.5, 1, 1, sem + 3))[..., None]
    rach = suave(0.965, 0.995, fbm(n, 0.75, 14, 1, sem + 4)); t = mix(t, t * 0.62, rach * 0.8)
    esc = suave(0.55, 1.0, fbm(n, 1.9, 1.5, 1, sem + 5)); t = mix(t, t * np.array([0.86, 0.80, 0.68]), esc * 0.55)
    madeira = md * 1.05 * (0.80 + 0.3 * g)[..., None]
    a = mix(madeira, t, mask); a = mix(a, a * 0.55, borda * (1 - mask) * 0.9)
    h = mask * 0.5 + 0.18 * g + 0.10 * fino - rach * 0.12
    return img(a), normal(ndi.gaussian_filter(h, 0.8, mode="wrap"), 3.2)


@tex("madeira_branca.jpg")
def _(p): a, b = _madeira_pintada("ece8dc", 0.80, 11); a.save(p, quality=88)
@tex("madeira_branca_nor.png")
def _(p): a, b = _madeira_pintada("ece8dc", 0.80, 11); b.resize((512, 512), Image.LANCZOS).save(p)


# ------------------------------------------------------------------ vila
TECLAS = ["1234567890-=", "QWERTYUIOP´", "ASDFGHJKLÇ~", "ZXCVBNM,.;/", "@*§+"]


@tex("teclas.png")
def _(p):
    im = Image.new("RGB", (1024, 768), cor("e6dec8")); d = ImageDraw.Draw(im); f = fonte("SpecialElite-Regular", 92)
    for i, c in enumerate("".join(TECLAS)):
        x, y = (i % 8) * 128 + 64, (i // 8) * 128 + 64
        d.ellipse((x - 62, y - 62, x + 62, y + 62), fill=cor("efe8d4")); b = d.textbbox((0, 0), c, font=f); d.text((x - (b[0] + b[2]) / 2, y - (b[1] + b[3]) / 2), c, font=f, fill=cor("1c1a18"))
        d.ellipse((x - 62, y - 62, x + 62, y + 62), outline=cor("a89c80"), width=3)
    sujar(im, 5, 0.22).save(p)


def _fone(d, cx, cy, r, c):
    """pictograma de monofone"""
    d.arc((cx - r, cy - r * 0.55, cx + r, cy + r * 1.45), 200, 340, fill=c, width=int(r * 0.42))
    for s in (-1, 1): d.rounded_rectangle((cx + s * r * 0.80 - r * 0.30, cy - r * 0.05, cx + s * r * 0.80 + r * 0.30, cy + r * 0.50), r * 0.12, fill=c)


@tex("orelhao_adesivo.png")
def _(p):
    im = Image.new("RGB", (512, 512), cor("f1efe6")); d = ImageDraw.Draw(im); d.ellipse((14, 14, 498, 498), outline=cor("1c4f8f"), width=20)
    _fone(d, 256, 190, 120, cor("1c4f8f")); escreve(d, (256, 330), "TELEFONE", fonte("BarlowCondensed-SemiBold", 84), cor("1c4f8f")); escreve(d, (256, 402), "PÚBLICO", fonte("BarlowCondensed-SemiBold", 70), cor("1c4f8f"))
    sujar(im, 8, 0.4).save(p)


@tex("orelhao_rotulo.png")
def _(p):
    im = Image.new("RGB", (512, 640), cor("eceae0")); d = ImageDraw.Draw(im); az, ve = cor("1d3f73"), cor("b3261e")
    d.rectangle((0, 0, 512, 104), fill=az); escreve(d, (256, 54), "TELEFONE PÚBLICO", fonte("BarlowCondensed-SemiBold", 66), cor("f4f1e6"), larg=470)
    f = fonte("BarlowCondensed-SemiBold", 40)
    for i, t in enumerate(["1  RETIRE O FONE DO GANCHO", "2  AGUARDE O SINAL", "3  COLOQUE A FICHA", "4  DISQUE O NÚMERO"]): escreve(d, (30, 150 + i * 56), t, f, cor("22252a"), "lm", 460)
    d.line((30, 378, 482, 378), fill=az, width=4); escreve(d, (256, 412), "LIGAÇÃO GRATUITA", fonte("BarlowCondensed-SemiBold", 40), ve)
    for i, (a, b) in enumerate([("POLÍCIA", "190"), ("SAMU", "192"), ("BOMBEIROS", "193")]): escreve(d, (40, 470 + i * 54), a, f, cor("22252a"), "lm"); escreve(d, (472, 470 + i * 54), b, fonte("BarlowCondensed-SemiBold", 50), ve, "rm")
    sujar(im, 9, 0.35).save(p)


if __name__ == "__main__":
    saida = sys.argv[1]; os.makedirs(saida, exist_ok=True)
    for n in sys.argv[2:] or list(TEX):
        TEX[n](os.path.join(saida, n)); print("tex", n)
