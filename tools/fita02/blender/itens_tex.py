# -*- coding: utf-8 -*-
"""Estampas dos objetos de mão da Fita 02 (rótulos, crachá, cartão perfurado, capas). Grava na pasta de texturas do modA.
  C:/Python312/python.exe tools/fita02/blender/itens_tex.py"""
import math
import numpy as np
from PIL import Image, ImageDraw, ImageFilter
from modA_tex import S05, arr, fonte, grau, mistura, normal, rgb, riscos, ruido, salva, tinge, orm


def papel(w, h, claro="eadfc4", escuro="c9b58e", sem=1, sujo=0.5):
    n = max(w, h)
    a = ruido(n, 1.5, sem)[:h, :w]
    f = ruido(n, 0.6, sem + 50)[:h, :w]
    c = tinge(a, (0, escuro), (0.45, claro), (1, claro)) * (0.96 + 0.08 * f[..., None])
    y, x = np.mgrid[0:h, 0:w]
    b = np.minimum(np.minimum(x, w - x) / w, np.minimum(y, h - y) / h)
    return mistura(c, escuro, sujo * grau(0.06 - b, 0, 0.06))


def img(a):
    return Image.fromarray((np.clip(a, 0, 1) * 255).astype(np.uint8))


def rabisco(d, x, y, w, g, cor, alt=7, passo=5):
    """linha de letra ilegível, com ritmo de palavra"""
    fim = x + w
    while x < fim:
        k = int(g.integers(3, 10))
        pts = []
        for i in range(k * 2):
            pts.append((x, y + float(g.normal(0, alt * 0.35)) - (alt * 0.9 if g.random() < 0.14 else 0)))
            x += passo * float(g.uniform(0.5, 1.1))
        d.line(pts, fill=cor, width=2, joint="curve")
        x += passo * 1.8


def album():
    w, h = 900, 700
    a = tinge(ruido(900, 1.2, 3)[:h, :w], (0, "2a211b"), (1, "4a3a2e"))
    a = mistura(a, "7a6248", 0.35 * riscos(900, 60, 90, 1.4, 5)[:h, :w])
    im = img(a)
    et = img(papel(520, 190, sem=8)).convert("RGBA").rotate(-1.6, Image.BICUBIC, expand=True)
    im.paste(et, (190, 235), et)
    d = ImageDraw.Draw(im)
    d.text((450, 300), "as que eu não", font=fonte("ReenieBeanie.ttf", 74), fill="#3a3a44", anchor="mm")
    d.text((455, 368), "consegui tirar", font=fonte("ReenieBeanie.ttf", 74), fill="#3a3a44", anchor="mm")
    for cx, cy in ((190, 240), (700, 236), (188, 418), (706, 414)):
        d.rectangle((cx - 26, cy - 11, cx + 26, cy + 11), fill="#c9bd96")
    salva("alb_capa", im)


def comunicador():
    im = Image.new("RGB", (512, 640), "#0c1a12")
    d = ImageDraw.Draw(im)
    v = "#7dffa0"
    d.rectangle((14, 14, 498, 626), outline="#2f7a48", width=3)
    d.text((30, 26), "T.U.R.", font=fonte("VCR_OSD_MONO_1.001.ttf", 46), fill=v)
    d.text((482, 34), "REF. CIGARRA", font=fonte("VCR_OSD_MONO_1.001.ttf", 24), fill="#4fc070", anchor="ra")
    d.line((14, 88, 498, 88), fill="#2f7a48", width=3)
    for i, t in enumerate(("DIGITALIZAR", "SEPARAR COR", "ESPELHAR", "MEDIR", "OUVIR")):
        y = 116 + i * 72
        if i == 0:
            d.rectangle((26, y - 8, 486, y + 46), fill="#7dffa0")
        d.text((44, y), t, font=fonte("VCR_OSD_MONO_1.001.ttf", 38), fill="#0c1a12" if i == 0 else v)
    g = np.random.default_rng(4)
    p = [(30 + i * 4, 560 + int(34 * math.sin(i * 0.31) * math.exp(-((i - 56) / 30) ** 2) * g.uniform(0.6, 1.2))) for i in range(114)]
    d.line(p, fill=v, width=3)
    d.text((30, 602), "SEM SINAL", font=fonte("VCR_OSD_MONO_1.001.ttf", 22), fill="#4fc070", anchor="lm")
    a = arr(im)
    a[::4] *= 0.72
    salva("com_tela", a)


