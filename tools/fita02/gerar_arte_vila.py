#!/usr/bin/env python3
"""Artes da Vila (bloco b): as 13 pranchas do RAM-502 com rodapé datado (mente) e o ponto amarelo
(diz a data de verdade). Gera assets/fita02/tex/vila/planta_XX.jpg (prancha) e ponto_XX.jpg (macro do ponto).
  python3.12 tools/fita02/gerar_arte_vila.py"""
import os, random
from PIL import Image, ImageDraw, ImageFont, ImageFilter
RAIZ = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
FON = os.path.join(RAIZ, "assets/fonts")
S5 = os.path.join(RAIZ, "assets/fita02/setor05/502")
OUT = os.path.join(RAIZ, "assets/fita02/tex/vila")
os.makedirs(OUT, exist_ok=True)
MAQ = os.path.join(FON, "SpecialElite.ttf"); MAO = os.path.join(FON, "Caveat.ttf")
if not os.path.exists(MAQ): MAQ = os.path.join(FON, "PatrickHand.ttf")
if not os.path.exists(MAO): MAO = MAQ
MAQ = MAQ if os.path.exists(MAQ) else os.path.join(FON, "PatrickHand.ttf")
# data escrita no ponto (verdade) e no rodapé (mentira), dd/mm/ano
PONTO = {1: "03/11/5911", 2: "21/09/5911", 3: "05/01/5912", 4: "02/01/5912", 5: "17/06/5911", 6: "28/12/5911",
         7: "09/03/5911", 8: "30/10/5911", 9: "14/02/5912", 10: "22/05/5911", 11: "11/04/5911", 12: "01/07/5911", 13: "08/08/5911"}
RODAPE = {1: "17/04/5911", 2: "03/09/5911", 3: "28/11/5911", 4: "19/01/5912", 5: "12/12/5911", 6: "07/03/5911",
          7: "25/10/5911", 8: "14/05/5911", 9: "06/08/5911", 10: "30/01/5911", 11: "02/09/5911", 12: "19/06/5911", 13: "23/02/5911"}
assert max(PONTO.values(), key=lambda s: (s[6:], s[3:5], s[:2])) == PONTO[9]
assert max(RODAPE.values(), key=lambda s: (s[6:], s[3:5], s[:2])) == RODAPE[4]
L, A = 900, 1340


def papel(w, h, base=(223, 213, 192)):
    rnd = random.Random(w * 7 + h)
    im = Image.new("RGB", (w, h), base)
    px = im.load()
    for i in range(0, w * h, 3):
        x, y = i % w, i // w
        d = rnd.randint(-7, 7)
        r, g, b = px[x, y]
        px[x, y] = (max(0, min(255, r + d)), max(0, min(255, g + d - 2)), max(0, min(255, b + d - 4)))
    return im


def prancha(i):
    im = papel(L, A)
    dr = ImageDraw.Draw(im)
    folha = Image.open(os.path.join(S5, "RAM-502_folha_%02d.png" % i)).convert("RGB")
    w = 820; h = int(folha.height * w / folha.width)
    im.paste(folha.resize((w, h), Image.LANCZOS), ((L - w) // 2, 44))
    dr.rectangle([(L - w) // 2 - 2, 42, (L + w) // 2 + 2, 44 + h + 2], outline=(90, 78, 60), width=2)
    # o ponto amarelo (fica em cima do desenho, num canto do rascunho)
    rnd = random.Random(900 + i)
    dx = (L - w) // 2 + rnd.randint(120, w - 130); dy = 44 + h - rnd.randint(80, 150)
    dr.ellipse([dx - 17, dy - 17, dx + 17, dy + 17], fill=(240, 208, 36), outline=(120, 100, 20), width=2)
    dr.ellipse([dx - 9, dy - 10, dx + 2, dy - 3], fill=(252, 236, 130))
    # rodapé impresso (a mentira)
    y = 44 + h + 44
    dr.line([(70, y - 18), (L - 70, y - 18)], fill=(70, 60, 48), width=2)
    f1 = ImageFont.truetype(MAQ, 40); f2 = ImageFont.truetype(MAQ, 30)
    t1 = "PLANTA N\u00ba %02d" % i
    t2 = "LEVANTADA EM %s" % RODAPE[i]
    dr.text((72, y), t1, font=f1, fill=(40, 34, 28))
    dr.text((L - 72 - dr.textlength(t2, font=f2), y + 8), t2, font=f2, fill=(40, 34, 28))
    # sujeira leve
    im = im.filter(ImageFilter.GaussianBlur(0.4))
    im.save(os.path.join(OUT, "planta_%02d.jpg" % i), quality=86)


def ponto(i):
    im = papel(560, 340, (226, 214, 188))
    dr = ImageDraw.Draw(im)
    cx, cy = 150, 170
    dr.ellipse([cx - 92, cy - 92, cx + 92, cy + 92], fill=(240, 208, 36), outline=(110, 92, 20), width=5)
    dr.ellipse([cx - 50, cy - 56, cx + 14, cy - 14], fill=(252, 236, 130))
    fm = ImageFont.truetype(MAO, 78)
    dr.text((268, 108), PONTO[i], font=fm, fill=(30, 60, 130))
    dr.text((268, 200), "s\u00e9rie %02d" % i, font=ImageFont.truetype(MAO, 40), fill=(70, 70, 80))
    im = im.rotate(-1.2, fillcolor=(226, 214, 188), resample=Image.BICUBIC)
    im.save(os.path.join(OUT, "ponto_%02d.jpg" % i), quality=88)


if __name__ == "__main__":
    for i in range(1, 14):
        prancha(i); ponto(i)
    print("vila: 13 pranchas + 13 pontos em", OUT)
