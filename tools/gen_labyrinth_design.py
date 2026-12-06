#!/usr/bin/env python3.12
"""Planta mestra do labirinto + prévia do mapa em papel.

Fonte única deste protótipo: a grade de 16x12 células (2 m) em
`data/labyrinth_layout.json`. O `_build_maze` atual NÃO foi trocado ainda;
este script desenha o layout que será implementado e o papel que o jogador
encontrará.

Saídas:
  docs/img/labyrinth_master.png          (planta de cima para aprovação)
  docs/img/labyrinth_paper_preview.png   (mapa em papel provisório)
  data/labyrinth_layout.json             (dados para o futuro RoomBuilder)
"""
from __future__ import annotations

import json
import math
import random
from collections import deque
from pathlib import Path

from PIL import Image, ImageDraw, ImageFont

ROOT = Path(__file__).resolve().parent.parent
OUT = ROOT / "docs" / "img"
OUT.mkdir(parents=True, exist_ok=True)
DATA = ROOT / "data"
DATA.mkdir(exist_ok=True)

# --- geometria -------------------------------------------------------------
COLS, ROWS = 16, 12
CELL = 2.0
X0, Z0 = 8.0, 6.0
X1, Z1 = X0 + COLS * CELL, Z0 + ROWS * CELL
N, E, S, W = 1, 2, 4, 8
DIRS = (
    (0, -1, N, S),
    (1, 0, E, W),
    (0, 1, S, N),
    (-1, 0, W, E),
)

# --- fonte única ----------------------------------------------------------
rng = random.Random(19740612)
walls = [[N | E | S | W for _ in range(COLS)] for _ in range(ROWS)]


def cell_center(c: int, r: int) -> tuple[float, float]:
    return (X0 + c * CELL + CELL * 0.5, Z0 + r * CELL + CELL * 0.5)


def carve(c: int, r: int, d: int) -> None:
    dc, dr, bit, opposite = next(item for item in DIRS if item[2] == d)
    nc, nr = c + dc, r + dr
    walls[r][c] &= ~bit
    walls[nr][nc] &= ~opposite


def open_wall(c: int, r: int, bit: int) -> None:
    walls[r][c] &= ~bit


def neighbors(c: int, r: int, only_walls: bool = False):
    for dc, dr, bit, _opposite in DIRS:
        nc, nr = c + dc, r + dr
        if not (0 <= nc < COLS and 0 <= nr < ROWS):
            continue
        if only_walls and not (walls[r][c] & bit):
            continue
        yield nc, nr, bit


# DFS: labirinto conexo
seen = {(0, 0)}
stack = [(0, 0)]
while stack:
    c, r = stack[-1]
    options = [(nc, nr, bit) for nc, nr, bit in neighbors(c, r) if (nc, nr) not in seen]
    if not options:
        stack.pop()
        continue
    nc, nr, bit = rng.choice(options)
    carve(c, r, bit)
    seen.add((nc, nr))
    stack.append((nc, nr))

# braiding: remove alguns becos sem saída (mas preserva ramos decorativos)
for _ in range(34):
    dead = [
        (c, r)
        for r in range(ROWS)
        for c in range(COLS)
        if sum(1 for _ in neighbors(c, r, only_walls=True)) >= 3
    ]
    if not dead:
        break
    c, r = rng.choice(dead)
    choices = list(neighbors(c, r, only_walls=True))
    if choices:
        _nc, _nr, bit = rng.choice(choices)
        carve(c, r, bit)