def cartoes():
    for nome, num in (("cartao_perf", "13"), ("cartao_perf2", "")):
        w, h = 1100, 490
        im = img(papel(w, h, "e9ddb8", "cbb887", 12, 0.35))
        d = ImageDraw.Draw(im)
        d.text((30, 14), "PGPM · SIMULADOR — NÃO DOBRE, NÃO FURE", font=fonte("SpecialElite-Regular.ttf", 26), fill="#7a3a2a")
        f = fonte("IBMPlexMono-Medium.ttf", 19)
        g = np.random.default_rng(13 if num else 44)
        for i in range(10):
            for k in range(44):
                x, y = 56 + k * 22.6, 78 + i * 39
                if g.random() < 0.17:
                    d.rectangle((x - 6, y - 14, x + 6, y + 14), fill="#17120d")
                else:
                    d.text((x, y), str(i), font=f, fill="#b59a72", anchor="mm")
        if num:
            d.text((1050, 446), num, font=fonte("PatrickHand.ttf", 62), fill="#2a3a7a", anchor="mm")
        salva(nome, im)


def pulseira():
    im = Image.new("RGB", (1000, 120), "#e9eef0")
    d = ImageDraw.Draw(im)
    d.text((40, 58), "009", font=fonte("Oswald.ttf", 92), fill="#20303a", anchor="lm")
    d.text((230, 34), "PACIENTE — PEDIATRIA PGPM", font=fonte("IBMPlexMono-Medium.ttf", 30), fill="#20303a", anchor="lm")
    d.text((230, 82), "NOME: ____________  IDADE: __", font=fonte("IBMPlexMono-Regular.ttf", 28), fill="#506068", anchor="lm")
    g = np.random.default_rng(9)
    x = 790
    while x < 960:
        k = int(g.integers(2, 8))
        d.rectangle((x, 18, x + k, 102), fill="#111")
        x += k + int(g.integers(2, 7))
    salva("pulseira", im)


def cracha():
    im = Image.new("RGB", (600, 900), "#e6e2d6")
    d = ImageDraw.Draw(im)
    d.rectangle((0, 0, 600, 170), fill="#1f4a5c")
    d.text((300, 84), "PGPM", font=fonte("Oswald.ttf", 104), fill="#f2ead2", anchor="mm")
    foto = Image.new("RGB", (330, 390), "#8a9698")
    q = ImageDraw.Draw(foto)
    q.ellipse((95, 60, 235, 240), fill="#c4a78c")
    q.ellipse((40, 250, 290, 520), fill="#3a4650")
    q.ellipse((85, 40, 245, 140), fill="#3a2c22")
    foto = foto.filter(ImageFilter.GaussianBlur(26))
    im.paste(foto, (135, 215))
    d.rectangle((135, 215, 465, 605), outline="#1f4a5c", width=5)
    d.text((300, 668), "RECURSOS HUMANOS", font=fonte("Oswald.ttf", 46), fill="#1f4a5c", anchor="mm")
    d.rectangle((90, 712, 510, 760), fill="#2a2622")
    d.text((300, 812), "ACESSO: PORTAS CINZA", font=fonte("IBMPlexMono-Medium.ttf", 30), fill="#4a4a44", anchor="mm")
    a = arr(im)
    a = mistura(a, "9a9078", 0.22 * grau(ruido(900, 1.6, 4)[:, :600], 0.5, 0.8))
    salva("cracha", a)


