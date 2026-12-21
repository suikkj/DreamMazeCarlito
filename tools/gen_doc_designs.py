#!/usr/bin/env python3
"""Gera as imagens (design) dos documentos interativos do DreamMaze.

Cada papel que o jogador interage tem um "design" próprio (PNG em assets/docs/)
mostrado no zoom do jogo no lugar de uma folha de texto explicando o objeto.
Este script desenha os designs com Pillow a partir dos textos canônicos.

Uso:  python3.12 tools/gen_doc_designs.py   (precisa de Pillow)
"""
from PIL import Image, ImageDraw, ImageFont, ImageFilter
import os
import random

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
FONTS = os.path.join(ROOT, "assets", "fonts")
OUT = os.path.join(ROOT, "assets", "docs")

INK = (42, 36, 30, 255)
FADED = (96, 86, 72, 255)
PENCIL = (104, 100, 94, 255)
RED = (150, 46, 34, 255)
BLUEINK = (44, 58, 100, 255)
PAPER = (233, 224, 203)
PAPER_DARK = (212, 200, 172)
YELLOW = (232, 204, 96)


def F(name, size):
    return ImageFont.truetype(os.path.join(FONTS, name), size)


def TYPE(s):
    return F("SpecialElite-Regular.ttf", s)


def HAND(s):
    return F("CormorantGaramond-Italic.ttf", s)


def SERIF(s):
    return F("CormorantGaramond.ttf", s)


def DISP(s):
    return F("Cinzel.ttf", s)


def MONO(s):
    return F("IBMPlexMono-Regular.ttf", s)


def MONOM(s):
    return F("IBMPlexMono-Medium.ttf", s)


def OSW(s):
    return F("Oswald.ttf", s)


def COND(s):
    return F("BarlowCondensed-SemiBold.ttf", s)


