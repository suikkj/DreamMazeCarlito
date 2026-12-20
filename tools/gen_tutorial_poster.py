"""Cartaz de controles do corredor inicial do DreamMaze ("OPERAÇÃO DA CÂMERA").

Gera, só com Pillow (reusa o papel envelhecido de gen_documents.py):
  assets/textures/tutorial_poster.png       papel 4:3 (1600x1200) com cabeçalho
                                            T.U.R., título, duas colunas de ações
                                            e as TECLAS desenhadas como keycaps
                                            VAZIOS (sem letra: a letra é um
                                            Label3D que lê o InputMap no jogo).
  data/tutorial_poster_layout.json          retângulos (px da imagem) de cada
                                            keycap por linha -> tutorial_poster.gd
                                            posiciona as letras em cima.

As letras das teclas NÃO ficam na imagem (outro agente troca mapa/inventário e o
jogador pode remapear): a imagem só desenha as tampas; o texto vem do InputMap.
O cartaz é grande de propósito (1,80 x 1,35 m no jogo): a câmera tem FOV 74°
vertical, então "legível a ~2 m" exige fonte de ~64 px na textura de 1600 px.

Uso: python tools/gen_tutorial_poster.py   (a partir da raiz do projeto)
"""
from __future__ import annotations

import json
import sys
from pathlib import Path

from PIL import Image, ImageDraw, ImageFont

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "tools"))
import gen_documents as gd  # noqa: E402  (aged_paper, edge_burn, fold, coffee_ring, font)

TEX = ROOT / "assets" / "textures"
DATA = ROOT / "data"

W, H = 1600, 1200
INK = (36, 31, 25)
INK_DIM = (78, 67, 52)
RED = (148, 40, 30)

# ordem idêntica a POSTER_ROWS em scripts/asfitas/tutorial_keys.gd
ROWS_LEFT = [
    ("move", "ANDAR", "move"),
    ("look", "OLHAR", "wide"),
    ("sprint", "CORRER", "wide"),
    ("crouch", "AGACHAR", "wide"),
    ("interact", "INTERAGIR", "key"),
    ("night_vision", "VISÃO NOTURNA", "key"),
    ("mic", "MICROFONE", "key"),
]
ROWS_RIGHT = [
    ("map", "MAPA", "wide"),
    ("inventory", "INVENTÁRIO", "wide"),
    ("journal", "DIÁRIO", "key"),
    ("focus", "FOCO", "key"),
    ("rebobinar", "REBOBINAR", "key"),
    ("hold_breath", "FÔLEGO", "key"),
    ("pause", "PAUSAR", "wide"),
]

COL_X = (56, 824)
SLOT_W = 200
CAP_OFF = 10
CAP_SINGLE_W = 116
CAP_WIDE_W = SLOT_W
CAP_MOVE_W = 46
CAP_MOVE_GAP = 5
CAP_H = 92
LABEL_OFF = 234       # início do texto da ação dentro da coluna (10 + 200 + 24)
LABEL_AVAIL = 510     # coluna 1: 290..800
LABEL_AVAIL_R = 486   # coluna 2: 1058..1544
LABEL_FONT = 64
FIT_TITLE_W = 900