# --- portas e salas -------------------------------------------------------
ENTRY_CELL = (8, 11)
ROOMS = [
    {
        "id": "escritorio", "num": 1, "name": "ESCRITÓRIO",
        "rect": (0.0, 8.0, 8.0, 18.0), "cell": (0, 3), "side": "W",
        "door": (8.0, 13.0), "paper": True,
        "note": "1º destino",
    },
    {
        "id": "achados", "num": 2, "name": "ACHADOS E PERDIDOS",
        "rect": (0.0, 20.0, 8.0, 30.0), "cell": (0, 9), "side": "W",
        "door": (8.0, 25.0), "paper": True,
    },
    {
        "id": "capela", "num": 3, "name": "CAPELA",
        "rect": (10.0, 30.0, 20.0, 38.0), "cell": (3, 11), "side": "S",
        "door": (15.0, 30.0), "paper": True,
    },
    {
        "id": "arquivo", "num": 4, "name": "ARQUIVO MORTO",
        "rect": (40.0, 16.0, 50.0, 26.0), "cell": (15, 7), "side": "E",
        "door": (40.0, 21.0), "paper": True,
    },
    {
        "id": "enfermaria", "num": 5, "name": "ENFERMARIA",
        "rect": (40.0, 6.0, 50.0, 16.0), "cell": (15, 2), "side": "E",
        "door": (40.0, 11.0), "paper": True,
    },
    {
        "id": "maquinas", "num": 6, "name": "SALA DE MÁQUINAS",
        "rect": (12.0, 0.0, 28.0, 6.0), "cell": (5, 0), "side": "N",
        "door": (19.0, 6.0), "paper": True,
    },
]
ENTRY = {
    "id": "entrada", "num": 0, "name": "ELEVADOR",
    "rect": (22.0, 30.0, 28.0, 36.0), "cell": ENTRY_CELL, "side": "S",
    "door": (25.0, 30.0), "paper": True,
}
HIDDEN = [
    {
        "id": "quarto", "num": 0, "name": "QUARTO?",
        "rect": (32.0, -4.0, 40.0, 2.0), "via": "elevador de carga",
        "paper": False,
    },
    {
        "id": "crisalida", "num": 0, "name": "CRISÁLIDA",
        "rect": (42.0, -4.0, 50.0, 2.0), "via": "quarto",
        "paper": False,
    },
]
SIDE_BIT = {"N": N, "E": E, "S": S, "W": W}
for item in ROOMS + [ENTRY]:
    c, r = item["cell"]
    open_wall(c, r, SIDE_BIT[item["side"]])


def bfs(start: tuple[int, int], goal: tuple[int, int]):
    queue = deque([start])
    parent = {start: None}
    while queue:
        cur = queue.popleft()
        if cur == goal:
            path = []
            while cur is not None:
                path.append(cur)
                cur = parent[cur]
            return list(reversed(path))
        c, r = cur
        for nc, nr, bit in neighbors(c, r):
            if walls[r][c] & bit:
                continue
            nxt = (nc, nr)
            if nxt not in parent:
                parent[nxt] = cur
                queue.append(nxt)
    return []


ROUTE_TO_OFFICE = bfs(ENTRY_CELL, ROOMS[0]["cell"])
ROOM_ROUTES = {room["id"]: bfs(ENTRY_CELL, room["cell"]) for room in ROOMS}
assert all(ROOM_ROUTES.values()), "sala inacessível"
assert len(ROUTE_TO_OFFICE) >= 2, "rota do escritório inválida"

# --- dados ----------------------------------------------------------------
payload = {
    "version": 1,
    "status": "PROPOSTA",
    "units": "m",
    "grid": {
        "cols": COLS, "rows": ROWS, "cell": CELL,
        "origin": [X0, Z0], "bounds": [X0, Z0, X1, Z1],
    },
    "entry": ENTRY,
    "rooms": ROOMS,
    "hidden": HIDDEN,
    "walls": walls,
    "route_to_office": [list(p) for p in ROUTE_TO_OFFICE],
    "room_routes": {k: [list(p) for p in v] for k, v in ROOM_ROUTES.items()},
    "notes": [
        "[PROPOSTA] O 3D atual ainda não usa esta grade.",
        "Quarto? e Crisálida ficam fora do mapa de papel.",
        "A porta do elevador do corredor continua no contrato atual.",
    ],
}
(DATA / "labyrinth_layout.json").write_text(
    json.dumps(payload, ensure_ascii=False, indent=2) + "\n", encoding="utf-8"
)

