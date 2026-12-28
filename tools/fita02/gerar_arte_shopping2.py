# -*- coding: utf-8 -*-
"""Shopping, segunda leva: carpetes, funcionario do mes, caixas da Colecao Andares, cartazes da padaria e da loja de eletronicos.
  C:/Python312/python.exe tools/fita02/gerar_arte_shopping2.py [carpetes func caixas padaria cameras]
Precisa dos retratos em C:/dm-work/f02/ref/func (tools/fita02/blender/retrato.py).      Saida: assets/fita02/tex/sho2_*.jpg"""
from PIL import Image, ImageDraw, ImageFilter
from scipy import ndimage as nd
import numpy as np, os, math, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from gerar_arte_piscinas import rgb, img, passo, ruido, fo, T, PI, TAU
FUNC = "C:/dm-work/f02/ref/func/"


def retrato(nome, tom=0.80):
    """recorte RGBA; a pintura dos bonecos ja vem na cor certa, aqui so um pouco de flash"""
    a = np.asarray(Image.open(FUNC + nome + ".png").convert("RGBA")).astype(float); c = (a[..., :3] / 255) ** 0.86 * (0.98 + 0.25 * (tom - 0.80)); g = c.mean(2, keepdims=True); c = g + (c - g) * 1.10; return Image.fromarray(np.dstack([np.clip(c * 255, 0, 255), a[..., 3]]).astype("uint8"), "RGBA")


def cola(base, fig, larg, cx, y):
    f = fig.resize((larg, int(fig.height * larg / fig.width)), Image.LANCZOS); base.paste(f, (int(cx - larg / 2), int(y)), f)


