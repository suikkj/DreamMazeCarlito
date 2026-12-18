#!/usr/bin/env python3.12
"""Gera o labirinto fixo do B2 (data/labyrinth_layout.json) aumentado em 120%.

"Aumentar em 120%" = ×2,2 nas DUAS dimensões:
  cols = round(16 * 2.2) = 35
  rows = round(12 * 2.2) = 26
  célula 2,0 m e origem [8.0, 6.0] continuam as mesmas (fórmula do
  world_builder: mundo = origem + célula * índice).

Saída no MESMO schema do arquivo original (mesmas chaves e tipos JSON):
  version, story_order, door_rule, status, units, grid, entry, rooms,
  hidden, walls, route_to_office, room_routes, notes.

Convenções confirmadas em scripts/asfitas/world_builder.gd:
  - walls[r][c] é máscara de paredes: 1=N, 2=E, 4=S, 8=W.
    A parede N é a faixa em z = z0 + r*cell; a W é a faixa em x = x0 + c*cell.
    O 3D só desenha N/W de cada célula e S/E nas células das bordas
    sul/leste. Paredes internas são simétricas (E de (c,r) == W de (c+1,r)).
  - O vão do elevador e os vãos das portas de sala são bits ABERTOS nas
    células da borda (o B2 real depois sela os slots de sala em runtime,
    então só o elevador fica aberto no 3D).
  - entry/rooms: "cell" [col,row] é a célula da porta; "door" [x,z] é o ponto
    de mundo no meio da parede dessa célula =
    (x0 + (col+0.5)*cell, z0 + (row+0.5)*cell) e (x0+(col+0.5)*cell, z1)/(x1, ..)
    conforme o lado. "door_slots" são 3 células candidatas da borda
    (primeira, centro e última do vão da sala em células).
  - "rect" [x0,z0,x1,z1] é o retângulo da sala encostado na borda do
    labirinto (as salas são andares à parte; o rect é metadado do mapa).

O labirinto gerado é PERFEITO + BRAIDED: backtracker (árvore) varrendo todas
as células e depois abertura de TODOS os becos sem saída (célula com 3
paredes fechadas) por paredes internas — resultado: 0 becos sem saída e
todas as células alcançáveis a partir do elevador (uma só componente).

Uso:
  python3.12 tools/gen_labyrinth_layout.py            # gera, valida e grava
  python3.12 tools/gen_labyrinth_layout.py --check    # só valida o arquivo
"""
from __future__ import annotations

import argparse
import json
import math
import random
import re
from collections import deque
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
DATA = ROOT / "data" / "labyrinth_layout.json"

# --- geometria -----------------------------------------------------------
BASE_COLS, BASE_ROWS = 16, 12        # grade original do B2
SCALE = 2.2                          # +120% = ×2,2 em cada dimensão
COLS = round(BASE_COLS * SCALE)      # 35
ROWS = round(BASE_ROWS * SCALE)      # 26
CELL = 2.0                           # metros por célula (inalterado)
X0, Z0 = 8.0, 6.0                    # origem no mundo (inalterada)
X1, Z1 = X0 + COLS * CELL, Z0 + ROWS * CELL   # 78.0, 58.0
SEED = 19740612                      # mesma semente da planta original

N, E, S, W = 1, 2, 4, 8
DIRS = (
    (0, -1, N, S),
    (1, 0, E, W),
    (0, 1, S, N),
    (-1, 0, W, E),
)
SIDE_BIT = {"N": N, "E": E, "S": S, "W": W}

# --- meta preservada do layout original -----------------------------------
VERSION = 1
STORY_ORDER = ["corredor", "escritorio", "achados", "arquivo", "enfermaria",
               "capela", "maquinas", "quarto", "crisalida"]
DOOR_RULE = "rotate_on_exit"
STATUS = "ATIVO"
UNITS = "m"
NOTES = [
    "Planta radial B ativa no 3D; o mapa de papel vem desta mesma grade.",
    "Quarto? e Crisálida ficam fora do mapa de papel.",
    "A porta do elevador do corredor continua no contrato atual.",
]

