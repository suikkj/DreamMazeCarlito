# -*- coding: utf-8 -*-
"""Arte nova da Vila (andar 1).  Saida: assets/fita02/tex/vila_*.jpg|png
  C:/Python312/python.exe tools/fita02/gerar_arte_vila2.py [grupos]     numeros becos cartazes letreiros orcamento contrato papel sombra"""
from PIL import Image, ImageDraw, ImageFont, ImageFilter
from scipy import ndimage as nd
import numpy as np, os, math, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from gerar_arte_piscinas import fo, rgb, img, passo, ruido, gasta, T
PI, TAU = math.pi, math.tau
SE, OS, BC, AS_, RB, PH = "SpecialElite-Regular.ttf", "Oswald.ttf", "BarlowCondensed-SemiBold.ttf", "AlfaSlabOne.ttf", "ReenieBeanie.ttf", "PatrickHand.ttf"


def papel(W, H, cor, sem, forca=1.0):
    a = np.array(rgb(cor), float) + (ruido(H, W, 180, sem)[..., None] - 0.5) * 42 * forca + (ruido(H, W, 5, sem + 1, 2)[..., None] - 0.5) * 16 * forca; yy, xx = np.mgrid[0:H, 0:W]; b = np.minimum(np.minimum(xx, W - xx), np.minimum(yy, H - yy)) / 70.0
    a *= (1 - 0.20 * np.exp(-b))[..., None]; m = passo(ruido(H, W, 240, sem + 5, 3), 0.64, 0.72)[..., None]; return img(a * (1 - 0.10 * m * forca))
def cabe(d, xy, t, f, tam, larg, cor, an="mm"):
    while fo(f, tam).getlength(t) > larg: tam -= 2
    d.text(xy, t, font=fo(f, tam), fill=cor, anchor=an); return tam