# --- desenho --------------------------------------------------------------
FONTS = ROOT / "assets" / "fonts"
PLEX = str(FONTS / "IBMPlexMono-Regular.ttf")
CINZEL = str(FONTS / "Cinzel.ttf")


def font(path: str, size: int):
    try:
        return ImageFont.truetype(path, size)
    except Exception:
        return ImageFont.load_default()


def dashed(draw, points, fill, width=4, dash=14, gap=9):
    for i in range(len(points) - 1):
        x1, y1 = points[i]
        x2, y2 = points[i + 1]
        dx, dy = x2 - x1, y2 - y1
        length = math.hypot(dx, dy)
        if length == 0:
            continue
        ux, uy = dx / length, dy / length
        t = 0.0
        while t < length:
            a = (x1 + ux * t, y1 + uy * t)
            b = (x1 + ux * min(t + dash, length), y1 + uy * min(t + dash, length))
            draw.line((a, b), fill=fill, width=width)
            t += dash + gap


def draw_room(draw, style, room, paper: bool, hidden: bool = False):
    sx, sz = style["px"]
    x0, z0, x1, z1 = room["rect"]
    box = (sx(x0), sz(z0), sx(x1), sz(z1))
    if hidden:
        draw.rectangle(box, outline=style["faded"], width=2)
        # moldura tracejada
        for edge in (
            (box[0], box[1], box[2], box[1]),
            (box[2], box[1], box[2], box[3]),
            (box[2], box[3], box[0], box[3]),
            (box[0], box[3], box[0], box[1]),
        ):
            dashed(draw, [(edge[0], edge[1]), (edge[2], edge[3])], style["faded"], 3, 10, 7)
    else:
        draw.rectangle(box, fill=style["room_fill"], outline=style["ink"], width=3)
    # abre o vão da porta também na parede da sala, não só na grade central
    if not hidden and "side" in room:
        dx, dz = room["door"]
        gap = 1.1
        if room["side"] in ("N", "S"):
            by = sz(z0) if room["side"] == "N" else sz(z1)
            draw.rectangle((sx(dx - gap), by - 3, sx(dx + gap), by + 3), fill=style["maze_fill"])
        else:
            bx = sx(x0) if room["side"] == "W" else sx(x1)
            draw.rectangle((bx - 3, sz(dz - gap), bx + 3, sz(dz + gap)), fill=style["maze_fill"])
    # rótulo com quebra de linha se não couber na caixa
    label = room["name"]
    f = style["room_font"]
    max_w = box[2] - box[0] - 24
    words = label.split()
    lines = []
    current = ""
    for word in words:
        candidate = word if current == "" else current + " " + word
        if draw.textlength(candidate, font=f) <= max_w or current == "":
            current = candidate
        else:
            lines.append(current)
            current = word
    if current:
        lines.append(current)
    line_h = style["room_line_h"]
    ty = (box[1] + box[3]) * 0.5 - (len(lines) * line_h) * 0.5
    for line in lines:
        tw = draw.textlength(line, font=f)
        draw.text(((box[0] + box[2]) * 0.5 - tw * 0.5, ty), line, font=f, fill=style["ink"])
        ty += line_h
    # número
    if room.get("num", 0) > 0:
        num = str(room["num"])
        r = 17 if not paper else 15
        cx, cy = box[0] + 27, box[1] + 27
        draw.ellipse((cx - r, cy - r, cx + r, cy + r), outline=style["accent"], fill=style["num_fill"], width=2)
        nf = style["num_font"]
        draw.text((cx, cy), num, font=nf, fill=style["accent"], anchor="mm")
    if hidden:
        draw.text((box[0] + 12, box[3] - 28), "FORA DO MAPA", font=style["tiny"], fill=style["faded"])
    return box


