#!/usr/bin/env python3
"""Artes próprias da Fita 02: o céu pintado e as marcas de giz das escadas.
Uso: python3.12 tools/fita02/gerar_arte_base.py"""
import math, os, random
from PIL import Image, ImageDraw, ImageFilter
RAIZ = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
OUT = os.path.join(RAIZ, "assets/fita02")
GIZ = (255, 196, 40)


def ceu(w=2048, h=1024):
    r = random.Random(11)
    im = Image.new("RGB", (w, h))
    d = ImageDraw.Draw(im)
    for y in range(h):
        k = y / h
        d.line([(0, y), (w, y)], fill=(int(74 + 60 * k), int(136 + 44 * k), int(190 + 22 * k)))
    # pinceladas de rolo: faixas largas, quase da mesma cor, que não se encontram direito
    ov = Image.new("RGBA", (w, h), (0, 0, 0, 0)); o = ImageDraw.Draw(ov)
    for _ in range(420):
        x, y, L, e = r.randint(-200, w), r.randint(0, h), r.randint(180, 620), r.randint(26, 54)
        c = r.choice([(255, 255, 255), (30, 80, 130)])
        o.rounded_rectangle([x, y, x + L, y + e], 10, fill=c + (r.randint(4, 15),))
    im.paste(ov, (0, 0), ov)
    nuv = Image.new("L", (w, h), 0); n = ImageDraw.Draw(nuv)
    for _ in range(7):
        cx, cy, t = r.randint(120, w - 120), r.randint(120, h - 160), r.uniform(0.6, 1.3)
        for _ in range(16):
            a, b = cx + r.gauss(0, 95) * t, cy + r.gauss(0, 20) * t
            q = r.uniform(24, 62) * t
            n.ellipse([a - q * 1.5, b - q * 0.8, a + q * 1.5, b + q * 0.8], fill=r.randint(150, 225))
    nuv = nuv.filter(ImageFilter.GaussianBlur(7))
    im.paste(Image.new("RGB", (w, h), (232, 236, 234)), (0, 0), nuv)
    d = ImageDraw.Draw(im)
    for x in range(0, w, 256): d.line([(x, 0), (x, h)], fill=(96, 140, 172), width=2)
    for y in range(0, h, 256): d.line([(0, y), (w, y)], fill=(96, 140, 172), width=2)
    im.save(os.path.join(OUT, "ceu_pintado.png"))


def marca(nome, tracos):
    r = random.Random(nome)
    im = Image.new("RGBA", (512, 512), GIZ + (0,)); d = ImageDraw.Draw(im)
    for t in tracos:
        for _ in range(3):
            p = [(x + r.uniform(-3, 3), y + r.uniform(-3, 3)) for x, y in t]
            d.line(p, fill=GIZ + (235,), width=11, joint="curve")
    px = im.load()
    for y in range(512):
        for x in range(512):
            if px[x, y][3] and r.random() < 0.10: px[x, y] = GIZ + (90,)
    im.save(os.path.join(OUT, "marcas", nome + ".png"))


def arco(cx, cy, rx, ry, a, b, n=24):
    return [(cx + rx * math.cos(math.radians(a + (b - a) * i / n)), cy + ry * math.sin(math.radians(a + (b - a) * i / n))) for i in range(n + 1)]



def reta(*p): return list(p)