def numeros():
    """32 chapinhas esmaltadas: 1 a 32 sem o 13 (que mora na avenida e fica na ultima casa do atlas)"""
    ns = [n for n in range(1, 33) if n != 13][:31] + [13]; w, h = 256, 192; at = Image.new("RGBA", (8 * w, 4 * h), (0, 0, 0, 0))
    for i, n in enumerate(ns):
        c = Image.new("RGB", (w, h), rgb("16345e")); d = ImageDraw.Draw(c); d.rounded_rectangle([12, 12, w - 12, h - 12], 18, outline=(236, 234, 222), width=6); d.text((w / 2, h / 2 + 2), str(n), font=fo(OS, 122), fill=(240, 238, 226), anchor="mm"); yy, xx = np.mgrid[0:h, 0:w]; b = np.minimum(np.minimum(xx, w - xx), np.minimum(yy, h - yy)) / 30.0; l = passo(ruido(h, w, 26, 300 + i, 4) + 0.42 * np.exp(-b * 1.4), 0.86, 0.94)[..., None]; q = np.asarray(c).astype(float) * (0.90 + 0.16 * ruido(h, w, 80, 330 + i))[..., None]; c = img(q * (1 - l) + np.array([96, 54, 34.0]) * l); d = ImageDraw.Draw(c); [d.ellipse([x - 7, h / 2 - 7, x + 7, h / 2 + 7], fill=(150, 146, 134)) for x in (24, w - 24)]
        m = Image.new("L", (w, h), 0); ImageDraw.Draw(m).rounded_rectangle([4, 4, w - 4, h - 4], 24, fill=255); at.paste(c, (i % 8 * w, i // 8 * h), m)
    at.save(T + "vila_numeros.png")


def becos():
    ns = ["BECO DO FERRO", "BECO DA BADALADA", "TRAVESSA DO SINO", "BECO QUE MUDA", "RUA DE DENTRO", "BECO DO PRIMEIRO", "BECO SEM VIZINHO", "AVENIDA"]; w, h = 1024, 256; at = Image.new("RGB", (2 * w, 4 * h))
    for i, n in enumerate(ns): c = Image.new("RGB", (w, h), rgb("eeeadb")); d = ImageDraw.Draw(c); d.rectangle([14, 14, w - 14, h - 14], outline=rgb("1c1a18"), width=9); cabe(d, (w / 2, h / 2 + 2), n, OS, 134, w - 120, rgb("1c1a18")); at.paste(gasta(c, 340 + i), (i % 2 * w, i // 2 * h))
    at.save(T + "vila_becos.jpg", quality=90)


def cartazes():
    w, h = 640, 960; at = Image.new("RGB", (4 * w, 2 * h)); pt, vm, az, vd = rgb("1c1816"), rgb("a02a20"), rgb("1f3f6a"), rgb("2c5a40")
    def base(i, cor): c = papel(w, h, cor, 400 + i); return c, ImageDraw.Draw(c)
    def janela(d, x, y, s, cor, fundo): d.rectangle([x, y, x + s, y + s * 1.35], fill=cor, outline=fundo, width=int(s * 0.07)); d.line([x + s / 2, y, x + s / 2, y + s * 1.35], fill=fundo, width=int(s * 0.05)); d.line([x, y + s * 0.67, x + s, y + s * 0.67], fill=fundo, width=int(s * 0.05))
    L = []
    c, d = base(0, "e2d2a4"); cabe(d, (w / 2, 120), "JANELA APAGADA", OS, 96, 560, vm); [janela(d, 110 + 150 * k, 240, 110, rgb("e8a83a") if k != 1 else rgb("26221e"), pt) for k in range(3)]; d.multiline_text((w / 2, 560), "é janela sem ninguém.\nMULTA NA PORTA.", font=fo(BC, 72), fill=pt, anchor="mm", align="center", spacing=18); d.multiline_text((w / 2, 800), "Janela acesa sem ninguém\nestá dentro do regulamento.", font=fo(SE, 34), fill=pt, anchor="mm", align="center", spacing=12); L.append(c)
    c, d = base(1, "d8c49a"); cabe(d, (w / 2, 120), "ALUGA-SE", AS_, 110, 560, pt); d.multiline_text((w / 2, 380), "casa mobiliada\nluz já acesa\nmesa já posta\nmorador incluso", font=fo(SE, 58), fill=pt, anchor="mm", align="center", spacing=20); d.line([90, 610, 550, 610], fill=vm, width=6); d.multiline_text((w / 2, 740), "tratar na torre,\nentre uma badalada\ne outra", font=fo(SE, 44), fill=vm, anchor="mm", align="center", spacing=14); L.append(c)
    c, d = base(2, "e4dcc0"); d.ellipse([200, 90, 440, 330], fill=rgb("f0c84a")); d.rectangle([276, 322, 364, 392], fill=rgb("8a8678")); [d.line([276, 340 + 16 * k, 364, 334 + 16 * k], fill=pt, width=4) for k in range(3)]; cabe(d, (w / 2, 480), "ESTRELAS", OS, 130, 560, az); d.multiline_text((w / 2, 640), "40 WATTS\nTROCA POR CONTA DA CASA", font=fo(BC, 56), fill=pt, anchor="mm", align="center", spacing=16); d.multiline_text((w / 2, 830), "Se uma apagar, não faça pedido.\nAvise.", font=fo(SE, 38), fill=vm, anchor="mm", align="center", spacing=12); L.append(c)
    c, d = base(3, "b8302a"); d.multiline_text((w / 2, 220), "BATEU O SINO,\nFIQUE ONDE\nESTÁ", font=fo(OS, 96), fill=(240, 230, 206), anchor="mm", align="center", spacing=6); d.pieslice([200, 420, 440, 700], 180, 360, fill=(240, 230, 206)); d.rectangle([190, 556, 450, 590], fill=(240, 230, 206)); d.ellipse([296, 580, 344, 628], fill=(240, 230, 206)); d.multiline_text((w / 2, 790), "A CASA ESPERA VOCÊ SAIR.\nA CASA SEMPRE ESPERA.", font=fo(BC, 50), fill=(240, 230, 206), anchor="mm", align="center", spacing=14); L.append(c)
    c, d = base(4, "e6dcc2"); cabe(d, (w / 2, 110), "PROCURA-SE", AS_, 96, 560, vm); d.rectangle([150, 200, 490, 600], fill=rgb("cbbf9e"), outline=pt, width=6); d.rectangle([246, 300, 394, 600], fill=rgb("2a2622")); d.multiline_text((w / 2, 690), "O MORADOR DA CASA 13", font=fo(BC, 62), fill=pt, anchor="mm"); d.multiline_text((w / 2, 810), "saiu sem abrir a porta.\nVisto pela última vez: amanhã.", font=fo(SE, 36), fill=pt, anchor="mm", align="center", spacing=14); L.append(c)
    c, d = base(5, "d6dcc8"); cabe(d, (w / 2, 130), "VAGA ABERTA", OS, 116, 560, vd); cabe(d, (w / 2, 280), "VIZINHO", AS_, 100, 520, pt); d.multiline_text((w / 2, 520), "Não precisa experiência.\nNão precisa bater.\nPrecisa estar na janela\nquando alguém passar.", font=fo(SE, 44), fill=pt, anchor="mm", align="center", spacing=18); d.multiline_text((w / 2, 800), "Paga-se em jantar.", font=fo(BC, 62), fill=vm, anchor="mm"); L.append(c)
    c, d = base(6, "e8d6b0"); cabe(d, (w / 2, 120), "GRANDE BAILE", AS_, 92, 560, az); cabe(d, (w / 2, 230), "NA AVENIDA", OS, 84, 560, az); [d.line([60 + 130 * k, 330, 125 + 130 * k, 380], fill=pt, width=3) or d.ellipse([112 + 130 * k, 376, 138 + 130 * k, 402], fill=rgb(("c83a2a", "e8b03a", "3a7a5a", "2f5f9a")[k])) for k in range(4)]; d.multiline_text((w / 2, 560), "SÁBADO", font=fo(OS, 130), fill=vm, anchor="mm"); d.multiline_text((w / 2, 770), "e no sábado seguinte.\nE no mesmo sábado.", font=fo(SE, 46), fill=pt, anchor="mm", align="center", spacing=14); L.append(c)
    c, d = base(7, "ece4d0"); d.multiline_text((w / 2, 400), "aqui\nnão tem\nninguém", font=fo(SE, 104), fill=pt, anchor="mm", align="center", spacing=22); d.text((w - 90, 800), "ass.: ninguém", font=fo(RB, 84), fill=az, anchor="rm"); L.append(c)
    for i, c in enumerate(L):
        a = np.asarray(c).astype(float); r = passo(ruido(h, w, 120, 460 + i, 5), 0.66, 0.70)[..., None]; a = a * (1 - 0.30 * r) + np.array([210, 200, 176.0]) * 0.30 * r; [a.__setitem__((slice(None), slice(x, x + 3)), a[:, x:x + 3] * 0.86) for x in (w // 2,)]; [a.__setitem__(slice(y, y + 3), a[y:y + 3] * 0.88) for y in (h // 3, 2 * h // 3)]; at.paste(img(a), (i % 4 * w, i // 4 * h))
    at.save(T + "vila_cartazes.jpg", quality=90)


def letreiros():
    """letras de folha de ouro com sombra, para a testeira das vitrines"""
    ns = [("PADARIA", AS_), ("RELOJOARIA", AS_), ("ALFAIATE", AS_), ("ARMAZÉM", AS_)]; w, h = 1536, 256; at = Image.new("RGBA", (w, 4 * h), (0, 0, 0, 0))
    for i, (n, f) in enumerate(ns):
        m = Image.new("L", (w, h), 0); d = ImageDraw.Draw(m); t = 170
        while fo(f, t).getlength(n) + 26 * (len(n) - 1) > w - 120: t -= 2
        x = (w - fo(f, t).getlength(n) - 26 * (len(n) - 1)) / 2
        for ch in n: d.text((x, h / 2 + 4), ch, font=fo(f, t), fill=255, anchor="lm"); x += fo(f, t).getlength(ch) + 26
        a = np.asarray(m) / 255.0; s = np.roll(np.roll(a, 9, 0), 9, 1); yy = np.mgrid[0:h, 0:w][0] / h; ouro = np.stack([236 - 60 * yy, 190 - 66 * yy, 92 - 44 * yy], -1) + (ruido(h, w, 14, 480 + i, 3)[..., None] - 0.5) * 60; gst = passo(ruido(h, w, 40, 490 + i, 4), 0.70, 0.76); al = a * (1 - 0.75 * gst); c = ouro * al[..., None] + np.array([22, 12, 8.0]) * (1 - al[..., None]); al2 = np.maximum(al, s * 0.75 * (1 - al)); at.paste(Image.fromarray(np.dstack([np.clip(c, 0, 255), al2 * 255]).astype("uint8"), "RGBA"), (0, i * h))
    at.save(T + "vila_letreiros.png")


def orcamento():
    W, H = 1100, 1500; c = papel(W, H, "e6dfc8", 500); d = ImageDraw.Draw(c); az = (40, 66, 110); [d.line([70, 70 + 38 * k, W - 70, 70 + 38 * k], fill=(176, 190, 196), width=1) for k in range(37)]; [d.line([70 + 38 * k, 70, 70 + 38 * k, H - 74], fill=(176, 190, 196), width=1) for k in range(26)]
    d.text((W / 2, 130), "ORÇAMENTO DA VILA", font=fo(OS, 82), fill=az, anchor="mm"); d.text((W / 2, 205), "obra 1 · dentro do galpão · sem alvará de fora", font=fo(SE, 34), fill=(90, 70, 60), anchor="mm"); y = 290
    for a, b in (("Tijolo preto, vitrificado", "412.000 un."), ("Janela com luz", "1.204 un."), ("Lâmpada para janela", "1.204 un."), ("Morador para janela", "0 un.  (a contratar)"), ("Mesa posta", "61 un."), ("Elevador de casa", "32 un."), ("Sino", "1 un."), ("Porta sem maçaneta", "1 un.  (pedido do nº 13)"), ("Céu, primeira demão", "214 latas"), ("Céu, segunda demão", "cancelada"), ("Estrela de 40 W", "548 un."), ("Lado de fora", "não consta")):
        d.text((96, y), a, font=fo(SE, 42), fill=(40, 34, 32)); d.text((W - 96, y), b, font=fo(SE, 42), fill=(40, 34, 32), anchor="ra"); x = 96 + fo(SE, 42).getlength(a) + 14
        while x < W - 110 - fo(SE, 42).getlength(b): d.ellipse([x, y + 34, x + 4, y + 38], fill=(120, 110, 100)); x += 16
        y += 82
    d.ellipse([82, 290 + 82 * 8 - 14, W - 82, 290 + 82 * 8 + 62], outline=(176, 40, 32), width=5); d.text((W - 120, H - 150), "é tinta?", font=fo(RB, 120), fill=(176, 40, 32), anchor="rm"); c.save(T + "vila_orcamento.jpg", quality=91)


def contrato():
    W, H = 1100, 1500; c = papel(W, H, "e2d6b4", 520, 1.3); d = ImageDraw.Draw(c); pt = (38, 30, 28); d.text((W / 2, 130), "CONTRATO DE MORADIA", font=fo(OS, 84), fill=pt, anchor="mm"); d.text((W / 2, 214), "via do morador", font=fo(SE, 36), fill=(120, 40, 34), anchor="mm"); y = 300
    for t in ("Cargo: PRIMEIRO.", "Lugar: esta casa, esta mesa, esta cadeira.", "", "O PRIMEIRO se compromete a:", "1. manter a luz acesa;", "2. pôr a mesa para dois;", "3. não perguntar pelo segundo;", "4. ficar na janela quando passar gente.", "", "Prazo: até chegar o próximo.", "Pagamento: companhia.", "", "O nome do morador será recolhido na", "assinatura e não será devolvido."): d.text((110, y), t, font=fo(SE, 43), fill=pt); y += 62 if t else 34
    d.line([150, 1290, 700, 1290], fill=pt, width=3); g = np.random.default_rng(3); p = [(180 + 9 * i + 6 * math.sin(i * 0.9), 1262 + 26 * math.sin(i * 1.7) * math.cos(i * 0.31)) for i in range(48)]; d.line(p, fill=(28, 44, 104), width=6, joint="curve"); d.line([(x + g.normal(0, 3), yq + 10 * math.sin(i)) for i, (x, yq) in enumerate(p)], fill=(28, 44, 104), width=9, joint="curve"); d.text((424, 1330), "(ilegível)", font=fo(SE, 32), fill=(120, 110, 100), anchor="mm")
    s = Image.new("RGBA", (420, 420), (0, 0, 0, 0)); e = ImageDraw.Draw(s); e.ellipse([20, 20, 400, 400], outline=(168, 36, 30, 210), width=12); e.ellipse([52, 52, 368, 368], outline=(168, 36, 30, 210), width=4); e.text((210, 180), "VAGA", font=fo(OS, 96), fill=(168, 36, 30, 210), anchor="mm"); e.text((210, 268), "PREENCHIDA", font=fo(OS, 58), fill=(168, 36, 30, 210), anchor="mm"); s = s.rotate(14, Image.BICUBIC); c.paste(s, (640, 1010), s); c.save(T + "vila_contrato.jpg", quality=91)


def folha_corrida():
    """papel continuo das maquinas: repete a cada 2048 px (2,4 m por 0,30 m de largura = 1:8)"""
    W, H = 512, 4096; a = np.array([228, 219, 194.0]) + (np.asarray(papel(W, H, "e4dbc2", 540, 0.4)).astype(float) - np.array(rgb("e4dbc2"))) * 0.6; c = img(a); d = ImageDraw.Draw(c); f = fo(SE, 30); g = np.random.default_rng(12); y = 20; k = 0
    while y < H - 34:
        t = "a vila está em ordem."; r = g.random()
        if r < 0.10: t = "a vila esta em ordem,"
        elif r < 0.18: t = "a vila estáa em ordem."
        elif r < 0.24: t = "avilaestáemordem."
        elif k % 41 == 29: t = "a vila está em ordem?"
        x = 58
        for ch in t: d.text((x + g.normal(0, 0.5), y + g.normal(0, 0.9)), ch, font=f, fill=tuple(int(v) for v in np.array([44, 38, 40]) + g.integers(0, 40))); x += f.getlength(ch) + 1.5
        y += 40; k += 1
    for yy in range(18, H, 64): [d.ellipse([x - 7, yy - 7, x + 7, yy + 7], fill=(70, 60, 50)) for x in (22, W - 22)]
    c.save(T + "vila_papel.jpg", quality=88)


def sombra():
    """sombra de alguem sentado, projetada na parede: cabeca, pescoco e ombros, sem bracos. 0 de frente, 1 olhando para a porta, 2 mais perto"""
    W, H = 768, 1024
    for i, (cx, cy, rx, ry, viro, esc) in enumerate(((384, 300, 92, 118, 0, 1.0), (372, 300, 100, 114, 1, 1.0), (392, 236, 112, 142, 0, 1.22))):
        m = Image.new("L", (W, H), 0); d = ImageDraw.Draw(m); d.ellipse([cx - rx, cy - ry, cx + rx, cy + ry], fill=255)
        if viro: d.polygon([(cx - rx + 8, cy - 6), (cx - rx - 26, cy + 26), (cx - rx + 10, cy + 40)], fill=255); d.ellipse([cx - 40, cy + 30, cx + 60, cy + ry + 14], fill=255)
        e = esc; d.rectangle([cx - 40 * e, cy + ry - 26, cx + 40 * e, cy + ry + 90 * e], fill=255); y0 = cy + ry + 60 * e; p = [(cx - 40 * e, y0 - 24)] + [(cx - 40 * e - 150 * e * math.sin(t * PI / 2) ** 0.8, y0 + 70 * e * (1 - math.cos(t * PI / 2))) for t in np.linspace(0, 1, 12)] + [(cx - 170 * e, H)] + [(cx + 170 * e, H)] + [(cx + 40 * e + 150 * e * math.sin(t * PI / 2) ** 0.8, y0 + 70 * e * (1 - math.cos(t * PI / 2))) for t in np.linspace(1, 0, 12)] + [(cx + 40 * e, y0 - 24)]; d.polygon(p, fill=255)
        a = nd.gaussian_filter(np.asarray(m).astype(float), 13) / 255.0; yy = np.mgrid[0:H, 0:W][0] / H; a *= 1 - passo(yy, 0.86, 1.0); out = np.zeros((H, W, 4), "uint8"); out[..., :3] = (10, 8, 12); out[..., 3] = np.clip(a * 214, 0, 255); Image.fromarray(out, "RGBA").save(T + "vila_sombra_%d.png" % i)


def casa():
    """a casa laranja, a oleo, de fim de tarde: porta aberta e uma luz de tela na janela da esquerda"""
    W, H = 1200, 900; im = Image.new("RGB", (W, H)); d = ImageDraw.Draw(im); P = lambda a, b, t: tuple(int(x + (y - x) * t) for x, y in zip(rgb(a), rgb(b)))
    for y in range(H): d.line([0, y, W, y], fill=P("3a4a72", "e8a868", min(1, y / 520) ** 1.4))
    for cx, cy, rx, ry, c in ((220, 210, 190, 26, "d88a6a"), (420, 160, 150, 18, "b87a7a"), (930, 250, 230, 24, "e8b07a"), (760, 120, 170, 16, "8a7090")): d.ellipse([cx - rx, cy - ry, cx + rx, cy + ry], fill=rgb(c))
    x = np.linspace(0, W, 200); d.polygon([(0, H)] + [(a, 500 + 26 * math.sin(a / 190.0)) for a in x] + [(W, H)], fill=rgb("5a6a4a")); d.polygon([(0, H)] + [(a, 590 + 34 * math.sin(a / 260.0 + 1.4)) for a in x] + [(W, H)], fill=rgb("6f7f3e"))
    [d.ellipse([a - r, 520 - r * 1.3, a + r, 540 + r * 0.4], fill=rgb(c)) for a, r, c in ((110, 58, "34482e"), (190, 44, "3c5232"), (1060, 66, "33462c"), (1140, 50, "3e5434"))]
    d.polygon([(520, H), (760, H), (668, 690), (596, 690)], fill=rgb("b89a78"))
    d.rectangle([370, 420, 860, 700], fill=rgb("d8742a")); d.rectangle([740, 420, 860, 700], fill=rgb("a85222")); d.polygon([(330, 428), (610, 250), (900, 428)], fill=rgb("8a3026")); d.polygon([(610, 250), (900, 428), (740, 428)], fill=rgb("66221e")); d.rectangle([700, 262, 744, 340], fill=rgb("7a4438"))
    d.rectangle([594, 520, 672, 700], fill=rgb("1c1412")); d.polygon([(594, 520), (560, 534), (560, 716), (594, 700)], fill=rgb("e8dcb8")); d.rectangle([588, 514, 678, 522], fill=rgb("f0e4c4"))
    for x0, c, g in ((430, "7ab0e8", 1), (706, "2a2630", 0)): d.rectangle([x0 - 8, 494, x0 + 88, 604], fill=rgb("f0e4c4")); d.rectangle([x0, 502, x0 + 80, 596], fill=rgb(c)); d.line([x0 + 40, 502, x0 + 40, 596], fill=rgb("f0e4c4"), width=7); d.line([x0, 548, x0 + 80, 548], fill=rgb("f0e4c4"), width=7)
    d.ellipse([452, 566, 488, 592], fill=rgb("eaf6ff")); d.polygon([(420, 610), (524, 610), (560, 706), (396, 706)], fill=rgb("c08a5a"))
    [d.line([a, 700 + 10 * math.sin(a), a + 3, 676 + 8 * math.sin(a * 3)], fill=rgb(("7a8a3a", "8a9a4a", "566a30")[int(a) % 3]), width=4) for a in np.linspace(300, 960, 120)]
    A = np.asarray(im).astype(float); out = nd.gaussian_filter(A, (3, 3, 0)); g = np.random.default_rng(21); cinza = nd.gaussian_filter(A.mean(2), 4); gy, gx = np.gradient(cinza); ang0 = ruido(H, W, 160, 9) * TAU; pin = Image.fromarray(out.astype("uint8")); pd_ = ImageDraw.Draw(pin); rel = Image.new("L", (W, H), 128); rd = ImageDraw.Draw(rel)
    for n_, comp, larg in ((5200, 46, 15), (11000, 26, 8), (15000, 14, 4)):                       # pinceladas: das largas para as finas, seguindo a forma
        for _ in range(n_):
            px, py = int(g.uniform(0, W)), int(g.uniform(0, H)); m = math.hypot(gx[py, px], gy[py, px])
            if larg < 6 and m < 0.7 and g.random() < 0.72: continue
            a = math.atan2(gx[py, px], -gy[py, px]) if m > 0.8 else ang0[py, px]; c = A[py, px] * (1 + g.normal(0, 0.045)) + g.normal(0, 6, 3); L = comp * g.uniform(0.6, 1.2); q = (px - L / 2 * math.cos(a), py - L / 2 * math.sin(a), px + L / 2 * math.cos(a), py + L / 2 * math.sin(a)); pd_.line(q, fill=tuple(int(max(0, min(255, v))) for v in c), width=larg); rd.line(q, fill=int(g.uniform(70, 190)), width=larg)
    b = np.asarray(pin).astype(float); h = nd.gaussian_filter(np.asarray(rel).astype(float), 1.2); luz = (np.gradient(h)[0] + np.gradient(h)[1]) * 1.1; b = b + luz[..., None]; cr = passo(ruido(H, W, 5, 70, 2) + 0.12 * ruido(H, W, 90, 71), 0.80, 0.86); b = b * (1 - 0.35 * cr[..., None]); b *= np.array([1.02, 0.97, 0.86]); img(b).save(T + "vila_quadro_casa.jpg", quality=93)


def carbono():
    """papel carbono pendurado no varal: a letra batida deixa o azul mais fino, e contra a luz da para ler, ao contrario.
    0 = linhas da maquina; 1 = quase novo; 2 = a assinatura dela, treinada dezenas de vezes"""
    W, H = 768, 1088
    for k in range(3):
        m = Image.new("L", (W, H), 0); d = ImageDraw.Draw(m); g = np.random.default_rng(60 + k)
        if k == 0:
            y = 70
            while y < H - 60:
                x = 60 + (g.uniform(0, 60) if g.random() < 0.2 else 0)
                for ch in "a vila está em ordem. a vila está em ordem." [: int(g.uniform(20, 43))]: d.text((x, y + g.normal(0, 1.2)), ch, font=fo(SE, 34), fill=int(g.uniform(120, 255))); x += fo(SE, 34).getlength(ch) + 0.5
                y += 44
        elif k == 1:
            for y in (180, 224, 700): d.text((80, y), "a vila está em"[: int(g.uniform(6, 14))], font=fo(SE, 34), fill=170)
        else:
            y = 56; n = 0
            while y < H - 70:
                t = Image.new("L", (W, 130), 0); ImageDraw.Draw(t).text((70 + g.normal(0, 14), 60), "Oribela Narciso", font=fo(RB, int(96 + min(n, 9) * 1.5)), fill=int(150 + min(n, 10) * 10), anchor="lm"); t = t.rotate(g.normal(0, max(0.2, 2.6 - n * 0.35)), Image.BICUBIC); m.paste(Image.composite(t, m.crop((0, int(y) - 60, W, int(y) + 70)), t.point(lambda v: 255 if v > 8 else 0)), (0, int(y) - 60)); y += 92; n += 1
        a = nd.gaussian_filter(np.asarray(m).astype(float), 0.8) / 255.0; a = a[:, ::-1]; n1 = ruido(H, W, 120, 700 + k); n2 = ruido(H, W, 9, 720 + k, 3); v = np.zeros((H, W)); [v.__setitem__((slice(None), slice(max(0, x - 2), x + 2)), 0.10) for x in (W // 2,)]; v[H // 2 - 2:H // 2 + 2] = 0.10
        am_ = passo(ruido(H, W, 60, 740 + k, 5), 0.60, 0.80) * 0.22; t = np.clip(a * 0.95 + v + am_ + (n2 - 0.5) * 0.10, 0, 1)[..., None]; c = np.array([13, 15, 30.0]) * (0.75 + 0.6 * n1[..., None]) * (1 - t) + np.array([126, 158, 232.0]) * t; img(c).save(T + "vila_carbono_%d.jpg" % k, quality=92)


def rw(s, sem, n=1024):
    """ruido que emenda nas bordas, 0..1"""
    g = nd.gaussian_filter(np.random.default_rng(sem).random((n, n)), s, mode="wrap"); g -= g.min(); return g / g.max()


def parede():
    """papel de parede das casas grandes (1 m x 1 m, emenda): 0 = listra ocre com rosinhas; 1 = trelica cinza com um 13 em cada losango"""
    N = 1024
    def cola(im, mt, x, y):
        w, h = mt.size
        for ox in (-N, 0, N):
            for oy in (-N, 0, N):
                p = (int(x - w / 2 + ox), int(y - h / 2 + oy))
                if p[0] < N and p[1] < N and p[0] + w > 0 and p[1] + h > 0: im.paste(mt, p, mt)
    def rosa(d, x, y, r, a, b, c):
        for k in range(6): t = k * TAU / 6 + 0.3; d.ellipse([x + math.cos(t) * r * 0.55 - r * 0.55, y + math.sin(t) * r * 0.55 - r * 0.55, x + math.cos(t) * r * 0.55 + r * 0.55, y + math.sin(t) * r * 0.55 + r * 0.55], fill=b)
        d.ellipse([x - r * 0.72, y - r * 0.72, x + r * 0.72, y + r * 0.72], fill=a)
        for k, (q, f) in enumerate(((0.62, c), (0.46, b), (0.30, c), (0.15, b))): d.arc([x - r * q, y - r * q, x + r * q, y + r * q], 40 + k * 95, 290 + k * 95, fill=f, width=max(2, int(r * 0.11)))
    for k in range(2):
        yy, xx = np.mgrid[0:N, 0:N]
        if k == 0:
            f = (xx // 64) % 2; a = np.where(f[..., None] == 0, np.array(rgb("b89c6a")), np.array(rgb("ab8d5a"))).astype(float); fina = ((xx % 128) < 4) | ((xx % 128) > 123); a[fina] = np.array(rgb("8c6f42")); im = img(a).convert("RGBA")
            S = 3; mt = Image.new("RGBA", (190 * S, 230 * S), (0, 0, 0, 0)); d = ImageDraw.Draw(mt); vd, vc = rgb("5d6440"), rgb("7a7f52")
            d.line([(95 * S, 215 * S), (88 * S, 150 * S), (96 * S, 95 * S)], fill=vd, width=4 * S); d.line([(90 * S, 160 * S), (52 * S, 120 * S)], fill=vd, width=3 * S); d.line([(91 * S, 150 * S), (138 * S, 128 * S)], fill=vd, width=3 * S)
            for x, y, g, r_ in ((70, 176, 30, 24), (112, 190, -25, 24), (60, 142, 60, 18), (126, 150, -60, 18), (118, 108, -40, 16)):
                fo_ = Image.new("RGBA", (r_ * 3 * S, r_ * 3 * S), (0, 0, 0, 0)); e = ImageDraw.Draw(fo_); m = r_ * 1.5 * S; e.ellipse([m - r_ * 0.38 * S, m - r_ * S, m + r_ * 0.38 * S, m + r_ * S], fill=vc); e.line([m, m - r_ * S, m, m + r_ * S], fill=vd, width=S); fo_ = fo_.rotate(g, Image.BICUBIC); mt.paste(fo_, (int(x * S - fo_.size[0] / 2), int(y * S - fo_.size[1] / 2)), fo_)
            rosa(d, 96 * S, 78 * S, 34 * S, rgb("8a3a34"), rgb("a85a4c"), rgb("5e221f")); rosa(d, 50 * S, 112 * S, 23 * S, rgb("96483c"), rgb("b26a58"), rgb("6a2a24")); rosa(d, 142 * S, 122 * S, 21 * S, rgb("8a3a34"), rgb("a85a4c"), rgb("5e221f")); mt = mt.resize((150, 182), Image.LANCZOS)
            for i in range(4):
                for j in range(3): cola(im, mt, 128 + 256 * i, 170 + 341.3 * j + (170 if i % 2 else 0))
            a = np.asarray(im.convert("RGB")).astype(float)
        else:
            u, v = (xx / N * 5.0), (yy / N * 4.0); p, q_ = (u + v) % 1.0, (u - v) % 1.0; a = np.zeros((N, N, 3)) + np.array(rgb("8b9090")); li = (np.minimum(np.minimum(p, 1 - p), np.minimum(q_, 1 - q_)) < 0.045); a[li] = np.array(rgb("666e72")); li2 = np.abs(np.minimum(np.minimum(p, 1 - p), np.minimum(q_, 1 - q_)) - 0.10) < 0.010; a[li2] = np.array(rgb("a9a48c")); im = img(a).convert("RGBA")
            mt = Image.new("RGBA", (220, 220), (0, 0, 0, 0)); ImageDraw.Draw(mt).text((110, 110), "13", font=fo("PlayfairDisplay.ttf" if os.path.exists(os.path.join(os.path.dirname(T), "..", "fonts", "PlayfairDisplay.ttf")) else SE, 132), fill=rgb("6b5a48"), anchor="mm"); mt = mt.resize((70, 70), Image.LANCZOS)
            for i in range(10):
                for j in range(8):
                    if (i + j) % 2 == 1: cola(im, mt, i * N / 10.0, j * N / 8.0)
            a = np.asarray(im.convert("RGB")).astype(float)
        a = a * (0.86 + 0.24 * rw(120, 30 + k))[..., None] * (0.95 + 0.10 * rw(2.0, 32 + k))[..., None]; m = passo(rw(46, 36 + k) * 0.8 + rw(9, 38 + k) * 0.2, 0.62, 0.68); bo = np.clip(m * (1 - m) * 4, 0, 1); a = a * (1 - 0.045 * m[..., None]) * (1 - 0.055 * bo[..., None]); em = np.minimum(xx % 512, 512 - xx % 512); a *= (1 - 0.22 * np.exp(-(em / 1.6) ** 2))[..., None]
        gr = a.mean(2, keepdims=True); img(gr + (a - gr) * 0.86).save(T + "vila_parede_%d.jpg" % k, quality=92)


def tapete():
    """tapete de sala ponto a ponto: borda azul-noite com rosetas, campo vinho com medalhao, franja nas pontas"""
    w, h = 336, 224; yy, xx = np.mgrid[0:h, 0:w]; X, Y = np.minimum(xx, w - 1 - xx), np.minimum(yy, h - 1 - yy); b = np.minimum(X, Y); u, v = xx - (w - 1) / 2.0, yy - (h - 1) / 2.0; au, av = np.abs(u), np.abs(v)
    vi, vc, az, ac, cr, ou, vd, pt = [np.array(rgb(c), float) for c in ("7a1f22", "9a3a34", "1c2742", "3a5272", "d8c8a0", "b98a3e", "55603c", "17131a")]; c = np.zeros((h, w, 3)) + vi
    def flor(du, dv, r0, n=6, f=0.0): r_ = np.hypot(du, dv); t = np.arctan2(dv, du); return r_, r_ < r0 * (0.80 + 0.22 * np.cos(n * t + f))
    c[(np.abs(((au + 5 * np.sin(av / 6.0)) % 28) - 14) < 0.75) | (np.abs(((av + 5 * np.sin(au / 6.0)) % 28) - 14) < 0.75)] = vd
    for dx, dy, r0, p1, p2 in ((0, 0, 6.2, cr, vc), (14, 14, 4.6, ou, az), (14, 0, 2.6, ac, cr), (0, 14, 2.6, ac, cr)):
        du = ((au + dx + 14) % 28) - 14; dv = ((av + dy + 14) % 28) - 14; r_, m = flor(du, dv, r0); c[m] = p1; c[r_ < r0 * 0.42] = p2
    t = np.arctan2(v / 50.0, u / 74.0)
    for cu, cv, k in ((0, 0, 1.0), (133, 77, 0.74)):                              # medalhao e os quatro cantos
        du, dv = au - cu, av - cv; e = np.hypot(du / 74.0, dv / 50.0) / k; th = np.arctan2(dv / 50.0, du / 74.0); es = e + 0.055 * np.cos(th * 14)
        for lim, cor in ((1.0, cr), (0.965, az), (0.80, ou), (0.775, az), (0.55, cr), (0.52, vc), (0.30, ou), (0.27, az)): c[es < lim] = cor
        r_ = (es > 0.60) & (es < 0.76) & (np.cos(th * 28) > 0.35); c[r_] = vc; r_ = (es > 0.83) & (es < 0.93) & (np.cos(th * 42) > 0.2); c[r_] = ac; r_ = (es > 0.33) & (es < 0.49) & (np.cos(th * 14 + 0.4) > 0.3); c[r_] = cr; r_ = (es < 0.20) & (np.cos(th * 8) > -0.2); c[r_] = cr; c[es < 0.09] = vi
    s = np.where(X < Y, Y, X).astype(float)
    for a, z, cor in ((0, 34, az), (0, 3, pt), (3, 6, cr), (6, 8, vi), (8, 9, ou), (26, 27, ou), (27, 30, cr), (30, 32, vi), (32, 34, ou)): c[(b >= a) & (b < z)] = cor
    for a in (3, 27): c[(b >= a) & (b < a + 3) & (((s + b) % 6) < 3)] = vi if a == 3 else az
    fb = (b >= 9) & (b < 26); ds = ((s - 17.5 + 13) % 26) - 13; r_, m = flor(ds, b - 17.0, 7.6, 8); c[fb & m] = vc; c[fb & (r_ < 5.0)] = cr; c[fb & (r_ < 3.0)] = vi; c[fb & (r_ < 1.4)] = ou
    ds2 = ((s - 17.5) % 26) - 13; r2, m2 = flor(ds2, (b - 17.0) * 0.75, 4.6, 4); c[fb & m2] = ac; c[fb & (r2 < 1.8)] = cr; c[fb & (np.abs(b - 17.0 - 5.2 * np.sin(s * TAU / 26.0)) < 0.7) & ~m & ~m2] = vd
    g = np.random.default_rng(77); c *= (1 + g.normal(0, 0.055, (h, w, 1))) * (0.94 + 0.10 * ((np.add.outer(np.arange(h), np.zeros(w)) // 9) % 2))[..., None] ** 0.35
    S = 6; C = np.repeat(np.repeat(c, S, 0), S, 1); H, W = C.shape[:2]; ky, kx = np.mgrid[0:H, 0:W]; C *= (0.80 + 0.26 * np.sin(PI * ((ky % S) + 0.5) / S))[..., None] * (0.88 + 0.14 * np.sin(PI * ((kx % S) + 0.5) / S))[..., None]
    gasto = passo(ruido(H, W, 260, 5, 3), 0.50, 0.80)[..., None] * 0.42; C = C * (1 - gasto) + (C.mean(2, keepdims=True) * 0.55 + np.array(rgb("9a8468")) * 0.45) * gasto; C *= (0.90 + 0.16 * ruido(H, W, 30, 8, 3))[..., None]
    F = 66; out = Image.new("RGBA", (W + 2 * F, H), (0, 0, 0, 0)); d = ImageDraw.Draw(out)
    for y in range(3, H, 7):
        for x0, sg in ((F, -1), (F + W, 1)): L = F * g.uniform(0.70, 0.98); k = int(g.uniform(150, 205)); d.line([x0 - sg * 4, y, x0 + sg * L * 0.5, y + g.normal(0, 2.4), x0 + sg * L, y + g.normal(0, 6)], fill=(k, int(k * 0.92), int(k * 0.74), 255), width=5)
    out.paste(img(C), (F, 0)); out.save(T + "vila_tapete.png")


G = dict(parede=parede, tapete=tapete, carbono=carbono, casa=casa, numeros=numeros, becos=becos, cartazes=cartazes, letreiros=letreiros, orcamento=orcamento, contrato=contrato, papel=folha_corrida, sombra=sombra)
if __name__ == "__main__":
    for n in sys.argv[1:] or list(G): G[n](); print("ok", n)