# --- salas: mesmas ids/nums/nomes/lados do layout de 16×12 ----------------
# "span" = largura do vão da sala em células (ímpar: primeira/centro/última
# são os 3 door_slots); "center" = índice da célula central na borda;
# "depth" = profundidade do rect para fora do labirinto (metros, inalterada).
# Posições = proporção original × 2,2 arredondada para célula (ímpar).
#   original → novo:  escritorio rows 1..5/11 (centro 3)   → rows 2..12 (centro 7)
#                     achados    rows 7..11 (centro 9)     → rows 15..25 (centro 20)
#                     capela     cols 1..5 (centro 3)      → cols 2..12 (centro 7)
#                     arquivo    rows 5..9 (centro 7)      → rows 11..21 (centro 16)
#                     enfermaria rows 0..4 (centro 2)      → rows 0..10 (centro 5)
#                     maquinas   cols 2..9 (centro 5)      → cols 3..19 (centro 11)
ROOM_SPECS = [
    {"id": "escritorio", "num": 1, "name": "ESCRITÓRIO", "side": "W",
     "span": 11, "center": 7, "depth": 8.0, "paper": True, "note": "1º destino"},
    {"id": "achados", "num": 2, "name": "ACHADOS E PERDIDOS", "side": "W",
     "span": 11, "center": 20, "depth": 8.0, "paper": True},
    {"id": "capela", "num": 5, "name": "CAPELA", "side": "S",
     "span": 11, "center": 7, "depth": 8.0, "paper": True},
    {"id": "arquivo", "num": 3, "name": "ARQUIVO MORTO", "side": "E",
     "span": 11, "center": 16, "depth": 10.0, "paper": True},
    {"id": "enfermaria", "num": 4, "name": "ENFERMARIA", "side": "E",
     "span": 11, "center": 5, "depth": 10.0, "paper": True},
    {"id": "maquinas", "num": 6, "name": "SALA DE MÁQUINAS", "side": "N",
     "span": 17, "center": 11, "depth": 6.0, "paper": True},
]

# Elevador de entrada: centro da borda sul, como o col 8 da grade 16×12
# (16//2 = 8 → 35//2 = 17). Mesma caixa 6 m × 6 m do layout original.
ENTRY_COL = COLS // 2
ENTRY_ROW = ROWS - 1
ENTRY_DEPTH = 6.0
ENTRY_HALF_WIDTH = 3.0


def cell_center_x(c: int) -> float:
    return X0 + (c + 0.5) * CELL


def cell_center_z(r: int) -> float:
    return Z0 + (r + 0.5) * CELL


def col_edge(c: int) -> float:
    return X0 + c * CELL


def row_edge(r: int) -> float:
    return Z0 + r * CELL


def build_room(spec: dict) -> dict:
    side = spec["side"]
    span = int(spec["span"])
    center = int(spec["center"])
    depth = float(spec["depth"])
    if span % 2 != 1:
        raise ValueError("span deve ser ímpar: %s" % spec["id"])
    half = (span - 1) // 2
    first, last = center - half, center + half
    if side == "W":
        rect = [X0 - depth, row_edge(first), X0, row_edge(last + 1)]
        cell = [0, center]
        door = [X0, cell_center_z(center)]
        slots = [[X0, cell_center_z(i)] for i in (first, center, last)]
    elif side == "E":
        rect = [X1, row_edge(first), X1 + depth, row_edge(last + 1)]
        cell = [COLS - 1, center]
        door = [X1, cell_center_z(center)]
        slots = [[X1, cell_center_z(i)] for i in (first, center, last)]
    elif side == "S":
        rect = [col_edge(first), Z1, col_edge(last + 1), Z1 + depth]
        cell = [center, ROWS - 1]
        door = [cell_center_x(center), Z1]
        slots = [[cell_center_x(i), Z1] for i in (first, center, last)]
    elif side == "N":
        rect = [col_edge(first), Z0 - depth, col_edge(last + 1), Z0]
        cell = [center, 0]
        door = [cell_center_x(center), Z0]
        slots = [[cell_center_x(i), Z0] for i in (first, center, last)]
    else:
        raise ValueError("lado inválido: %s" % side)
    out = {
        "id": spec["id"],
        "num": int(spec["num"]),
        "name": spec["name"],
        "rect": rect,
        "cell": cell,
        "side": side,
        "door": door,
        "door_slots": slots,
        "paper": bool(spec.get("paper", True)),
    }
    if "note" in spec:
        out["note"] = spec["note"]
    return out