# Cada escada traz o desenho do lugar para onde leva. Só a foto mostra.
DESENHOS = {
    # pátio: escorregador e nuvem
    "para_a": [[(120, 440), (120, 210), (170, 210), (170, 440)], [(120, 270), (170, 270)], [(120, 330), (170, 330)], [(120, 390), (170, 390)],
               [(170, 215), (230, 235), (330, 400), (420, 430)], [(170, 250), (215, 265), (310, 425), (415, 455)],
               arco(300, 120, 34, 30, 150, 330), arco(350, 105, 40, 38, 190, 360), arco(400, 125, 30, 26, 220, 400), [(270, 135), (425, 140)]],
    # vila: casa preta com janela acesa e sino
    "para_b": [[(110, 440), (110, 250), (230, 140), (350, 250), (350, 440), (110, 440)], [(190, 440), (190, 340), (260, 340), (260, 440)],
               [(285, 290), (325, 290), (325, 330), (285, 330), (285, 290)], [(305, 290), (305, 330)],
               arco(420, 170, 34, 44, 180, 360), [(386, 170), (378, 205), (462, 205), (454, 170)], arco(420, 216, 9, 9, 0, 360)],
    # piscinas: ondas e escadinha
    "para_c": [[(x, y + 18 * math.sin(x / 26.0)) for x in range(70, 450, 8)] for y in (300, 355, 410)] +
              [arco(330, 160, 30, 40, 180, 360) + [(360, 270)], [(300, 160), (300, 270)], arco(400, 160, 30, 40, 180, 360) + [(430, 270)], [(370, 160), (370, 270)], [(300, 205), (370, 205)], [(300, 245), (370, 245)]],
    "para_d": [[(150, 470), (150, 90), (362, 90), (362, 470), (150, 470)], [(190, 140), (322, 140), (322, 260), (190, 260), (190, 140)], [(130, 310), (382, 310)], arco(235, 290, 12, 12, 0, 360), [(295, 310), (295, 275)]],
    # escola: relógio parado em 07h13
    "para_e": [arco(256, 256, 170, 170, 0, 360, 60), [(256, 256), (170, 296)], [(256, 256), (384, 238)], [(256, 86), (256, 116)], [(256, 396), (256, 426)], [(86, 256), (116, 256)], [(396, 256), (426, 256)], arco(256, 256, 10, 10, 0, 360)],
    # shopping: chafariz
    "para_f": [[(90, 430), (422, 430)], arco(256, 380, 150, 50, 0, 180), [(106, 380), (406, 380)], [(256, 380), (256, 210)], arco(196, 215, 60, 90, 180, 360), arco(316, 215, 60, 90, 180, 360)],
    # praia: farol com facho
    "para_g": [[(200, 450), (225, 190), (290, 190), (315, 450), (200, 450)], [(215, 190), (215, 130), (300, 130), (300, 190)], [(205, 130), (257, 85), (310, 130)], [(212, 320), (303, 320)], [(207, 385), (309, 385)],
               [(310, 145), (450, 105)], [(310, 175), (450, 215)], [(205, 145), (70, 105)], [(205, 175), (70, 215)], [(120, 455), (400, 455)]],
    # hotel: chave com pingente e estrelas
    "para_h": [arco(170, 170, 62, 62, 0, 360, 40), arco(170, 170, 26, 26, 0, 360), [(214, 214), (400, 400)], [(350, 350), (385, 315)], [(382, 382), (420, 344)], arco(330, 130, 22, 22, 0, 360), [(352, 130), (440, 130)], [(396, 96), (396, 164)]],
    # conjunto: prédio com janelas e varal
    "para_i": [[(130, 450), (130, 90), (340, 90), (340, 450), (130, 450)]] + [[(x, y), (x + 36, y), (x + 36, y + 36), (x, y + 36), (x, y)] for x in (160, 218, 276) for y in (125, 200, 275, 350)] +
              [arco(400, 180, 60, 30, 0, 180), [(372, 208), (372, 250), (398, 250), (398, 210)], [(415, 210), (415, 262), (440, 262), (440, 200)]],
    # ginásio: arquibancada e bola
    "para_j": [[(80, 440), (80, 380), (160, 380), (160, 310), (240, 310), (240, 240), (320, 240), (320, 170), (400, 170), (400, 440), (80, 440)], arco(170, 170, 70, 70, 0, 360, 40), arco(100, 170, 60, 60, -45, 45), arco(240, 170, 60, 60, 135, 225), [(170, 100), (170, 240)]],
    # jardim: flor
    "para_k": [arco(256 + 62 * math.cos(math.radians(a)), 190 + 62 * math.sin(math.radians(a)), 44, 44, 0, 360) for a in range(0, 360, 60)] + [arco(256, 190, 24, 24, 0, 360), [(256, 285), (250, 360), (258, 460)], arco(300, 372, 46, 26, 180, 360), arco(300, 372, 46, 14, 180, 360)],
    # campo: um morro, um traço preto e o sol
    "para_l": [arco(256, 520, 260, 170, 200, 340, 50), [(256, 350), (244, 300), (256, 250), (268, 300), (256, 350)], arco(390, 130, 38, 38, 0, 360)] + [[(390 + 54 * math.cos(math.radians(a)), 130 + 54 * math.sin(math.radians(a))), (390 + 78 * math.cos(math.radians(a)), 130 + 78 * math.sin(math.radians(a)))] for a in range(0, 360, 45)],
}


