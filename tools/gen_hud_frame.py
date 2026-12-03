#!/usr/bin/env python3.12
"""Moldura de viewfinder para o HUD: cantos, riscos e scanlines discretas."""
from pathlib import Path

from PIL import Image, ImageDraw

OUT = Path(__file__).resolve().parent.parent / "assets" / "textures"
W, H = 1280, 720
img = Image.new("RGBA", (W, H), (0, 0, 0, 0))
d = ImageDraw.Draw(img)

ink = (214, 208, 188, 150)
dim = (214, 208, 188, 55)
margin = 26
length = 58
thick = 2

# Cantos de viewfinder.
for x, y, sx, sy in [
    (margin, margin, 1, 1),
    (W - margin, margin, -1, 1),
    (margin, H - margin, 1, -1),
    (W - margin, H - margin, -1, -1),
]:
    d.line((x, y, x + sx * length, y), fill=ink, width=thick)
    d.line((x, y, x, y + sy * length), fill=ink, width=thick)
    d.line((x, y, x + sx * 12, y + sy * 12), fill=dim, width=1)

# Marcas de enquadramento no topo e base.
for x in range(190, W - 190, 80):
    d.line((x, margin, x + 22, margin), fill=dim, width=1)
    d.line((x, H - margin, x + 22, H - margin), fill=dim, width=1)

# Scanlines quase invisíveis (VHS já cobre o resto).
for y in range(0, H, 4):
    d.line((0, y, W, y), fill=(0, 0, 0, 9), width=1)

# Poeira e riscos de fita.
for i in range(46):
    x = (i * 263 + 91) % W
    y = (i * 137 + 47) % H
    d.line((x, y, x + 2 + (i % 5), y + 1), fill=(230, 225, 205, 32), width=1)
for i in range(12):
    x = (i * 311 + 17) % W
    y = (i * 193 + 73) % H
    d.line((x, y, x + 1, y + 12 + i % 9), fill=(230, 225, 205, 20), width=1)

# Etiqueta de fita no canto inferior esquerdo (bem sutil).
d.rectangle((margin + 6, H - margin - 42, margin + 156, H - margin - 22), outline=(199, 155, 75, 90), width=1)
d.line((margin + 12, H - margin - 32, margin + 90, H - margin - 32), fill=(199, 155, 75, 60), width=1)

img.save(OUT / "hud_frame.png")
print("wrote", OUT / "hud_frame.png")
