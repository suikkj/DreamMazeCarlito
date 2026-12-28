# -*- coding: utf-8 -*-
"""Arte da creche e do pátio (andar 11, bloco a).  Saída: assets/fita02/tex/pat_*  e  ui/pat_*
  C:/Python312/python.exe tools/fita02/gerar_arte_patio.py"""
from PIL import Image, ImageDraw, ImageFont, ImageFilter
import numpy as np, os, math
R = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__)))); F = R + "/assets/fonts/"; T = R + "/assets/fita02/tex/"; UI = R + "/assets/fita02/ui/"; g = np.random.default_rng(501)
def fo(n, t): return ImageFont.truetype(F + n, t)
def ruido(h, w, e): return np.asarray(Image.fromarray((g.random((h // e + 2, w // e + 2)) * 255).astype("uint8")).resize((w, h), 3)) / 255.0
def img(a): return Image.fromarray(np.clip(a, 0, 255).astype("uint8"))

# ---------------------------------------------------------------- céu: rolo de tinta em placas de 2 m (60 x 50 m)
W, H = 4096, 3413; a = np.ones((H, W, 3), np.float32) * np.array([98, 160, 208.0], np.float32); a += (ruido(H, W, 900) - 0.5)[..., None] * np.array([26, 20, 12.0])
for _ in range(1500): L, e = int(g.integers(160, 700)), int(g.integers(22, 44)); x, y = int(g.integers(-100, W)), int(g.integers(0, H - e)); a[y:y + e, max(0, x):max(0, x + L)] += g.choice([-1, 1]) * g.uniform(2, 6)
a += (ruido(H, W, 3) - 0.5)[..., None] * 5; im = img(a); nv = Image.new("L", (W, H), 0); d = ImageDraw.Draw(nv)
for i in range(26):
    cx, cy, s = g.integers(0, W), g.integers(0, H), g.uniform(70, 190)
    for k in range(14): x, q = cx + g.normal(0, s * 1.6), s * g.uniform(0.35, 0.85); y = cy + g.normal(0, s * 0.26); d.ellipse((x - q * 1.4, y - q * 0.6, x + q * 1.4, y + q * 0.5), fill=int(g.integers(150, 235)))
im.paste(Image.new("RGB", (W, H), "#eef0ea"), (0, 0), nv.filter(ImageFilter.GaussianBlur(6))); d = ImageDraw.Draw(im); p = W / 30
for k in range(1, 30): d.line((k * p, 0, k * p, H), fill=(84, 138, 178), width=2)
for k in range(1, 25): d.line((0, k * p, W, k * p), fill=(84, 138, 178), width=2)
for i in range(1, 30):
    for j in range(1, 25): d.ellipse((i * p - 4, j * p - 4, i * p + 4, j * p + 4), fill=(112, 152, 182))
im.save(T + "pat_ceu.jpg", quality=90)

# ---------------------------------------------------------------- faixa da parede (4 m x 0,32 m): pato, estrela, casinha, nuvem
W, H = 2048, 164; im = Image.new("RGB", (W, H), "#f3e9d0"); d = ImageDraw.Draw(im); d.rectangle((0, 0, W, 12), fill="#5a8a62"); d.rectangle((0, H - 13, W, H), fill="#5a8a62")
def pato(x, y, s, c): d.ellipse((x - s, y - s * 0.55, x + s * 0.9, y + s * 0.62), fill=c); d.ellipse((x + s * 0.36, y - s * 1.15, x + s * 1.10, y - s * 0.42), fill=c); d.polygon([(x + s * 1.05, y - s * 0.86), (x + s * 1.46, y - s * 0.74), (x + s * 1.02, y - s * 0.62)], fill="#d8643a"); d.ellipse((x + s * 0.74, y - s * 0.96, x + s * 0.86, y - s * 0.84), fill="#2a2420"); d.polygon([(x - s * 0.9, y - s * 0.1), (x - s * 1.4, y - s * 0.5), (x - s * 0.6, y - s * 0.3)], fill=c); d.arc((x - s * 0.5, y - s * 0.35, x + s * 0.35, y + s * 0.4), 20, 170, fill="#b8862c", width=4)
def estr(x, y, r, c, n=5): d.polygon([(x + (r if k % 2 == 0 else r * 0.45) * math.sin(k * math.pi / n), y - (r if k % 2 == 0 else r * 0.45) * math.cos(k * math.pi / n)) for k in range(2 * n)], fill=c)
def casa(x, y, s, c): d.rectangle((x - s, y - s * 0.4, x + s, y + s), fill=c); d.polygon([(x - s * 1.25, y - s * 0.4), (x, y - s * 1.3), (x + s * 1.25, y - s * 0.4)], fill="#b8483a"); d.rectangle((x - s * 0.22, y + s * 0.2, x + s * 0.22, y + s), fill="#6a4a34")
for i in range(8): x = 128 + i * 256; (pato(x, 88, 34, "#eec04a") if i % 2 == 0 else (casa(x, 80, 30, "#e88a48") if i % 4 == 1 else [d.ellipse((x + a - r, 84 + b - r, x + a + r, 84 + b + r), fill="#a8cce4") for a, b, r in ((-26, 6, 18), (0, -6, 26), (26, 6, 19), (4, 10, 20))])); estr(x + 128, 82, 20, ("#e87a8a", "#6fa8d0", "#5aa469", "#e0b33a")[i % 4])
b = np.asarray(im).astype(np.float32); b += (ruido(H, W, 3) - 0.5)[..., None] * 8 + (ruido(H, W, 40) - 0.5)[..., None] * 12; img(b).save(T + "pat_faixa.jpg", quality=92)

# ---------------------------------------------------------------- desenhos de criança a giz de cera
def giz(im_, pts, cor, w=9, falha=0.22, treme=2.2):
    d = ImageDraw.Draw(im_, "RGBA"); c = tuple(int(cor[i:i + 2], 16) for i in (1, 3, 5))
    for (x0, y0), (x1, y1) in zip(pts, pts[1:]):
        n = max(1, int(math.hypot(x1 - x0, y1 - y0) / 2.2))
        for k in range(n):
            t = k / n; x, y = x0 + (x1 - x0) * t + g.normal(0, treme * 0.35), y0 + (y1 - y0) * t + g.normal(0, treme * 0.35)
            for _ in range(3):
                if g.random() > falha: q = w * g.uniform(0.18, 0.42); a, b = x + g.normal(0, w * 0.26), y + g.normal(0, w * 0.26); d.ellipse((a - q, b - q, a + q, b + q), fill=c + (int(g.integers(120, 215)),))
def preenche(im_, poly, cor, w=10, passo=9, ang=0.5):
    m = Image.new("L", im_.size, 0); ImageDraw.Draw(m).polygon(poly, fill=255); cam = Image.new("RGBA", im_.size, (0, 0, 0, 0)); xs, ys = [p[0] for p in poly], [p[1] for p in poly]; D = math.hypot(max(xs) - min(xs), max(ys) - min(ys)); cx, cy = (max(xs) + min(xs)) / 2, (max(ys) + min(ys)) / 2; k = -D / 2
    while k < D / 2: u = (math.cos(ang), math.sin(ang)); n = (-u[1], u[0]); giz(cam, [(cx + n[0] * k - u[0] * D / 2, cy + n[1] * k - u[1] * D / 2), (cx + n[0] * k + u[0] * D / 2, cy + n[1] * k + u[1] * D / 2)], cor, w, 0.30, 3); k += passo * g.uniform(0.8, 1.2)
    a = np.asarray(cam).copy(); a[..., 3] = (a[..., 3].astype(np.float32) * np.asarray(m.filter(ImageFilter.GaussianBlur(2))) / 255).astype("uint8"); im_.alpha_composite(Image.fromarray(a, "RGBA"))
def circ(x, y, r, n=26, e=1.0): f = g.uniform(0, 6); return [(x + r * (1 + 0.05 * math.sin(3 * t + f)) * math.cos(t), y + e * r * (1 + 0.05 * math.sin(2 * t + f)) * math.sin(t)) for t in np.linspace(0, math.tau, n)]
def folha(cor="#f6f0e0"): W, H = 840, 600; a = np.ones((H, W, 3)) * np.array([int(cor[i:i + 2], 16) for i in (1, 3, 5)]) + (ruido(H, W, 3) - 0.5)[..., None] * 9 + (ruido(H, W, 90) - 0.5)[..., None] * 12; return img(a).convert("RGBA")
def boneco(q, x, y, s, cor, cab="#3a2a20", saia=False, bracos=(0.5, 0.5), boca=1, olhos=True, w=7):
    giz(q, circ(x, y - s * 0.80, s * 0.21), "#2a2420", w); giz(q, [(x, y - s * 0.58), (x, y - s * 0.20)], cor, w)
    if saia: preenche(q, [(x, y - s * 0.52), (x - s * 0.22, y - s * 0.14), (x + s * 0.22, y - s * 0.14)], cor, 8, 7)
    for k, b in ((-1, bracos[0]), (1, bracos[1])): giz(q, [(x, y - s * 0.48), (x + k * s * 0.30, y - s * (0.48 + (b - 0.5) * 0.6))], cor, w); giz(q, [(x, y - s * 0.18), (x + k * s * 0.13, y)], cor, w)
    if olhos: [giz(q, [(x + k * s * 0.07, y - s * 0.84), (x + k * s * 0.07 + 1, y - s * 0.83)], "#1a1614", w * 0.9, 0) for k in (-1, 1)]
    if boca: giz(q, [(x + s * 0.10 * math.cos(t), y - s * 0.78 + boca * s * 0.075 * math.sin(t)) for t in np.linspace(0.3, 2.84, 8)], "#b8322a", w * 0.7, 0.1)
    if cab: [giz(q, [(x + s * 0.20 * math.cos(t), y - s * 0.82 - s * 0.19 * math.sin(t)), (x + s * 0.27 * math.cos(t), y - s * 0.80 - s * 0.27 * math.sin(t))], cab, w * 0.8) for t in np.linspace(0.1, 3.04, 9)]
def texto(q, x, y, t, tam=44, cor=(40, 36, 60)): ImageDraw.Draw(q).text((x, y), t, font=fo("Caveat.ttf", tam), fill=cor + (235,))
def chao(q, y=520, cor="#4f8f42"): preenche(q, [(0, y), (840, y - 14), (840, 600), (0, 600)], cor, 12, 11, 0.06)
def sol(q, x=740, y=90, cara=False): preenche(q, circ(x, y, 52), "#f0c030", 10, 8); [giz(q, [(x + 66 * math.cos(t), y + 66 * math.sin(t)), (x + 100 * math.cos(t), y + 100 * math.sin(t))], "#f0b020", 9) for t in np.linspace(0, math.tau, 11)[:-1]]; (giz(q, [(x - 18, y - 10), (x - 17, y - 8)], "#5a3a10", 8, 0), giz(q, [(x + 18, y - 10), (x + 17, y - 8)], "#5a3a10", 8, 0), giz(q, [(x + 24 * math.cos(t), y + 6 + 18 * math.sin(t)) for t in np.linspace(0.3, 2.84, 9)], "#5a3a10", 6, 0)) if cara else None
D = []
q = folha(); chao(q); sol(q, cara=True); [boneco(q, 150 + i * 120, 520, s, c, saia=i % 2 == 0) for i, (s, c) in enumerate(((150, "#d8483c"), (170, "#3f6fc0"), (130, "#5aa469"), (190, "#8a5ea8")))]; texto(q, 40, 24, "a sala 3"); D.append(q)
q = folha("#eef2f6"); chao(q); boneco(q, 230, 520, 120, "#d8483c", saia=True); boneco(q, 330, 520, 130, "#3f6fc0"); x = 610; giz(q, circ(x, 120, 38), "#8a8a92", 7); giz(q, [(x, 158), (x, 380)], "#8a8a92", 9); [giz(q, [(x, 200), (x + k * 60, 330), (x + k * 66, 470)], "#8a8a92", 8) for k in (-1, 1)]; [giz(q, [(x, 380), (x + k * 40, 525)], "#8a8a92", 8) for k in (-1, 1)]; [giz(q, [(x + k * 13, 112), (x + k * 13 + 1, 114)], "#1a1614", 12, 0) for k in (-1, 1)]; texto(q, 40, 24, "o moço que imita a voz"); D.append(q)
q = folha(); chao(q); sol(q, 120, 100); preenche(q, circ(470, 110, 74, 26, 0.55), "#2a2a34", 10, 7); giz(q, circ(470, 110, 80, 26, 0.55), "#6a4a34", 9); [giz(q, [(420 + k * 100, 520), (420 + k * 100, 160)], "#b8863a", 9) for k in (0, 1)]; [giz(q, [(420, 500 - i * 42), (520, 500 - i * 42)], "#b8863a", 8) for i in range(8)]; texto(q, 556, 170, "a portinha do céu", 42); D.append(q)
q = folha("#f8ecd8"); chao(q); preenche(q, [(300, 300), (560, 300), (560, 520), (300, 520)], "#e88a48", 11, 9); preenche(q, [(270, 300), (430, 190), (590, 300)], "#b8483a", 11, 9); giz(q, [(410, 520), (410, 420), (460, 420), (460, 520)], "#4a3020", 9); [giz(q, [(x, 340), (x + 50, 340), (x + 50, 390), (x, 390), (x, 340)], "#3f6fc0", 8) for x in (322, 488)]; boneco(q, 180, 520, 130, "#5aa469", saia=True); boneco(q, 680, 520, 160, "#8a5ea8", saia=True); texto(q, 40, 24, "a minha mãe vem me buscar"); D.append(q)
q = folha("#eaf0f4"); preenche(q, [(180, 330), (660, 330), (620, 470), (220, 470)], "#d8483c", 12, 9); giz(q, circ(420, 390, 60), "#f4ecdc", 12, 0.1); [giz(q, [(420 + 44 * math.cos(t), 390 + 44 * math.sin(t)), (421 + 44 * math.cos(t), 391 + 44 * math.sin(t))], "#2a2420", 13, 0) for t in np.linspace(0, math.tau, 11)[:-1]]; giz(q, [(170, 300), (200, 250), (300, 236), (540, 236), (640, 250), (670, 300)], "#d8483c", 26, 0.05); texto(q, 90, 60, "ele liga e fica respirando", 52); D.append(q)
q = folha(); chao(q, 500, "#3f7fc0"); sol(q); [giz(q, [(60 + i * 100 + 40 * math.sin(k), 520 + k * 9) for k in range(6)], "#f4f4f0", 6) for i in range(8)]; boneco(q, 420, 430, 150, "#d8a838", saia=True); preenche(q, [(280, 430), (560, 430), (520, 500), (320, 500)], "#8a5a34", 11, 9); texto(q, 40, 24, "eu no barco do tio nó", 46); D.append(q)
for i, q in enumerate(D): q.convert("RGB").save(UI + "pat_desenho_%d.jpg" % (i + 1), quality=90)

# ---------------------------------------------------------------- árvores de compensado (frente pintada; o verso é a mesma silhueta)
for n in (1, 2, 3):
    W, H = 768, 1024; q = Image.new("RGBA", (W, H), (0, 0, 0, 0)); d = ImageDraw.Draw(q); cor = ("#5f9a4c", "#4f8a58", "#7aa84a")[n - 1]; tc = [(W * 0.44, H), (W * 0.46, H * 0.55), (W * 0.54, H * 0.55), (W * 0.57, H)]; d.polygon(tc, fill="#8a6644")
    C = [(0.50, 0.30, 0.27), (0.30, 0.38, 0.20), (0.70, 0.38, 0.20), (0.38, 0.20, 0.18), (0.62, 0.19, 0.18), (0.50, 0.46, 0.20)] if n < 3 else [(0.5, 0.14, 0.11), (0.5, 0.26, 0.17), (0.5, 0.40, 0.23), (0.5, 0.52, 0.27)]
    for x, y, r in C: d.ellipse(((x - r) * W, y * H - r * W, (x + r) * W, y * H + r * W), fill=cor)
    m = q.split()[3]; a = np.asarray(q).astype(np.float32).copy()
    for _ in range(420): L, e = int(g.integers(30, 130)), int(g.integers(8, 20)); x, y = int(g.integers(0, W - 10)), int(g.integers(0, H - e)); a[y:y + e, x:x + L, :3] += g.normal(0, 9)
    q = Image.fromarray(np.clip(a, 0, 255).astype("uint8"), "RGBA"); d = ImageDraw.Draw(q)
    if n < 3: [d.ellipse((x - 13, y - 13, x + 13, y + 13), fill="#d8443a") for x, y in [(W * (0.5 + 0.34 * g.uniform(-1, 1) * 0.8), H * g.uniform(0.12, 0.52)) for _ in range(13)] if m.getpixel((int(min(W - 1, max(0, x))), int(y))) > 0]
    q.putalpha(m); q.save(T + "pat_arvore_%d.png" % n)

# ---------------------------------------------------------------- tapete de ruas (3,2 x 2,2 m)
W, H = 1600, 1100; im = Image.new("RGB", (W, H), "#7ab05a"); d = ImageDraw.Draw(im); rua, W_ = "#5a5c60", 110; via = [(140, 160, W - 140, 160), (140, H - 160, W - 140, H - 160), (140, 160, 140, H - 160), (W - 140, 160, W - 140, H - 160), (620, 160, 620, H - 160), (140, 560, 620, 560), (620, 480, W - 140, 480)]
for x0, y0, x1, y1 in via: d.line((x0, y0, x1, y1), fill=rua, width=W_); [d.ellipse((x - W_ / 2, y - W_ / 2, x + W_ / 2, y + W_ / 2), fill=rua) for x, y in ((x0, y0), (x1, y1))]
for x0, y0, x1, y1 in via: L = math.hypot(x1 - x0, y1 - y0); [d.line((x0 + (x1 - x0) * (k + 0.2) / (L / 60), y0 + (y1 - y0) * (k + 0.2) / (L / 60), x0 + (x1 - x0) * (k + 0.7) / (L / 60), y0 + (y1 - y0) * (k + 0.7) / (L / 60)), fill="#f0e8c8", width=6) for k in range(int(L / 60))]
for x, y, s, c in ((380, 350, 84, "#e88a48"), (380, 760, 78, "#d8c04a"), (900, 300, 70, "#c86a8a"), (1180, 320, 80, "#6fa8d0")): casa(x, y, s, c)
d.ellipse((800, 620, 1260, 860), fill="#6fb4d8"); d.rectangle((1000, 560, 1060, 930), fill="#a87a4a"); a = np.asarray(im).astype(np.float32); a += (ruido(H, W, 3) - 0.5)[..., None] * 26 + (ruido(H, W, 60) - 0.5)[..., None] * 16; img(a).save(T + "pat_tapete.jpg", quality=90)

# ---------------------------------------------------------------- janela que é pintura: noite com lua (1,4 x 1,1 m)
W, H = 840, 660; y = np.linspace(0, 1, H)[:, None, None]; a = np.ones((H, W, 3)) * (np.array([22, 34, 74.0]) * (1 - y) + np.array([66, 92, 140.0]) * y); a = a + (ruido(H, W, 40) - 0.5)[..., None] * 10
for _ in range(300): L, e = int(g.integers(30, 150)), int(g.integers(6, 14)); x, yy = int(g.integers(0, W)), int(g.integers(0, H - e)); a[yy:yy + e, x:x + L] += g.normal(0, 4)
im = img(a); d = ImageDraw.Draw(im); d.ellipse((560, 80, 690, 210), fill="#f4ecc8"); d.ellipse((600, 66, 716, 182), fill="#26386e"); [estr(g.integers(20, W - 20), g.integers(20, 360), g.uniform(5, 13), "#f0e8b8") for _ in range(26)]
for b, c in ((430, "#2a4668"), (500, "#22404a"), (570, "#1c3434")): d.polygon([(0, H)] + [(x, b + 34 * math.sin(x / 120 + b) + 16 * math.sin(x / 47)) for x in range(0, W + 20, 20)] + [(W, H)], fill=c)
im.save(T + "pat_janela.jpg", quality=90)

# ---------------------------------------------------------------- projeção do abajur (estrelas no teto)
W = 1024; im = Image.new("L", (W, W), 0); d = ImageDraw.Draw(im)
for _ in range(150):
    t, r = g.uniform(0, math.tau), W * 0.47 * math.sqrt(g.random()); x, y, q = W / 2 + r * math.cos(t), W / 2 + r * math.sin(t), g.uniform(5, 17); k0 = g.uniform(0, 1.2); d.polygon([(x + (q if k % 2 == 0 else q * 0.42) * math.sin(k * math.pi / 5 + k0), y - (q if k % 2 == 0 else q * 0.42) * math.cos(k * math.pi / 5 + k0)) for k in range(10)], fill=int(g.integers(130, 256)))
d.ellipse((610, 280, 760, 430), fill=235); d.ellipse((655, 262, 798, 405), fill=0); a = np.asarray(im.filter(ImageFilter.GaussianBlur(1.6))).astype(np.float32); a = np.dstack([a, a * 0.86, a * 0.56]) + np.array([5, 7, 14.0]); img(a).save(T + "pat_estrelas.png")

# ---------------------------------------------------------------- quadro de rotina
W, H = 900, 1100; a = np.ones((H, W, 3)) * np.array([250, 244, 226.0]) + (ruido(H, W, 60) - 0.5)[..., None] * 10; im = img(a); d = ImageDraw.Draw(im); d.rectangle((0, 0, W, 150), fill="#5a8a62"); d.text((W / 2, 74), "A NOSSA ROTINA", font=fo("LuckiestGuy.ttf" if os.path.exists(F + "LuckiestGuy.ttf") else "AlfaSlabOne.ttf", 72), fill="#f8f0dc", anchor="mm")
for i, (h, t, c) in enumerate((("8:00", "Acordar", "#e0b33a"), ("8:15", "Lavar a mão", "#4f8fc0"), ("9:00", "Pátio (não olhar pro sol)", "#5aa469"), ("11:00", "Almoço", "#d8643a"), ("12:00", "Soneca", "#8a5ea8"), ("12:01", "Soneca", "#8a5ea8"), ("12:02", "Soneca", "#8a5ea8"), ("—", "A tia vem buscar", "#c8483c"))): y = 196 + i * 108; d.rounded_rectangle((46, y, W - 46, y + 88), 22, outline=c, width=7); d.text((78, y + 44), h, font=fo("PatrickHand.ttf", 54), fill=c, anchor="lm"); d.text((250, y + 44), t, font=fo("PatrickHand.ttf", 54), fill="#3a342c", anchor="lm")
im.save(UI + "pat_rotina.jpg", quality=90)

# ---------------------------------------------------------------- mão de tinta: máscara em alta (palma em lóbulos, dedos em almofadas), 1 = tinta
def capsula(X, Y, a, b, ra, rb): a, b = np.array(a), np.array(b); d = b - a; t = np.clip(((X - a[0]) * d[0] + (Y - a[1]) * d[1]) / (d @ d), 0, 1); return np.hypot(X - a[0] - t * d[0], Y - a[1] - t * d[1]) - (ra + (rb - ra) * t)
def suave(a, b, k): h = np.clip(0.5 + 0.5 * (b - a) / k, 0, 1); return b * (1 - h) + a * h - k * h * (1 - h)
def mao(n=512, gordo=1.0, comp=1.0, lado=1, voo=0.0):
    """n px; gordo > 1 e comp < 1 = mão de bebê; lado -1 espelha; devolve (alfa 0..1, distância ao contorno)"""
    y, x = np.mgrid[0:n, 0:n]; X = (x / n - 0.5) * 1.30 * lado; Y = -(y / n - 0.56) * 1.30; D = np.hypot((X + 0.02) / 0.205, (Y + 0.02) / 0.235) * 0.21 - 0.21
    D = suave(D, np.hypot((X + 0.105) / 0.105, (Y + 0.11) / 0.135) * 0.11 - 0.11, 0.04); D = suave(D, np.hypot((X - 0.105) / 0.090, (Y + 0.10) / 0.150) * 0.10 - 0.10, 0.04)
    for (bx, by), (px, py), rr_, jun in (((-0.135, 0.17), (-0.185, 0.47), 0.050, 3), ((-0.030, 0.21), (-0.035, 0.55), 0.052, 3), ((0.075, 0.19), (0.105, 0.49), 0.049, 3), ((0.165, 0.12), (0.235, 0.355), 0.042, 3), ((-0.165, -0.06), (-0.365, 0.135), 0.054, 2)):
        a, b = np.array([bx, by]), np.array([px, py]); b = a + (b - a) * comp + g.normal(0, 0.010, 2); q = 9.0
        for k in range(jun): t0, t1 = (k + 0.10) / jun, (k + 0.90) / jun; q = np.minimum(q, capsula(X, Y, a + (b - a) * t0, a + (b - a) * t1, rr_ * gordo * (1.0 - 0.05 * k), rr_ * gordo * (0.97 - 0.06 * k)))
        D = np.minimum(D, q) if comp > 0.9 else suave(D, q, 0.02)
    D = D + (ruido(n, n, 9) - 0.5) * 0.020 + (ruido(n, n, 26) - 0.5) * 0.016; a = np.clip(-D / 0.010 + 0.5, 0, 1); falha = ruido(n, n, 5) * 0.55 + ruido(n, n, 17) * 0.45; vazio = np.clip((falha - 0.62 + np.exp(-((X + 0.01) ** 2 + (Y - 0.01) ** 2) / 0.006) * 0.15) / 0.08, 0, 1) * (D < -0.012); return a * (1 - 0.92 * vazio), D
def carimba(base, M, cor, cx, cy, tam, ang, forca=0.93):
    """base float HxWx3; M = (alfa, dist); tam em px"""
    a, D = M; rim = np.exp(-((D + 0.010) / 0.008) ** 2); A = Image.fromarray((a * 255).astype("uint8")).resize((tam, tam), 1).rotate(ang, 3); Q = Image.fromarray((rim * 255).astype("uint8")).resize((tam, tam), 1).rotate(ang, 3); x0, y0 = int(cx - tam / 2), int(cy - tam / 2); H_, W_ = base.shape[:2]; xa, ya, xb, yb = max(0, x0), max(0, y0), min(W_, x0 + tam), min(H_, y0 + tam)
    if xb <= xa or yb <= ya: return
    al = np.asarray(A).astype(np.float32)[ya - y0:yb - y0, xa - x0:xb - x0, None] / 255 * forca; ri = np.asarray(Q).astype(np.float32)[ya - y0:yb - y0, xa - x0:xb - x0, None] / 255; c = np.array(cor, np.float32) * (1 - 0.22 * ri); base[ya:yb, xa:xb] = base[ya:yb, xa:xb] * (1 - al) + c * al
hx = lambda h: tuple(int(h[i:i + 2], 16) for i in (1, 3, 5))

# ---------------------------------------------------------------- mural das mãos (9 x 3,6 m): a copa da árvore é feita de mão
W, H = 4096, 1638; ppm = W / 9.0; a = np.ones((H, W, 3), np.float32) * np.array([236, 226, 200.0], np.float32) + (ruido(H, W, 220) - 0.5)[..., None] * 14; im = img(a); d = ImageDraw.Draw(im)
for b, c in ((1130, "#c8d8b4"), (1230, "#a8c48c"), (1340, "#86ac66")): d.polygon([(0, H)] + [(x, b + 46 * math.sin(x / 520 + b) + 18 * math.sin(x / 190 + b)) for x in range(0, W + 16, 16)] + [(W, H)], fill=c)
tr_ = [(1930, H), (1968, 1380), (1984, 1120), (1960, 900), (1880, 760), (1700, 600), (1752, 566), (1930, 700), (2010, 780), (2040, 520), (2086, 520), (2100, 790), (2200, 690), (2390, 560), (2432, 604), (2230, 780), (2136, 910), (2120, 1120), (2150, 1380), (2210, H)]; d.polygon(tr_, fill="#7a5436")
for _ in range(260): x = g.uniform(1960, 2140); y = g.uniform(700, H); d.line((x, y, x + g.normal(0, 6), y + g.uniform(40, 150)), fill=[(104, 72, 46), (138, 98, 64), (92, 62, 40)][int(g.integers(0, 3))], width=int(g.integers(3, 9)))
base = np.asarray(im).astype(np.float32).copy(); MS = [mao(256, *q) for q in ((1.0, 1.0, 1), (1.0, 1.0, -1), (1.14, 0.80, 1), (1.14, 0.80, -1), (1.05, 0.92, 1), (1.05, 0.92, -1))]; CO = [hx(h) for h in ("#5a9a48", "#7ab24e", "#3f7f4a", "#a8c04a", "#e0b83a", "#4f8f5a", "#d88a3a", "#c8543c")]; PE = np.array([24, 22, 20, 14, 8, 8, 3, 1.0]); PE /= PE.sum(); L = []
while len(L) < 760:
    x, y = g.uniform(-1, 1), g.uniform(-1, 1)
    if any((x - a_) ** 2 + ((y - b_) * 1.15) ** 2 < q * q for a_, b_, q in ((0, 0, 0.60), (-0.46, 0.18, 0.42), (0.48, 0.16, 0.42), (-0.24, -0.34, 0.40), (0.26, -0.36, 0.38), (-0.74, 0.30, 0.22), (0.78, 0.28, 0.22))): L.append((2050 + x * 1500, 520 + y * 560, x, y))
L.sort(key=lambda q: -math.hypot(q[2], q[3]) + g.uniform(0, 0.5))
for x, y, u, v in L: carimba(base, MS[int(g.integers(0, 6))], np.array(CO[int(g.choice(8, p=PE))]) * g.uniform(0.86, 1.10), x, y, int(g.uniform(0.125, 0.185) * ppm * 1.3), math.degrees(math.atan2(-v, u)) - 90 + g.normal(0, 34))
for _ in range(70): x, y = g.uniform(60, W - 60), g.uniform(1400, H - 40); c = hx(("#e8584a", "#f0c040", "#f4f0e0", "#c878b8")[int(g.integers(0, 4))]); im = None; [base.__setitem__((slice(int(y + 11 * math.sin(k * 1.257)) - 6, int(y + 11 * math.sin(k * 1.257)) + 7), slice(int(x + 11 * math.cos(k * 1.257)) - 6, int(x + 11 * math.cos(k * 1.257)) + 7)), c) for k in range(5) if 20 < x < W - 20]
base += (ruido(H, W, 4) - 0.5)[..., None] * 8; img(base).save(T + "pat_maos.jpg", quality=91)

# ---------------------------------------------------------------- a fila: 001 a 014, uma mão de cada (4,8 x 0,40 m, com alfa), e o contorno a lápis da 015
W, H = 4320, 480; cel = 288; base = np.zeros((H, W, 3), np.float32); alfa = np.zeros((H, W), np.float32); cores = ("#c8483c", "#e0b33a", "#4f8fc0", "#5aa469", "#8a5ea8", "#e08a3a", "#3f9a9a"); idade = [6, 9, 4, 12, 7, 10, 3, 13, 1, 8, 11, 5, 14, 2]
for i in range(14):
    k = (idade[i] - 1) / 13; M = mao(512, 1.20 - 0.20 * k, 0.74 + 0.26 * k, 1 if i % 2 else -1); t = int(cel * (0.62 + 0.46 * k)); ang = g.normal(0, 7); cx, cy = cel * (i + 0.5), 236 - 10 * k; q = np.zeros((H, W, 3), np.float32); carimba(base, M, hx(cores[i % 7]), cx, cy, t, ang, 1.0); z = np.zeros((H, W, 3), np.float32); carimba(z, (M[0], M[1] * 0 + 9), (255, 255, 255), cx, cy, t, ang, 1.0); alfa = np.maximum(alfa, z[..., 0])
M = mao(512, 0.96, 1.04, 1); t = int(cel * 1.42); c = np.abs(M[1] + 0.004); lin = np.clip(1.6 - c / 0.0085, 0, 1) * (0.62 + 0.38 * (ruido(512, 512, 7) > 0.36)); z = np.zeros((H, W, 3), np.float32); carimba(z, (lin, M[1] * 0 + 9), (255, 255, 255), cel * 14.42, 214, t, -4, 1.0); m = z[..., 0] > alfa; base[m] = (34, 32, 40); alfa = np.maximum(alfa, z[..., 0])
im = Image.fromarray(np.dstack([np.clip(base, 0, 255), np.clip(alfa, 0, 255)]).astype("uint8"), "RGBA"); d = ImageDraw.Draw(im); [d.text((cel * (i + 0.5), 436), "%03d" % (i + 1), font=fo("PatrickHand.ttf", 62), fill=(58, 48, 40, 235), anchor="mm") for i in range(14)]; d.text((cel * 14.42, 436), "015", font=fo("Caveat.ttf", 78), fill=(34, 32, 40, 245), anchor="mm"); im.save(T + "pat_fila.png")
fundo = Image.new("RGB", (W, H), "#ece2c8"); fundo.paste(im, (0, 0), im); v = Image.new("RGB", (1800, 760), "#ece2c8"); v.paste(fundo.crop((cel * 6, 0, cel * 10, H)).resize((880, int(880 * H / (cel * 4)))), (0, 200)); v.paste(fundo.crop((cel * 11, 0, W, H)).resize((880, int(880 * H / (cel * 4)))), (900, 200)); v.save(UI + "pat_fila_perto.jpg", quality=91)

# ---------------------------------------------------------------- paredes do pátio (60 x 16 m): o campo que continua o céu do teto
W, H = 4096, 1092; y = np.linspace(0, 1, H)[:, None, None]; t = np.clip((y - 0.25) / 0.45, 0, 1); a = np.ones((H, W, 3), np.float32) * (np.array([98, 160, 208.0]) * (1 - t) + np.array([196, 222, 226.0]) * t); a += (ruido(H, W, 500) - 0.5)[..., None] * 16
for _ in range(900): L, e = int(g.integers(80, 420)), int(g.integers(10, 26)); x, q = int(g.integers(-60, W)), int(g.integers(0, H - e)); a[q:q + e, max(0, x):max(0, x + L)] += g.choice([-1, 1]) * g.uniform(1.5, 5)
im = img(a); nv = Image.new("L", (W, H), 0); d = ImageDraw.Draw(nv)
for i in range(13):
    cx, cy, s = (i + g.uniform(0.2, 0.8)) * W / 13, g.uniform(150, 470), g.uniform(26, 62); [d.ellipse((cx + k - q * 1.25, cy + b - q * 0.62, cx + k + q * 1.25, cy + b + q * 0.5), fill=255) for k, b, q in [(g.normal(0, s * 1.5), g.normal(0, s * 0.20), s * g.uniform(0.4, 0.9)) for _ in range(13)]]
im.paste(Image.new("RGB", (W, H), "#f4f4ee"), (0, 0), nv.filter(ImageFilter.GaussianBlur(3))); d = ImageDraw.Draw(im)
def morro(b, amp, c, f, n=2): P = [(x, b + amp * math.sin(x * math.tau * n / W + f) + amp * 0.4 * math.sin(x * math.tau * (n * 3 + 1) / W + f * 2)) for x in range(0, W + 16, 16)]; d.polygon([(0, H)] + P + [(W, H)], fill=c); return lambda x: b + amp * math.sin(x * math.tau * n / W + f) + amp * 0.4 * math.sin(x * math.tau * (n * 3 + 1) / W + f * 2)
def copa(x, y, s, c): [d.ellipse((x + a_ * s - q * s, y - b_ * s - q * s, x + a_ * s + q * s, y - b_ * s + q * s), fill=c) for a_, b_, q in ((0, 1.5, 0.62), (-0.45, 1.2, 0.46), (0.45, 1.2, 0.46), (0, 1.0, 0.5))]
def arv(x, y, s, c, tipo=0): d.rectangle((x - s * 0.09, y - s * 0.95, x + s * 0.09, y + s * 0.05), fill="#7a5a3c"); copa(x, y, s, c) if tipo == 0 else [d.polygon([(x - s * q, y - s * b_), (x, y - s * (b_ + 0.95)), (x + s * q, y - s * b_)], fill=c) for b_, q in ((0.5, 0.52), (1.0, 0.42), (1.5, 0.30))]
f1 = morro(690, 46, "#9cc4b0", 0.4, 3); [arv(x, f1(x) + 6, g.uniform(16, 30), "#7fb09a", 1) for x in g.uniform(0, W, 40)]
f2 = morro(770, 40, "#86b878", 2.1, 2); [arv(x, f2(x) + 8, g.uniform(26, 46), g.choice(["#5f9a5c", "#6fa85c", "#4f8a58"]), int(g.integers(0, 2))) for x in g.uniform(0, W, 30)]
for x, c in ((520, "#e88a48"), (1720, "#f0e4c8"), (2660, "#d8a0a8"), (3560, "#f0e4c8")): q = f2(x); casa(x, q - 18, 34, c); d.rectangle((x + 12, q - 26, x + 24, q - 12), fill="#5a86a8")
f3 = morro(880, 34, "#6fa84e", 4.0, 2)
st_ = [(x, f3(x) + 40 + 22 * math.sin(x / 210)) for x in range(-20, W + 40, 20)]; d.line(st_, fill="#e0cc98", width=30, joint="curve")
[arv(x, f3(x) + 20, g.uniform(60, 92), g.choice(["#4f8f42", "#5f9f48", "#3f7f48"]), 0) for x in (230, 860, 1320, 2160, 2980, 3300, 3880)]
for x in range(0, W, 26): q = f3(x) + 104; d.rectangle((x, q - 46, x + 12, q + 26), fill="#f2ecdc"); d.polygon([(x, q - 46), (x + 6, q - 56), (x + 12, q - 46)], fill="#f2ecdc")
d.line([(x, f3(x) + 82) for x in range(0, W + 20, 20)], fill="#f2ecdc", width=8); d.line([(x, f3(x) + 114) for x in range(0, W + 20, 20)], fill="#f2ecdc", width=8); d.polygon([(0, H)] + [(x, f3(x) + 128 + 6 * math.sin(x / 31)) for x in range(0, W + 10, 10)] + [(W, H)], fill="#5a9a44")
for _ in range(900): x, q = g.uniform(0, W), g.uniform(990, H - 14); c = ("#e8584a", "#f4d048", "#f8f4e8", "#e08ac0", "#f0a040")[int(g.integers(0, 5))]; r_ = g.uniform(3, 6.5); [d.ellipse((x + r_ * math.cos(k * 1.257) - r_ * 0.7, q + r_ * math.sin(k * 1.257) - r_ * 0.7, x + r_ * math.cos(k * 1.257) + r_ * 0.7, q + r_ * math.sin(k * 1.257) + r_ * 0.7), fill=c) for k in range(5)]; d.ellipse((x - 2, q - 2, x + 2, q + 2), fill="#7a5a20")
[d.arc((x + k - 13, q - 9, x + k + 13, q + 9), 200, 340, fill="#3a4a58", width=4) for x, q in zip(g.uniform(0, W, 22), g.uniform(230, 560, 22)) for k in (-12, 12)]
for x, q, c in ((1120, 330, ("#d8483c", "#f4e8cc")), (3060, 400, ("#3f7fc0", "#f0c84a"))): [d.pieslice((x - 62, q - 74, x + 62, q + 60), 180 + k * 30, 210 + k * 30, fill=c[k % 2]) for k in range(6)]; d.polygon([(x - 62, q - 7), (x + 62, q - 7), (x + 14, q + 66), (x - 14, q + 66)], fill=c[0]); d.rectangle((x - 13, q + 78, x + 13, q + 98), fill="#8a5a34"); [d.line((x + k * 12, q + 64, x + k * 12, q + 80), fill="#5a4030", width=2) for k in (-1, 1)]
a = np.asarray(im).astype(np.float32).copy(); gasto = ruido(H, W, 60) * 0.6 + ruido(H, W, 14) * 0.4; m = np.clip((gasto - 0.80 + 0.10 * np.clip((y[..., 0] - 0.90) / 0.1, 0, 1)) / 0.02, 0, 1)[..., None]; a = a * (1 - m) + np.array([214, 206, 186.0]) * m
for _ in range(60): x, L, w_ = int(g.integers(8, W - 24)), int(g.integers(120, 620)), int(g.integers(3, 14)); a[:L, x:x + w_] *= (1 - 0.10 * np.linspace(1, 0, L))[:, None, None]
img(a + (ruido(H, W, 3) - 0.5)[..., None] * 5).save(T + "pat_mural.jpg", quality=92)

# ---------------------------------------------------------------- rede do brinquedão (0,6 m por repetição, malha de losango)
W = 512; im = Image.new("L", (W * 2, W * 2), 0); d = ImageDraw.Draw(im)
for k in range(-8, 17): d.line((k * W // 4, 0, k * W // 4 + W * 2, W * 2), fill=255, width=15); d.line((k * W // 4, 0, k * W // 4 - W * 2, W * 2), fill=255, width=15)
for i in range(0, 9):
    for j in range(0, 9): x, y = i * W // 4, j * W // 4; (d.ellipse((x - 15, y - 15, x + 15, y + 15), fill=255) if (i + j) % 2 == 0 else None)
a = np.asarray(im.resize((W, W), 1)).astype(np.float32); c = 34 + (ruido(W, W, 3) - 0.5) * 26; Image.fromarray(np.dstack([c, c * 1.02, c * 1.08, a]).astype("uint8"), "RGBA").save(T + "pat_rede.png")

# ---------------------------------------------------------------- o jardim visto pela grade do portão (foto do próprio jogo)
if os.path.exists("C:/dm-work/f02/patio_grade/k_k9_de_fora.jpg"):
    im = Image.open("C:/dm-work/f02/patio_grade/k_k9_de_fora.jpg").convert("RGB"); k = im.size[1] / 900; im.crop((int(330 * k), int(110 * k), int(1270 * k), int(843 * k))).resize((1500, 1170), Image.LANCZOS).filter(ImageFilter.GaussianBlur(2.2)).save(UI + "pat_jardim.jpg", quality=90)

# ---------------------------------------------------------------- tatame de EVA: peças de 1 m com encaixe e miolo que solta (4 x 4 m, repete) e o pedaço solto (2 x 3 m)
EV = ("#d8503e", "#e8b52e", "#3f80ba", "#5a9e58")
def tatame(nx, ny, grade, sinais, px=512, liso_=False):
    W, H = nx * px, ny * px; q = Image.new("RGB", (W, H)); d = ImageDraw.Draw(q); cor = lambda i, j: EV[grade[j % ny][i % nx]]; dente = px // 10
    for j in range(ny):
        for i in range(nx): d.rectangle((i * px, j * px, (i + 1) * px, (j + 1) * px), fill=cor(i, j))
    linhas = []
    for j in range(ny):
        for i in range(nx + 1):
            if liso_ and i in (0, nx): continue
            X = i * px; P = [(X, j * px)]
            for k in range(5):                       # rabo de andorinha: ora entra na direita, ora na esquerda
                y0 = j * px + (2 * k + 0.5) * dente; s_ = 1 if k % 2 == 0 else -1; x1 = X + s_ * dente * 0.8; P += [(X, y0 + 0.18 * dente), (x1, y0 - 0.02 * dente), (x1, y0 + 1.02 * dente), (X, y0 + 0.82 * dente)]; d.polygon([(X, y0 + 0.18 * dente), (x1, y0 - 0.02 * dente), (x1, y0 + 1.02 * dente), (X, y0 + 0.82 * dente)], fill=cor(i - 1, j) if s_ > 0 else cor(i, j))
            linhas.append(P + [(X, (j + 1) * px)])
    for j in range(ny + 1):
        for i in range(nx):
            if liso_ and j in (0, ny): continue
            Y = j * px; P = [(i * px, Y)]
            for k in range(5): x0 = i * px + (2 * k + 0.5) * dente; s_ = 1 if k % 2 == 0 else -1; y1 = Y + s_ * dente * 0.8; v = [(x0 + 0.18 * dente, Y), (x0 - 0.02 * dente, y1), (x0 + 1.02 * dente, y1), (x0 + 0.82 * dente, Y)]; P += v; d.polygon(v, fill=cor(i, j - 1) if s_ > 0 else cor(i, j))
            linhas.append(P + [((i + 1) * px, Y)])
    for P in linhas: d.line(P, fill="#2a2420", width=max(3, px // 130), joint="curve")
    f = fo("LuckiestGuy.ttf", int(px * 0.62))
    for (i, j), t in sinais.items():
        cx, cy = (i + 0.5) * px, (j + 0.5) * px; c2 = EV[(grade[j][i] + 1 + (i + j) % 3) % 4]
        if t == "*": P = [(cx + px * (0.27 if k % 2 == 0 else 0.13) * math.sin(k * math.pi / 5), cy - px * (0.27 if k % 2 == 0 else 0.13) * math.cos(k * math.pi / 5)) for k in range(11)]; d.polygon(P, fill=c2); d.line(P, fill="#2a2420", width=max(3, px // 140))
        elif t == "o": d.ellipse((cx - px * 0.22, cy - px * 0.22, cx + px * 0.22, cy + px * 0.22), fill=c2, outline="#2a2420", width=max(3, px // 140))
        else: d.text((cx, cy + px * 0.05), t, font=f, fill=c2, anchor="mm", stroke_width=max(2, px // 170), stroke_fill="#2a2420")
    a = np.asarray(q).astype(np.float32); a += (ruido(H, W, 3) - 0.5)[..., None] * 13 + (ruido(H, W, 90) - 0.5)[..., None] * 18; suj = np.clip(ruido(H, W, 40) * 0.6 + ruido(H, W, 11) * 0.4 - 0.62, 0, 1)[..., None] * 1.5; return img(a * (1 - suj * 0.45) * 0.93)
GR = [[0, 1, 2, 3], [2, 3, 0, 1], [1, 0, 3, 2], [3, 2, 1, 0]]; tatame(4, 4, GR, {(0, 0): "2", (2, 0): "*", (1, 1): "7", (3, 1): "o", (0, 2): "*", (2, 2): "4", (1, 3): "o", (3, 3): "9"}).save(T + "pat_eva.jpg", quality=91)
tatame(2, 3, [[1, 2], [3, 0], [2, 1]], {(0, 0): "0", (0, 1): "1", (0, 2): "5", (1, 0): "*", (1, 2): "o"}, 512, True).save(T + "pat_eva_solta.jpg", quality=92)
print("ok")
