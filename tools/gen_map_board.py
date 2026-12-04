#!/usr/bin/env python3.12
"""Placa física do mapa no corredor do Capítulo 1."""
from pathlib import Path

from PIL import Image, ImageDraw, ImageFont

OUT = Path(__file__).resolve().parent.parent / "assets" / "textures"
base = Image.open(OUT / "map_paper.png").convert("RGB").resize((1024, 680))
d = ImageDraw.Draw(base)


def font(path: str, size: int):
    try:
        return ImageFont.truetype(path, size)
    except Exception:
        return ImageFont.load_default()


mono = font("C:/Users/lucas/Documents/Projetos programação/DreamMazeCarlito/assets/fonts/IBMPlexMono-Regular.ttf", 42)
small = font("C:/Users/lucas/Documents/Projetos programação/DreamMazeCarlito/assets/fonts/IBMPlexMono-Regular.ttf", 30)
title = font("C:/Users/lucas/Documents/Projetos programação/DreamMazeCarlito/assets/fonts/Cinzel.ttf", 72)

ink = (42, 33, 21)
red = (118, 32, 22)
faded = (86, 70, 48)

d.rectangle((28, 26, 996, 654), outline=faded, width=2)
d.text((54, 30), "PLANTA DO ARQUIVO", font=title, fill=ink)
d.text((56, 104), "SETOR 04  //  CORREDOR DE ACESSO", font=small, fill=faded)
d.line((54, 132, 970, 132), fill=faded, width=2)

# corredor vertical, como visto pelo jogador
d.rectangle((352, 160, 670, 600), outline=ink, width=8)
d.rectangle((380, 186, 642, 576), outline=faded, width=4)
for y in range(210, 570, 46):
    d.line((352, y, 332, y), fill=faded, width=4)
    d.line((670, y, 690, y), fill=faded, width=4)

# porta do escritório na parede esquerda, no meio do corredor
d.rectangle((334, 390, 370, 442), outline=ink, fill=(126, 78, 31), width=5)
d.text((382, 400), "ESCRITÓRIO", font=mono, fill=ink)
d.line((352, 390, 352, 358), fill=red, width=8)
d.polygon([(352, 346), (334, 376), (370, 376)], fill=red)

# quadro de mapa no fim
d.rectangle((526, 164, 624, 224), outline=ink, fill=(190, 160, 98), width=5)
d.text((540, 176), "MAPA", font=mono, fill=ink)

# jogador no fim, voltando para a porta
d.ellipse((492, 180, 530, 218), outline=red, width=8)
d.text((540, 184), "VOCÊ", font=mono, fill=red)
d.line((511, 230, 511, 350), fill=red, width=8)
d.polygon([(511, 368), (493, 338), (529, 338)], fill=red)
d.text((540, 260), "VOLTE ATÉ", font=small, fill=red)
d.text((540, 292), "O ESCRITÓRIO", font=small, fill=red)

d.text((54, 620), "PROJETO RAM  ·  SETOR 04  ·  USO INTERNO", font=small, fill=faded)
base.save(OUT / "map_board.png")
print("wrote", OUT / "map_board.png")