def carpetes():
    S = 1024; K = 2
    # 1: loja de departamentos, leque art deco vinho e creme
    o = Image.new("RGB", (S * K, S * K), rgb("6e2a30")); d = ImageDraw.Draw(o); L = 256 * K
    for j in range(-1, 10):
        for i in range(-1, 6):
            cx = i * L + (L // 2 if j % 2 else 0); cy = j * L // 2 + L // 2
            for r, c in ((0.50, "a8763c"), (0.475, "6e2a30"), (0.40, "8a3a3c"), (0.33, "6e2a30"), (0.26, "a8763c"), (0.235, "6e2a30"), (0.12, "8a3a3c")): d.ellipse((cx - r * L, cy - r * L, cx + r * L, cy + r * L), fill=rgb(c))
            for a in np.linspace(-PI, 0, 9): d.line((cx + 0.12 * L * math.cos(a), cy + 0.12 * L * math.sin(a), cx + 0.40 * L * math.cos(a), cy + 0.40 * L * math.sin(a)), fill=rgb("a8763c"), width=3 * K)
    _tapete(o, S, "sho2_carpete_1.jpg", 1.5)
    # 2: escritorio, placas cinza-esverdeadas com pontos
    o = Image.new("RGB", (S * K, S * K), rgb("66756c")); d = ImageDraw.Draw(o); g = np.random.default_rng(3)
    for j in range(4):
        for i in range(4): c = np.array(rgb("66756c")) * (1.0 if (i + j) % 2 else 0.90); d.rectangle((i * 256 * K, j * 256 * K, (i + 1) * 256 * K, (j + 1) * 256 * K), fill=tuple(int(v) for v in c))
    for _ in range(2600): x, y = g.integers(0, S * K, 2); r = int(g.integers(2, 5)) * K // 2; d.ellipse((x - r, y - r, x + r, y + r), fill=rgb(("8fa394", "4c5a54", "a89a72")[int(g.integers(0, 3))]))
    _tapete(o, S, "sho2_carpete_2.jpg", 1.25)
    # 3: eletronicos, azul com rabiscos de fliperama
    o = Image.new("RGB", (S * K, S * K), rgb("263456")); d = ImageDraw.Draw(o); g = np.random.default_rng(9); cor = ("c84a7a", "3fa0b8", "d8a83c", "7a5ac0", "e8e0d0")
    for n in range(64):
        x, y = g.uniform(0, S * K, 2); t = n % 4; c = rgb(cor[n % 5]); a = g.uniform(0, TAU); s = g.uniform(34, 62) * K
        for dx in (-S * K, 0, S * K):
            for dy in (-S * K, 0, S * K):
                X, Y = x + dx, y + dy; R = lambda u, v: (X + s * (u * math.cos(a) - v * math.sin(a)), Y + s * (u * math.sin(a) + v * math.cos(a)))
                if not (-200 * K < X < S * K + 200 * K and -200 * K < Y < S * K + 200 * K): continue
                if t == 0: d.line([R(u, 0.35 * math.sin(u * 7)) for u in np.linspace(-1, 1, 22)], fill=c, width=7 * K, joint="curve")
                elif t == 1: d.polygon([R(math.cos(q), math.sin(q)) for q in (0.5, 2.6, 4.7)], outline=c, width=6 * K)
                elif t == 2: d.arc((X - s * 0.7, Y - s * 0.7, X + s * 0.7, Y + s * 0.7), math.degrees(a), math.degrees(a) + 250, fill=c, width=7 * K)
                else: [d.ellipse((*[v - 5 * K for v in R(0.28 * i - 0.5, 0.28 * j - 0.3)], *[v + 5 * K for v in R(0.28 * i - 0.5, 0.28 * j - 0.3)]), fill=c) for i in range(4) for j in range(3)]
    _tapete(o, S, "sho2_carpete_3.jpg", 1.35)


def _tapete(o, S, nome, ganho):
    a = np.asarray(o.resize((S, S), Image.LANCZOS)).astype(float); f = np.random.default_rng(1).random((S, S)); f = nd.gaussian_filter(f, 0.8, mode="wrap"); f = (f - f.min()) / (f.max() - f.min()); a = a * ganho * (0.62 + 0.62 * f)[..., None] * (0.90 + 0.18 * ruido(S, S, 128, 4))[..., None]; img(a).save(T + nome, quality=91); print("ok", nome)


def func():
    """doze quadros, 6 x 2. Dezembro esta vazio, mas a plaquinha ja foi gravada."""
    W, H = 400, 560; o = Image.new("RGB", (W * 6, H * 2)); q = [("JANEIRO", "SALVA-VIDAS", "1", 1.0, 26), ("FEVEREIRO", "PROFESSORA", "2", 1.0, 26), ("MARÇO", "FAROLEIRO", "3", 1.0, 24), ("ABRIL", "ATENDENTE", "4", 1.0, 26), ("MAIO", "ANIMADOR", "5", 1.06, 10), ("JUNHO", "BAILARINA", "6", 1.0, 22), ("JULHO", "GERENTE", "7", 1.0, 26), ("AGOSTO", "RECEPÇÃO", "8", 1.0, 14), ("SETEMBRO", "VITRINE", "9", 1.0, 8), ("OUTUBRO", "MÃE", "10", 1.0, 20), ("NOVEMBRO", "ZELADOR", "", 0, 0), ("DEZEMBRO", "ORIBELA N.", "", 0, 0)]
    for k, (mes, cargo, arq, esc, y0) in enumerate(q):
        c = Image.new("RGB", (W, H), rgb("e9dfc6")); pw, ph = 312, 390; yy, xx = np.mgrid[0:ph, 0:pw]; r = np.hypot((xx - pw * 0.5) / pw, (yy - ph * 0.42) / ph); fundo = np.array(rgb("7fa0b4"), float) * (1.18 - 1.05 * r)[..., None] * (0.92 + 0.16 * ruido(ph, pw, 90, k))[..., None]; f = img(fundo)
        if arq: cola(f, retrato(arq), int(pw * esc), pw / 2, y0)
        a = np.asarray(f).astype(float)
        if cargo == "ZELADOR": a = np.asarray(img(fundo * 0.96)).astype(float)
        if mes == "DEZEMBRO": a = np.ones((ph, pw, 3)) * np.array(rgb("cfc4a6"), float) * (0.93 + 0.10 * ruido(ph, pw, 50, 77))[..., None]
        a = a * np.array([1.05, 1.0, 0.90]) * (0.96 + 0.07 * ruido(ph, pw, 3, k + 5, 2))[..., None]; a = 14 + a * 0.93; f = img(a); c.paste(f, ((W - pw) // 2, 34)); d = ImageDraw.Draw(c); d.rectangle(((W - pw) // 2 - 3, 31, (W + pw) // 2 + 2, 34 + ph + 2), outline=rgb("8a7a58"), width=3)
        if cargo == "ZELADOR": t = "faltou no dia da foto"; z = fo("Caveat.ttf", 32); b = d.textbbox((0, 0), t, font=z); d.text(((W - b[2]) / 2, 210), t, font=z, fill=rgb("3a4a5c"))
        if mes == "DEZEMBRO": [d.line(((W - pw) // 2 + x, 36 + y, (W - pw) // 2 + x + s * 22, 36 + y), fill=rgb("b0a484"), width=2) for x, y, s in ((8, 8, 1), (pw - 10, 8, -1), (8, ph - 10, 1), (pw - 10, ph - 10, -1))]
        d.rectangle((44, 446, W - 44, 540), fill=rgb("b8923e")); d.rectangle((49, 451, W - 49, 535), outline=rgb("7a5a1c"), width=2); [d.ellipse((x - 4, 489, x + 4, 497), fill=rgb("6a4c18")) for x in (60, W - 60)]
        z = fo("BarlowCondensed-SemiBold.ttf", 24); b = d.textbbox((0, 0), mes, font=z); d.text(((W - b[2]) / 2, 455), mes, font=z, fill=rgb("4a3410")); z = fo("Oswald.ttf", 38); b = d.textbbox((0, 0), cargo, font=z); d.text(((W - b[2]) / 2, 478), cargo, font=z, fill=rgb("2a1c08")); o.paste(c, ((k % 6) * W, (k // 6) * H))
    o.save(T + "sho2_func.jpg", quality=92); print("ok func", o.size)


def caixas():
    """frente de oito brinquedos: a Colecao Andares. Atlas 4 x 2, 480 x 600 cada."""
    W, H = 480, 600; o = Image.new("RGB", (W * 4, H * 2)); q = [("BAILARINA", "DE CORDA", "para quando a música para", "e88ab0", "7a2a50", "b6", 0.73, 98), ("MAGRELO", "ELÁSTICO", "aponta o caminho errado", "3fa8b0", "123a44", "b8", 1.15, 90), ("FAROLEIRO", "QUE PISCA", "14 piscadas. só.", "274a86", "0e1a38", "3", 1.15, -14), ("MASCOTE", "DE PELÚCIA", "não olhe pelo espelho", "f0c030", "7a3a10", "5", 0.92, 116), ("PROFESSORA", "SILENCIOSA", "anda quando você vira", "4a8a5a", "14301e", "2", 1.22, -52), ("SALVA-VIDAS", "DE BANHEIRA", "não flutua", "3c80c8", "0e2c58", "1", 1.15, -30), ("RASURADO", "MISTERIOSO", "vem sem nome", "8a8478", "2c2824", "7", 1.15, -12), ("ORIBELA", "EM BREVE", "acompanha câmera", "8a5ab0", "2a1440", "12", 1.12, -8)]
    for k, (a, b, c_, cor, esc, arq, larg, y) in enumerate(q):
        yy, xx = np.mgrid[0:H, 0:W]; r = np.hypot((xx - W / 2) / W, (yy - H * 0.58) / H); ang = np.arctan2(yy - H * 0.58, xx - W / 2); raio = (np.sin(ang * 14) > 0) * 1.0; f = np.array(rgb(cor), float) * (1.12 - 0.55 * r + 0.10 * raio)[..., None]; c = img(f); d = ImageDraw.Draw(c); d.ellipse((60, 190, W - 60, 190 + W - 120), fill=tuple(int(v) for v in np.array(rgb(cor)) * 0.62 + 95))
        fig = retrato(arq, 0.90)
        if arq == "12":                                                    # ela ainda nao foi fabricada: so o recorte
            al = np.asarray(fig)[..., 3]; fig = Image.fromarray(np.dstack([np.full(al.shape + (3,), 0) + np.array(rgb(esc), dtype=int), al]).astype("uint8"), "RGBA")
        cola(c, fig, int(W * larg), W / 2 - (26 if arq == "5" else 0), y); d = ImageDraw.Draw(c)
        d.rectangle((0, 0, W, 134), fill=rgb(esc)); z = fo("LuckiestGuy.ttf", 66); t = 66
        while d.textbbox((0, 0), a, font=z)[2] > W - 40: t -= 3; z = fo("LuckiestGuy.ttf", t)
        bb = d.textbbox((0, 0), a, font=z); d.text(((W - bb[2]) / 2 + 3, 19), a, font=z, fill=(0, 0, 0)); d.text(((W - bb[2]) / 2, 15), a, font=z, fill=rgb("fff4d8")); z = fo("LuckiestGuy.ttf", 38); bb = d.textbbox((0, 0), b, font=z); d.text(((W - bb[2]) / 2, 86), b, font=z, fill=rgb(cor))
        d.rectangle((0, H - 78, W, H), fill=rgb(esc)); z = fo("PatrickHand.ttf", 40); bb = d.textbbox((0, 0), c_, font=z); d.text(((W - bb[2]) / 2, H - 68), c_, font=z, fill=rgb("fff4d8")); d.ellipse((W - 112, H - 176, W - 20, H - 84), fill=rgb("d8302a")); z = fo("BarlowCondensed-SemiBold.ttf", 22); d.multiline_text((W - 66, H - 131), "COLEÇÃO\nANDARES", font=z, fill=rgb("fff4d8"), anchor="mm", align="center", spacing=0); d.rectangle((0, 0, W - 1, H - 1), outline=tuple(int(v * 0.6) for v in rgb(esc)), width=5); o.paste(c, ((k % 4) * W, (k // 4) * H))
    a = np.asarray(o).astype(float) * 0.92 * (0.97 + 0.05 * ruido(H * 2, W * 4, 3, 4, 2))[..., None]; img(a).save(T + "sho2_caixas.jpg", quality=92); print("ok caixas", o.size)


def padaria():
    W, H = 1500, 700; yy, xx = np.mgrid[0:H, 0:W]; b = np.array(rgb("f0d8a4"), float) * (1.05 - 0.25 * np.hypot((xx - W / 2) / W, (yy - H / 2) / H))[..., None]; c = img(b); d = ImageDraw.Draw(c); raios = [(W * 0.23 + 520 * math.cos(a), 372 + 520 * math.sin(a), a) for a in np.arange(24) * TAU / 24]
    for x, y, a in raios: d.polygon([(W * 0.23, 372), (W * 0.23 + 900 * math.cos(a - 0.05), 372 + 900 * math.sin(a - 0.05)), (W * 0.23 + 900 * math.cos(a + 0.05), 372 + 900 * math.sin(a + 0.05))], fill=rgb("ecc987"))
    X, Y = W * 0.23, 372; d.ellipse((X - 230, Y - 118, X + 230, Y + 128), fill=rgb("8a4a1c")); d.ellipse((X - 222, Y - 122, X + 222, Y + 112), fill=rgb("c8803a")); d.ellipse((X - 180, Y - 108, X + 170, Y + 40), fill=rgb("d89a50"))
    for i in range(4): x = X - 130 + i * 84; d.line([(x - 30, Y + 34), (x - 4, Y - 12), (x + 34, Y - 66)], fill=rgb("f4dcae"), width=22, joint="curve")
    for i in range(3): x = X - 70 + i * 72; d.line([(x + 16 * math.sin(t * 5), Y - 140 - 110 * t) for t in np.linspace(0, 1, 18)], fill=rgb("fbf4e0"), width=10, joint="curve")
    d.rectangle((0, 0, W - 1, H - 1), outline=rgb("8a3a2a"), width=16); d.rectangle((26, 26, W - 27, H - 27), outline=rgb("8a3a2a"), width=4); f = fo("Pacifico.ttf", 128); d.text((W * 0.44, 96), "Padaria", font=f, fill=rgb("8a3a2a")); d.text((W * 0.50, 262), "da Aurora", font=f, fill=rgb("8a3a2a")); f = fo("Oswald.ttf", 58); d.text((W * 0.45, 488), "ABRIMOS TODO DOMINGO", font=f, fill=rgb("5a2414")); f = fo("PatrickHand.ttf", 50); d.text((W * 0.45, 570), "(aqui nunca é domingo)", font=f, fill=rgb("a8543c")); a = np.asarray(c).astype(float) * (0.90 + 0.14 * ruido(H, W, 60, 3))[..., None]; g = passo(ruido(H, W, 26, 8), 0.70, 0.92)[..., None]; img(a * (1 - 0.35 * g) + np.array(rgb("e6cfa0")) * 0.35 * g).save(T + "sho2_padaria.jpg", quality=92); print("ok padaria")


def cameras():
    W, H = 1400, 500; yy, xx = np.mgrid[0:H, 0:W]; b = np.array(rgb("1c2746"), float) * (1.25 - 0.8 * np.abs(xx / W - 0.5))[..., None]; c = img(b); d = ImageDraw.Draw(c); [d.line((0, y, W, y), fill=rgb("26335a"), width=2) for y in range(0, H, 14)]; f = fo("Monoton.ttf", 120); d.text((60, 40), "GRAVE TUDO", font=f, fill=rgb("f0d8a0")); f = fo("Oswald.ttf", 58); d.text((66, 236), "FILMADORAS COM VISÃO NOTURNA", font=f, fill=rgb("e8e4d8")); f = fo("BarlowCondensed-SemiBold.ttf", 44); d.text((66, 326), "Alguém vai querer assistir.", font=f, fill=rgb("9fb4e0")); d.ellipse((1240, 352, 1290, 402), fill=rgb("e0302a")); f = fo("VCR_OSD_MONO_1.001.ttf", 52); d.text((1110, 352), "REC", font=f, fill=rgb("f4f0e4")); img(np.asarray(c).astype(float) * (0.93 + 0.10 * ruido(H, W, 5, 3))[..., None]).save(T + "sho2_cameras.jpg", quality=92); print("ok cameras")


if __name__ == "__main__":
    for n in sys.argv[1:] or ["carpetes", "func", "caixas", "padaria", "cameras"]: globals()[n]()