# ---------------------------------------------------------------- papel e caderno
def ruido(h, w, esc, seed, oit=4):
    import numpy as np
    from scipy.ndimage import zoom
    g = np.random.default_rng(seed); out = np.zeros((h, w)); a = 1.0; t = 0.0
    for o in range(oit):
        n = g.random((max(2, int(h / esc) + 2), max(2, int(w / esc) + 2)))
        z = zoom(n, (h / (n.shape[0] - 1.0), w / (n.shape[1] - 1.0)), order=3)[:h, :w]
        if z.shape != (h, w): z = np.pad(z, ((0, h - z.shape[0]), (0, w - z.shape[1])), mode="edge")
        out += a * z; t += a; a *= 0.55; esc = max(1.6, esc * 0.42)
    return out / t


def folha(w, h, base, seed, pauta=0, margem=False, manchas=3, dobra=False, borda=1.0):
    """Papel velho: fibra, amarelado nas bordas, dobra e mancha. Devolve RGBA com recorte irregular."""
    import numpy as np
    from scipy.ndimage import gaussian_filter
    g = np.random.default_rng(seed)
    cor = np.array(base, float)[None, None, :] * np.ones((h, w, 1))
    largo = ruido(h, w, 420, seed, 3) - 0.5; fino = ruido(h, w, 9, seed + 1, 2) - 0.5
    fibra = gaussian_filter(g.random((h, w)), (0.5, 3.0)) - 0.5
    cor *= (1 + 0.13 * largo + 0.05 * fino + 0.22 * fibra)[..., None]
    yy, xx = np.mgrid[0:h, 0:w]
    d = np.minimum.reduce([xx, yy, w - 1 - xx, h - 1 - yy]) + 26 * (ruido(h, w, 60, seed + 2, 3) - 0.5)
    q = np.exp(-np.clip(d, 0, None) / (46.0 * borda))
    cor *= 1 - q[..., None] * np.array([0.26, 0.36, 0.52]) * borda
    for _ in range(manchas):
        cx, cy, rr = g.uniform(0.08, 0.92) * w, g.uniform(0.08, 0.92) * h, g.uniform(40, 130)
        dist = np.hypot(xx - cx, yy - cy) + 20 * (ruido(h, w, 50, int(g.integers(1e6)), 3) - 0.5)
        anel = np.exp(-((dist - rr) / 5.0) ** 2) * 0.13 + (dist < rr) * 0.045
        cor *= 1 - gaussian_filter(anel, 1.2)[..., None] * np.array([0.7, 1.0, 1.5])
    if dobra:
        for eixo, k in ((0, 0.5), (1, 0.5)):
            t = (yy / h if eixo == 0 else xx / w) - k - 0.004 * (ruido(h, w, 80, seed + 7 + eixo, 2) - 0.5)
            L = h if eixo == 0 else w
            cor *= 1 + (0.10 * np.exp(-((t * L - 3) / 3.0) ** 2) - 0.17 * np.exp(-((t * L + 2) / 2.4) ** 2))[..., None]
    if pauta:
        for y in range(int(pauta * 2.2), h - 30, pauta):
            f = np.exp(-((yy - y - 1.3 * np.sin(xx / 310.0)) / 1.0) ** 2) * 0.30
            cor = cor * (1 - f[..., None]) + np.array([118, 142, 176]) * f[..., None]
        if margem:
            f = np.exp(-((xx - 92) / 1.1) ** 2) * 0.45
            cor = cor * (1 - f[..., None]) + np.array([186, 84, 84]) * f[..., None]
    al = np.clip((np.minimum.reduce([xx, yy, w - 1 - xx, h - 1 - yy]) - 5 + 7 * (ruido(h, w, 16, seed + 5, 3) - 0.5)) * 0.8, 0, 1)
    im = np.dstack([np.clip(cor, 0, 255), al * 255]).astype("uint8")
    return Image.fromarray(im, "RGBA")