def draw_maze(draw, style, paper: bool):
    sx, sz = style["px"]
    # piso
    draw.rectangle(
        (sx(X0), sz(Z0), sx(X1), sz(Z1)),
        fill=style["maze_fill"],
        outline=style["ink"],
        width=2,
    )
    # paredes
    for r in range(ROWS):
        for c in range(COLS):
            xa, za = X0 + c * CELL, Z0 + r * CELL
            xb, zb = xa + CELL, za + CELL
            wall_bits = walls[r][c]
            if wall_bits & N:
                draw.line((sx(xa), sz(za), sx(xb), sz(za)), fill=style["wall"], width=style["wall_w"])
            if wall_bits & E:
                draw.line((sx(xb), sz(za), sx(xb), sz(zb)), fill=style["wall"], width=style["wall_w"])
            if wall_bits & S:
                draw.line((sx(xa), sz(zb), sx(xb), sz(zb)), fill=style["wall"], width=style["wall_w"])
            if wall_bits & W:
                draw.line((sx(xa), sz(za), sx(xa), sz(zb)), fill=style["wall"], width=style["wall_w"])
    # vãos/passagens das portas
    for room in ROOMS + [ENTRY]:
        dx, dz = room["door"]
        if room["side"] in ("N", "S"):
            draw.line((sx(dx - 1.1), sz(dz), sx(dx + 1.1), sz(dz)), fill=style["maze_fill"], width=style["wall_w"] + 3)
        else:
            draw.line((sx(dx), sz(dz - 1.1), sx(dx), sz(dz + 1.1)), fill=style["maze_fill"], width=style["wall_w"] + 3)
        draw.ellipse((sx(dx) - 5, sz(dz) - 5, sx(dx) + 5, sz(dz) + 5), fill=style["accent"])


def draw_route(draw, style):
    sx, sz = style["px"]
    pts = []
    for c, r in ROUTE_TO_OFFICE:
        x, z = cell_center(c, r)
        pts.append((sx(x), sz(z)))
    # entrar no escritório
    door_x, door_z = ROOMS[0]["door"]
    pts.append((sx(door_x - 1.7), sz(door_z)))
    pts.append((sx(3.0), sz(door_z)))
    dashed(draw, pts, style["route"], 4, 12, 7)
    ex, ez = ROOMS[0]["door"]
    draw.polygon(
        [(sx(ex - 1.9), sz(ez)), (sx(ex - 0.5), sz(ez - 0.8)), (sx(ex - 0.5), sz(ez + 0.8))],
        fill=style["route"],
    )


def draw_markers(draw, style):
    sx, sz = style["px"]
    markers = [
        (13, 1, "VULTO", "IA"),
        (6, 8, "RÁDIO", "evento"),
        (2, 4, "CADEIRA", "evento"),
        (5, 10, "ESCONDERIJO", "hide"),
        (12, 5, "ESCONDERIJO", "hide"),
    ]
    for c, r, label, kind in markers:
        x, z = cell_center(c, r)
        px, pz = sx(x), sz(z)
        col = style["danger"] if kind == "IA" else (style["hide"] if kind == "hide" else style["event"])
        draw.ellipse((px - 8, pz - 8, px + 8, pz + 8), outline=col, width=2)
        draw.text((px + 12, pz - 12), label, font=style["tiny"], fill=col)


def draw_open_room(draw, style, room):
    if not room.get("paper", True):
        return
    draw_room(draw, style, room, paper=False)


