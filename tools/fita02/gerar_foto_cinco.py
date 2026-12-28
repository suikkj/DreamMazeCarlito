# -*- coding: utf-8 -*-
"""A foto do quarto dela: os cinco da primeira expedicao, com o ceu pintado atras. Saida: assets/fita02/ui/con_foto.jpg
  blender -b --factory-startup --python tools/fita02/blender/retrato.py -- cinco        (retratos em C:/dm-work/f02/ref/cinco)
  C:/Python312/python.exe tools/fita02/gerar_foto_cinco.py"""
from PIL import Image, ImageDraw, ImageFont, ImageFilter
from scipy import ndimage as nd
import numpy as np, os, math
R = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__)))); REF = "C:/dm-work/f02/ref/cinco/"; g = np.random.default_rng(12); W, H = 1200, 840
passo = lambda x, a, b: (lambda t: t * t * (3 - 2 * t))(np.clip((x - a) / (b - a), 0, 1))
def ruido(h, w, e): return np.asarray(Image.fromarray((g.random((h // e + 3, w // e + 3)) * 255).astype("uint8")).resize((w + 2 * e, h + 2 * e), 3)).astype(float)[e:e + h, e:e + w] / 255.0
def fbm(h, w, e): return (ruido(h, w, e) + ruido(h, w, e // 2) * 0.5 + ruido(h, w, max(e // 4, 2)) * 0.25) / 1.75
y, x = np.mgrid[0:H, 0:W].astype(float)
# parede pintada: ceu de fim de tarde a giz, morro, sol
ceu = np.array([236, 206, 150.0]) * (1.02 - 0.22 * (y / H))[..., None]; nv = passo(fbm(H, W, 170), 0.52, 0.72)[..., None]; ceu = ceu * (1 - 0.35 * nv) + np.array([250, 236, 206]) * 0.35 * nv; r = np.hypot(x - 905, y - 175); ceu = ceu * (1 - passo(-r, -92, -86)[..., None]) + np.array([255, 244, 206]) * passo(-r, -92, -86)[..., None]; ceu += (np.exp(-(r / 260) ** 2) * 34)[..., None]
mo = 560 + 34 * np.sin(x / 210 + 0.6) + 16 * np.sin(x / 83); m = passo(y - mo, -2, 2)[..., None]; ceu = ceu * (1 - m) + np.array([150, 126, 78]) * (0.86 + 0.24 * fbm(H, W, 40))[..., None] * m; ceu *= (0.94 + 0.12 * ruido(H, W, 3))[..., None]; im = Image.fromarray(np.clip(ceu, 0, 255).astype("uint8")).filter(ImageFilter.GaussianBlur(2.2))
# da esquerda para a direita: Jerico, Oribela, Dottir, Kevin, Sunny
PX = 335; pe = 806
for n, cx, dy in (("jerico", 232, -8), ("exp4", 800, -14), ("exp3", 612, 2), ("sunny", 985, 4), ("oribela", 425, 8)):
    p = Image.open(REF + n + ".png").convert("RGBA"); k = PX * 2.10 / p.height; p = p.resize((int(p.width * k), int(p.height * k)), Image.LANCZOS); b = p.getchannel("A").getbbox(); p = p.crop(b); a = np.asarray(p).astype(float); al = a[..., 3] / 255; c = a[..., :3]; bd = np.clip(al - nd.gaussian_filter(np.roll(al, (3, -3), (0, 1)), 2.2), 0, 1); c = c * 0.78 * np.array([1.06, 0.98, 0.84]) + bd[..., None] * np.array([255, 226, 170]) * 0.85      # contraluz: rosto na penumbra, beirada acesa
    p = Image.fromarray(np.dstack([np.clip(c, 0, 255), a[..., 3]]).astype("uint8"), "RGBA"); q = Image.new("L", im.size, 0); ImageDraw.Draw(q).polygon([(cx - 50, pe + dy), (cx + 46, pe + dy), (cx - 130, pe + dy + 70), (cx - 240, pe + dy + 70)], fill=150); im.paste((58, 42, 24), (0, 0), q.filter(ImageFilter.GaussianBlur(9))); im.paste(p, (int(cx - p.width / 2), int(pe + dy - p.height)), p)
a = np.asarray(im.filter(ImageFilter.GaussianBlur(0.8))).astype(float); l = (a @ np.array([0.30, 0.59, 0.11]))[..., None]; se = np.concatenate([l * 1.04 + 12, l * 0.93 + 6, l * 0.72], 2); a = a * 0.52 + se * 0.48; v = 1 - 0.40 * (((x / W - 0.5) * 1.45) ** 2 + ((y / H - 0.5) * 1.45) ** 2); a = a * v[..., None] + ((g.random((H, W)) - 0.5) * 13)[..., None]; vz = np.exp(-((x + y * 0.35 - 40) / 90) ** 2)[..., None]; a = a * (1 - 0.35 * vz) + np.array([255, 176, 96]) * 0.35 * vz      # um vazamento de luz no canto
im = Image.fromarray(np.clip(a, 0, 255).astype("uint8")); q = Image.new("RGB", (W + 72, H + 176), "#f3efe4"); f = np.asarray(q).astype(float) + (fbm(H + 176, W + 72, 160) - 0.5)[..., None] * 20; q = Image.fromarray(np.clip(f, 0, 255).astype("uint8")); q.paste(im, (36, 36)); d = ImageDraw.Draw(q); d.text((72, H + 54), "nós cinco. foto: a mãe do Sunny", font=ImageFont.truetype(R + "/assets/fonts/Caveat.ttf", 78), fill="#2a3570"); q.save(R + "/assets/fita02/ui/con_foto.jpg", quality=92); print("ok", q.size)
