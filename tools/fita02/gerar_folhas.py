# -*- coding: utf-8 -*-
"""Ramo de folhas para folhagem(), sebe(), hera() e arvore().   C:/Python312/python.exe tools/fita02/gerar_folhas.py
Saída: assets/fita02/tex/ramo.png, 2048x1024. Metade esquerda: folhas. Direita: folhas com flores.
Canais: R = tom, G = flor (recebe a cor da flor), B = miolo (amarelo), A = recorte."""
from PIL import Image, ImageDraw, ImageFilter
import numpy as np, math, os
R = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__)))); g = np.random.default_rng(7); N = 1024; E = 2


def folha(w, tipo, tom):
    """uma folha (ou pétala) apontando para cima, base no meio de baixo; RGBA"""
    h = int(w * (1.75 if tipo == "folha" else 1.25)); im = Image.new("RGBA", (w, h), (0, 0, 0, 0)); d = ImageDraw.Draw(im); P = []
    for s in (1, -1):
        for t in (np.linspace(0, 1, 26) if s == 1 else np.linspace(1, 0, 26)):
            r = (math.sin(math.pi * t ** 0.80) ** 0.85 * (1 - 0.30 * t)) if tipo == "folha" else math.sin(math.pi * min(1, t ** 1.25) * 0.93) ** 0.7
            P.append((w / 2 + s * r * w * 0.485, h - 1 - t * (h - 2)))
    b = 1 if tipo == "folha" else 0; c = lambda v: (int(np.clip(v, 0, 1) * 255), 0 if b else 255, 0, 255); d.polygon(P, fill=c(tom)); m = im.split()[3]
    x = np.linspace(-1, 1, w)[None, :]; y = np.linspace(1, 0, h)[:, None]
    if b:
        k = tom * (0.86 + 0.16 * np.where(x > 0, 1.0, 0.25) + 0.10 * y - 0.16 * np.abs(x) ** 3); nerv = np.exp(-(x / 0.045) ** 2) * 0.20
        for i in range(6): y0 = 0.10 + i * 0.145; nerv = nerv + np.exp(-((y - y0 - np.abs(x) * 0.26) / 0.012) ** 2) * 0.085 * (np.abs(x) > 0.05)
        k = k + nerv * tom
    else: k = tom * (0.72 + 0.34 * y - 0.10 * np.cos(x * 9) * (1 - y) + 0 * x)
    a = np.asarray(im).copy(); a[..., 0] = (np.clip(np.broadcast_to(k, (h, w)), 0, 1) * 255).astype("uint8"); im = Image.fromarray(a, "RGBA"); im.putalpha(m); return im


