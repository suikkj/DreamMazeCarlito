# -*- coding: utf-8 -*-
"""Arte do Jardim (andar 11, bloco k).  Saída: assets/fita02/tex/jar_*.jpg, ui/jar_*.jpg|png e data/fita02/rolo.json
  C:/Python312/python.exe tools/fita02/gerar_arte_jardim.py
Lê as imagens do ARG (RAM-511 e RAM-512) só para achar os pontos em relevo e os pinos; não decifra nada."""
from PIL import Image, ImageDraw, ImageFont, ImageFilter
import numpy as np, os, math, json
R = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__)))); F = R + "/assets/fonts/"; T = R + "/assets/fita02/tex/"; UI = R + "/assets/fita02/ui/"; S5 = R + "/assets/fita02/setor05/"; g = np.random.default_rng(11)
def fo(n, t): return ImageFont.truetype(F + n, t)
def ruido(h, w, e): return np.asarray(Image.fromarray((g.random((h // e + 2, w // e + 2)) * 255).astype("uint8")).resize((w, h), 3)) / 255.0
def img(a): return Image.fromarray(np.clip(a, 0, 255).astype("uint8"))
def borra(a, s):
    k = int(3 * s) + 1; w = np.exp(-0.5 * (np.arange(-k, k + 1) / s) ** 2); w /= w.sum(); a = np.asarray(a, np.float64)
    for e in (0, 1): a = np.apply_along_axis(lambda v: np.convolve(np.pad(v, k, mode="edge"), w, "valid"), e, a)
    return a
def ilhas(m):
    """componentes conexas de uma máscara: [(cx, cy, área)]"""
    m = m.copy(); out = []; H, W = m.shape
    for y, x in zip(*np.nonzero(m)):
        if not m[y, x]: continue
        fila, px = [(y, x)], []; m[y, x] = False
        while fila:
            a, b = fila.pop(); px.append((a, b))
            for da, db in ((1, 0), (-1, 0), (0, 1), (0, -1), (1, 1), (-1, -1), (1, -1), (-1, 1)):
                c, d = a + da, b + db
                if 0 <= c < H and 0 <= d < W and m[c, d]: m[c, d] = False; fila.append((c, d))
        q = np.array(px); out.append((q[:, 1].mean(), q[:, 0].mean(), len(px)))
    return out

# ---------------------------------------------------------------- 511: onde o papel sobe
im = Image.open(S5 + "511/RAM-511_livro_tatil.png").convert("L"); a = np.asarray(im).astype(np.float32); H, W = a.shape
d = borra(a, 24) - borra(a, 2.6); d = (d - d.mean()) / d.std(); pts = [(x, y) for x, y, n in ilhas(d > 4.2) if n >= 6 and 20 < x < W - 20]
pts = [p for p in pts if min(math.hypot(p[0] - q[0], p[1] - q[1]) for q in pts if q is not p) < 90]      # tira ruído solto
print("511: pontos", len(pts), "linhas y", sorted({int(round(y / 6)) * 6 for _, y in pts}))
m = np.zeros((H, W), np.float32); yy, xx = np.ogrid[:H, :W]
for x, y in pts: m = np.maximum(m, np.clip((8.2 - np.hypot(xx - x, yy - y)) / 3.0, 0, 1))
Image.fromarray((m * 255).astype("uint8")).save(UI + "jar_relevo.png")

# a página depois de esfregada (caderno)
pg = np.asarray(Image.open(S5 + "511/RAM-511_livro_tatil.png").convert("RGB")).astype(np.float32); fb = ruido(H, W, 3) * 0.6 + ruido(H, W, 9) * 0.4; k = np.clip(0.55 + 0.75 * ruido(H, W, 90), 0, 1) * np.clip((0.18 + 0.32 * fb) + m * 0.74, 0, 0.96); bd = np.clip(np.minimum.reduce([np.broadcast_to(np.arange(W)[None], (H, W)), np.broadcast_to(np.arange(W)[::-1][None], (H, W)), np.broadcast_to(np.arange(H)[:, None], (H, W)), np.broadcast_to(np.arange(H)[::-1][:, None], (H, W))]) / 46.0 - ruido(H, W, 30) * 0.8, 0, 1); k = (k * bd)[..., None]; img(pg * (1 - k) + np.array([19, 21, 38.0]) * k).save(UI + "jar_pagina_riscada.jpg", quality=92)

# ---------------------------------------------------------------- 512: pinos do rolo
im = Image.open(S5 + "512/RAM-512_caixa_cilindro.jpg").convert("RGB"); b = np.asarray(im).astype(np.float32); H, W = b.shape[:2]; x0 = 302
esc = (b.sum(2) < 250); esc[:, :x0 + 60] = False; esc[:140, 2500:] = False
pin = [(x, y) for x, y, n in ilhas(esc) if n >= 60]; print("512: pinos", len(pin))
json.dump({"_": "Pinos do rolo do RAM-512: volta 0..1 (x da folha), eixo 0..1 (y da folha).", "pinos": [[round((x - x0) / (W - x0), 4), round(y / H, 4)] for x, y in pin]}, open(R + "/data/fita02/rolo.json", "w", encoding="utf-8", newline="\n"), ensure_ascii=False)
c = b[:, x0:].copy(); liso = np.asarray(im.crop((x0, 0, W, H)).filter(ImageFilter.GaussianBlur(26))).astype(np.float32); hh, ww = c.shape[:2]; YY, XX = np.ogrid[:hh, :ww]
for x, y in pin: k = np.clip((26 - np.hypot(XX - (x - x0), YY - y)) / 8, 0, 1)[..., None]; c = c * (1 - k) + (liso + 6) * k
img(c).resize((2048, 1024), 3).save(T + "jar_rolo.jpg", quality=92)

# ---------------------------------------------------------------- céu de rolo de pintura, com emendas de placa
W = H = 4096; y = np.linspace(0, 1, H)[:, None, None]; a = np.ones((H, W, 3), np.float32) * np.array([98, 160, 208.0], np.float32); a += (ruido(H, W, 900) - 0.5)[..., None] * np.array([26, 20, 12.0])
for _ in range(1500): L, e = int(g.integers(120, 520)), int(g.integers(16, 34)); x, yy_ = int(g.integers(-100, W)), int(g.integers(0, H - e)); a[yy_:yy_ + e, max(0, x):max(0, x + L)] += g.choice([-1, 1]) * g.uniform(2, 7)
a += (ruido(H, W, 3) - 0.5)[..., None] * 5; im = img(a); nv = Image.new("L", (W, H), 0); d = ImageDraw.Draw(nv)
for i in range(44):
    cx, cy, s = g.integers(0, W), g.integers(0, H), g.uniform(46, 120)
    for k in range(13): x, q = cx + g.normal(0, s * 1.7), s * g.uniform(0.35, 0.85); yy_ = cy + g.normal(0, s * 0.26); d.ellipse((x - q * 1.45, yy_ - q * 0.6, x + q * 1.45, yy_ + q * 0.5), fill=int(g.integers(140, 230)))
nv = nv.filter(ImageFilter.GaussianBlur(5)); im.paste(Image.new("RGB", (W, H), "#eef0ea"), (0, 0), nv); d = ImageDraw.Draw(im)
for k in range(0, W, 128): cor = (86, 140, 180); d.line((k, 0, k, H), fill=cor, width=1); d.line((0, k, W, k), fill=cor, width=1)
RC = []
def racha(d, x, y, a, L, w, cor, tronco=False):
    if tronco: RC.append([[round(float(x) / 4096, 4), round(float(y) / 4096, 4)]])
    while L > 0 and w > 0.6: (RC[-1].append([round(float(x) / 4096, 4), round(float(y) / 4096, 4)]) if tronco else None); n = g.uniform(14, 44); a += g.normal(0, 0.42); X, Y = x + n * math.cos(a), y + n * math.sin(a); d.line((x, y, X, Y), fill=cor, width=max(1, int(w))); x, y = X, Y; L -= n; w *= 0.965; (racha(d, x, y, a + g.choice([-1, 1]) * g.uniform(0.5, 1.1), L * 0.45, w * 0.6, cor) if g.random() < 0.16 else None)
for i in range(15): racha(d, g.integers(300, W - 300), g.integers(300, H - 300), g.uniform(0, math.tau), g.uniform(260, 820), g.uniform(4, 8), (38, 52, 44), True)
im.save(T + "jar_ceu.jpg", quality=90); json.dump({"_": "Rachas do céu do Jardim, em UV da textura jar_ceu.jpg.", "rachas": RC}, open(R + "/data/fita02/jar_rachas.json", "w", encoding="utf-8", newline="\n"))

# ---------------------------------------------------------------- mural do muro: morros, cerca e árvores de trincha (96 m x 12 m)
W, H = 6144, 768; y = np.linspace(0, 1, H)[:, None, None]; a = np.ones((H, W, 3), np.float32) * (np.array([98, 160, 208.0]) * (1 - y) + np.array([206, 222, 220.0]) * y); a = a.astype(np.float32); a += (ruido(H, W, 40) - 0.5)[..., None] * 9; x = np.arange(W) / W * math.tau; Yp = np.arange(H)[:, None]
def onda(b, am, fs): return b + sum(am / (i + 1) * np.sin(x * f + p) for i, (f, p) in enumerate(fs))
for base, am, fs, c0, c1 in ((430, 46, ((3, 0.4), (7, 1.9), (13, 0.2)), (150, 186, 176), (168, 196, 168)), (510, 44, ((2, 2.0), (5, 0.6), (11, 3.0)), (126, 166, 112), (150, 180, 104)), (610, 34, ((3, 1.0), (8, 2.2), (17, 0.4)), (98, 146, 70), (124, 164, 72))):
    t = onda(base, am, fs)[None, :]; k = np.clip((Yp - t) / 3, 0, 1)[..., None]; cor = np.array(c0) * (1 - np.clip((Yp - t) / 170, 0, 1))[..., None] + np.array(c1) * np.clip((Yp - t) / 170, 0, 1)[..., None]; a = a * (1 - k) + (cor + (ruido(H, W, 22) - 0.5)[..., None] * 26) * k
im = img(a); d = ImageDraw.Draw(im); t1, t2 = onda(510, 44, ((2, 2.0), (5, 0.6), (11, 3.0))), onda(610, 34, ((3, 1.0), (8, 2.2), (17, 0.4)))
for tt, n, s0, s1, cores in ((t1, 130, 14, 26, ("#6f9a68", "#7ea56a", "#5f8c62")), (t2, 74, 34, 62, ("#4f7f3e", "#5f8f42", "#457438"))):
    for i in range(n):
        x_ = int(g.integers(0, W)); s = g.uniform(s0, s1); by = tt[x_] + 6; d.rectangle((x_ - s * 0.08, by - s * 0.9, x_ + s * 0.08, by), fill="#6a5238"); cor = cores[i % 3]
        for k in range(9): px, py, q = x_ + g.normal(0, s * 0.34), by - s * 1.35 + g.normal(0, s * 0.30), s * g.uniform(0.28, 0.5); d.ellipse((px - q, py - q * 0.85, px + q, py + q * 0.85), fill=cor)
for i in range(0, W, 48): yb = t2[min(W - 1, i)] + 74; d.rectangle((i, yb - 62, i + 13, yb + 40), fill="#e8e2d0"); d.polygon([(i, yb - 62), (i + 6.5, yb - 74), (i + 13, yb - 62)], fill="#e8e2d0")
for off in (-40, 6): d.line([(i, t2[i] + 74 + off) for i in range(0, W, 24)], fill="#e8e2d0", width=9)
for i in range(1500): x_ = int(g.integers(0, W)); y_ = t2[x_] + g.uniform(20, 150); q = g.uniform(2, 5); d.ellipse((x_ - q, y_ - q, x_ + q, y_ + q), fill=("#e87a94", "#f0c84a", "#f4efe0", "#8a7ac8")[i % 4])
a = np.asarray(im).astype(np.float32)
for _ in range(900): L, e = int(g.integers(90, 420)), int(g.integers(10, 24)); x_, y_ = int(g.integers(0, W)), int(g.integers(0, H - e)); a[y_:y_ + e, x_:x_ + L] += g.normal(0, 4.5)
a += (ruido(H, W, 3) - 0.5)[..., None] * 6; img(a).save(T + "jar_mural.jpg", quality=90)

# ---------------------------------------------------------------- racha no muro: fenda fina, placas de reboco caído com tijolo (4,2 x 8,4 m)
W, H = 1024, 2048; fen = Image.new("L", (W, H), 0); d = ImageDraw.Draw(fen); nos = []
def fenda(x, y, a, L, w, prof=0):
    a0 = a
    while L > 0:
        n = g.uniform(9, 30); a = a * 0.80 + a0 * 0.20 + g.normal(0, 0.52); X, Y = x + n * math.sin(a), y - n * math.cos(a); d.line((x, y, X, Y), fill=255, width=max(1, int(w * g.uniform(0.5, 1.4)))); d.ellipse((X - w * 0.4, Y - w * 0.4, X + w * 0.4, Y + w * 0.4), fill=255)
        if prof == 0: nos.append((X, Y))
        if prof < 3 and g.random() < (0.13, 0.10, 0.06)[prof]: fenda(X, Y, a0 + g.choice([-1, 1]) * g.uniform(0.5, 1.2), L * g.uniform(0.15, 0.40), w * g.uniform(0.30, 0.55), prof + 1)
        x, y = X, Y; L -= n; w = max(1.4, w * (0.985 if prof == 0 else 0.95))
fenda(512, 2046, 0.03, 1750, 17); buraco = np.zeros((H, W), np.float32); yy, xx = np.mgrid[:H, :W]
rz = (ruido(H, W, 64) - 0.5) * 1.1 + (ruido(H, W, 22) - 0.5) * 0.55 + (ruido(H, W, 8) - 0.5) * 0.25
for k, (rx, ry) in ((4, (170, 120)), (24, (120, 170)), (45, (92, 110)), (66, (60, 84))): cx, cy = nos[min(k, len(nos) - 1)]; buraco = np.maximum(buraco, 1.0 - np.hypot((xx - cx) / rx, (yy - cy) / ry) + rz * 0.75)
mb = buraco > 0.32; borda = (buraco > 0.27) & ~mb; q = Image.new("RGB", (W, H), "#6a6056"); t = ImageDraw.Draw(q)
for l, y0 in enumerate(range(0, H, 46)):
    for x0_ in range(-120, W, 122): c = int(g.integers(-20, 20)); t.rectangle((x0_ + (61 if l % 2 else 0), y0, x0_ + (61 if l % 2 else 0) + 113, y0 + 38), fill=(134 + c, 78 + c // 2, 60 + c // 2))
a = np.asarray(q).astype(np.float32) + (ruido(H, W, 4) - 0.5)[..., None] * 46 + (ruido(H, W, 30) - 0.5)[..., None] * 40; prof_ = np.clip((buraco - 0.32) / 0.10, 0, 1)[..., None]; luz_ = np.clip((np.roll(buraco, 9, 0) - 0.32) / 0.06, 0, 1)[..., None]; a = a * (0.42 + 0.58 * prof_) * (0.55 + 0.45 * luz_)
f_ = np.asarray(fen).astype(np.float32) / 255; a = np.where(borda[..., None], np.array([222, 216, 200.0]) + (ruido(H, W, 5) - 0.5)[..., None] * 36, a); a = np.where((f_ > 0.4)[..., None], np.array([14, 15, 13.0]), a)
halo = (np.asarray(fen.filter(ImageFilter.MaxFilter(5))).astype(np.float32) / 255 > 0.4) & (f_ <= 0.4) & ~mb & ~borda; a = np.where(halo[..., None], np.array([196, 204, 196.0]), a); alfa = (mb | borda | (f_ > 0.4) | halo).astype(np.float32) * 255; Image.fromarray(np.dstack([np.clip(a, 0, 255), alfa]).astype("uint8"), "RGBA").save(T + "jar_racha.png")

# ---------------------------------------------------------------- o pátio visto pela grade do portão (foto do próprio jogo)
if os.path.exists("C:/dm-work/f02/patio_grade/a_a3_do_portao.jpg"):
    im = Image.open("C:/dm-work/f02/patio_grade/a_a3_do_portao.jpg").convert("RGB"); k = im.size[1] / 900; im.crop((int(425 * k), int(144 * k), int(1175 * k), int(722 * k))).resize((1500, 1156), Image.LANCZOS).filter(ImageFilter.GaussianBlur(1.6)).save(UI + "jar_patio.jpg", quality=90)

# ---------------------------------------------------------------- exsicatas: planta seca, colada com fita
def exsicata(n, folha, flor, tinta):
    W, H = 620, 860; im = img(np.ones((H, W, 3)) * np.array([236, 226, 200.0]) + (ruido(H, W, 50) - 0.5)[..., None] * 16 + (ruido(H, W, 3) - 0.5)[..., None] * 7); d = ImageDraw.Draw(im); d.rectangle((14, 14, W - 14, H - 14), outline="#9a8a66", width=2)
    def f_(x, y, a, L, w, cor):
        P = [(x + L * t * math.cos(a) - s * w * math.sin(math.pi * t) ** 0.8 * math.sin(a), y + L * t * math.sin(a) + s * w * math.sin(math.pi * t) ** 0.8 * math.cos(a)) for s, r in ((1, np.linspace(0, 1, 14)), (-1, np.linspace(1, 0, 14))) for t in r]; d.polygon(P, fill=cor); d.line((x, y, x + L * math.cos(a), y + L * math.sin(a)), fill="#5a4a30", width=2)
    for h in range(3 if folha != "larga" else 1):
        x, y, a = 310 + (h - 1) * 40 * (folha != "larga"), 690, -math.pi / 2 + (h - 1) * 0.20; P = [(x, y)]
        for k in range(24): a += g.normal(0, 0.035); x += 21 * math.cos(a); y += 21 * math.sin(a); P.append((x, y))
        d.line(P, fill="#6a5834", width=6)
        for k in range(2, 23, 2 if folha != "larga" else 4):
            for s in (-1, 1): L, w = dict(fina=(120, 6), oval=(74, 20), dente=(54, 14), larga=(190, 44))[folha]; e = 1 - 0.55 * k / 24; f_(P[k][0], P[k][1], a + s * g.uniform(0.7, 1.05), L * e, w * e, ("#7d7a46", "#8a8450", "#6f6c3c")[int(g.integers(0, 3))])
        X, Y = P[-1]
        for r_, q in ((58, 8), (40, 7)):
            for k in range(q): f_(X, Y, k * math.tau / q + r_, r_, r_ * 0.24, tinta)
        d.ellipse((X - 13, Y - 13, X + 13, Y + 13), fill=flor)
    for x, y, a in ((250, 560, 12), (300, 400, -8), (270, 250, 10)): q = Image.new("RGBA", (150, 26), (228, 214, 170, 190)).rotate(a, expand=True); im.paste(q, (x, y), q)
    d.rectangle((330, 742, 592, 836), fill="#f4ecd6", outline="#9a8a66"); d.text((344, 750), "HERBÁRIO", font=fo("SpecialElite-Regular.ttf", 22), fill="#4a3c24"); d.text((344, 776), "folha %02d · seca, não morta" % n, font=fo("Caveat.ttf", 26), fill="#4a3c24"); d.text((344, 804), "Refúgio —", font=fo("Caveat.ttf", 26), fill="#4a3c24"); im.save(UI + "jar_exsicata_%d.jpg" % n, quality=90)
for i, q in enumerate((("fina", "#b8862c", "#c8a040"), ("oval", "#6a4a2a", "#9a5a5a"), ("dente", "#c8b060", "#a8486a"), ("larga", "#8a3a5a", "#c8b8b0"), ("oval", "#c8a040", "#8a7aa0"), ("fina", "#6a4a2a", "#c87a50"))): exsicata(i + 1, *q)

# ---------------------------------------------------------------- ficha no bolso do uniforme
W, H = 900, 1160; im = img(np.ones((H, W, 3)) * np.array([240, 226, 222.0]) + (ruido(H, W, 60) - 0.5)[..., None] * 12 + (ruido(H, W, 3) - 0.5)[..., None] * 6); d = ImageDraw.Draw(im); d.rectangle((34, 34, W - 34, H - 34), outline="#8a4a5a", width=4); d.rectangle((34, 34, W - 34, 150), fill="#8a4a5a"); d.text((W / 2, 92), "FICHA DE FUNÇÃO", font=fo("Oswald.ttf", 66), fill="#f4e8e2", anchor="mm"); f = fo("SpecialElite-Regular.ttf", 36); k_ = "#2c2226"
for i, (a_, b_) in enumerate((("FUNÇÃO", "Bailarina"), ("LOTAÇÃO", "Jardim"), ("TURNO", "enquanto houver música"), ("CORDA", "nas costas; não alcança sozinha"), ("TITULAR", None), ("SUBSTITUTA", "O. Narciso"))):
    y = 206 + i * 104; d.text((76, y), a_, font=fo("SpecialElite-Regular.ttf", 26), fill="#8a5a66"); d.line((72, y + 82, W - 72, y + 82), fill="#c8a8a8", width=2)
    if b_: d.text((76, y + 34), b_, font=f, fill=k_)
    else:
        for q in range(5): d.line((78 + g.uniform(0, 14), y + 44 + q * 6, 470 + g.uniform(-30, 30), y + 40 + q * 7), fill="#2c2226", width=7)
d.text((76, 850), "Assinar aqui:", font=f, fill=k_); d.line((330, 890, 800, 890), fill=k_, width=3); d.text((76, 960), "A música para quando a vaga for ocupada.", font=fo("SpecialElite-Regular.ttf", 30), fill="#6a4a54"); d.text((76, 1010), "O uniforme já foi ajustado.", font=fo("SpecialElite-Regular.ttf", 30), fill="#6a4a54"); im.save(UI + "jar_ficha.jpg", quality=91); print("ok")