def make_master():
    W, H = 2048, 1536
    img = Image.new("RGB", (W, H), (10, 16, 18))
    d = ImageDraw.Draw(img)
    S, OX, OY = 28.0, 90.0, 250.0

    def px(x):
        return OX + x * S

    def pz(z):
        return OY + z * S

    style = {
        "px": (px, pz),
        "ink": (219, 208, 177),
        "faded": (112, 120, 112),
        "maze_fill": (19, 31, 32),
        "room_fill": (24, 38, 39),
        "num_fill": (19, 31, 32),
        "wall": (219, 208, 177),
        "wall_w": 4,
        "accent": (196, 91, 55),
        "route": (220, 111, 66),
        "danger": (188, 57, 45),
        "hide": (112, 146, 117),
        "event": (197, 154, 76),
        "room_font": font(PLEX, 26),
        "room_line_h": 30,
        "num_font": font(PLEX, 19),
        "tiny": font(PLEX, 18),
        "title": font(CINZEL, 64),
        "sub": font(PLEX, 22),
    }
    d.text((78, 30), "PLANTA MESTRE — LABIRINTO", font=style["title"], fill=style["ink"])
    d.text((82, 112), "SETOR 04 // NÍVEL -3 // CIRCULAÇÃO, SALAS E SERVIÇO", font=style["sub"], fill=style["faded"])
    d.text((W - 460, 42), "[PROPOSTA]", font=style["sub"], fill=style["accent"])
    d.line((78, 158, W - 70, 158), fill=style["faded"], width=2)

    # salas externas
    for room in ROOMS:
        draw_room(d, style, room, paper=False)
    draw_room(d, style, ENTRY, paper=False)
    # ocultos
    for room in HIDDEN:
        draw_room(d, style, room, paper=False, hidden=True)
    # setas dos ocultos: serviço a partir da Sala de Máquinas
    d.line((px(28), pz(3), px(32), pz(3)), fill=style["faded"], width=2)
    d.polygon([(px(32), pz(3)), (px(30.8), pz(2.2)), (px(30.8), pz(3.8))], fill=style["faded"])
    d.text((px(28.2), pz(3.7)), "elevador de carga", font=style["tiny"], fill=style["faded"])
    # serviço interno Quarto? -> Crisálida; nenhum dos dois entra no papel
    d.line((px(40), pz(-1), px(42), pz(-1)), fill=style["faded"], width=2)
    d.polygon([(px(42), pz(-1)), (px(40.8), pz(-1.8)), (px(40.8), pz(-0.2))], fill=style["faded"])

    draw_maze(d, style, paper=False)
    draw_route(d, style)
    draw_markers(d, style)

    # legenda
    ly = 1370
    d.line((78, ly - 22, W - 70, ly - 22), fill=style["faded"], width=1)
    d.text((78, ly), "LEGENDA", font=style["num_font"], fill=style["faded"])
    d.line((196, ly + 2, 246, ly + 2), fill=style["ink"], width=4)
    d.text((258, ly - 8), "PAREDE", font=style["tiny"], fill=style["ink"])
    d.line((196, ly + 32, 246, ly + 32), fill=style["route"], width=4)
    d.text((258, ly + 22), "ROTA DO 1º DESTINO", font=style["tiny"], fill=style["route"])
    d.ellipse((196, ly + 54, 210, ly + 68), outline=style["danger"], width=2)
    d.text((220, ly + 50), "IA / VULTO", font=style["tiny"], fill=style["danger"])
    d.ellipse((390, ly + 54, 404, ly + 68), outline=style["hide"], width=2)
    d.text((414, ly + 50), "ESCONDERIJO", font=style["tiny"], fill=style["hide"])
    d.text((690, ly - 8), "ROTA CANÔNICA (NÃO É O NÚMERO DAS SALAS):", font=style["tiny"], fill=style["ink"])
    d.text((690, ly + 18), "ESCRITÓRIO → ACHADOS → CAPELA → ARQUIVO → ESCRITÓRIO", font=style["tiny"], fill=style["ink"])
    d.text((690, ly + 44), "→ ENFERMARIA → MÁQUINAS → QUARTO?; CRISÁLIDA NÃO ENTRA NO MAPA.", font=style["tiny"], fill=style["faded"])

    img.save(OUT / "labyrinth_master.png")
    print("wrote", OUT / "labyrinth_master.png")


