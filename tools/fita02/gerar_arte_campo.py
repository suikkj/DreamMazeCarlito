# -*- coding: utf-8 -*-
"""Campo do final: as tres placas e as duas borboletas.   C:/Python312/python.exe tools/fita02/gerar_arte_campo.py [placas borboletas]
Saida: assets/fita02/tex/campo_*"""
from PIL import Image, ImageDraw, ImageFont, ImageFilter
from scipy import ndimage as nd
import numpy as np, os, math, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from gerar_arte_piscinas import rgb, img, passo, ruido, T
F = os.path.join(os.path.dirname(os.path.abspath(__file__)), "../../assets/fonts/")


def placas():
    W, H = 960, 440; yy, xx = np.mgrid[0:H, 0:W]
    for n, (nome, sem) in enumerate((("CARLITO", 3), ("ORIBELA", 7), ("KALI", 9))):
        velha = {0: 1.0, 1: 0.12, 2: 0.0}[n]; b = np.ones((H, W, 3)) * np.array(rgb("1c1e24")); b *= (0.92 + 0.16 * ruido(H, W, 120, sem))[..., None]
        m = Image.new("L", (W, H), 0); d = ImageDraw.Draw(m); f = ImageFont.truetype(F + "Oswald.ttf", 210); q = d.textbbox((0, 0), nome, font=f); d.text(((W - q[2] - q[0]) / 2, (H - q[3] - q[1]) / 2), nome, font=f, fill=255); d.rounded_rectangle((26, 26, W - 26, H - 26), 18, outline=255, width=7)
        a = np.asarray(m).astype(float) / 255
        if velha > 0: a = a * (1 - velha * passo(ruido(H, W, 26, sem + 1, 3) + 0.25 * ruido(H, W, 5, sem + 2), 0.62, 0.78) * 0.92)
        b = b * (1 - a[..., None]) + np.array(rgb("ece8dc")) * a[..., None]
        if velha > 0:                                                        # ferrugem dos parafusos e musgo de baixo para cima
            for px, py in ((40, 40), (W - 40, 40), (40, H - 40), (W - 40, H - 40)): r = np.hypot(xx - px, (yy - py) * np.where(yy > py, 0.42, 1.2)) / 120; k = np.clip(1 - r, 0, 1) * (0.5 + 0.6 * ruido(H, W, 30, sem + 5)) * velha; b = b * (1 - k[..., None]) + np.array(rgb("8a4a22")) * k[..., None]
            k = passo(ruido(H, W, 60, sem + 8, 3) + (yy / H - 0.5) * 0.8, 0.70, 0.95) * velha * 0.9; b = b * (1 - k[..., None]) + np.array(rgb("4a6a2a")) * (0.7 + 0.6 * ruido(H, W, 7, 31))[..., None] * k[..., None]
        if n == 2:                                                           # plastico de fabrica: bolhas, dobra e um canto solto
            k = 0.10 + 0.10 * passo(np.abs(((xx * 0.8 + yy * 1.6) % 520) - 260) / 260, 0.80, 0.98); g = np.random.default_rng(5)
            for _ in range(26): px, py, r = g.uniform(60, W - 60), g.uniform(50, H - 50), g.uniform(5, 24); e = np.hypot(xx - px, yy - py) / r; k += 0.30 * np.exp(-((e - 1) / 0.16) ** 2) + 0.07 * (e < 1)
            canto = (W - xx) + yy * 1.15 < 250; k = np.where(canto, 0, k) + 0.75 * np.exp(-(((W - xx) + yy * 1.15 - 262) / 9.0) ** 2); b = b * (1 - np.clip(k, 0, 0.85)[..., None]) + np.array([238, 244, 250]) * np.clip(k, 0, 0.85)[..., None]
        img(b).save(T + "campo_placa_%d.jpg" % n, quality=93); print("ok placa", n)


