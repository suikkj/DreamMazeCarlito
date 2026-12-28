# -*- coding: utf-8 -*-
"""Conjunto habitacional: painel de azulejo da portaria, papel de parede da sala, calendario so de domingos, croche, lousa da padaria,
cartas, sombra do cobogo e empena pintada.   C:/Python312/python.exe tools/fita02/gerar_arte_conjunto2.py [grupos]
Saida: assets/fita02/tex/cj_*"""
from PIL import Image, ImageDraw, ImageFont, ImageFilter
from scipy import ndimage as nd
import numpy as np, os, math, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from gerar_arte_piscinas import rgb, img, passo, ruido, fo, T, PI, TAU
SS = 2


def azulejo():
    """modulos de quarto de circulo girados ao acaso (a moda de Athos Bulcao). No meio, os giros combinam e aparece uma cigarra."""
    n, m, L = 32, 14, 128; g = np.random.default_rng(13); W, H = n * L, m * L; yy, xx = np.mgrid[0:L, 0:L] / L; cores = [np.array(rgb(c), float) for c in ("f2eddf", "2f6f8c", "d89a3c", "7fb0a4")]; mapa = Image.new("L", (n * 8, m * 8), 0); d = ImageDraw.Draw(mapa); cx, cy = n * 4, m * 4
    d.ellipse((cx - 7, cy - 30, cx + 7, cy + 34), fill=255); d.ellipse((cx - 13, cy - 42, cx + 13, cy - 24), fill=255)
    for s in (-1, 1): d.polygon([(cx + s * 5, cy - 26), (cx + s * 40, cy + 18), (cx + s * 44, cy + 40), (cx + s * 26, cy + 44), (cx + s * 5, cy + 8)], fill=255)
    cig = np.asarray(mapa.resize((n * 2, m * 2), Image.BOX)).astype(float) / 255; o = np.zeros((H, W, 3))
    for j in range(m):
        for i in range(n):
            q = cig[j * 2:j * 2 + 2, i * 2:i * 2 + 2]; dentro = q.mean()
            if dentro > 0.95: a, b, k = cores[1], cores[1] * 0.80, int(g.integers(0, 4))
            elif dentro > 0.10:                                                 # borda: o canto do quarto de circulo aponta para dentro do bicho
                k = int(np.argmax([q[0, 0], q[0, 1], q[1, 1], q[1, 0]])); a, b = cores[0], cores[1]
            else: k = int(g.integers(0, 4)); a = cores[0]; b = cores[int(g.choice([2, 3, 3, 0]))]
            u, v = [(xx, yy), (1 - xx, yy), (1 - xx, 1 - yy), (xx, 1 - yy)][k]; r = np.hypot(u, v); f = passo(0.985 - r, 0, 0.018); t = a * (1 - f[..., None]) + b * f[..., None]
            if dentro <= 0.95: f2 = passo(0.50 - r, 0, 0.018) * (0 if dentro > 0.10 else 1); t = t * (1 - f2[..., None]) + a * f2[..., None]
            t = t * g.uniform(0.95, 1.03); bd = np.minimum.reduce([xx, yy, 1 - xx, 1 - yy]); t = t * (0.90 + 0.10 * passo(bd, 0.0, 0.05))[..., None]; e = passo(bd, 0.010, 0.020)[..., None]; o[j * L:(j + 1) * L, i * L:(i + 1) * L] = t * e + np.array([176, 168, 150.0]) * (1 - e)
    o *= (0.96 + 0.07 * ruido(H, W, 300, 3))[..., None]; falta = [(3, 9), (27, 4), (20, 12)]
    for i, j in falta: s = o[j * L:(j + 1) * L, i * L:(i + 1) * L]; s[:] = np.array([158, 148, 128.0]) * (0.75 + 0.5 * ruido(L, L, 14, i))[..., None]      # tres pecas caidas
    img(o).resize((W // 2, H // 2), Image.LANCZOS).save(T + "cj_azulejo.jpg", quality=92); h = np.ones((H, W)); by = np.minimum(np.arange(H) % L, L - 1 - np.arange(H) % L); bx = np.minimum(np.arange(W) % L, L - 1 - np.arange(W) % L); h = passo(np.minimum(by[:, None], bx[None, :]) / L, 0.006, 0.035)
    from gerar_arte_piscinas import normal
    normal(nd.gaussian_filter(h * 4 + ruido(H, W, 90, 5) * 1.2, 1.2), 1.0).resize((W // 2, H // 2), Image.LANCZOS).save(T + "cj_azulejo_n.png"); print("ok azulejo", W // 2, H // 2)


def papel():
    """papel de parede de casa de mae: raminhos miudos em listra creme. Emenda nos quatro lados."""
    S = 1024; o = Image.new("RGB", (S * SS, S * SS), rgb("efe2c2")); d = ImageDraw.Draw(o); K = SS
    for i in range(8): x = i * 128 * K; d.rectangle((x, 0, x + 63 * K, S * K), fill=rgb("f3e8cd")); d.line((x + 63 * K, 0, x + 63 * K, S * K), fill=rgb("dcc698"), width=2 * K); d.line((x, 0, x, S * K), fill=rgb("dcc698"), width=2 * K)
    def ramo(cx, cy, e, cor, folha):
        for dx in (-S, 0, S):
            for dy in (-S, 0, S):
                X, Y = (cx + dx) * K, (cy + dy) * K
                if not (-200 * K < X < (S + 200) * K and -200 * K < Y < (S + 200) * K): continue
                p = [(X + e * 6 * K * math.sin(t * 2.6), Y + (30 - 60 * t) * K) for t in np.linspace(0, 1, 14)]; d.line(p, fill=rgb(folha), width=3 * K, joint="curve")
                for t, s in ((0.25, 1), (0.45, -1), (0.65, 1)): q = p[int(t * 13)]; a = e * s * 0.8; f = [(q[0] + s * 13 * K * u - a * 0, q[1] - 9 * K * u + s * 0) for u in (0, 1)]; d.ellipse((min(f[0][0], f[1][0]), f[1][1] - 3 * K, max(f[0][0], f[1][0]), f[0][1] + 1 * K), fill=rgb(folha))
                q = p[-1]
                for a in np.arange(5) * TAU / 5 + e: d.ellipse((q[0] + 8 * K * math.cos(a) - 6.5 * K, q[1] + 8 * K * math.sin(a) - 6.5 * K, q[0] + 8 * K * math.cos(a) + 6.5 * K, q[1] + 8 * K * math.sin(a) + 6.5 * K), fill=rgb(cor))
                d.ellipse((q[0] - 4 * K, q[1] - 4 * K, q[0] + 4 * K, q[1] + 4 * K), fill=rgb("e8b84a"))
    for i in range(8):
        for j in range(8): ramo(i * 128 + 32 + (64 if False else 0), j * 128 + (64 if i % 2 else 0), 1 if (i + j) % 2 else -1, ("c8604e", "d88a7a")[(i + j) % 2], ("7f9a6a", "93a878")[j % 2])
    a = np.asarray(o.resize((S, S), Image.LANCZOS)).astype(float); a = a * (0.965 + 0.06 * ruido(S, S, 4, 3, 2))[..., None]; img(a).save(T + "cj_papel.jpg", quality=92); print("ok papel")


def calendario():
    W, H = 760, 1080; o = Image.new("RGB", (W, H), rgb("f6f0de")); d = ImageDraw.Draw(o); d.rectangle((0, 0, W, 430), fill=rgb("8cc4dc")); d.ellipse((-160, 280, 520, 760), fill=rgb("7aa858")); d.ellipse((300, 320, 1000, 800), fill=rgb("93b862")); d.rectangle((0, 430, W, H), fill=rgb("f6f0de")); d.ellipse((560, 50, 660, 150), fill=rgb("f6dc7a"))
    d.polygon([(300, 330), (400, 250), (500, 330)], fill=rgb("b8543c")); d.rectangle((320, 330, 480, 420), fill=rgb("f2e6cc")); d.rectangle((385, 365, 420, 420), fill=rgb("6a4a34")); d.rectangle((340, 350, 372, 380), fill=rgb("6a9ab0")); d.rectangle((432, 350, 464, 380), fill=rgb("6a9ab0"))
    f = fo("Pacifico.ttf", 58); t = "Padaria da Aurora"; q = d.textbbox((0, 0), t, font=f); d.text(((W - q[2]) / 2, 26), t, font=f, fill=rgb("a83a2c")); f = fo("Oswald.ttf", 62); t = "DOMINGO"; q = d.textbbox((0, 0), t, font=f); d.text(((W - q[2]) / 2, 440), t, font=f, fill=rgb("a83a2c"))
    f1, f2 = fo("Oswald.ttf", 27), fo("Oswald.ttf", 46)
    for i in range(7): x = 40 + i * 98; d.text((x + 16, 545), "DOM", font=f1, fill=rgb("a83a2c"))
    d.line((36, 590, W - 36, 590), fill=rgb("a83a2c"), width=3)
    for k in range(35):
        x, y = 40 + (k % 7) * 98, 606 + (k // 7) * 90; d.text((x + 22, y), "13", font=f2, fill=rgb("a83a2c"))
        if k < 21: d.line((x + 10, y + 12, x + 76, y + 62), fill=rgb("2b3c7a"), width=5); d.line((x + 76, y + 12, x + 10, y + 62), fill=rgb("2b3c7a"), width=5)
    f = fo("Caveat.ttf", 40); d.text((430, 1022), "ela vem hoje", font=f, fill=rgb("2b3c7a")); a = np.asarray(o).astype(float) * (0.95 + 0.07 * ruido(H, W, 60, 3))[..., None]; img(a).save(T + "cj_calendario.jpg", quality=92); print("ok calendario")


def croche():
    S = 1024; m = Image.new("L", (S * 2, S * 2), 0); d = ImageDraw.Draw(m); c = S; w = 9
    for r in (60, 120, 190, 270, 360, 460, 570, 690, 800): d.ellipse((c - r, c - r, c + r, c + r), outline=255, width=w + (4 if r in (190, 570) else 0))
    for r0, r1, n in ((60, 120, 12), (120, 190, 24), (190, 270, 24), (270, 360, 36), (360, 460, 36), (460, 570, 48), (570, 690, 48), (690, 800, 72)):
        for i in range(n):
            a = TAU * i / n; b = TAU * (i + 0.5) / n; d.line((c + r0 * math.cos(a), c + r0 * math.sin(a), c + r1 * math.cos(b), c + r1 * math.sin(b)), fill=255, width=w); d.line((c + r0 * math.cos(a), c + r0 * math.sin(a), c + r1 * math.cos(a - (b - a)), c + r1 * math.sin(a - (b - a))), fill=255, width=w)
    for i in range(12): a = TAU * i / 12; x, y = c + 410 * math.cos(a), c + 410 * math.sin(a); d.ellipse((x - 46, y - 46, x + 46, y + 46), fill=255)
    for i in range(24): a = TAU * i / 24; x, y = c + 850 * math.cos(a), c + 850 * math.sin(a); d.ellipse((x - 96, y - 96, x + 96, y + 96), outline=255, width=w + 5); d.ellipse((x - 48, y - 48, x + 48, y + 48), fill=255)
    a = np.asarray(m.resize((S, S), Image.LANCZOS)).astype(float) / 255; k = 0.86 + 0.14 * ruido(S, S, 5, 2, 2); rgbm = np.ones((S, S, 3)) * np.array(rgb("f6f1e4")) * k[..., None]; Image.fromarray(np.dstack([np.clip(rgbm, 0, 255), np.clip(a * 330, 0, 255)]).astype("uint8"), "RGBA").save(T + "cj_croche.png"); print("ok croche")


def lousa():
    W, H = 1400, 900; b = np.ones((H, W, 3)) * np.array(rgb("26302c")); b = b * (0.85 + 0.35 * ruido(H, W, 220, 4))[..., None] + (passo(ruido(H, W, 120, 9), 0.5, 0.9) * 16)[..., None]; m = Image.new("RGB", (W, H), (0, 0, 0)); d = ImageDraw.Draw(m); f = fo("Pacifico.ttf", 92); d.text((90, 40), "Hoje tem", font=f, fill=(244, 214, 150)); f = fo("PatrickHand.ttf", 74); fp = fo("PatrickHand.ttf", 66)
    for i, (a, p) in enumerate((("pão francês", "domingo"), ("broa de fubá", "domingo"), ("sonho", "domingo"), ("pudim", "domingo"), ("pão da Oribela", "já pago"))):
        y = 230 + i * 118; cor = (240, 236, 224) if i < 4 else (244, 178, 160); d.text((96, y), a, font=f, fill=cor); q = d.textbbox((96, y), a, font=f); r = d.textbbox((0, 0), p, font=fp); d.text((W - 110 - r[2], y + 6), p, font=fp, fill=cor)
        for x in range(q[2] + 24, W - 140 - r[2], 24): d.ellipse((x, y + 62, x + 6, y + 68), fill=(170, 172, 160))
    a = np.asarray(m.filter(ImageFilter.GaussianBlur(0.8))).astype(float); g = passo(ruido(H, W, 3, 7, 2), 0.18, 0.62)[..., None]; img(b + a * (0.35 + 0.65 * g)).save(T + "cj_lousa.jpg", quality=92); print("ok lousa")


def cartas():
    """atlas 2 x 2: frente com selo, verso com a aba, frente timbrada, envelope aereo"""
    L, A = 512, 256; o = Image.new("RGB", (L * 2, A * 2)); fz = fo("Caveat.ttf", 46); fo_ = fo("SpecialElite-Regular.ttf", 20)
    for k, cor in enumerate(("f2ead4", "ece0c4", "f6f2e8", "e8ecf0")):
        e = Image.new("RGB", (L, A), rgb(cor)); d = ImageDraw.Draw(e)
        if k == 1: d.line((0, 0, L // 2, 150), fill=rgb("b8a880"), width=3); d.line((L, 0, L // 2, 150), fill=rgb("b8a880"), width=3); d.line((0, A, L // 2 - 40, 130), fill=rgb("cfc09a"), width=2); d.line((L, A, L // 2 + 40, 130), fill=rgb("cfc09a"), width=2); d.ellipse((L // 2 - 26, 126, L // 2 + 26, 178), fill=rgb("9a2a24"))
        else:
            d.rectangle((L - 92, 18, L - 22, 100), fill=rgb(("7aa0b8", "", "c87a5a", "8ab07a")[k])); d.rectangle((L - 84, 26, L - 30, 92), outline=rgb("f6f0e0"), width=3); [d.arc((L - 170 + i * 5, 30 + i * 9, L - 60 + i * 5, 90 + i * 9), 190, 340, fill=rgb("3a3a44"), width=2) for i in range(4)]; d.text((150, 118), "Oribela Narciso" if k != 2 else "F-34", font=fz, fill=rgb("22336a")); d.text((150, 168), "Bloco F, 34" if k != 2 else "2º AVISO", font=fz if k != 2 else fo_, fill=rgb("22336a" if k != 2 else "a8302a"))
            if k == 3: [d.polygon([(x, 0), (x + 22, 0), (x + 10, 14), (x - 12, 14)], fill=rgb(("b8302a", "2a4a8a")[(x // 44) % 2])) for x in range(0, L, 44)]; [d.polygon([(x, A - 14), (x + 22, A - 14), (x + 10, A), (x - 12, A)], fill=rgb(("b8302a", "2a4a8a")[(x // 44) % 2])) for x in range(0, L, 44)]
        o.paste(e, ((k % 2) * L, (k // 2) * A))
    a = np.asarray(o).astype(float) * (0.93 + 0.10 * ruido(A * 2, L * 2, 40, 3))[..., None]; img(a).save(T + "cj_cartas.jpg", quality=92); print("ok cartas")


def sombra():
    """desenho do cobogo para o projetor de luz: branco passa, preto e bloco"""
    N, L = 18, 57; S = 1026; o = np.zeros((S, S)); yy, xx = np.mgrid[0:L, 0:L] / L; r = np.minimum.reduce([np.hypot(xx, yy), np.hypot(1 - xx, yy), np.hypot(xx, 1 - yy), np.hypot(1 - xx, 1 - yy)]); bd = np.minimum.reduce([xx, yy, 1 - xx, 1 - yy]); c = passo(np.abs(r - 0.46), 0.040, 0.066) * passo(bd, 0.045, 0.070)
    for j in range(N - 2):
        for i in range(N - 2): o[(j + 1) * L:(j + 2) * L, (i + 1) * L:(i + 2) * L] = c
    o = nd.gaussian_filter(o, 1.3)[1:1025, 1:1025]; Image.fromarray((np.dstack([o, o * 0.99, o * 0.97]) * 255).astype("uint8")).save(T + "cj_sombra.png"); print("ok sombra")


def calcada():
    """calcada portuguesa em onda, 3 x 3 m, emenda nos quatro lados: pedrinha preta e branca"""
    S = 1536; n = 66; g = np.random.default_rng(7); c = S / n; yy, xx = np.mgrid[0:S, 0:S].astype(np.float32); px = np.zeros((n, n, 2)); px[..., 0] = np.arange(n)[None, :] + 0.5 + g.uniform(-0.20, 0.20, (n, n)); px[..., 1] = np.arange(n)[:, None] + 0.5 + g.uniform(-0.20, 0.20, (n, n)); i0, j0 = (xx // c).astype(int), (yy // c).astype(int); d1 = np.full((S, S), 9.0, np.float32); d2 = d1.copy(); ident = np.zeros((S, S), int)
    for dj in (-1, 0, 1):
        for di in (-1, 0, 1): i, j = i0 + di, j0 + dj; q = px[j % n, i % n]; d = np.maximum(np.abs(xx / c - (q[..., 0] + (i - i % n))), np.abs(yy / c - (q[..., 1] + (j - j % n)))); m = d < d1; d2 = np.where(m, d1, np.minimum(d2, d)); ident = np.where(m, (j % n) * n + i % n, ident); d1 = np.where(m, d, d1)
    cx = (px[..., 0] % n) / n; cy = (px[..., 1] % n) / n; onda = np.sin(TAU * (cy * 3 + 0.19 * np.sin(TAU * cx * 1.0) * 2)); escuro = (onda > 0.0).ravel(); v = g.uniform(0.86, 1.10, n * n); base = np.where(escuro[:, None], np.array(rgb("34353a"), float), np.array(rgb("e6dfcf"), float)) * v[:, None]; a = base[ident]; b = passo(d2 - d1, 0.03, 0.16); a = a * (0.35 + 0.65 * b)[..., None] * (0.92 + 0.16 * ruido(S, S, 5, 3, 2))[..., None]; img(a).resize((1024, 1024), Image.LANCZOS).save(T + "cj_calcada.jpg", quality=92)
    from gerar_arte_piscinas import normal
    normal(nd.gaussian_filter(b * 5, 1.2, mode="wrap"), 1.0).resize((1024, 1024), Image.LANCZOS).save(T + "cj_calcada_n.png"); print("ok calcada")


def cobogo():
    """1 x 1 m de cobogo para fachada vista de longe (5 x 5 blocos)"""
    L = 204; yy, xx = np.mgrid[0:L, 0:L] / L; r = np.minimum.reduce([np.hypot(xx, yy), np.hypot(1 - xx, yy), np.hypot(xx, 1 - yy), np.hypot(1 - xx, 1 - yy)]); bd = np.minimum.reduce([xx, yy, 1 - xx, 1 - yy]); f = passo(np.abs(r - 0.46), 0.040, 0.060) * passo(bd, 0.045, 0.062); som = nd.shift(f, (0.05 * L, 0.03 * L), order=1, mode="wrap"); a = np.array(rgb("ece0c4"), float) * (1 - f[..., None]) + np.array(rgb("241f1c"), float) * (0.6 + 1.1 * (1 - som))[..., None] * f[..., None]
    img(np.tile(a, (5, 5, 1))).resize((1024, 1024), Image.LANCZOS).save(T + "cj_cobogo.jpg", quality=92); print("ok cobogo")


def empena():
    """a lateral dos blocos: mural desbotado de cigarra e laranjeira, 13 x 28 m"""
    W, H = 832, 1792; b = np.ones((H, W, 3)) * np.array(rgb("e6d9ba")); o = Image.fromarray(b.astype("uint8")).resize((W * SS, H * SS)); d = ImageDraw.Draw(o); K = SS; c = lambda h: rgb(h); d.rectangle((0, 0, W * K, H * K), fill=c("e9c98a")); d.ellipse((-200 * K, 180 * K, 1040 * K, 1420 * K), fill=c("e8a860")); d.ellipse((-60 * K, 320 * K, 900 * K, 1280 * K), fill=c("e08a4c")); d.rectangle((0, 1330 * K, W * K, H * K), fill=c("4f7f78")); g = np.random.default_rng(4)
    for i in range(26): x, y, r = g.uniform(-40, W + 40), g.uniform(1240, 1420), g.uniform(60, 130); d.ellipse(((x - r) * K, (y - r) * K, (x + r) * K, (y + r) * K), fill=c(("4f7f78", "5e9084", "3f6c68")[i % 3]))
    for i in range(30): x, y = g.uniform(20, W - 20), g.uniform(1300, 1740); d.ellipse(((x - 17) * K, (y - 17) * K, (x + 17) * K, (y + 17) * K), fill=c("e59a3a"))
    X, Y = W / 2, 760
    for s in (-1, 1):
        d.polygon([((X + s * a) * K, (Y + e) * K) for a, e in ((34, -190), (150, -120), (300, 120), (330, 330), (250, 400), (120, 330), (36, 60))], fill=c("f0e4c4"))
        for t in np.linspace(0.12, 0.95, 7): d.line(((X + s * 36) * K, (Y - 170 + 190 * t) * K, (X + s * (120 + 200 * t)) * K, (Y - 60 + 420 * t) * K), fill=c("3a5a60"), width=6 * K)
        d.line([((X + s * a) * K, (Y + e) * K) for a, e in ((34, -190), (150, -120), (300, 120), (330, 330), (250, 400), (120, 330), (36, 60))], fill=c("3a5a60"), width=10 * K, joint="curve"); d.line(((X + s * 40) * K, (Y - 250) * K, (X + s * 120) * K, (Y - 360) * K), fill=c("2c4448"), width=9 * K)
    d.ellipse(((X - 84) * K, (Y - 230) * K, (X + 84) * K, (Y + 60) * K), fill=c("2c4448"))
    for i in range(8): r = 78 - i * 8; y = Y + 20 + i * 48; d.ellipse(((X - r) * K, (y - 34) * K, (X + r) * K, (y + 34) * K), fill=c("2c4448" if i % 2 == 0 else "3f6468"))
    d.ellipse(((X - 96) * K, (Y - 300) * K, (X + 96) * K, (Y - 180) * K), fill=c("2c4448"))
    for s in (-1, 1): d.ellipse(((X + s * 92 - 34) * K, (Y - 282) * K, (X + s * 92 + 34) * K, (Y - 214) * K), fill=c("c8483a"))
    a = np.asarray(o.resize((W, H), Image.LANCZOS)).astype(float); de = passo(ruido(H, W, 130, 6) + 0.35 * ruido(H, W, 18, 8), 0.72, 1.02)[..., None]; a = a * (1 - 0.75 * de) + np.array(rgb("e6d9ba")) * 0.75 * de; es = passo(ruido(1, W, 16, 5, 3), 0.55, 0.9) * np.linspace(0.30, 0.0, H)[:, None]; a = a * (1 - es[..., None] * 0.5); img(a * (0.92 + 0.13 * ruido(H, W, 40, 2))[..., None]).save(T + "cj_empena.jpg", quality=91); print("ok empena")


if __name__ == "__main__":
    for n in sys.argv[1:] or ["azulejo", "papel", "calendario", "croche", "lousa", "cartas", "sombra", "calcada", "cobogo", "empena"]: globals()[n]()
