# -*- coding: utf-8 -*-
"""Pinturas e papéis do Conjunto (andar 13).  Saída: assets/fita02/tex/horizonte_conjunto.jpg, ceu_domingo.jpg, ui/con_*.jpg
  C:/Python312/python.exe tools/fita02/gerar_arte_conjunto.py"""
from PIL import Image, ImageDraw, ImageFont, ImageFilter
import numpy as np, os, math
R = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__)))); F = R + "/assets/fonts/"; T = R + "/assets/fita02/tex/"; UI = R + "/assets/fita02/ui/"; g = np.random.default_rng(13)
def fo(n, t): return ImageFont.truetype(F + n, t)
def ruido(h, w, e): return np.asarray(Image.fromarray((g.random((h // e + 2, w // e + 2)) * 255).astype("uint8")).resize((w, h), 3)) / 255.0
def rolo(a, passo=150, forca=9):
    """marcas de rolo de pintura: faixas largas, na horizontal, com emenda"""
    h, w = a.shape[:2]
    for y in range(0, h, passo): a[y:y + passo] += g.normal(0, forca * 0.55); a[y:y + 5] -= forca * 0.6; a[y + 5:y + 9] += forca * 0.35
    x = 0
    while x < w: L = int(g.integers(260, 700)); y = int(g.integers(0, h)); a[y:y + passo // 2, x:x + L] += g.normal(0, forca * 0.7); x += L // 2
    a += (ruido(h, w, 3) - 0.5)[..., None] * forca * 0.7; return a

# céu de domingo: azul limpo, nuvens de trincha, sol de cal
W, H = 2048, 2048; y = np.linspace(0, 1, H)[:, None, None]; a = np.ones((H, W, 3)) * np.array([126, 184, 222.0]); a += (ruido(H, W, 400) - 0.5)[..., None] * 16; a = rolo(a, 128, 9)
im = Image.fromarray(np.clip(a, 0, 255).astype("uint8")); nv = Image.new("L", (W, H), 0); d = ImageDraw.Draw(nv)
for i in range(17):
    cx, cy, s = g.integers(0, W), g.integers(0, H), g.uniform(60, 150)
    for k in range(9): x, yy, q = cx + g.normal(0, s * 1.5), cy + g.normal(0, s * 0.30), s * g.uniform(0.35, 0.8); d.ellipse((x - q * 1.5, yy - q * 0.55, x + q * 1.5, yy + q * 0.55), fill=int(g.integers(150, 235)))
nv = nv.filter(ImageFilter.GaussianBlur(7)); im.paste(Image.new("RGB", (W, H), "#f3f1e6"), (0, 0), nv); im.save(T + "ceu_domingo.jpg", quality=92)

# horizonte: o resto do conjunto, pintado na parede
W, H = 4096, 1280; y = np.linspace(0, 1, H)[:, None, None]; a = np.ones((H, W, 3)) * (np.array([126, 184, 222.0]) * (1 - y) + np.array([232, 226, 200.0]) * y); a = rolo(a, 128, 8); im = Image.fromarray(np.clip(a, 0, 255).astype("uint8")); d = ImageDraw.Draw(im)
for cam, (n, cor, jan, base, amin, amax) in enumerate(((26, "#a9c3cc", "#93b0bc", 1130, 300, 430), (17, "#c3cbbd", "#97abaa", 1180, 420, 560), (11, "#dccfae", "#8fa3a4", 1240, 540, 700))):
    for i in range(n):
        L = W / n; x = i * L + g.uniform(-20, 20); al = 0.5 * (amin + amax); w_ = L * 0.72; d.rectangle((x, base - al, x + w_, H), fill=cor); d.rectangle((x, base - al, x + w_, base - al + 7), fill=jan); q = 6 if cam < 2 else 7
        for r in range(8):
            for c in range(q): xx, yy = x + w_ * (c + 0.5) / q, base - al + 26 + r * (al - 40) / 8.2; s = w_ / q * 0.26; d.rectangle((xx - s, yy, xx + s, yy + (al / 8.2) * 0.48), fill=jan)
a = np.asarray(im).astype(float); a = rolo(a, 128, 4); d = None; im = Image.fromarray(np.clip(a, 0, 255).astype("uint8")); d = ImageDraw.Draw(im)
for i in range(60): x = g.integers(0, W); d.line((x, H - g.integers(0, 260), x + g.integers(-3, 3), H), fill=(216, 208, 180), width=int(g.integers(1, 4)))      # escorridos
im.save(T + "horizonte_conjunto.jpg", quality=91)

# quadro do corredor: campo verde, casulo no meio
W, H = 640, 480; a = np.zeros((H, W, 3)); hz = 210; a[:hz] = np.array([150, 196, 220]); a[hz:] = np.array([112, 140, 70]); a += (ruido(H, W, 30) - 0.5)[..., None] * 34; im = Image.fromarray(np.clip(a, 0, 255).astype("uint8")).filter(ImageFilter.GaussianBlur(3)); d = ImageDraw.Draw(im); d.ellipse((-160, 176, 420, 470), fill="#7f9a4c"); d.ellipse((250, 190, 900, 520), fill="#728f45"); d.ellipse((312, 176, 330, 214), fill="#efe6d4"); d.line((321, 160, 321, 178), fill="#efe6d4", width=2); im = im.filter(ImageFilter.ModeFilter(7)); im.save(UI + "con_quadro.jpg", quality=92)

# apólice
W, H = 900, 1230; im = Image.new("RGB", (W, H), "#f1eee2"); d = ImageDraw.Draw(im); d.rectangle((36, 36, W - 36, H - 36), outline="#3b5a5a", width=3); d.rectangle((36, 36, W - 36, 150), fill="#3b5a5a"); d.text((64, 56), "PGPM SEGUROS", font=fo("Oswald.ttf", 58), fill="#f1eee2"); f = fo("SpecialElite-Regular.ttf", 32); f2 = fo("SpecialElite-Regular.ttf", 28)
for i, (a_, b) in enumerate((("APÓLICE", "Nº 0009-13"), ("SEGURADA", "Oribela Narciso"), ("IDADE", "24 anos"), ("MORADA", "Refúgio Cigarra, F-34"), ("COBERTURA", "Expedição"), ("BENEFICIÁRIA", "Aurora Narciso"), ("SINISTRO", "Confirmado"))): y = 200 + i * 78; d.text((70, y), a_, font=f2, fill="#6a7a76"); d.text((330, y - 3), b, font=f, fill="#22282a"); d.line((66, y + 48, W - 66, y + 48), fill="#c9c6b6", width=2)
d.text((70, 770), "O valor desta apólice cobre a ausência da\nsegurada por prazo indeterminado.", font=f2, fill="#22282a", spacing=12); d.text((70, 880), "Recebi:", font=f2, fill="#6a7a76"); d.text((210, 846), "Aurora N.", font=fo("Caveat.ttf", 76), fill="#2b3c7a"); c = Image.new("RGBA", (420, 170), (0, 0, 0, 0)); e = ImageDraw.Draw(c); e.rounded_rectangle((8, 8, 412, 162), 14, outline=(184, 48, 40, 225), width=9); e.text((74, 30), "PAGO", font=fo("AlfaSlabOne.ttf", 92), fill=(184, 48, 40, 225)); c = c.rotate(9, expand=True, resample=3); im.paste(c, (420, 960), c); im.save(UI + "con_apolice.jpg", quality=92)

# caderno de receitas com mancha de manteiga
W, H = 900, 1180; im = Image.new("RGB", (W, H), "#f4ecd2"); d = ImageDraw.Draw(im)
for i in range(18): d.line((40, 150 + i * 58, W - 40, 150 + i * 58), fill="#bcd0d8", width=2)
d.line((120, 30, 120, H - 30), fill="#e0a0a0", width=2); f = fo("Caveat.ttf", 62); k = "#2a3570"; d.text((150, 78), "Pão de todo dia", font=fo("Caveat.ttf", 80), fill=k)
for i, t in enumerate(("250 g de farinha", "1 copo de leite", "1 colher de sal", "deixa descansar 4", "", "não abre o forno antes da hora.", "não serve sem lavar a mão.", "se sobrar, manda pra quem viaja.")): d.text((150, 210 + i * 58 * 1.5), t, font=f, fill=k)
m = Image.new("RGBA", (W, H), (0, 0, 0, 0)); e = ImageDraw.Draw(m)
for r, al in ((120, 120), (96, 150), (70, 170)): e.ellipse((640 - r * 1.15, 490 - r * 0.75, 640 + r * 1.15, 490 + r * 0.75), fill=(214, 182, 96, al))
m = m.filter(ImageFilter.GaussianBlur(5)); im.paste(m, (0, 0), m); im.save(UI + "con_receita.jpg", quality=92)

# panfleto do mercado colado na parede
W, H = 700, 960; im = Image.new("RGB", (W, H), "#f0c94a"); d = ImageDraw.Draw(im); d.rectangle((0, 0, W, 190), fill="#b8322c"); d.text((44, 22), "SUPERMERCADO", font=fo("Oswald.ttf", 62), fill="#fff3d6"); d.text((44, 100), "traz a receita da sua vizinha!", font=fo("PatrickHand.ttf", 42), fill="#fff3d6"); d.text((44, 220), "PÃO DA AURORA", font=fo("AlfaSlabOne.ttf", 66), fill="#7a1f1a"); f = fo("PatrickHand.ttf", 48)
for i, t in enumerate(("250 g de farinha", "1 copo de leite", "1 colher de sal", "Descansar por 4 horas", "Forno bem quente")): d.text((70, 350 + i * 78), "•  " + t, font=f, fill="#3a2418")
d.text((44, 830), "Aurora N.  ·  Bloco F, 34", font=fo("PatrickHand.ttf", 40), fill="#7a1f1a"); im.save(UI + "con_panfleto.jpg", quality=92)

# a foto "nos cinco" (con_foto.jpg) e feita por gerar_foto_cinco.py, com os retratos dos personagens
print("ok")