def build_entry() -> dict:
    ex = cell_center_x(ENTRY_COL)
    return {
        "id": "entrada",
        "num": 0,
        "name": "ELEVADOR",
        "rect": [ex - ENTRY_HALF_WIDTH, Z1, ex + ENTRY_HALF_WIDTH, Z1 + ENTRY_DEPTH],
        "cell": [ENTRY_COL, ENTRY_ROW],
        "side": "S",
        "door": [ex, Z1],
        "paper": True,
    }


def build_hidden() -> list:
    # Fora do mapa de papel (via elevador de carga / quarto). Mesma pegada
    # 8 m × 6 m de antes, ao norte do canto NE do labirinto maior.
    return [
        {
            "id": "quarto", "num": 0, "name": "QUARTO?",
            "rect": [X1 - 18.0, -4.0, X1 - 10.0, 2.0],
            "via": "elevador de carga", "paper": False,
        },
        {
            "id": "crisalida", "num": 0, "name": "CRISÁLIDA",
            "rect": [X1 - 8.0, -4.0, X1, 2.0],
            "via": "quarto", "paper": False,
        },
    ]


# --- labirinto ------------------------------------------------------------
def generate_walls(cols: int, rows: int, seed_value: int) -> list:
    """Backtracker (árvore) + braid total: sem becos sem saída, ligado."""
    rng = random.Random(seed_value)
    walls = [[N | E | S | W for _ in range(cols)] for _ in range(rows)]
    visited = {(0, 0)}
    stack = [(0, 0)]
    while stack:
        c, r = stack[-1]
        options = []
        for dc, dr, bit, opposite in DIRS:
            nc, nr = c + dc, r + dr
            if 0 <= nc < cols and 0 <= nr < rows and (nc, nr) not in visited:
                options.append((nc, nr, bit, opposite))
        if not options:
            stack.pop()
            continue
        nc, nr, bit, opposite = options[rng.randrange(len(options))]
        walls[r][c] &= ~bit
        walls[nr][nc] &= ~opposite
        visited.add((nc, nr))
        stack.append((nc, nr))
    # braid: todo beco sem saída (3 paredes fechadas) abre uma parede INTERNA
    # (nunca uma parede de borda — a única abertura externa é a das portas).
    for r in range(rows):
        for c in range(cols):
            bits = walls[r][c]
            if _closed_count(bits) != 3:
                continue
            candidates = [
                (dc, dr, bit, opposite)
                for dc, dr, bit, opposite in DIRS
                if (bits & bit) and 0 <= c + dc < cols and 0 <= r + dr < rows
            ]
            if not candidates:
                continue
            dc, dr, bit, opposite = candidates[rng.randrange(len(candidates))]
            walls[r][c] &= ~bit
            walls[r + dr][c + dc] &= ~opposite
    return walls


def _closed_count(bits: int) -> int:
    return sum(1 for b in (N, E, S, W) if bits & b)


def carve_doors(walls: list, entry: dict, rooms: list) -> None:
    """Abre só a parede externa da célula da porta (entrada + porta padrão)."""
    ec, er = entry["cell"]
    walls[er][ec] &= ~SIDE_BIT[entry["side"]]
    for room in rooms:
        rc, rr = room["cell"]
        walls[rr][rc] &= ~SIDE_BIT[room["side"]]


def bfs_route(walls: list, cols: int, rows: int, start, goal) -> list:
    queue = deque([start])
    parent = {start: None}
    while queue:
        cur = queue.popleft()
        if cur == goal:
            path = []
            while cur is not None:
                path.append(list(cur))
                cur = parent[cur]
            path.reverse()
            return path
        c, r = cur
        for dc, dr, bit, _opposite in DIRS:
            nc, nr = c + dc, r + dr
            if not (0 <= nc < cols and 0 <= nr < rows):
                continue
            if walls[r][c] & bit:
                continue
            nxt = (nc, nr)
            if nxt in parent:
                continue
            parent[nxt] = cur
            queue.append(nxt)
    return []