def keycap(d: ImageDraw.ImageDraw, x: int, y: int, w: int, h: int) -> None:
    r = min(15, min(w, h) // 5)
    # sombra projetada
    d.rounded_rectangle([x + 3, y + 7, x + w + 3, y + h + 8], radius=r, fill=(28, 22, 14, 86))
    # corpo
    d.rounded_rectangle([x, y, x + w, y + h], radius=r, fill=(45, 43, 40, 255))
    # aro interno claro (chanfro)
    d.rounded_rectangle([x + 6, y + 6, x + w - 6, y + h - 6], radius=max(3, r - 6), outline=(106, 102, 92, 215), width=2)
    inset = min(18, max(8, w // 5))
    # brilho superior
    d.line([(x + inset, y + 11), (x + w - inset, y + 11)], fill=(140, 135, 120, 150), width=2)
    # base escura
    d.line([(x + inset, y + h - 10), (x + w - inset, y + h - 10)], fill=(18, 16, 13, 200), width=2)


def stamp(base: Image.Image, cx: int, cy: int, text: str, angle: float = -6.0) -> None:
    f = gd.font("BarlowCondensed-SemiBold.ttf", 58)
    tmp = Image.new("RGBA", (500, 130), (0, 0, 0, 0))
    d = ImageDraw.Draw(tmp)
    d.rounded_rectangle([6, 6, 494, 124], radius=10, outline=RED + (200,), width=6)
    d.rounded_rectangle([17, 17, 483, 113], radius=6, outline=RED + (135,), width=2)
    d.text((250, 64), text, font=f, fill=RED + (212,), anchor="mm")
    tmp = tmp.rotate(angle, expand=True, resample=Image.BICUBIC)
    base.alpha_composite(tmp, (int(cx - tmp.width / 2), int(cy - tmp.height / 2)))


def main() -> None:
    rows_layout: dict[str, dict] = {}
    img = gd.aged_paper(W, H, seed=2612, base=(222, 211, 180), dark=(172, 152, 114), blotch=0.48, fibers=0.9, foxing=0.8)
    img = img.convert("RGBA")
    ink = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    d = ImageDraw.Draw(ink)

    f_head = gd.font("BarlowCondensed-SemiBold.ttf", 44)
    f_form = gd.font("BarlowCondensed-SemiBold.ttf", 38)
    f_sub = gd.font("CormorantGaramond-Italic.ttf", 58)
    f_label = gd.font("IBMPlexMono-Medium.ttf", LABEL_FONT)
    f_foot = gd.font("BarlowCondensed-SemiBold.ttf", 38)
    title = "OPERAÇÃO DA CÂMERA"
    f_title: ImageFont.FreeTypeFont | None = None
    for size in range(104, 56, -2):
        cand = gd.font("Cinzel.ttf", size)
        if d.textlength(title, font=cand) <= FIT_TITLE_W:
            f_title = cand
            break
    assert f_title is not None

    # ---- cabeçalho institucional
    d.rectangle([56, 50, W - 56, 55], fill=INK + (185,))
    d.text((56, 92), "T.U.R. · DEPARTAMENTO DE REGISTRO E CAMPO", font=f_head, fill=INK + (238,), anchor="lm")
    d.text((W - 56, 92), "FORMULÁRIO 14-B · CIRCULAÇÃO INTERNA", font=f_form, fill=(50, 42, 32, 232), anchor="rm")
    d.text((52, 124), title, font=f_title, fill=INK + (246,), anchor="lt")
    tb = d.textbbox((52, 124), title, font=f_title, anchor="lt")
    sub_y = tb[3] + 6
    d.text((60, sub_y), "Instruções de campo — leia antes de seguir.", font=f_sub, fill=(42, 35, 26, 240), anchor="lt")
    sb = d.textbbox((60, sub_y), "Instruções de campo — leia antes de seguir.", font=f_sub, anchor="lt")
    rule_y = sb[3] + 20
    d.rectangle([56, rule_y, W - 56, rule_y + 3], fill=INK + (170,))

    # ---- linhas (duas colunas, 7 + 7)
    foot_rule = H - 140
    rows_top = rule_y + 24
    pitch = min(104, (foot_rule - 12 - rows_top) // 7)
    assert pitch >= 94, f"pitch curto: {pitch}"
    cap_h = min(CAP_H, pitch - 8)

    def do_rows(spec_rows: list, col_x: int, avail: int) -> None:
        for i, (rid, label, kind) in enumerate(spec_rows):
            y = rows_top + i * pitch
            cy = y + pitch // 2
            caps: list[list[int]] = []
            slot_x = col_x + CAP_OFF
            if kind == "move":
                # quatro tampas em fila (W A S D), altas como as demais
                gw = CAP_MOVE_W * 4 + CAP_MOVE_GAP * 3
                x = slot_x + (SLOT_W - gw) // 2
                for _ in range(4):
                    keycap(d, x, cy - cap_h // 2, CAP_MOVE_W, cap_h)
                    caps.append([x, cy - cap_h // 2, CAP_MOVE_W, cap_h])
                    x += CAP_MOVE_W + CAP_MOVE_GAP
            else:
                w = CAP_WIDE_W if kind == "wide" else CAP_SINGLE_W
                x = slot_x + (SLOT_W - w) // 2
                keycap(d, x, cy - cap_h // 2, w, cap_h)
                caps.append([x, cy - cap_h // 2, w, cap_h])
            lx = col_x + LABEL_OFF
            f = f_label
            while d.textlength(label, font=f) > avail and f.size > 44:
                f = gd.font("IBMPlexMono-Medium.ttf", f.size - 2)
            d.text((lx, cy), label, font=f, fill=INK + (240,), anchor="lm")
            rows_layout[rid] = {"label": label, "caps": caps, "label_x": lx, "label_y": cy}

    do_rows(ROWS_LEFT, COL_X[0], LABEL_AVAIL)
    do_rows(ROWS_RIGHT, COL_X[1], LABEL_AVAIL_R)
    # divisória entre as colunas
    d.rectangle([W // 2 - 1, rows_top - 2, W // 2 + 1, rows_top + 7 * pitch - 8], fill=INK + (70,))

    # ---- rodapé
    d.rectangle([56, foot_rule, W - 56, foot_rule + 2], fill=INK + (140,))
    fy = foot_rule + 44
    foot_l = "T.U.R. · ARQUIVO DO SETOR 04"
    foot_c = "SEM MAPA NÃO HÁ SAÍDA"
    foot_r = "AFIXE NA PAREDE · NÃO REMOVA"
    lw = d.textlength(foot_l, font=f_foot)
    cw = d.textlength(foot_c, font=f_foot)
    rw = d.textlength(foot_r, font=f_foot)
    assert 56 + lw + 24 <= W // 2 - cw / 2, (lw, cw, rw)
    assert W // 2 + cw / 2 + 24 <= W - 56 - rw, (lw, cw, rw)
    d.text((56, fy), foot_l, font=f_foot, fill=(52, 44, 33, 230), anchor="lm")
    d.text((W - 56, fy), foot_r, font=f_foot, fill=(52, 44, 33, 230), anchor="rm")
    d.text((W // 2, fy), foot_c, font=f_foot, fill=RED + (195,), anchor="mm")

    img.alpha_composite(ink)

    # ---- carimbo (por cima do papel, antes do envelhecimento final)
    stamp(img, 1322, tb[1] + 84, "USO OBRIGATÓRIO")
    img = img.convert("RGB")

    # ---- envelhecimento: dobras, mancha, bordas
    img = gd.fold(img, True, 0.505, 0.45)
    img = gd.fold(img, False, 0.50, 0.38)
    img = gd.coffee_ring(img, W * 0.94, H * 0.055, 92, 31, alpha=46)
    img = gd.coffee_ring(img, W * 0.035, H * 0.925, 48, 7, alpha=34)
    img = gd.edge_burn(img, strength=74, width_frac=0.032)
    img.save(TEX / "tutorial_poster.png")

    DATA.mkdir(exist_ok=True)
    layout = {
        "image": "res://assets/textures/tutorial_poster.png",
        "width": W,
        "height": H,
        "poster_m": [1.80, 1.35],
        "rows": rows_layout,
    }
    (DATA / "tutorial_poster_layout.json").write_text(json.dumps(layout, ensure_ascii=False, indent=1), encoding="utf-8")
    print(f"ok title={f_title.size}px rule_y={rule_y} rows_top={rows_top} pitch={pitch} cap_h={cap_h} foot_rule={foot_rule}")
    for rid, r in rows_layout.items():
        print("  ", rid, r["label"], [c[:2] + c[2:] for c in r["caps"]])


if __name__ == "__main__":
    main()