def caderno(w=1720, h=1010):
    """Caderno de capa mole aberto: duas páginas pautadas, miolo com espiral e capa por baixo."""
    import numpy as np
    base = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    som = Image.new("L", (w, h), 0); ImageDraw.Draw(som).rounded_rectangle([20, 26, w - 20, h - 12], 20, fill=200)
    capa = Image.new("RGBA", (w, h), (0, 0, 0, 0)); ImageDraw.Draw(capa).rounded_rectangle([22, 18, w - 22, h - 20], 22, fill=(74, 38, 34, 255))
    base.paste((0, 0, 0, 255), (0, 0), som.filter(ImageFilter.GaussianBlur(14)).point(lambda v: int(v * 0.7)))
    base.alpha_composite(capa)
    pw, ph = w // 2 - 40, h - 74
    for lado in (0, 1):
        for k in range(4, 0, -1):          # maço de folhas por baixo
            f = folha(pw, ph, (214 - k * 5, 204 - k * 5, 178 - k * 5), 40 + lado * 9 + k, manchas=0, borda=0.4)
            base.alpha_composite(f, (40 - k * 3 if lado == 0 else w // 2 + k * 3, 34 + k * 2))
        f = folha(pw, ph, (233, 224, 200), 90 + lado, pauta=42, margem=False, manchas=2, borda=0.7)
        a = np.asarray(f).astype(float); xx = np.arange(pw)[None, :, None]
        prox = (pw - xx) if lado == 0 else xx
        a[..., :3] *= 1 - 0.55 * np.exp(-prox / 26.0) - 0.16 * np.exp(-prox / 120.0)
        base.alpha_composite(Image.fromarray(np.clip(a, 0, 255).astype("uint8"), "RGBA"), (40 if lado == 0 else w // 2, 34))
    d = ImageDraw.Draw(base)
    for y in range(70, h - 70, 34):        # espiral
        for x in (w // 2 - 22, w // 2 + 22): d.ellipse([x - 6, y - 6, x + 6, y + 6], fill=(28, 24, 22, 255))
        d.arc([w // 2 - 25, y - 15, w // 2 + 25, y + 11], 180, 360, fill=(38, 38, 42, 255), width=6)
        d.arc([w // 2 - 25, y - 16, w // 2 + 25, y + 10], 195, 300, fill=(176, 178, 182, 255), width=2)
    base.save(os.path.join(OUT, "ui", "caderno.png"))


def carimbo(im, texto, xy, cor=(150, 30, 28), tam=54, giro=-9):
    from PIL import ImageFont
    f = ImageFont.truetype(os.path.join(RAIZ, "assets/fonts/SpecialElite-Regular.ttf"), tam)
    t = Image.new("RGBA", (900, 200), (0, 0, 0, 0)); d = ImageDraw.Draw(t); b = d.textbbox((40, 40), texto, font=f)
    d.text((40, 40), texto, font=f, fill=cor + (190,)); d.rounded_rectangle([b[0] - 16, b[1] - 14, b[2] + 16, b[3] + 14], 8, outline=cor + (190,), width=5)
    r = random.Random(texto); px = t.load()
    for y in range(200):
        for x in range(900):
            if px[x, y][3] and r.random() < 0.16: px[x, y] = cor + (40,)
    t = t.crop((b[0] - 24, b[1] - 22, b[2] + 24, b[3] + 22)).rotate(giro, expand=True, resample=Image.BICUBIC); im.alpha_composite(t, xy)


def papeis():
    os.makedirs(os.path.join(OUT, "ui"), exist_ok=True)
    s = lambda im, n: im.save(os.path.join(OUT, "ui", n + ".png"))
    s(folha(1000, 1160, (226, 214, 184), 3, manchas=3, dobra=True), "papel")
    s(folha(1000, 1160, (232, 226, 206), 5, pauta=44, margem=True, manchas=1), "papel_pautado")
    s(folha(1000, 1160, (201, 178, 140), 8, manchas=5, borda=1.6), "papel_velho")
    s(folha(1000, 1160, (236, 236, 228), 12, manchas=0, dobra=True, borda=0.35), "papel_branco")
    p = folha(1000, 1160, (228, 220, 196), 15, manchas=2); d = ImageDraw.Draw(p)
    d.rectangle([60, 40, 940, 46], fill=(40, 60, 70, 210)); d.rectangle([60, 1110, 940, 1113], fill=(40, 60, 70, 210))
    s(p, "papel_pgpm")
    caderno()


if __name__ == "__main__":
    os.makedirs(os.path.join(OUT, "marcas"), exist_ok=True)
    ceu()
    for n, t in DESENHOS.items(): marca(n, t)
    papeis()