def build_payload() -> dict:
    entry = build_entry()
    rooms = [build_room(spec) for spec in ROOM_SPECS]
    walls = generate_walls(COLS, ROWS, SEED)
    carve_doors(walls, entry, rooms)
    start = (entry["cell"][0], entry["cell"][1])
    route_to_office = bfs_route(walls, COLS, ROWS, start, tuple(rooms[0]["cell"]))
    room_routes = {
        room["id"]: bfs_route(walls, COLS, ROWS, start, tuple(room["cell"]))
        for room in rooms
    }
    return {
        "version": VERSION,
        "story_order": list(STORY_ORDER),
        "door_rule": DOOR_RULE,
        "status": STATUS,
        "units": UNITS,
        "grid": {
            "cols": COLS,
            "rows": ROWS,
            "cell": CELL,
            "origin": [X0, Z0],
            "bounds": [X0, Z0, X1, Z1],
        },
        "entry": entry,
        "rooms": rooms,
        "hidden": build_hidden(),
        "walls": walls,
        "route_to_office": route_to_office,
        "room_routes": room_routes,
        "notes": list(NOTES),
    }


# --- serialização (mesmos tipos; door_slots numa linha como no original) ---
def serialize(payload: dict) -> str:
    marked = json.loads(json.dumps(payload, ensure_ascii=False))
    compact = {}
    for i, room in enumerate(marked.get("rooms", [])):
        token = "@@DOOR_SLOTS_%d@@" % i
        pairs = ", ".join("[%s, %s]" % (json.dumps(a), json.dumps(b)) for a, b in room["door_slots"])
        compact[token] = "[%s]" % pairs
        room["door_slots"] = token
    text = json.dumps(marked, ensure_ascii=False, indent=2)
    for token, value in compact.items():
        text = text.replace('"%s"' % token, value)
    return text + "\n"


# --- validação ------------------------------------------------------------
def cell_for_door(side: str, pos, x0: float, z0: float, cell: float, cols: int, rows: int):
    """Espelho de world_builder._maze_cell_for_door (slot → célula/bit)."""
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
    return [col, row, bit]


def bfs_cells(walls: list, cols: int, rows: int, start) -> set:
    seen = {tuple(start)}
    queue = deque([tuple(start)])
    while queue:
        c, r = queue.popleft()
        bits = int(walls[r][c])
        for dc, dr, bit, _opposite in DIRS:
            nc, nr = c + dc, r + dr
            if not (0 <= nc < cols and 0 <= nr < rows):
                continue
            if bits & bit:
                continue
            nxt = (nc, nr)
            if nxt not in seen:
                seen.add(nxt)
                queue.append(nxt)
    return seen


def border_openings(walls: list, cols: int, rows: int) -> dict:
    return {
        "N": sorted(c for c in range(cols) if not (walls[0][c] & N)),
        "S": sorted(c for c in range(cols) if not (walls[rows - 1][c] & S)),
        "W": sorted(r for r in range(rows) if not (walls[r][0] & W)),
        "E": sorted(r for r in range(rows) if not (walls[r][cols - 1] & E)),
    }