# ---------------------------------------------------------------- papel
def paper(w, h, tint=PAPER, seed=7, grain=12, age=1.0):
    rnd = random.Random(seed)
    img = Image.new("RGB", (w, h), tint)
    sw, sh = max(1, w // 8), max(1, h // 8)
    ov = Image.new("L", (sw, sh), 0)
    d = ImageDraw.Draw(ov)
    n = max(12, (w * h) // 16000)
    for _ in range(n):
        x, y = rnd.randint(0, sw), rnd.randint(0, sh)
        rx, ry = rnd.randint(5, 40), rnd.randint(5, 34)
        d.ellipse([x - rx, y - ry, x + rx, y + ry], fill=rnd.randint(14, 60))
    ov = ov.resize((w, h)).filter(ImageFilter.GaussianBlur(max(18, w // 14)))
    brown = Image.new("RGB", (w, h), (198, 176, 134))
    img = Image.composite(brown, img, ov.point(lambda v: int(v * 0.8 * age)))
    noise = Image.effect_noise((w, h), grain).convert("L")
    img = Image.blend(img, Image.merge("RGB", (noise, noise, noise)), 0.10)
    vig = Image.new("L", (w, h), 0)
    dv = ImageDraw.Draw(vig)
    for i in range(16):
        dv.rectangle([i, i, w - 1 - i, h - 1 - i], outline=int(30 * (1 - i / 16.0) * age))
    vig = vig.filter(ImageFilter.GaussianBlur(8))
    img = Image.composite(Image.new("RGB", (w, h), (152, 132, 98)), img, vig)
    return img


def overlay(img):
    return Image.new("RGBA", img.size, (0, 0, 0, 0))


def flatten(img, ov):
    base = img.convert("RGBA")
    base.alpha_composite(ov)
    return base.convert("RGB")


def creases(img, ys, alpha=40):
    ov = overlay(img)
    d = ImageDraw.Draw(ov)
    w = img.size[0]
    for y in ys:
        d.line([(0, y), (w, y)], fill=(120, 104, 80, alpha), width=2)
        d.line([(0, y + 2), (w, y + 2)], fill=(255, 250, 235, 60), width=2)
    return flatten(img, ov)


def wrap(d, text, f, maxw):
    out = []
    for para in text.split("\n"):
        if para.strip() == "":
            out.append("")
            continue
        cur = ""
        for wd in para.split(" "):
            trial = (cur + " " + wd).strip()
            if cur == "" or d.textlength(trial, font=f) <= maxw:
                cur = trial
            else:
                out.append(cur)
                cur = wd
        out.append(cur)
    return out


def block(d, x, y, text, f, maxw, fill=INK, lh=None, gap=26, align="l"):
    lh = lh or int(f.size * 1.42)
    yy = y
    for ln in wrap(d, text, f, maxw):
        if ln == "":
            yy += gap
            continue
        if align == "c":
            w = d.textlength(ln, font=f)
            d.text((x + (maxw - w) / 2, yy), ln, font=f, fill=fill)
        elif align == "r":
            w = d.textlength(ln, font=f)
            d.text((x + maxw - w, yy), ln, font=f, fill=fill)
        else:
            d.text((x, yy), ln, font=f, fill=fill)
        yy += lh
    return yy


def stamp(img, text, xy, angle=-9.0, size=58, color=RED, fnt=None, pad=26):
    fnt = fnt or DISP(size)
    tmp = Image.new("RGBA", (10, 10), (0, 0, 0, 0))
    td = ImageDraw.Draw(tmp)
    tw = int(td.textlength(text, font=fnt))
    box_w, box_h = tw + pad * 2, size + pad * 2
    tmp = Image.new("RGBA", (box_w, box_h), (0, 0, 0, 0))
    td = ImageDraw.Draw(tmp)
    td.rounded_rectangle([3, 3, box_w - 4, box_h - 4], radius=10, outline=color, width=6)
    td.text((pad, pad - int(size * 0.12)), text, font=fnt, fill=color)
    tmp = tmp.rotate(angle, expand=True, resample=Image.BICUBIC)
    ov = overlay(img)
    ov.alpha_composite(tmp, (int(xy[0]), int(xy[1])))
    return flatten(img, ov)


def stamp_paste(img, tmp, xy, angle=-9.0):
    tmp = tmp.rotate(angle, expand=True, resample=Image.BICUBIC)
    ov = overlay(img)
    ov.alpha_composite(tmp, (int(xy[0]), int(xy[1])))
    return flatten(img, ov)


def header(d, x, y, w, small="T.U.R. — TACTICAL UNIT FOR RESTORATION", big="T.U.R.", sub="ESTAÇÃO -3", color=INK):
    d.text((x, y), big, font=TYPE(40), fill=color)
    d.text((x + d.textlength(big, font=TYPE(40)) + 18, y + 12), small.replace("T.U.R. — ", ""), font=MONO(19), fill=FADED)
    d.line([(x, y + 58), (x + w, y + 58)], fill=FADED, width=2)
    d.line([(x, y + 64), (x + w, y + 64)], fill=FADED, width=1)
    d.text((x, y + 74), sub, font=MONO(17), fill=FADED)


def footer(d, x, y, w, meta, color=PENCIL):
    d.line([(x, y), (x + w, y)], fill=(150, 136, 110), width=1)
    d.text((x, y + 10), meta, font=MONO(19), fill=color)


def save(img, name):
    os.makedirs(OUT, exist_ok=True)
    # DOC_ONLY="ramais.png,requisicao.png" regera so os designs citados (os demais mantem
    # o PNG versionado, sem trocar o grao aleatorio do papel a toa).
    only = os.environ.get("DOC_ONLY", "").strip()
    if only and name not in [s.strip() for s in only.split(",")]:
        return
    path = os.path.join(OUT, name)
    # PNG indexado de 64 cores (sem dither), igual aos designs versionados: ~1/3 do tamanho
    img = img.convert("RGB").quantize(colors=64, method=Image.Quantize.MEDIANCUT, dither=Image.Dither.NONE)
    img.save(path, "PNG", optimize=True)
    print("ok", name, img.size)


# ---------------------------------------------------------------- documentos datilografados (A4)
def typed_doc(name, title, paras, meta, stamp_text=None, stamp_xy=None, header_small=None, title_size=58,
              footnote=None, stamp_color=RED, stamp_angle=-8.0, extra=None, top=210, bottom=120):
    W, H = 1000, 1414
    img = paper(W, H, seed=len(name) * 7 + 3)
    ov = overlay(img)
    d = ImageDraw.Draw(ov)
    d = ImageDraw.Draw(img)
    x, w = 92, W - 184
    header(d, x, 84, w, header_small or "T.U.R. — TACTICAL UNIT FOR RESTORATION", "T.U.R.", "TACTICAL UNIT FOR RESTORATION  ·  ESTAÇÃO -3")
    y = top
    d.text((x, y), title, font=TYPE(title_size), fill=INK)
    y += title_size + 46
    d.line([(x, y - 22), (x + w, y - 22)], fill=(150, 136, 110), width=1)
    for p in paras:
        y = block(d, x, y, p, TYPE(34), w, INK, gap=24) + 26
    if footnote:
        y = block(d, x, y, footnote, HAND(38), w, PENCIL) + 18
    if extra:
        extra(d, x, y, w)
    footer(d, x, H - bottom, w, meta)
    if stamp_text:
        sx, sy = stamp_xy if stamp_xy else (W - 430, H - 400)
        img = stamp(img, stamp_text, (sx, sy), angle=stamp_angle, size=64, color=stamp_color)
    save(img, name)


# ---------------------------------------------------------------- ficha (formulário)
def ficha(name, code, body_lines, stamp_text, stamp_xy, photo=True, name_strike=False, seed=1):
    W, H = 1000, 1414
    img = paper(W, H, seed=seed)
    d = ImageDraw.Draw(img)
    x, w = 92, W - 184
    # faixa do topo
    d.rectangle([x, 84, x + w, 152], fill=(58, 50, 40))
    d.text((x + 20, 92), "T.U.R.  ·  ARQUIVO MORTO", font=TYPE(34), fill=(230, 220, 198))
    d.text((x + w - 250, 96), "FICHA DE SUJEITO", font=MONO(20), fill=(230, 220, 198))
    # código grande
    y = 190
    d.text((x, y), code, font=TYPE(96), fill=INK)
    d.text((x + d.textlength(code, font=TYPE(96)) + 26, y + 58), "ARQUIVO MORTO  ·  ESTAÇÃO -3", font=MONO(19), fill=FADED)
    d.line([(x, y + 124), (x + w, y + 124)], fill=FADED, width=2)
    y += 160
    if photo:
        px = x
        d.rectangle([px, y, px + 230, y + 290], fill=(196, 188, 168), outline=FADED, width=3)
        # silhueta
        d.ellipse([px + 70, y + 40, px + 160, y + 135], fill=(120, 112, 96))
        d.pieslice([px + 30, y + 150, px + 200, y + 360], 180, 360, fill=(120, 112, 96))
        d.text((px + 6, y + 298), "FOTO", font=MONO(15), fill=FADED)
        tx = px + 270
        tw = w - 270
    else:
        tx, tw = x, w
    ty = y
    for i, ln in enumerate(body_lines):
        fnt = TYPE(35) if i == 0 else TYPE(30)
        if i == 0 and name_strike:
            ty = block(d, tx, ty, ln, fnt, tw, INK) + 12
            # rabisco junto ao nome
            d.line([(tx, ty - 40), (tx + d.textlength(ln, font=fnt) * 0.72, ty - 44)], fill=INK, width=3)
            d.line([(tx + 20, ty - 31), (tx + d.textlength(ln, font=fnt) * 0.85, ty - 30)], fill=INK, width=2)
            continue
        ty = block(d, tx, ty, ln, fnt, tw, INK) + 12
        if i == 0:
            ty += 10
    # linhas de formulário abaixo
    ly = max(ty + 24, y + 320)
    for i in range(6):
        d.line([(x, ly), (x + w, ly)], fill=(168, 154, 128), width=1)
        ly += 62
    footer(d, x, H - 110, w, "ARQUIVO MORTO  ·  FICHA")
    img = stamp(img, stamp_text, stamp_xy, angle=-11.0, size=56)
    save(img, name)


# ---------------------------------------------------------------- bilhete da Glados
def bilhete_glados():
    # Bilhete da Glados (Escritório, mesa do Dr. Linus): memorando datilografado da
    # Administração da Estação Véspera, com a assinatura à mão em tinta azul (HAND é
    # a "letra à mão" dos designs). O corpo é o mesmo de
    # AsFitasDocs.DOCS["desk_carta_glados"] (scripts/asfitas/documents.gd): quem muda
    # um, muda o outro. Regenerar só este:
    #   DOC_ONLY=bilhete_glados.png py -3.12 tools/gen_doc_designs.py
    W, H = 1000, 1140
    img = paper(W, H, seed=68, age=1.02)
    d = ImageDraw.Draw(img)
    x, w = 84, W - 168
    # timbre: sigla + setor, filete duplo (mesma linguagem dos memorandos da T.U.R.)
    d.text((x, 70), "T.U.R.", font=TYPE(36), fill=INK)
    d.text((x + d.textlength("T.U.R.", font=TYPE(36)) + 16, 80), "ESTAÇÃO VÉSPERA  ·  ADMINISTRAÇÃO", font=MONO(19), fill=FADED)
    d.line([(x, 120), (x + w, 120)], fill=FADED, width=2)
    d.line([(x, 126), (x + w, 126)], fill=FADED, width=1)
    d.text((x, 142), "ASSUNTO: chave do armário — Achados e Perdidos", font=MONO(20), fill=FADED)
    y = 186
    for p in ["Sr. Linus,",
              "Encontrei a chave do seu armário nos corredores. Creio que tenha caído do seu jaleco.",
              "Levei a chave aos Achados e Perdidos, como manda o protocolo. Não é seguro deixar a chave na sua sala.",
              "Se o senhor está lendo este bilhete, é porque o meu acordo já não está de pé. Eu cumpri a minha parte.",
              "Não confie no que o guia da expedição lembra. A memória dele já não é dele.",
              "Encarecidamente,"]:
        y = block(d, x, y, p, TYPE(42), w, INK, lh=54) + 14
    # assinatura à mão, à direita, depois do fecho
    y += 6
    sign = "Glados Voltorn"
    d.text((x + w - d.textlength(sign, font=HAND(58)) - 16, y), sign, font=HAND(58), fill=BLUEINK, stroke_width=1, stroke_fill=BLUEINK)
    footer(d, x, H - 70, w, "PAPEL AMASSADO  ·  MESA DO ESCRITÓRIO")
    img = creases(img, [415, 768])
    save(img, "bilhete_glados.png")


# ---------------------------------------------------------------- gera tudo
def main():
    # 1. LABIRINTO
    typed_doc("lacre.png", "AVISO",
              ["Os corredores do setor leste foram lacrados por ordem do Dr. Linus. Nenhum funcionário deve permanecer no labirinto depois do sinal.",
               "A direção agradece a compreensão."],
              "LABIRINTO  ·  CORREDOR",
              stamp_text="LACRADO", stamp_xy=(560, 900), stamp_angle=-13.0,
              footnote="“o sinal não tocou.”")
    typed_doc("aviso_func.png", "AVISO AOS FUNCIONÁRIOS",
              ["Se o alto-falante chamar por um nome que não é o seu, não responda.",
               "Se chamar pelo seu, confira o ramal antes de sair da sala.",
               "O setor de pessoal não faz visitas depois das 22h."],
              "LABIRINTO  ·  MURAL", title_size=52, top=230)

    # 2. ESCRITÓRIO
    # LISTA DE RAMAIS: nome à esquerda e número à direita em colunas de largura fixa; a
    # observação longa vai em corpo menor NA LINHA DE BAIXO (nunca ao lado, senão colide).
    W, H = 1000, 1300
    img = paper(W, H, seed=21)
    d = ImageDraw.Draw(img)
    x, w = 92, W - 184
    header(d, x, 84, w, "T.U.R. — TACTICAL UNIT FOR RESTORATION", "T.U.R.", "TACTICAL UNIT FOR RESTORATION  ·  ESTAÇÃO -3")
    d.text((x, 210), "RAMAIS", font=TYPE(64), fill=INK)
    d.line([(x, 300), (x + w, 300)], fill=FADED, width=2)
    rows = [("Diretoria", "0", "(não há externo)"),
            ("Arquivo Morto", "13", "(se não atender, disque 13 de novo)"),
            ("Achados e Perdidos", "09", ""),
            ("Enfermaria", "04", ""),
            ("Capela", "05", ""),
            ("Sala de Máquinas", "08", "")]
    f_name, f_num, f_note = TYPE(40), TYPE(40), TYPE(26)
    num_right = x + w
    y = 344
    for nm, num, note in rows:
        nw = d.textlength(nm, font=f_name)
        vw = d.textlength(num, font=f_num)
        d.text((x, y), nm, font=f_name, fill=INK)
        d.text((num_right - vw, y), num, font=f_num, fill=INK)
        # pontilhado so entre o fim do nome e o inicio do numero
        cx = x + nw + 18
        dots_end = num_right - vw - 18
        while cx <= dots_end:
            d.ellipse([cx, y + 30, cx + 4, y + 34], fill=(140, 126, 100))
            cx += 16
        y += 54
        if note:
            d.text((x + 28, y), note, font=f_note, fill=FADED)
            if nm == "Arquivo Morto":
                # anotacao a lapis na coluna do numero, em duas linhas curtas
                hand = HAND(40)
                for i, hl in enumerate(["é o único que", "ainda atende."]):
                    hw = d.textlength(hl, font=hand)
                    d.text((num_right - hw, y - 4 + i * 44), hl, font=hand, fill=PENCIL)
            y += 86
        y += 34
    footer(d, x, H - 100, w, "ESCRITÓRIO  ·  MESA DO LINUS")
    save(creases(img, [460, 900]), "ramais.png")

    # REQUISIÇÃO
    W, H = 1000, 1340
    img = paper(W, H, seed=22)
    d = ImageDraw.Draw(img)
    x, w = 92, W - 184
    header(d, x, 84, w, "T.U.R. — TACTICAL UNIT FOR RESTORATION", "T.U.R.", "TACTICAL UNIT FOR RESTORATION  ·  ESTAÇÃO -3")
    d.text((x, 220), "REQUISIÇÃO Nº 117/5913", font=TYPE(54), fill=INK)
    d.line([(x, 300), (x + w, 300)], fill=FADED, width=2)
    y = 340
    for lab, val in [("Solicitante:", "C. Pascoal, guia de expedição"),
                     ("Material:", "4 caixas de fita VHS · 2 latas de revelador · 1 lente 50 mm · 1 pacote de café")]:
        d.text((x, y), lab, font=TYPE(30), fill=FADED)
        y = block(d, x, y + 46, val, TYPE(34), w, INK) + 26
    d.line([(x, y), (x + w, y)], fill=(168, 154, 128), width=1)
    y += 24
    y = block(d, x, y, "Justificativa: “A expedição não pediu. Eu pedi.”", TYPE(34), w, INK) + 26
    y = block(d, x, y, "Despacho: deferido em parte.", TYPE(34), w, INK) + 44
    # anotacao a lapis na margem esquerda; o carimbo vai ABAIXO dela, a direita, sem cruzar texto
    d.text((x + 36, y), "Só o café veio.", font=HAND(46), fill=PENCIL)
    d.line([(x + 26, y + 6), (x + 26, y + 54)], fill=PENCIL, width=2)
    footer(d, x, H - 100, w, "ESCRITÓRIO  ·  MESA DO LINUS")
    img = stamp(img, "DEFERIDO EM PARTE", (x + w - 482, y + 92), angle=-5.0, size=40)
    save(img, "requisicao.png")

    # ANOTAÇÃO DO CARLITO (papel rasgado, letra forte)
    W, H = 960, 560
    img = paper(W, H, seed=23, age=1.4)
    d = ImageDraw.Draw(img)
    txt = "Já que o pessoal do Refúgio vai ler essas anotações, queria enfatizar A MISÉRIA DE SUPRIMENTO.\nVTNC T.U.R. EMPRESA DE MERDA."
    yy = 62
    for ln in wrap(d, txt, HAND(52), W - 140):
        if ln == "":
            yy += 20
            continue
        d.text((66, yy), ln, font=HAND(52), fill=(34, 30, 40))
        yy += 62
    save(img, "anotacao_carlito.png")

    # 3. ACHADOS
    typed_doc("prateleiras.png", "AVISO DAS PRATELEIRAS",
              ["Depois de trinta dias sem dono, o objeto deixa de estar perdido; passa a estar arquivado.",
               "A etiqueta leva o número da ficha, não o nome de quem perdeu.",
               "Quem chegar depois não vai encontrar aqui."],
              "ACHADOS E PERDIDOS  ·  BALCÃO", title_size=50)

    # FICHA DE OBJETO — MOCHILA (etiqueta) — H=620: o texto inteiro cabe (antes cortava aos 500)
    W, H = 780, 620
    img = paper(W, H, seed=24)
    d = ImageDraw.Draw(img)
    d.ellipse([36, 36, 74, 74], outline=FADED, width=4)
    d.text((100, 40), "T.U.R.  ·  ACHADOS E PERDIDOS", font=MONO(22), fill=FADED)
    d.text((100, 92), "FICHA DE OBJETO", font=TYPE(46), fill=INK)
    d.line([(60, 158), (W - 60, 158)], fill=FADED, width=2)
    d.text((60, 176), "MOCHILA — O. NARCISO", font=TYPE(44), fill=INK)
    d.text((60, 236), "Etiqueta 5874", font=HAND(50), fill=INK)
    yy = block(d, 60, 306, "Um diário com adesivos e a letra grande de sempre; uma máquina compacta, sem filme; um frasco de perfume, quase vazio; meio pacote de balas; um folheto do Refúgio Camaleão.", TYPE(27), W - 120, INK) + 14
    block(d, 60, yy, "O zíper ficou aberto. O nome está no saco plástico, com os outros.", TYPE(27), W - 120, INK)
    save(img, "mochila_tag.png")

    # DIÁRIO DA BELA (página colorida, letra grande e alegre)
    W, H = 900, 1040
    img = paper(W, H, tint=(238, 226, 214), seed=25)
    d = ImageDraw.Draw(img)
    # rabiscos: corações e estrelas
    for (hx, hy, s) in [(760, 120, 26), (120, 860, 20), (800, 760, 18)]:
        d.polygon([(hx, hy + s), (hx - s, hy), (hx - s // 2, hy - s // 2), (hx, hy), (hx + s // 2, hy - s // 2), (hx + s, hy)], outline=(190, 70, 90), width=4)
    for (sx, sy, r) in [(130, 120, 22), (780, 520, 16), (160, 900, 14)]:
        pts = []
        for k in range(10):
            ang = -1.5708 + k * 0.6283
            rr = r if k % 2 == 0 else r * 0.45
            pts.append((sx + rr * __import__("math").cos(ang), sy + rr * __import__("math").sin(ang)))
        d.polygon(pts, outline=(215, 140, 40), width=4)
    yy = 96
    txt = "ALÔ! Eu tô saindo hoje em expedição! Parece emocionante!!!! Viajar, ver coisas novas, tirar foto de novas coisas... TÃO LEGAL!"
    yy = block(d, 90, yy, txt, HAND(54), W - 180, (40, 34, 44), lh=64) + 26
    yy = block(d, 90, yy, "O Jericó é bem legal. E BONITO TAMBÉM! Espero que nos demos bem.", HAND(54), W - 180, (40, 34, 44), lh=64) + 26
    block(d, 90, yy, "Nos vemos jaja diarinho :3", HAND(56), W - 180, (40, 34, 44), lh=66)
    d.text((640, 950), "— Bela", font=HAND(46), fill=(40, 34, 44))
    save(creases(img, [470]), "mochila_diario.png")

    # 4. ARQUIVO MORTO — fichas e docs
    ficha("ficha_c11.png", "C-11",
          ["Nome: Jericó. C-11.", "Idade: 31.  Função: vaso.  Estado: arquivado.",
           "Observação: consertou a câmera do guia. O guia escolheu ele.", "Manter o recibo na sala de memória."],
          "ARQUIVADO", (520, 980), seed=31)
    ficha("ficha_c01.png", "C-01",
          ["Nome: riscado até furar o papel.", "Função: guia.  Estado: fora do arquivo.",
           "Observação: é o primeiro. Todos os outros passam por ele.", "Sem data de entrada."],
          "FORA DO ARQUIVO", (356, 980), photo=False, name_strike=True, seed=32)
    ficha("ficha_c13.png", "C-13",
          ["PASCOAL, CARLITO.", "Idade: 34.  Função: guia.  Estado: cooperativo.",
           "Memória recente: 87% intacta.", "Remorso: sim.", "Observação: Clama por Desi às vezes."],
          "COOPERATIVO", (486, 980), seed=33)
    ficha("ficha_c12.png", "C-12",
          ["NARCISO, ORIBELA.", "Idade: 29.  Entrada: 5874.  Função: Estudante.  Estado: estável.",
           "Observação: ela ainda chama por Carlito. Não deixar os dois no mesmo corredor."],
          "ESTÁVEL", (520, 980), seed=34)

    typed_doc("log_lynnus.png", "LOG — L. LINUS",
              ["A crisálida não preserva. Ela substitui. O corpo que entra não sai; o que sai aprendeu a falar com a voz de quem entrou.",
               "Eu escrevi isso no relatório e ninguém leu. O comitê queria resultados. Eu dei resultados.",
               "Se você está lendo isto, não olhe para ele. Ele aprende pelo olhar. A câmera é uma testemunha: enquanto ela grava, ele não pode tomar tudo."],
              "ARQUIVO MORTO  ·  LOG", title_size=52,
              header_small="T.U.R. — REGISTRO INTERNO", footnote="— L. Linus, 12/07/5913")

    # DIÁRIO DO CARLITO — última página (caderno, letra escura, borrões)
    W, H = 1000, 1320
    img = paper(W, H, seed=35, age=1.3)
    d = ImageDraw.Draw(img)
    # linhas de caderno
    for ly in range(120, H - 70, 58):
        d.line([(70, ly), (W - 70, ly)], fill=(158, 164, 176), width=1)
    d.line([(118, 70), (118, H - 60)], fill=(190, 110, 100), width=2)
    yy = 112
    txt = ("Eu não queria ter feito isso. Eu não queria ter feito isso. Eu não queria ter feito isso.\n[...]\n"
           "Ele era tão gentil comigo. Por que eu escolhi ele? Ele só queria meu bem. Por que eu escolhi ele? "
           "Ele consertou minha câmera. Por que eu escolhi ele?\n[...]\nQueria que alguém cuidasse bem das minhas câmeras.")
    for ln in wrap(d, txt, HAND(50), W - 210):
        if ln == "":
            yy += 12
            continue
        col = (28, 30, 46) if "[" not in ln else (90, 88, 92)
        d.text((134, yy), ln, font=HAND(50), fill=col)
        yy += 58
    # borrão/molhado
    ov = overlay(img)
    od = ImageDraw.Draw(ov)
    od.ellipse([520, 640, 760, 760], fill=(120, 108, 90, 60))
    od.ellipse([240, 900, 520, 980], fill=(120, 108, 90, 46))
    img = flatten(img, ov).filter(ImageFilter.GaussianBlur(0.4))
    save(img, "diario_carlito.png")

    typed_doc("analise_jerico.png", "ANÁLISE DO EXTERIOR — JERICÓ",
              ["Ele é agressivo, impulsivo e pelo jeito um pouco ritualístico. Todas as conversas que tivemos, Ele dizia poucas palavras, como se não tivesse muito vocabulário.",
               "Não tentem dialogar com Ele. Ele não parece alguém capaz de compreender o que dizemos.",
               "Tenham coragem cósmica. Não sejam o Pietro da história."],
              "ARQUIVO MORTO  ·  MESA DE LEITURA", title_size=44,
              header_small="T.U.R. — ANÁLISE DO EXTERIOR", stamp_text="CONFIDENCIAL", stamp_xy=(402, 1010))

    # QUADRO DE MEDICAÇÃO (tabela com flor e riscos)
    W, H = 1000, 1240
    img = paper(W, H, seed=41)
    d = ImageDraw.Draw(img)
    x, w = 92, W - 184
    header(d, x, 84, w, "ENFERMARIA — QUADRO DE MEDICAÇÃO", "T.U.R.", "ENFERMARIA  ·  POSTO  ·  ESTAÇÃO -3")
    d.text((x, 200), "QUADRO DE MEDICAÇÃO", font=TYPE(48), fill=INK)
    d.line([(x, 280), (x + w, 280)], fill=FADED, width=2)
    rows = ["C-01 a C-10 — em observação", "C-11 — suspenso", "C-12 —", "C-13 — riscado"]
    y = 320
    for i, r in enumerate(rows):
        d.text((x, y), r, font=TYPE(38), fill=INK)
        if i == 2:
            # flor desenhada a lápis + continuação
            fx = x + d.textlength("C-12 — ", font=TYPE(38)) + 26
            d.ellipse([fx, y + 14, fx + 16, y + 30], fill=(120, 120, 120))
            for k in range(5):
                ang = k * 1.2566
                px = fx + 8 + 22 * __import__("math").cos(ang)
                py = y + 22 + 22 * __import__("math").sin(ang)
                d.ellipse([px - 10, py - 10, px + 10, py + 10], outline=(110, 110, 112), width=3)
            d.line([(fx + 8, y + 34), (fx + 8, y + 78)], fill=(110, 110, 112), width=3)
            d.arc([fx + 8, y + 50, fx + 40, y + 74], 0, 180, fill=(110, 110, 112), width=3)
        if i == 3:
            # riscado: dois traços atravessando o meio das letras
            wtxt = d.textlength(r, font=TYPE(38))
            d.line([(x - 4, y + 24), (x + wtxt + 8, y + 22)], fill=INK, width=4)
            d.line([(x, y + 36), (x + wtxt + 4, y + 30)], fill=INK, width=3)
        y += 84
    # horários borrados
    for i in range(4):
        bx = x + 40 + i * 190
        ov = overlay(img)
        od = ImageDraw.Draw(ov)
        od.rounded_rectangle([bx, y + 40, bx + 150, y + 92], radius=10, fill=(120, 110, 92, 120))
        img = flatten(img, ov)
    d = ImageDraw.Draw(img)
    d.text((x, y + 110), "os horários estão borrados.", font=HAND(40), fill=PENCIL)
    footer(d, x, H - 100, w, "ENFERMARIA  ·  POSTO")
    save(img.filter(ImageFilter.GaussianBlur(0.3)), "medicacao.png")

    # ETIQUETA DE BERÇO
    W, H = 760, 470
    img = paper(W, H, tint=(226, 216, 194), seed=42)
    d = ImageDraw.Draw(img)
    d.ellipse([34, 34, 70, 70], outline=FADED, width=4)
    d.text((96, 36), "ENFERMARIA  ·  BERÇÁRIO", font=MONO(21), fill=FADED)
    yy = 104
    for ln in ["NÃO É CRIANÇA.", "NÃO CHORA.", "NÃO RECEBER VISITA."]:
        d.text((60, yy), ln, font=OSW(52), fill=(48, 26, 24))
        yy += 74
    d.text((60, yy + 14), "BERÇO Nº", font=MONO(22), fill=FADED)
    d.line([(190, yy + 48), (W - 70, yy + 48)], fill=FADED, width=2)
    d.text((W - 68, yy + 14), "—", font=MONO(24), fill=FADED)
    save(img, "etiqueta_berco.png")

    # 5. MÁQUINAS
    typed_doc("ordem_servico.png", "ORDEM DE SERVIÇO",
              ["Nível -3 sem energia entre 02h10 e 02h45.",
               "Válvulas 2 e 4: vazamento.",
               "O elevador de serviço voltou a parar no andar 7 sem chamado.",
               "Pedido de reposição: fusíveis de porcelana (3), fita VHS (12)."],
              "SALA DE MÁQUINAS  ·  PAINEL", title_size=58, header_small="T.U.R. — ORDEM DE SERVIÇO")

    # CADERNO DO MAQUINISTA (papel quadriculado, manuscrito)
    W, H = 1000, 1300
    img = paper(W, H, seed=43, age=1.2)
    d = ImageDraw.Draw(img)
    for gx in range(70, W - 60, 46):
        d.line([(gx, 60), (gx, H - 60)], fill=(168, 176, 190), width=1)
    for gy in range(60, H - 60, 46):
        d.line([(66, gy), (W - 60, gy)], fill=(168, 176, 190), width=1)
    d.line([(150, 60), (150, H - 60)], fill=(190, 110, 100), width=2)
    yy = 96
    lines = ["2 — o vapor subiu antes da hora. Fechei a principal.",
             "4 — a caldeira bateu a noite inteira. Não era a caldeira.",
             "7 — o gerador não é para a luz do corredor. É para o poço.",
             "11 — quem anda no corredor não sou eu."]
    for ln in lines:
        for sub in wrap(d, ln, HAND(48), W - 260):
            d.text((176, yy), sub, font=HAND(48), fill=BLUEINK)
            yy += 58
        yy += 34
    # nota na margem (escrita na vertical)
    img_t = Image.new("RGBA", (700, 80), (0, 0, 0, 0))
    dt = ImageDraw.Draw(img_t)
    dt.text((0, 0), "não desligue o painel; ele ouve.", font=HAND(46), fill=(40, 36, 34, 255))
    img_t = img_t.rotate(90, expand=True)
    ov = overlay(img)
    ov.alpha_composite(img_t, (W - 96, 620))
    img = flatten(img, ov)
    save(img, "caderno_maquinista.png")

    # 6. CAPELA
    W, H = 1000, 1414
    img = paper(W, H, tint=(234, 226, 208), seed=51)
    d = ImageDraw.Draw(img)
    # moldura
    d.rectangle([56, 56, W - 56, H - 56], outline=(120, 96, 52), width=4)
    d.rectangle([70, 70, W - 70, H - 70], outline=(120, 96, 52), width=1)
    d.text((W // 2 - 170, 108), "O PEDIDO DE PIEDADE", font=DISP(38), fill=(90, 44, 30))
    d.line([(W // 2 - 180, 168), (W // 2 + 180, 168)], fill=(120, 96, 52), width=2)
    yy = 210
    paras = ["É tudo que eu peço a quem estiver lendo isso. Piedade.",
             "Minha alma... ela foi corrompida pelo vazio capaz de preencher até o maior vão. O vazio está em mim. E se você está aqui, o vazio está em você.",
             "A chave para se manter é se perder de si mesmo. Uma mente incapaz de pensar. Uma alma incapaz de sentir.",
             "O que você escolhe? Não ser você, ou se perder de si mesmo? Se deseja a salvação, perante os riscos da perdição, abra os portões."]
    for p in paras:
        yy = block(d, 110, yy, p, SERIF(38), W - 220, (56, 40, 30), lh=50, gap=16, align="c") + 26
    img = img
    save(img, "pedido_piedade.png")

    # A QUARTA PALAVRA (mural pintado na parede: fundo pedra, letras ocres)
    W, H = 1000, 1200
    img = paper(W, H, tint=(112, 106, 92), seed=52, grain=18, age=1.6)
    d = ImageDraw.Draw(img)
    gold = (200, 168, 92)
    cream = (226, 214, 186)
    d.rectangle([40, 40, W - 40, H - 40], outline=gold, width=3)
    d.text((70, 80), "O SELO TEM QUATRO NOMES.", font=DISP(46), fill=cream)
    y = 200
    def glyph_tri(cx, cy, r):
        d.polygon([(cx, cy - r), (cx - r, cy + r * 0.8), (cx + r, cy + r * 0.8)], outline=gold, width=6)
    def glyph_eye_closed(cx, cy, r):
        d.arc([cx - r, cy - r, cx + r, cy + r], 20, 160, fill=gold, width=6)
        d.line([(cx - r, cy + r * 0.25), (cx + r, cy + r * 0.25)], fill=gold, width=6)
        for k in range(-2, 3):
            d.line([(cx + k * r * 0.4, cy + r * 0.3), (cx + k * r * 0.45, cy + r * 0.72)], fill=gold, width=4)
    def glyph_eye_open(cx, cy, r):
        d.ellipse([cx - r, cy - r * 0.6, cx + r, cy + r * 0.6], outline=gold, width=6)
        d.ellipse([cx - r * 0.3, cy - r * 0.3, cx + r * 0.3, cy + r * 0.3], fill=gold)
    def glyph_mouth(cx, cy, r):
        d.ellipse([cx - r, cy - r * 0.62, cx + r, cy + r * 0.62], outline=gold, width=6)
        d.arc([cx - r * 0.7, cy - r * 0.2, cx + r * 0.7, cy + r * 0.62], 0, 180, fill=gold, width=5)
    def glyph_hand(cx, cy, r):
        d.rounded_rectangle([cx - r * 0.55, cy - r * 0.2, cx + r * 0.55, cy + r * 0.8], radius=10, outline=gold, width=6)
        for k in range(4):
            fx = cx - r * 0.52 + k * r * 0.35
            d.line([(fx, cy - r * 0.2), (fx, cy - r * 0.78)], fill=gold, width=6)
        d.line([(cx + r * 0.55, cy + r * 0.1), (cx + r * 0.95, cy - r * 0.2)], fill=gold, width=6)
    rows = [("O triângulo é Agaleon.", glyph_tri), ("O olho fechado é Piedade.", glyph_eye_closed),
            ("A boca aberta é Perdição.", glyph_mouth), ("A mão virada é o que fica.", glyph_hand)]
    for txt, g in rows:
        g(170, y + 44, 52)
        d.text((270, y + 14), txt, font=SERIF(42), fill=cream)
        y += 132
    y += 16
    d.line([(70, y), (W - 70, y)], fill=gold, width=2)
    y += 34
    y = block(d, 70, y, "Os três primeiros se dizem em voz alta. O quarto não se diz.", SERIF(42), W - 140, cream, lh=54)
    save(img, "quarta_palavra.png")

    # AVISO NA ENTRADA (Crisálida)
    W, H = 1000, 760
    img = paper(W, H, tint=(224, 214, 192), seed=53)
    d = ImageDraw.Draw(img)
    d.text((70, 70), "CRISÁLIDA  ·  ANTESSALA", font=MONO(24), fill=FADED)
    d.line([(70, 120), (W - 70, 120)], fill=FADED, width=2)
    yy = 190
    yy = block(d, 70, yy, "Antes de entrar, deixe a câmera.", TYPE(56), W - 140, INK) + 70
    block(d, 70, yy, "O que fica não precisa dela.", TYPE(56), W - 140, INK)
    save(img, "aviso_crisalida.png")

    # 7. QUARTO? — recibo
    W, H = 760, 1040
    img = paper(W, H, tint=(232, 222, 200), seed=61, age=1.2)
    d = ImageDraw.Draw(img)
    d.text((70, 72), "RECIBO — JERICÓ", font=TYPE(52), fill=INK)
    d.text((70, 156), "Data: 12/07/5913.", font=TYPE(34), fill=INK)
    d.line([(70, 210), (W - 70, 210)], fill=FADED, width=2)
    yy = block(d, 70, 244, "Recebi de C. Pascoal uma câmera de ombro: engrenagem da fita comida, lente riscada. Troquei a engrenagem, limpei a lente. Ficou boa.", TYPE(34), W - 140, INK) + 36
    yy = block(d, 70, yy, "Pagamento: obrigado.", TYPE(34), W - 140, INK) + 50
    d.text((430, yy), "Jericó", font=HAND(64), fill=BLUEINK)
    d.line([(390, yy + 78), (W - 70, yy + 78)], fill=FADED, width=1)
    save(creases(img, [520]), "recibo_jerico.png")

    # 8. NOTA AMARELA
    W, H = 820, 600
    img = paper(W, H, tint=YELLOW, seed=62, grain=8, age=0.35)
    d = ImageDraw.Draw(img)
    d.text((70, 70), "POEOERR", font=TYPE(96), fill=(34, 32, 40))
    d.text((398, 424), "chave — a primeira", font=HAND(46), fill=(80, 74, 66))
    d.text((398, 490), "palavra da oração", font=HAND(46), fill=(80, 74, 66))
    d.line([(388, 408), (388, 556)], fill=(90, 86, 80), width=2)
    # sombra/faixa adesiva do post-it
    ov = overlay(img)
    od = ImageDraw.Draw(ov)
    od.rectangle([0, 0, W, 46], fill=(120, 96, 20, 36))
    od.rectangle([0, H - 30, W, H], fill=(120, 96, 20, 26))
    img = flatten(img, ov)
    save(img, "nota_amarela.png")

    # 9. ACHADOS — tíquete (frente + verso espelhado)
    W, H = 960, 560
    img = paper(W, H, tint=(226, 214, 186), seed=63)
    d = ImageDraw.Draw(img)
    d.rectangle([50, 60, W - 50, H - 110], outline=FADED, width=2)
    d.line([(250, 60), (250, H - 110)], fill=FADED, width=2)
    d.text((80, 90), "A-0417", font=TYPE(50), fill=INK)
    d.text((280, 90), "ACHADOS E PERDIDOS — TÍQUETE", font=TYPE(38), fill=INK)
    d.text((280, 160), "Data: 17/04/5863", font=TYPE(32), fill=INK)
    d.text((280, 214), "Nome: ——————————————", font=TYPE(32), fill=INK)
    d.text((280, 280), "(o começo do nome ficou na dobra)", font=HAND(40), fill=PENCIL)
    # verso espelhado (grafite fraca, invertida)
    rev = Image.new("RGBA", (420, 150), (0, 0, 0, 0))
    dr = ImageDraw.Draw(rev)
    dr.text((10, 10), "TSAMOH", font=TYPE(78), fill=(104, 100, 94, 170))
    dr.line([(10, 110), (400, 110)], fill=(120, 116, 110, 120), width=2)
    dr.line([(12, 150), (400, 108)], fill=(120, 116, 110, 120), width=2)
    rev = rev.transpose(Image.FLIP_LEFT_RIGHT)
    ov = overlay(img)
    ov.alpha_composite(rev, (500, 300))
    img = flatten(img, ov)
    save(img, "tiquete_a0417.png")

    # 10. CADERNO DE REGISTRO
    W, H = 1000, 1300
    img = paper(W, H, seed=64, age=1.2)
    d = ImageDraw.Draw(img)
    for ly in range(170, H - 80, 56):
        d.line([(70, ly), (W - 70, ly)], fill=(170, 164, 152), width=1)
    d.text((72, 72), "CADERNO DE REGISTRO", font=TYPE(52), fill=INK)
    d.text((72, 136), "ACHADOS E PERDIDOS  ·  BALCÃO", font=MONO(21), fill=FADED)
    d.line([(70, 170), (W - 70, 170)], fill=FADED, width=2)
    yy = 196
    for ln in ["A-0417 — 17/04/5863. Nome coberto pela dobra.",
               "B-1123 — data ilegível; o nome foi apagado.",
               "C-0091 — etiqueta rasgada; não dá para ler o nome."]:
        for sub in wrap(d, ln, HAND(50), W - 190):
            d.text((90, yy), sub, font=HAND(50), fill=BLUEINK)
            yy += 62
    yy += 30
    d.line([(70, yy), (W - 70, yy)], fill=FADED, width=1)
    yy += 22
    for ln in ["O verso do A-0417 está ao contrário.", "Tem uma lanterna de mesa aqui do lado.", "A luz pode revelar a grafite.", "A gaveta ao lado: cadeado de 4 dígitos. MMDD."]:
        for sub in wrap(d, ln, HAND(46), W - 190):
            d.text((90, yy), sub, font=HAND(46), fill=PENCIL)
            yy += 56
    save(img, "caderno_registro.png")

    # 11. CARTÃO DE HINO (frente e verso)
    W, H = 900, 1200
    img = paper(W, H, tint=(234, 226, 204), seed=65)
    d = ImageDraw.Draw(img)
    d.rectangle([46, 46, W - 46, H - 46], outline=(120, 96, 52), width=4)
    d.text((W // 2 - 140, 86), "FRENTE", font=MONO(26), fill=FADED)
    d.text((W // 2 - 230, 130), "HINO DE AGALEON", font=DISP(44), fill=(90, 44, 30))
    yy = 230
    words = ["AGALEON", "PIEDADE", "PERDIÇÃO"]
    fw = DISP(40)
    gap = 78
    total = sum(d.textlength(wd, font=fw) for wd in words) + gap * (len(words) - 1)
    wx = (W - total) / 2
    for wi, wd in enumerate(words):
        d.text((wx, yy), wd, font=fw, fill=INK)
        ww = d.textlength(wd, font=fw)
        if wi < len(words) - 1:
            ax = wx + ww + 22
            ay = yy + 26
            d.line([(ax, ay), (ax + gap - 54, ay)], fill=INK, width=4)
            d.polygon([(ax + gap - 54, ay - 9), (ax + gap - 36, ay), (ax + gap - 54, ay + 9)], fill=INK)
        wx += ww + gap
    yy += 76
    yy = block(d, 110, yy, "Acender nesta ordem. A terceira palavra abre a boca do Arquivo.", SERIF(36), W - 220, INK, align="c") + 28
    d.line([(120, yy), (W - 120, yy)], fill=(120, 96, 52), width=2)
    yy += 26
    d.text((W // 2 - 110, yy), "VERSO", font=MONO(26), fill=FADED)
    yy += 50
    yy = block(d, 100, yy, "O selo de Agaleon tem quatro símbolos.", SERIF(36), W - 200, INK, align="c") + 16
    rows = ["Triângulo = Agaleon.", "Olho fechado = Piedade.", "Boca aberta = Perdição.", "Mão virada = o que fica."]
    for r in rows:
        yy = block(d, 100, yy, r, SERIF(38), W - 200, INK, align="c") + 6
    yy += 22
    block(d, 100, yy, "A carta do confessionário usa a mesma legenda. Compare os símbolos antes de concluir.", HAND(38), W - 200, PENCIL, align="c")
    save(img, "cartao_hino.png")

    # 12. MANUAL DE CRIPTOGRAFIA
    W, H = 1000, 1414
    img = paper(W, H, seed=66)
    d = ImageDraw.Draw(img)
    x, w = 92, W - 184
    header(d, x, 84, w, "T.U.R. — MANUAL DE CAMPO", "T.U.R.", "MANUAL DE CRIPTOGRAFIA  ·  ESTAÇÃO -3")
    d.text((x, 200), "MANUAL DE CRIPTOGRAFIA", font=TYPE(46), fill=INK)
    d.text((x, 262), "Tabela de Vigenère — exemplo de campo.", font=HAND(40), fill=FADED)
    # grade Vigenère 8×8
    letters = "ABCDEFGHIJKLMNOP"
    gx, gy, cs = x + 40, 340, 62
    for r in range(8):
        for c in range(8):
            lx = gx + c * cs
            ly = gy + r * cs
            d.rectangle([lx, ly, lx + cs, ly + cs], outline=FADED, width=1)
            ch = letters[(r + c) % 16]
            d.text((lx + 22, ly + 14), ch, font=MONO(28), fill=INK if r == 0 or c == 0 else FADED)
    yy = gy + 8 * cs + 46
    yy = block(d, x, yy, "Chave: AGALEON.", TYPE(40), w, INK) + 8
    yy = block(d, x, yy, "Texto: POEOERR.", TYPE(40), w, INK) + 26
    yy = block(d, x, yy, "A nota amarela do Escritório está cifrada assim: as sete letras POEOERR, letra por letra, contra a chave AGALEON.", TYPE(33), w, INK) + 22
    yy = block(d, x, yy, "A tabela não resolve a nota por você: a primeira palavra da oração é a chave e a foto do peixe dá o ano.", TYPE(33), w, INK) + 20
    footer(d, x, H - 100, w, "ARQUIVO MORTO  ·  MESA DE LEITURA")
    save(img, "manual_criptografia.png")

    # 13. MISSAL DE AGALEON
    W, H = 1000, 1414
    img = paper(W, H, tint=(230, 220, 198), seed=67)
    d = ImageDraw.Draw(img)
    d.rectangle([54, 54, W - 54, H - 54], outline=(110, 86, 44), width=5)
    d.rectangle([70, 70, W - 70, H - 70], outline=(110, 86, 44), width=1)
    d.text((150, 100), "MISSAL DE AGALEON", font=DISP(44), fill=(92, 44, 28))
    d.line([(150, 164), (W - 150, 164)], fill=(110, 86, 44), width=2)
    yy = 220
    for ln in ["Agaleon, que sela o ninho;", "Piedade, que fecha os olhos;", "Perdição, que abre a boca."]:
        yy = block(d, 120, yy, ln, SERIF(48), W - 240, (54, 38, 26), align="c") + 8
    yy += 26
    yy = block(d, 130, yy, "Que o que está dentro não saia; que o que está fora não entre; que a crisálida se lembre de nós.", SERIF(40), W - 260, (54, 38, 26), align="c") + 46
    # terceira palavra sublinhada a lápis
    word = "PERDICAO"
    wy = yy + 30
    wpx = (W - d.textlength(word, font=TYPE(58))) / 2
    d.text((wpx, wy), word, font=TYPE(58), fill=(54, 50, 46))
    d.line([(wpx - 14, wy + 74), (wpx + d.textlength(word, font=TYPE(58)) + 14, wy + 76)], fill=PENCIL, width=4)
    d.line([(wpx - 8, wy + 84), (wpx + d.textlength(word, font=TYPE(58)) + 4, wy + 82)], fill=PENCIL, width=3)
    save(img, "missal.png")

    # 14. BILHETE — G. VOLTORN
    bilhete_glados()

    # 15. CADERNO DE TRANSFERÊNCIAS (GAVETA — VOLTORN)
    W, H = 1000, 1320
    img = paper(W, H, seed=69, age=1.15)
    d = ImageDraw.Draw(img)
    for ly in range(120, H - 70, 58):
        d.line([(70, ly), (W - 70, ly)], fill=(170, 168, 158), width=1)
    d.line([(118, 70), (118, H - 60)], fill=(190, 110, 100), width=2)
    yy = 108
    txt = "Chave do armário do Dr. Linus — recebida em 12/07; transferida para o Arquivo Morto, caixa 13. A porta do Arquivo abre com a terceira palavra da oração de Agaleon."
    for ln in wrap(d, txt, HAND(44), W - 200):
        d.text((134, yy), ln, font=HAND(44), fill=BLUEINK)
        yy += 54
    yy += 22
    d.line([(130, yy), (W - 100, yy)], fill=FADED, width=1)
    yy += 16
    for ln in ["Agaleon, que sela o ninho;", "Piedade, que fecha os olhos;", "Perdição, que abre a boca."]:
        d.text((134, yy), ln, font=HAND(46), fill=BLUEINK)
        yy += 54
    wy = yy - 54
    d.line([(390, wy + 48), (620, wy + 50)], fill=PENCIL, width=4)
    yy += 26
    for ln in wrap(d, "Também: uma chave de fenda pequena, ainda com graxa; um grampo de cabelo da Oribela e uma fita VHS: FITA 02 — ORIBELA NARCISO — NÃO REPRODUZIR.", HAND(40), W - 200):
        d.text((134, yy), ln, font=HAND(40), fill=PENCIL)
        yy += 48
    save(img, "caderno_transferencias.png")

    # 16. PLANTA DA CASA (planta + legenda)
    src = Image.open(os.path.join(ROOT, "assets", "textures", "house_plan.png")).convert("RGB")
    pw = 1000
    ph = int(src.size[1] * pw / src.size[0])
    plan = src.resize((pw, ph), Image.LANCZOS)
    cap = "A casa de madeira mede 9,2 m por 5,6 m. Quatro janelas: duas na sala, uma na cozinha, uma no quarto. A cozinha e a sala não têm porta entre si; o quarto tem. Na parede sul, há uma porta que a maquete não mostra. A maquete sobre a mesa está na escala 1:50."
    tmp = paper(1000, 300, seed=70)
    td = ImageDraw.Draw(tmp)
    wrap_lines = wrap(td, cap, TYPE(30), 860)
    needed = 60 + len(wrap_lines) * 44 + 50
    img = paper(1000, ph + needed, seed=70)
    img.paste(plan, (0, 0))
    d = ImageDraw.Draw(img)
    d.line([(60, ph + 10), (940, ph + 10)], fill=FADED, width=2)
    yy = ph + 30
    for ln in wrap_lines:
        d.text((70, yy), ln, font=TYPE(30), fill=INK)
        yy += 44
    save(img, "planta_casa.png")

    # 16b. ARQUIVO MORTO — DOCUMENTOS (compilação de fichas/log na mesa de leitura)
    W, H = 1000, 1414
    img = paper(W, H, seed=72)
    d = ImageDraw.Draw(img)
    x, w = 92, W - 184
    header(d, x, 84, w, "T.U.R. — ARQUIVO MORTO", "T.U.R.", "ARQUIVO MORTO  ·  MESA DE LEITURA  ·  ESTAÇÃO -3")
    d.text((x, 200), "DOCUMENTOS DO PROCESSO", font=TYPE(46), fill=INK)
    d.line([(x, 274), (x + w, 274)], fill=FADED, width=2)
    yy = 306
    blocks = [("FICHA C-13", "“Nome: Carlito Pascoal. Idade: 34. Função: guia. Estado: cooperativo. Memória recente: 87% intacta. Observação: ele não se lembra de Oribela nem de Jericó. Manter assim.”"),
              ("FICHA C-12", "“Nome: Oribela Narciso. Idade: 29. Entrada: 5874. Função: Estudante. Estado: estável. Observação: ela ainda chama por Carlito. Não deixar os dois no mesmo corredor.”"),
              ("LOG DO LINUS", "[CRIPTOGRAFADO]"),
              ("MEMORANDO T.U.R.", "“EXPEDIÇÃO DE RECUPERAÇÃO. Objetivo: reconhecimento do Nível -3. Pagamento: 45 dias.”")]
    for lab, txt in blocks:
        d.text((x, yy), lab, font=MONO(24), fill=RED)
        yy += 34
        yy = block(d, x, yy, txt, TYPE(28), w, INK, lh=40, gap=14) + 22
        d.line([(x, yy), (x + w, yy)], fill=(180, 166, 140), width=1)
        yy += 18
    footer(d, x, H - 100, w, "ARQUIVO MORTO  ·  MESA DE LEITURA")
    save(img, "arquivo_documentos.png")

    # 17. QUADRO DE CORTIÇA (composição)
    W, H = 1300, 900
    rnd = random.Random(71)
    img = Image.new("RGB", (W, H), (150, 110, 70))
    d = ImageDraw.Draw(img)
    for _ in range(26000):
        x, y = rnd.randint(0, W), rnd.randint(0, H)
        c = rnd.randint(-26, 26)
        d.point((x, y), fill=(150 + c, 110 + c, 72 + c))
    img = img.filter(ImageFilter.GaussianBlur(0.5))
    d = ImageDraw.Draw(img)
    d.rectangle([20, 20, W - 20, H - 20], outline=(72, 52, 32), width=16)
    items = [("cork_team.png", (300, 240), -4.0, (170, 76)),
             ("cork_map.png", (360, 270), 3.0, (660, 66)),
             ("cork_news.png", (220, 264), 2.5, (150, 470)),
             ("fish_photo.png", (230, 280), -3.5, (880, 470))]
    for fn, size, ang, xy in items:
        p = Image.open(os.path.join(ROOT, "assets", "props", fn)).convert("RGB").resize(size, Image.LANCZOS)
        p = p.rotate(ang, expand=True, resample=Image.BICUBIC)
        img.paste(p, xy)
        # percevejo
        px, py = xy[0] + p.size[0] // 2, xy[1] + 12
        d.ellipse([px - 9, py - 9, px + 9, py + 9], fill=(150, 30, 24), outline=(80, 14, 12))
    d.text((700, 820), "Piedade — 1998–2004", font=HAND(34), fill=(40, 30, 22))
    save(img, "quadro_cortica.png")


if __name__ == "__main__":
    main()
