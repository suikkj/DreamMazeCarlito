# -*- coding: utf-8 -*-
"""Arte do Shopping (andar 6).  Saída: assets/fita02/ui/sho_mapa.jpg, assets/fita02/tex/sho_*.jpg, tex/grade_enrolar.png
  C:/Python312/python.exe tools/fita02/gerar_arte_shopping.py [filme]      filme = refaz só o rolo do cinema e os monitores (precisa das capturas em C:/dm-work/f02/filme)"""
from PIL import Image, ImageDraw, ImageFont, ImageFilter, ImageOps
import numpy as np, os, math, sys, glob
R = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__)))); F = R + "/assets/fonts/"; T = R + "/assets/fita02/tex/"; UI = R + "/assets/fita02/ui/"; g = np.random.default_rng(6); CAP = "C:/dm-work/f02/filme/"
def fo(n, t): return ImageFont.truetype(F + n, t)
def ruido(h, w, e): return np.asarray(Image.fromarray((g.random((h // e + 2, w // e + 2)) * 255).astype("uint8")).resize((w, h), 3)) / 255.0
def img(a): return Image.fromarray(np.clip(a, 0, 255).astype("uint8"))
def papel(im, forca=7, manchas=10):
    a = np.asarray(im).astype(float); h, w = a.shape[:2]; a += (ruido(h, w, 2) - 0.5)[..., None] * forca + (ruido(h, w, 160) - 0.5)[..., None] * manchas; return img(a)
def meio(d, xy, t, f, c, **k): d.multiline_text(xy, t, font=f, fill=c, anchor="mm", align="center", **k)
def grad(w, h, c0, c1): y = np.linspace(0, 1, h)[:, None, None]; return np.ones((h, w, 3)) * (np.array(c0, float) * (1 - y) + np.array(c1, float) * y)


def mapa():
    W, H = 1100, 1687; im = Image.new("RGB", (W, H), "#efe6cf"); d = ImageDraw.Draw(im); d.rectangle((0, 0, W, 118), fill="#2f7f86"); meio(d, (W / 2, 58), "DIRETÓRIO", fo("Limelight.ttf", 74), "#fbf3dc"); s = 7.0; x0 = W / 2; f1, f2 = fo("Oswald.ttf", 27), fo("Oswald.ttf", 34)
    andares = [("3º PISO", [(-55, -23, -40, -3, "BRINQUEDOS", "#e0a52e"), (-55, -3, -40, 23, "PRAÇA DE\nALIMENTAÇÃO", "#d0682e"), (32, 0, 55, 23, "CINEMA", "#8a3a4a"), (28, -23, 55, 0, "TERRAÇO", "#8fb0b8")]),
               ("2º PISO", [(-55, -23, -40, -11, "SEGURANÇA", "#7a8488"), (-55, -11, -40, 0, "RH", "#7a8488"), (-55, 0, -40, 23, "UNIFORMES", "#4a6f92"), (32, -23, 55, 23, "LOJA DE\nDEPARTA-\nMENTOS", "#b0685a")]),
               ("TÉRREO", [(-55, -23, -40, 7, "SUPER-\nMERCADO", "#b23a30"), (-55, 7, -40, 23, "CAMPING", "#5a7a5e"), (28, -23, 55, -9, "FARMÁCIA", "#3f9a70"), (28, -9, 55, 9, "ELETRÔNICOS", "#4a5a8a"), (28, 9, 55, 23, "EM BREVE", "#c9bfa4")]),
               ("SUBSOLO", [(-55, -23, -36, -3, "DOCA", "#8a8272"), (14, -23, 35, 23, "ESTACIO-\nNAMENTO", "#6f767a"), (35, -7, 55, 23, "", "#6f767a"), (35, -23, 55, -7, "SUBESTAÇÃO", "#c0962e")])]
    y = 144; d.rounded_rectangle((60, y, W - 60, y + 74), 8, outline="#c9bd9c", width=3)      # o piso raspado, em cima de todos
    r_ = Image.new("L", (W, 90), 0); e = ImageDraw.Draw(r_); meio(e, (W / 2, 42), "CAMPO", fo("Oswald.ttf", 46), 120); a = np.asarray(r_).astype(float) * (ruido(90, W, 5) > 0.52); im.paste(Image.new("RGB", (W, 90), "#8a9a6a"), (0, y - 6), img(a).convert("L"))
    for i in range(70): xx = g.integers(300, 800); yy = y + g.integers(6, 66); d.line((xx, yy, xx + g.integers(-70, 70), yy + g.integers(-7, 7)), fill="#dccfae", width=int(g.integers(1, 4)))
    y = 250
    for nome, zs in andares:
        d.text((62, y - 8), nome, font=f2, fill="#23272c"); y += 42; cy = y + 23 * 6.1; q = lambda x, z: (x0 + x * 8.8, cy + z * 6.1); a, b = q(-55, -23), q(55, 23); d.rounded_rectangle((a[0] - 5, a[1] - 5, b[0] + 5, b[1] + 5), 8, fill="#dccfae", outline="#23272c", width=4)
        for X0, Z0, X1, Z1, t, c in zs:
            a, b = q(X0, Z0), q(X1, Z1); d.rectangle((*a, *b), fill=c, outline="#23272c", width=2)
            if t: meio(d, ((a[0] + b[0]) / 2, (a[1] + b[1]) / 2), t, f1, "#fbf6e6", spacing=0)
        if nome == "SUBSOLO": a, b = q(-48, 16), q(14, 22); d.rectangle((*a, *b), fill="#b9ae92", outline="#23272c", width=2); meio(d, ((a[0] + b[0]) / 2, (a[1] + b[1]) / 2 - 2), "SERVIÇO", fo("Oswald.ttf", 22), "#4a4436")
        else: a, b = q(-36, -20), q(28, 20); d.rectangle((*a, *b), fill="#efe6cf", outline="#23272c", width=2)
        if nome == "TÉRREO":
            c = q(-4, 0); d.ellipse((c[0] - 24, c[1] - 24, c[0] + 24, c[1] + 24), outline="#8fb0b8", width=5); c = q(-10, 14); d.ellipse((c[0] - 11, c[1] - 11, c[0] + 11, c[1] + 11), fill="#d8301e"); d.text((c[0] + 20, c[1] - 20), "VOCÊ ESTÁ AQUI", font=f1, fill="#d8301e")
        y = int(cy + 23 * 6.1) + 22
    papel(im).save(UI + "sho_mapa.jpg", quality=92)


MENUS = [("AÇAÍ", "#5a2a6a", "#e8d0f0", ["COPO", "TIGELA", "BARCA", "COM GRANOLA"]), ("PASTEL", "#d8a233", "#5a2414", ["CARNE", "QUEIJO", "PALMITO", "VENTO"]), ("SUCO", "#d0682e", "#fff3d6", ["LARANJA", "LIMÃO", "CAJU", "CENOURA"]), ("PIZZA", "#a8322e", "#fbe6c0", ["MUÇARELA", "CALABRESA", "PORTUGUESA", "METADE"]), ("CHURRASCO", "#4a2018", "#f0c890", ["PICANHA", "FRANGO", "LINGUIÇA", "PÃO DE ALHO"]), ("SORVETE", "#e8a0b0", "#6a2038", ["CREME", "FLOCOS", "MORANGO", "SEM SABOR"]),
         ("TAPIOCA", "#efe6cf", "#7a4a20", ["COCO", "QUEIJO", "CARNE SECA", "PURA"]), ("CAFÉ", "#2e2018", "#e0c090", ["CURTO", "LONGO", "PINGADO", "FRIO"]), ("HOT DOG", "#c23a30", "#f7e060", ["SIMPLES", "DUPLO", "COMPLETO", "SÓ O PÃO"]), ("SALGADO", "#c98f4a", "#3a2010", ["COXINHA", "KIBE", "EMPADA", "ESFIHA"]), ("BAHIA", "#2f7f86", "#fbe6b0", ["ACARAJÉ", "ABARÁ", "VATAPÁ", "BOLINHO"]), ("CHINA", "#8a1c1c", "#f0c840", ["ROLINHO", "MACARRÃO", "FRANGO", "ARROZ"])]


def menus():
    for k, (n, fu, tx, it) in enumerate(MENUS):
        W, H = 1280, 360; a = grad(W, H, ImageOps.colorize(Image.new("L", (1, 1), 128), "#ffffff", "#ffffff").getpixel((0, 0)), (255, 255, 255)); im = Image.new("RGB", (W, H), fu); d = ImageDraw.Draw(im); d.rectangle((0, 0, 420, H), fill=tx); f = fo("LuckiestGuy.ttf" if k % 3 == 0 else "AlfaSlabOne.ttf" if k % 3 == 1 else "Pacifico.ttf", 120); t = n if k % 3 != 2 else n.capitalize()
        while f.getbbox(t)[2] > 370: f = fo(os.path.basename(f.path), f.size - 6)
        meio(d, (210, 170), t, f, fu)
        for i in range(4):
            x, y = 470 + (i // 2) * 410, 60 + (i % 2) * 130; d.text((x, y), it[i], font=fo("Oswald.ttf", 50), fill=tx); d.text((x + 360, y), "0,09", font=fo("Oswald.ttf", 50), fill=tx, anchor="ra"); d.line((x, y + 74, x + 360, y + 74), fill=tx, width=2)
        d.text((470, 306), "SENHA 009 — AGUARDE SER CHAMADO", font=fo("BarlowCondensed-SemiBold.ttf", 30), fill=tx); papel(im, 5, 14).save(T + "sho_menu_%02d.jpg" % (k + 1), quality=90)


def cartazes():
    W, H = 720, 1080
    def base(c0, c1): return Image.fromarray(grad(W, H, c0, c1).astype("uint8"))
    def fecha(im, d, tit, sub, cor, k, fn="Limelight.ttf"):
        f = fo(fn, 96)
        while max(f.getbbox(l)[2] for l in tit.split("\n")) > W - 120 or f.size > 88: f = fo(fn, f.size - 4)
        meio(d, (W / 2, 862 if "\n" in tit else 890), tit, f, cor, spacing=4); meio(d, (W / 2, 1004), sub, fo("CormorantGaramond-Italic.ttf", 34), cor); d.rectangle((22, 22, W - 22, H - 22), outline=cor, width=3); im = papel(im, 12, 22); im.save(T + "sho_cine_%d.jpg" % k, quality=91)
    im = base((238, 190, 110), (222, 120, 70)); d = ImageDraw.Draw(im); d.ellipse((230, 150, 490, 410), fill="#f7e6b0")      # Domingo outra vez
    for i, (x, h) in enumerate(((40, 380), (190, 470), (350, 420), (520, 520))): d.rectangle((x, 780 - h, x + 140, 780), fill="#5a3a3a"); [d.rectangle((x + 16 + c * 40, 780 - h + 22 + l * 50, x + 38 + c * 40, 780 - h + 50 + l * 50), fill="#f2c86a" if (i, l, c) == (1, 4, 1) else "#472c2e") for l in range(int(h / 50) - 1) for c in range(3)]
    d.rectangle((0, 780, W, H), fill="#3a2426"); fecha(im, d, "DOMINGO\nOUTRA VEZ", "Ela pôs a mesa. De novo.", "#f7e6b0", 1)
    im = base((40, 70, 96), (214, 190, 150)); d = ImageDraw.Draw(im); d.rectangle((0, 640, W, H), fill="#cdb084")      # Maré alta, mar nenhum
    for i in range(9): y = 660 + i * 34; d.line([(x, y + 7 * math.sin(x * 0.02 + i)) for x in range(0, W, 12)], fill="#b4946a", width=4)
    d.polygon(((300, 640), (420, 640), (398, 250), (322, 250)), fill="#e9e0cc"); [d.polygon(((306 + k * 5, 560 - k * 100), (414 - k * 5, 560 - k * 100), (411 - k * 5, 510 - k * 100), (309 + k * 5, 510 - k * 100)), fill="#a83a30") for k in range(3)]; d.rectangle((318, 200, 402, 250), fill="#23303a"); d.polygon(((310, 200), (410, 200), (360, 150)), fill="#a83a30"); fx = Image.new("L", (W, H), 0); ImageDraw.Draw(fx).polygon(((400, 214), (400, 238), (W, 330), (W, 120)), fill=150); im.paste(Image.new("RGB", (W, H), "#fbeeb8"), (0, 0), fx.filter(ImageFilter.GaussianBlur(9))); d = ImageDraw.Draw(im); fecha(im, d, "MARÉ ALTA,\nMAR NENHUM", "Ele anotou cada onda que não veio.", "#23303a", 2, "Oswald.ttf")
    im = base((70, 16, 24), (24, 8, 12)); d = ImageDraw.Draw(im)      # O hóspede
    for i in range(9): m = 30 + i * 34; d.rectangle((m, m * 0.9 + 40, W - m, 800 - m * 0.55), outline=(150 - i * 9, 70 - i * 4, 50 - i * 3), width=5)
    d.rectangle((316, 330, 404, 640), fill="#0c0406"); d.ellipse((384, 480, 394, 490), fill="#e0b050"); fecha(im, d, "O HÓSPEDE", "Saída não disponível.", "#e8c078", 3)
    im = base((226, 200, 206), (150, 110, 128)); d = ImageDraw.Draw(im); cx = W // 2      # A de corda
    d.ellipse((cx - 210, 640, cx + 210, 720), fill="#5a3a48"); d.polygon(((cx - 170, 480), (cx + 170, 480), (cx + 60, 410), (cx - 60, 410)), fill="#f6e6e8"); d.polygon(((cx - 40, 420), (cx + 40, 420), (cx + 30, 310), (cx - 30, 310)), fill="#d88a98"); d.ellipse((cx - 34, 232, cx + 34, 312), fill="#f3e4da"); d.ellipse((cx - 18, 206, cx + 18, 244), fill="#3a2020"); d.line((cx - 26, 330, cx - 96, 250, cx - 20, 190), fill="#f3e4da", width=15, joint="curve"); d.line((cx + 26, 330, cx + 96, 250, cx + 20, 190), fill="#f3e4da", width=15, joint="curve"); d.line((cx - 6, 480, cx - 4, 668), fill="#f3e4da", width=20); d.line((cx + 14, 480, cx + 74, 560, cx + 10, 600), fill="#f3e4da", width=17, joint="curve")
    d.line((cx + 36, 372, cx + 120, 372), fill="#c49a45", width=12); d.ellipse((cx + 112, 330, cx + 176, 372), outline="#c49a45", width=12); d.ellipse((cx + 112, 372, cx + 176, 414), outline="#c49a45", width=12); fecha(im, d, "A DE CORDA", "Dance até ela dormir.", "#3a2028", 4)


def faixas():
    for k, (t, sub, fu, co) in enumerate((("TUDO\nDEVE\nFICAR", "LIQUIDAÇÃO\nTOTAL", "#a8322e", "#fbe6c0"), ("VAGAS\nABERTAS", "TODOS OS\nSETORES\n\nTRAGA\nO SEU\nNOME", "#2f7f86", "#fbf3dc"))):
        W, H = 640, 1920; im = Image.new("RGB", (W, H), fu); d = ImageDraw.Draw(im); d.rectangle((34, 34, W - 34, H - 34), outline=co, width=7)
        f = fo("AlfaSlabOne.ttf", 190)
        while max(f.getbbox(l)[2] for l in t.split("\n")) > W - 130: f = fo("AlfaSlabOne.ttf", f.size - 6)
        meio(d, (W / 2, 560), t, f, co, spacing=18); d.line((140, 1010, W - 140, 1010), fill=co, width=8); meio(d, (W / 2, 1400), sub, fo("Oswald.ttf", 104), co, spacing=16); papel(im, 8, 26).save(T + "sho_faixa_%d.jpg" % (k + 1), quality=90)


def mural():
    """a parede alta do átrio: um campo pintado, e gente de sacola indo para ele, sem rosto"""
    W, H = 4096, 896; a = grad(W, H, (96, 152, 196), (236, 226, 196)); a += (ruido(H, W, 300) - 0.5)[..., None] * 18; im = img(a); nv = Image.new("L", (W, H), 0); d = ImageDraw.Draw(nv)
    for i in range(15):
        cx, cy, s = g.integers(0, W), g.integers(20, 360), g.uniform(50, 110)
        for k in range(8): x, y, q = cx + g.normal(0, s * 1.7), cy + g.normal(0, s * 0.25), s * g.uniform(0.3, 0.7); d.ellipse((x - q * 1.6, y - q * 0.5, x + q * 1.6, y + q * 0.5), fill=int(g.integers(150, 235)))
    im.paste(Image.new("RGB", (W, H), "#f6f2e6"), (0, 0), nv.filter(ImageFilter.GaussianBlur(7))); d = ImageDraw.Draw(im)
    for y0, am, c in ((560, 46, "#a9bf8a"), (640, 60, "#86a765"), (720, 40, "#648a4a")): d.polygon([(0, H)] + [(x, y0 + am * math.sin(x * 0.0021 + y0) + am * 0.4 * math.sin(x * 0.006 + y0 * 2)) for x in range(0, W + 16, 16)] + [(W, H)], fill=c)
    cores = ["#a8322e", "#2f4a6a", "#d8a233", "#6a4a7a", "#3f7a6a", "#c86a3a", "#4a4a50"]
    for i in range(34):      # a fila anda para a direita e diminui
        t = i / 33; x = 160 + 3300 * (1 - (1 - t) ** 1.35); s = 250 * (1 - t) + 62 * t; y = 872 - 170 * t; c = cores[i % 7]; c2 = cores[(i * 3 + 2) % 7]; b = s * 0.13; ab = s * 0.09 * (1 if i % 2 else -1)
        d.line((x, y - s * 0.46, x - ab, y), fill="#2a2a30", width=max(2, int(s * 0.075))); d.line((x, y - s * 0.46, x + ab, y), fill="#2a2a30", width=max(2, int(s * 0.075))); d.rounded_rectangle((x - b, y - s * 0.86, x + b, y - s * 0.40), int(b * 0.6), fill=c); d.ellipse((x - s * 0.075, y - s * 1.05, x + s * 0.075, y - s * 0.87), fill="#ecd9c0"); d.line((x + b * 0.7, y - s * 0.76, x + s * 0.17, y - s * 0.44), fill=c, width=max(2, int(s * 0.05)))
        if i % 3 != 1: d.rectangle((x + s * 0.10, y - s * 0.42, x + s * 0.25, y - s * 0.22), fill=c2)
    c = (3700, 640); d.ellipse((c[0] - 22, c[1] - 40, c[0] + 22, c[1] + 36), fill="#f4efdc"); d.ellipse((c[0] - 13, c[1] - 30, c[0] + 5, c[1] + 10), fill="#fffdf2")      # o casulo, no fim da fila
    a = np.asarray(im).astype(float); a += (ruido(H, W, 3) - 0.5)[..., None] * 13
    for y in range(0, H, 128): a[y:y + 4] -= 9; a[y + 4:y + 7] += 5
    for x in range(0, W, 512): a[:, x:x + 3] -= 14
    img(a).save(T + "sho_mural.jpg", quality=90)


def grade():
    """porta de enrolar vazada: elos de aço em tijolinho, 0,32 m por repetição"""
    W = 512; im = Image.new("RGBA", (W, W), (0, 0, 0, 0)); d = ImageDraw.Draw(im)
    for l in range(8):
        y = l * 64 + 32
        for dy, c in ((-6, 92), (-3, 176), (0, 214), (3, 150), (6, 88)): d.line((0, y + dy, W, y + dy), fill=(c, c + 3, c + 7, 255), width=3)
        for k in range(5):
            x = k * 128 + (64 if l % 2 else 0)
            for dx, c in ((-7, 84), (-4, 150), (0, 200), (4, 140), (7, 80)): d.line((x + dx, y, x + dx, y + 64), fill=(c, c + 3, c + 6, 255), width=4)
            d.ellipse((x - 13, y - 11, x + 13, y + 11), fill=(188, 191, 196, 255), outline=(82, 84, 88, 255), width=2)
    im.save(T + "grade_enrolar.png")


def fundos():
    """painéis do fundo das vitrines"""
    for k, (t, sub, c0, c1, tx) in enumerate((("OUTONO", "coleção de quem fica", (206, 132, 70), (120, 54, 34), "#fbe6c0"), ("NOVO DE NOVO", "chegou ontem, chega amanhã", (70, 120, 126), (28, 52, 64), "#f3e8cc"), ("SEU TAMANHO", "a gente já sabia", (214, 196, 170), (150, 122, 98), "#4a2a22"), ("LEVE A SUA", "de qualquer jeito é sua", (150, 60, 78), (70, 22, 38), "#f6dcc8"))):
        W, H = 1400, 900; im = img(grad(W, H, c0, c1)); d = ImageDraw.Draw(im); m = Image.new("L", (W, H), 0); e = ImageDraw.Draw(m)
        for i in range(26): x, y, s = g.integers(0, W), g.integers(0, H), g.uniform(40, 190); (e.ellipse((x - s, y - s, x + s, y + s), fill=int(g.integers(14, 46))) if k % 2 else e.polygon([(x + s * math.cos(q), y + s * math.sin(q)) for q in (0.3, 2.4, 4.5)], fill=int(g.integers(14, 46))))
        im.paste(Image.new("RGB", (W, H), tx), (0, 0), m); d = ImageDraw.Draw(im); f = fo("Limelight.ttf" if k % 2 == 0 else "AlfaSlabOne.ttf", 190)
        while f.getbbox(t)[2] > W - 160: f = fo(os.path.basename(f.path), f.size - 6)
        meio(d, (W / 2, 300), t, f, tx); meio(d, (W / 2, 450), sub, fo("CormorantGaramond-Italic.ttf", 72), tx); papel(im, 7, 16).save(T + "sho_fundo_%d.jpg" % (k + 1), quality=89)


def limpa(c):
    """corta a borda, onde ficam as letras do visor"""
    im = Image.open(c).convert("RGB"); w, h = im.size; return im.crop((int(w * 0.12), int(h * 0.13), int(w * 0.88), int(h * 0.87)))


def filme():
    """o que a câmera dela gravou (cinema, sala 2) e as trinta telas da segurança"""
    ordem = ["patio", "vila", "piscinas", "fliperama", "escola", "costas"]
    for k, n in enumerate(ordem):
        if not os.path.exists(CAP + n + ".jpg"): print("falta", n); continue
        im = ImageOps.autocontrast(ImageOps.fit(limpa(CAP + n + ".jpg"), (1024, 576)), (0, 0.4)); a = np.asarray(im).astype(float) / 255; a = a ** 0.66; l = a.mean(2, keepdims=True); a = a * 0.62 + l * 0.38; a = a * np.array([1.10, 1.0, 0.86]) + 0.03; a += (ruido(576, 1024, 1) - 0.5)[..., None] * 0.13; yy, xx = np.mgrid[-1:1:576j, -1:1:1024j]; a *= (1 - 0.42 * (xx ** 2 + yy ** 2))[..., None]
        b = np.asarray(img(a * 255).filter(ImageFilter.GaussianBlur(1.1))).astype(float)
        for i in range(9): x = g.integers(0, 1024); b[:, x:x + 1] += g.uniform(16, 46)
        for i in range(24): x, y = g.integers(4, 1020), g.integers(4, 570); b[y:y + g.integers(1, 4), x:x + g.integers(1, 5)] = g.choice([14, 236])
        img(b).save(T + "sho_fita_%d.jpg" % (k + 1), quality=88)
    fs = sorted(glob.glob(CAP + "cam_*.jpg")); mg = sorted(glob.glob(CAP + "mag_*.jpg")); W, H = 320, 240; at = Image.new("RGB", (W * 6, H * 5)); pos = {7: 0, 12: 1, 21: 2, 28: 3}; c = 0
    if not fs: return
    for k in range(30):
        q = mg[pos[k]] if k in pos and pos[k] < len(mg) else fs[c % len(fs)]; c += k not in pos; im = ImageOps.autocontrast(ImageOps.fit(limpa(q).convert("L"), (W, H)), 1); a = np.asarray(im).astype(float) / 255; a = (a ** 0.8 * 0.86 + 0.07) + (ruido(H, W, 1) - 0.5) * 0.12; a[::2] *= 0.80; a = a[..., None] * np.array([0.80, 1.0, 0.94]) * 255
        im = img(a); d = ImageDraw.Draw(im); d.text((10, 6), "CAM %02d" % (k + 1), font=fo("VCR_OSD_MONO_1.001.ttf", 20), fill="#dff4ec"); at.paste(im, ((k % 6) * W, (k // 6) * H))
    at.save(T + "sho_monitores.jpg", quality=88)


if __name__ == "__main__":
    if "filme" in sys.argv: filme()
    else: mapa(); menus(); cartazes(); faixas(); mural(); grade(); fundos(); filme()