def make_paper():
    W, H = 2048, 1256
    base = Image.open(ROOT / "assets" / "textures" / "map_paper.png").convert("RGB").resize((W, H))
    d = ImageDraw.Draw(base)
    S, OX, OY = 24.0, 200.0, 180.0

    def px(x):
        return OX + x * S

    def pz(z):
        return OY + z * S

    style = {
        "px": (px, pz),
        "ink": (43, 35, 23),
        "faded": (92, 77, 53),
        "maze_fill": (204, 189, 156),
        "room_fill": (196, 180, 145),
        "num_fill": (196, 180, 145),
        "wall": (43, 35, 23),
        "wall_w": 3,
        "accent": (120, 34, 23),
        "route": (120, 34, 23),
        "danger": (120, 34, 23),
        "hide": (74, 84, 60),
        "event": (130, 91, 38),
        "room_font": font(PLEX, 22),
        "room_line_h": 26,
        "num_font": font(PLEX, 17),
        "tiny": font(PLEX, 16),
        "title": font(CINZEL, 56),
        "sub": font(PLEX, 19),
    }
    d.rectangle((28, 26, W - 28, H - 26), outline=style["faded"], width=2)
    d.text((54, 32), "PLANTA DO LABIRINTO", font=style["title"], fill=style["ink"])
    d.text((56, 102), "SETOR 04  //  NÍVEL -3  //  ARQUIVO", font=style["sub"], fill=style["faded"])
    d.line((54, 132, W - 54, 132), fill=style["faded"], width=2)

    for room in ROOMS:
        draw_room(d, style, room, paper=True)
    draw_room(d, style, ENTRY, paper=True)
    # entrada e saída de serviço
    d.text((px(25) - 44, pz(32)), "ELEVADOR", font=style["tiny"], fill=style["accent"])
    d.text((px(19) - 54, pz(1.0)), "ELEVADOR DE CARGA", font=style["tiny"], fill=style["faded"])
    draw_maze(d, style, paper=True)

    # alvo do primeiro destino, rabiscado em vermelho
    ox0, oz0, ox1, oz1 = ROOMS[0]["rect"]
    d.rectangle((px(ox0 + 0.5), pz(oz0 + 0.5), px(ox1 - 0.5), pz(oz1 - 0.5)), outline=style["accent"], width=3)

    # norte
    nx, ny = W - 120, 175
    d.line((nx, ny + 34, nx, ny), fill=style["ink"], width=3)
    d.polygon([(nx, ny - 3), (nx - 8, ny + 12), (nx + 8, ny + 12)], fill=style["ink"])
    d.text((nx, ny + 44), "N", font=style["sub"], fill=style["ink"], anchor="mm")

    # escala
    bx, by = 170, 1120
    d.line((bx, by, bx + int(5 * S), by), fill=style["ink"], width=2)
    for i in (0, 2, 5):
        tx = bx + int(i * S)
        d.line((tx, by - 5, tx, by + 5), fill=style["ink"], width=2)
        d.text((tx, by + 14), str(i), font=style["tiny"], fill=style["faded"], anchor="ma")

    # legenda
    d.text((1310, 1080), "PAREDE", font=style["tiny"], fill=style["ink"])
    d.line((1270, 1090, 1300, 1090), fill=style["ink"], width=3)
    d.text((1310, 1110), "PORTA", font=style["tiny"], fill=style["ink"])
    d.ellipse((1272, 1114, 1292, 1134), outline=style["accent"], width=2)
    d.text((54, H - 48), "PROJETO RAM  ·  SETOR 04  ·  USO INTERNO", font=style["sub"], fill=style["faded"])

    base.save(OUT / "labyrinth_paper_preview.png")
    print("wrote", OUT / "labyrinth_paper_preview.png")


make_master()
make_paper()
print("rooms", len(ROOMS), "route", len(ROUTE_TO_OFFICE), "reachable", all(ROOM_ROUTES.values()))