def cola(tela, f, x, y, ang):
    """base da folha em (x, y), girada ang (0 = para cima, horário)"""
    w, h = f.size; q = Image.new("RGBA", (2 * h, 2 * h), (0, 0, 0, 0)); q.paste(f, (h - w // 2, 0)); q = q.rotate(-math.degrees(ang), 3, center=(h, h)); s = q.split()[3].filter(ImageFilter.GaussianBlur(5 * E)); px, py = int(x - h), int(y - h)
    a = np.asarray(tela).copy(); H, W = a.shape[:2]; x0, y0 = max(0, px), max(0, py); x1, y1 = min(W, px + 2 * h), min(H, py + 2 * h)
    if x1 <= x0 or y1 <= y0: return tela
    r = a[y0:y1, x0:x1].astype(np.float32); sb = np.asarray(s).astype(np.float32)[y0 - py:y1 - py, x0 - px:x1 - px, None] / 255; r[..., :1] *= 1 - 0.42 * sb                    # sombra da folha de cima na de baixo
    f_ = np.asarray(q).astype(np.float32)[y0 - py:y1 - py, x0 - px:x1 - px]; k = f_[..., 3:] / 255; r[..., :3] = r[..., :3] * (1 - k) + f_[..., :3] * k; r[..., 3:] = np.maximum(r[..., 3:], f_[..., 3:]); a[y0:y1, x0:x1] = r.astype("uint8"); return Image.fromarray(a, "RGBA")


def ramo(flores):
    T = N * E; t = Image.new("RGBA", (T, T), (0, 0, 0, 0)); L = []
    for camada, (n, r0, r1, w0, w1, tom) in enumerate(((24, 0.24, 0.40, 150, 200, 0.46), (22, 0.14, 0.34, 146, 190, 0.62), (18, 0.04, 0.24, 132, 176, 0.80), (12, 0.0, 0.16, 116, 150, 0.96))):
        for i in range(n): a = math.tau * (i + camada * 0.37) / n + g.normal(0, 0.16); r = g.uniform(r0, r1); L.append((r, a, g.uniform(w0, w1), tom * g.uniform(0.86, 1.10)))
    d = ImageDraw.Draw(t)
    for i in range(7): a = math.tau * i / 7 + g.normal(0, 0.2); d.line([(T / 2 + math.sin(a + 0.25 * k / 8) * T * 0.36 * k / 8, T / 2 - math.cos(a + 0.25 * k / 8) * T * 0.36 * k / 8) for k in range(9)], fill=(92, 0, 0, 255), width=6 * E)
    for r, a, w, tom in L: t = cola(t, folha(int(w * E * 0.62), "folha", min(1, tom)), T / 2 + math.sin(a) * r * T * 0.86, T / 2 - math.cos(a) * r * T * 0.86, a + g.normal(0, 0.42))
    if flores:
        for cx, cy, w in ((0.36, 0.37, 118), (0.66, 0.44, 132), (0.45, 0.69, 124)):
            for volta, (n, e, tom) in enumerate(((6, 1.0, 0.80), (5, 0.74, 0.96))):
                for i in range(n): t = cola(t, folha(int(w * E * 0.62 * e), "petala", tom * g.uniform(0.94, 1.04)), cx * T, cy * T, math.tau * (i + 0.5 * volta) / n + g.normal(0, 0.08))
            d = ImageDraw.Draw(t); q = w * E * 0.17; d.ellipse((cx * T - q, cy * T - q, cx * T + q, cy * T + q), fill=(232, 0, 255, 255))
    return t.resize((N, N), Image.LANCZOS)


im = Image.new("RGBA", (2 * N, N)); im.paste(ramo(False), (0, 0)); im.paste(ramo(True), (N, 0)); a = np.asarray(im).copy()
for s in (2, 4, 8, 16, 32):                       # sangra a cor para fora do recorte (sem franja escura nos mipmaps)
    b = np.asarray(Image.fromarray(np.dstack([a[..., :3] * (a[..., 3:] > 0), a[..., 3]]).astype("uint8"), "RGBA").filter(ImageFilter.BoxBlur(s))).astype(np.float32); vaz = (a[..., 3] == 0) & (b[..., 3] > 3) & (a[..., 0] == 0); a[vaz, :3] = np.clip(b[vaz, :3] * 255 / b[vaz, 3:], 0, 255).astype("uint8")
Image.fromarray(a, "RGBA").resize((1024, 512), Image.LANCZOS).save(R + "/assets/fita02/tex/ramo.png")
p = Image.new("RGB", (1024, 512), (24, 34, 18)); q = np.asarray(Image.open(R + "/assets/fita02/tex/ramo.png")).astype(np.float32) / 255; c = q[..., :1] * np.array([106, 146, 62.0]) * (1 - q[..., 1:2]) + q[..., :1] * np.array([240, 176, 200.0]) * q[..., 1:2]; c = c * (1 - q[..., 2:3]) + np.array([232, 184, 40.0]) * q[..., 2:3]; k = (q[..., 3:] > 0.4); Image.fromarray((np.asarray(p) * (1 - k) + c * k).astype("uint8")).save("C:/dm-work/f02/ref/ramo.jpg", quality=90); print("cobertura", (q[:, :512, 3] > 0.4).mean(), (q[:, 512:, 3] > 0.4).mean())
