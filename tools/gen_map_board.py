#!/usr/bin/env python3.12
"""Mapa-mural do corredor: UMA planta por andar (B2 + 00..10), um labirinto e
uma sala por andar. O B2 usa o layout fixo (data/labyrinth_layout.json) com os
vãos de sala selados, igual ao 3D. Os andares 01..10 são plantas de referência
(esquemáticas) do labirinto gerado — a planta viva fica no mapa do jogador (Tab).

Gera assets/textures/map_board.png (2048x1256).
"""
from __future__ import annotations

import json
import math
import random
import sys
from pathlib import Path

from PIL import Image, ImageDraw

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "tools"))
from gen_documents import aged_paper, edge_burn, fold, coffee_ring, font, text_center  # noqa: E402

TEX = ROOT / "assets" / "textures"
DATA = ROOT / "data" / "labyrinth_layout.json"

W, H = 2048, 1256
# Grade derivada do layout (35x26 desde +120%): nada de 16/12 fixo.
_LAYOUT = json.loads(DATA.read_text(encoding="utf-8"))
_GRID = _LAYOUT.get("grid", {})
COLS = int(_GRID.get("cols", 16))
ROWS = int(_GRID.get("rows", 12))
_ENTRY = _LAYOUT.get("entry", {})
_ECELL = _ENTRY.get("cell", [COLS // 2])
ELEV_COL = int(_ECELL[0]) if isinstance(_ECELL, list) and _ECELL else COLS // 2
CELL = float(_GRID.get("cell", 2.0))
_ORIG = _GRID.get("origin", [8.0, 6.0])
X0, Z0 = float(_ORIG[0]), float(_ORIG[1])

FLOORS = [
    (-2, "B2", "LABIRINTO"),
    (0, "00", "CORREDOR"),
    (1, "01", "ESCRITÓRIO"),
    (2, "02", "ACHADOS E PERDIDOS"),
    (3, "03", "ARQUIVO MORTO"),
    (4, "04", "ENFERMARIA"),
    (5, "05", "CAPELA"),
    (6, "06", "SALA DE MÁQUINAS"),
    (7, "07", "ANDAR 7"),
    (9, "09", "QUARTO?"),
    (10, "10", "CRISÁLIDA"),
]

N, E, S, Wd = 1, 2, 4, 8


def cell_for_door(side: str, pos, x0, z0, cell, cols, rows):
    if side == "W":
        col, row, bit = 0, int(math.floor((pos[1] - z0) / cell)), 8
    elif side == "E":
        col, row, bit = cols - 1, int(math.floor((pos[1] - z0) / cell)), 2
    elif side == "S":
        col, row, bit = int(math.floor((pos[0] - x0) / cell)), rows - 1, 4
    elif side == "N":
        col, row, bit = int(math.floor((pos[0] - x0) / cell)), 0, 1
    else:
        return None
    if col < 0 or col >= cols or row < 0 or row >= rows:
        return None
    return col, row, bit


def b2_walls():
    d = json.loads(DATA.read_text(encoding="utf-8"))
    grid = d["grid"]
    x0, z0 = grid["origin"]
    cell = float(grid["cell"])
    cols, rows = int(grid["cols"]), int(grid["rows"])
    walls = [list(r) for r in d["walls"]]
    for room in d.get("rooms", []):
        slots = room.get("door_slots") or ([room["door"]] if room.get("door") else [])
        for slot in slots:
            seal = cell_for_door(str(room.get("side", "S")), slot, x0, z0, cell, cols, rows)
            if seal:
                c, r, bit = seal
                walls[r][c] |= bit
    return walls


def gen_maze(seed_value: int, braid=0.8):
    """Porta do MazeGen (backtracker + braid), mesma convenção de bits."""
    rng = random.Random(seed_value)
    walls = [[15] * COLS for _ in range(ROWS)]
    visited = {(0, 0)}
    stack = [(0, 0)]
    dirs = [((1, 0), E, Wd), ((-1, 0), Wd, E), ((0, 1), S, N), ((0, -1), N, S)]
    while stack:
        cur = stack[-1]
        opts = []
        for (dx, dz), a, b in dirs:
            nb = (cur[0] + dx, cur[1] + dz)
            if 0 <= nb[0] < COLS and 0 <= nb[1] < ROWS and nb not in visited:
                opts.append((nb, a, b))
        if not opts:
            stack.pop()
            continue
        nb, a, b = opts[rng.randrange(len(opts))]
        walls[cur[1]][cur[0]] &= ~a
        walls[nb[1]][nb[0]] &= ~b
        visited.add(nb)
        stack.append(nb)
    for r in range(ROWS):
        for c in range(COLS):
            bits = walls[r][c]
            if sum(1 for b in (N, E, S, Wd) if not bits & b) != 1:
                continue
            if rng.random() > braid:
                continue
            cand = []
            for (dx, dz), a, b in dirs:
                if not bits & a:
                    continue
                nb = (c + dx, r + dz)
                if 0 <= nb[0] < COLS and 0 <= nb[1] < ROWS:
                    cand.append((nb, a, b))
            if not cand:
                continue
            nb, a, b = cand[rng.randrange(len(cand))]
            walls[r][c] &= ~a
            walls[nb[1]][nb[0]] &= ~b
    return walls


def floor_plan(floor_num: int):
    """Devolve (walls, dcol) com o vão do elevador aberto no sul (col 8)."""
    if floor_num == -2:
        walls = b2_walls()
        walls[ROWS - 1][ELEV_COL] &= ~S
        return walls, -1
    rng = random.Random(1000 + floor_num)  # planta de referência (não a do run)
    walls = gen_maze(rng.randrange(1, 1 << 30))
    dcol = 2 + rng.randrange(max(1, COLS - 4))
    walls[ROWS - 1][ELEV_COL] &= ~S
    walls[0][dcol] &= ~N
    return walls, dcol


def main() -> None:
    img = aged_paper(W, H, 77, base=(232, 224, 198), dark=(190, 172, 132), blotch=0.35, foxing=0.5)
    d = ImageDraw.Draw(img, "RGBA")
    ink = (34, 28, 20, 240)
    red = (132, 34, 24, 235)
    faded = (86, 70, 48, 210)

    f_title = font("Cinzel.ttf", 62)
    f_sub = font("IBMPlexMono-Regular.ttf", 24)
    f_head = font("IBMPlexMono-Medium.ttf", 23)
    f_small = font("IBMPlexMono-Regular.ttf", 17)
    f_tiny = font("IBMPlexMono-Regular.ttf", 15)

    d.rectangle((22, 18, W - 22, H - 18), outline=faded, width=3)
    d.text((56, 40), "PLANTA DO LABIRINTO", font=f_title, fill=ink)
    d.text((58, 114), "SETOR 04  //  UM LABIRINTO E UMA SALA POR ANDAR  //  ELEVADOR AO SUL · PORTA DA SALA AO NORTE",
           font=f_sub, fill=faded)
    d.line((56, 152, W - 56, 152), fill=faded, width=2)

    # grade 4 x 3 de plantas
    gx0, gy0 = 56, 172
    cols, rows = 4, 3
    pw = (W - 2 * 56) / cols
    ph = (H - gy0 - 44) / rows

    for idx, (fl, num, name) in enumerate(FLOORS):
        cx = gx0 + (idx % cols) * pw
        cy = gy0 + (idx // cols) * ph
        panel = (cx + 6, cy + 6, cx + pw - 6, cy + ph - 6)
        d.rectangle(panel, outline=(110, 92, 64, 190), width=2)
        header = f"{num}  ·  {name}"
        d.text((panel[0] + 12, panel[1] + 8), header, font=f_head, fill=ink)
        d.line((panel[0] + 10, panel[1] + 38, panel[2] - 10, panel[1] + 38), fill=(110, 92, 64, 150), width=1)
        inner = (panel[0] + 14, panel[1] + 46, panel[2] - 14, panel[3] - 10)
        iw, ih = inner[2] - inner[0], inner[3] - inner[1]

        if fl == 0:
            # corredor: sem labirinto — esquema alongado com o elevador no topo
            bw, bh = iw * 0.30, ih * 0.92
            bx = inner[0] + (iw - bw) / 2
            by = inner[1] + (ih - bh) / 2
            d.rectangle((bx, by, bx + bw, by + bh), fill=(206, 194, 160, 190), outline=ink, width=3)
            for k in range(1, 5):
                yy = by + bh * k / 5
                d.line((bx, yy, bx + 10, yy), fill=ink, width=2)
                d.line((bx + bw - 10, yy, bx + bw, yy), fill=ink, width=2)
            ew, eh = bw * 0.44, 16
            d.rectangle((bx + bw / 2 - ew / 2, by - eh / 2, bx + bw / 2 + ew / 2, by + eh / 2),
                        fill=(214, 202, 168), outline=red, width=2)
            d.text((bx + bw / 2, by + bh / 2), "CORREDOR", font=f_small, fill=ink, anchor="mm")
            continue

        walls, dcol = floor_plan(fl)
        reserve_top = 30 if dcol >= 0 else 4
        cs = min(iw / COLS, (ih - reserve_top) / ROWS)
        mw, mh = cs * COLS, cs * ROWS
        ox = inner[0] + (iw - mw) / 2
        oy = inner[1] + reserve_top + (ih - reserve_top - mh) / 2
        d.rectangle((ox, oy, ox + mw, oy + mh), fill=(206, 194, 160, 190))
        lw = 2 if cs < 26 else 3
        for r in range(ROWS):
            for c in range(COLS):
                bits = walls[r][c]
                x = ox + c * cs
                y = oy + r * cs
                if bits & N:
                    d.line((x, y, x + cs, y), fill=ink, width=lw)
                if bits & Wd:
                    d.line((x, y, x, y + cs), fill=ink, width=lw)
                if r == ROWS - 1 and bits & S:
                    d.line((x, y + cs, x + cs, y + cs), fill=ink, width=lw)
                if c == COLS - 1 and bits & E:
                    d.line((x + cs, y, x + cs, y + cs), fill=ink, width=lw)
        # elevador (sul, col 8)
        ex = ox + (ELEV_COL + 0.5) * cs
        ey = oy + mh
        d.rectangle((ex - cs * 1.0, ey - 5, ex + cs * 1.0, ey + 11), fill=(214, 202, 168), outline=red, width=2)
        # porta da sala (norte) + nome da sala
        if dcol >= 0:
            dx = ox + (dcol + 0.5) * cs
            d.line((dx - cs * 0.42, oy, dx + cs * 0.42, oy), fill=red, width=4)
            d.ellipse((dx - 5, oy - 11, dx + 5, oy - 1), fill=red)
            label = name if name.startswith("SALA") else f"SALA · {name}"
            tw = d.textlength(label, font=f_tiny)
            bx = min(max(dx - tw / 2 - 6, panel[0] + 8), panel[2] - tw - 16)
            by = oy - 34
            d.rectangle((bx, by, bx + tw + 12, by + 20), fill=(214, 202, 168), outline=red, width=1)
            d.text((bx + 6, by + 2), label, font=f_tiny, fill=red)

    # 12º quadro: legenda
    li = len(FLOORS)
    cx = gx0 + (li % cols) * pw
    cy = gy0 + (li // cols) * ph
    panel = (cx + 6, cy + 6, cx + pw - 6, cy + ph - 6)
    d.rectangle(panel, outline=(110, 92, 64, 190), width=2)
    d.text((panel[0] + 12, panel[1] + 8), "LEGENDA", font=f_head, fill=ink)
    d.line((panel[0] + 10, panel[1] + 38, panel[2] - 10, panel[1] + 38), fill=(110, 92, 64, 150), width=1)
    ly = panel[1] + 54
    d.rectangle((panel[0] + 18, ly, panel[0] + 62, ly + 14), fill=(214, 202, 168), outline=red, width=2)
    d.text((panel[0] + 72, ly - 3), "ELEVADOR — leva ao labirinto do andar", font=f_tiny, fill=ink)
    ly += 28
    d.line((panel[0] + 22, ly + 6, panel[0] + 40, ly + 6), fill=red, width=4)
    d.ellipse((panel[0] + 36, ly - 3, panel[0] + 46, ly + 7), fill=red)
    d.text((panel[0] + 72, ly - 3), "PORTA DA SALA — a sala fica no norte", font=f_tiny, fill=ink)
    ly += 28
    d.line((panel[0] + 18, ly + 4, panel[0] + 62, ly + 4), fill=ink, width=3)
    d.text((panel[0] + 72, ly - 3), "PAREDE do labirinto", font=f_tiny, fill=ink)
    ly += 32
    d.text((panel[0] + 18, ly), "O elevador para no labirinto de cada andar;", font=f_tiny, fill=faded)
    d.text((panel[0] + 18, ly + 18), "a porta dentro dele é a sala daquele andar.", font=f_tiny, fill=faded)
    d.text((panel[0] + 18, ly + 44), "PAREDES MÓVEIS: esta planta é de referência —", font=f_tiny, fill=faded)
    d.text((panel[0] + 18, ly + 62), "a planta viva está no seu mapa (TAB).", font=f_tiny, fill=faded)

    # norte + rodapé
    nx, ny = W - 110, 96
    d.line((nx, ny + 44, nx, ny + 8), fill=ink, width=3)
    d.polygon([(nx, ny), (nx - 9, ny + 16), (nx + 9, ny + 16)], fill=ink)
    d.text((nx, ny + 56), "N", font=f_small, fill=ink, anchor="mm")
    d.text((56, H - 46), "PROJETO RAM  ·  SETOR 04  ·  USO INTERNO  ·  PLANTA ESQUEMÁTICA SEM ESCALA",
           font=f_small, fill=faded)

    img = img.convert("RGB")
    img = fold(img, False, 0.5, 0.55)
    img = fold(img, True, 0.5, 0.55)
    img = coffee_ring(img, W * 0.045, H * 0.80, 95, 23, alpha=40)
    img = edge_burn(img, strength=55, width_frac=0.025)
    img.save(TEX / "map_board.png")
    print("wrote", TEX / "map_board.png")


if __name__ == "__main__":
    main()
