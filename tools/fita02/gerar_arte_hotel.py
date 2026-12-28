# -*- coding: utf-8 -*-
"""Arte do Hotel (andar 9).  Saída: assets/fita02/tex/hot_*.jpg|png
  C:/Python312/python.exe tools/fita02/gerar_arte_hotel.py [nomes]     quadros = pinta a óleo as capturas de C:/dm-work/f02/filme (as mesmas do cinema do Shopping)"""
from PIL import Image, ImageDraw, ImageFont, ImageFilter, ImageOps, ImageChops
import numpy as np, os, math, sys
R = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__)))); F = R + "/assets/fonts/"; T = R + "/assets/fita02/tex/"; CAP = "C:/dm-work/f02/filme/"; g = np.random.default_rng(9); PI, TAU = math.pi, math.tau
def fo(n, t): return ImageFont.truetype(F + n, t)
def ruido(h, w, e): return np.asarray(Image.fromarray((g.random((h // e + 2, w // e + 2)) * 255).astype("uint8")).resize((w, h), 3)) / 255.0
def img(a): return Image.fromarray(np.clip(a, 0, 255).astype("uint8"))
def rgb(h): return np.array([int(h[i:i + 2], 16) for i in (0, 2, 4)], float)
def meio(d, xy, t, f, c, **k): d.multiline_text(xy, t, font=f, fill=c, anchor="mm", align="center", **k)
def papel(im, forca=7, manchas=10):
    a = np.asarray(im.convert("RGB")).astype(float); h, w = a.shape[:2]; a += (ruido(h, w, 2) - 0.5)[..., None] * forca + (ruido(h, w, 160) - 0.5)[..., None] * manchas; return img(a)
def passo(x, a, b): t = np.clip((x - a) / (b - a), 0, 1); return t * t * (3 - 2 * t)
def giro_ruido(n, e):                                                       # ruído que emenda (lado = n)
    k = g.random((n // e, n // e)); k = np.pad(k, 1, mode="wrap"); return np.asarray(Image.fromarray((k * 255).astype("uint8")).resize((n + 2 * e, n + 2 * e), 3))[e:-e, e:-e] / 255.0


# ------------------------------------------------------------------ estampas que emendam
def malha_ogival(n, amp=0.215):
    """devolve (distância à linha, u, v, qual célula): u, v no centro da célula, em -0,5..0,5 da largura do ladrilho"""
    y, x = (np.mgrid[0:n, 0:n] + 0.5) / n; c = np.cos(TAU * y); inc = np.sqrt(1 + (amp * TAU * np.sin(TAU * y)) ** 2); d = np.full((n, n), 9.0)
    for k in (-1, 0, 1, 2, 3): d = np.minimum(d, np.abs(x - (k * 0.5 + (-1) ** k * amp * c)) / inc)
    u1, v1 = x - 0.25, y - 0.5; u2, v2 = (x - 0.75 + 0.5) % 1 - 0.5, (y + 0.5) % 1 - 0.5; dentro = (x > amp * c) & (x < 0.5 - amp * c); return d, np.where(dentro, u1, u2), np.where(dentro, v1, v2), dentro


def casulo(u, v, w, h):
    """0..1 dentro do casulo, com as voltas do fio"""
    t = np.clip(v / h, -1, 1); la = w * np.sqrt(np.clip(1 - np.abs(t) ** 2.2, 0, 1)) * (1 - 0.22 * t); m = passo(la - np.abs(u), 0, 0.004) * (np.abs(v) < h); fio = 0.5 + 0.5 * np.cos((v + 0.55 * u * np.sign(np.sin(v * 60)) + 0.10 * np.cos(u / w * 1.4)) * TAU * 34); return m, fio


def flor(u, v, r, n=6, a0=0.0):
    a = np.arctan2(v, u) + a0; q = np.hypot(u, v); p = r * (0.42 + 0.58 * np.abs(np.cos(a * n / 2)) ** 0.7); return passo(p - q, 0, 0.004), passo(r * 0.30 - q, 0, 0.003)


def carpete(nome, fundo, escuro, ouro, claro):
    n = 1024; d, u, v, dentro = malha_ogival(n); a = np.ones((n, n, 3)) * rgb(fundo); a = a * (1 - 0.35 * passo(0.10 - d, 0, 0.10)[..., None])
    def poe(m, c): a[:] = a * (1 - m[..., None]) + rgb(c) * m[..., None]
    poe(passo(0.030 - d, 0, 0.003), escuro); poe(passo(0.020 - d, 0, 0.003), ouro); poe(passo(0.0075 - d, 0, 0.003), escuro)
    for s in (-1, 1):                                                       # folhas abraçando o casulo
        for k in range(5): vv = v - (-0.20 + 0.10 * k); uu = u * s - (0.085 - 0.012 * abs(k - 2)); c, q = math.cos(0.75), math.sin(0.75); x, y = uu * c + vv * q, -uu * q + vv * c; poe(passo(1 - (x / 0.050) ** 2 - (y / 0.0155) ** 2, 0, 0.18), ouro); poe(passo(1 - (x / 0.040) ** 2 - (y / 0.0030) ** 2, 0, 0.3), escuro)
    m, fio = casulo(u, v, 0.060, 0.185); poe(passo(m, 0.2, 0.9), escuro); m, fio = casulo(u, v, 0.050, 0.172); poe(m * (0.45 + 0.55 * fio), claro)
    for vy in (-0.33, 0.33): p, mi = flor(u, v - vy, 0.055); poe(p, claro); poe(mi, ouro)
    p, mi = flor(u, np.abs(v) - 0.5, 0.034, 8); poe(p, ouro); a *= (0.86 + 0.28 * giro_ruido(n, 2))[..., None] * (0.93 + 0.14 * giro_ruido(n, 64))[..., None]; img(a).filter(ImageFilter.GaussianBlur(0.6)).save(T + nome, quality=93)


def papel_parede(nome, fundo, tom, brilho):
    """damasco: narcisos espelhados na malha ogival, tom sobre tom"""
    n = 1024; d, u, v, dentro = malha_ogival(n, 0.20); a = np.ones((n, n, 3)) * rgb(fundo); lis = 0.5 + 0.5 * np.sin((np.arange(n) + 0.5) / n * TAU * 128); a *= (0.975 + 0.05 * lis)[None, :, None]
    def poe(m, c, k=1.0): a[:] = a * (1 - (m * k)[..., None]) + rgb(c) * (m * k)[..., None]
    poe(passo(0.017 - d, 0, 0.004), tom); poe(passo(0.006 - d, 0, 0.003), fundo); x = np.abs(u)
    poe(passo(0.0055 - np.abs(x - 0.0), 0, 0.003) * (v > -0.02) * (v < 0.36), tom)
    for k, (y0, l, inc) in enumerate(((0.30, 0.17, 0.95), (0.20, 0.20, 1.15), (0.09, 0.17, 1.30))):       # folhas compridas do narciso
        c, s = math.cos(inc), math.sin(inc); xx, yy = x, -(v - y0); q, w = xx * c + yy * s, -xx * s + yy * c; w = w + 1.6 * q * q; poe(passo(1 - np.abs(w) / (0.020 * np.sqrt(np.clip(np.sin(np.clip(q / l, 0, 1) * PI), 0, 1)) + 1e-4), 0, 0.2) * (q > 0) * (q < l), tom)
    p, mi = flor(x, v + 0.11, 0.125, 6, PI / 2); poe(p, tom); poe(passo(0.052 - np.hypot(x, v + 0.11), 0, 0.004), fundo); poe(passo(0.044 - np.hypot(x, v + 0.11), 0, 0.004), brilho); poe(passo(0.020 - np.hypot(x, v + 0.11), 0, 0.004), tom)
    for s in range(6): a_ = PI / 2 + s * PI / 3; poe(passo(0.0022 - np.abs(-(u) * math.sin(a_) + (v + 0.11) * math.cos(a_)), 0, 0.002) * (np.hypot(u, v + 0.11) > 0.055) * (np.hypot(u, v + 0.11) < 0.10) * ((u) * math.cos(a_) + (v + 0.11) * math.sin(a_) > 0), fundo)
    p, mi = flor(x - 0.075, v - 0.0 + 0.27, 0.045, 6); poe(p, tom); poe(mi, brilho); a *= (0.965 + 0.07 * giro_ruido(n, 3))[..., None] * (0.95 + 0.10 * giro_ruido(n, 128))[..., None]; img(a).save(T + nome, quality=92)


def papel_crianca():
    n = 1024; im = Image.new("RGB", (n * 2, n * 2), "#bcd6c8"); d = ImageDraw.Draw(im)
    for i in range(0, 2 * n, 128): d.rectangle((i, 0, i + 63, 2 * n), fill="#c6ddcf")
    def coelho(x, y, s, c, v): e = lambda a, b, w, h: d.ellipse((x + v * a * s - w * s, y + b * s - h * s, x + v * a * s + w * s, y + b * s + h * s), fill=c); e(0, 0, 46, 34); e(44, -34, 25, 23); e(36, -84, 9, 34); e(56, -80, 9, 32); e(-46, -8, 14, 14); e(-18, 30, 26, 9); e(26, 32, 14, 7); d.ellipse((x + v * 50 * s - 4 * s, y - 40 * s, x + v * 50 * s + 4 * s, y - 32 * s), fill="#6d8a80")
    def lua(x, y, s): d.ellipse((x - 40 * s, y - 40 * s, x + 40 * s, y + 40 * s), fill="#f0dc9a"); d.ellipse((x - 18 * s, y - 48 * s, x + 56 * s, y + 26 * s), fill="#c1dacc")
    def estrela(x, y, r, c): d.polygon([(x + (r if k % 2 == 0 else r * 0.45) * math.cos(-PI / 2 + k * PI / 5), y + (r if k % 2 == 0 else r * 0.45) * math.sin(-PI / 2 + k * PI / 5)) for k in range(10)], fill=c)
    for i in range(4):
        for j in range(4):
            x, y = 256 + i * 512, 256 + j * 512
            if (i + j) % 2 == 0: coelho(x, y, 1.7, "#f6f0e4" if j % 2 else "#e9c4bc", 1 if i % 4 < 2 else -1)
            else: lua(x, y, 1.6)
            for dx, dy, r in ((-190, -190, 26), (150, -205, 16), (-215, 130, 18), (205, 190, 24)): estrela(x + dx, y + dy, r, "#f4ecd4" if r > 20 else "#e2b8b0")
    a = np.asarray(im.resize((n, n), 1)).astype(float) * (0.96 + 0.08 * giro_ruido(n, 3))[..., None] * (0.94 + 0.12 * giro_ruido(n, 128))[..., None]; img(a).save(T + "hot_papel_k.jpg", quality=92)


# ------------------------------------------------------------------ pinturas
def elevador():
    """um elevador que é só tinta na parede: 2,7 x 3,0 m, com a perspectiva levemente errada"""
    W, H = 1350, 1500; y = np.linspace(0, 1, H)[:, None, None]; a = np.ones((H, W, 3)) * (rgb("5c4630") * (1 - y) + rgb("3e2e20") * y); im = img(a); d = ImageDraw.Draw(im); r = lambda b, c, **k: d.rectangle(b, fill=c, **k)
    r((90, 210, W - 90, H), "#8a6a3a"); r((112, 232, W - 112, H), "#c49a4e"); r((140, 262, W - 140, H), "#2a2018")                 # moldura de latão pintada
    for s, (x0, x1) in enumerate(((152, W // 2 - 5), (W // 2 + 5, W - 152))):
        q = np.linspace(0, 1, x1 - x0)[None, :, None]; b = rgb("9a7440") * (1 - q) + rgb("d8b068") * q if s == 0 else rgb("d0a65e") * (1 - q) + rgb("8a6636") * q; im.paste(img(np.ones((H - 274, 1, 1)) * b), (x0, 274)); cx = (x0 + x1) // 2
        for k in range(7): d.line((cx, 700, cx - 240 + 80 * k, 330), fill="#7a5a2c", width=7); d.line((cx + 3, 700, cx - 236 + 80 * k, 333), fill="#ecd08c", width=2)
        d.ellipse((cx - 92, 640, cx + 92, 824), fill="#7a5a2c"); d.ellipse((cx - 80, 652, cx + 80, 812), fill="#dcb872"); d.ellipse((cx - 40, 664, cx + 40, 800), fill="#8a6636"); [d.arc((cx - 40, 664 + 17 * k, cx + 40, 700 + 17 * k), 10, 170, fill="#ecd08c", width=4) for k in range(6)]
        for k in range(9): yy = 870 + 62 * k; d.line((x0 + 24, yy, x1 - 24, yy + (5 if s else -4)), fill="#7a5a2c", width=6); d.line((x0 + 24, yy + 5, x1 - 24, yy + 10), fill="#ecd08c", width=2)
        d.rectangle((x0 + 12, 300, x1 - 12, H - 16), outline="#6a4c24", width=8)
    d.line((W // 2, 274, W // 2, H), fill="#1a120c", width=9); r((W // 2 - 210, 62, W // 2 + 210, 176), "#2a2018"); d.rectangle((W // 2 - 210, 62, W // 2 + 210, 176), outline="#c49a4e", width=8)
    d.pieslice((W // 2 - 150, 78, W // 2 + 150, 330), 200, 340, outline="#c49a4e", width=5); [meio(d, (W // 2 + 122 * math.cos(math.radians(180 + 25 * k + 28)), 206 + 100 * math.sin(math.radians(180 + 25 * k + 28))), t, fo("Limelight.ttf", 30), "#f0d898") for k, t in enumerate(("T", "2", "3", "4", "5", "C"))]
    d.line((W // 2, 176, W // 2 - 96, 112), fill="#d8402c", width=7); r((W - 74, 830, W - 22, 960), "#c49a4e"); d.ellipse((W - 64, 846, W - 32, 878), fill="#f4e2ae"); d.ellipse((W - 64, 906, W - 32, 938), fill="#5a4326")
    for x, l in ((300, 130), (318, 60), (870, 180), (1010, 90), (1190, 150), (190, 80)): d.line((x, H - l - 60, x, H - 60), fill="#c49a4e", width=9); d.ellipse((x - 9, H - 70, x + 9, H - 46), fill="#c49a4e")                       # escorridos
    im = im.filter(ImageFilter.ModeFilter(9)); a = np.asarray(im).astype(float); pin = np.asarray(Image.fromarray((g.random((H // 3, W // 40)) * 255).astype("uint8")).resize((W, H), 3)) / 255.0; a *= (0.88 + 0.24 * pin)[..., None]; a *= (0.93 + 0.14 * ruido(H, W, 90))[..., None]
    rac = ruido(H, W, 26); m = (np.abs(rac - 0.5) < 0.006) & (ruido(H, W, 200) > 0.55); a[m] = a[m] * 0.55; img(a).save(T + "hot_elevador.jpg", quality=92)


def quadros():
    ns = ["patio", "vila", "piscinas", "fliperama", "escola", "cam_b2", "cam_c1", "costas"]; W, H = 960, 720
    for i, n in enumerate(ns):
        im = Image.open(CAP + n + ".jpg").convert("RGB"); w, h = im.size; im = im.crop((int(w * 0.12), int(h * 0.13), int(w * 0.88), int(h * 0.87))); im = ImageOps.autocontrast(ImageOps.fit(im, (W, H)), (0.5, 0.5)); a = (np.asarray(im).astype(float) / 255) ** 0.62; im = img(a * 255)
        im = im.filter(ImageFilter.MedianFilter(7)).filter(ImageFilter.ModeFilter(13)).filter(ImageFilter.ModeFilter(7)); a = np.asarray(im).astype(float); cz = a.mean(-1, keepdims=True); a = cz + (a - cz) * 1.25; a = a * np.array([1.04, 0.98, 0.80]) + np.array([12, 6, 0])
        y, x = np.mgrid[0:H, 0:W]; a *= (1 - 0.55 * (((x / W - 0.5) * 1.25) ** 2 + ((y / H - 0.5) * 1.25) ** 2))[..., None]; p1 = np.asarray(Image.fromarray((g.random((H // 5, W // 28)) * 255).astype("uint8")).resize((W, H), 3)) / 255.0; p2 = np.asarray(Image.fromarray((g.random((H // 28, W // 5)) * 255).astype("uint8")).resize((W, H), 3)) / 255.0; a *= (0.90 + 0.10 * p1 + 0.10 * p2)[..., None]
        a *= (0.97 + 0.03 * np.sin(x * 1.6) * np.sin(y * 1.6))[..., None]; r_ = ruido(H, W, 22); a[np.abs(r_ - 0.5) < 0.004] *= 0.72; img(a).save(T + "hot_quadro_%d.jpg" % (i + 1), quality=90)


def vista(W=1100, H=1240, nome="hot_vista.jpg", marcas=True):
    """a mesma vista em todas as janelas: praia de dia, impressa, com as marcas de corte aparecendo"""
    im = Image.new("RGB", (W, H), "#f4efe0"); x0, y0, x1, y1 = 34, 34, W - 34, H - 34; w, h = x1 - x0, y1 - y0; y = np.linspace(0, 1, h)[:, None, None]; hz = 0.56
    ceu = rgb("5fa8d8") * (1 - np.clip(y / hz, 0, 1)) + rgb("f3e3c0") * np.clip(y / hz, 0, 1); a = np.ones((h, w, 3)) * ceu; yy, xx = np.mgrid[0:h, 0:w]; nv = passo(ruido(h, w, 170) * 0.6 + ruido(h, w, 60) * 0.4, 0.52, 0.72) * (yy < h * hz * 0.8); a = a * (1 - 0.75 * nv[..., None]) + rgb("fffaf0") * 0.75 * nv[..., None]
    mar = (yy >= h * hz) & (yy < h * 0.74); t = np.clip((yy - h * hz) / (h * 0.18), 0, 1)[..., None]; m = rgb("2f7f9c") * (1 - t) + rgb("6fc0b8") * t; m = m + ((np.sin(yy * 0.55 + 6 * ruido(h, w, 60) + xx * 0.01) > 0.90) * 40)[..., None]; a = np.where(mar[..., None], m, a); ar = yy >= h * 0.74 + 9 * np.sin(xx * 0.012); a = np.where(ar[..., None], rgb("ecd7a4") * (0.95 + 0.10 * ruido(h, w, 9))[..., None], a); esp = np.abs(yy - (h * 0.74 + 9 * np.sin(xx * 0.012))) < 5; a[esp] = 252
    p = img(a); d = ImageDraw.Draw(p); bx_, by = int(w * 0.70), int(h * 0.595); d.polygon([(bx_ - 190, by + 10), (bx_ - 120, by - 26), (bx_ + 130, by - 30), (bx_ + 210, by + 10)], fill="#7a8a5a"); d.polygon([(bx_ - 40, by - 24), (bx_ - 27, by - 330), (bx_ + 27, by - 330), (bx_ + 40, by - 24)], fill="#fbf6ea")
    for k in (0, 2): a0, a1 = k / 4 + 0.12, k / 4 + 0.34; q = lambda f: 40 - 13 * f; d.polygon([(bx_ - q(a0), by - 24 - 306 * a0), (bx_ - q(a1), by - 24 - 306 * a1), (bx_ + q(a1), by - 24 - 306 * a1), (bx_ + q(a0), by - 24 - 306 * a0)], fill="#c23a30")
    d.rectangle((bx_ - 36, by - 342, bx_ + 36, by - 330), fill="#3a3f44"); d.rectangle((bx_ - 20, by - 386, bx_ + 20, by - 342), fill="#ffe9a8"); d.polygon([(bx_ - 27, by - 386), (bx_ + 27, by - 386), (bx_, by - 414)], fill="#c23a30")
    for x, s in ((200, 1.0), (330, 0.72)): yb = int(h * 0.90 - (1 - s) * 130); d.line((x, yb, x + 14 * s, yb - 170 * s), fill="#f7f2e4", width=int(9 * s)); [d.pieslice((x + 14 * s - 120 * s, yb - 230 * s, x + 14 * s + 120 * s, yb - 90 * s), 180 + 30 * k, 210 + 30 * k, fill=("#d8543e", "#fbf6ea")[k % 2]) for k in range(6)]
    for x, yb, s in ((300, 190, 1), (380, 230, 0.7), (250, 260, 0.6)): d.arc((x - 26 * s, yb, x, yb + 18 * s), 200, 350, fill="#4a5a66", width=4); d.arc((x, yb, x + 26 * s, yb + 18 * s), 190, 340, fill="#4a5a66", width=4)
    p = p.filter(ImageFilter.ModeFilter(5)); q = np.asarray(p.convert("CMYK").resize((w // 3, h // 3))).astype(float); im.paste(p, (x0, y0)); d = ImageDraw.Draw(im)
    if not marcas: papel(p, 6, 8).save(T + nome, quality=91); return
    for x, y_ in ((x0, y0), (x1, y0), (x0, y1), (x1, y1)): d.line((x - 30, y_, x - 8, y_), fill="#222", width=3); d.line((x + 8, y_, x + 30, y_), fill="#222", width=3); d.line((x, y_ - 30, x, y_ - 8), fill="#222", width=3); d.line((x, y_ + 8, x, y_ + 30), fill="#222", width=3)
    [d.rectangle((60 + 30 * k, 8, 84 + 30 * k, 26), fill=c) for k, c in enumerate(("#1fa0d0", "#d0307a", "#f0d020", "#222222"))]; d.text((W - 60, 6), "VISTA PARA O MAR — 209 CÓPIAS", font=fo("Oswald.ttf", 17), fill="#555", anchor="ra"); papel(im, 6, 8).save(T + nome, quality=91)


# ------------------------------------------------------------------ papéis
def registro():
    W, H = 1500, 1000; im = Image.new("RGB", (W, H), "#efe4c8"); d = ImageDraw.Draw(im); f = fo("Caveat.ttf", 50); n = 0
    for p in (0, 1):
        x = 40 + p * 740; meio(d, (x + 340, 50), "HÓSPEDES", fo("Cinzel.ttf", 36), "#6a4a34"); [d.line((x + c, 86, x + c, H - 30), fill="#c98f80", width=2) for c in (92, 560)]
        for k in range(17):
            y = 100 + 52 * k; d.line((x, y + 46, x + 680, y + 46), fill="#a9b6b8", width=2); n += 1
            if p == 1 and k == 16: continue
            d.text((x + 14, y + 2), "%d" % (175 + n), font=fo("Caveat.ttf", 40), fill="#5a4a3a"); t = Image.new("L", (470, 64), 0); ImageDraw.Draw(t).text((6 + g.integers(0, 8), 2 + g.integers(-2, 4)), "Oribela Narciso", font=f, fill=int(g.integers(190, 255))); t = t.rotate(g.uniform(-1.2, 1.2), 3); im.paste(Image.new("RGB", (470, 64), "#23263c"), (x + 100, y - 8), t); d.text((x + 572, y + 2), "%d" % g.integers(201, 228), font=fo("Caveat.ttf", 42), fill="#5a4a3a")
    a = np.asarray(im).astype(float); xx = np.abs(np.arange(W) - W / 2); a *= (1 - 0.45 * np.exp(-xx / 34))[None, :, None]; papel(img(a), 8, 16).save(T + "hot_registro.jpg", quality=91)


def assinaturas():
    """livro da recepção: os nomes borrados, os cargos não. A última linha é a dela, sem nome e com o cargo já preenchido."""
    W, H = 1500, 1000; im = Image.new("RGB", (W, H), "#efe4c8"); d = ImageDraw.Draw(im); fc = fo("SpecialElite-Regular.ttf", 29); fn = fo("Caveat.ttf", 38); q = np.random.default_rng(207)
    CARGOS = "Primeiro|Salva-vidas|Salva-vidas|Professora|Mascote|Atendente|Mãe|Salva-vidas|Professora|Faroleiro|Bailarina|Mãe|Atendente|Mascote|Mãe|Professora|Bailarina|Atendente|Mãe|*Faroleiro|Mascote|Professora|Bailarina|Mãe|Atendente|Salva-vidas|Mãe|Professora|Mascote|Atendente|Bailarina|>Bailarina".split("|")
    for p in (0, 1):
        x = 40 + p * 740; meio(d, (x + 340, 34), "HÓSPEDES", fo("Cinzel.ttf", 32), "#6a4a34")
        for c, t in ((36, "Nº"), (206, "NOME"), (396, "QUARTO"), (566, "CARGO PRETENDIDO")): meio(d, (x + c, 82), t, fo("Oswald.ttf", 21), "#8a5a40")
        [d.line((x + c, 66, x + c, H - 30), fill="#c98f80", width=2) for c in (72, 340, 452)]
        for k in range(16):
            i = p * 16 + k; y = 104 + 54 * k; cargo = CARGOS[i]; dela = cargo[0] == ">"; saiu = cargo[0] == "*"; cargo = cargo.strip("*>"); d.line((x, y + 47, x + 680, y + 47), fill="#a9b6b8", width=2)
            d.text((x + 12, y + 4), "%d" % (178 + i), font=fn, fill="#5a4a3a"); d.text((x + 370, y + 4), "207" if dela else "%d" % q.integers(201, 228), font=fn, fill="#5a4a3a"); d.text((x + 464, y + 13), cargo, font=fc, fill="#23212a")
            if dela: continue
            t = Image.new("L", (262, 54), 0); e = ImageDraw.Draw(t); u = 8.0                      # alguém escreveu e alguém passou o dedo
            for _ in range(int(q.integers(9, 15))): v = u + q.uniform(9, 19); e.line([(u, q.uniform(12, 44)), ((u + v) / 2, q.uniform(8, 46)), (v, q.uniform(14, 44))], fill=int(q.integers(170, 250)), width=3); u = v
            a = np.asarray(t.filter(ImageFilter.GaussianBlur(1.6))).astype(float); r = int(q.integers(18, 40)); a = sum(np.roll(a, s_, 1) * (1 - s_ / (r + 1.0)) for s_ in range(0, r, 2)) / (r * 0.23); t = Image.fromarray(np.clip(a, 0, 215).astype("uint8")).filter(ImageFilter.GaussianBlur(1.2)); im.paste(Image.new("RGB", t.size, "#2b2d44"), (x + 78, y - 6), t)
            if saiu: d.line((x + 86, y + 27, x + 636, y + 22), fill="#a3271f", width=4); d.text((x + 236, y - 27), "recusou", font=fo("Caveat.ttf", 44), fill="#a3271f")
    a = np.asarray(im).astype(float); xx = np.abs(np.arange(W) - W / 2); a *= (1 - 0.45 * np.exp(-xx / 34))[None, :, None]; papel(img(a), 8, 16).save(T + "hot_assinaturas.jpg", quality=92)


def roteiro():
    """quadro das ligações: 3,8 x 1,8 m, folhas de caderno presas com fita"""
    W, H = 1900, 900; a = np.ones((H, W, 3)) * rgb("31473f") * (0.90 + 0.20 * ruido(H, W, 120))[..., None] * (0.96 + 0.08 * ruido(H, W, 3))[..., None]; im = img(a); d = ImageDraw.Draw(im); meio(d, (W / 2, 52), "ROTEIRO DE LIGAÇÕES", fo("Oswald.ttf", 62), "#e8e2cc"); d.line((40, 98, W - 40, 98), fill="#c9c3ac", width=3); notas = ["aqui ela ri", "aqui ela chora", "aqui ela quase desliga", "aqui ela repete o nome", "aqui ela finge que não ouviu", "silêncio (4 s)", "aqui ela ri", "aqui ela desliga"]; k = 0
    for j in range(2):
        for i in range(6):
            w, h = 268, 356; p = Image.new("RGB", (w, h), ("#f3eedc", "#efe8d2", "#f5f1e2")[k % 3]); e = ImageDraw.Draw(p); [e.line((0, 62 + 24 * q, w, 62 + 24 * q), fill="#b8cbd4", width=1) for q in range(13)]; e.line((40, 0, 40, h), fill="#dca09a", width=2); e.text((50, 10), "RAMAL %d" % (201 + (k * 37) % 26 if k < 9 else 401 + k), font=fo("Oswald.ttf", 28), fill="#2a2a30")
            for q in range(6): yy = 58 + 48 * q; e.text((48, yy), "%02d:%02d" % (g.integers(0, 24), g.integers(0, 60)), font=fo("SpecialElite-Regular.ttf", 21), fill="#33343a"); e.text((112, yy - 6), notas[(k * 3 + q) % 8], font=fo("Caveat.ttf", 25), fill="#7a3a34" if (k + q) % 4 == 0 else "#4a4c58")
            m = Image.new("L", (w, h), 255).rotate(r := g.uniform(-3.4, 3.4), 3, expand=True); p = p.rotate(r, 3, expand=True); x, y = 60 + i * 303, 122 + j * 384; so = Image.new("L", m.size, 0); so.paste(m, (0, 0)); im.paste(Image.new("RGB", m.size, "#15201c"), (x + 7, y + 9), so.point(lambda v: int(v * 0.5))); im.paste(p, (x, y), m); d = ImageDraw.Draw(im); d.rectangle((x + w // 2 - 36, y - 10, x + w // 2 + 40, y + 18), fill="#d8cfa0"); k += 1
    papel(im, 6, 8).save(T + "hot_roteiro.jpg", quality=91)


def projecao():
    """o que o projetor desenha: três canais somados viram um prédio com um caminho dentro. Fundo preto, traço claro.
    Sai em três arquivos: a imagem pronta (hot_projecao) e as duas camadas que se desenham no tempo do áudio do RAM-509,
    prédio e rota, com o instante de cada traço no alfa (0..1 = 0..26,59 s). Tempos medidos no próprio WAV."""
    n = 1024; TT = 26.59; br, x0, x1, y0, dy = (255, 238, 205), 300, 724, 900, 58; N = 13; tr = lambda q: q + g.uniform(-2.0, 2.0)

    class Camada:
        def __init__(s): s.im = Image.new("RGB", (n * 2, n * 2), "black"); s.d = ImageDraw.Draw(s.im); s.fila = []
        def L(s, pts, c, w, t0, t1=None):
            s.d.line([(x * 2, y * 2) for x, y in pts], fill=c, width=w * 2, joint="curve"); t1 = t0 if t1 is None else t1; cp = np.r_[0, np.cumsum([math.hypot(b[0] - a[0], b[1] - a[1]) for a, b in zip(pts[:-1], pts[1:])])]
            for q, (a, b) in enumerate(zip(pts[:-1], pts[1:])):
                m = max(1, int(math.hypot(b[0] - a[0], b[1] - a[1]) / 5))
                for e in range(m): u = (cp[q] + (cp[q + 1] - cp[q]) * (e + 0.5) / m) / max(cp[-1], 1e-6); p0, p1 = [(a[0] + (b[0] - a[0]) * f / m, a[1] + (b[1] - a[1]) * f / m) for f in (e, e + 1)]; s.fila.append((t0 + (t1 - t0) * u, p0, p1, w))
        def ponto(s, x, y, r, t, **k): s.d.ellipse((2 * x - r, 2 * y - r, 2 * x + r, 2 * y + r), **k); s.fila.append((t, (x - 1, y), (x + 1, y), r))
        def texto(s, x, y, t, tempo, **k): s.d.text((2 * x, 2 * y), t, **k); s.fila.append((tempo, (x - 10, y), (x + 50, y), 44))
        def fecha(s, nome):
            m = Image.new("L", (n * 2, n * 2), 255); e = ImageDraw.Draw(m)
            for folga in (44, 8):                                             # o halo primeiro, o traço por cima; do último para o primeiro
                for t, a, b, w in sorted(s.fila, key=lambda q: -q[0]): v = int(round(255 * min(1, t / TT))); r = w + folga / 2; e.line((a[0] * 2, a[1] * 2, b[0] * 2, b[1] * 2), fill=v, width=int(2 * r)); [e.ellipse((2 * p[0] - r, 2 * p[1] - r, 2 * p[0] + r, 2 * p[1] + r), fill=v) for p in (a, b)]
            c = s.im.resize((n, n), 1); a = np.asarray(c).astype(float) + np.asarray(c.filter(ImageFilter.GaussianBlur(9))).astype(float) * 0.55; y, x = np.mgrid[0:n, 0:n]; b = passo(1.0 - np.hypot(x - 512, y - 512) / 512, 0.0, 0.05)[..., None]; a = np.clip(a, 0, 255) * b
            Image.fromarray(np.dstack([a.astype("uint8"), np.asarray(m.resize((n, n), 0))]), "RGBA").save(T + nome); return a, b
    P, Q = Camada(), Camada()
    for k in range(N + 1): t = 4.7 * k / N; P.L([(tr(x0), tr(y0 - dy * k)), (512, tr(y0 - dy * k)), (tr(x1), tr(y0 - dy * k))], br, 3 if k in (0, N) else 2, t, t + 0.35)
    P.L([(x0, y0), (tr(x0), 512), (x0, y0 - dy * N)], br, 4, 0.1, 4.8); P.L([(x1, y0), (tr(x1), 512), (x1, y0 - dy * N)], br, 4, 0.4, 4.9); P.L([(512, y0 - dy * N), (512, y0 - dy * N - 62)], br, 3, 4.9, 5.1)
    [P.texto(x1 + 22, y0 - dy * (k + 0.5), str(k + 1), 4.7 * k / N + 0.35, font=fo("Caveat.ttf", 62), fill=(190, 176, 150), anchor="lm") for k in range(N)]
    for c, y, f1, cor in (("X", 70, 3.0, (255, 110, 90)), ("Y", 93, 4.0, (120, 235, 140)), ("Z", 116, 5.0, (120, 160, 255))): P.L([(336 + 352 * t, y + 9 * math.sin(t * TAU * f1 * 3) * math.sin(t * PI * f1)) for t in np.linspace(0, 1, 260)], cor, 2, 0.0, 23.5); P.d.text((2 * 316, 2 * y), c, font=fo("Oswald.ttf", 38), fill=cor, anchor="mm")
    [P.L([(x0 + 14, y0 - dy * k + (8 + 10 * q)), (x1 - 14, y0 - dy * k + g.uniform(6, 50))], (150, 136, 118), 1, 5.0 + 0.1 * q, 5.4) for k in (13, 12, 11) for q in range(4)]
    rota = [11, 1, 4, 3, 7, 6, 10, 9]; pt = [(362 + (k * 97) % 300, y0 - dy * (a - 0.5)) for k, a in enumerate(rota)]; T_ = [(5.0, 5.44), (6.95, 7.98), (8.80, 9.74), (10.64, 11.63), (12.50, 13.46), (14.34, 15.36), (16.20, 17.15)]
    for (a, b), (c, e), (ta, tb) in zip(pt[:-1], pt[1:], T_): Q.L([(a + (c - a) * t + 16 * math.sin(t * PI) + g.uniform(-1.2, 1.2), b + (e - b) * t + g.uniform(-1.2, 1.2)) for t in np.linspace(0, 1, 30)], (255, 196, 96), 6, ta, tb)
    for i, (x, y) in enumerate(pt): Q.ponto(x, y, 17, 5.0 if i == 0 else T_[i - 1][1], fill=(255, 226, 150) if i < 7 else (255, 120, 80))
    seg = [pt[-1], (420, y0 - dy * 12.5), (600, y0 - dy * 11.5), (512, y0 - dy * 10.5)]; TS = [(18.04, 19.05), (19.90, 20.90), (21.80, 22.80)]                         # os três que faltam: tracejado; o último é onde ela começou
    for (a, b), (c, e), (ta, tb) in zip(seg[:-1], seg[1:], TS):
        m = int(math.hypot(c - a, e - b) / 15)
        for t in range(m): Q.L([(a + (c - a) * t / m, b + (e - b) * t / m), (a + (c - a) * (t + 0.5) / m, b + (e - b) * (t + 0.5) / m)], (255, 196, 96), 4, ta + (tb - ta) * t / m, ta + (tb - ta) * (t + 0.5) / m)
    for (x, y), (_, tb) in zip(seg[1:], TS): Q.d.arc((2 * x - 24, 2 * y - 24, 2 * x + 24, 2 * y + 24), 0, 360, fill=(255, 226, 150), width=6); Q.fila.append((tb, (x - 1, y), (x + 1, y), 26))
    a, b = P.fecha("hot_proj_predio.png"); c, _ = Q.fecha("hot_proj_rota.png"); img(a + c + 13 * np.array([1.0, 0.92, 0.80]) * b).save(T + "hot_projecao.png")


def ridges(n, e, q=3):
    """veios de mármore que emendam: 1 em cima da linha, 0 longe dela"""
    b = sum(giro_ruido(n, e // 2 ** k) / 2 ** k for k in range(q)); b = (b - b.min()) / (b.max() - b.min()); return passo(0.035 - np.abs(b - 0.5), 0, 0.035)


def marmore():
    """piso do saguão: losangos de 1 m em creme e verde quase preto, com filete de latão (ladrilho = 2,83 m)"""
    n = 1536; y, x = (np.mgrid[0:n, 0:n] + 0.5) / n; p, q = (x + y) * 2, (x - y) * 2; esc = ((np.floor(p) + np.floor(q)) % 2 > 0.5); id_ = (np.floor(p) * 7 + np.floor(q) * 13) % 5
    v1, v2, nv = ridges(n, 384), ridges(n, 192, 4), giro_ruido(n, 256); cl = np.ones((n, n, 3)) * rgb("eadfc8") * (0.94 + 0.10 * nv)[..., None] * (0.97 + 0.015 * id_)[..., None]; cl = cl * (1 - 0.26 * v1[..., None]) - 14 * v2[..., None]
    es = np.ones((n, n, 3)) * rgb("22302a") * (0.75 + 0.60 * nv)[..., None]; es = es + v1[..., None] * np.array([86, 96, 86]) * 0.9 + v2[..., None] * 26; a = np.where(esc[..., None], es, cl); d = np.minimum(np.abs(p - np.round(p)), np.abs(q - np.round(q))) / 2 / math.sqrt(2) * 2.83
    a = a * (1 - passo(0.011 - d, 0, 0.003)[..., None]) + rgb("a8823c") * passo(0.011 - d, 0, 0.003)[..., None]; a *= (0.985 + 0.03 * giro_ruido(n, 3))[..., None]; img(a).save(T + "hot_marmore.jpg", quality=92)


def madeira():
    """mogno: a almofada escura do catálogo, com os níveis abertos"""
    for ent, sai, alvo, gama in (("dark_paneled_wood", "hot_lambri.jpg", (104, 53, 34), 0.86), ("dark_wood", "hot_nogueira.jpg", (98, 52, 33), 1.0)):
        a = np.asarray(Image.open(R + "/assets/fita02/ph/tex/" + ent + "_diff.jpg").convert("RGB")).astype(float) / 255; l = a.mean(-1); l = np.clip((l - np.percentile(l, 1)) / (np.percentile(l, 99) - np.percentile(l, 1)), 0, 1) ** gama; m = l.mean(); c = np.array(alvo, float); q = l[..., None] / m * c; q = q * (1 - 0.18 * np.clip(l - m, 0, 1)[..., None]) + np.array([10, 5, 3]); img(q).save(T + sai, quality=93)


def ladrilho():
    """azulejo branco de serviço, 20 cm, com faixa menta de vez em quando (ladrilho = 1,6 m)"""
    n = 1024; y, x = np.mgrid[0:n, 0:n]; k = n // 8; i, j = x // k, y // k; r_ = g.random((8, 8)); b = r_[j, i]; a = np.ones((n, n, 3)) * rgb("e4e6da") * (0.93 + 0.09 * b)[..., None]; m = ((i + j) % 4 == 0); a = np.where(m[..., None], rgb("a9c9b8") * (0.93 + 0.09 * b)[..., None], a); u, v = np.abs((x % k) / k - 0.5), np.abs((y % k) / k - 0.5); d = 0.5 - np.maximum(u, v); a = a * (0.90 + 0.10 * passo(d, 0.02, 0.10))[..., None]; jt = passo(0.018 - d, 0, 0.006)[..., None]; a = a * (1 - jt) + rgb("7f8478") * jt
    su = passo(giro_ruido(n, 128), 0.55, 0.85); a *= (1 - 0.13 * su)[..., None]; a *= (0.98 + 0.04 * giro_ruido(n, 3))[..., None]; img(a).save(T + "hot_ladrilho.jpg", quality=92)


def forro():
    """forro de escritório: placas de 60 cm furadinhas, com perfis; algumas manchadas de água (ladrilho = 4,8 m)"""
    n = 1536; y, x = np.mgrid[0:n, 0:n]; k = n // 8; i, j = x // k, y // k; b = g.random((8, 8))[j, i]; a = np.ones((n, n, 3)) * rgb("dcdccc") * (0.94 + 0.07 * b)[..., None]; h = Image.new("L", (n, n), 0); d = ImageDraw.Draw(h)
    for _ in range(5200): px, py, q = g.integers(0, n), g.integers(0, n), g.integers(1, 3); d.ellipse((px - q, py - q, px + q, py + q), fill=int(g.integers(60, 150)))
    a *= (1 - np.asarray(h) / 255 * 0.55)[..., None]
    for cx, cy, r0 in ((1, 2, 0.33), (6, 5, 0.24)): X, Y = (x / k - cx - 0.5), (y / k - cy - 0.5); q = np.hypot(X, Y) + 0.16 * (giro_ruido(n, 96) - 0.5); den = (i == cx) & (j == cy); m = passo(r0 - q, 0, 0.10) * 0.35 + np.exp(-((q - r0) / 0.022) ** 2) * 0.55; a = np.where(den[..., None], a * (1 - m[..., None]) + rgb("8a6236") * m[..., None], a)
    e = np.minimum(np.minimum(x % k, k - x % k), np.minimum(y % k, k - y % k)); a = np.where((e < 4)[..., None], rgb("f0f0e6") * (0.80 + 0.03 * e)[..., None], a); a = np.where(((e >= 4) & (e < 6))[..., None], a * 0.62, a); img(a).save(T + "hot_forro.jpg", quality=92)


def corredor():
    """quarto 217: na parede do fundo, pintaram o corredor. Precisa da captura limpa em FILME/hot_corredor.jpg"""
    q = CAP + "hot_corredor.jpg"
    if not os.path.exists(q): print("  sem captura do corredor"); return
    im = ImageOps.fit(Image.open(q).convert("RGB"), (1500, 840)); a = (np.asarray(im).astype(float) / 255) ** 0.80 * 255; im = img(a).filter(ImageFilter.MedianFilter(5)).filter(ImageFilter.ModeFilter(9)); a = np.asarray(im).astype(float); h, w = a.shape[:2]; p1 = np.asarray(Image.fromarray((g.random((h // 4, w // 30)) * 255).astype("uint8")).resize((w, h), 3)) / 255.0; a *= (0.90 + 0.20 * p1)[..., None]; im = img(a); d = ImageDraw.Draw(im)
    for _ in range(26): x, l = g.integers(0, w), g.integers(20, 150); c = im.getpixel((int(x), h - 40)); d.line((x, h - 36, x, min(h, h - 36 + l)), fill=c, width=int(g.integers(4, 9)))
    img(np.asarray(im).astype(float) * (0.95 + 0.10 * ruido(h, w, 60))[..., None]).save(T + "hot_corredor.jpg", quality=91)


def miudos():
    W, H = 700, 980; im = Image.new("RGB", (W, H), "#f0e4c4"); d = ImageDraw.Draw(im); d.rectangle((24, 24, W - 24, H - 24), outline="#8a6a3a", width=4); d.rectangle((36, 36, W - 36, H - 36), outline="#8a6a3a", width=2); meio(d, (W / 2, 130), "HOTEL\nORIBELA", fo("Limelight.ttf", 72), "#6a2028", spacing=2); meio(d, (W / 2, 246), "serviço de sala", fo("CormorantGaramond-Italic.ttf", 44), "#5a4632")
    for k, t in enumerate(("Entrada", "Prato principal", "Guarnição", "Sobremesa")): meio(d, (W / 2, 350 + 126 * k), t, fo("CormorantGaramond-Italic.ttf", 38), "#8a6a3a"); meio(d, (W / 2, 396 + 126 * k), "Cenoura dourada", fo("CormorantGaramond.ttf", 52), "#2e241c")
    meio(d, (W / 2, 890), "não deixe sobrar", fo("CormorantGaramond-Italic.ttf", 36), "#6a2028"); papel(im, 7, 14).save(T + "hot_cardapio.jpg", quality=92)
    W, H = 620, 1100; im = Image.new("RGB", (W, H), "#d8e8dc"); d = ImageDraw.Draw(im); d.rectangle((210, 40, 410, H - 20), fill="#f3ead0", outline="#8ab09c", width=6); meio(d, (W / 2, 24), "JÁ CABE?", fo("LuckiestGuy.ttf", 34), "#c8685a")                       # régua de altura do andar das crianças
    for k in range(0, 61): y = H - 40 - k * 16; d.line((210, y, 210 + (70 if k % 10 == 0 else 44 if k % 5 == 0 else 24), y), fill="#4a6a5e", width=4 if k % 10 == 0 else 2); (d.text((290, y), "%d" % (40 + k), font=fo("LuckiestGuy.ttf", 30), fill="#4a6a5e", anchor="lm") if k % 10 == 0 else None)
    for y, t in ((H - 40 - 22 * 16, "004"), (H - 40 - 31 * 16, "007"), (H - 40 - 38 * 16, "009"), (H - 40 - 45 * 16, "009"), (H - 40 - 52 * 16, "009")): d.line((214, y, 480, y), fill="#c23a30", width=4); d.text((492, y), t, font=fo("PatrickHand.ttf", 40), fill="#c23a30", anchor="lm")
    papel(im, 6, 10).save(T + "hot_medida.jpg", quality=91)
    W, H = 900, 640; im = Image.new("RGB", (W, H), "#f2ead6"); d = ImageDraw.Draw(im); meio(d, (W / 2, 46), "EM CASO DE FOGO, USE A ESCADA", fo("Oswald.ttf", 44), "#a8281e"); d.line((30, 84, W - 30, 84), fill="#a8281e", width=4); s = 10.2; q = lambda x, z: (450 + x * s, 330 + z * s)                                                # planta do 2º andar, de verdade
    d.rectangle((*q(-38, -8.5), *q(27, 22)), fill="#d8ceb4", outline="#2a2a2a", width=4); d.rectangle((*q(27, 1.5), *q(38, 11.5)), fill="#d8ceb4", outline="#2a2a2a", width=4); d.rectangle((*q(20, -23), *q(34, -9)), fill="#e8b8a8", outline="#a8281e", width=5)
    for b in ((-38, -1.5, 38, 1.5), (-19, 1.5, -16, 18), (6, 1.5, 9, 18), (24, -9, 27, 18), (-38, 15, 27, 18)): d.rectangle((*q(b[0], b[1]), *q(b[2], b[3])), fill="#f7f2e2")
    f = fo("Oswald.ttf", 19); [meio(d, q((a + b) / 2, z), t, f, "#3a3a3a") for a, b, z, t in ((-38, -30, -5, "201"), (-30, -22, -5, "202"), (-22, -14, -5, "203"), (-14, -6, -5, "204"), (-6, 2, -5, "205"), (2, 10, -5, "206"), (10, 18, -5, "207"), (-38, -29, 5, "208"), (-29, -19, 5, "209"), (-16, -7, 5, "210"), (-7, 1, 5, "211"), (1, 6, 5, "212"), (9, 17, 5, "213"), (17, 24, 5, "214"), (-38, -19, 11.5, "215"), (-16, -6, 11.5, "216"), (-6, 6, 11.5, "217"), (9, 17, 11.5, "218"), (17, 24, 11.5, "219"), (27, 38, 6.5, "ROUPARIA"))]
    [meio(d, q(-34 + 8 * k if k < 6 else 13.5 + 7 * (k - 6), 20), str(220 + k), f, "#3a3a3a") for k in range(8)]; meio(d, q(27, -16), "ESCADA", fo("Oswald.ttf", 26), "#a8281e"); d.ellipse((q(25.5, -7)[0] - 9, q(25.5, -7)[1] - 9, q(25.5, -7)[0] + 9, q(25.5, -7)[1] + 9), fill="#d8301e"); d.text((q(27.6, -7)[0], q(27.6, -7)[1]), "VOCÊ ESTÁ AQUI", font=fo("Oswald.ttf", 22), fill="#d8301e", anchor="lm"); papel(im, 6, 12).save(T + "hot_planta.jpg", quality=92)


def lona():
    """a lona do pintor na frente do elevador pintado: 1,6 x 3,4 m, vincos de quem dobrou, respingo do dourado da porta, marca de lata e pegada"""
    w, h = 760, 1616; y, x = np.mgrid[0:h, 0:w].astype(float); fio = np.asarray(Image.open(R + "/assets/fita02/ph/tex/rough_linen_diff.jpg").convert("L").resize((760, 760), 3)).astype(float); fio = np.tile(fio, (3, 1))[:h]; fio = fio / fio.mean()
    a = np.repeat((rgb("d2c3a0")[None, None] * (0.45 + 0.55 * fio)[..., None]), 1, 1); s = np.zeros((h, w))
    for c in (h * 0.25, h * 0.5, h * 0.75): q = y - c - 5 * np.sin(x / 90 + c); s += 0.26 * np.exp(-(q / 3.0) ** 2) - 0.20 * np.exp(-((q - 8) / 7.0) ** 2)
    q = x - w * 0.5 - 4 * np.sin(y / 130); s += 0.22 * np.exp(-(q / 3.0) ** 2) - 0.18 * np.exp(-((q + 8) / 7.0) ** 2)
    on = sum(ruido(h, w, e) * k for e, k in ((260, 0.5), (120, 0.3), (54, 0.2))); gy, gx = np.gradient(on); a *= (1 + s + np.clip((gx + gy) * 26, -0.22, 0.22))[..., None]; a *= (0.86 + 0.22 * ruido(h, w, 300))[..., None]
    im = img(a).convert("RGB"); d = ImageDraw.Draw(im, "RGBA"); cores = [(196, 154, 78), (138, 106, 58), (92, 70, 48), (226, 196, 124), (70, 22, 22)]
    for _ in range(460):
        cx, cy = g.normal(w * 0.60, w * 0.26), g.uniform(20, h - 20); r = min(26, 1.4 + g.exponential(3.4)); c = cores[int(g.choice(5, p=[0.44, 0.22, 0.12, 0.16, 0.06]))]; e = g.uniform(0.75, 1.25); d.ellipse([cx - r, cy - r * e, cx + r, cy + r * e], fill=c + (int(g.uniform(170, 245)),))
        if r > 7: [d.ellipse([cx + dx - q, cy + dy - q, cx + dx + q, cy + dy + q], fill=c + (220,)) for dx, dy, q in zip(g.normal(0, r * 1.9, 9), g.normal(0, r * 1.9, 9), g.uniform(0.8, 2.6, 9))]
    for cx, cy, c in ((590, 236, cores[0]), (452, 372, cores[1]), (300, 1010, cores[0]), (634, 1300, cores[2])): d.ellipse([cx - 45, cy - 45, cx + 45, cy + 45], outline=c + (210,), width=6); d.arc([cx - 41, cy - 49, cx + 49, cy + 41], 20, 200, fill=c + (150,), width=4)
    for k in range(7): x0 = 214 + k * 7; d.line([(x0, 1120 + k * 5), (x0 + 150 + int(g.uniform(-20, 40)), 1066 + k * 6)], fill=cores[0] + (int(150 - 12 * k),), width=5)
    for px, py, an, f in ((250, 640, 12, 1.0), (366, 806, 8, 0.6), (268, 980, 14, 0.32)):                 # sola: quem pintou pisou na tinta e foi embora
        m = Image.new("L", (96, 230), 0); q = ImageDraw.Draw(m); q.ellipse([14, 4, 82, 132], fill=255); q.ellipse([22, 150, 74, 224], fill=255); [q.line([(8, yy), (90, yy + 6)], fill=0, width=5) for yy in range(14, 226, 17)]; m = m.rotate(an, 3, expand=True); m = m.point(lambda v: int(v * 0.72 * f)); im.paste(Image.new("RGB", m.size, cores[1]), (px, py), m)
    im = im.filter(ImageFilter.GaussianBlur(0.6)); bo = np.minimum(np.minimum(x, w - 1 - x), np.minimum(y, h - 1 - y)); al = bo > 5 + 9 * ruido(h, w, 34) + 5 * ruido(h, w, 9); o = np.dstack([np.asarray(im), (al * 255).astype("uint8")]); Image.fromarray(o, "RGBA").save(T + "hot_lona.png")


ARTE = dict(carpete=lambda: (carpete("hot_carpete_v.jpg", "7c1622", "3a0a12", "c2953f", "ecd9ae"), carpete("hot_carpete_a.jpg", "31597a", "152a40", "d8b862", "f0e6cc"), carpete("hot_carpete_p.jpg", "17161c", "050507", "a8823c", "d8c9a4")), papel=lambda: (papel_parede("hot_papel_v.jpg", "2f5146", "3f6a5a", "b89a56"), papel_parede("hot_papel_c.jpg", "dccba0", "c6ae78", "a8823c"), papel_parede("hot_papel_r.jpg", "5a2028", "742e36", "b8904a"), papel_crianca()), elevador=elevador, quadros=quadros, vista=lambda: (vista(), vista(2300, 960, "hot_vista_l.jpg", False)), marmore=marmore, madeira=madeira, ladrilho=ladrilho, forro=forro, corredor=corredor, registro=registro, assinaturas=assinaturas, roteiro=roteiro, projecao=projecao, miudos=miudos, lona=lona)
for k in (sys.argv[1:] or list(ARTE)): ARTE[k](); print("ok", k, flush=True)