def solvente():
    im = img(papel(800, 420, "efe9d6", "cdbf9c", 21))
    d = ImageDraw.Draw(im)
    d.text((400, 110), "SOLVENTE", font=fonte("PatrickHand.ttf", 128), fill="#1c2a5a", anchor="mm")
    d.text((400, 225), "álcool, água, ácido", font=fonte("PatrickHand.ttf", 56), fill="#1c2a5a", anchor="mm")
    d.text((400, 330), "NÃO BEBER!! (sério)", font=fonte("PatrickHand.ttf", 74), fill="#a03028", anchor="mm")
    d.line((130, 372, 670, 380), fill="#a03028", width=5)
    salva("solvente", im)


def placa():
    w, h = 900, 300
    a = tinge(ruido(900, 1.3, 31)[:h, :w], (0, "9a7a3a"), (1, "d8b765"))
    a = a * (0.9 + 0.2 * riscos(900, 300, 220, 0.8, 32, 0.05, dirpref=0.0)[:h, :w][..., None])
    im = img(a)
    d = ImageDraw.Draw(im)
    d.rectangle((16, 16, 884, 284), outline="#4a3818", width=5)
    d.text((450, 66), "PGPM — SETOR 03 — UNIFORMES", font=fonte("Oswald.ttf", 38), fill="#3a2a10", anchor="mm")
    # o nome está ali, mas o jogador nunca o lê: a Oribela lê em voz alta fora da fita
    k = Image.new("L", (w, h), 0)
    q = ImageDraw.Draw(k)
    g = np.random.default_rng(6)
    x = 130
    for i in range(15):
        lw = int(g.integers(28, 46))
        if i != 9:
            q.rounded_rectangle((x, 130, x + lw - 8, 222), 8, outline=255, width=11)
            if g.random() < 0.6:
                q.line((x, 176, x + lw - 8, 176), fill=255, width=10)
        x += lw
    k = k.filter(ImageFilter.GaussianBlur(7))
    a = mistura(arr(im), "2c1e0a", np.asarray(k, float) / 255 * 0.85)
    salva("placa_nome", a)


def livros():
    n = 700
    a = tinge(ruido(n, 1.4, 41), (0, "2c3a34"), (1, "4a5c50"))
    a = mistura(a, "8a8468", 0.5 * riscos(n, 80, 60, 1.6, 42) + 0.35 * grau(ruido(n, 1.8, 43), 0.62, 0.85))
    salva("livro_capa", a)
    salva("livro_pag", papel(700, 960, "f1ead6", "d9c9a0", 44, 0.6))
    im = img(papel(700, 960, "f1ead6", "d9c9a0", 45, 0.6))
    d = ImageDraw.Draw(im)
    g = np.random.default_rng(8)
    d.text((90, 90), "Carlito,", font=fonte("Caveat.ttf", 74), fill="#2a3358", anchor="lm")
    for i in range(15):
        rabisco(d, 90, 176 + i * 48, 500 if i % 5 else 380, g, "#2a3358", 13, 7)
    salva("livro_escrito", im)
    # lateral das folhas
    b = np.repeat((0.82 + 0.16 * np.random.default_rng(2).random((256, 1)))[..., None], 256, 1) * np.array([0.95, 0.89, 0.74])
    salva("folhas_lado", b)


def etiqueta():
    im = Image.new("RGB", (420, 760), "#7a1f24")
    d = ImageDraw.Draw(im)
    d.rounded_rectangle((18, 18, 402, 742), 40, outline="#e2c27a", width=8)
    d.text((210, 470), "Hotel", font=fonte("Pacifico.ttf", 110), fill="#e2c27a", anchor="mm")
    d.text((210, 600), "PGPM", font=fonte("Limelight.ttf", 74), fill="#e2c27a", anchor="mm")
    for cx, cy, r in ((150, 178, 34), (270, 178, 34), (210, 250, 88)):
        d.ellipse((cx - r, cy - r, cx + r, cy + r), fill="#e2c27a")
    for cx, cy, r in ((180, 236, 9), (240, 236, 9), (210, 268, 15)):
        d.ellipse((cx - r, cy - r, cx + r, cy + r), fill="#7a1f24")
    d.arc((186, 262, 234, 306), 20, 160, fill="#7a1f24", width=6)
    a = arr(im)
    a = mistura(a, "d8c0a0", 0.35 * riscos(760, 60, 80, 1.6, 7)[:, :420])
    salva("etiqueta_hotel", a)