def validate(layout: dict, verbose: bool = True) -> list:
    """Valida o layout contra o schema, o world_builder e os invariantes do
    teste tests/test_lote2_logic.gd. Devolve a lista de erros (vazia = ok)."""
    errors: list[str] = []
    checks: list[tuple[str, bool, str]] = []

    def check(name: str, ok: bool, detail: str = "") -> None:
        checks.append((name, bool(ok), detail))
        if not ok:
            errors.append("%s %s" % (name, ("— " + detail) if detail else ""))

    expected_keys = ["version", "story_order", "door_rule", "status", "units",
                     "grid", "entry", "rooms", "hidden", "walls",
                     "route_to_office", "room_routes", "notes"]
    check("chaves do schema preservadas", list(layout.keys()) == expected_keys,
          str(list(layout.keys())))

    grid = layout["grid"]
    cols, rows = int(grid["cols"]), int(grid["rows"])
    cell = float(grid["cell"])
    x0, z0 = float(grid["origin"][0]), float(grid["origin"][1])
    x1 = x0 + cols * cell
    z1 = z0 + rows * cell
    check("dimensões ×2,2: cols=round(16*2.2)=35 e rows=round(12*2.2)=26",
          cols == round(BASE_COLS * SCALE) and rows == round(BASE_ROWS * SCALE),
          "%dx%d" % (cols, rows))
    check("bounds = [x0, z0, x0+cols*cell, z0+rows*cell]",
          grid["bounds"] == [x0, z0, x1, z1], str(grid["bounds"]))
    check("cell=2.0 e origin=[8.0, 6.0] inalterados",
          cell == CELL and [x0, z0] == [X0, Z0], "%.1f %s" % (cell, str(grid["origin"])))

    walls = layout["walls"]
    dims_ok = len(walls) == rows and all(len(row) == cols for row in walls)
    check("walls com rows linhas de cols inteiros", dims_ok, "%dx%d" % (len(walls), len(walls[0]) if walls else 0))
    type_ok = dims_ok and all(isinstance(v, int) and 0 <= v <= 15 for row in walls for v in row)
    check("walls: ints em 0..15 (bits 1=N 2=E 4=S 8=W)", type_ok)

    # bordas fechadas exceto entrada + porta padrão de cada sala
    openings = border_openings(walls, cols, rows)
    expected_open = {"N": [], "S": [], "W": [], "E": []}
    entry = layout["entry"]
    expected_open[entry["side"]].append(int(entry["cell"][0] if entry["side"] in ("N", "S") else entry["cell"][1]))
    for room in layout.get("rooms", []):
        side = room["side"]
        idx = int(room["cell"][0] if side in ("N", "S") else room["cell"][1])
        expected_open[side].append(idx)
    for side in expected_open:
        expected_open[side].sort()
    check("bordas fechadas exceto vão do elevador + portas de sala",
          openings == expected_open, "abertos=%s esperado=%s" % (openings, expected_open))

    asym = 0
    for r in range(rows):
        for c in range(cols):
            if c + 1 < cols and bool(walls[r][c] & E) != bool(walls[r][c + 1] & W):
                asym += 1
            if r + 1 < rows and bool(walls[r][c] & S) != bool(walls[r + 1][c] & N):
                asym += 1
    check("paredes internas simétricas (E↔W, S↔N)", asym == 0, "assimetrias=%d" % asym)

    entry_cell = (int(entry["cell"][0]), int(entry["cell"][1]))
    seen = bfs_cells(walls, cols, rows, entry_cell)
    check("todas as células alcançáveis a partir do elevador",
          len(seen) == cols * rows, "%d/%d" % (len(seen), cols * rows))

    dead_ends = [(c, r) for r in range(rows) for c in range(cols) if _closed_count(walls[r][c]) == 3]
    check("braided: nenhum beco sem saída (célula com 3 paredes fechadas)",
          not dead_ends, "becos=%d %s" % (len(dead_ends), dead_ends[:5]))
    open_degrees = [_closed_count(15 ^ walls[r][c]) for r in range(rows) for c in range(cols)]
    check("toda célula tem 2..4 lados abertos", min(open_degrees) >= 2 and max(open_degrees) <= 4,
          "min=%d max=%d" % (min(open_degrees), max(open_degrees)))

    # entrada
    entry_target = cell_for_door(entry["side"], entry["door"], x0, z0, cell, cols, rows)
    check("entrada: door [x,z] cai na célula da entrada (fórmula do world_builder)",
          entry_target is not None
          and entry_target[0] == entry_cell[0] and entry_target[1] == entry_cell[1]
          and entry_target[2] == SIDE_BIT[entry["side"]],
          "door=%s cell=%s alvo=%s" % (str(entry["door"]), str(entry["cell"]), str(entry_target)))
    check("entrada no centro da borda sul (col = cols//2 = 17, row = rows-1 = 25)",
          entry_cell == (cols // 2, rows - 1), str(entry_cell))
    er = entry["rect"]
    check("entrada: rect em volta do door, na borda sul do labirinto",
          math.isclose(entry["door"][1], z1) and math.isclose(er[1], z1)
          and math.isclose(entry["door"][0], (er[0] + er[2]) * 0.5)
          and math.isclose(er[2] - er[0], 2 * ENTRY_HALF_WIDTH)
          and math.isclose(er[3] - er[1], ENTRY_DEPTH),
          "rect=%s door=%s" % (str(er), str(entry["door"])))
    check("entrada: única abertura da borda sul além das salas",
          openings["S"].count(entry_cell[0]) == 1, str(openings["S"]))

    # salas: mesmos ids/nums/nomes/lados do layout original
    original_rooms = [
        ("escritorio", 1, "ESCRITÓRIO", "W"),
        ("achados", 2, "ACHADOS E PERDIDOS", "W"),
        ("capela", 5, "CAPELA", "S"),
        ("arquivo", 3, "ARQUIVO MORTO", "E"),
        ("enfermaria", 4, "ENFERMARIA", "E"),
        ("maquinas", 6, "SALA DE MÁQUINAS", "N"),
    ]
    got_rooms = [(r["id"], int(r["num"]), r["name"], r["side"]) for r in layout.get("rooms", [])]
    check("salas: mesmos ids/nums/nomes/lados (ordem original)",
          got_rooms == original_rooms, str(got_rooms))

    eps = 1e-6
    for room in layout.get("rooms", []):
        rid = room["id"]
        side = room["side"]
        rc = (int(room["cell"][0]), int(room["cell"][1]))
        rect = [float(v) for v in room["rect"]]
        door = room["door"]
        slots = room["door_slots"]
        # célula da porta = fórmula do world_builder
        ref = cell_for_door(side, door, x0, z0, cell, cols, rows)
        check("%s: door→célula pela fórmula do world_builder" % rid,
              ref is not None and ref[0] == rc[0] and ref[1] == rc[1] and ref[2] == SIDE_BIT[side],
              "door=%s cell=%s ref=%s" % (str(door), str(rc), str(ref)))
        # porta no meio da célula da borda
        if side == "W":
            exp_door = [x0, z0 + (rc[1] + 0.5) * cell]
            border_ok = math.isclose(rect[2], x0, abs_tol=eps) and rc[0] == 0
        elif side == "E":
            exp_door = [x1, z0 + (rc[1] + 0.5) * cell]
            border_ok = math.isclose(rect[0], x1, abs_tol=eps) and rc[0] == cols - 1
        elif side == "S":
            exp_door = [x0 + (rc[0] + 0.5) * cell, z1]
            border_ok = math.isclose(rect[1], z1, abs_tol=eps) and rc[1] == rows - 1
        else:
            exp_door = [x0 + (rc[0] + 0.5) * cell, z0]
            border_ok = math.isclose(rect[3], z0, abs_tol=eps) and rc[1] == 0
        check("%s: door no centro da célula da borda %s" % (rid, side),
              math.isclose(door[0], exp_door[0], abs_tol=eps) and math.isclose(door[1], exp_door[1], abs_tol=eps)
              and border_ok, "door=%s esperado=%s" % (str(door), str(exp_door)))
        # rect encostado na borda e slot na borda/ dentro do rect (test_lote2_logic)
        rect_slots_ok = True
        slot_cells = []
        for slot in slots:
            if side == "W":
                on = math.isclose(slot[0], rect[2], abs_tol=eps)
            elif side == "E":
                on = math.isclose(slot[0], rect[0], abs_tol=eps)
            elif side == "S":
                on = math.isclose(slot[1], rect[1], abs_tol=eps)
            else:
                on = math.isclose(slot[1], rect[3], abs_tol=eps)
            inside = (slot[0] >= rect[0] - 0.01 and slot[0] <= rect[2] + 0.01
                      and slot[1] >= rect[1] - 0.01 and slot[1] <= rect[3] + 0.01)
            sref = cell_for_door(side, slot, x0, z0, cell, cols, rows)
            if not (on and inside and sref is not None and sref[2] == SIDE_BIT[side]):
                rect_slots_ok = False
                break
            slot_cells.append((sref[0], sref[1]))
        check("%s: door_slots (3) na borda do rect, dentro do rect e em células válidas" % rid,
              rect_slots_ok and len(slots) == 3, str(slots))
        check("%s: door = slot central (door_slots[1])" % rid,
              math.isclose(door[0], slots[1][0], abs_tol=eps) and math.isclose(door[1], slots[1][1], abs_tol=eps),
              "%s vs %s" % (str(door), str(slots[1])))
        check("%s: slots ordenados no sentido do vão (crescente)" % rid,
              all(a < b for a, b in zip(slots, slots[1:])), str(slots))
        # rect cobre exatamente first..last células em torno dos slots
        along = (rect[1], rect[3]) if side in ("W", "E") else (rect[0], rect[2])
        along_slots = [s[1] for s in slots] if side in ("W", "E") else [s[0] for s in slots]
        check("%s: rect do vão = borda da 1ª célula até a borda da última" % rid,
              math.isclose(along[0], along_slots[0] - cell * 0.5, abs_tol=eps)
              and math.isclose(along[1], along_slots[-1] + cell * 0.5, abs_tol=eps),
              "rect=%s slots=%s" % (str(along), str(along_slots)))
        # todos os slots alcançáveis com o slot ativo aberto (espelho de _slot_reachable)
        for idx, slot in enumerate(slots):
            test_walls = [list(row) for row in walls]
            for other in slots:
                seal = cell_for_door(side, other, x0, z0, cell, cols, rows)
                if seal:
                    test_walls[seal[1]][seal[0]] |= seal[2]
            active = cell_for_door(side, slot, x0, z0, cell, cols, rows)
            test_walls[active[1]][active[0]] &= ~active[2]
            reach = bfs_cells(test_walls, cols, rows, entry_cell)
            check("%s: slot %d alcançável com os outros selados" % (rid, idx),
                  (active[0], active[1]) in reach, "slot=%s" % str(slot))

    # rotas (route_to_office / room_routes)
    def route_ok(route, goal) -> tuple[bool, str]:
        if not route:
            return False, "vazia"
        if tuple(route[0]) != entry_cell:
            return False, "início %s != entrada %s" % (str(route[0]), str(entry_cell))
        if tuple(route[-1]) != tuple(goal):
            return False, "fim %s != célula %s" % (str(route[-1]), str(goal))
        for a, b in zip(route, route[1:]):
            dc, dr = b[0] - a[0], b[1] - a[1]
            if abs(dc) + abs(dr) != 1:
                return False, "passo não adjacente %s→%s" % (str(a), str(b))
            if not (0 <= b[0] < cols and 0 <= b[1] < rows):
                return False, "fora da grade %s" % str(b)
            step = None
            for ddc, ddr, bit, _opposite in DIRS:
                if (ddc, ddr) == (dc, dr):
                    step = bit
            if step is None or (walls[a[1]][a[0]] & step):
                return False, "parede fechada %s→%s" % (str(a), str(b))
        return True, ""

    rooms_by_id = {r["id"]: r for r in layout.get("rooms", [])}
    ok, why = route_ok(layout.get("route_to_office", []), rooms_by_id["escritorio"]["cell"])
    check("route_to_office: entrada→escritório, passos adjacentes e abertos", ok, why)
    check("route_to_office == room_routes.escritorio",
          layout.get("route_to_office") == layout.get("room_routes", {}).get("escritorio"))
    for rid, room in rooms_by_id.items():
        route = layout.get("room_routes", {}).get(rid, [])
        ok, why = route_ok(route, room["cell"])
        check("room_routes.%s: entrada→sala, passos adjacentes e abertos" % rid, ok, why)
    check("room_routes cobre todas as salas",
          sorted(layout.get("room_routes", {}).keys()) == sorted(rooms_by_id.keys()))

    # geometria: salas/entrada/hidden não invadem o labirinto nem se sobrepõem
    def overlap(a, b) -> bool:
        return (min(a[2], b[2]) - max(a[0], b[0]) > eps) and (min(a[3], b[3]) - max(a[1], b[1]) > eps)

    maze_rect = [x0, z0, x1, z1]
    boxes = [(entry["id"], entry["rect"])] + [(r["id"], r["rect"]) for r in layout.get("rooms", [])]
    boxes += [(h["id"], h["rect"]) for h in layout.get("hidden", [])]
    collide = []
    for i in range(len(boxes)):
        for j in range(i + 1, len(boxes)):
            if overlap(boxes[i][1], boxes[j][1]):
                collide.append((boxes[i][0], boxes[j][0]))
        if overlap(boxes[i][1], maze_rect) and boxes[i][0] not in ("entrada",):
            collide.append((boxes[i][0], "labirinto"))
    check("rects de entrada/salas/hidden não se sobrepõem nem invadem o labirinto",
          not collide, str(collide))

    # tipos JSON (ints/floats/bools preservados)
    types_ok = (
        isinstance(grid["cols"], int) and isinstance(grid["rows"], int)
        and isinstance(grid["cell"], float)
        and all(isinstance(v, float) for v in grid["origin"] + grid["bounds"])
        and isinstance(entry["cell"][0], int) and isinstance(entry["cell"][1], int)
        and all(isinstance(v, float) for v in entry["rect"] + entry["door"])
        and all(isinstance(r["paper"], bool) for r in layout.get("rooms", []))
        and all(isinstance(v, float) for r in layout.get("rooms", []) for v in r["rect"] + r["door"])
        and all(isinstance(p, int) for p in layout.get("route_to_office", [[]])[0])
    )
    check("tipos JSON preservados (ints em cols/rows/cell/walls/rotas, floats em rect/door)", types_ok)

    # ida e volta pelo serializador (o texto gravado tem de reabrir idêntico)
    text = serialize(layout)
    reparsed = json.loads(text)
    check("round-trip do JSON (parse do texto == payload)", reparsed == layout)

    if verbose:
        print("VALIDAÇÃO")
        for name, ok, detail in checks:
            line = "  [%s] %s" % ("OK" if ok else "FALHA", name)
            if detail and not ok:
                line += " — " + detail
            print(line)
        print("  %d/%d checagens OK" % (sum(1 for _n, ok, _d in checks if ok), len(checks)))
    return errors


def file_stats(layout: dict) -> dict:
    grid = layout["grid"]
    cols, rows = int(grid["cols"]), int(grid["rows"])
    walls = layout["walls"]
    dead = sum(1 for r in range(rows) for c in range(cols) if _closed_count(int(walls[r][c])) == 3)
    entry = layout.get("entry", {}).get("cell", [0, 0])
    seen = bfs_cells(walls, cols, rows, (int(entry[0]), int(entry[1])))
    edges = 0
    for r in range(rows):
        for c in range(cols):
            if c + 1 < cols and not (int(walls[r][c]) & E):
                edges += 1
            if r + 1 < rows and not (int(walls[r][c]) & S):
                edges += 1
    cell = float(grid["cell"])
    return {
        "cols": cols, "rows": rows, "cells": cols * rows,
        "size": (cols * cell, rows * cell),
        "dead_ends": dead, "reachable": len(seen), "edges": edges,
        "bounds": grid["bounds"],
    }


def main() -> int:
    parser = argparse.ArgumentParser(description="Gera o labyrinth_layout.json do B2 em ×2,2.")
    parser.add_argument("--check", action="store_true", help="só valida o arquivo atual (não grava)")
    parser.add_argument("--out", default=str(DATA), help="caminho de saída (padrão: data/labyrinth_layout.json)")
    args = parser.parse_args()
    out_path = Path(args.out)

    if args.check:
        layout = json.loads(out_path.read_text(encoding="utf-8"))
        errors = validate(layout)
        print("ARQUIVO", out_path, "—", "OK" if not errors else "%d ERRO(S)" % len(errors))
        return 1 if errors else 0

    before = None
    if out_path.exists():
        try:
            before = json.loads(out_path.read_text(encoding="utf-8"))
        except Exception:
            before = None

    payload = build_payload()
    errors = validate(payload)
    text = serialize(payload)
    out_path.write_text(text, encoding="utf-8")

    print()
    if before is not None and before.get("grid"):
        b = file_stats(before)
        print("ANTES  %-28s %2d×%2d = %3d células  %.0f×%.0f m  becos=%d  alcançáveis=%d/%d  paredes abertas=%d"
              % (out_path.name, b["cols"], b["rows"], b["cells"], b["size"][0], b["size"][1],
                 b["dead_ends"], b["reachable"], b["cells"], b["edges"]))
    a = file_stats(payload)
    print("DEPOIS %-28s %2d×%2d = %3d células  %.0f×%.0f m  becos=%d  alcançáveis=%d/%d  paredes abertas=%d"
          % (out_path.name, a["cols"], a["rows"], a["cells"], a["size"][0], a["size"][1],
             a["dead_ends"], a["reachable"], a["cells"], a["edges"]))
    print("       bounds=%s  entrada cell=%s door=%s  semente=%d"
          % (a["bounds"], payload["entry"]["cell"], payload["entry"]["door"], SEED))
    print("       rotas: %s" % ", ".join("%s=%d" % (k, len(v)) for k, v in payload["room_routes"].items()))
    print("GRAVADO", out_path)
    print("RESULTADO:", "OK" if not errors else "%d ERRO(S)" % len(errors))
    return 1 if errors else 0


if __name__ == "__main__":
    raise SystemExit(main())
