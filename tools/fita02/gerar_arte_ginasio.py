# -*- coding: utf-8 -*-
"""Faixas, papéis, livro da carta e tela do tablet do Ginásio (andar 12).  Saída: assets/fita02/ui/gin_*.jpg/png
  C:/Python312/python.exe tools/fita02/gerar_arte_ginasio.py"""
from PIL import Image, ImageDraw, ImageFont, ImageFilter
import numpy as np, os, math
R = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__)))); F = R + "/assets/fonts/"; UI = R + "/assets/fita02/ui/"; TX = R + "/assets/fita02/tex/"; g = np.random.default_rng(12)
def fo(n, t): return ImageFont.truetype(F + n, t)
def ruido(h, w, e): return np.asarray(Image.fromarray((g.random((h // e + 2, w // e + 2)) * 255).astype("uint8")).resize((w, h), 3)) / 255.0
def cabe(d, t, fn, larg, tam):
    while tam > 10 and d.textlength(t, font=fo(fn, tam)) > larg: tam -= 2
    return fo(fn, tam)
def gasta(im, f=16, manchas=5):
    a = np.asarray(im).astype(float); h, w = a.shape[:2]; a += (ruido(h, w, 90) - 0.5)[..., None] * f * 1.6 + (ruido(h, w, 4) - 0.5)[..., None] * f * 0.6
    for _ in range(manchas): x, y, r = g.integers(0, w), g.integers(0, h), g.integers(30, 120); yy, xx = np.ogrid[:h, :w]; a -= 16 * np.clip(1 - np.hypot(xx - x, yy - y) / r, 0, 1)[..., None]
    return Image.fromarray(np.clip(a, 0, 255).astype("uint8"))

# faixas de patrocínio: vinil com ilhós, 3 x 1
def faixa(n, fundo, linhas, risco=None):
    W, H = 1200, 720; im = Image.new("RGB", (W, H), fundo); d = ImageDraw.Draw(im)
    if risco: d.polygon([(0, H), (0, H * 0.72), (W, H * 0.40), (W, H * 0.58), (0, H * 0.93)], fill=risco)
    y = 70
    for t, fn, tam, cor in linhas: f = cabe(d, t, fn, W - 120, tam); b = d.textbbox((0, 0), t, font=f); d.text(((W - b[2] + b[0]) / 2 - b[0], y - b[1]), t, font=f, fill=cor); y += b[3] - b[1] + 46
    im = gasta(im, 12); d = ImageDraw.Draw(im)
    for x in range(36, W, 188):
        for yy in (26, H - 26): d.ellipse((x - 13, yy - 13, x + 13, yy + 13), fill="#8a8d90"); d.ellipse((x - 6, yy - 6, x + 6, yy + 6), fill="#1a1a1a")
    for _ in range(5): x = int(g.integers(0, W)); d.line((x, 0, x + int(g.integers(-40, 40)), H), fill=tuple(int(c * 0.86) for c in im.getpixel((min(W - 1, x), 300))), width=2)
    im.save(UI + "gin_faixa_%d.jpg" % n, quality=88)
faixa(1, "#e8c23a", [("PADARIA DA AURORA", "AlfaSlabOne.ttf", 104, "#7a1f1a"), ("pão de todo dia", "Pacifico.ttf", 100, "#7a1f1a"), ("BLOCO F · TÉRREO", "Oswald.ttf", 78, "#3a2418")], "#f2dc7a")
faixa(2, "#1f3f6a", [("T.U.R.", "AlfaSlabOne.ttf", 190, "#f0ead8"), ("APOIA O ESPORTE", "Oswald.ttf", 110, "#f0ead8"), ("e quem sobra dele", "PatrickHand.ttf", 72, "#d0a840")], "#2c568c")
faixa(3, "#b8862c", [("BOTAS DE OURO", "AlfaSlabOne.ttf", 130, "#fff3d0"), ("PISE SEM MEDO", "Oswald.ttf", 130, "#3a2408"), ("não laváveis", "PatrickHand.ttf", 66, "#3a2408")], "#d8a83c")
faixa(4, "#8a2a2a", [("INTERCLASSES", "AlfaSlabOne.ttf", 130, "#f4e8d0"), ("CASA  ×  VISITANTE", "Oswald.ttf", 112, "#f4e8d0"), ("jogo único · sem volta", "PatrickHand.ttf", 80, "#f0c050")], "#a83a34")
faixa(5, "#2f6a50", [("REFÚGIO CIGARRA", "AlfaSlabOne.ttf", 116, "#f0ead8"), ("PRIMEIRA EXPEDIÇÃO", "Oswald.ttf", 104, "#f0ead8"), ("CINCO NA IDA", "Oswald.ttf", 104, "#e8c050")], "#3f8464")
faixa(6, "#d8d4c6", [("PGPM", "AlfaSlabOne.ttf", 210, "#2f6a78"), ("ENERGIA QUE FICA", "Oswald.ttf", 104, "#2f6a78")], "#b8d0d0")

# escalação do visitante
W, H = 1500, 900; im = Image.new("RGB", (W, H), "#16324e"); d = ImageDraw.Draw(im); d.rectangle((0, 0, W, 150), fill="#c0392b"); d.text((50, 16), "VISITANTE", font=fo("AlfaSlabOne.ttf", 88), fill="#f4ead2"); d.text((830, 52), "REFÚGIO CIGARRA", font=fo("Oswald.ttf", 62), fill="#f4ead2")
for i, (n, num, c, h) in enumerate((("JERICÓ", "10", "#5a5a3e", 1.0), ("SUNNY DANTAS", "7", "#8a6a34", 0.95), ("DOTTIR CANVAS", "1", "#4a5a6a", 0.91), ("KEVIN CARBALLO", "5", "#6a4a3a", 1.05), ("A CONFIRMAR", "?", None, 0.92))):
    x = 40 + i * 288; d.rectangle((x, 190, x + 264, 720), fill="#e8dfc6"); cx = x + 132; y1 = 712; a = 470 * h
    if c: d.ellipse((cx - 44, y1 - a, cx + 44, y1 - a + 108), fill="#2c2420"); d.rounded_rectangle((cx - 86, y1 - a + 118, cx + 86, y1), 34, fill=c); d.text((cx, y1 - a + 250), num, font=fo("AlfaSlabOne.ttf", 104), fill="#f4ead2", anchor="mm")
    else: d.text((cx, 460), "?", font=fo("AlfaSlabOne.ttf", 260), fill="#c8bda0", anchor="mm")
    d.text((cx, 768), n, font=cabe(d, n, "Oswald.ttf", 262, 48), fill="#f4ead2", anchor="mm")
if True: d.text((750, 846), "TITULARES TODOS. NÃO HÁ BANCO.", font=fo("Oswald.ttf", 44), fill="#d0b060", anchor="mm")
gasta(im, 14).save(UI + "gin_time.jpg", quality=90)

# prancheta do técnico
W, H = 1100, 820; im = Image.new("RGB", (W, H), "#24513c"); a = np.asarray(im).astype(float); a += (ruido(H, W, 60) - 0.5)[..., None] * 26; im = Image.fromarray(np.clip(a, 0, 255).astype("uint8")); d = ImageDraw.Draw(im); gz = "#eef0e4"; d.rectangle((60, 60, W - 60, 420), outline=gz, width=4); d.line((W / 2, 60, W / 2, 420), fill=gz, width=3); d.ellipse((W / 2 - 60, 180, W / 2 + 60, 300), outline=gz, width=3)
for x, y in ((250, 130), (210, 240), (260, 340), (380, 200)): d.line((x - 18, y - 18, x + 18, y + 18), fill=gz, width=6); d.line((x - 18, y + 18, x + 18, y - 18), fill=gz, width=6)
d.ellipse((900, 215, 940, 255), outline="#f0c050", width=6); d.line([(900, 236), (800, 236), (770, 150), (700, 130)], fill="#f0c050", width=4); d.text((660, 86), "ela", font=fo("Caveat.ttf", 54), fill="#f0c050")
for i, t in enumerate(("1º tempo:  a barraca do Jericó", "2º tempo:  a casa laranja", "prorrogação:  o placar")): d.text((80, 450 + i * 84), t, font=fo("Caveat.ttf", 72), fill=gz)
d.text((80, 710), "remontar igual. depois a foto.", font=fo("Caveat.ttf", 62), fill="#f0c050"); im.save(UI + "gin_prancheta.jpg", quality=91)

def papel(W, H, cor="#efe6cc"): return gasta(Image.new("RGB", (W, H), cor), 10, 3)
# diário do Jericó
im = papel(900, 1160); d = ImageDraw.Draw(im); [d.line((60, 170 + i * 62, 840, 170 + i * 62), fill="#c8bc9c", width=2) for i in range(16)]; f = fo("SpecialElite-Regular.ttf", 35); d.text((70, 70), "DIA 9", font=fo("SpecialElite-Regular.ttf", 64), fill="#2a2620")
for i, t in enumerate(("Oribela e Sunny saem amanhã para o leste.", "Dottir conta a gente toda noite:", "um, dois, três, quatro, cinco.", "Kevin diz que dá azar.", "", "Combinei o sinal com todos:", "três apitos, volta todo mundo.", "", "Dentro da barraca, sempre igual:", "lampião aceso, apito no mastro,", "duas canecas no caixote.", "A segunda é para quem vier conversar.")): d.text((70, 178 + i * 62), t, font=f, fill="#2a2620")
d.text((560, 1010), "Albert", font=fo("Caveat.ttf", 92), fill="#28324a"); d.text((70, 1050), "(Jericó, para o relatório)", font=fo("SpecialElite-Regular.ttf", 26), fill="#6a604c"); im.save(UI + "gin_dia9.jpg", quality=91)
# súmula
im = papel(960, 1240, "#f2efe2"); d = ImageDraw.Draw(im); d.rectangle((40, 40, 920, 1200), outline="#2a2a2a", width=4); d.rectangle((40, 40, 920, 150), fill="#2a2a2a"); d.text((480, 96), "SÚMULA DA PARTIDA", font=fo("Oswald.ttf", 66), fill="#f2efe2", anchor="mm"); f = fo("SpecialElite-Regular.ttf", 34); k = "#26241f"
for i, t in enumerate(("REGRA ÚNICA DA CASA", "", "O portão abre uma vez.", "Um fica e quatro saem,", "ou quatro ficam e um sai.", "", "Decide quem estiver do lado de fora", "quando apitarem três vezes.")): d.text((80, 200 + i * 56), t, font=fo("Oswald.ttf", 44) if i == 0 else f, fill="#a02a24" if i == 0 else k)
d.line((80, 670, 880, 670), fill=k, width=2); d.text((80, 700), "FICA + SAI = 5", font=fo("SpecialElite-Regular.ttf", 42), fill=k); d.text((80, 790), "COMO ELA CONTA:", font=f, fill=k); d.text((470, 764), "fica 1, saem 4", font=fo("Caveat.ttf", 68), fill="#28324a"); d.text((80, 890), "COMO FOI:", font=f, fill=k); d.line((330, 925, 860, 925), fill=k, width=3); d.text((80, 1060), "Corrigir no painel. O juiz confirma.", font=fo("SpecialElite-Regular.ttf", 30), fill="#6a604c"); im.save(UI + "gin_sumula.jpg", quality=91)

# o livro da carta: capa rosa, como no caderno dela
W, H = 1700, 1040; im = Image.new("RGB", (W, H), "#0b0a0c"); d = ImageDraw.Draw(im); d.rounded_rectangle((10, 10, W - 10, H - 10), 26, fill="#b04a74"); d.rounded_rectangle((22, 22, W - 22, H - 22), 20, fill="#c86a90"); d.rectangle((W / 2 - 34, 10, W / 2 + 34, H - 10), fill="#9a3e64")
for i in range(9): d.rounded_rectangle((46 + i * 3, 44 + i * 2, W - 46 - i * 3, H - 44 - i * 2), 8, fill=("#d8cca8", "#efe6cc")[i % 2])
pg = np.ones((H - 128, W // 2 - 80, 3)) * np.array([249, 243, 224.0]); h_, w_ = pg.shape[:2]; pg += (ruido(h_, w_, 120) - 0.5)[..., None] * 12 + (ruido(h_, w_, 3) - 0.5)[..., None] * 5; som = np.clip((np.arange(w_) - (w_ - 120)) / 120, 0, 1)[None, :, None] ** 2 * 52; e = Image.fromarray(np.clip(pg - som, 0, 255).astype("uint8")); dr = Image.fromarray(np.clip(pg[:, ::-1] - som[:, ::-1], 0, 255).astype("uint8")); im.paste(e, (80, 64)); im.paste(dr, (W // 2, 64)); im.save(UI + "gin_livro.jpg", quality=92)

# tela do tablet: vídeo do Carlito, a casa laranja no fim do gramado
W, H = 960, 640; a = np.zeros((H, W, 3)); y = np.linspace(0, 1, H)[:, None]; hz = 350; a[:hz] = np.array([138, 186, 214]); a[hz:] = np.array([104, 138, 66]); a += (ruido(H, W, 26) - 0.5)[..., None] * 26; im = Image.fromarray(np.clip(a, 0, 255).astype("uint8")); d = ImageDraw.Draw(im); d.rectangle((400, 250, 610, 392), fill="#d8782c"); d.polygon([(372, 252), (505, 160), (638, 252)], fill="#a8382a"); d.rectangle((486, 314, 526, 392), fill="#f0e4c8"); [d.rectangle((x, 286, x + 38, 324), fill="#f2e69a") for x in (424, 548)]; im = im.filter(ImageFilter.GaussianBlur(2.4)); d = ImageDraw.Draw(im); d.ellipse((38, 34, 64, 60), fill="#e04030"); d.text((80, 26), "REC", font=fo("VCR_OSD_MONO_1.001.ttf", 40), fill="#e04030"); d.text((36, 574), "3ª EXP. TESTE   C. PASCOAL", font=fo("VCR_OSD_MONO_1.001.ttf", 36), fill="#f0f0e8"); a = np.asarray(im).astype(float); a[::3] *= 0.84; Image.fromarray(a.astype("uint8")).save(UI + "gin_tablet.jpg", quality=90)

# sol de compensado
W = 700; im = Image.new("RGBA", (W, W), (0, 0, 0, 0)); d = ImageDraw.Draw(im)
for i in range(11): q = i * math.tau / 11; d.line((350 + 225 * math.cos(q), 350 + 225 * math.sin(q), 350 + 330 * math.cos(q), 350 + 330 * math.sin(q)), fill="#f0b62c", width=34)
d.ellipse((150, 150, 550, 550), fill="#f4cc3a", outline="#d8a024", width=14); [d.ellipse((x - 24, 290, x + 24, 338), fill="#2c2418") for x in (275, 425)]; d.arc((265, 300, 435, 450), 20, 160, fill="#2c2418", width=16); im.save(UI + "gin_sol.png"); print("ok")
