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


# fontes definidas junto da planta (caminhos relativos ao projeto)

ink = (42, 33, 21)
red = (118, 32, 22)
faded = (86, 70, 48)

# A planta usa as mesmas medidas de `_build_maze` (32 x 25 m): x [-16, 16],
# z [-12.5, 12.5], com +z para a entrada sul. O mapa não marca posição nem
# solução; é uma planta do labirinto, não do corredor de acesso.
S = 16.0
CX = 512.0
CY = 380.0
FONTS = OUT.parent / "fonts"
label = font(str(FONTS / "IBMPlexMono-Regular.ttf"), 21)
mono = font(str(FONTS / "IBMPlexMono-Regular.ttf"), 22)
small = font(str(FONTS / "IBMPlexMono-Regular.ttf"), 19)
title = font(str(FONTS / "Cinzel.ttf"), 58)
num = font(str(FONTS / "IBMPlexMono-Regular.ttf"), 26)
key_num = font(str(FONTS / "IBMPlexMono-Regular.ttf"), 20)
key_font = font(str(FONTS / "IBMPlexMono-Regular.ttf"), 21)


def p(x: float, z: float) -> tuple[float, float]:
    return (CX + x * S, CY + z * S)


def wall(a: tuple[float, float], b: tuple[float, float], width: int = 6) -> None:
    d.line((p(*a), p(*b)), fill=ink, width=width)


def h_wall(z: float, x0: float, x1: float, openings: tuple[float, ...] = ()) -> None:
    cursor = x0
    for center in sorted(openings):
        left = center - 0.66
        right = center + 0.66
        if left > cursor:
            wall((cursor, z), (left, z), 7)
        cursor = max(cursor, right)
    if cursor < x1:
        wall((cursor, z), (x1, z), 7)


def v_wall(x: float, z0: float, z1: float, width: int = 6) -> None:
    wall((x, z0), (x, z1), width)


def door(cx: float, z: float, number: int) -> None:
    x, y = p(cx, z)
    # vão visual fiel à porta de 1,32 m; o número fica ao lado, não em cima
    # da parede, e os batentes vermelhos mostram que isto é uma passagem.
    d.rectangle((x - 13, y - 5, x + 13, y + 5), fill=(198, 183, 148))
    for sx in (-12, 12):
        d.line((x + sx, y - 9, x + sx, y + 9), fill=red, width=2)
    ty = y + (23 if z > 0 else -23)
    d.text((x, ty), str(number), font=num, fill=red, anchor="mm")


d.rectangle((28, 26, 996, 654), outline=faded, width=2)
d.text((54, 30), "PLANTA DO LABIRINTO", font=title, fill=ink)
d.text((56, 100), "SETOR 04  //  NÍVEL -3  //  ARQUIVO", font=small, fill=faded)
d.line((54, 132, 970, 132), fill=faded, width=2)

# perímetro, vãos reais de 1,32 m
# limpa a textura de papel apenas na área da planta para as paredes não se
# confundirem com manchas/grid do fundo.
d.rectangle((236, 166, 780, 596), fill=(198, 183, 148))
h_wall(12.5, -16.0, 16.0, (-11.0, -5.5, 0.0, 5.5, 11.0))
h_wall(-12.5, -16.0, 16.0, (-8.0,))
v_wall(-16.0, -12.5, 12.5, 7)
v_wall(16.0, -12.5, 12.5, 7)

# divisórias esquerdas: 9 m horizontais e 5,6 m verticais
for z in (-7.0, -1.5, 4.0):
    wall((-13.3, z), (-4.3, z), 5)
    v_wall(-4.3, z, z + 5.6, 5)

# divisórias direitas: 7 m horizontais e 5,2 m verticais
for z in (-8.0, -2.0, 5.0):
    wall((5.5, z), (12.5, z), 5)
    v_wall(5.5, max(-12.5, z - 5.2), z, 5)

# passagem central
wall((-3.5, -9.0), (3.5, -9.0), 5)

# portas do perímetro: os números remetem para a legenda à direita
door(-11.0, 12.5, 1)
door(-5.5, 12.5, 2)
door(0.0, 12.5, 3)
door(5.5, 12.5, 4)
door(11.0, 12.5, 5)
door(-8.0, -12.5, 6)

# legenda numerada; os nomes são os mesmos de map_ui.gd
key = [
    ["ESCRITÓRIO"],
    ["ACHADOS E", "PERDIDOS"],
    ["CAPELA"],
    ["ARQUIVO MORTO"],
    ["ENFERMARIA"],
    ["SALA DE", "MÁQUINAS"],
]
d.text((785, 166), "SALAS", font=small, fill=faded)
ky = 196
for i, lines in enumerate(key, start=1):
    d.ellipse((785, ky - 11, 807, ky + 11), outline=red, fill=(198, 183, 148), width=2)
    d.text((796, ky), str(i), font=key_num, fill=red, anchor="mm")
    for j, line in enumerate(lines):
        d.text((813, ky - 10 + j * 18), line, font=key_font, fill=ink)
    ky += 27 + (len(lines) - 1) * 18

# norte, deslocado da legenda e com folga da linha do cabeçalho
nx, ny = 950, 152
d.line((nx, ny + 30, nx, ny), fill=ink, width=3)
d.polygon([(nx, ny - 3), (nx - 8, ny + 12), (nx + 8, ny + 12)], fill=ink)
d.text((nx, ny + 38), "N", font=mono, fill=ink, anchor="mm")

# escala e legenda
bx, by = 230, 612
d.line((bx, by, bx + int(2 * S), by), fill=ink, width=2)
for i in (0, 1, 2):
    tx = bx + int(i * S)
    d.line((tx, by - 4, tx, by + 4), fill=ink, width=2)
d.text((bx, by + 12), "0", font=small, fill=faded, anchor="ma")
d.text((bx + int(2 * S), by + 12), "2 m", font=small, fill=faded, anchor="ma")

d.line((700, 612, 730, 612), fill=ink, width=6)
d.text((738, 607), "PAREDE", font=label, fill=ink)
d.text((54, 640), "PROJETO RAM  ·  SETOR 04  ·  USO INTERNO", font=small, fill=faded)
base.save(OUT / "map_board.png")
print("wrote", OUT / "map_board.png")