def borboletas():
    S = 512
    def asa(pts, n=200):                                                     # contorno suave por Catmull-Rom fechado
        P = np.array(pts, float); o = []
        for i in range(len(P)):
            p0, p1, p2, p3 = P[i - 1], P[i], P[(i + 1) % len(P)], P[(i + 2) % len(P)]
            for t in np.linspace(0, 1, 24, endpoint=False): o.append(0.5 * (2 * p1 + (p2 - p0) * t + (2 * p0 - 5 * p1 + 4 * p2 - p3) * t * t + (3 * p1 - p0 - 3 * p2 + p3) * t ** 3))
        return [tuple(q) for q in np.array(o) * S]
    cima = [(0.01, 0.46), (0.16, 0.24), (0.42, 0.07), (0.78, 0.04), (0.95, 0.12), (0.88, 0.32), (0.70, 0.46), (0.36, 0.54), (0.10, 0.54)]; baixo = [(0.02, 0.50), (0.20, 0.49), (0.52, 0.53), (0.74, 0.66), (0.70, 0.86), (0.48, 0.95), (0.28, 0.86), (0.10, 0.68)]
    yy, xx = np.mgrid[0:S, 0:S] / S
    for nome in ("clara", "preta"):
        mc = Image.new("L", (S, S), 0); ImageDraw.Draw(mc).polygon(asa(cima), fill=255); mb = Image.new("L", (S, S), 0); ImageDraw.Draw(mb).polygon(asa(baixo), fill=255); C = np.asarray(mc) > 128; B = (np.asarray(mb) > 128) & ~C; al = C | B; dt = nd.distance_transform_edt(al) / S; r = np.hypot(xx - 0.02, yy - 0.50); an = np.arctan2(yy - 0.50, xx - 0.02)
        veia = np.minimum.reduce([np.abs(an - k) * r for k in (-1.25, -1.0, -0.78, -0.56, -0.36, -0.16, 0.10, 0.34, 0.60, 0.86, 1.12)])
        if nome == "clara":
            c = np.ones((S, S, 3)) * np.array(rgb("f6f2e2")); c *= (0.96 + 0.06 * ruido(S, S, 30, 3))[..., None]; c = c * (1 - 0.14 * np.exp(-(veia / 0.0035) ** 2))[..., None]; k = np.clip(passo(r, 0.72, 0.90) * C, 0, 1); c = c * (1 - k[..., None] * 0.82) + np.array(rgb("5a5850")) * (k * 0.82)[..., None]
            for px, py in ((0.60, 0.24), (0.52, 0.38)): k = passo(0.030 - np.hypot(xx - px, yy - py), 0, 0.006); c = c * (1 - k[..., None]) + np.array(rgb("4a4842")) * k[..., None]
        else:                                                                # a que sai da Crisalida: escama preta, olho vermelho, borda de ouro
            c = np.ones((S, S, 3)) * np.array(rgb("0c0e10")); esc = 0.5 + 0.5 * np.sin(r * 210) * np.sin(an * 46); c = c + np.array([10, 30, 24]) * (esc * 0.8)[..., None]; c = c + np.array([26, 34, 32]) * np.exp(-(veia / 0.004) ** 2)[..., None]
            for px, py, q in ((0.66, 0.22, 0.085), (0.50, 0.74, 0.095)):
                e = np.hypot(xx - px, yy - py) / q
                for lim, cor in ((1.0, "c89a3c"), (0.86, "a81c1c"), (0.50, "120404")): k = passo(lim - e, 0, 0.06); c = c * (1 - k[..., None]) + np.array(rgb(cor)) * k[..., None]
                k = passo(0.16 - np.hypot(xx - px + q * 0.18, yy - py + q * 0.18) / q, 0, 0.05); c = c * (1 - k[..., None]) + 235 * k[..., None]
            k = np.exp(-((dt - 0.020) / 0.006) ** 2) * (np.sin(an * 70 + r * 20) > -0.1); c = c * (1 - 0.85 * k[..., None]) + np.array(rgb("c89a3c")) * (0.85 * k)[..., None]
        a = nd.gaussian_filter(al.astype(float), 0.8) * 255; idx = nd.distance_transform_edt(~al, return_distances=False, return_indices=True); c = c[idx[0], idx[1]]; Image.fromarray(np.dstack([np.clip(c, 0, 255), a]).astype("uint8"), "RGBA").save(T + "campo_borboleta_%s.png" % nome); print("ok", nome)


if __name__ == "__main__":
    for n in sys.argv[1:] or ["placas", "borboletas"]: globals()[n]()