def pao():
    n = 512
    a, f = ruido(n, 1.7, 51), ruido(n, 0.9, 52)
    c = tinge(a, (0, "8a4a1c"), (0.45, "c07a34"), (0.8, "dba258"), (1, "eec98a"))
    c = mistura(c, "f3e6cc", 0.7 * grau(f, 0.62, 0.85) * grau(a, 0.4, 0.8))
    salva("pao_casca", c * (0.9 + 0.2 * f[..., None]))
    salva("pao_casca_nor", normal(a * 0.7 + f * 0.4, 1.8))
    k = papel(n, n, "c79f6c", "a87f4e", 53, 0.0)
    r = riscos(n, 90, 260, 2.2, 54, 0.05)
    salva("papel_pardo", mistura(k, "7d5a34", 0.35 * r))
    salva("papel_pardo_nor", normal(0.5 + 0.35 * r + 0.25 * ruido(n, 1.6, 55), 2.4))


def pedra():
    n = 512
    a, f = ruido(n, 1.4, 61), ruido(n, 0.7, 62)
    r = riscos(n, 26, 200, 3.4, 63, 0.5)
    c = tinge(a, (0, "3d4a46"), (0.5, "66736c"), (1, "93a097")) * (0.85 + 0.3 * f[..., None])
    salva("lasca", mistura(c, "1a2220", 0.85 * r))
    salva("lasca_nor", normal(0.6 + 0.3 * (f - 0.5) - 0.8 * r, 2.6))


def lona():
    n = 512
    y, x = np.mgrid[0:n, 0:n]
    t = 0.5 + 0.25 * np.sin(x * math.tau / 4) + 0.25 * np.sin(y * math.tau / 4)
    a, f = ruido(n, 1.6, 71), ruido(n, 0.8, 72)
    b = 0.86 + 0.08 * t + 0.16 * (a - 0.5) + 0.06 * (f - 0.5)
    c = np.repeat(b[..., None], 3, 2)
    c = mistura(c, "8a7a60", 0.35 * grau(ruido(n, 1.9, 73), 0.58, 0.85))
    salva("lona", c)
    salva("lona_nor", normal(0.35 * t + 0.6 * a, 1.6))


def bola():
    im = Image.new("RGB", (1200, 600))
    d = ImageDraw.Draw(im)
    for i, c in enumerate(("#d8483a", "#efe6d2", "#3a78b8", "#efe6d2", "#e2b63c", "#efe6d2")):
        d.rectangle((i * 200, 0, i * 200 + 200, 600), fill=c)
    a = arr(im)
    a = mistura(a, "a89a80", 0.3 * grau(ruido(1200, 1.7, 81)[:600], 0.5, 0.8))
    salva("bola_praia", a)


def cara():
    """rosto do telefone de brinquedo"""
    im = Image.new("RGB", (512, 512), "#f0e4c4")
    d = ImageDraw.Draw(im)
    for cx in (150, 362):
        d.ellipse((cx - 58, 110, cx + 58, 250), fill="#fff", outline="#222", width=8)
        d.ellipse((cx - 26, 158, cx + 26, 224), fill="#1a1a1a")
        d.ellipse((cx - 14, 168, cx + 2, 186), fill="#fff")
    d.arc((130, 220, 382, 420), 15, 165, fill="#b8322a", width=18)
    for cx in (92, 420):
        d.ellipse((cx - 36, 286, cx + 36, 340), fill="#e89a86")
    a = arr(im)
    a = mistura(a, "a08c68", 0.45 * grau(ruido(512, 1.7, 91), 0.5, 0.8) + 0.5 * riscos(512, 40, 70, 1.8, 92))
    salva("tel_cara", a)


if __name__ == "__main__":
    for f in (album, comunicador, cartoes, pulseira, cracha, solvente, placa, livros, etiqueta, pao, pedra, lona, bola, cara):
        f()
        print("ok", f.__name__)
