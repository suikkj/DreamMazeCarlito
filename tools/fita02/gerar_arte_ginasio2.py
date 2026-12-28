# -*- coding: utf-8 -*-
"""Ginasio: os moveis de giz de cera da casa laranja (recortes de papelao) e a lousa do tecnico.
  C:/Python312/python.exe tools/fita02/gerar_arte_ginasio2.py [grupos]      Saida: assets/fita02/tex/giz_*.png, giz_tatica.jpg"""
from PIL import Image, ImageDraw, ImageFilter
from scipy import ndimage as nd
import numpy as np, os, math, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from gerar_arte_piscinas import rgb, img, passo, ruido, fo, T, PI, TAU
K = 2


class Giz:
    """desenho de crianca: contorno tremido, miolo riscado de um lado para o outro, papel aparecendo"""
    def __init__(s, w, h, sem): s.w, s.h = w * K, h * K; s.g = np.random.default_rng(sem); s.cor = np.ones((s.h, s.w, 3)) * 250.0; s.papel = Image.new("L", (s.w, s.h), 0); s.sem = sem
    def _pinta(s, m, cor, grao=0.36):
        s.sem += 7; q = ruido(s.h, s.w, 5 * K, s.sem, 2) * 0.55 + ruido(s.h, s.w, 2 * K, s.sem + 3, 1) * 0.45; a = np.clip(np.asarray(m).astype(float) / 255 * passo(q, grao - 0.20, grao + 0.10), 0, 1)[..., None] * 0.94; s.cor = s.cor * (1 - a) + np.array(rgb(cor), float) * a
    def tremido(s, pts, amp=2.2, fecha=True):
        pts = [np.array(p, float) * K for p in pts]; o = []; q = pts + ([pts[0]] if fecha else [])
        for a, b in zip(q[:-1], q[1:]):
            n = max(2, int(np.linalg.norm(b - a) / (16 * K)))
            for i in range(n): o.append(tuple(a + (b - a) * i / n + s.g.normal(0, amp * K * 0.5, 2)))
        if not fecha: o.append(tuple(q[-1]))
        return o
    def forma(s, pts, cor, risco=None, larg=7, ang=0.6, passo_=8, borda=16, amp=2.2):
        p = s.tremido(pts, amp); d = ImageDraw.Draw(s.papel); d.polygon(p, fill=255); d.line(p + [p[0], p[1]], fill=255, width=borda * 2 * K, joint="curve"); [d.ellipse((x - borda * K, y - borda * K, x + borda * K, y + borda * K), fill=255) for x, y in p]
        if cor:
            m = Image.new("L", (s.w, s.h), 0); ImageDraw.Draw(m).polygon(p, fill=255); r = Image.new("L", (s.w, s.h), 0); d = ImageDraw.Draw(r); L = math.hypot(s.w, s.h); c, e = math.cos(ang), math.sin(ang); u = -L
            while u < L: t = s.g.normal(0, 2 * K); d.line((s.w / 2 + e * u + c * L + t, s.h / 2 - c * u + e * L, s.w / 2 + e * u - c * L - t, s.h / 2 - c * u - e * L), fill=int(s.g.uniform(200, 255)), width=int((passo_ * 1.15) * K)); u += passo_ * K * s.g.uniform(0.8, 1.15)
            s._pinta(Image.fromarray(np.minimum(np.asarray(m), np.asarray(r))), cor)
        s.linha(None, risco or "2a2420", larg, pronto=p + [p[0]])
    def linha(s, pts, cor="2a2420", larg=7, fecha=False, pronto=None, papel=False, amp=2.2):
        p = pronto or s.tremido(pts, amp, fecha)
        if papel: d = ImageDraw.Draw(s.papel); d.line(p, fill=255, width=30 * K, joint="curve"); [d.ellipse((x - 15 * K, y - 15 * K, x + 15 * K, y + 15 * K), fill=255) for x, y in p]
        m = Image.new("L", (s.w, s.h), 0); d = ImageDraw.Draw(m); d.line(p, fill=255, width=int(larg * K), joint="curve"); s._pinta(m, cor, 0.24)
    def bola(s, c, rx, ry, cor, risco=None, larg=7, **k): s.forma([(c[0] + rx * math.cos(a), c[1] + ry * math.sin(a)) for a in np.arange(22) * TAU / 22], cor, risco, larg, **k)
    def ret(s, x0, y0, x1, y1, cor, risco=None, **k): s.forma([(x0, y0), (x1, y0), (x1, y1), (x0, y1)], cor, risco, **k)
    def salva(s, nome):
        a = nd.gaussian_filter(np.asarray(s.papel).astype(float), 1.5 * K); a = np.clip((a - 90) * 3, 0, 255); c = s.cor * (0.965 + 0.05 * ruido(s.h, s.w, 60 * K, 3))[..., None]; bd = passo(nd.distance_transform_edt(a > 128) / K, 0.0, 4.0)[..., None]; c = c * (0.80 + 0.20 * bd); idx = nd.distance_transform_edt(a < 60, return_distances=False, return_indices=True); c = c[idx[0], idx[1]]
        Image.fromarray(np.dstack([np.clip(c, 0, 255), a]).astype("uint8"), "RGBA").resize((s.w // K, s.h // K), Image.LANCZOS).save(T + "giz_%s.png" % nome); print("ok", nome, s.w // K, s.h // K)


def mesa():
    g = Giz(1100, 620, 1); [g.ret(x, 300, x + 46, 590, "a8642c") for x in (150, 900)]; g.ret(70, 240, 1030, 312, "c87c38", ang=0.05)
    for i in range(5): x = 170 + i * 190; g.bola((x, 232), 66, 18, "f0f0f4" if i < 4 else None, ang=0.1); i < 4 and (g.bola((x, 205), 36, 25, ("d8843a", "6a9a4a", "c84a3a", "e0b040")[i]), [g.linha([(x - 16 + 16 * j, 170), (x - 24 + 16 * j, 140), (x - 10 + 16 * j, 112)], "9ab0c0", 5, papel=True) for j in range(3)])
    g.salva("mesa")


def tv():
    g = Giz(760, 780, 2); g.linha([(380, 170), (250, 40)], larg=8, papel=True); g.linha([(380, 170), (520, 30)], larg=8, papel=True); g.ret(90, 170, 670, 590, "8a5a34"); g.ret(135, 215, 530, 545, "9ad0ec", ang=0.0); g.bola((330, 360), 74, 80, "f0c8a0"); [g.bola((330 + s * 28, 345), 7, 10, "2a2420", larg=4) for s in (-1, 1)]; g.linha([(290, 395), (312, 412), (350, 412), (372, 393)], "b03a2a", 7); g.linha([(262, 320), (285, 280), (330, 268), (378, 282), (398, 322)], "5a3a20", 22); g.ret(262, 442, 398, 545, "d8763a"); [g.bola((602, 260 + i * 76), 23, 23, "e8d8b0") for i in range(2)]; [g.linha([(570, 430 + i * 30), (636, 430 + i * 30)], larg=6) for i in range(4)]; [g.ret(x, 600, x + 40, 740, "6a4426") for x in (150, 570)]; g.salva("tv")


def fogao():
    g = Giz(620, 840, 3); g.ret(70, 250, 550, 800, "eef0ee", ang=1.2); g.ret(130, 420, 490, 690, "4a4442"); g.bola((310, 600), 100, 60, "e8742a", "c8301c"); g.bola((310, 612), 52, 34, "f8d040", "e8742a"); [g.bola((130 + i * 90, 330), 23, 23, "c83a2e") for i in range(5)]; g.ret(150, 130, 380, 246, "5a88b8"); g.linha([(380, 180), (500, 168)], larg=16, papel=True); [g.linha([(200 + 60 * j, 110), (184 + 60 * j, 74), (212 + 60 * j, 40)], "9ab0c0", 7, papel=True) for j in range(3)]; g.salva("fogao")


def estante():
    g = Giz(760, 1000, 4); g.ret(60, 50, 700, 950, "b87840"); r = np.random.default_rng(5)
    for l in range(4):
        y1 = 262 + l * 212; g.ret(96, y1 - 180, 664, y1, "f6e8cc", ang=0.0); x = 112
        while x < 590:
            w, h = r.uniform(24, 50), r.uniform(96, 156)
            if r.random() < 0.12: x += 44; continue
            g.ret(x, y1 - h, x + w, y1 - 3, ("c8402e", "3a78b0", "e0a830", "4a9050", "8a4a90", "d87aa0")[int(r.integers(0, 6))], ang=1.5, larg=5, passo_=6); x += w + 4
    g.salva("estante")


def familia():
    g = Giz(1200, 760, 6)
    for i, (n, cor, cab, h) in enumerate((("pai", "3a68a0", "4a3020", 1.0), ("mãe", "d8708a", "8a4a24", 0.94), ("eu", "d8763a", "5a3a20", 0.66), ("ela", "8a5ab0", "20181c", 0.90), ("???", None, None, 0.95))):
        x = 150 + i * 225; y0 = 640; y = lambda t: y0 - 480 * h * t; g.linha([(x - 26, y(0.40)), (x - 32, y0)], larg=16, papel=True); g.linha([(x + 26, y(0.40)), (x + 32, y0)], larg=16, papel=True); g.linha([(x - 40, y(0.66)), (x - 100, y(0.52))], "f0c8a0" if cor else "2a2420", 14, papel=True); g.linha([(x + 40, y(0.66)), (x + 100, y(0.52))], "f0c8a0" if cor else "2a2420", 14, papel=True); g.forma([(x - 40, y(0.72)), (x + 40, y(0.72)), (x + 62, y(0.34)), (x - 62, y(0.34))], cor); g.bola((x, y(0.86)), 54, 58, "f0c8a0" if cor else None)
        if cor:
            [g.bola((x + s * 19, y(0.87)), 5, 8, "2a2420", larg=4) for s in (-1, 1)]; g.linha([(x - 22, y(0.80)), (x, y(0.785)), (x + 22, y(0.80))], "b03a2a", 6); g.linha([(x - 52, y(0.90)), (x - 34, y(0.985)), (x, y(1.0)), (x + 34, y(0.985)), (x + 52, y(0.90))], cab, 24)
            if n in ("mãe", "ela"): [g.linha([(x + s * 54, y(0.92)), (x + s * 64, y(0.70))], cab, 22) for s in (-1, 1)]
            if n == "ela": [g.forma([(x + s * 50, y(0.89)), (x + s * 92, y(0.95)), (x + s * 54, y(0.82))], "f0c8a0", larg=5) for s in (-1, 1)]
        else: g.linha([(x - 70, y(0.95)), (x + 60, y(0.45)), (x - 60, y(0.40)), (x + 70, y(0.90)), (x - 50, y(0.70))], "2a2420", 9)
        m = Image.new("L", (g.w, g.h), 0); d = ImageDraw.Draw(m); f = fo("PatrickHand.ttf", 54 * K); q = d.textbbox((0, 0), n, font=f); d.text((x * K - q[2] / 2, 672 * K), n, font=f, fill=255); ImageDraw.Draw(g.papel).rounded_rectangle((x * K - q[2] / 2 - 22 * K, 670 * K, x * K + q[2] / 2 + 22 * K, 748 * K), 20 * K, fill=255); g._pinta(m, "2a2420", 0.30)
    ImageDraw.Draw(g.papel).rectangle((40 * K, 600 * K, 1160 * K, 690 * K), fill=255); g.linha([(50, 648), (400, 652), (800, 646), (1150, 652)], "4a9040", 20); g.salva("familia")


def gato():
    g = Giz(520, 460, 8); g.bola((230, 310), 150, 96, "e0923a"); g.bola((372, 200), 80, 72, "e0923a"); [g.forma([(372 + s * 34, 150), (372 + s * 66, 82), (372 + s * 78, 168)], "e0923a") for s in (-1, 1)]; [g.bola((372 + s * 28, 195), 8, 13, "3a7a3a", larg=4) for s in (-1, 1)]; g.linha([(352, 232), (372, 224), (392, 232)], "b03a2a", 6); g.linha([(90, 280), (40, 210), (70, 140), (50, 90)], "e0923a", 24, papel=True); [g.linha([(x, 385), (x, 438)], "c87a28", 22, papel=True) for x in (140, 200, 270, 320)]; [g.linha([(150 + 44 * i, 226), (160 + 44 * i, 300)], "a85a1c", 12) for i in range(4)]; g.salva("gato")


def geladeira():
    g = Giz(560, 1020, 9); g.ret(70, 40, 490, 980, "a8d8d0", ang=1.3); g.linha([(74, 330), (486, 326)], larg=9); g.linha([(430, 180), (430, 285)], larg=16); g.linha([(430, 380), (430, 560)], larg=16); g.ret(130, 420, 330, 600, "fdf6d8", larg=5); g.bola((230, 500), 44, 44, "f0c030", "e09020"); [g.linha([(230 + 54 * math.cos(a), 500 + 54 * math.sin(a)), (230 + 78 * math.cos(a), 500 + 78 * math.sin(a))], "e09020", 7) for a in np.arange(8) * TAU / 8]; g.salva("geladeira")


def tatica():
    W, H = 1500, 960; b = np.ones((H, W, 3)) * np.array(rgb("22382f")); b = b * (0.88 + 0.30 * ruido(H, W, 200, 4))[..., None] + (passo(ruido(H, W, 100, 9), 0.5, 0.95) * 18)[..., None]; m = Image.new("RGB", (W, H)); d = ImageDraw.Draw(m); br, am, ve = (232, 230, 218), (244, 214, 130), (240, 150, 140); d.rectangle((90, 140, W - 90, H - 90), outline=br, width=7); d.line((W // 2, 140, W // 2, H - 90), fill=br, width=6); d.ellipse((W // 2 - 110, H // 2 - 85, W // 2 + 110, H // 2 + 135), outline=br, width=6); [d.arc((x - 210, H // 2 - 185, x + 210, H // 2 + 235), a, a + 180, fill=br, width=6) for x, a in ((90, -90), (W - 90, 90))]
    f, fp = fo("PatrickHand.ttf", 66), fo("PatrickHand.ttf", 46)
    for x, y, t in ((330, 350, "J"), (400, 640, "S"), (560, 460, "D"), (600, 730, "K")): d.ellipse((x - 38, y - 38, x + 38, y + 38), outline=am, width=7); d.text((x - 15, y - 42), t, font=f, fill=am); d.line((x + 46, y, x + 150, y), fill=am, width=6); d.line((x + 150, y, x + 122, y - 20), fill=am, width=6); d.line((x + 150, y, x + 122, y + 20), fill=am, width=6)
    d.line((1040, 390, 1116, 466), fill=ve, width=9); d.line((1116, 390, 1040, 466), fill=ve, width=9); q = [(1078 + 380 * t, 430 + 330 * t + 40 * math.sin(t * 14)) for t in np.linspace(0.06, 1.05, 34)]; [d.line((*q[i], *q[i + 1]), fill=ve, width=7) for i in range(0, 33, 2)]; d.text((1130, 368), "ela", font=f, fill=ve); d.text((110, 40), "3 apitos = VOLTAR. todo mundo.", font=f, fill=br); d.text((1010, 800), "(não ouviu?)", font=fp, fill=ve)
    a = np.asarray(m.filter(ImageFilter.GaussianBlur(0.8))).astype(float); g = passo(ruido(H, W, 3, 7, 2), 0.18, 0.62)[..., None]; img(b + a * (0.35 + 0.65 * g)).save(T + "giz_tatica.jpg", quality=92); print("ok tatica")


if __name__ == "__main__":
    for n in sys.argv[1:] or ["mesa", "tv", "fogao", "estante", "familia", "gato", "geladeira", "tatica"]: globals()[n]()
